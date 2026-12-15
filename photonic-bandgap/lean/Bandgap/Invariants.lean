import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
# Positive weights: the invariant tests and necessary lengths

This file checks the algebra in the positive-weights argument in §3. The Laplacian
formula, interpretation of the radial jets as derivatives, spanning at a single
degree and identification of the averaged functional with an equivariant dual
polynomial are outside these results. We classify that polynomial on rays
and check both invariant tests at every positive even degree. The length bounds below start at
the contracted column equations and do not presuppose existence of a design.
-/

noncomputable section

namespace Bandgap.Invariants

/-- Real symmetric matrix, stored in upper-triangular order. -/
structure Sym where
  xx : ℝ
  xy : ℝ
  xz : ℝ
  yy : ℝ
  yz : ℝ
  zz : ℝ

namespace Sym
def tr (A : Sym) : ℝ := A.xx + A.yy + A.zz
def s (A : Sym) : ℝ := A.xx^2 + A.yy^2 + A.zz^2 + 2*(A.xy^2 + A.xz^2 + A.yz^2)
def xi (A : Sym) : ℝ := A.xz^2 + A.yz^2 + A.zz^2
end Sym

/-- Angular eigenvalue plus radial factor for exponent `-m`. -/
def factor (m : ℝ) : ℝ := m * (m - 1) - 6

/-- `c n` denotes the paper's `c_{2n}`. -/
def c : ℕ → ℝ
  | 0 => 1
  | n+1 => c n * factor (2*n)

theorem factor_ne (n : ℕ) : factor (2*n) ≠ 0 := by
  have hf : factor (2*n) = (2*(n : ℝ)-3)*(2*n+2) := by unfold factor; ring
  rw [hf]
  have hn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  refine mul_ne_zero ?_ (by linarith)
  match n with
  | 0 => norm_num
  | 1 => norm_num
  | j+2 => push_cast; linarith [Nat.cast_nonneg (α := ℝ) j]

theorem c_ne (n : ℕ) : c n ≠ 0 := by
  induction n with
  | zero => exact one_ne_zero
  | succ n ih => exact mul_ne_zero ih (factor_ne n)

/-- First contraction divided by `c_m`. -/
def L₁ (m : ℝ) (A : Sym) : ℝ := factor m * (A.xi - A.s / 3)

/-- Second contraction divided by `c_m`. -/
def L₂ (m : ℝ) (A : Sym) : ℝ :=
  (1 + m/3)*A.s + A.tr^2 - (m+2)*(3+m/3)*A.xi -
  2*(m+2)*A.tr*A.zz + (m+2)*(m+4)*A.zz^2

/-! ## Component check of the two contractions

The input is the product rule applied to
`(Ax)ᵢ(Ax)ⱼ |x|^(-m-2) - (A²)ᵢⱼ |x|^(-m)/3` at the third coordinate vector.
For the radial power with exponent `-b` the value is 1, gradient `-b e₃`
and Hessian `-b I + b(b+2)e₃e₃ᵀ`. This algebraic check expands the full
matrix sums independently of the four-invariant formulas.
-/

inductive Axis | x | y | z
open Axis

def Axis.idx : Axis → Fin 3 | x => 0 | y => 1 | z => 2

def Axis.ofIdx : Fin 3 → Axis | 0 => x | 1 => y | 2 => z

@[simp] theorem Axis.ofIdx_idx (i : Axis) : Axis.ofIdx i.idx = i := by cases i <;> rfl
@[simp] theorem Axis.idx_ofIdx : ∀ i : Fin 3, (Axis.ofIdx i).idx = i := by decide

def Sym.entry (A : Sym) : Axis → Axis → ℝ
  | x, x => A.xx
  | x, y | y, x => A.xy
  | x, z | z, x => A.xz
  | y, y => A.yy
  | y, z | z, y => A.yz
  | z, z => A.zz

theorem Sym.entry_comm (A : Sym) (i j : Axis) : A.entry i j = A.entry j i := by
  cases i <;> cases j <;> rfl

