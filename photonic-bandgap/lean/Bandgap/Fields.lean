import Bandgap.Matching
import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Complex.Module
import Mathlib.Data.Matrix.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Pointwise matrix model of the matching lemma

Here `Matching.Rules` is constructed, including the scalar square-root solve.
The top coefficient is evaluated as a matrix polynomial with no call to a
slow derivative. `matrix_step` only needs a chosen slow operator taking zero
to zero. It thus also applies to partial derivatives on smooth data. It does
not claim that arbitrary slow maps are derivations or prove the cutoff's
Taylor expansion.
-/

noncomputable section
namespace Bandgap.Fields
open Bandgap.Matching

variable {X H : Type} [Ring H] [Algebra ℝ H]

private theorem solve_root (w h m : ℝ) (hw : 0 < w) :
    Real.sqrt (w / 2) * ((h - m) / (2 * Real.sqrt (w / 2))) +
      (m + (h - m) / (2 * Real.sqrt (w / 2)) * Real.sqrt (w / 2)) = h := by
  have ht : Real.sqrt (w / 2) ≠ 0 :=
    ne_of_gt (Real.sqrt_pos.mpr (half_pos hw))
  field_simp
  ring

/-- Coefficient fields on any spatial domain X, with values in a possibly
noncommutative real algebra H. The scalar action is pointwise. -/
def fields (δ : ℕ → (X → H) → (X → H)) (hδ : ∀ i, δ i 0 = 0)
    (p : ℕ → ℝ) : Rules (X → ℝ) (X → H) where
  positive w := ∀ x, 0 < w x
  half w x := w x / 2
  root₀ w x := Real.sqrt (w x / 2)
  solve w h m x := (h x - m x) / (2 * Real.sqrt (w x / 2))
  square w hw := funext fun x => Real.mul_self_sqrt (half_pos (hw x)).le
  solve_eq w h m hw := funext fun x => solve_root (w x) (h x) (m x) (hw x)
  addZeroR := fun x => add_zero x
  zeroAdd := fun x => zero_add x
  addZero := fun x => add_zero x
  addAssoc := fun x y z => add_assoc x y z
  addSwap := fun x y z t => add_add_add_comm x y z t
  mulZero := fun x => mul_zero x
  scale r a x := r x • a x
  halve a x := (1 / 2 : ℝ) • a x
  scaleHalf := by
    intro r a
    funext x
    change (r x / 2) • a x = r x • ((1 / 2 : ℝ) • a x)
    rw [← mul_smul, mul_one_div]
  zeroScale := fun a => funext fun x => zero_smul ℝ (a x)
  scaleZero := fun r => funext fun x => smul_zero (r x)
  addScale := fun r s a => funext fun x => add_smul (r x) (s x) (a x)
  scaleAdd := fun r a b => funext fun x => smul_add (r x) (a x) (b x)
  mulScale := fun a r b => funext fun x => Algebra.mul_smul_comm (r x) (a x) (b x)
  prodScale := by
    intro r s a b
    funext x
    change (r x • a x) * (s x • b x) = (r x * s x) • (a x * b x)
    rw [Algebra.smul_mul_assoc, Algebra.mul_smul_comm, mul_smul]
  slow := δ
  fast i a x := p i • a x
  slowZero := hδ
  fastZero := fun i => funext fun _ => smul_zero (p i)
  fastScale := fun i r a => funext fun x => smul_comm (p i) (r x) (a x)

/-- Momentum monomial of a right-normal differential word. -/
def monomial (p : ℕ → ℝ) (is : List ℕ) : ℝ := (is.map p).prod

variable (δ : ℕ → (X → H) → (X → H)) (hδ : ∀ i, δ i 0 = 0) (p : ℕ → ℝ)

