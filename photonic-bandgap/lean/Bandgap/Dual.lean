import Bandgap.Jet
import Mathlib.Algebra.MvPolynomial.Funext
import Mathlib.Data.Nat.Factorial.Basic

/-!
# Nonvanishing of the dual polynomial against a quadratic harmonic

The jet coordinates are Taylor coefficients of monomials. A functional
with coordinate values `g (Pi.single a 1)` therefore uses the differential
symbol with these values divided by the corresponding multi-index
factorials. A nonzero symbol cannot be supported on the zero set of a
nontrivial quadratic harmonic. This is purely an algebraic assertion.
-/

noncomputable section

namespace Bandgap.Moments
open Bandgap.Jet

/-- Polynomial symbol of a dual element, evaluated at a real vector. -/
def symbol (d : ℕ) (g : (Exp d → ℝ) →ₗ[ℝ] ℝ) (n : Vec) : ℝ :=
  ∑ a : Exp d, g (Pi.single a 1) *
    ∏ i : Fin 3, ((n i) ^ (a.val i).val / (Nat.factorial (a.val i).val : ℝ))

variable {d : ℕ}

private def weight (a : Exp d) : ℝ :=
  ∏ i, (Nat.factorial (a.val i).val : ℝ)

private theorem weight_ne (a : Exp d) : weight a ≠ 0 :=
  Finset.prod_ne_zero_iff.mpr (fun _ _ => Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero _))

private theorem coord_nonzero (g : (Exp d → ℝ) →ₗ[ℝ] ℝ) (hg : g ≠ 0) :
    ∃ a, g (Pi.single a 1) ≠ 0 := by
  by_contra hn
  have hz (a : Exp d) : g (Pi.single a 1) = 0 := by
    by_contra h
    exact hn ⟨a, h⟩
  apply hg
  apply LinearMap.ext
  intro f
  have he : f = ∑ a : Exp d, f a • (Pi.single a 1 : Exp d → ℝ) := by
    funext a
    simp [Finset.sum_apply, Pi.single_apply]
  calc
    g f = g (∑ a : Exp d, f a • (Pi.single a 1 : Exp d → ℝ)) := congrArg g he
    _ = 0 := by simp [map_sum, hz]

private def powerIndex (a : Exp d) : Fin 3 →₀ ℕ :=
  Finsupp.equivFunOnFinite.symm (fun i => (a.val i).val)

private theorem powerIndex_injective (d : ℕ) :
    Function.Injective (powerIndex (d := d)) := by
  intro a b h
  apply Subtype.ext
  funext i
  apply Fin.ext
  exact DFunLike.congr_fun h i

private abbrev Poly := MvPolynomial (Fin 3) ℝ

private def symbolPoly (g : (Exp d → ℝ) →ₗ[ℝ] ℝ) : Poly :=
  ∑ a : Exp d, MvPolynomial.monomial (powerIndex a) (g (Pi.single a 1) / weight a)

private theorem symbolPoly_ne (g : (Exp d → ℝ) →ₗ[ℝ] ℝ) (hg : g ≠ 0) :
    symbolPoly g ≠ 0 := by
  obtain ⟨a, ha⟩ := coord_nonzero g hg
  intro he
  have h := congrArg (MvPolynomial.coeff (powerIndex a)) he
  simp only [symbolPoly, MvPolynomial.coeff_sum, MvPolynomial.coeff_monomial,
    (powerIndex_injective d).eq_iff, Finset.sum_ite_eq', Finset.mem_univ, if_true,
    MvPolynomial.coeff_zero] at h
  exact div_ne_zero ha (weight_ne a) h

private theorem eval_symbolPoly (g : (Exp d → ℝ) →ₗ[ℝ] ℝ) (n : Vec) :
    MvPolynomial.eval n (symbolPoly g) = symbol d g n := by
  rw [symbolPoly, map_sum, symbol]
  refine Finset.sum_congr rfl (fun a _ => ?_)
  rw [MvPolynomial.eval_monomial, Finsupp.prod_fintype _ _ (fun i => pow_zero (n i)),
    Finset.prod_div_distrib]
  change g (Pi.single a 1) / weight a * (∏ i : Fin 3, n i ^ (a.val i).val) =
    g (Pi.single a 1) * ((∏ i : Fin 3, n i ^ (a.val i).val) / weight a)
  ring

private def harmonic (v w : Vec) : Poly :=
  MvPolynomial.C 3 *
    (∑ i, MvPolynomial.C (v i) * MvPolynomial.X i) *
    (∑ i, MvPolynomial.C (w i) * MvPolynomial.X i) -
    MvPolynomial.C (∑ i, v i * w i) * (∑ i : Fin 3, MvPolynomial.X i * MvPolynomial.X i)

private theorem eval_harmonic (v w n : Vec) :
    MvPolynomial.eval n (harmonic v w) =
      3 * (∑ i, v i * n i) * (∑ i, w i * n i) -
      (∑ i, v i * w i) * (∑ i, n i * n i) := by
  simp [harmonic, map_sum]

/-- A common nonzero evaluation exists for a nontrivial dual symbol and
a nontrivial quadratic harmonic, in every degree including degree zero. -/
theorem exists_symbol (d : ℕ) (g : (Exp d → ℝ) →ₗ[ℝ] ℝ) (hg : g ≠ 0) (v w : Vec)
    (hn : ∃ n : Vec, 3 * (∑ i, v i * n i) * (∑ i, w i * n i) -
      (∑ i, v i * w i) * (∑ i, n i * n i) ≠ 0) :
    ∃ n : Vec, n ≠ 0 ∧ (3 * (∑ i, v i * n i) * (∑ i, w i * n i) -
      (∑ i, v i * w i) * (∑ i, n i * n i)) * symbol d g n ≠ 0 := by
  have hh : harmonic v w ≠ 0 := by
    obtain ⟨n, hn⟩ := hn
    intro he
    apply hn
    rw [← eval_harmonic, he, map_zero]
  by_contra h
  apply mul_ne_zero hh (symbolPoly_ne g hg)
  letI : Infinite ℝ := Infinite.of_injective Nat.cast Nat.cast_injective
  apply MvPolynomial.funext
  intro n
  rw [map_mul, eval_harmonic, eval_symbolPoly, map_zero]
  by_cases hz : n = 0
  · simp [hz]
  · by_contra hne
    exact h ⟨n, hz, hne⟩

end Bandgap.Moments
