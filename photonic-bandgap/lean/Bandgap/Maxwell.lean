import Mathlib.Analysis.Fourier.AddCircleMulti
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Data.Matrix.Notation

/-!
# The complete-gap question in three dimensions

This file gives the candidate claim in §1 of the paper a precise meaning using Fourier
coefficients of L² fields. The final `Candidate` is a proposition. No construction
of the medium or proof of either quantitative bound is assumed here.

Coordinates on the torus are fractional cell coordinates. Field components and
wave vectors are in an orthonormal physical frame. The reciprocal map B encodes
an arbitrary period lattice with direct matrix A via B = 2π A⁻ᵀ. Thus the
periodic part of a Bloch field has physical wave vectors k + B n. Taking all
real k permits redundant representatives of each Bloch phase.
-/

noncomputable section

namespace Bandgap.Maxwell

open MeasureTheory UnitAddTorus
open scoped Classical ENNReal

-- The normalizations used by Mathlib.Analysis.Fourier.AddCircleMulti.
attribute [local instance] Real.fact_zero_lt_one
local instance : MeasureSpace UnitAddCircle := ⟨AddCircle.haarAddCircle⟩
local instance : Measure.IsAddHaarMeasure (volume : Measure UnitAddCircle) :=
  inferInstanceAs (Measure.IsAddHaarMeasure AddCircle.haarAddCircle)
local instance : IsProbabilityMeasure (volume : Measure UnitAddCircle) :=
  inferInstanceAs (IsProbabilityMeasure AddCircle.haarAddCircle)

abbrev Axis := Fin 3
abbrev Point := Axis → ℝ
abbrev Index := Axis → ℤ
abbrev Torus := UnitAddTorus Axis
abbrev ScalarField := Lp ℂ 2 (volume : Measure Torus)
abbrev Field := Axis → ScalarField
abbrev Vec := Axis → ℂ

/-- The high-index set and its complement both have positive normalized volume.
The torus implements periodicity, including across the faces of the cell. -/
structure Geometry where
  reciprocal : Point ≃ₗ[ℝ] Point
  high : Set Torus
  measurable : MeasurableSet high
  high_pos : 0 < volume high
  low_pos : 0 < volume highᶜ

def Cubic (g : Geometry) : Prop :=
  ∃ L : ℝ, 0 < L ∧ ∀ x : Point, g.reciprocal x = (2 * Real.pi / L) • x

/-- A finite arrangement of affine planes cuts the half-open cell into
polyhedral pieces. The phase is constant on every sign class. Equality is
a separate sign so that lower-dimensional faces can be assigned too. -/
def Polyhedral (g : Geometry) : Prop :=
  ∃ (m : ℕ) (normal : Fin m → Point) (offset : Fin m → ℝ)
    (assign : (Fin m → Ordering) → Prop),
    ∀ x : Point, (∀ i, 0 ≤ x i ∧ x i < 1) →
      ((fun i => (x i : UnitAddCircle)) ∈ g.high ↔
        assign (fun t =>
          let v := (∑ i, normal t i * x i) - offset t
          if v < 0 then .lt else if v = 0 then .eq else .gt))

/-- Scalar relative permittivity with refractive indices 1 and ρ. -/
def binary (g : Geometry) (ρ : ℝ) (x : Torus) : ℝ :=
  if x ∈ g.high then ρ ^ 2 else 1

theorem binary_measurable (g : Geometry) (ρ : ℝ) : Measurable (binary g ρ) :=
  Measurable.ite g.measurable measurable_const measurable_const

def wave (g : Geometry) (k : Point) (n : Index) : Point :=
  k + g.reciprocal (fun i => (n i : ℝ))

def cross (p : Point) (u : Vec) : Vec :=
  ![(p 1 : ℂ) * u 2 - (p 2 : ℂ) * u 1,
    (p 2 : ℂ) * u 0 - (p 0 : ℂ) * u 2,
    (p 0 : ℂ) * u 1 - (p 1 : ℂ) * u 0]

