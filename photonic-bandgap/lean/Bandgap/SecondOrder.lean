import Bandgap.JetSpan
import Bandgap.FirstOrder
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Topology.Order.IntermediateValue

/-!
# Direct separation in degree two

For each real rank-one amplitude we reduce the second Taylor coefficient
to the square of a reflected linear form minus a multiple of the trace.
A nonnegative dual test would then give inequalities at every point of
the unit sphere. The axes and the two signs of a 3–4–5 triangle in each
coordinate plane suffice to rule this out. The proof works in the monomial
coordinates of `Jet.X`, including the factors of two in the mixed terms.
-/

noncomputable section
namespace Bandgap.SecondOrder
open Jet

/-- Homogeneous quadratics in three variables, in monomial coordinates. -/
abbrev Pol := Exp 2 → ℝ
abbrev Dual := Pol →ₗ[ℝ] ℝ
private def idx (a : Exp 2) : Multi := fun i => (a.val i).val

/-- The monomial pᵢpⱼ. -/
def mono (i j : Fin 3) : Pol := fun a => diagTerm 0 i j (idx a)

/-- The polynomial |p|². Evaluating a dual form on it gives its trace. -/
def tr : Pol := ∑ i, mono i i

def dot (v q : Vec) : ℝ := ∑ i, v i * q i

/-- The polynomial (v·p)(w·p), with ordered indices in the sum. -/
def prod (v w : Vec) : Pol := ∑ i, ∑ j, (v i * w j) • mono i j

private theorem mono_swap (i j : Fin 3) : mono i j = mono j i := by
  funext a
  by_cases h : i = j
  · rw [h]
  · simp [mono, diagTerm, dec, h, Ne.symm h, and_comm]

private theorem prod_swap (v w : Vec) : prod v w = prod w v := by
  unfold prod
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by
    rw [mono_swap, mul_comm]

/-! ### All quadratic monomials occur -/

private theorem undo (a : Multi) (i : Fin 3) (hi : 0 < a i) (k : Fin 3) :
    dec a i k + (if k = i then 1 else 0) = a k := by
  by_cases h : k = i
  · subst k
    simp [dec]
    omega
  · simp [dec, h]

private theorem count_dec (a : Multi) (i : Fin 3) (hi : 0 < a i) :
    (∑ k, dec a i k) + 1 = ∑ k, a k := by
  simpa [Finset.sum_add_distrib] using
    (Finset.sum_congr (s₁ := Finset.univ) rfl (fun k _ => undo a i hi k))

private theorem has_index (a : Multi) (h : 0 < ∑ k, a k) : ∃ i, 0 < a i := by
  by_contra hn
  have ha : ∀ i, a i = 0 := fun i => Nat.eq_zero_of_not_pos fun hp => hn ⟨i, hp⟩
  simp [ha] at h

private theorem indices (a : Exp 2) (i j : Fin 3)
    (hi : 0 < idx a i) (hj : 0 < dec (idx a) i j) (k : Fin 3) :
    idx a k = (if k = i then 1 else 0) + (if k = j then 1 else 0) := by
  have h : ∑ k, idx a k = 2 := a.property
  have h₁ := count_dec _ _ hi
  have h₂ := count_dec _ _ hj
  have hz : ∑ k, dec (dec (idx a) i) j k = 0 := by omega
  have hk := Finset.single_le_sum (f := dec (dec (idx a) i) j)
    (fun _ _ => Nat.zero_le _) (Finset.mem_univ k)
  have h₃ := undo _ _ hi k
  have h₄ := undo _ _ hj k
  omega

