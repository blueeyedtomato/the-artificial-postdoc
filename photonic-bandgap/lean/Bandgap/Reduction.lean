import Bandgap.Weights
import Bandgap.SecondOrder
import Bandgap.Averaging
import Bandgap.JetSpan
import Bandgap.Invariants

/-!
# What remains of Lemma 3.1

`Inputs` lists two mathematical obligations. They are *not* axioms.
The first concerns the scalar rational function in §3.1. The second
identifies the actual dual action and differentiation pairing in §3.2.
In particular it does not postulate a sign, a cone, or a positive weight.
-/

noncomputable section
namespace Bandgap.Reduction
open Jet
open Invariants (Axis Sym)

abbrev RealLabel := {q : Vec // q ≠ 0} × {c : Carrier // c.B = 0}

def realColumn (d : ℕ) (p : RealLabel) : E d := J d p.1.val p.2.val

def axisLabel (A : Sym) : RealLabel :=
  (⟨fun i => if i = 2 then 1 else 0, by
    intro he
    have h := congrFun he 2
    simp at h⟩, ⟨⟨A.atIndex, 0, A.atIndex_comm, fun _ _ => rfl⟩, rfl⟩)

/-- The invariant dual tensor and its exact pairing on columns at e₃.
The normalization includes all factorials in the derivative pairing.
The represented polynomial must have a nonzero entry somewhere off the origin. -/
def Represents (n : ℕ) (F : E (2*n+2) →ₗ[ℝ] ℝ) : Prop :=
  ∃ H : (Axis → ℝ) → Sym, Invariants.RayLaw (2*n+2) H ∧
    (∃ (u : Axis → ℝ) (r : ℝ) (i j : Axis),
      Invariants.normSq u = 1 ∧ 0 < r ∧ (H (fun k => r * u k)).entry i j ≠ 0) ∧
    ∀ A : Sym, F (realColumn (2*n+2) (axisLabel A)) =
      Invariants.test n (H Invariants.e₃).xx
        ((H Invariants.e₃).zz - (H Invariants.e₃).xx) A

/-- Intended action: SO(3) rotates the polynomial variable and both matrix
indices. One must exhibit the action on the stored coordinates and check
that the invariant functionals have exactly the representation above. -/
def RotationInput (n : ℕ) : Prop :=
  ∃ (G : Type) (_ : Group G) (_ : TopologicalSpace G),
    IsTopologicalGroup G ∧ CompactSpace G ∧
    ∃ ρ : G →* Module.End ℝ (E (2*n+2)),
      (∀ x, Continuous fun g => ρ g x) ∧
      (∀ g i, ∃ j, ρ g (realColumn (2*n+2) i) = realColumn (2*n+2) j) ∧
      (∀ F : E (2*n+2) →ₗ[ℝ] ℝ, F ≠ 0 →
        (∀ g x, F (ρ g x) = F x) → Represents n F)

theorem even (n : ℕ) (hs : scalarSpans (2*n+2)) (hr : RotationInput n) :
    Weights.Negative (2*n+2) := by
  obtain ⟨G, grp, top, continuousGroup, compact, ρ, hc, hp, hF⟩ := hr
  have hspan := realSpans_of_even (2*n+2) (by omega) hs
  intro f hf
  have hi : ∀ F : E (2*n+2) →ₗ[ℝ] ℝ, F ≠ 0 → F 0 = 0 →
      (∀ g x, F (ρ g x) = F x) → ∃ i, F (realColumn (2*n+2) i) < 0 := by
    intro F hne _ hinv
    obtain ⟨H, hH, hn, hpair⟩ := hF F hne hinv
    obtain ⟨A, ha⟩ := Invariants.negative_invariant n H hH hn
    exact ⟨axisLabel A, (hpair A).trans_lt ha⟩
  obtain ⟨i, h⟩ := Averaging.separate ρ hc (realColumn (2*n+2)) hspan hp 0
    (fun _ => map_zero _) hi f hf (map_zero _)
  exact ⟨i.1.val, i.1.property, i.2.val, h⟩

/-- The exact two families of open inputs in the general-order reduction. -/
structure Inputs (D : ℕ) : Prop where
  scalar : ∀ d, 3 ≤ d → d ≤ D → scalarSpans d
  rotations : ∀ n, 1 ≤ n → 2*n+2 ≤ D → RotationInput n

theorem positive_weights (D : ℕ) (h : Inputs D) : Weights.PositiveWeights D := by
  apply Weights.of_signs
  intro d hd hle
  rcases (show d = 1 ∨ d = 2 ∨ 3 ≤ d by omega) with rfl | rfl | h3
  · exact negative_odd 1 (by decide) FirstOrder.first_span
  · exact SecondOrder.negative_two
  have hs := h.scalar d h3 hle
  by_cases he : d % 2 = 0
  · obtain ⟨n, rfl⟩ : ∃ n, d = 2*n+2 := ⟨d/2-1, by omega⟩
    exact even n hs (h.rotations n (by omega) hle)
  · exact negative_odd d he (spans_of_odd d he hs)

/-- The truncation used in the paper (N = 90). No enumeration of carriers. -/
theorem order_ninety (h : Inputs 88) : Weights.PositiveWeights 88 :=
  positive_weights 88 h

end Bandgap.Reduction
