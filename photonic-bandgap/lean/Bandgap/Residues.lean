import Std

/-!
# Separate finitely many integer wavevectors, even up to sign

With `N` selected carriers, assign residues `1,…,N` modulo `2N+1`.
The first coordinate alone certifies separation. The same residue can
therefore be used in every coordinate, irrespective of rounding.
-/

namespace Bandgap.Residues

def modulus (N : Nat) : Int := 2 * (N : Int) + 1

variable {N : Nat}

def code (i : Fin N) (a : Int) : Int := ((i.val : Int) + 1) + modulus N * a

theorem bounds (i : Fin N) : 0 < (i.val : Int) + 1 ∧ (i.val : Int) + 1 < modulus N := by
  unfold modulus
  omega

theorem decode (i : Fin N) (a : Int) :
    code i a % modulus N = (i.val : Int) + 1 := by
  unfold code
  rw [Int.add_mul_emod_self_left, Int.emod_eq_of_lt (Int.le_of_lt (bounds i).1) (bounds i).2]

theorem ne_zero (i : Fin N) (a : Int) : code i a ≠ 0 := by
  intro h
  have hh := decode i a
  rw [h, Int.zero_emod] at hh
  omega

theorem recover {i j : Fin N} {a b : Int} (h : code i a = code j b) : i = j := by
  have hh := decode i a
  rw [h, decode] at hh
  omega

theorem ne_neg (i j : Fin N) (a b : Int) : code i a ≠ -code j b := by
  intro h
  have hsum : ((i.val : Int) + 1 + ((j.val : Int) + 1)) + modulus N * (a + b) = 0 := by
    rw [Int.mul_add]
    unfold code at h
    omega
  have hh := congrArg (fun x => x % modulus N) hsum
  dsimp at hh
  rw [Int.add_mul_emod_self_left,
    Int.emod_eq_of_lt (by omega) (by unfold modulus; omega)] at hh
  omega

end Bandgap.Residues
