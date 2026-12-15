import Mathlib.Analysis.NormedSpace.HahnBanach.Separation
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Operator.BoundedLinearMaps
import Mathlib.Tactic.Linarith

/-!
# From dual sign tests to stable positive weights

This is the finite-dimensional part of the positive-weights argument in §3.
The columns can have arbitrary labels. The input is a sign condition on linear
functionals, so no properties of the specific grating tensors are assumed here.
The finite selection admits small simultaneous perturbations. This permits
approximation of the chosen labels before applying a common rescaling.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace Bandgap.Cone

variable {E ι J : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- A dual obstruction to interior realizability must be negative on some column. -/
def Separates (c : ι → E) (t : E) : Prop :=
  ∀ f : E →ₗ[ℝ] ℝ, f ≠ 0 → f t ≤ 0 → ∃ i, f (c i) < 0

/-- To test the quotient by the target line, it suffices to test functionals
vanishing on the target. A nonnegative mass functional fixes the orientation.
Zero-mass columns are allowed. -/
theorem of_projected (c : ι → E) (t : E) (τ : E →ₗ[ℝ] ℝ)
    (ht : τ t = 1) (hn : ∀ i, 0 ≤ τ (c i)) (hp : ∃ i, 0 < τ (c i))
    (h : ∀ f : E →ₗ[ℝ] ℝ, f ≠ 0 → f t = 0 → ∃ i, f (c i) < 0) :
    Separates c t := by
  intro f hf hft
  by_cases hg : f - f t • τ = 0
  · have he := sub_eq_zero.mp hg
    have hne : f t ≠ 0 := by
      intro hz
      exact hf (he.trans (by rw [hz, zero_smul]))
    obtain ⟨i, hi⟩ := hp
    refine ⟨i, ?_⟩
    calc
      f (c i) = f t * τ (c i) := DFunLike.congr_fun he (c i)
      _ < 0 := mul_neg_of_neg_of_pos (lt_of_le_of_ne hft hne) hi
  · obtain ⟨i, hi⟩ := h _ hg (by simp [ht])
    simp only [LinearMap.sub_apply, LinearMap.smul_apply, smul_eq_mul] at hi
    exact ⟨i, (sub_neg.mp hi).trans_le (mul_nonpos_of_nonpos_of_nonneg hft (hn i))⟩

/-- A common surjective linear change of coordinates transports the sign test.
For clearing denominators it can scale each homogeneous block differently. -/
theorem Separates.map {c : ι → E} {t : E} (h : Separates c t)
    (L : E →ₗ[ℝ] E) (hL : Function.Surjective L) :
    Separates (L ∘ c) (L t) := by
  intro f hf hft
  have hne : f.comp L ≠ 0 := by
    intro hz
    apply hf
    ext x
    obtain ⟨y, rfl⟩ := hL x
    exact DFunLike.congr_fun hz y
  exact h _ hne hft

section Finite

variable [Fintype J]

/-- The synthesis matrix, represented by its columns. -/
def combine (c : J → E) : (J → ℝ) →ₗ[ℝ] E where
  toFun w := ∑ i, w i • c i
  map_add' := by
    intro x y
    simp only [Pi.add_apply, add_smul, Finset.sum_add_distrib]
  map_smul' := by
    intro a x
    simp only [RingHom.id_apply, Pi.smul_apply, smul_smul, Finset.smul_sum, smul_eq_mul]

theorem combine_apply (c : J → E) (w : J → ℝ) :
    combine c w = ∑ i, w i • c i := rfl

private theorem combine_single [DecidableEq J] (c : J → E) (i : J) :
    combine c (Pi.single i 1) = c i := by
  rw [combine_apply, Finset.sum_eq_single i]
  · simp
  · intro j _ hji
    simp [Pi.single_eq_of_ne hji]
  · simp

/-- Positive normalized weights, a linear right inverse and a single affine
choice of strictly positive weights solving every nearby target. -/
def Realizes (c : J → E) (t : E) : Prop :=
  ∃ (w : J → ℝ) (R : E →ₗ[ℝ] (J → ℝ)),
    (∀ i, 0 < w i) ∧ combine c w = t ∧ Function.RightInverse R (combine c) ∧
    ∀ᶠ y in 𝓝 t, (∀ i, 0 < (w + R (y - t)) i) ∧ combine c (w + R (y - t)) = y

theorem Realizes.span {c : J → E} {t : E} (h : Realizes c t) :
    Submodule.span ℝ (Set.range c) = ⊤ := by
  obtain ⟨_, R, _, _, hR, _⟩ := h
  apply top_unique
  intro y _
  rw [← hR y, combine_apply]
  exact Submodule.sum_mem _ fun i _ =>
    Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_range_self i))