/-- Real wave vector paired bilinearly with a complex field coefficient. -/
def dot (p : Point) (u : Vec) : ℂ :=
  (p 0 : ℂ) * u 0 + (p 1 : ℂ) * u 1 + (p 2 : ℂ) * u 2

def fourier : HilbertBasis Index ℂ ScalarField := mFourierBasis

def hat (F : Field) (n : Index) : Vec := fun i => fourier.repr (F i) n

theorem hat_integral (F : Field) (n : Index) (i : Axis) :
    hat F n i = ∫ x : Torus, mFourier (-n) x • (F i x) :=
  mFourierBasis_repr (F i) n

theorem hat_injective : Function.Injective hat := by
  intro F G h
  funext i
  apply fourier.repr.injective
  apply lp.ext
  funext n
  exact congrFun (congrFun h n) i

@[simp] theorem hat_zero (n : Index) : hat 0 n = 0 := by
  funext i
  simp [hat]

theorem hat_smul (a : ℂ) (F : Field) (n : Index) :
    hat (a • F) n = a • hat F n := by
  funext i
  simp [hat, lp.coeFn_smul]

theorem hat_add (F G : Field) (n : Index) :
    hat (F + G) n = hat F n + hat G n := by
  funext i
  simp [hat, lp.coeFn_add]

/-- D is the displacement. Taking the product in physical space retains all
Fourier-mode couplings, including for discontinuous coefficients. -/
def Material (ε : Torus → ℝ) (E D : Field) : Prop :=
  ∀ i, ∀ᵐ x ∂(volume : Measure Torus), D i x = (ε x : ℂ) * E i x

/-- Introducing D as a separate L² field does not restrict E or introduce
a choice of D for a binary medium. -/
theorem binary_material (g : Geometry) (ρ : ℝ) (E : Field) :
    ∃! D, Material (binary g ρ) E D := by
  let f := fun (i : Axis) (x : Torus) => (binary g ρ x : ℂ) * E i x
  have hf (i : Axis) : MemLp (f i) 2 (volume : Measure Torus) := by
    have he := Lp.memLp (E i)
    have eq : f i = g.high.piecewise (fun x => ((ρ ^ 2 : ℝ) : ℂ) * E i x) (E i) := by
      funext x
      by_cases hx : x ∈ g.high <;> simp [f, binary, Set.piecewise, hx]
    rw [eq]
    exact MemLp.piecewise g.measurable ((he.const_mul _).restrict _) (he.restrict _)
  refine ⟨fun i => (hf i).toLp (f i), fun i => (hf i).coeFn_toLp, ?_⟩
  intro D h
  funext i
  apply Lp.ext
  filter_upwards [h i, (hf i).coeFn_toLp] with x hx hy
  exact hx.trans hy.symm

/-- Weak Maxwell equations with μ = c = 1 and time convention exp(-iωt).
Testing each curl against every Fourier monomial cancels a common factor i.
The right sides are L² fields. No frequency or mode cutoff is imposed. -/
structure Mode (g : Geometry) (ε : Torus → ℝ) (ω : ℝ) (k : Point)
    (E H D : Field) : Prop where
  nonzero : E ≠ 0 ∨ H ≠ 0
  material : Material ε E D
  faraday : ∀ n, cross (wave g k n) (hat E n) = (ω : ℂ) • hat H n
  ampere : ∀ n, cross (wave g k n) (hat H n) = -(ω : ℂ) • hat D n

/-- No real Bloch wave in either polarization at any interior frequency. -/
def CompleteGap (g : Geometry) (ε : Torus → ℝ) (lo hi : ℝ) : Prop :=
  0 < lo ∧ lo < hi ∧ ∀ ω ∈ Set.Ioo lo hi, ∀ k E H D, ¬Mode g ε ω k E H D