theorem word_at (is : List ℕ) (a : X → H) (x : X) :
    word (fields δ hδ p) is (pureCoeff a) is.length x =
      monomial p is • a x := by
  induction is with
  | nil => simp [word, pureCoeff, monomial]
  | cons i is ih =>
    rw [List.length_cons, word, letter,
        word_bound (fields δ hδ p) is (pure_bound a 0) _ (by omega),
        (fields δ hδ p).slowZero, (fields δ hδ p).zeroAdd]
    change p i • word (fields δ hδ p) is (pureCoeff a) is.length x = _
    rw [ih, ← mul_smul]
    simp [monomial]

/-- Only the words of full length d. No slow operator appears. -/
def leading {d : ℕ} (q : Block (X → H) d) (x : X) : H :=
  (q.map (fun a => if a.indices.length = d then
    monomial p a.indices • a.matrix x else 0)).sum

theorem act_at {d : ℕ} (q : Block (X → H) d) (a : X → H) (x : X) :
    act (fields δ hδ p) q (pureCoeff a) d x = leading p q x * a x := by
  induction q with
  | nil => simp [act, leading]
  | cons c q ih =>
    rw [act, Pi.add_apply, Pi.mul_apply, ih]
    unfold leading
    rw [List.map_cons, List.sum_cons, add_mul]
    by_cases he : c.indices.length = d
    · have hw := word_at δ hδ p c.indices a x
      rw [he] at hw
      rw [hw, if_pos he, Algebra.mul_smul_comm, Algebra.smul_mul_assoc]
    · have hlt : 0 + c.indices.length < d := by have := c.degree; omega
      rw [word_bound (fields δ hδ p) c.indices (pure_bound a 0) d hlt,
          Pi.zero_apply, mul_zero, if_neg he, zero_mul]

def ordered (q : Pair (X → H)) (d : ℕ) (x : X) : H :=
  q.left x * (leading p (q.inverse d) x * q.right x)

theorem principal_at (q : Pair (X → H)) (d : ℕ) (x : X) :
    principal (fields δ hδ p) q d x = ordered p q d x := by
  rw [principal, Pi.mul_apply, act_at]
  rfl

omit [Algebra ℝ H] in
theorem total_at (n : Nat) (f : Fin n → X → H) (x : X) :
    total n f x = ∑ i, f i x := by
  induction n with
  | zero => simp [total]
  | succ n ih =>
    rw [total, Pi.add_apply, ih, Fin.sum_univ_castSucc]

abbrev Matrix3 := Matrix (Fin 3) (Fin 3) ℂ

/-- The coefficient in the paper's notation, at z^(d+r+2). The last term
is an ordinary finite sum of the new scalar values times ordered matrix
products. No derivatives of those values occur. The identification of the two
`leading` matrices with the corresponding projector coefficients is separate. -/
theorem matrix_step {K M : ℕ} (D : ℕ → (X → Matrix3) → (X → Matrix3))
    (hD : ∀ i, D i 0 = 0) (T : Data (X → Matrix3) K M)
    (w : Weights (Fin K) (X → ℝ)) (hw : ∀ j x, 0 < w j 0 x)
    (d r : ℕ) (x : X) :
    E (fields D hD p) T w (d+r) d x = B (fields D hD p) T w (d+r) d x +
      ∑ j, w j r x • ((1 / 2 : ℝ) • (ordered p (T.pairs j true) d x +
        ordered p (T.pairs j false) d x)) := by
  have hp : Positive (fields D hD p) w := hw
  rw [step _ _ hp (by omega), Nat.add_sub_cancel_left, Pi.add_apply, combine, total_at]
  apply congrArg (B (fields D hD p) T w (d+r) d x + ·)
  refine Finset.sum_congr rfl ?_
  intro j _
  change w j r x • ((1 / 2 : ℝ) • principal (fields D hD p) (T.pairs j true) d x +
    (1 / 2 : ℝ) • principal (fields D hD p) (T.pairs j false) d x) = _
  rw [principal_at, principal_at, smul_add (1 / 2 : ℝ)]

end Bandgap.Fields