/-- The same matrix in the finite-index convention of `Bandgap.Jet`. -/
def Sym.atIndex (A : Sym) (i j : Fin 3) : ℝ := A.entry (Axis.ofIdx i) (Axis.ofIdx j)

theorem Sym.atIndex_comm (A : Sym) (i j : Fin 3) : A.atIndex i j = A.atIndex j i :=
  A.entry_comm _ _

@[simp] theorem Sym.atIndex_idx (A : Sym) (i j : Axis) :
    A.atIndex i.idx j.idx = A.entry i j := by simp [Sym.atIndex]

def sum3 (f : Axis → ℝ) : ℝ := f x + f y + f z
def e₃ : Axis → ℝ | x | y => 0 | z => 1
def delta : Axis → Axis → ℝ
  | x, x | y, y | z, z => 1
  | _, _ => 0

def radialHess (b : ℝ) (r t : Axis) : ℝ :=
  -b * delta r t + b * (b+2) * e₃ r * e₃ t

/-- Algebraic second jet, in derivative directions `r,t`, of entry `i,j`. -/
def jet (m : ℝ) (A : Sym) (i j r t : Axis) : ℝ :=
  let a := A.entry
  a i r * a j t + a i t * a j r
    - (a i r * a j z + a i z * a j r) * (m+2) * e₃ t
    - (a i t * a j z + a i z * a j t) * (m+2) * e₃ r
    + a i z * a j z * radialHess (m+2) r t
    - sum3 (fun k => a i k * a k j) / 3 * radialHess m r t

/-- The componentwise Laplacian step in the carrier frame. For `m = 0`
the subtracted constant matrix has zero first and second derivatives. -/
theorem laplace_step (n : ℕ) (A : Sym) (i j : Axis) :
    c n * sum3 (fun k => jet (2*n) A i j k k) =
      c (n+1) * (A.entry i z * A.entry j z -
        sum3 (fun k => A.entry i k * A.entry k j) / 3) := by
  simp [c, jet, sum3, radialHess, e₃, delta, factor]
  rw [A.entry_comm x j, A.entry_comm y j, A.entry_comm z j]
  ring

set_option maxHeartbeats 800000 in
theorem trace_contraction (m : ℝ) (A : Sym) :
    sum3 (fun i => sum3 (fun r => jet m A i i r r)) = L₁ m A := by
  simp [jet, sum3, radialHess, e₃, delta, Sym.entry, L₁, factor, Sym.xi, Sym.s]
  ring

set_option maxHeartbeats 800000 in
theorem divergence_contraction (m : ℝ) (A : Sym) :
    sum3 (fun i => sum3 (fun j => jet m A i j i j)) = L₂ m A := by
  simp [jet, sum3, radialHess, e₃, delta, Sym.entry, L₂, Sym.xi, Sym.s, Sym.tr]
  ring

/-! ## Four real witnesses -/

def reflection : Sym := ⟨-1, 0, 0, -1, 0, 1⟩
def shear : Sym := ⟨1, 0, 1, 0, 0, 0⟩
def axial : Sym := ⟨0, 0, 0, 0, 0, 1⟩
def transverse : Sym := ⟨1, 0, 0, 0, 0, 0⟩

theorem reflection_test (m : ℝ) :
    L₁ m reflection = 0 ∧ L₂ m reflection = (2*m^2+16*m+30)/3 := by
  constructor <;> simp only [L₁, L₂, Sym.s, Sym.tr, Sym.xi, reflection] <;> ring

theorem shear_test (m : ℝ) :
    L₁ m shear = 0 ∧ L₂ m shear = -(m^2+8*m+6)/3 := by
  constructor <;> simp only [L₁, L₂, Sym.s, Sym.tr, Sym.xi, shear] <;> ring

theorem axis_tests (m : ℝ) :
    L₁ m axial = factor m * (2/3) ∧ L₁ m transverse = factor m * (-1/3) := by
  constructor <;> simp only [L₁, Sym.s, Sym.xi, axial, transverse] <;> ring

