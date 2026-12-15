import Bandgap.Jet
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.LinearAlgebra.Pi
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sets

/-!
# The degree-zero step in the positive-weights argument (§3.3)

At degree zero every real rank-one positive matrix occurs, even at one
fixed wavevector. Testing a functional on the coordinate vectors and their
pairwise sums and differences suffices to rule out a nonnegative functional
vanishing on the identity. For orientation of the target line, one diagonal
entry suffices because the family contains a column with that entry positive.
-/

noncomputable section

namespace Bandgap.Jet

private def mono : Exp 0 := ⟨0, by simp⟩

private def first : Entry 0 := ⟨(0, 0), by simp⟩

/-- Evaluation at the first diagonal entry of the constant coefficient. -/
def mass : E 0 →ₗ[ℝ] ℝ where
  toFun x := x mono first
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

theorem mass_target : mass target = 1 := by
  change (if (0 : Fin 3) = 0 then (1 : ℝ) else 0) = 1
  exact if_pos rfl

/-- This diagonal entry is the sum of two squares divided by the squared norm. -/
theorem mass_nonneg (q : Vec) (c : Carrier) : 0 ≤ mass (J 0 q c) := by
  have hm : mass (J 0 q c) =
      ((∑ k, c.A 0 k * q k) ^ 2 + (∑ k, c.B 0 k * q k) ^ 2) / normSq q := by
    change (∑ k, ∑ l, multiplier 0 c 0 0 k l * (q k * q l / normSq q)) = _
    simp only [sq, ← Finset.sum_add_distrib, div_eq_mul_inv, Finset.sum_mul, Finset.mul_sum]
    refine Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun l _ => ?_))
    simp only [multiplier, Nat.zero_mod, if_true]
    rw [c.symmA l 0, c.symmB l 0]
    ring
  rw [hm]
  exact div_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _))
    (Finset.sum_nonneg (fun _ _ => sq_nonneg _))

private def axis (i : Fin 3) : Vec := fun j => if j = i then 1 else 0

private theorem axis_ne : axis 0 ≠ 0 := by
  intro h
  have := congrFun h 0
  simp [axis] at this

/-- Upper-triangle coordinates of the matrix vvᵀ. -/
def rankOne (v : Vec) : E 0 := fun _ ij => v ij.val.1 * v ij.val.2

/-- A real symmetric matrix with first column v. -/
private def starCarrier (v : Vec) : Carrier where
  A i j := if i = 0 then v j else if j = 0 then v i else 0
  B := 0
  symmA i j := by
    by_cases hi : i = 0 <;> by_cases hj : j = 0 <;> simp [hi, hj]
  symmB _ _ := rfl

private theorem realize (v : Vec) : J 0 (axis 0) (starCarrier v) = rankOne v := by
  have hn : normSq (axis 0) = 1 := by
    simp [normSq, axis, ite_pow]
  funext a ij
  unfold J
  rw [Finset.sum_eq_single 0]
  · rw [Finset.sum_eq_single 0]
    · by_cases hi : ij.val.1 = 0 <;>
        simp [multiplier, starCarrier, X, hn, rankOne, axis, hi]
    · intro l _ hl
      simp [X, axis, hl]
    · simp
  · intro k _ hk
    simp [X, axis, hk]
  · simp

/-- The entire rank-one family is realized at one fixed nonzero wavevector. -/
theorem all_rank_one : ∃ q : Vec, q ≠ 0 ∧ ∀ v : Vec, ∃ c : Carrier, J 0 q c = rankOne v :=
  ⟨axis 0, axis_ne, fun v => ⟨starCarrier v, realize v⟩⟩

theorem mass_pos : ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, 0 < mass (J 0 q c) := by
  refine ⟨axis 0, axis_ne, starCarrier (axis 0), ?_⟩
  rw [realize]
  change 0 < axis 0 0 * axis 0 0
  simp [axis]