private theorem mono_basis (a : Exp 2) :
    ∃ i j, ∀ b, mono i j b = if b = a then 1 else 0 := by
  have h : ∑ k, idx a k = 2 := a.property
  obtain ⟨i, hi⟩ := has_index (idx a) (by omega)
  have h₁ := count_dec _ _ hi
  obtain ⟨j, hj⟩ := has_index (dec (idx a) i) (by omega)
  refine ⟨i, j, fun b => ?_⟩
  by_cases hb : b = a
  · subst b
    simp [mono, diagTerm, hi, hj]
  · have hn : ¬(0 < idx b i ∧ 0 < dec (idx b) i j) := by
      rintro ⟨hbi, hbj⟩
      apply hb
      exact Subtype.ext (funext fun k => Fin.ext
        ((indices b i j hbi hbj k).trans (indices a i j hi hj k).symm))
    simp only [mono, diagTerm, hb, true_and, hn, if_false]

private theorem dual_zero (g : Dual) (h : ∀ i j, g (mono i j) = 0) : g = 0 := by
  apply LinearMap.ext
  intro f
  change g f = 0
  have hs (a : Exp 2) : g (fun b => if b = a then 1 else 0) = 0 := by
    obtain ⟨i, j, e⟩ := mono_basis a
    rw [← funext e, h]
  have he : f = ∑ a, f a • (fun b => if b = a then 1 else 0 : Pol) := by
    funext b
    simp [Finset.sum_apply]
  rw [he, map_sum]
  exact Finset.sum_eq_zero fun i _ => by rw [map_smul, hs, smul_zero]

/-! ### Contraction of the actual Taylor recurrence -/

private def contract (v : Vec) : Mat →ₗ[ℝ] ℝ where
  toFun M := ∑ i, ∑ j, (v i * v j) * M i j
  map_add' M N := by simp [mul_add, Finset.sum_add_distrib]
  map_smul' t M := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => mul_left_comm _ _ _

