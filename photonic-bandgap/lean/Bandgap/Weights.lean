import Bandgap.Cone
import Bandgap.Scaling
import Bandgap.ZeroDegree
import Bandgap.Lattice

/-!
# From a one-degree sign test to the integer positive-weights lemma

The real columns are the Taylor coefficient arrays defined in `Jet`. The
single-degree test is needed only at positive degree. In particular the
lemma at truncation zero is unconditional. At general order the conclusion
includes the affine solution on an open neighborhood. See `Reduction` for
what remains of the single-degree test.
-/

noncomputable section
open Filter Topology

namespace Bandgap.Weights
open Jet

abbrev Block (D : ℕ) (d : Fin (D+1)) := E d.val
abbrev Space (D : ℕ) := ∀ d, Block D d

def goal (D : ℕ) : Space D := Pi.single 0 target

def col (D : ℕ) (q : Vec) (c : Carrier) : Space D := fun d => J d.val q c

abbrev Label := {q : Vec // q ≠ 0} × Carrier

def family (D : ℕ) (i : Label) := col D i.1.val i.2

/-- The remaining single-degree test, phrased independently of the truncation. -/
def Negative (d : ℕ) : Prop :=
  ∀ g : E d →ₗ[ℝ] ℝ, g ≠ 0 → ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, g (J d q c) < 0

def dilation (D : ℕ) (r : ℝ) : Space D →ₗ[ℝ] Space D where
  toFun x d := (r ^ d.val)⁻¹ • x d
  map_add' := by intro x y; funext d; simp [smul_add]
  map_smul' := by intro a x; funext d; exact smul_comm ((r ^ d.val)⁻¹) a (x d)

theorem dilation_onto (D : ℕ) {r : ℝ} (hr : 0 < r) :
    Function.Surjective (dilation D r) := by
  intro y
  refine ⟨fun d => (r ^ d.val) • y d, ?_⟩
  funext d
  change (r ^ d.val)⁻¹ • (r ^ d.val) • y d = _
  rw [smul_smul, inv_mul_cancel₀ (pow_ne_zero _ hr.ne'), one_smul]

theorem dilation_goal (D : ℕ) (r : ℝ) : dilation D r (goal D) = goal D := by
  funext d
  change (r ^ d.val)⁻¹ • goal D d = goal D d
  by_cases hd : d = 0
  · subst d
    simp
  · simp [goal, Pi.single_eq_of_ne hd]

theorem dilation_col (D : ℕ) (q : Vec) (c : Carrier) {r : ℝ} (hr : 0 < r) :
    dilation D r (col D q c) = col D (r • q) c := by
  funext d
  exact (J_smul d.val q c hr).symm

theorem real_separation (D : ℕ) (h : ∀ d, 0 < d → d ≤ D → Negative d) :
    Cone.Separates (family D) (goal D) := by
  let τ : Space D →ₗ[ℝ] ℝ := mass.comp (LinearMap.proj 0)
  apply Cone.of_projected _ _ τ
  · change mass (goal D 0) = 1
    rw [goal, Pi.single_eq_same, mass_target]
  · intro i
    exact mass_nonneg i.1.val i.2
  · obtain ⟨q, hq, c, hc⟩ := mass_pos
    exact ⟨(⟨q, hq⟩, c), hc⟩
  apply Scaling.separate_of_homogeneous (D := D) (E := Block D) (family D) target
  · rintro ⟨⟨q, hq⟩, c⟩ r hr
    have hr' : 0 < (r : ℝ)⁻¹ := inv_pos.mpr (Nat.cast_pos.mpr hr)
    refine ⟨(⟨(r : ℝ)⁻¹ • q, smul_ne_zero hr'.ne' hq⟩, c), ?_⟩
    intro d
    change J d.val ((r : ℝ)⁻¹ • q) c = (r : ℝ)^d.val • J d.val q c
    rw [J_smul _ _ _ hr', inv_pow, inv_inv]
  · intro d g hg ht
    by_cases hd : d = 0
    · subst d
      rw [Pi.single_eq_same] at ht
      obtain ⟨q, hq, c, hc⟩ := separate_zero g hg ht
      exact ⟨(⟨q, hq⟩, c), hc⟩
    · obtain ⟨q, hq, c, hc⟩ :=
        h d.val (Nat.pos_of_ne_zero (fun he => hd (Fin.ext he))) (Nat.le_of_lt_succ d.isLt) g hg
      exact ⟨(⟨q, hq⟩, c), hc⟩

/-- Exact integer-carrier conclusion of Lemma 3.1. `Realizes` also
supplies a linear right inverse and strict positivity near the target. -/
def PositiveWeights (D : ℕ) : Prop :=
  ∃ (K : ℕ) (q : Fin K → Lattice.IntVec) (c : Fin K → Carrier),
    Lattice.Separated q ∧
    Cone.Realizes (fun i => col D (Lattice.castVec (q i)) (c i)) (goal D)

private theorem column_continuous (D : ℕ) {q : Vec} (hq : q ≠ 0) (c : Carrier) :
    ContinuousAt (fun x => col D x c) q :=
  continuousAt_pi' (fun d => continuousAt_J d.val hq c)

theorem integer_of_separation (D : ℕ) (h : Cone.Separates (family D) (goal D)) :
    PositiveWeights D := by
  classical
  obtain ⟨s, ε, hε, hs⟩ := Cone.finite_robust _ _ h
  let q : s → Vec := fun i => i.val.1.val
  let c : s → Carrier := fun i => i.val.2
  let a : ℕ → s → Space D := fun k i => col D (Lattice.approxVec q k i) (c i)
  have near : ∀ᶠ k in atTop, ∀ i : s, ‖a k i - family D i.val‖ < ε := by
    apply eventually_all.mpr
    intro i
    have ht : Tendsto (fun k => a k i) atTop (𝓝 (family D i.val)) :=
      (column_continuous D i.val.1.property (c i)).tendsto.comp (Lattice.converges q i)
    simpa only [dist_eq_norm] using (Metric.tendsto_nhds.mp ht ε hε)
  obtain ⟨k, hk, hn⟩ := ((eventually_gt_atTop 0).and near).exists
  let z := Lattice.rounded q k
  have hz : Lattice.Separated z := Lattice.separated q k
  have hgrid := Lattice.grid_pos s hk
  have hsep := (hs (a k) hn).map (dilation D (Lattice.grid s k)) (dilation_onto D hgrid)
  rw [dilation_goal] at hsep
  let e := (Fintype.equivFin s).symm
  refine ⟨Fintype.card s, z ∘ e, c ∘ e,
    ⟨fun i => hz.1 (e i), hz.2.1.comp e.injective, fun i j => hz.2.2 (e i) (e j)⟩,
    Cone.finite_realizes _ _ ?_⟩
  intro f hf ht
  obtain ⟨i, hi⟩ := hsep f hf ht
  obtain ⟨j, rfl⟩ := e.surjective i
  refine ⟨j, ?_⟩
  change f (dilation D (Lattice.grid s k) (col D (Lattice.approxVec q k (e j)) (c (e j)))) < 0 at hi
  rw [dilation_col _ _ _ hgrid, Lattice.clear _ hk] at hi
  exact hi

theorem of_signs (D : ℕ) (h : ∀ d, 0 < d → d ≤ D → Negative d) : PositiveWeights D :=
  integer_of_separation D (real_separation D h)

theorem degree_zero : PositiveWeights 0 := of_signs 0 (by intro d hd hle; omega)

end Bandgap.Weights
