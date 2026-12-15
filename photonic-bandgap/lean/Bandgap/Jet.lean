import Mathlib.Data.Fintype.Prod
import Mathlib.LinearAlgebra.Pi
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Topology.Algebra.Ring.Real
import Mathlib.Tactic.Ring
import Mathlib.LinearAlgebra.Span.Basic
import Mathlib.Data.Fintype.Pi

/-!
# Real coordinates for the two-factor returns (§§2–3)

For a real wavevector `q ≠ 0`, the projector is
`P(q) = q qᵀ / (∑ i, qᵢ²)`. We use **monomial coefficients**, with no
factorials, in the homogeneous expansion of `P(q+zp)`. Multiplying through
by the quadratic denominator gives the three-term recursion below. The
domain `Exp d` enforces total degree exactly `d`. Inside the recursion only
indices of positive multiplicity may be removed. Each *distinct* variable
contributes once, even if its multiplicity is larger than one.

`J` implements the paper's even/odd formulas for symmetric `C = A + iB`.
For odd orders the stored coordinates are the coefficients after removing
the factor `i`. Rational expressions are totalized by Lean at `q = 0`;
only nonzero wavevectors are physically meaningful.
-/

noncomputable section
namespace Bandgap.Jet

abbrev Vec := Fin 3 → ℝ
abbrev Mat := Fin 3 → Vec

/-- Real and imaginary parts of the complex symmetric amplitude. -/
structure Carrier where
  A : Mat
  B : Mat
  symmA : ∀ i j, A i j = A j i
  symmB : ∀ i j, B i j = B j i

def Carrier.conj (c : Carrier) : Carrier :=
  ⟨c.A, -c.B, c.symmA, fun i j => congrArg Neg.neg (c.symmB i j)⟩