private theorem onto (c : J → E) (t : E) (h : Separates c t) :
    LinearMap.range (combine c) = ⊤ := by
  classical
  by_contra hn
  obtain ⟨f, hf, hker⟩ :=
    (LinearMap.range (combine c)).exists_le_ker_of_lt_top (lt_top_iff_ne_top.mpr hn)
  have hz (i : J) : f (c i) = 0 :=
    LinearMap.mem_ker.mp (hker ⟨Pi.single i 1, combine_single c i⟩)
  rcases le_total (f t) 0 with hle | hge
  · obtain ⟨i, hi⟩ := h f hf hle
    exact (hz i).not_lt hi
  · obtain ⟨i, hi⟩ := h (-f) (neg_ne_zero.mpr hf) (by simpa using hge)
    simp [hz i] at hi

private theorem orthant_open : IsOpen {w : J → ℝ | ∀ i, 0 < w i} := by
  rw [Set.setOf_forall]
  exact isOpen_iInter_of_finite fun i => isOpen_lt continuous_const (continuous_apply i)

omit [Fintype J] in
private theorem orthant_convex : Convex ℝ {w : J → ℝ | ∀ i, 0 < w i} := by
  intro x hx y hy a b ha hb hab i
  change 0 < a * x i + b * y i
  rcases ha.eq_or_lt with rfl | ha'
  · simpa [show b = 1 by simpa using hab] using hy i
  · exact add_pos_of_pos_of_nonneg (mul_pos ha' (hx i)) (mul_nonneg hb (hy i).le)

variable [FiniteDimensional ℝ E]

/-- The image of the strict positive orthant is open because the matrix is
onto. Separating a point outside this image gives a forbidden functional. -/
private theorem positive_solution (c : J → E) (t : E) (h : Separates c t) :
    t ∈ combine c '' {w : J → ℝ | ∀ i, 0 < w i} := by
  classical
  by_contra ht
  have ho := (combine c).isOpenMap_of_finiteDimensional
    (LinearMap.range_eq_top.mp (onto c t h)) _ orthant_open
  obtain ⟨f, hf⟩ := geometric_hahn_banach_point_open
    (orthant_convex.linear_image (combine c)) ho ht
  have hlt (w : J → ℝ) (hw : ∀ i, 0 < w i) : f t < f (combine c w) :=
    hf _ ⟨w, hw, rfl⟩
  have h1 := hlt 1 (fun _ => one_pos)
  have hne : f.toLinearMap ≠ 0 := by
    intro hz
    change f.toLinearMap t < f.toLinearMap (combine c 1) at h1
    simp [hz] at h1
  have hft : f t ≤ 0 := by
    by_contra! hpos
    have hp := hpos.trans h1
    have he := hlt ((f t / f (combine c 1)) • (1 : J → ℝ)) (by
      intro i
      simpa using div_pos hpos hp)
    rw [map_smul, map_smul, smul_eq_mul, div_mul_cancel₀ _ hp.ne'] at he
    exact lt_irrefl _ he
  obtain ⟨i, hi⟩ := h f.toLinearMap hne hft
  change f (c i) < 0 at hi
  let a := (f t - f (combine c 1)) / f (c i)
  have ha : 0 < a := div_pos_of_neg_of_neg (sub_neg.mpr h1) hi
  have he := hlt (1 + a • (Pi.single i 1 : J → ℝ)) (by
    intro j
    by_cases hj : j = i
    · subst j
      simpa using add_pos one_pos ha
    · simp [Pi.single_eq_of_ne hj])
  rw [map_add, map_smul, combine_single, map_add, map_smul, smul_eq_mul,
    show a * f (c i) = f t - f (combine c 1) from div_mul_cancel₀ _ hi.ne] at he
  linarith

/-- Positivity at the target persists locally along the affine section. -/
theorem Realizes.of_right_inverse {c : J → E} {t : E} {w : J → ℝ}
    {R : E →ₗ[ℝ] (J → ℝ)} (hw : ∀ i, 0 < w i) (he : combine c w = t)
    (hR : Function.RightInverse R (combine c)) : Realizes c t := by
  refine ⟨w, R, hw, he, hR, ?_⟩
  have hc : Continuous (fun y => w + R (y - t)) :=
    continuous_const.add (R.continuous_of_finiteDimensional.comp
      (continuous_id.sub continuous_const))
  have hopen := orthant_open.preimage hc
  have hmem : t ∈ (fun y => w + R (y - t)) ⁻¹' {w : J → ℝ | ∀ i, 0 < w i} := by
    simpa using hw
  filter_upwards [hopen.mem_nhds hmem] with y hy
  exact ⟨hy, by rw [map_add, he, hR (y - t), add_sub_cancel]⟩

theorem finite_realizes (c : J → E) (t : E) (h : Separates c t) :
    Realizes c t := by
  obtain ⟨w, hw, he⟩ := positive_solution c t h
  obtain ⟨R, hr⟩ := (combine c).exists_rightInverse_of_surjective (onto c t h)
  have hR : Function.RightInverse R (combine c) := fun x => DFunLike.congr_fun hr x
  exact Realizes.of_right_inverse hw he hR

/-- The rescaled columns admit the same base weights and a transported
right inverse. For a target-preserving rescaling, rewrite `L t = t`. -/
theorem Realizes.map {c : J → E} {t : E} (h : Realizes c t)
    (L : E →ₗ[ℝ] E) (hL : Function.Surjective L) :
    Realizes (L ∘ c) (L t) := by
  obtain ⟨w, R, hw, he, hR, _⟩ := h
  obtain ⟨S, hs⟩ := L.exists_rightInverse_of_surjective (LinearMap.range_eq_top.mpr hL)
  have hc (x : J → ℝ) : combine (L ∘ c) x = L (combine c x) := by
    simp only [combine_apply, Function.comp_apply, map_sum, map_smul]
  apply Realizes.of_right_inverse (w := w) (R := R.comp S) hw
  · rw [hc, he]
  · intro y
    rw [hc, LinearMap.comp_apply, hR (S y)]
    exact DFunLike.congr_fun hs y

end Finite

variable [FiniteDimensional ℝ E]

/-- By homogeneity only the closed half of the dual unit sphere is needed. -/
private def tests (t : E) : Set (E →L[ℝ] ℝ) :=
  Metric.sphere 0 1 ∩ {f | f t ≤ 0}

private theorem compact_tests (t : E) : IsCompact (tests t) :=
  (isCompact_sphere _ _).inter_right
    (isClosed_le (continuous_id.clm_apply continuous_const) continuous_const)

private theorem test_iff (c : ι → E) (t : E) :
    Separates c t ↔ ∀ f ∈ tests t, ∃ i, f (c i) < 0 := by
  constructor
  · rintro h f ⟨hf, hft⟩
    have hne : f.toLinearMap ≠ 0 := by
      intro hz
      have he : f = 0 := by
        ext x
        exact DFunLike.congr_fun hz x
      simp [he, Metric.mem_sphere] at hf
    exact h _ hne hft
  · intro h f hf hft
    let g : E →L[ℝ] ℝ := ⟨f, f.continuous_of_finiteDimensional⟩
    have hg : g ≠ 0 := by
      intro hz
      apply hf
      ext x
      exact DFunLike.congr_fun hz x
    have hn := norm_pos_iff.mpr hg
    have hu : ‖g‖⁻¹ • g ∈ tests t := by
      constructor
      · rw [Metric.mem_sphere, dist_zero_right]
        refine (norm_smul ‖g‖⁻¹ g).trans ?_
        rw [Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hn), inv_mul_cancel₀ hn.ne']
      · change ‖g‖⁻¹ * f t ≤ 0
        exact mul_nonpos_of_nonneg_of_nonpos (inv_pos.mpr hn).le hft
    obtain ⟨i, hi⟩ := h _ hu
    change ‖g‖⁻¹ * f (c i) < 0 at hi
    exact ⟨i, neg_of_mul_neg_right hi (inv_pos.mpr hn).le⟩

/-- The sign condition is open under simultaneous changes of the columns.
The topology is pointwise, so only finitely many columns need be controlled. -/
theorem isOpen_separates (t : E) : IsOpen {c : ι → E | Separates c t} := by
  let U : Set ((ι → E) × (E →L[ℝ] ℝ)) := {p | ∃ i, p.2 (p.1 i) < 0}
  have ho : IsOpen U := by
    unfold U
    rw [Set.setOf_exists]
    exact isOpen_iUnion fun i => isOpen_lt
      (continuous_snd.clm_apply ((continuous_apply i).comp continuous_fst)) continuous_const
  rw [isOpen_iff_forall_mem_open]
  intro c hc
  have hsub : ({c} : Set (ι → E)) ×ˢ tests t ⊆ U := by
    rintro ⟨d, f⟩ ⟨(hd : d = c), hf⟩
    subst d
    exact (test_iff c t).mp hc f hf
  obtain ⟨u, v, hu, _, hcu, hv, huv⟩ :=
    generalized_tube_lemma isCompact_singleton (compact_tests t) ho hsub
  refine ⟨u, ?_, hu, hcu (Set.mem_singleton c)⟩
  intro d hd
  exact (test_iff d t).mpr fun f hf => huv (a := (d, f)) ⟨hd, hv hf⟩

/-- A single finite selection and one uniform tolerance suffice. Every family
in that tolerance has a positive solution and a linear right inverse. -/
theorem finite_robust (c : ι → E) (t : E) (h : Separates c t) :
    ∃ (s : Finset ι) (ε : ℝ), 0 < ε ∧
      ∀ d : s → E, (∀ i, ‖d i - c i‖ < ε) → Separates d t := by
  let U := fun i => {f : E →L[ℝ] ℝ | f (c i) < 0}
  have ho : ∀ i, IsOpen (U i) := fun _ =>
    isOpen_lt (continuous_id.clm_apply continuous_const) continuous_const
  have hcov : tests t ⊆ ⋃ i, U i := fun f hf => Set.mem_iUnion.mpr ((test_iff c t).mp h f hf)
  obtain ⟨s, hs⟩ := (compact_tests t).elim_finite_subcover U ho hcov
  let b : s → E := fun i => c i
  have hb : Separates b t := by
    apply (test_iff b t).mpr
    intro f hf
    obtain ⟨i, hi, hm⟩ := Set.mem_iUnion₂.mp (hs hf)
    exact ⟨⟨i, hi⟩, hm⟩
  obtain ⟨ε, hε, he⟩ := Metric.isOpen_iff.mp (isOpen_separates (ι := s) t) b hb
  refine ⟨s, ε, hε, ?_⟩
  intro d hd
  apply he
  rw [Metric.mem_ball, dist_eq_norm, pi_norm_lt_iff hε]
  exact hd

/-- A finite, strictly positive spanning representation of the prescribed target. -/
theorem positive_weights (c : ι → E) (t : E) (h : Separates c t) :
    ∃ s : Finset ι, Realizes (fun i : s => c i) t := by
  obtain ⟨s, ε, hε, hs⟩ := finite_robust c t h
  refine ⟨s, finite_realizes _ _ (hs (fun i => c i) ?_)⟩
  intro i
  simpa using hε

end Bandgap.Cone