private theorem opposite {a p q : ℝ} (hp : 0 < p) (hq : q < 0)
    (hap : 0 ≤ a*p) (haq : 0 ≤ a*q) : a = 0 := by
  rcases lt_trichotomy a 0 with h | h | h
  · exact False.elim (not_le_of_gt (mul_neg_of_neg_of_pos h hp) hap)
  · exact h
  · exact False.elim (not_le_of_gt (mul_neg_of_pos_of_neg h hq) haq)

/-- Linear combination of the *unnormalized* contractions at degree `2n+2`. -/
def test (n : ℕ) (a b : ℝ) (A : Sym) : ℝ :=
  a * c n * L₁ (2*n) A + b * c n * L₂ (2*n) A

/-- It suffices to test exactly the four displayed matrices. -/
theorem four_tests (n : ℕ) (a b : ℝ)
    (hr : 0 ≤ test n a b reflection) (hs : 0 ≤ test n a b shear)
    (ha : 0 ≤ test n a b axial) (ht : 0 ≤ test n a b transverse) :
    a = 0 ∧ b = 0 := by
  let m := 2 * (n : ℝ)
  have hm : 0 ≤ m := mul_nonneg (by norm_num) (Nat.cast_nonneg n)
  have hb : b * c n = 0 := by
    unfold test at hr hs
    rw [(reflection_test m).1, (reflection_test m).2, mul_zero, zero_add] at hr
    rw [(shear_test m).1, (shear_test m).2, mul_zero, zero_add] at hs
    exact opposite (by linarith [sq_nonneg m]) (by linarith [sq_nonneg m]) hr hs
  unfold test at ha ht
  rw [hb, zero_mul, add_zero, (axis_tests m).1, ← mul_assoc] at ha
  rw [hb, zero_mul, add_zero, (axis_tests m).2, ← mul_assoc] at ht
  have hac : a * c n * factor m = 0 := opposite (by norm_num) (by norm_num) ha ht
  exact ⟨((mul_eq_zero.mp hac).resolve_right (factor_ne n) |> mul_eq_zero.mp).resolve_right
    (c_ne n), (mul_eq_zero.mp hb).resolve_right (c_ne n)⟩

theorem no_invariant_separator (n : ℕ) (a b : ℝ)
    (h : ∀ A, 0 ≤ test n a b A) : a = 0 ∧ b = 0 :=
  four_tests n a b (h reflection) (h shear) (h axial) (h transverse)

theorem negative_test (n : ℕ) (a b : ℝ) (h : a ≠ 0 ∨ b ≠ 0) :
    ∃ A, test n a b A < 0 := by
  by_contra hn
  have hh := no_invariant_separator n a b (fun A => le_of_not_gt (fun hA => hn ⟨A, hA⟩))
  exact h.elim (fun ha => ha hh.1) (fun hb => hb hh.2)

/-! ## Classification on rays

The input is the action of rotations and positive dilations on the value of
a symmetric tensor field at `e₃`. We construct a proper rotation to every unit
vector, then compute the constraint imposed by a quarter turn fixing `e₃`.
No continuity or polynomial hypothesis is needed at this stage.
-/

abbrev Mat := Axis → Axis → ℝ

def det (R : Mat) : ℝ :=
  R x x * (R y y * R z z - R y z * R z y) -
  R x y * (R y x * R z z - R y z * R z x) +
  R x z * (R y x * R z y - R y y * R z x)

def IsRotation (R : Mat) : Prop :=
  (∀ i j, sum3 (fun k => R i k * R j k) = delta i j) ∧ det R = 1

def rotate (R : Mat) (A : Sym) (i j : Axis) : ℝ :=
  sum3 (fun k => sum3 (fun l => R i k * A.entry k l * R j l))

def normSq (v : Axis → ℝ) : ℝ := sum3 (fun i => v i ^ 2)

private def halfTurn (v : Axis → ℝ) (t : ℝ) : Mat :=
  fun i j => t * v i * v j - delta i j

private theorem halfTurn_rotation (v : Axis → ℝ) (t : ℝ) (h : t * normSq v = 2) :
    IsRotation (halfTurn v t) := by
  constructor
  · intro i j
    calc
      _ = t * v i * v j * (t * normSq v - 2) + delta i j := by
        cases i <;> cases j <;> simp [halfTurn, normSq, sum3, delta] <;> ring
      _ = _ := by rw [h]; ring
  · calc
      _ = t * normSq v - 1 := by simp [det, halfTurn, normSq, sum3, delta]; ring
      _ = 1 := by rw [h]; norm_num