def HasGap (ρ : ℝ) : Prop :=
  ∃ (g : Geometry) (lo hi : ℝ), CompleteGap g (binary g ρ) lo hi

def admissible : Set ℝ := {ρ | 1 ≤ ρ ∧ HasGap ρ}

def width (lo hi : ℝ) : ℝ := 2 * (hi - lo) / (hi + lo)

/-- Including zero gives the specified convention when no geometry works. -/
def widths (δ : ℝ) : Set ℝ :=
  insert 0 {w | ∃ (g : Geometry) (lo hi : ℝ),
    CompleteGap g (binary g (1 + δ)) lo hi ∧ w = width lo hi}

def gSup (δ : ℝ) : ℝ := sSup (widths δ)

/-- Existence part of Theorem 1.1. -/
def PolyhedralExistence : Prop :=
  ∀ ρ : ℝ, 1 < ρ → ∃ (g : Geometry) (lo hi : ℝ),
    Cubic g ∧ Polyhedral g ∧ CompleteGap g (binary g ρ) lo hi

/-- The supremum here ranges over general periodic binary geometries. -/
def QuantitativeClaim : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ δ : ℝ, 0 < δ →
    c * min 1 δ ^ 176 ≤ gSup δ ∧ gSup δ ≤ 2 * δ / (2 + δ)

/-- Candidate statement of Theorem 1.1. Both conjuncts remain open in this development. -/
def Candidate : Prop := PolyhedralExistence ∧ QuantitativeClaim

section Checks

variable {g : Geometry} {ε : Torus → ℝ} {ω lo hi : ℝ} {k : Point} {E H D : Field}

theorem dot_cross (p : Point) (u : Vec) : dot p (cross p u) = 0 := by
  simp [dot, cross]
  ring

theorem dot_smul (p : Point) (a : ℂ) (u : Vec) : dot p (a • u) = a * dot p u := by
  simp [dot]
  ring

theorem cross_smul (p : Point) (a : ℂ) (u : Vec) :
    cross p (a • u) = a • cross p u := by
  funext i
  fin_cases i <;> simp [cross] <;> ring