private theorem contract_lin (v q : Vec) (a : Multi) (f : Fin 3 → Fin 3 → Multi → ℝ) :
    contract v (fun i j => linear q a (f i j)) =
      linear q a (fun b => contract v (fun i j => f i j b)) := by
  have e : (fun i j => linear q a (f i j)) =
      ∑ k, if 0 < a k then (2*q k) • (fun i j => f i j (dec a k) : Mat) else 0 := by
    funext i j
    simp only [linear, Finset.sum_apply]
    refine Finset.sum_congr rfl fun k _ => ?_
    split <;> rfl
  rw [e, map_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  split <;> simp

private theorem contract_sq (v : Vec) (a : Multi) (f : Fin 3 → Fin 3 → Multi → ℝ) :
    contract v (fun i j => quadratic a (f i j)) =
      quadratic a (fun b => contract v (fun i j => f i j b)) := by
  have e : (fun i j => quadratic a (f i j)) =
      ∑ k, if 2 ≤ a k then (fun i j => f i j (dec (dec a k) k) : Mat) else 0 := by
    funext i j
    simp only [quadratic, Finset.sum_apply]
    refine Finset.sum_congr rfl fun k _ => ?_
    split <;> rfl
  rw [e, map_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  split <;> simp

private theorem contract_zero (v q : Vec) (a : Multi) (t : ℝ) (h : dot v q = t * normSq q) :
    contract v (fun i j => X q i j 0 a) = t^2 * normSq q := by
  calc
    _ = dot v q * (dot v q / normSq q) := by
      simp only [contract, LinearMap.coe_mk, AddHom.coe_mk, X, dot, div_eq_mul_inv, Finset.sum_mul,
        Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
    _ = _ := by
      rw [h]
      by_cases hn : normSq q = 0
      · simp [hn]
      rw [mul_div_cancel_right₀ _ hn]
      ring

private theorem contract_one (v q : Vec) (a : Multi) (t : ℝ)
    (hq : q ≠ 0) (h : dot v q = t * normSq q) :
    contract v (fun i j => X q i j 1 a) =
      ∑ k, if 0 < a k then 2*t*v k - 2*t^2*q k else 0 := by
  let M : Mat := fun i j => if 0 < a i then q j else 0
  have hM : contract v M = (∑ k, if 0 < a k then v k else 0) * dot v q := by
    simp only [contract, LinearMap.coe_mk, AddHom.coe_mk, M, dot, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    split <;> ring
  have hT : contract v (fun i j => M j i) = contract v M := by
    simp only [contract, LinearMap.coe_mk, AddHom.coe_mk]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by rw [mul_comm (v _)]
  have e : (fun i j => X q i j 1 a) =
      (normSq q)⁻¹ • (M + (fun i j => M j i) -
        (fun i j => linear q a (X q i j 0))) := by
    funext i j
    simp only [X.eq_2, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul, M]
    rw [div_eq_inv_mul]
  rw [e, map_smul, map_sub, map_add, hT, hM, h, contract_lin]
  simp only [contract_zero v q _ t h, linear, smul_eq_mul, Finset.sum_mul,
    ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  split
  · have hh := inv_mul_cancel₀ (normSq_pos hq).ne'
    calc
      _ = (normSq q)⁻¹ * normSq q * (2*t*v k - 2*t^2*q k) := by ring
      _ = _ := by rw [hh, one_mul]
  · ring

private theorem lin_prod (a : Exp 2) (v q : Vec) (t : ℝ) :
    linear q (idx a) (fun b => ∑ k, if 0 < b k then 2*t*v k - 2*t^2*q k else 0) =
    4*t * prod q v a - 4*t^2 * prod q q a := by
  simp only [linear, prod, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Finset.mul_sum,
    ← Finset.sum_sub_distrib, mono, diagTerm, true_and]
  refine Finset.sum_congr rfl fun i _ => ?_
  by_cases h : 0 < idx a i
  · simp only [h, if_true, true_and]
    refine Finset.sum_congr rfl fun j _ => ?_
    split <;> ring
  · simp [h]

private theorem tr_apply (a : Exp 2) (t : ℝ) :
    quadratic (idx a) (fun _ => t) = t * tr a := by
  simp only [quadratic, tr, Finset.sum_apply, Finset.mul_sum, mono, diagTerm, dec,
    if_true, true_and]
  refine Finset.sum_congr rfl fun i _ => ?_
  by_cases h : 2 ≤ idx a i
  · rw [if_pos h, if_pos (by omega), mul_one]
  · rw [if_neg h, if_neg (by omega), mul_zero]

private theorem shift_prod (v q : Vec) (t : ℝ) :
    prod (v - (2*t) • q) (v - (2*t) • q) =
      prod v v - (4*t) • prod q v + (4*t^2) • prod q q := by
  have e : prod (v - (2*t) • q) (v - (2*t) • q) =
      prod v v - (2*t) • prod q v - (2*t) • prod v q + (4*t^2) • prod q q := by
    funext a
    simp only [prod, Finset.sum_apply, Pi.sub_apply, Pi.add_apply, Pi.smul_apply,
      smul_eq_mul, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
  rw [e, prod_swap v q]
  funext a
  simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  ring

/-- The reflected-square identity, with `t = (v·q)/|q|²`. -/
theorem reflected (v q : Vec) (t : ℝ) (hq : q ≠ 0) (h : dot v q = t * normSq q) :
    normSq q • scalar 2 q v v =
      prod (v - (2*t) • q) (v - (2*t) • q) - (t^2 * normSq q) • tr := by
  rw [shift_prod]
  funext a
  change normSq q * contract v (fun i j => X q i j 2 (idx a)) = _
  have e : (fun i j => X q i j 2 (idx a)) =
      (normSq q)⁻¹ • ((fun i j => diagTerm 0 i j (idx a)) -
      (fun i j => linear q (idx a) (X q i j 1)) -
      (fun i j => quadratic (idx a) (X q i j 0)) : Mat) := by
    funext i j
    simp only [X.eq_3, Pi.smul_apply, Pi.sub_apply, smul_eq_mul]
    rw [div_eq_inv_mul]
  rw [e, map_smul, map_sub, map_sub, contract_lin, contract_sq, smul_eq_mul, ← mul_assoc,
    mul_inv_cancel₀ (normSq_pos hq).ne', one_mul]
  simp only [contract_zero v q _ t h, contract_one v q _ t hq h, lin_prod, tr_apply,
    Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  have hp : contract v (fun i j => diagTerm 0 i j (idx a)) = prod v v a := by
    simp [contract, prod, mono, Finset.sum_apply]
  rw [hp]
  ring

/-! ### Inequality for all reflected directions

For unit vectors v and y, choose q = v − y. Then t = 1/2 and the reflection
takes v to y. If y = v we choose any nonzero perpendicular q instead.
For b(y) = g((y·p)²) and S = g(|p|²), testing ±y gives
2b(y) − S ≥ ±S(v·y). -/

private theorem dot_axis (v : Vec) (i : Fin 3) : dot v (unitVec i) = v i := by
  simp [dot, unitVec, mul_ite]

private theorem perpendicular (v : Vec) : ∃ q : Vec, q ≠ 0 ∧ dot v q = 0 := by
  by_cases h : v 0 = 0
  · refine ⟨unitVec 0, ?_, by rw [dot_axis, h]⟩
    intro he
    simpa [unitVec] using congrFun he 0
  · refine ⟨v 0 • unitVec 1 - v 1 • unitVec 0, ?_, ?_⟩
    · intro he
      exact h (by simpa [unitVec] using congrFun he 1)
    · simp [dot, unitVec, Fin.sum_univ_succ]
      ring

private theorem reflect_bound (g : Dual) (v : Vec) (hv : normSq v = 1)
    (hn : ∀ q : Vec, q ≠ 0 → 0 ≤ g (scalar 2 q v v))
    (y : Vec) (hy : normSq y = 1) :
    -g tr * dot v y ≤ 2 * g (prod y y) - g tr := by
  have bound (q : Vec) (t : ℝ) (hq : q ≠ 0) (h : dot v q = t * normSq q) :
      0 ≤ g (prod (v - (2*t) • q) (v - (2*t) • q)) - t^2 * normSq q * g tr := by
    have hg := congrArg g (reflected v q t hq h)
    rw [map_smul, map_sub, map_smul, smul_eq_mul, smul_eq_mul] at hg
    rw [← hg]
    exact mul_nonneg (normSq_pos hq).le (hn q hq)
  by_cases h : v = y
  · subst y
    obtain ⟨q, hq, hp⟩ := perpendicular v
    have b := bound q 0 hq (by rw [hp, zero_mul])
    simp at b
    rw [show dot v v = 1 by simpa [dot, normSq, sq] using hv]
    linarith
  · have e : normSq (v - y) = 2 - 2 * dot v y := by
      calc
        _ = normSq v + normSq y - 2 * dot v y := by
          simp only [normSq, dot, Pi.sub_apply, Finset.mul_sum, ← Finset.sum_add_distrib,
            ← Finset.sum_sub_distrib]
          exact Finset.sum_congr rfl fun _ _ => by ring
        _ = _ := by rw [hv, hy]; ring
    have d : dot v (v - y) = 1/2 * normSq (v - y) := by
      rw [e]
      have h₁ : dot v (v - y) = normSq v - dot v y := by
        simp [dot, normSq, sq, mul_sub, Finset.sum_sub_distrib]
      rw [h₁, hv]
      ring
    have b := bound (v - y) (1/2) (sub_ne_zero.mpr h) d
    rw [e, show (2 : ℝ)*(1/2) = 1 by norm_num, one_smul, sub_sub_cancel] at b
    linarith

private theorem two_signs (g : Dual) (v : Vec) (hv : normSq v = 1)
    (hn : ∀ q : Vec, q ≠ 0 → 0 ≤ g (scalar 2 q v v))
    (y : Vec) (hy : normSq y = 1) :
    -g tr * dot v y ≤ 2 * g (prod y y) - g tr ∧
    g tr * dot v y ≤ 2 * g (prod y y) - g tr := by
  refine ⟨reflect_bound g v hv hn y hy, ?_⟩
  have h := reflect_bound g v hv hn (-y) (by simpa [normSq] using hy)
  have hp : prod (-y) (-y) = prod y y := by simp [prod]
  have hd : dot v (-y) = -dot v y := by simp [dot, Finset.sum_neg_distrib]
  rw [hp, hd, neg_mul_neg] at h
  exact h

private def diag (g : Dual) (i : Fin 3) := 2 * g (mono i i) - g tr

private theorem axis_test (g : Dual) (v : Vec) (hv : normSq v = 1)
    (hn : ∀ q : Vec, q ≠ 0 → 0 ≤ g (scalar 2 q v v)) (i : Fin 3) :
    -(g tr * v i) ≤ diag g i ∧ g tr * v i ≤ diag g i := by
  have h := two_signs g v hv hn (unitVec i) (by simp [normSq, unitVec, ite_pow])
  have hp : prod (unitVec i) (unitVec i) = mono i i := by
    simp [prod, unitVec, ite_mul, mul_ite, ite_smul]
  rw [dot_axis, hp, neg_mul] at h
  exact h

private def tilt (i j : Fin 3) (t : ℝ) : Vec :=
  (3/5 : ℝ) • unitVec i + (4*t/5) • unitVec j

private theorem tilt_norm (i j : Fin 3) (h : i ≠ j) {t : ℝ} (ht : t^2 = 1) :
    normSq (tilt i j t) = 1 := by
  have hdis (k : Fin 3) : unitVec i k * unitVec j k = 0 := by
    by_cases e : k = i
    · simp [unitVec, e, h]
    · simp [unitVec, e]
  calc
    _ = (9/25 : ℝ) * normSq (unitVec i) + (16*t^2/25) * normSq (unitVec j) := by
      simp only [tilt, normSq, Pi.add_apply, Pi.smul_apply, smul_eq_mul,
        Finset.mul_sum, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun k _ => ?_
      rw [add_sq, show 2 * (3/5 * unitVec i k) * (4*t/5 * unitVec j k) =
        24*t/25 * (unitVec i k * unitVec j k) by ring, hdis]
      ring
    _ = 1 := by norm_num [ht, normSq, unitVec, ite_pow]

private theorem tilt_dot (v : Vec) (i j : Fin 3) (t : ℝ) :
    dot v (tilt i j t) = 3/5 * v i + 4*t/5 * v j := by
  simp [dot, tilt, unitVec, mul_add, mul_ite, Finset.sum_add_distrib]
  ring

private theorem tilt_prod (i j : Fin 3) {t : ℝ} (ht : t^2 = 1) :
    prod (tilt i j t) (tilt i j t) =
      (9/25 : ℝ) • mono i i + (24*t/25) • mono i j + (16/25 : ℝ) • mono j j := by
  have step : prod (tilt i j t) (tilt i j t) =
      (9/25 : ℝ) • prod (unitVec i) (unitVec i) +
      (12*t/25) • prod (unitVec i) (unitVec j) +
      (12*t/25) • prod (unitVec j) (unitVec i) +
      (16*t^2/25) • prod (unitVec j) (unitVec j) := by
    funext a
    simp only [prod, tilt, Finset.sum_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul,
      Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
  have pick (i j : Fin 3) : prod (unitVec i) (unitVec j) = mono i j := by
    simp [prod, unitVec, ite_mul, mul_ite, ite_smul]
  rw [step, ht, pick, pick, pick, pick, mono_swap j i]
  funext a
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  ring

private theorem tilted_test (g : Dual) (v : Vec) (hv : normSq v = 1)
    (hn : ∀ q : Vec, q ≠ 0 → 0 ≤ g (scalar 2 q v v))
    (i j : Fin 3) (h : i ≠ j) (t : ℝ) (ht : t^2 = 1) :
    -(15 * (g tr * v i) + 20 * t * (g tr * v j)) ≤
      9 * diag g i + 16 * diag g j + 48 * t * g (mono i j) ∧
    15 * (g tr * v i) + 20 * t * (g tr * v j) ≤
      9 * diag g i + 16 * diag g j + 48 * t * g (mono i j) := by
  have hh := two_signs g v hv hn (tilt i j t) (tilt_norm i j h ht)
  rw [tilt_dot, tilt_prod i j ht, map_add, map_add, map_smul, map_smul, map_smul,
    smul_eq_mul, smul_eq_mul, smul_eq_mul] at hh
  unfold diag
  constructor <;> linarith [hh.1, hh.2]

/-! ### Elimination of the diagonal and mixed coefficients

Write xᵢ = 2b(eᵢ) − S and aᵢ = Svᵢ. The axes give xᵢ ≥ |aᵢ|.
Since ∑ xᵢ = −S and ∑ aᵢ² = S², equality forces all pairwise products
xᵢxⱼ to vanish. For any i ≠ j the two directions (3eᵢ ± 4eⱼ)/5 give
9xᵢ + 16xⱼ ≥ 15|aᵢ| by addition. These constraints rule out even a
single surviving diagonal. The original direction tests then force each
mixed coefficient to vanish. -/

/-- If the diagonal bounds saturate the trace identity, all pairwise
products vanish. The tilted bound then forces the first diagonal to vanish. -/
private theorem rigid {x y z a b c : ℝ}
    (hx : -a ≤ x ∧ a ≤ x) (hy : -b ≤ y ∧ b ≤ y) (hz : -c ≤ z ∧ c ≤ z)
    (ht : (x+y+z)^2 = a^2 + b^2 + c^2)
    (hp : -(15*a) ≤ 9*x+16*y ∧ 15*a ≤ 9*x+16*y) : x = 0 := by
  have sq_bound {u w : ℝ} (h : -w ≤ u ∧ w ≤ u) : w^2 ≤ u^2 := by
    have h₁ : 0 ≤ u-w := sub_nonneg.mpr h.2
    have h₂ : 0 ≤ u+w := by linarith [h.1]
    linarith [mul_nonneg h₁ h₂]
  have nn {u w : ℝ} (h : -w ≤ u ∧ w ≤ u) : 0 ≤ u := by linarith [h.1, h.2]
  have hxy := mul_nonneg (nn hx) (nn hy)
  have hxz := mul_nonneg (nn hx) (nn hz)
  have hyz := mul_nonneg (nn hy) (nn hz)
  have he : x*y = 0 := by
    linarith only [ht, sq_bound hx, sq_bound hy, sq_bound hz, hxy, hxz, hyz]
  rcases mul_eq_zero.mp he with e | e
  · exact e
  · have hh := sq_bound hp
    rw [e] at hh ht
    have hx2 : x^2 = 0 := by
      linarith only [ht, sq_bound hz, hxz, hh, sq_nonneg x,
        show b^2 ≤ 0^2 by simpa only [e] using sq_bound hy]
    exact sq_eq_zero_iff.mp hx2

private theorem trace_eq (g : Dual) : diag g 0 + diag g 1 + diag g 2 = -g tr := by
  have ht : tr = mono 0 0 + mono 1 1 + mono 2 2 := by
    simp [tr, Fin.sum_univ_succ, add_assoc]
  unfold diag
  rw [ht, map_add, map_add]
  ring

private theorem diag_zero (g : Dual) (v : Vec) (hv : normSq v = 1)
    (hn : ∀ q : Vec, q ≠ 0 → 0 ≤ g (scalar 2 q v v)) :
    ∀ i, diag g i = 0 := by
  have trace : (diag g 0 + diag g 1 + diag g 2)^2 =
      (g tr * v 0)^2 + (g tr * v 1)^2 + (g tr * v 2)^2 := by
    have hv' : v 0^2 + v 1^2 + v 2^2 = 1 := by
      simpa [normSq, Fin.sum_univ_succ, add_assoc] using hv
    rw [trace_eq, neg_sq, mul_pow, mul_pow, mul_pow, ← mul_add, ← mul_add, hv', mul_one]
  have tilted (i j : Fin 3) (h : i ≠ j) :
      -(15 * (g tr * v i)) ≤ 9 * diag g i + 16 * diag g j ∧
      15 * (g tr * v i) ≤ 9 * diag g i + 16 * diag g j := by
    have hx := tilted_test g v hv hn i j h 1 (by norm_num)
    have hy := tilted_test g v hv hn i j h (-1) (by norm_num)
    constructor <;> linarith only [hx.1, hx.2, hy.1, hy.2]
  have ax := axis_test g v hv hn
  have h₀ := rigid (ax 0) (ax 1) (ax 2) trace (tilted 0 1 (by decide))
  have h₁ := rigid (ax 1) (ax 2) (ax 0) (by linarith only [trace]) (tilted 1 2 (by decide))
  have h₂ := rigid (ax 2) (ax 0) (ax 1) (by linarith only [trace]) (tilted 2 0 (by decide))
  intro i
  obtain rfl | rfl | rfl : i = 0 ∨ i = 1 ∨ i = 2 := by omega
  · exact h₀
  · exact h₁
  · exact h₂

/-- Separation for scalar jets of the square of any unit direction. -/
theorem unit_negative (v : Vec) (hv : normSq v = 1) :
    ∀ g : Dual, g ≠ 0 → ∃ q : Vec, q ≠ 0 ∧ g (scalar 2 q v v) < 0 := by
  intro g hg
  by_contra h
  have hn (q : Vec) (hq : q ≠ 0) : 0 ≤ g (scalar 2 q v v) :=
    le_of_not_gt fun he => h ⟨q, hq, he⟩
  have hz := diag_zero g v hv hn
  have ht : g tr = 0 := by linarith only [trace_eq g, hz 0, hz 1, hz 2]
  apply hg
  refine dual_zero g ?_
  intro i j
  by_cases hij : i = j
  · subst j
    have hi := hz i
    unfold diag at hi
    linarith
  · have hp := (tilted_test g v hv hn i j hij 1 (by norm_num)).1
    have hm := (tilted_test g v hv hn i j hij (-1) (by norm_num)).1
    rw [ht, hz, hz] at hp hm
    linarith

private theorem normalize (v : Vec) (hv : v ≠ 0) (r : ℝ) (hr : r^2 = normSq v) :
    scalarNegative 2 v := by
  intro g hg
  have hu : normSq (r⁻¹ • v) = 1 := by
    rw [normSq_smul, inv_pow, hr, inv_mul_cancel₀ (normSq_pos hv).ne']
  obtain ⟨q, hq, h⟩ := unit_negative _ hu g hg
  have hs : scalar 2 q (r⁻¹ • v) (r⁻¹ • v) = (r⁻¹)^2 • scalar 2 q v v := by
    funext a
    simp only [scalar, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
  rw [hs, map_smul, smul_eq_mul] at h
  exact ⟨q, hq, neg_of_mul_neg_right h (sq_nonneg _)⟩

/-- All nonzero real rank-one directions give scalar separation at degree two. -/
theorem scalar_negative (v : Vec) (hv : v ≠ 0) : scalarNegative 2 v := by
  have hx := normSq_pos hv
  have h : normSq v ∈ Set.Icc ((0 : ℝ)^2) ((normSq v + 1)^2) :=
    ⟨by simpa using hx.le, by linarith [sq_nonneg (normSq v)]⟩
  obtain ⟨r, _, hr⟩ := intermediate_value_Icc (f := fun x : ℝ => x^2)
    (show 0 ≤ normSq v + 1 by linarith) (continuous_id.pow 2).continuousOn h
  exact normalize v hv r hr

/-- Strict negativity on an actual second-order column. No spanning or
rotation hypothesis is needed for this degree. -/
theorem negative_two (g : E 2 →ₗ[ℝ] ℝ) (hg : g ≠ 0) :
    ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, g (J 2 q c) < 0 :=
  even_of_rank_one 2 (by decide) scalar_negative g hg

/-- The ordinary case of the lemma through degree two has no analytic input. -/
theorem degree_two : Weights.PositiveWeights 2 := by
  apply Weights.of_signs
  intro d hd hle
  rcases (show d = 1 ∨ d = 2 by omega) with rfl | rfl
  · exact Jet.negative_odd 1 (by decide) FirstOrder.first_span
  · exact negative_two

end Bandgap.SecondOrder