/-- Rotate through π about the bisector of `e₃` and `u`, or about `e₁`
in the antipodal case. -/
theorem rotation_to_unit (u : Axis → ℝ) (hu : normSq u = 1) :
    ∃ R : Mat, IsRotation R ∧ ∀ i, R i z = u i := by
  by_cases h : u z + 1 = 0
  · have hz : u z = -1 := by linarith
    have hs : u x ^ 2 + u y ^ 2 = 0 := by
      simp only [normSq, sum3, hz] at hu
      linarith
    have hx : u x = 0 := by
      have hx2 : u x ^ 2 = 0 := by linarith [sq_nonneg (u x), sq_nonneg (u y)]
      exact sq_eq_zero_iff.mp hx2
    have hy : u y = 0 := by
      have hy2 : u y ^ 2 = 0 := by linarith [sq_nonneg (u x), sq_nonneg (u y)]
      exact sq_eq_zero_iff.mp hy2
    let v : Axis → ℝ := fun i => delta i x
    refine ⟨halfTurn v 2, halfTurn_rotation v 2 ?_, ?_⟩
    · norm_num [normSq, sum3, v, delta]
    · intro i
      cases i <;> simp [halfTurn, v, delta, hx, hy, hz]
  · let v : Axis → ℝ := fun i => u i + e₃ i
    let t := (u z + 1)⁻¹
    have ht : t * (u z + 1) = 1 := inv_mul_cancel₀ h
    have hv : normSq v = 2 * (u z + 1) := by
      simp [normSq, sum3, v, e₃] at hu ⊢
      linarith
    refine ⟨halfTurn v t, halfTurn_rotation v t ?_, ?_⟩
    · rw [hv, mul_left_comm, ht, mul_one]
    · intro i
      have hδ : delta i z = e₃ i := by cases i <;> rfl
      change t * v i * (u z + 1) - delta i z = u i
      rw [mul_right_comm, ht, one_mul, hδ]
      exact add_sub_cancel_right _ _

def quarter : Mat
  | x, y => -1
  | y, x | z, z => 1
  | _, _ => 0

theorem quarter_rotation : IsRotation quarter := by
  constructor
  · intro i j
    cases i <;> cases j <;> norm_num [sum3, quarter, delta]
  · norm_num [det, quarter]

def axialTensor (a b : ℝ) : Sym := ⟨a, 0, 0, a, 0, a+b⟩

/-- Invariance under this one stabilizer element suffices by symmetry. -/
theorem quarter_turn (A : Sym)
    (fixed : ∀ i j, rotate quarter A i j = A.entry i j) :
    A = axialTensor A.xx (A.zz - A.xx) := by
  have hxx := fixed x x
  have hxy := fixed x y
  have hxz := fixed x z
  have hyz := fixed y z
  simp [rotate, sum3, quarter, Sym.entry] at hxx hxy hxz hyz
  have h₁ : A.xy = 0 := by linarith
  have h₂ : A.xz = 0 := by linarith
  have h₃ : A.yz = 0 := by linarith
  calc
    A = ⟨A.xx, A.xy, A.xz, A.yy, A.yz, A.zz⟩ := rfl
    _ = _ := by unfold axialTensor; rw [h₁, h₂, h₃, hxx, add_sub_cancel]

theorem rotate_axial (R : Mat) (hR : IsRotation R) (a b : ℝ) (i j : Axis) :
    rotate R (axialTensor a b) i j = a * delta i j + b * R i z * R j z := by
  rw [← hR.1 i j]
  simp [rotate, axialTensor, sum3, Sym.entry]
  ring

/-- The restriction of homogeneous rotation equivariance to the orbit of `e₃`. -/
def RayLaw (d : ℕ) (H : (Axis → ℝ) → Sym) : Prop :=
  ∀ R, IsRotation R → ∀ r : ℝ, 0 < r → ∀ i j,
    (H (fun k => r * R k z)).entry i j = r^d * rotate R (H e₃) i j

