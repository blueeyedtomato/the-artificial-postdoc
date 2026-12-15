import Bandgap.Dual
import Bandgap.Magic
import Bandgap.SecondOrder
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# Alternative reduction for degrees at least three

This is a proposed shortcut, separate from the rotation argument in §3.
A slab integral in wavevector space would do two jobs. Generic normals
detect any nonzero functional, and normals on the quadratic zero set
exclude a nonzero one-signed response. The integral formula itself is
an explicit, unproved hypothesis. See Proof-map.md.
-/

noncomputable section
open MeasureTheory
namespace Bandgap.Moments
open Jet

def slab (n : Vec) : Set Vec := {q | 1 < dot n q ∧ dot n q < 2}

theorem slab_open (n : Vec) : IsOpen (slab n) := by
  have h : Continuous (dot n) := by
    unfold dot
    exact continuous_finset_sum _ (fun i _ => continuous_const.mul (continuous_apply i))
  exact isOpen_Ioo.preimage h

theorem slab_ne {n q : Vec} (h : q ∈ slab n) : q ≠ 0 := by
  intro he
  have hh := h.1
  norm_num [he, dot] at hh

abbrev Test (d : ℕ) := (Exp d → ℝ) →ₗ[ℝ] ℝ

def response (d : ℕ) (g : Test d) (v w q : Vec) : ℝ :=
  g (scalar d q v w)

theorem continuous_response (d : ℕ) (g : Test d) (v w n : Vec) :
    ContinuousOn (response d g v w) (slab n) := by
  intro q hq
  have h : ContinuousAt (fun x => scalar d x v w) q := by
    refine continuousAt_pi' (fun a => ?_)
    unfold scalar
    refine tendsto_finset_sum _ (fun i _ => tendsto_finset_sum _ (fun j _ => ?_))
    exact continuousAt_const.mul (continuousAt_X (slab_ne hq) i j d _)
  exact (g.continuous_of_finiteDimensional.continuousAt.comp h).continuousWithinAt

/-- Open analytic input. The factor `c` can depend on the degree and normal.
The measure is three-dimensional Lebesgue measure. The factorials in
`symbol` agree with the monomial conventions for `Jet.X`. -/
def SlabIdentity (d : ℕ) : Prop :=
  ∀ n : Vec, n ≠ 0 → ∃ c : ℝ, c ≠ 0 ∧ ∀ (v w : Vec) (g : Test d),
    IntegrableOn (response d g v w) (slab n) volume ∧
    (∫ q in slab n, response d g v w q) = c * (quad v w n * symbol d g n)

/-- The slab transform detects any nonzero test. -/
theorem detects {d : ℕ} (h : SlabIdentity d) (v w : Vec)
    (ht : ∃ n, quad v w n ≠ 0) (g : Test d) (hg : g ≠ 0) :
    ∃ q : Vec, q ≠ 0 ∧ response d g v w q ≠ 0 := by
  obtain ⟨n, hn, he⟩ := exists_symbol d g hg v w ht
  obtain ⟨c, hc, hi⟩ := h n hn
  have hne : (∫ q in slab n, response d g v w q) ≠ 0 := by
    rw [(hi v w g).2]
    exact mul_ne_zero hc he
  by_contra hvan
  apply hne
  have hz : response d g v w =ᵐ[volume.restrict (slab n)] 0 := by
    filter_upwards [ae_restrict_mem (slab_open n).measurableSet] with q hq
    exact Classical.byContradiction (fun hq' => hvan ⟨q, slab_ne hq, hq'⟩)
  rw [integral_congr_ae hz]
  simp

theorem scalar_sign {d : ℕ} (h : SlabIdentity d) (v : Vec) (hv : v ≠ 0)
    (cover : ∀ q : Vec, q ≠ 0 → ∃ n : Vec,
      n ≠ 0 ∧ quad v v n = 0 ∧ 1 < dot n q ∧ dot n q < 2) :
    scalarNegative d v := by
  intro g hg
  obtain ⟨q, hq, he⟩ := detects h v v (self_test v hv) g hg
  obtain ⟨n, hn, hz, hmem⟩ := cover q hq
  obtain ⟨c, _, hi⟩ := h n hn
  obtain ⟨hint, heq⟩ := hi v v g
  rw [hz, zero_mul, mul_zero] at heq
  by_contra hnn
  have hnonneg : 0 ≤ᵐ[volume.restrict (slab n)] response d g v v := by
    filter_upwards [ae_restrict_mem (slab_open n).measurableSet] with x hx
    exact le_of_not_gt (fun hx' => hnn ⟨x, slab_ne hx, hx'⟩)
  have hae := (setIntegral_eq_zero_iff_of_nonneg_ae hnonneg hint).mp heq
  exact he (Measure.eqOn_open_of_ae_eq hae (slab_open n)
    (continuous_response d g v v n) continuousOn_const hmem)

theorem sign {d : ℕ} (h : SlabIdentity d) : Weights.Negative d := by
  by_cases hd : d % 2 = 0
  · apply even_of_axes d hd
    · intro i
      exact scalar_sign h _ (unitVec_ne i) (unit_magic i)
    · intro i j hij
      have hv : unitVec i + unitVec j ≠ 0 := by
        intro he
        have h0 := congrFun he i
        simp [unitVec, hij] at h0
      exact scalar_sign h _ hv (pair_magic i j hij)
  · apply negative_odd d hd
    apply odd_of_axes d hd
    intro i j hij
    by_contra hlt
    obtain ⟨g, hg, hk⟩ := Submodule.exists_le_ker_of_lt_top _ (lt_top_iff_ne_top.mpr hlt)
    obtain ⟨q, hq, hne⟩ := detects h _ _ (cross_test i j hij) g hg
    exact hne (LinearMap.mem_ker.mp (hk (Submodule.subset_span ⟨⟨q, hq⟩, rfl⟩)))

/-- A second route to the general theorem. No rotation input here.
The integral formula at each degree at least three is still required. -/
theorem of_slab_identities (D : ℕ) (h : ∀ d, 3 ≤ d → d ≤ D → SlabIdentity d) :
    Weights.PositiveWeights D := by
  apply Weights.of_signs
  intro d hd hle
  rcases (show d = 1 ∨ d = 2 ∨ 3 ≤ d by omega) with rfl | rfl | h3
  · exact Jet.negative_odd 1 (by decide) FirstOrder.first_span
  · exact SecondOrder.negative_two
  · exact sign (h _ h3 hle)

end Bandgap.Moments
