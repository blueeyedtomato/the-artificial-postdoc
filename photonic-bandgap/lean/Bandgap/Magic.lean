import Bandgap.JetSpan
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Explicit normals for the quadratic angular factor

For a coordinate direction or the sum of two distinct coordinate
directions, the cone `quad v v n = 0` contains a basis of three integer
vectors. At least one has nonzero pairing with any given nonzero `q`.
Scale this normal to put the pairing strictly inside the interval (1,2).
These are algebraic facts about the angular factor alone.
-/

noncomputable section
namespace Bandgap.Moments
open Jet

def dot (v q : Vec) : ℝ := ∑ i, v i * q i

def quad (v w n : Vec) : ℝ := 3 * dot v n * dot w n - dot v w * dot n n

theorem dot_unit (i : Fin 3) (q : Vec) : dot (unitVec i) q = q i := by
  simp [dot, unitVec, ite_mul]

theorem dot_smul_left (r : ℝ) (v q : Vec) : dot (r • v) q = r * dot v q := by
  simp [dot, mul_assoc, Finset.mul_sum]

theorem dot_smul_right (r : ℝ) (v q : Vec) : dot v (r • q) = r * dot v q := by
  simp [dot, mul_left_comm, Finset.mul_sum]

theorem dot_add_left (u v q : Vec) : dot (u + v) q = dot u q + dot v q := by
  simp [dot, add_mul, Finset.sum_add_distrib]

theorem quad_smul (r : ℝ) (v w n : Vec) :
    quad v w (r • n) = r ^ 2 * quad v w n := by
  unfold quad
  rw [dot_smul_right, dot_smul_right, dot_smul_right, dot_smul_left]
  ring

theorem self_test (v : Vec) (hv : v ≠ 0) : ∃ n : Vec, quad v v n ≠ 0 := by
  have h : 0 < dot v v := by simpa [normSq, dot, sq] using normSq_pos hv
  refine ⟨v, ?_⟩
  rw [show quad v v v = 2 * (dot v v)^2 by unfold quad; ring]
  exact (mul_pos zero_lt_two (pow_pos h _)).ne'

theorem cross_test (i j : Fin 3) (hij : i ≠ j) :
    ∃ n : Vec, quad (unitVec i) (unitVec j) n ≠ 0 := by
  refine ⟨unitVec i + unitVec j, ?_⟩
  simp only [quad, dot_unit, Pi.add_apply]
  norm_num [unitVec, hij, hij.symm]

private def frame (i j k : Fin 3) (x y z : ℝ) : Vec :=
  x • unitVec i + y • unitVec j + z • unitVec k

private theorem dot_frame (i j k : Fin 3) (x y z : ℝ) (q : Vec) :
    dot (frame i j k x y z) q = x * q i + y * q j + z * q k := by
  simp only [frame, dot_add_left, dot_smul_left, dot_unit]

private theorem detect (i j k : Fin 3) (v q : Vec)
    (hn : ¬ ∃ n : Vec, quad v v n = 0 ∧ dot n q ≠ 0)
    (x y z : ℝ) (h : quad v v (frame i j k x y z) = 0) :
    x * q i + y * q j + z * q k = 0 := by
  rw [← dot_frame]
  by_contra h'
  exact hn ⟨_, h, h'⟩

private theorem vanish (i j k : Fin 3) (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k)
    (q : Vec) (hi : q i = 0) (hj : q j = 0) (hk : q k = 0) : q = 0 := by
  have exhaust : ∀ a b c t : Fin 3, a ≠ b → a ≠ c → b ≠ c → t = a ∨ t = b ∨ t = c :=
    by decide
  funext t
  rcases exhaust i j k t hij hik hjk with rfl | rfl | rfl
  · exact hi
  · exact hj
  · exact hk

private theorem rescale (v q : Vec) (h : ∃ n : Vec, quad v v n = 0 ∧ dot n q ≠ 0) :
    ∃ n : Vec, n ≠ 0 ∧ quad v v n = 0 ∧ 1 < dot n q ∧ dot n q < 2 := by
  obtain ⟨n, hn, hq⟩ := h
  let r : ℝ := (3 / 2) / dot n q
  have hd : dot (r • n) q = 3 / 2 := by
    rw [dot_smul_left]
    exact div_mul_cancel₀ _ hq
  refine ⟨r • n, ?_, ?_, ?_, ?_⟩
  · intro hz
    rw [hz] at hd
    norm_num [dot] at hd
  · rw [quad_smul, hn, mul_zero]
  · rw [hd]; norm_num
  · rw [hd]; norm_num

/-- Three sign patterns suffice for each coordinate vector. -/
theorem unit_magic (i : Fin 3) (q : Vec) (hq : q ≠ 0) :
    ∃ n : Vec, n ≠ 0 ∧ quad (unitVec i) (unitVec i) n = 0 ∧
      1 < dot n q ∧ dot n q < 2 := by
  have extend : ∀ a : Fin 3, ∃ b c : Fin 3, a ≠ b ∧ a ≠ c ∧ b ≠ c := by decide
  obtain ⟨j, k, hij, hik, hjk⟩ := extend i
  have he (x y z : ℝ) :
      quad (unitVec i) (unitVec i) (frame i j k x y z) =
        3 * x * x - (x * x + y * y + z * z) := by
    simp only [quad, dot_unit, dot_frame]
    simp [frame, unitVec, hij, hik, hjk, hij.symm, hik.symm, hjk.symm]
  apply rescale
  by_contra hn
  have a := detect i j k _ q hn 1 1 1 (by rw [he]; norm_num)
  have b := detect i j k _ q hn 1 (-1) 1 (by rw [he]; norm_num)
  have c := detect i j k _ q hn 1 1 (-1) (by rw [he]; norm_num)
  exact hq (vanish i j k hij hik hjk q (by linarith) (by linarith) (by linarith))

/-- For `eᵢ + eⱼ` use the normals (1,1,2), (1,1,−2), (7,−1,2)
in the coordinate order (i,j,k). -/
theorem pair_magic (i j : Fin 3) (hij : i ≠ j) (q : Vec) (hq : q ≠ 0) :
    ∃ n : Vec, n ≠ 0 ∧ quad (unitVec i + unitVec j) (unitVec i + unitVec j) n = 0 ∧
      1 < dot n q ∧ dot n q < 2 := by
  have extend : ∀ a b : Fin 3, ∃ c : Fin 3, a ≠ c ∧ b ≠ c := by decide
  obtain ⟨k, hik, hjk⟩ := extend i j
  have he (x y z : ℝ) :
      quad (unitVec i + unitVec j) (unitVec i + unitVec j) (frame i j k x y z) =
        3 * (x + y) * (x + y) - 2 * (x * x + y * y + z * z) := by
    simp only [quad, dot_add_left, dot_unit, dot_frame]
    simp [frame, unitVec, hij, hik, hjk, hij.symm, hik.symm, hjk.symm, one_add_one_eq_two]
  apply rescale
  by_contra hn
  have a := detect i j k _ q hn 1 1 2 (by rw [he]; norm_num)
  have b := detect i j k _ q hn 1 1 (-2) (by rw [he]; norm_num)
  have c := detect i j k _ q hn 7 (-1) 2 (by rw [he]; norm_num)
  exact hq (vanish i j k hij hik hjk q (by linarith) (by linarith) (by linarith))

end Bandgap.Moments