/-- The two tensor types on every positive ray, with common scalar coefficients. -/
theorem classify_on_rays (m : ℕ) (H : (Axis → ℝ) → Sym) (law : RayLaw (m+2) H)
    (u : Axis → ℝ) (hu : normSq u = 1) (r : ℝ) (hr : 0 < r) (i j : Axis) :
    (H (fun k => r * u k)).entry i j =
      (H e₃).xx * r^(m+2) * delta i j +
      ((H e₃).zz - (H e₃).xx) * r^m * (r * u i) * (r * u j) := by
  have hq : (fun k => (1 : ℝ) * quarter k z) = e₃ := by
    funext k
    cases k <;> simp [quarter, e₃]
  have fixed : ∀ i j, rotate quarter (H e₃) i j = (H e₃).entry i j := by
    intro a b
    have hh := law quarter quarter_rotation 1 one_pos a b
    rw [hq, one_pow, one_mul] at hh
    exact hh.symm
  obtain ⟨R, hR, hRu⟩ := rotation_to_unit u hu
  have h := law R hR r hr i j
  have he : (fun k => r * R k z) = (fun k => r * u k) := funext fun k => by rw [hRu]
  rw [he, quarter_turn (H e₃) fixed, rotate_axial R hR, hRu, hRu] at h
  rw [h, pow_add]
  ring

/-- A nonzero equivariant field on the rays cannot yield nonnegative
contractions at every real matrix. The interpretation of the tensor pairing
as these contractions remains a separate step. -/
theorem negative_invariant (n : ℕ) (H : (Axis → ℝ) → Sym) (law : RayLaw (2*n+2) H)
    (hn : ∃ (u : Axis → ℝ) (r : ℝ) (i j : Axis),
      normSq u = 1 ∧ 0 < r ∧ (H (fun k => r * u k)).entry i j ≠ 0) :
    ∃ A, test n (H e₃).xx ((H e₃).zz - (H e₃).xx) A < 0 := by
  apply negative_test
  by_cases ha : (H e₃).xx = 0
  · right
    intro hb
    obtain ⟨u, r, i, j, hu, hr, hne⟩ := hn
    apply hne
    rw [classify_on_rays _ _ law u hu r hr, hb, ha]
    ring
  · exact Or.inl ha

/-! ## Common-sphere obstruction -/

/-- The real and imaginary matrices are in the frame with carrier axis `e₃`. -/
structure Pair where
  re : Sym
  im : Sym

def Pair.mass (C : Pair) : ℝ := C.re.xi + C.im.xi
def Pair.p (C : Pair) (k : ℝ) : ℝ := L₂ (2*k-2) C.re + L₂ (2*k-2) C.im

theorem extrapolate (C : Pair) : C.p 0 = 3*C.p 1 - 3*C.p 2 + C.p 3 := by
  unfold Pair.p L₂
  ring

theorem constant_term (C : Pair) :
    C.p 0 = (C.re.s + C.im.s)/3 + C.re.tr^2 + C.im.tr^2 := by
  unfold Pair.p L₂
  ring

theorem mass_le (C : Pair) : C.mass ≤ 3 * C.p 0 := by
  have aux (A : Sym) : A.xi ≤ A.s := by
    unfold Sym.xi Sym.s
    linarith [sq_nonneg A.xx, sq_nonneg A.yy, sq_nonneg A.xy, sq_nonneg A.xz,
      sq_nonneg A.yz]
  rw [constant_term]
  unfold Pair.mass
  linarith [aux C.re, aux C.im, sq_nonneg C.re.tr, sq_nonneg C.im.tr]

variable {ι : Type*}

private theorem mul_sum_real (s : Finset ι) (f : ι → ℝ) (r : ℝ) :
    r * (∑ i ∈ s, f i) = ∑ i ∈ s, r * f i := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert x t h ih => rw [Finset.sum_insert h, Finset.sum_insert h, mul_add, ih]

