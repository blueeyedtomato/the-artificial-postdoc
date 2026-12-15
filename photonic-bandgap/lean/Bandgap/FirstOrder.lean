import Bandgap.JetSpan
import Bandgap.Weights
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.FinCases

/-!
# An unconditional positive-degree check of Lemma 3.1

For each off-diagonal pair (i,j), the scalar first derivatives of
qᵢqⱼ/|q|² at eᵢ, eⱼ and (1,1,1) span all three linear monomials.
No scalar spanning or rotation assumption is used.
-/

noncomputable section
namespace Bandgap.FirstOrder
open Jet

private def mono (t : Fin 3) : Exp 1 :=
  ⟨fun a => if a = t then 1 else 0, by
    simp [apply_ite Fin.val]⟩

private theorem mono_complete (a : Exp 1) : ∃ t, a = mono t := by
  have h' : (a.val 0).val + ((a.val 1).val + ((a.val 2).val + 0)) = 1 := by
    simpa [Fin.sum_univ_succ] using a.property
  have h₁ (f : Fin 3 → ℕ) (hf : f 0 + (f 1 + (f 2 + 0)) = 1) :
      ∃ t : Fin 3, ∀ k, f k = if k = t then 1 else 0 := by
    obtain h | h | h : f 0 = 1 ∨ f 1 = 1 ∨ f 2 = 1 := by omega
    · use 0
      intro k
      rcases (show k = 0 ∨ k = 1 ∨ k = 2 by omega) with rfl | rfl | rfl <;> simp <;> omega
    · use 1
      intro k
      rcases (show k = 0 ∨ k = 1 ∨ k = 2 by omega) with rfl | rfl | rfl <;> simp <;> omega
    · use 2
      intro k
      rcases (show k = 0 ∨ k = 1 ∨ k = 2 by omega) with rfl | rfl | rfl <;> simp <;> omega
  obtain ⟨t, ht⟩ := h₁ (fun i => (a.val i).val) h'
  refine ⟨t, Subtype.ext (funext (fun k => Fin.ext ?_))⟩
  simp only [mono, ht k, apply_ite Fin.val]
  split <;> rfl

private def p (i : Fin 3) : Exp 1 → ℝ := fun a => if 0 < (a.val i).val then 1 else 0

private theorem p_mono (i t : Fin 3) : p i (mono t) = if i = t then 1 else 0 := by
  by_cases h : i = t <;> simp [p, mono, h]

private theorem coeff (q : Vec) (i j t : Fin 3) :
    scalar 1 q (unitVec i) (unitVec j) (mono t) =
    ((if i = t then q j else 0) + (if j = t then q i else 0)
      - 2 * q t * (q i * q j / normSq q)) / normSq q := by
  have hs (k : Fin 3) : 0 < ((mono t).val k).val ↔ k = t := by
    by_cases h : k = t <;> simp [mono, h]
  simp [scalar, unitVec, ite_mul, mul_ite, X, linear, hs]

private theorem norm_unit (i : Fin 3) : normSq (unitVec i) = 1 := by
  simp [normSq, unitVec, ite_pow]

private theorem coeff_unit (i j : Fin 3) (hij : i ≠ j) :
    scalar 1 (unitVec i) (unitVec i) (unitVec j) = p j := by
  funext a
  obtain ⟨t, rfl⟩ := mono_complete a
  rw [coeff, p_mono, norm_unit]
  simp [unitVec, hij.symm]

private theorem coeff_diag (i j : Fin 3) :
    (1 : Exp 1 → ℝ) = (3/2 : ℝ) • (p i + p j) -
      (9/2 : ℝ) • scalar 1 1 (unitVec i) (unitVec j) := by
  have hn : normSq 1 = 3 := by norm_num [normSq, Fin.sum_univ_succ]
  funext a
  obtain ⟨t, rfl⟩ := mono_complete a
  simp only [Pi.sub_apply, Pi.smul_apply, Pi.add_apply, smul_eq_mul, p_mono,
    coeff, hn, Pi.one_apply]
  ring

theorem axes (i j : Fin 3) (hij : i ≠ j) :
    Submodule.span ℝ (Set.range (fun q : {q : Vec // q ≠ 0} =>
      scalar 1 q.val (unitVec i) (unitVec j))) = ⊤ := by
  let S := Submodule.span ℝ (Set.range (fun q : {q : Vec // q ≠ 0} =>
      scalar 1 q.val (unitVec i) (unitVec j)))
  have mem (q : Vec) (hq : q ≠ 0) : scalar 1 q (unitVec i) (unitVec j) ∈ S :=
    Submodule.subset_span ⟨⟨q, hq⟩, rfl⟩
  have hj : p j ∈ S := (coeff_unit i j hij) ▸ mem (unitVec i) (unitVec_ne _)
  have hi : p i ∈ S := by
    rw [← coeff_unit j i hij.symm, scalar_swap]
    exact mem _ (unitVec_ne j)
  have hone : (1 : Exp 1 → ℝ) ∈ S := by
    rw [coeff_diag i j]
    exact S.sub_mem (S.smul_mem _ (S.add_mem hi hj)) (S.smul_mem _ (mem 1 one_ne_zero))
  have allp (k : Fin 3) : p k ∈ S := by
    by_cases hki : k = i
    · exact hki.symm ▸ hi
    by_cases hkj : k = j
    · exact hkj.symm ▸ hj
    have he : p k = 1 - (p i + p j) := by
      funext a
      obtain ⟨t, rfl⟩ := mono_complete a
      simp only [p_mono, Pi.sub_apply, Pi.add_apply, Pi.one_apply]
      split_ifs <;> first | omega | norm_num
    rw [he]
    exact S.sub_mem hone (S.add_mem hi hj)
  change S = ⊤
  apply top_unique
  intro f _
  have he : (∑ t, f (mono t) • p t) = f := by
    funext a
    obtain ⟨t, rfl⟩ := mono_complete a
    simp [Finset.sum_apply, p_mono]
  rw [← he]
  exact S.sum_mem (fun t _ => S.smul_mem _ (allp t))

theorem first_span : spans 1 := odd_of_axes 1 (by decide) axes

/-- Full lemma at D=1, including the integer and affine conclusions. -/
theorem degree_one : Weights.PositiveWeights 1 := by
  apply Weights.of_signs
  intro d hd hle
  obtain rfl : d = 1 := by omega
  exact negative_odd 1 (by decide) first_span

end Bandgap.FirstOrder
