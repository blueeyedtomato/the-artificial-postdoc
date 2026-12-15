import Bandgap.Residues
import Mathlib.Topology.Algebra.Ring.Real
import Mathlib.Data.Real.Archimedean
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Simultaneous approximation by integer vectors with a common denominator

For each finite label, round `k q` down and add a label-specific fractional
offset between zero and one. After division by `k`, each coordinate differs
by less than `1/k`. Clearing the denominator preserves separation up to sign,
even if several target vectors coincide.
-/

noncomputable section
open Filter Topology

namespace Bandgap.Lattice
open Residues

abbrev IntVec := Fin 3 → ℤ
abbrev Vec := Fin 3 → ℝ

def castVec (z : IntVec) : Vec := fun a => (z a : ℝ)

variable {ι : Type} [Fintype ι]

def grid (ι : Type) [Fintype ι] (k : ℕ) : ℝ :=
  (modulus (Fintype.card ι) : ℝ) * k

theorem modulus_pos (n : ℕ) : (0 : ℝ) < (modulus n : ℝ) := by
  have h : 0 < modulus n := by unfold modulus; omega
  exact_mod_cast h

theorem grid_pos (ι : Type) [Fintype ι] {k : ℕ} (hk : 0 < k) :
    0 < grid ι k :=
  mul_pos (modulus_pos _) (Nat.cast_pos.mpr hk)

def rounded (q : ι → Vec) (k : ℕ) (i : ι) : IntVec :=
  fun a => code (Fintype.equivFin ι i) ⌊(k : ℝ) * q i a⌋

def Separated (z : ι → IntVec) : Prop :=
  (∀ i, z i ≠ 0) ∧ Function.Injective z ∧ (∀ i j, z i ≠ -z j)

theorem separated (q : ι → Vec) (k : ℕ) : Separated (rounded q k) := by
  refine ⟨fun i h => ne_zero (Fintype.equivFin ι i) ⌊(k : ℝ) * q i 0⌋ (congrFun h 0),
    fun i j h => (Fintype.equivFin ι).injective ?_, ?_⟩
  · exact recover (a := ⌊(k : ℝ) * q i 0⌋) (b := ⌊(k : ℝ) * q j 0⌋) (congrFun h 0)
  · intro i j h
    exact ne_neg (Fintype.equivFin ι i) (Fintype.equivFin ι j)
      ⌊(k : ℝ) * q i 0⌋ ⌊(k : ℝ) * q j 0⌋ (congrFun h 0)

def approxVec (q : ι → Vec) (k : ℕ) (i : ι) : Vec :=
  (grid ι k)⁻¹ • castVec (rounded q k i)

theorem clear (q : ι → Vec) {k : ℕ} (hk : 0 < k) (i : ι) :
    grid ι k • approxVec q k i = castVec (rounded q k i) := by
  rw [approxVec, smul_smul, mul_inv_cancel₀ (grid_pos ι hk).ne', one_smul]

private theorem error {n : ℕ} (i : Fin n) (x : ℝ) {k : ℕ} (hk : 0 < k)
    {ε : ℝ} (h : 1 < ε * (k : ℝ)) :
    |((modulus n : ℝ) * k)⁻¹ * (code i ⌊(k : ℝ) * x⌋ : ℝ) - x| < ε := by
  have h₁ : (0 : ℝ) < (i.val : ℝ) + 1 := by exact_mod_cast (bounds i).1
  have h₂ : (i.val : ℝ) + 1 < (modulus n : ℝ) := by exact_mod_cast (bounds i).2
  have hm := modulus_pos n
  have hmk := mul_pos hm (Nat.cast_pos.mpr hk : (0 : ℝ) < k)
  have hl := mul_lt_mul_of_pos_left (Int.lt_floor_add_one ((k : ℝ) * x)) hm
  have hu := mul_le_mul_of_nonneg_left (Int.floor_le ((k : ℝ) * x)) hm.le
  have he := mul_lt_mul_of_pos_left h hm
  rw [code, Int.cast_add, Int.cast_add, Int.cast_natCast, Int.cast_one, Int.cast_mul]
  rw [abs_lt, lt_sub_iff_add_lt, sub_lt_iff_lt_add, lt_inv_mul_iff₀ hmk, inv_mul_lt_iff₀ hmk]
  constructor <;> linarith only [h₁, h₂, hl, hu, he]

theorem converges (q : ι → Vec) (i : ι) :
    Tendsto (fun k => approxVec q k i) atTop (𝓝 (q i)) := by
  refine tendsto_pi_nhds.mpr (fun a => Metric.tendsto_nhds.mpr ?_)
  intro ε hε
  obtain ⟨K, hK⟩ := exists_nat_gt (1 / ε)
  filter_upwards [eventually_gt_atTop 0, eventually_ge_atTop K] with k hk hk'
  rw [Real.dist_eq]
  have h : 1 < ε * (k : ℝ) := by
    rw [mul_comm, ← div_lt_iff₀ hε]
    exact hK.trans_le (Nat.cast_le.mpr hk')
  exact error (Fintype.equivFin ι i) (q i a) hk h

end Bandgap.Lattice