/-- Second-contraction moment, divided by `c_{2k-2}`, at a common radius. -/
def moment (F : Finset ι) (w : ι → ℝ) (C : ι → Pair) (R : ℝ) (k : ℕ) : ℝ :=
  ∑ j ∈ F, w j * ((R⁻¹)^(2*k) * (C j).p k)

/-- Even nonnegative weights cannot cancel degrees 2, 4 and 6 while retaining
positive degree-zero trace. The normalization in the paper has trace 3. -/
theorem common_sphere_impossible (F : Finset ι) (w : ι → ℝ) (C : ι → Pair)
    (R : ℝ) (hR : 0 < R) (hw : ∀ j ∈ F, 0 ≤ w j)
    (htr : 0 < ∑ j ∈ F, w j * (C j).mass)
    (h₁ : moment F w C R 1 = 0) (h₂ : moment F w C R 2 = 0)
    (h₃ : moment F w C R 3 = 0) : False := by
  have cancel (k : ℕ) (hk : moment F w C R k = 0) :
      ∑ j ∈ F, w j * (C j).p k = 0 := by
    have fac : R⁻¹^(2*k) * (∑ j ∈ F, w j * (C j).p k) = moment F w C R k := by
      rw [mul_sum_real]
      exact Finset.sum_congr rfl (fun i _ => mul_left_comm _ _ _)
    exact (mul_eq_zero.mp (fac.trans hk)).resolve_left (pow_ne_zero _ (inv_ne_zero hR.ne'))
  have cz : (∑ j ∈ F, w j * (C j).p 0) = 0 := by
    have h1 := cancel 1 h₁
    have h2 := cancel 2 h₂
    have h3 := cancel 3 h₃
    norm_num at h1 h2 h3
    calc
      _ = ∑ j ∈ F, (3*(w j * (C j).p 1) - 3*(w j * (C j).p 2) + w j * (C j).p 3) := by
        refine Finset.sum_congr rfl ?_
        intro j _
        rw [extrapolate]
        ring
      _ = 0 := by
        rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← mul_sum_real,
          ← mul_sum_real, h1, h2, h3]
        ring
  have bound : (∑ j ∈ F, w j * (C j).mass) ≤ 3 * (∑ j ∈ F, w j * (C j).p 0) := by
    rw [mul_sum_real]
    refine Finset.sum_le_sum ?_
    intro j hj
    rw [mul_left_comm]
    exact mul_le_mul_of_nonneg_left (mass_le (C j)) (hw j hj)
  rw [cz, mul_zero] at bound
  exact not_le_of_gt htr bound

/-! ## Distinct-length lower bound

A finite-difference proof bypasses matrix rank calculations. A combination
of `r^k` at `N` different bases cannot reproduce the pulse at `k=N+1`
on the first `N+1` samples. The operation `u(k+1)-r*u(k)` deletes one
base and shifts the pulse one sample to the left.
-/

private theorem no_pulse (F : Finset ι) (R : ι → ℝ) (S : Finset ℝ) (a : ι → ℝ)
    (supp : ∀ j ∈ F, R j ∉ S → a j = 0)
    (eqn : ∀ k : ℕ, 1 ≤ k → k ≤ S.card+1 →
      (∑ j ∈ F, a j * ((R j)⁻¹ ^ 2)^k) = if k = S.card+1 then 1 else 0) : False := by
  classical
  induction S using Finset.induction_on generalizing a with
  | empty =>
    have h := eqn 1 le_rfl (by simp)
    have zero : (∑ j ∈ F, a j * ((R j)⁻¹ ^ 2)^1) = 0 := by
      refine Finset.sum_eq_zero ?_
      intro j hj
      rw [supp j hj (by simp), zero_mul]
    rw [zero] at h
    norm_num at h
  | @insert x S hx ih =>
    simp only [Finset.card_insert_of_not_mem hx] at eqn
    refine ih (fun j => a j * ((R j)⁻¹ ^ 2 - x⁻¹ ^ 2)) ?_ ?_
    · intro j hj hnot
      by_cases h : R j = x
      · simp [h]
      · simp only [supp j hj (by simp [h, hnot]), zero_mul]
    · intro k hk hk'
      calc
        _ = ∑ j ∈ F, (a j * ((R j)⁻¹^2)^(k+1) - x⁻¹^2 * (a j * ((R j)⁻¹^2)^k)) := by
          refine Finset.sum_congr rfl ?_
          intro j _
          rw [pow_succ]
          ring
        _ = _ := by
          rw [Finset.sum_sub_distrib, ← mul_sum_real, eqn (k+1) (by omega) (by omega),
            eqn k hk (by omega), if_neg (show k ≠ S.card+1+1 by omega), mul_zero, sub_zero]
          simp

/-- First contraction divided by `c_{2k}`. -/
def firstColumn (C : Pair) (R : ℝ) (k : ℕ) : ℝ :=
  R⁻¹^(2*k) * (C.mass - (C.re.s+C.im.s)/3)

/-- First contraction on the two real parts in the carrier frame before
normalization, at degree `2*(n+1)`. -/
def rawFirst (C : Pair) (R : ℝ) (n : ℕ) : ℝ :=
  let tr (A : Sym) := sum3 (fun i => sum3 (fun r => jet (2*n) A i i r r))
  R⁻¹^(2*(n+1)) * c n * (tr C.re + tr C.im)

/-- Second contraction, with the same indexing as `rawFirst`. -/
def rawSecond (C : Pair) (R : ℝ) (n : ℕ) : ℝ :=
  let div (A : Sym) := sum3 (fun i => sum3 (fun j => jet (2*n) A i j i j))
  R⁻¹^(2*(n+1)) * c n * (div C.re + div C.im)

theorem normalize_first (C : Pair) (R : ℝ) (n : ℕ) :
    rawFirst C R n / c (n+1) = firstColumn C R (n+1) := by
  apply (div_eq_iff (c_ne (n+1))).mpr
  simp only [rawFirst, trace_contraction, L₁, firstColumn, Pair.mass, c]
  ring

theorem normalize_second (C : Pair) (R : ℝ) (n : ℕ) :
    rawSecond C R n / c n = R⁻¹^(2*(n+1)) * C.p (n+1 : ℕ) := by
  apply (div_eq_iff (c_ne n)).mpr
  simp only [rawSecond, divergence_contraction, Pair.p, Nat.cast_add, Nat.cast_one]
  rw [show 2*((n : ℝ)+1)-2 = 2*n by ring]
  ring

open scoped Classical in
/-- If the first contractions span all `K` positive even degree slots, there
must be at least `K` distinct radii. No positivity hypothesis is needed. -/
theorem radii_bound (F : Finset ι) (R : ι → ℝ) (C : ι → Pair) (K : ℕ)
    (span : ∀ y : ℕ → ℝ, ∃ w : ι → ℝ, ∀ k : ℕ, 1 ≤ k → k ≤ K →
      (∑ j ∈ F, w j * firstColumn (C j) (R j) k) = y k) :
    K ≤ (F.image R).card := by
  by_contra h
  obtain ⟨w, hw⟩ := span (fun k => if k = (F.image R).card+1 then 1 else 0)
  refine no_pulse F R (F.image R)
    (fun j => w j * ((C j).mass - ((C j).re.s+(C j).im.s)/3)) ?_ ?_
  · exact fun j hj hn => False.elim (hn (Finset.mem_image_of_mem R hj))
  · intro k hk hk'
    rw [← hw k hk (by omega)]
    refine Finset.sum_congr rfl ?_
    intro j _
    unfold firstColumn
    rw [pow_mul]
    ring

/-! ## Coefficient counts

For degree d the number of scalar slots is binomial(d+2,2).
Multiply by the six symmetric or three skew components, then accumulate
from degree zero. These are evaluations of the counting formula, not
proofs of polynomial spanning.
-/

def slots (d : ℕ) : ℕ := (d+1)*(d+2)/2 * (if d % 2 = 0 then 6 else 3)

def total : ℕ → ℕ
  | 0 => slots 0
  | d+1 => total d + slots (d+1)

theorem slots_three : total 3 = 81 := by decide
theorem slots_six : total 6 = 402 := by decide
theorem slots_eighty_eight : total 88 = 549720 := by decide

end Bandgap.Invariants