/-- The two weak divergence equations follow at nonzero frequency. -/
theorem Mode.gauss (h : Mode g ε ω k E H D) (hω : ω ≠ 0) (n : Index) :
    dot (wave g k n) (hat H n) = 0 ∧ dot (wave g k n) (hat D n) = 0 := by
  have hn : (ω : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hω
  constructor
  · apply (mul_eq_zero.mp _).resolve_left hn
    rw [← dot_smul, ← h.faraday, dot_cross]
  · apply (mul_eq_zero.mp _).resolve_left (neg_ne_zero.mpr hn)
    rw [← dot_smul, ← h.ampere, dot_cross]

theorem Mode.electric_ne_zero (h : Mode g ε ω k E H D) (hω : ω ≠ 0) : E ≠ 0 := by
  intro hE
  apply h.nonzero.resolve_left (not_not.mpr hE)
  apply hat_injective
  funext n
  rw [hat_zero]
  have hs := h.faraday n
  rw [hE, hat_zero] at hs
  have hz : cross (wave g k n) 0 = 0 := by
    funext i
    fin_cases i <;> simp [cross]
  rw [hz] at hs
  exact (smul_eq_zero.mp hs.symm).resolve_left (Complex.ofReal_ne_zero.mpr hω)

/-- Necessary second-order equation. The sign comes from the factor i² in
the Fourier symbol of curl-curl. -/
theorem Mode.double_curl (h : Mode g ε ω k E H D) (n : Index) :
    cross (wave g k n) (cross (wave g k n) (hat E n)) = -((ω : ℂ)^2) • hat D n := by
  rw [h.faraday, cross_smul, h.ampere, smul_smul, mul_neg, pow_two]

/-- To exclude all modes it suffices to prove injectivity of the electric
equation for all phases. No regularity of a putative physical mode beyond
the weak Maxwell equations is needed in this direction. -/
theorem gap_of_injective (hl : 0 < lo) (hhl : lo < hi)
    (inj : ∀ ω ∈ Set.Ioo lo hi, ∀ (k : Point) (E D : Field), Material ε E D →
      (∀ n, cross (wave g k n) (cross (wave g k n) (hat E n)) =
        -((ω : ℂ)^2) • hat D n) → E = 0) :
    CompleteGap g ε lo hi := by
  refine ⟨hl, hhl, ?_⟩
  intro ω hω k E H D h
  exact h.electric_ne_zero (hl.trans hω.1).ne' (inj ω hω k E D h.material h.double_curl)

/-! ### Recovering the magnetic field

An unbounded multiplier p × cannot be applied to an arbitrary L² field.
For an electric solution, the vector identity

    p × E = (p / (1 + |p|²)) × (E + ω² D)

holds coefficient by coefficient. The three components of the new
multiplier have absolute value at most one. This also handles p = 0.
-/

private def denom (p : Point) : ℝ := 1 + p 0 ^ 2 + p 1 ^ 2 + p 2 ^ 2

private def regular (p : Point) : Point := fun i => p i / denom p

private theorem denom_pos (p : Point) : 0 < denom p := by
  unfold denom
  linarith [sq_nonneg (p 0), sq_nonneg (p 1), sq_nonneg (p 2)]

private theorem regular_le (p : Point) (i : Axis) : |regular p i| ≤ 1 := by
  rw [regular, abs_div, abs_of_pos (denom_pos p), div_le_iff₀ (denom_pos p), one_mul]
  have h : |p i| ≤ 1 + p i ^ 2 := by
    rw [abs_le]
    constructor <;> linarith [sq_nonneg (p i - 1), sq_nonneg (p i + 1), sq_nonneg (p i)]
  apply h.trans
  unfold denom
  fin_cases i <;> simp <;> linarith [sq_nonneg (p 0), sq_nonneg (p 1), sq_nonneg (p 2)]

private theorem regular_identity (p : Point) (u v : Vec) (a : ℂ)
    (h : cross p (cross p u) = -a • v) :
    cross (regular p) (u + a • v) = cross p u := by
  have hd := Complex.ofReal_ne_zero.mpr (denom_pos p).ne'
  have he : u + a • v = u - cross p (cross p u) := by
    rw [h, neg_smul, sub_neg_eq_add]
  rw [he]
  funext i
  fin_cases i <;> simp [cross, regular] <;> field_simp <;> simp [denom] <;> ring

private theorem multiplier_mem (a : Index → ℝ) (ha : ∀ n, |a n| ≤ 1) (F : ScalarField) :
    Memℓp (fun n => (a n : ℂ) * fourier.repr F n) 2 := by
  have hp : 0 < (2 : ℝ≥0∞).toReal := by norm_num
  apply memℓp_gen
  refine Summable.of_nonneg_of_le (fun _ => Real.rpow_nonneg (norm_nonneg _) _)
    ?_ ((lp.memℓp (fourier.repr F)).summable hp)
  intro n
  apply Real.rpow_le_rpow (norm_nonneg _) _ hp.le
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
  exact mul_le_of_le_one_left (norm_nonneg _) (ha n)

private theorem regular_lift (p : Index → Point) (F : Field) :
    ∃ C : Field, ∀ n, hat C n = cross (regular (p n)) (hat F n) := by
  have h (i j : Axis) :
      Memℓp (fun n => (regular (p n) i : ℂ) * hat F n j) 2 :=
    multiplier_mem (fun n => regular (p n) i) (fun n => regular_le (p n) i) (F j)
  have hc (i : Axis) :
      Memℓp (fun n => cross (regular (p n)) (hat F n) i) 2 := by
    fin_cases i
    · exact (h 1 2).sub (h 2 1)
    · exact (h 2 0).sub (h 0 2)
    · exact (h 0 1).sub (h 1 0)
  let c := fun (i : Axis) (n : Index) => cross (regular (p n)) (hat F n) i
  refine ⟨fun i => fourier.repr.symm ⟨c i, hc i⟩, ?_⟩
  intro n
  funext i
  unfold hat
  rw [LinearIsometryEquiv.apply_symm_apply]
  rfl

/-- At nonzero frequency the second-order electric equation is exactly
equivalent to existence of a first-order mode, with no extra domain assumption. -/
theorem mode_iff_electric (hω : ω ≠ 0) :
    (∃ H, Mode g ε ω k E H D) ↔ E ≠ 0 ∧ Material ε E D ∧
      ∀ n, cross (wave g k n) (cross (wave g k n) (hat E n)) =
        -((ω : ℂ)^2) • hat D n := by
  constructor
  · rintro ⟨H, h⟩
    exact ⟨h.electric_ne_zero hω, h.material, h.double_curl⟩
  · rintro ⟨hE, hD, hh⟩
    obtain ⟨C, hc⟩ := regular_lift (wave g k) (E + (ω : ℂ)^2 • D)
    have curl (n : Index) : hat C n = cross (wave g k n) (hat E n) := by
      rw [hc, hat_add, hat_smul]
      exact regular_identity _ _ _ _ (hh n)
    have hn := Complex.ofReal_ne_zero.mpr hω
    refine ⟨(ω : ℂ)⁻¹ • C, Or.inl hE, hD, ?_, ?_⟩
    · intro n
      rw [hat_smul, smul_smul, mul_inv_cancel₀ hn, one_smul, curl]
    · intro n
      rw [hat_smul, curl, cross_smul, hh, smul_smul, mul_neg, pow_two,
        ← mul_assoc, inv_mul_cancel₀ hn, one_mul]

/-- Scaling all indices by s divides the mode frequency by s. -/
theorem Mode.rescale (h : Mode g ε ω k E H D) (hω : 0 < ω) {s : ℝ} (hs : 0 < s) :
    Mode g (fun x => s ^ 2 * ε x) (ω / s) k E ((s : ℂ) • H) ((s : ℂ)^2 • D) := by
  have hn := Complex.ofReal_ne_zero.mpr hs.ne'
  refine ⟨Or.inl (h.electric_ne_zero hω.ne'), ?_, ?_, ?_⟩
  · intro i
    filter_upwards [Lp.coeFn_smul ((s : ℂ)^2) (D i), h.material i] with x hx hd
    simp only [Pi.smul_apply, hx, smul_eq_mul, hd, Complex.ofReal_mul, Complex.ofReal_pow]
    ring
  · intro n
    rw [h.faraday, hat_smul, smul_smul, Complex.ofReal_div, div_mul_cancel₀ _ hn]
  · intro n
    rw [hat_smul, cross_smul, h.ampere, hat_smul, smul_smul, smul_smul, Complex.ofReal_div]
    congr 1
    field_simp
    ring

/-- The index normalization in §1 therefore preserves complete gaps. -/
theorem CompleteGap.rescale (h : CompleteGap g ε lo hi) {s : ℝ} (hs : 0 < s) :
    CompleteGap g (fun x => s ^ 2 * ε x) (lo / s) (hi / s) := by
  refine ⟨div_pos h.1 hs, (div_lt_div_iff_of_pos_right hs).mpr h.2.1, ?_⟩
  intro ω hω k E H D mode
  have hw : 0 < ω := (div_pos h.1 hs).trans hω.1
  have hi' : ω * s ∈ Set.Ioo lo hi :=
    ⟨(div_lt_iff₀ hs).mp hω.1, (lt_div_iff₀ hs).mp hω.2⟩
  have m := mode.rescale hw (inv_pos.mpr hs)
  have heq : (fun x => s⁻¹ ^ 2 * (s ^ 2 * ε x)) = ε := by
    funext x
    field_simp [hs.ne']
  rw [heq, div_inv_eq_mul] at m
  exact h.2.2 _ hi' k _ _ _ m

theorem width_rescale {s : ℝ} (hs : 0 < s) :
    width (lo / s) (hi / s) = width lo hi := by
  unfold width
  rw [← sub_div, ← add_div, ← mul_div_assoc, div_div_div_cancel_right₀ hs.ne']

/-- The normalized formulation, if proved, works for any two positive
refractive indices in increasing order. -/
theorem PolyhedralExistence.for_indices (h : PolyhedralExistence)
    {a b : ℝ} (ha : 0 < a) (hab : a < b) :
    ∃ (g : Geometry) (lo hi : ℝ), Cubic g ∧ Polyhedral g ∧
      CompleteGap g (fun x => if x ∈ g.high then b ^ 2 else a ^ 2) lo hi := by
  obtain ⟨g, lo, hi, hc, hp, gap⟩ := h (b / a) ((one_lt_div ha).mpr hab)
  refine ⟨g, lo / a, hi / a, hc, hp, ?_⟩
  have heq : (fun x => a ^ 2 * binary g (b / a) x) =
      (fun x => if x ∈ g.high then b ^ 2 else a ^ 2) := by
    funext x
    by_cases hx : x ∈ g.high
    · simp only [binary, if_pos hx]
      field_simp [ha.ne']
    · simp [binary, hx]
  rw [← heq]
  exact gap.rescale ha

@[simp] theorem wave_zero (g : Geometry) (k : Point) : wave g k 0 = k := by
  have hz : (fun i => ((0 : Index) i : ℝ)) = (0 : Point) := by ext; simp
  rw [wave, hz, map_zero, add_zero]

private theorem zero_coeff (n : Index) :
    fourier.repr (fourier 0) n = if n = 0 then 1 else 0 := by
  rw [HilbertBasis.repr_self]
  by_cases hn : n = 0
  · rw [hn, if_pos rfl, lp.single_apply_self]
  · rw [if_neg hn, lp.single_apply_ne _ _ _ hn]

/-- A transverse plane wave at any positive frequency for the homogeneous
case. Its periodic part is the zeroth Fourier monomial. -/
theorem homogeneous_mode (g : Geometry) (ω : ℝ) :
    ∃ k E H D, Mode g (binary g 1) ω k E H D := by
  let E : Field := ![0, fourier 0, 0]
  let H : Field := ![0, 0, fourier 0]
  let k : Point := ![ω, 0, 0]
  refine ⟨k, E, H, E, ?_, ?_, ?_, ?_⟩
  · left
    intro h
    have hh := congrArg (fun F : Field => hat F 0 1) h
    simp [E, hat, zero_coeff] at hh
  · intro i
    filter_upwards with x
    simp [binary]
  · intro n
    funext i
    by_cases hn : n = 0
    · subst n
      rw [wave_zero]
      fin_cases i <;> simp [E, H, hat, cross, k, zero_coeff]
    · fin_cases i <;> simp [E, H, hat, cross, zero_coeff, hn]
  · intro n
    funext i
    by_cases hn : n = 0
    · subst n
      rw [wave_zero]
      fin_cases i <;> simp [E, H, hat, cross, k, zero_coeff]
    · fin_cases i <;> simp [E, H, hat, cross, zero_coeff, hn]

theorem no_gap_at_one : ¬HasGap 1 := by
  rintro ⟨g, lo, hi, _, h, exclude⟩
  obtain ⟨k, E, H, D, mode⟩ := homogeneous_mode g ((lo + hi) / 2)
  exact exclude _ ⟨by linarith, by linarith⟩ k E H D mode

theorem one_not_admissible : 1 ∉ admissible := fun h => no_gap_at_one h.2

/-- The conclusion about the infimum uses only the existence part of the
candidate statement. Homogeneous exclusion above is unconditional. -/
theorem infimum_of_existence (h : PolyhedralExistence) :
    sInf admissible = 1 ∧ 1 ∉ admissible := by
  refine ⟨?_, one_not_admissible⟩
  have hs : admissible = Set.Ioi 1 := by
    ext ρ
    constructor
    · intro hr
      exact lt_of_le_of_ne hr.1 (fun he => no_gap_at_one (he.symm ▸ hr.2))
    · intro hr
      obtain ⟨g, lo, hi, _, _, gap⟩ := h ρ hr
      exact ⟨le_of_lt hr, g, lo, hi, gap⟩
  rw [hs, csInf_Ioi]

theorem width_range (hl : 0 < lo) (hhl : lo < hi) :
    0 < width lo hi ∧ width lo hi < 2 := by
  have hd : 0 < hi + lo := by linarith
  unfold width
  constructor
  · exact div_pos (by linarith) hd
  · rw [div_lt_iff₀ hd]
    linarith

theorem widths_bdd (δ : ℝ) : BddAbove (widths δ) := by
  refine ⟨2, ?_⟩
  rintro w (rfl | ⟨g, lo, hi, gap, rfl⟩)
  · norm_num
  · exact (width_range gap.1 gap.2.1).2.le

theorem gSup_pos_iff (δ : ℝ) : 0 < gSup δ ↔ HasGap (1 + δ) := by
  constructor
  · intro hp
    by_contra hn
    apply not_le_of_gt hp
    apply csSup_le (show (widths δ).Nonempty from ⟨0, Set.mem_insert _ _⟩)
    rintro w (rfl | ⟨g, lo, hi, gap, _⟩)
    · exact le_rfl
    · exact (hn ⟨g, lo, hi, gap⟩).elim
  · rintro ⟨g, lo, hi, gap⟩
    exact lt_of_lt_of_le (width_range gap.1 gap.2.1).1
      (le_csSup (widths_bdd δ) (Or.inr ⟨g, lo, hi, gap, rfl⟩))

end Checks

/-! ### Two sufficient inputs for Theorem 1.1

The following two propositions isolate analytical work still required.
Neither is proved here. The reduction below checks how the comparison
and the scale of a constructed gap imply the claims about the supremum.
-/

/-- Input from the proposed construction. The parameter b is the squared
central frequency after any common rescaling. The endpoints are expressed
in squared frequencies to avoid a choice of units. -/
def ScaledWindows : Prop :=
  ∃ t₀ K : ℝ, 0 < t₀ ∧ 0 < K ∧ ∀ δ : ℝ, 0 < δ →
    let t := t₀ * min 1 δ ^ 8
    let η := t ^ 22 / (24 * K)
    ∃ (g : Geometry) (lo hi b : ℝ),
      Cubic g ∧ Polyhedral g ∧ CompleteGap g (binary g (1 + δ)) lo hi ∧
        0 < b ∧ lo ^ 2 = b * (1 - η) ∧ hi ^ 2 = b * (1 + η)

/-- Input from the free versus perturbed magnetic eigenvalue comparison.
At every free frequency s there is a mode somewhere in the indicated
closed interval. This statement does not assume a choice of band index. -/
def FrequencyComparison : Prop :=
  ∀ (g : Geometry) (ρ : ℝ), 1 < ρ → ∀ s : ℝ, 0 < s →
    ∃ ω ∈ Set.Icc (s / ρ) s, ∃ k E H D, Mode g (binary g ρ) ω k E H D

theorem ScaledWindows.existence (h : ScaledWindows) : PolyhedralExistence := by
  obtain ⟨t₀, K, _, _, build⟩ := h
  intro ρ hρ
  have hw := build (ρ - 1) (sub_pos.mpr hρ)
  rw [show 1 + (ρ - 1) = ρ by ring] at hw
  obtain ⟨g, lo, hi, b, hc, hp, gap, _⟩ := hw
  exact ⟨g, lo, hi, hc, hp, gap⟩

theorem width_of_squared_window {lo hi b η : ℝ} (hl : 0 < lo) (hh : lo < hi)
    (h₁ : lo ^ 2 = b * (1 - η)) (h₂ : hi ^ 2 = b * (1 + η)) :
    η ≤ width lo hi := by
  have hpos : 0 < hi ^ 2 + lo ^ 2 :=
    add_pos (sq_pos_of_pos (hl.trans hh)) (sq_pos_of_pos hl)
  have hs : 0 < hi + lo := add_pos (hl.trans hh) hl
  calc
    η = (hi ^ 2 - lo ^ 2) / (hi ^ 2 + lo ^ 2) := by
      rw [eq_div_iff hpos.ne', h₁, h₂]
      ring
    _ ≤ width lo hi := by
      rw [width, div_le_div_iff₀ hpos hs]
      linarith only [mul_nonneg (sub_nonneg.mpr hh.le) (sq_nonneg (hi - lo))]

theorem ScaledWindows.lower (h : ScaledWindows) :
    ∃ c : ℝ, 0 < c ∧ ∀ δ : ℝ, 0 < δ → c * min 1 δ ^ 176 ≤ gSup δ := by
  obtain ⟨t₀, K, ht, hK, build⟩ := h
  refine ⟨t₀ ^ 22 / (24 * K), div_pos (pow_pos ht _) (mul_pos (by norm_num) hK), ?_⟩
  intro δ hδ
  obtain ⟨g, lo, hi, b, _, _, gap, _, h₁, h₂⟩ := build δ hδ
  calc
    t₀ ^ 22 / (24 * K) * min 1 δ ^ 176 =
        (t₀ * min 1 δ ^ 8) ^ 22 / (24 * K) := by
      rw [mul_pow, ← pow_mul, div_mul_eq_mul_div]
    _ ≤ width lo hi := width_of_squared_window gap.1 gap.2.1 h₁ h₂
    _ ≤ gSup δ := le_csSup (widths_bdd δ) (Or.inr ⟨g, lo, hi, gap, rfl⟩)

theorem FrequencyComparison.upper (h : FrequencyComparison) (δ : ℝ) (hδ : 0 < δ) :
    gSup δ ≤ 2 * δ / (2 + δ) := by
  have hd : 0 < 2 + δ := by linarith
  apply csSup_le (show (widths δ).Nonempty from ⟨0, Set.mem_insert _ _⟩)
  rintro w (rfl | ⟨g, lo, hi, gap, rfl⟩)
  · exact (div_pos (mul_pos (by norm_num) hδ) hd).le
  have hr : 1 < 1 + δ := by linarith
  have hp : 0 < 1 + δ := zero_lt_one.trans hr
  have hbound : hi ≤ (1 + δ) * lo := by
    by_contra! hb
    obtain ⟨s, hs, hs'⟩ := exists_between hb
    obtain ⟨ω, ⟨hw, hw'⟩, k, E, H, D, mode⟩ :=
      h g _ hr s ((mul_pos hp gap.1).trans hs)
    have hlow : lo < s / (1 + δ) := (lt_div_iff₀ hp).mpr (by rwa [mul_comm])
    exact gap.2.2 ω ⟨hlow.trans_le hw, hw'.trans_lt hs'⟩ k E H D mode
  have hs := add_pos (gap.1.trans gap.2.1) gap.1
  rw [width, div_le_div_iff₀ hs hd]
  linarith only [hbound]

/-- Conditional assembly, including the uniformity of c with respect to δ.
The two inputs are explicit arguments and remain to be established. -/
theorem candidate_of_windows_and_comparison (hw : ScaledWindows)
    (hc : FrequencyComparison) : Candidate := by
  obtain ⟨c, hpos, bound⟩ := hw.lower
  exact ⟨hw.existence, c, hpos, fun δ hδ => ⟨bound δ hδ, hc.upper δ hδ⟩⟩

end Bandgap.Maxwell