private def slot (ij : Entry 0) : E 0 :=
  fun _ kl => axis ij.val.1 kl.val.1 * axis ij.val.2 kl.val.2

private theorem slot_apply (ij kl : Entry 0) (a : Exp 0) :
    slot ij a kl = if kl = ij then 1 else 0 := by
  rcases ij with ⟨⟨i, j⟩, hij⟩
  rcases kl with ⟨⟨k, l⟩, hkl⟩
  by_cases h : k = i <;> simp [slot, axis, h]

private theorem decompose (x : E 0) : x = ∑ ij, (x mono ij) • slot ij := by
  funext a kl
  have ha : a = mono := Subtype.ext (funext fun _ => Subsingleton.elim (α := Fin 1) _ _)
  subst a
  simp [Finset.sum_apply, slot_apply, mul_ite]

private theorem sum_axes : (∑ i, rankOne (axis i)) = target := by
  funext a ij
  simp [Finset.sum_apply, rankOne, axis, ite_mul, target, eq_comm]

/-- Polarization isolates an upper-triangular matrix entry. -/
private theorem offdiag (f : E 0 →ₗ[ℝ] ℝ)
    (hn : ∀ v, 0 ≤ f (rankOne v)) (hd : ∀ i, f (rankOne (axis i)) = 0)
    (ij : Entry 0) : f (slot ij) = 0 := by
  rcases ij with ⟨⟨i, j⟩, h⟩
  have hij : i ≤ j := by simpa using h
  rcases hij.eq_or_lt with rfl | hlt
  · exact hd i
  let ij : Entry 0 := ⟨(i, j), h⟩
  have cross (kl : Entry 0) : axis j kl.val.1 * axis i kl.val.2 = 0 := by
    have hkl : kl.val.1 ≤ kl.val.2 := by simpa using kl.property
    by_cases he : kl.val.1 = j
    · rw [he] at hkl
      simp [axis, (hlt.trans_le hkl).ne']
    · simp [axis, he]
  have hp : rankOne (axis i + axis j) =
      rankOne (axis i) + rankOne (axis j) + slot ij := by
    funext a kl
    simp only [rankOne, Pi.add_apply, slot, ij]
    rw [add_mul, mul_add, mul_add, cross]
    ring
  have hm : rankOne (axis i - axis j) =
      rankOne (axis i) + rankOne (axis j) - slot ij := by
    funext a kl
    simp only [rankOne, Pi.sub_apply, Pi.add_apply, slot, ij]
    rw [sub_mul, mul_sub, mul_sub, cross]
    ring
  apply le_antisymm
  · have hneg := hn (axis i - axis j)
    rw [hm, map_sub, map_add, hd, hd, zero_add, zero_sub, neg_nonneg] at hneg
    exact hneg
  · have hpos := hn (axis i + axis j)
    rw [hp, map_add, map_add, hd, hd, zero_add, zero_add] at hpos
    exact hpos

/-- There is no nonzero degree-zero separator annihilating the identity. -/
theorem separate_zero (f : E 0 →ₗ[ℝ] ℝ) (hf : f ≠ 0) (ht : f target = 0) :
    ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, f (J 0 q c) < 0 := by
  obtain ⟨q, hq, hh⟩ := all_rank_one
  refine ⟨q, hq, ?_⟩
  by_contra h
  have hn (v) : 0 ≤ f (rankOne v) := by
    obtain ⟨c, hc⟩ := hh v
    rw [← hc]
    exact le_of_not_gt (fun hn => h ⟨c, hn⟩)
  rw [← sum_axes, map_sum] at ht
  have hd (i) : f (rankOne (axis i)) = 0 :=
    (Finset.sum_eq_zero_iff_of_nonneg (fun i _ => hn (axis i))).mp ht i (Finset.mem_univ _)
  apply hf
  apply LinearMap.ext
  intro x
  rw [LinearMap.zero_apply, decompose x, map_sum]
  simp [map_smul, offdiag f hn hd]

end Bandgap.Jet