abbrev Exp (d : ℕ) := {a : Fin 3 → Fin (d+1) // (∑ i, (a i).val) = d}
abbrev Entry (d : ℕ) :=
  {ij : Fin 3 × Fin 3 // if d % 2 = 0 then ij.1 ≤ ij.2 else ij.1 < ij.2}
abbrev E (d : ℕ) := Exp d → Entry d → ℝ

def target : E 0 := fun _ ij => if ij.val.1 = ij.val.2 then 1 else 0

def normSq (q : Vec) : ℝ := ∑ i, q i ^ 2

theorem normSq_pos {q : Vec} (hq : q ≠ 0) : 0 < normSq q := by
  obtain ⟨i, hi⟩ := Function.ne_iff.mp hq
  exact Finset.sum_pos' (fun k _ => sq_nonneg (q k))
    ⟨i, Finset.mem_univ _, sq_pos_of_ne_zero hi⟩

theorem normSq_smul (q : Vec) (r : ℝ) : normSq (r • q) = r^2 * normSq q := by
  simp [normSq, Pi.smul_apply, smul_eq_mul, mul_pow, Finset.mul_sum]

abbrev Multi := Fin 3 → ℕ

def dec (a : Multi) (k : Fin 3) : Multi := fun t => if t = k then a t - 1 else a t

/-- Multiplication by the linear denominator term `2 q·p`. -/
def linear (q : Vec) (a : Multi) (u : Multi → ℝ) : ℝ :=
  ∑ k, if 0 < a k then 2 * q k * u (dec a k) else 0

/-- Multiplication by the quadratic denominator term `p·p`. -/
def quadratic (a : Multi) (u : Multi → ℝ) : ℝ :=
  ∑ k, if 2 ≤ a k then u (dec (dec a k) k) else 0

/-- Quadratic numerator `pᵢ pⱼ`, only present at order two. -/
def diagTerm (n : ℕ) (i j : Fin 3) (a : Multi) : ℝ :=
  if n = 0 ∧ 0 < a i ∧ 0 < dec a i j then 1 else 0

/-- Coefficient recursion for `[z^d p^a] P(q+zp)ᵢⱼ` when `∑ a = d`. -/
def X (q : Vec) (i j : Fin 3) : ℕ → Multi → ℝ
  | 0, _ => q i * q j / normSq q
  | 1, a => ((if 0 < a i then q j else 0) + (if 0 < a j then q i else 0)
             - linear q a (X q i j 0)) / normSq q
  | n+2, a => (diagTerm n i j a - linear q a (X q i j (n+1))
                - quadratic a (X q i j n)) / normSq q

/-- The real multiplier of `Xₖₗ` in the entry `(i,j)`. -/
def multiplier (d : ℕ) (c : Carrier) (i j k l : Fin 3) : ℝ :=
  if d % 2 = 0 then c.A i k * c.A l j + c.B i k * c.B l j
  else c.B i k * c.A l j - c.A i k * c.B l j

def J (d : ℕ) (q : Vec) (c : Carrier) : E d := fun a ij =>
  ∑ k, ∑ l, multiplier d c ij.val.1 ij.val.2 k l * X q k l d (fun t => (a.val t).val)

theorem J_conj_odd (d : ℕ) (hd : d % 2 ≠ 0) (q : Vec) (c : Carrier) :
    J d q c.conj = -J d q c := by
  funext a ij
  simp only [J, Pi.neg_apply, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun l _ => ?_))
  simp only [multiplier, hd, if_false, Carrier.conj, Pi.neg_apply]
  ring

/-- Degree-wise spanning over real nonzero wavevectors and complex symmetric amplitudes. -/
def spans (d : ℕ) : Prop :=
  Submodule.span ℝ (Set.range (fun p : {q : Vec // q ≠ 0} × Carrier =>
    J d p.1.val p.2)) = ⊤

/-- In odd degrees, the span condition alone excludes a separating functional. -/
theorem negative_odd (d : ℕ) (hd : d % 2 ≠ 0) (hspan : spans d)
    (g : E d →ₗ[ℝ] ℝ) (hg : g ≠ 0) : ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, g (J d q c) < 0 := by
  by_contra h
  have hn (q : Vec) (hq : q ≠ 0) (c : Carrier) : 0 ≤ g (J d q c) :=
    le_of_not_gt (fun he => h ⟨q, hq, c, he⟩)
  apply hg
  apply LinearMap.ext_on_range hspan
  rintro ⟨⟨q, hq⟩, c⟩
  change g (J d q c) = 0
  have hp := hn q hq c.conj
  rw [J_conj_odd d hd, map_neg] at hp
  exact le_antisymm (neg_nonneg.mp hp) (hn q hq c)

private theorem linear_smul (q : Vec) (r s : ℝ) (a : Multi) (u : Multi → ℝ) :
    linear (r • q) a (fun b => s * u b) = r * s * linear q a u := by
  unfold linear
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  simp only [Pi.smul_apply, smul_eq_mul]
  split <;> ring

private theorem quadratic_smul (s : ℝ) (a : Multi) (u : Multi → ℝ) :
    quadratic a (fun b => s * u b) = s * quadratic a u := by
  unfold quadratic
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  split <;> ring

private theorem diagTerm_smul (r : ℝ) (n : ℕ) (i j : Fin 3) (a : Multi) :
    diagTerm n i j a = (r^n)⁻¹ * diagTerm n i j a := by
  by_cases hn : n = 0 <;> simp [diagTerm, hn]

theorem X_smul (q : Vec) (i j : Fin 3) {r : ℝ} (hr : 0 < r) (d : ℕ) :
    X (r • q) i j d = fun a => (r^d)⁻¹ * X q i j d a := by
  have h0 : X (r • q) i j 0 = fun a => (r^0)⁻¹ * X q i j 0 a := by
    funext a
    simp only [X, Pi.smul_apply, smul_eq_mul, normSq_smul, pow_zero, inv_one, one_mul]
    rw [show r * q i * (r * q j) = r^2 * (q i * q j) by ring,
      mul_div_mul_left _ _ (pow_ne_zero 2 hr.ne')]
  induction d using Nat.twoStepInduction with
  | zero => exact h0
  | one =>
    funext a
    rw [X.eq_2 (r • q) i j a, X.eq_2 q i j a, h0, linear_smul, normSq_smul]
    simp only [Pi.smul_apply, smul_eq_mul, pow_zero, inv_one, mul_one, pow_one]
    rw [← mul_ite_zero, ← mul_ite_zero, ← mul_add, ← mul_sub, sq r, mul_assoc r r,
      mul_div_mul_left _ _ hr.ne']
    simp only [div_eq_mul_inv, mul_inv_rev]
    ring
  | more n h₁ h₂ =>
    funext a
    rw [X.eq_3 (r • q) i j a n, X.eq_3 q i j a n, h₁, h₂, linear_smul, quadratic_smul, normSq_smul]
    conv => lhs; arg 1; arg 1; arg 1; rw [diagTerm_smul r]
    have cancel : r * (r^(n+1))⁻¹ = (r^n)⁻¹ := by
      rw [pow_succ, mul_inv_rev, ← mul_assoc, mul_inv_cancel₀ hr.ne', one_mul]
    rw [cancel, ← mul_sub, ← mul_sub, pow_add]
    simp only [div_eq_mul_inv, mul_inv_rev]
    ring

/-- Exact scaling for every degree, with one common scalar for all entries. -/
theorem J_smul (d : ℕ) (q : Vec) (c : Carrier) {r : ℝ} (hr : 0 < r) :
    J d (r • q) c = (r^d)⁻¹ • J d q c := by
  funext a ij
  simp only [J, X_smul q _ _ hr, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun l _ => ?_))
  ring

theorem X_swap (q : Vec) (i j : Fin 3) (d : ℕ) : X q i j d = X q j i d := by
  have h0 : X q i j 0 = X q j i 0 := by
    funext a
    rw [X.eq_1 q i j a, X.eq_1 q j i a, mul_comm]
  induction d using Nat.twoStepInduction with
  | zero => exact h0
  | one =>
    funext a
    rw [X.eq_2 q i j a, X.eq_2 q j i a, h0, add_comm]
  | more n h₁ h₂ =>
    funext a
    have hs : diagTerm n i j a = diagTerm n j i a := by
      by_cases hij : i = j
      · rw [hij]
      · simp [diagTerm, dec, hij, Ne.symm hij, and_comm, and_left_comm, and_assoc]
    rw [X.eq_3 q i j a n, X.eq_3 q j i a n, h₁, h₂, hs]

private theorem sum_cont {q : Vec} {f : Vec → Fin 3 → ℝ}
    (h : ∀ i, ContinuousAt (fun x => f x i) q) :
    ContinuousAt (fun x => ∑ i, f x i) q :=
  tendsto_finset_sum _ (fun i _ => h i)

private theorem linear_cont {q : Vec} (a : Multi) {f : Vec → Multi → ℝ}
    (h : ∀ b, ContinuousAt (fun x => f x b) q) :
    ContinuousAt (fun x => linear x a (f x)) q := by
  unfold linear
  refine sum_cont (fun i => ?_)
  by_cases hi : 0 < a i
  · simp only [hi, if_true]
    exact (continuousAt_const.mul (continuous_apply i).continuousAt).mul (h _)
  · simp only [hi, if_false]
    exact continuousAt_const

private theorem quadratic_cont {q : Vec} (a : Multi) {f : Vec → Multi → ℝ}
    (h : ∀ b, ContinuousAt (fun x => f x b) q) :
    ContinuousAt (fun x => quadratic a (f x)) q := by
  unfold quadratic
  refine sum_cont (fun i => ?_)
  by_cases hi : 2 ≤ a i
  · simp only [hi, if_true]
    exact h _
  · simp only [hi, if_false]
    exact continuousAt_const

theorem continuousAt_X {q : Vec} (hq : q ≠ 0) (i j : Fin 3) (d : ℕ) :
    ∀ a, ContinuousAt (fun x => X x i j d a) q := by
  have hu : ContinuousAt normSq q := by
    unfold normSq
    exact sum_cont (fun k => (continuous_apply k).continuousAt.pow 2)
  have hn := (normSq_pos hq).ne'
  have h0 : ∀ a, ContinuousAt (fun x => X x i j 0 a) q := by
    intro a
    simp only [X]
    exact ((continuous_apply i).continuousAt.mul (continuous_apply j).continuousAt).div hu hn
  induction d using Nat.twoStepInduction with
  | zero => exact h0
  | one =>
    intro a
    have hc (k l : Fin 3) : ContinuousAt (fun x : Vec => if 0 < a k then x l else 0) q := by
      by_cases hk : 0 < a k
      · simp only [hk, if_true]
        exact (continuous_apply l).continuousAt
      · simp only [hk, if_false]
        exact continuousAt_const
    rw [show (fun x => X x i j 1 a) = _ from funext (fun x => X.eq_2 x i j a)]
    exact (((hc i j).add (hc j i)).sub (linear_cont a h0)).div hu hn
  | more n h₁ h₂ =>
    intro a
    rw [show (fun x => X x i j (n+2) a) = _ from funext (fun x => X.eq_3 x i j a n)]
    exact ((continuousAt_const.sub (linear_cont a h₂)).sub (quadratic_cont a h₁)).div hu hn

theorem continuousAt_J (d : ℕ) {q : Vec} (hq : q ≠ 0) (c : Carrier) :
    ContinuousAt (fun x => J d x c) q := by
  refine continuousAt_pi' (fun a => continuousAt_pi' (fun ij => ?_))
  unfold J
  refine sum_cont (fun k => sum_cont (fun l => ?_))
  exact continuousAt_const.mul (continuousAt_X hq k l d _)

end Bandgap.Jet
