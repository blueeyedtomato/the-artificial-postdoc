import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finset.Max
import Mathlib.Data.Real.Archimedean
import Mathlib.LinearAlgebra.Pi

/-!
# Separating simultaneous degrees by changing the radius

This is the scaling argument of §3.3. Take the reciprocal radius to be
a positive integer `r`. The degree-`d` column scales by `r^d`. A single
choice of column with negative top coefficient then works at a large
enough `r`. The per-degree sign conditions are hypotheses of this result.
-/

namespace Bandgap.Scaling

variable {D : ℕ}

/-- A negative leading coefficient forces a negative value at a positive
integer. The degree bound may exceed the actual degree, including when
the polynomial is constant. -/
theorem negative_at_nat (a : Fin (D + 1) → ℝ) (k : Fin (D + 1))
    (hk : a k < 0) (htop : ∀ d, k < d → a d = 0) :
    ∃ r : ℕ, 0 < r ∧ (∑ d, (r : ℝ) ^ d.val * a d) < 0 := by
  let S := Finset.univ.erase k
  let B := ∑ d ∈ S, |a d|
  obtain ⟨r, hr⟩ := exists_nat_gt (max 1 (B / -a k))
  have h1 : 1 ≤ (r : ℝ) := (le_max_left _ _).trans hr.le
  have hrpos : 0 < (r : ℝ) := zero_lt_one.trans_le h1
  have hB : B < (r : ℝ) * -a k :=
    (div_lt_iff₀ (neg_pos.mpr hk)).mp ((le_max_right _ _).trans_lt hr)
  have htotal : B + (r : ℝ) * a k < 0 := by
    rw [mul_neg] at hB
    rwa [← sub_neg_eq_add, sub_neg]
  -- Multiply by one extra factor of r to avoid subtracting one from k.
  have hterm (d : Fin (D + 1)) (hd : d ∈ S) :
      (r : ℝ) * ((r : ℝ) ^ d.val * a d) ≤ (r : ℝ) ^ k.val * |a d| := by
    rcases lt_or_gt_of_ne (Finset.mem_erase.mp hd).1 with hlt | hgt
    · rw [← mul_assoc, ← pow_succ']
      exact (mul_le_mul_of_nonneg_left (le_abs_self _) (pow_nonneg hrpos.le _)).trans
        (mul_le_mul_of_nonneg_right (pow_le_pow_right₀ h1 (Nat.succ_le_of_lt hlt))
          (abs_nonneg _))
    · simp [htop d hgt]
  refine ⟨r, Nat.cast_pos.mp hrpos, lt_of_mul_lt_mul_left ?_ hrpos.le⟩
  calc
    (r : ℝ) * (∑ d, (r : ℝ) ^ d.val * a d)
        = (∑ d ∈ S, (r : ℝ) * ((r : ℝ) ^ d.val * a d)) +
            (r : ℝ) ^ k.val * ((r : ℝ) * a k) := by
          rw [← Finset.sum_erase_add _ _ (Finset.mem_univ k), mul_add,
            Finset.mul_sum, mul_left_comm (r : ℝ) ((r : ℝ) ^ k.val)]
    _ ≤ (r : ℝ) ^ k.val * (B + (r : ℝ) * a k) := by
          rw [mul_add, show B = ∑ d ∈ S, |a d| from rfl, Finset.mul_sum]
          exact add_le_add (Finset.sum_le_sum hterm) le_rfl
    _ < 0 := mul_neg_of_pos_of_neg (pow_pos hrpos _) htotal
    _ = (r : ℝ) * 0 := (mul_zero _).symm

variable {ι : Type*} {E : Fin (D + 1) → Type*}
    [∀ d, AddCommMonoid (E d)] [∀ d, Module ℝ (E d)]

/-- Combine the sign conditions for individual degrees. At degree zero
the test functional must vanish on `t`. At all other degrees the test
is unrestricted because that component of `Pi.single 0 t` is zero. -/
theorem separate (c : ι → ∀ d, E d) (t : E 0)
    (h : ∀ d (g : E d →ₗ[ℝ] ℝ), g ≠ 0 →
      g ((Pi.single 0 t : ∀ d, E d) d) = 0 → ∃ i, g (c i d) < 0)
    (f : (∀ d, E d) →ₗ[ℝ] ℝ) (hf : f ≠ 0) (ht : f (Pi.single 0 t) = 0) :
    ∃ i, ∃ r : ℕ, 0 < r ∧ f (fun d => (r : ℝ) ^ d.val • c i d) < 0 := by
  classical
  let g := fun d => f.comp (LinearMap.single ℝ E d)
  let S := Finset.univ.filter (fun d => g d ≠ 0)
  have hS : S.Nonempty := by
    by_contra hn
    apply hf
    apply LinearMap.pi_ext'
    intro d
    rw [LinearMap.zero_comp]
    by_contra hd
    exact hn ⟨d, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hd⟩⟩
  obtain ⟨k, hk, hmax⟩ := S.exists_max_image id hS
  have htk : g k ((Pi.single 0 t : ∀ d, E d) k) = 0 := by
    by_cases h0 : k = 0
    · subst k
      rw [Pi.single_eq_same]
      exact ht
    · rw [Pi.single_eq_of_ne h0, map_zero]
  obtain ⟨i, hi⟩ := h k (g k) (Finset.mem_filter.mp hk).2 htk
  have htop (d) (hd : k < d) : g d (c i d) = 0 := by
    have hz : g d = 0 := by
      by_contra hn
      exact not_le_of_gt hd (hmax d (Finset.mem_filter.mpr ⟨Finset.mem_univ _, hn⟩))
    rw [hz, LinearMap.zero_apply]
  obtain ⟨r, hr, hneg⟩ := negative_at_nat (fun d => g d (c i d)) k hi htop
  refine ⟨i, r, hr, ?_⟩
  let x := fun d => (r : ℝ) ^ d.val • c i d
  change f x < 0
  rw [← Finset.univ_sum_single x, map_sum]
  change (∑ d, g d ((r : ℝ) ^ d.val • c i d)) < 0
  simpa only [map_smul, smul_eq_mul] using hneg

/-- If the family contains the scaled columns, the separating witness
is an original family member. The radius used for wavevectors is `1/r`. -/
theorem separate_of_homogeneous (c : ι → ∀ d, E d) (t : E 0)
    (hscale : ∀ i (r : ℕ), 0 < r → ∃ j, ∀ d, c j d = (r : ℝ) ^ d.val • c i d)
    (h : ∀ d (g : E d →ₗ[ℝ] ℝ), g ≠ 0 →
      g ((Pi.single 0 t : ∀ d, E d) d) = 0 → ∃ i, g (c i d) < 0)
    (f : (∀ d, E d) →ₗ[ℝ] ℝ) (hf : f ≠ 0) (ht : f (Pi.single 0 t) = 0) :
    ∃ i, f (c i) < 0 := by
  obtain ⟨i, r, hr, hneg⟩ := separate c t h f hf ht
  obtain ⟨j, hj⟩ := hscale i r hr
  refine ⟨j, ?_⟩
  rw [funext hj]
  exact hneg

end Bandgap.Scaling
