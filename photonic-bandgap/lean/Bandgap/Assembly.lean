import Bandgap.Fields
import Bandgap.Weights

/-!
# Use one right inverse at every spatial point

Given the polynomial identification of the return columns and of the
remaining residual, the positive solution and right inverse from §3
supply the single, momentum-independent field required in each step of §2.
The result treats pointwise fields, without any norm or regularity claims.
-/

noncomputable section
namespace Bandgap.Assembly
open Fields Matching

abbrev Momentum := ℕ → ℝ

variable {X : Type} {K M D : ℕ}
  (δ : ℕ → (X → Matrix3) → (X → Matrix3)) (hδ : ∀ i, δ i 0 = 0)
  (dat : Momentum → Data (X → Matrix3) K M)
  (c : Fin K → Bandgap.Weights.Space D)
  (ev : Momentum → ℕ → Bandgap.Weights.Space D →ₗ[ℝ] Matrix3)

/-- Each column is the evaluation of the same joint coefficient vector
at every momentum. Only the required degrees of a residual need agree.
This is the still-open symbol identification and symmetry step. -/
structure PolynomialData : Prop where
  columns : ∀ p d, d ≤ D → ∀ j x,
    column (fields δ hδ p) (dat p) d j x = ev p d (c j)
  initial : ∀ p d, d ≤ D → ∀ x,
    (if d = 0 then (dat p).minusI x else 0) + ev p d (Bandgap.Weights.goal D) = 0
  residual : ∀ b, 0 < b → b ≤ D → ∀ w, Ready (fields δ hδ) dat D b w →
    ∃ y : X → Bandgap.Weights.Space D, ∀ p d, d+b ≤ D → ∀ x,
      B (fields δ hδ p) (dat p) w (d+b) d x + ev p d (y x) = 0

theorem evaluate (h : PolynomialData δ hδ dat c ev) (u : Fin K → X → ℝ)
    (p : Momentum) (d : ℕ) (hd : d ≤ D) (x : X) :
    combine (fields δ hδ p) (dat p) d u x = ev p d (Cone.combine c (fun j => u j x)) := by
  rw [combine, total_at, Cone.combine_apply, map_sum]
  refine Finset.sum_congr rfl ?_
  intro i _
  change u i x • column (fields δ hδ p) (dat p) d i x = _
  rw [h.columns p d hd, map_smul]

theorem solve (h : PolynomialData δ hδ dat c ev)
    (pos : Cone.Realizes c (Bandgap.Weights.goal D)) :
    CanMatch (fields δ hδ) dat D := by
  obtain ⟨w₀, R, hw₀, hsum, hr, _⟩ := pos
  intro b hb w hready
  by_cases hz : b = 0
  · subst b
    refine ⟨fun j _ => w₀ j, fun _ _ j _ => hw₀ j, ?_⟩
    intro p d hd
    funext x
    rw [Pi.add_apply, evaluate δ hδ dat c ev h _ p d (by omega), hsum,
      Nat.add_zero, B_initial, Pi.zero_apply]
    simpa only [ite_apply, Pi.zero_apply] using h.initial p d (by omega) x
  · obtain ⟨y, hy⟩ := h.residual b (Nat.pos_of_ne_zero hz) hb w hready
    refine ⟨fun j x => R (y x) j, fun he => (hz he).elim, ?_⟩
    intro p d hd
    funext x
    rw [Pi.add_apply, evaluate δ hδ dat c ev h _ p d (by omega), Pi.zero_apply]
    change _ + ev p d (Cone.combine c (R (y x))) = 0
    rw [hr]
    exact hy p d hd x

/-- The same coefficient fields solve all orders and all momenta. -/
theorem eliminate (h : PolynomialData δ hδ dat c ev)
    (pos : Cone.Realizes c (Bandgap.Weights.goal D)) :
    ∃ w : Matching.Weights (Fin K) (X → ℝ), (∀ j x, 0 < w j 0 x) ∧
      ∀ p k d, k ≤ D → E (fields δ hδ p) (dat p) w k d = 0 := by
  obtain ⟨w, hp, he⟩ := finite_matching _ _ (solve δ hδ dat c ev h pos)
  exact ⟨w, hp 0, he⟩

end Bandgap.Assembly
