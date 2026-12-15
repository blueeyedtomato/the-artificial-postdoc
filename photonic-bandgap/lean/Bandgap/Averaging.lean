import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Function.LocallyIntegrable
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# Compact group reduction for the dual sign test in §3

The action need only preserve the column set, not the labels. An obstruction
which is nonnegative on a spanning set is strictly positive at some column.
Its Haar average retains that strict sign, since every nonempty open subset
of the group has positive measure. Invariance follows from left translation.
The argument does not require a classification of invariant functionals.
-/

noncomputable section

open MeasureTheory

namespace Bandgap.Averaging

variable {G E ι : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G]
  [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- A nonzero functional nonnegative on a spanning column set can be replaced
by an invariant one. It still vanishes on each fixed vector on which the
original functional vanished. No normalization of the Haar measure is needed. -/
theorem invariant_of_nonnegative (ρ : G →* Module.End ℝ E)
    (hc : ∀ x, Continuous fun g => ρ g x)
    (c : ι → E) (hs : Submodule.span ℝ (Set.range c) = ⊤)
    (hp : ∀ g i, ∃ j, ρ g (c i) = c j)
    (f : E →ₗ[ℝ] ℝ) (hne : f ≠ 0) (hn : ∀ i, 0 ≤ f (c i)) :
    ∃ F : E →ₗ[ℝ] ℝ, F ≠ 0 ∧ (∀ i, 0 ≤ F (c i)) ∧
      (∀ g x, F (ρ g x) = F x) ∧ (∀ x, (∀ g, ρ g x = x) → f x = 0 → F x = 0) := by
  have hpos : ∃ i, 0 < f (c i) := by
    by_contra h
    apply hne
    apply LinearMap.ker_eq_top.mp
    apply top_unique
    rw [← hs]
    apply Submodule.span_le.mpr
    rintro _ ⟨i, rfl⟩
    exact LinearMap.mem_ker.mpr (le_antisymm (le_of_not_gt (fun hi => h ⟨i, hi⟩)) (hn i))
  letI : MeasurableSpace G := borel G
  letI : BorelSpace G := ⟨rfl⟩
  let μ : Measure G := Measure.haar
  let u : E → G → ℝ := fun x g => f (ρ g⁻¹ x)
  have hu (x : E) : Continuous (u x) :=
    f.continuous_of_finiteDimensional.comp ((hc x).comp continuous_inv)
  have hint (x : E) : Integrable (u x) μ :=
    (hu x).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hnn (i : ι) : 0 ≤ u (c i) := by
    intro g
    obtain ⟨j, hj⟩ := hp g⁻¹ i
    change 0 ≤ f (ρ g⁻¹ (c i))
    rw [hj]
    exact hn j
  let F : E →ₗ[ℝ] ℝ := {
    toFun := fun x => ∫ g, u x g ∂μ
    map_add' := by
      intro x y
      rw [← integral_add (hint x) (hint y)]
      simp only [u, map_add]
    map_smul' := by
      intro a x
      rw [RingHom.id_apply, ← integral_smul]
      simp only [u, map_smul] }
  refine ⟨F, ?_, ?_, ?_, ?_⟩
  · obtain ⟨i, hi⟩ := hpos
    have h1 : u (c i) 1 ≠ 0 := by simpa [u] using hi.ne'
    have hstrict : 0 < F (c i) :=
      integral_pos_of_integrable_nonneg_nonzero (hu _) (hint _) (hnn i) h1
    intro hz
    simp [hz] at hstrict
  · exact fun i => integral_nonneg (hnn i)
  · intro a x
    change (∫ g, u (ρ a x) g ∂μ) = ∫ g, u x g ∂μ
    rw [← integral_mul_left_eq_self (μ := μ) (u (ρ a x)) a]
    apply integral_congr_ae
    apply Filter.Eventually.of_forall
    intro g
    change f (ρ (a * g)⁻¹ (ρ a x)) = f (ρ g⁻¹ x)
    rw [← Module.End.mul_apply, ← map_mul, mul_inv_rev, mul_assoc, inv_mul_cancel, mul_one]
  · intro x hx hx0
    change (∫ g, f (ρ g⁻¹ x) ∂μ) = 0
    simp [hx, hx0]

/-- To force a negative value for every nonzero functional vanishing on a
fixed target, it suffices to force it for the invariant functionals. Apply
with target zero for an unrestricted sign test. -/
theorem separate (ρ : G →* Module.End ℝ E)
    (hc : ∀ x, Continuous fun g => ρ g x)
    (c : ι → E) (hs : Submodule.span ℝ (Set.range c) = ⊤)
    (hp : ∀ g i, ∃ j, ρ g (c i) = c j)
    (t : E) (ht : ∀ g, ρ g t = t)
    (hi : ∀ F : E →ₗ[ℝ] ℝ, F ≠ 0 → F t = 0 → (∀ g x, F (ρ g x) = F x) →
      ∃ i, F (c i) < 0)
    (f : E →ₗ[ℝ] ℝ) (hne : f ≠ 0) (hf : f t = 0) :
    ∃ i, f (c i) < 0 := by
  by_contra h
  have hn (i : ι) : 0 ≤ f (c i) := le_of_not_gt (fun hneg => h ⟨i, hneg⟩)
  obtain ⟨F, hF, hnn, hinv, hvan⟩ := invariant_of_nonnegative ρ hc c hs hp f hne hn
  obtain ⟨i, hneg⟩ := hi F hF (hvan t ht hf) hinv
  exact not_lt_of_ge (hnn i) hneg

end Bandgap.Averaging
