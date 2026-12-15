import Bandgap.Jet
import Mathlib.Algebra.Module.Submodule.Ker

/-!
# Matrix spanning from scalar spanning (§3.1)

The remaining hypothesis `scalarSpans` is the paper's scalar spanning step
for the jets of `(v·q)(w·q)/|q|²`. Here it is enough to have it over all
nonzero `q`. The reduction to matrix spanning uses actual symmetric
amplitudes, with no appeal to spanning of a larger class of matrices.
-/

noncomputable section
namespace Bandgap.Jet

/-- Contraction of one projector coefficient against vectors `v,w`. -/
def scalar (d : ℕ) (q v w : Vec) : Exp d → ℝ := fun a =>
  ∑ k, ∑ l, v k * w l * X q k l d (fun t => (a.val t).val)

def scalarSpans (d : ℕ) : Prop :=
  ∀ (v w : Vec), v ≠ 0 → w ≠ 0 →
    Submodule.span ℝ (Set.range (fun q : {q : Vec // q ≠ 0} =>
      scalar d q.val v w)) = ⊤

def realSpans (d : ℕ) : Prop :=
  Submodule.span ℝ (Set.range (fun p : {q : Vec // q ≠ 0} × {c : Carrier // c.B = 0} =>
    J d p.1.val p.2.val)) = ⊤

/-- This is the positivity input needed before averaging over rotations. -/
theorem exists_positive_real (d : ℕ) (hs : realSpans d) (f : E d →ₗ[ℝ] ℝ) (hf : f ≠ 0)
    (hn : ∀ q : Vec, q ≠ 0 → ∀ c : Carrier, c.B = 0 → 0 ≤ f (J d q c)) :
    ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, c.B = 0 ∧ 0 < f (J d q c) := by
  by_contra h
  apply hf
  apply LinearMap.ext_on_range hs
  rintro ⟨⟨q, hq⟩, ⟨c, hc⟩⟩
  change f (J d q c) = 0
  exact le_antisymm (le_of_not_gt (fun he => h ⟨q, hq, c, hc, he⟩)) (hn q hq c hc)

theorem scalar_swap (d : ℕ) (q v w : Vec) : scalar d q v w = scalar d q w v := by
  funext a
  unfold scalar
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j _ => ?_))
  rw [X_swap q j i, mul_comm (v j)]

private def pair (v w : Vec) : Carrier :=
  ⟨fun i j => v i * v j, fun i j => w i * w j,
    fun _ _ => mul_comm _ _, fun _ _ => mul_comm _ _⟩

private theorem pair_real (v : Vec) : (pair v 0).B = 0 := by
  funext i j
  simp [pair]

private def slice {d : ℕ} (m : Entry d → ℝ) : (Exp d → ℝ) →ₗ[ℝ] E d where
  toFun f a ij := m ij * f a
  map_add' := by
    intro x y
    funext a ij
    simp [mul_add]
  map_smul' := by
    intro r x
    funext a ij
    simp [mul_left_comm]

private def symFactor (d : ℕ) (v : Vec) (ij : Entry d) : ℝ := v ij.val.1 * v ij.val.2

private def skewFactor (d : ℕ) (v w : Vec) (ij : Entry d) : ℝ :=
  w ij.val.1 * v ij.val.2 - v ij.val.1 * w ij.val.2

private theorem real_rank_one (d : ℕ) (hd : d % 2 = 0) (q v : Vec) :
    J d q (pair v 0) = slice (symFactor d v) (scalar d q v v) := by
  funext a ij
  change _ = symFactor d v ij * scalar d q v v a
  simp only [J, multiplier, hd, if_true, pair, Pi.zero_apply, symFactor, scalar, Finset.mul_sum]
  refine Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun l _ => ?_))
  ring

private theorem odd_pair (d : ℕ) (hd : d % 2 ≠ 0) (q v w : Vec) :
    J d q (pair v w) = slice (skewFactor d v w) (scalar d q v w) := by
  funext a ij
  change _ = skewFactor d v w ij * scalar d q v w a
  calc
    _ = w ij.val.1 * v ij.val.2 * scalar d q w v a -
        v ij.val.1 * w ij.val.2 * scalar d q v w a := by
      simp only [J, multiplier, hd, if_false, pair, scalar, Finset.mul_sum,
        ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun l _ => ?_))
      ring
    _ = _ := by rw [scalar_swap d q w v, skewFactor, sub_mul]

variable {d : ℕ}

private theorem slice_mem (S : Submodule ℝ (E d)) (hs : scalarSpans d)
    (m : Entry d → ℝ) {v w : Vec} (hv : v ≠ 0) (hw : w ≠ 0)
    (h : ∀ q : Vec, q ≠ 0 → slice m (scalar d q v w) ∈ S)
    (f : Exp d → ℝ) : slice m f ∈ S := by
  have full : ⊤ ≤ S.comap (slice m) := by
    rw [← hs v w hv hw, Submodule.span_le]
    rintro _ ⟨⟨q, hq⟩, rfl⟩
    exact h q hq
  exact full (Submodule.mem_top (R := ℝ) (x := f))

def unitVec (i : Fin 3) : Vec := fun k => if k = i then 1 else 0

theorem unitVec_ne (i : Fin 3) : unitVec i ≠ 0 := by
  intro he
  simpa [unitVec] using congrFun he i

private theorem sum_unitVec_ne (i j : Fin 3) : unitVec i + unitVec j ≠ 0 := by
  intro he
  have h := congrFun he i
  by_cases hh : i = j
  · simp [unitVec, hh, one_add_one_eq_two] at h
  · simp [unitVec, hh, one_add_one_eq_two] at h

private def coord (b : Entry d) : Entry d → ℝ := fun t => if b = t then 1 else 0

private theorem coord_eq (b t : Entry d) :
    coord b t = unitVec b.val.1 t.val.1 * unitVec b.val.2 t.val.2 := by
  by_cases h : b = t
  · subst t
    simp [coord, unitVec]
  · by_cases h₁ : t.val.1 = b.val.1
    · have h₂ : t.val.2 ≠ b.val.2 := fun he => h (Subtype.ext (Prod.ext h₁ he)).symm
      simp [coord, unitVec, h, h₂]
    · simp [coord, unitVec, h, h₁]

private theorem ordered (b : Entry d) : b.val.1 ≤ b.val.2 := by
  have hb := b.property
  split at hb
  · exact hb
  · exact hb.le

private theorem rev_zero (b t : Entry d) (hb : b.val.1 < b.val.2) :
    unitVec b.val.2 t.val.1 * unitVec b.val.1 t.val.2 = 0 := by
  by_cases h₁ : t.val.1 = b.val.2
  · have h₂ : t.val.2 ≠ b.val.1 := by
      intro he
      have ho := ordered t
      rw [h₁, he] at ho
      exact (not_le_of_gt hb) ho
    simp [unitVec, h₂]
  · simp [unitVec, h₁]

private theorem all_slices (S : Submodule ℝ (E d))
    (h : ∀ (b : Entry d) (f : Exp d → ℝ), slice (coord b) f ∈ S) : S = ⊤ := by
  apply top_unique
  intro u _
  have he : (∑ b : Entry d, slice (coord b) (fun a => u a b)) = u := by
    funext a ij
    simp [Finset.sum_apply, slice, coord]
  rw [← he]
  exact S.sum_mem (fun b _ => h b _)

/-- In odd degrees, scalar spanning for the three distinct coordinate
pairs is enough. This smaller test is useful for exact low-degree checks. -/
theorem odd_of_axes (d : ℕ) (hd : d % 2 ≠ 0)
    (hs : ∀ i j : Fin 3, i ≠ j →
      Submodule.span ℝ (Set.range (fun q : {q : Vec // q ≠ 0} =>
        scalar d q.val (unitVec i) (unitVec j))) = ⊤) : spans d := by
  let S := Submodule.span ℝ (Set.range (fun p : {q : Vec // q ≠ 0} × Carrier =>
    J d p.1.val p.2))
  change S = ⊤
  apply all_slices
  intro b f
  have hb : b.val.1 < b.val.2 := by simpa [hd] using b.property
  have he : coord b = skewFactor d (unitVec b.val.2) (unitVec b.val.1) := by
    funext t
    rw [coord_eq, skewFactor, rev_zero b t hb, sub_zero]
  rw [he]
  have full : ⊤ ≤ S.comap (slice (skewFactor d (unitVec b.val.2) (unitVec b.val.1))) := by
    rw [← hs _ _ hb.ne', Submodule.span_le]
    rintro _ ⟨⟨q, hq⟩, rfl⟩
    change slice (skewFactor d (unitVec b.val.2) (unitVec b.val.1)) (scalar d q (unitVec b.val.2) (unitVec b.val.1)) ∈ S
    rw [← odd_pair d hd]
    exact Submodule.subset_span ⟨(⟨q, hq⟩, pair (unitVec b.val.2) (unitVec b.val.1)), rfl⟩
  exact full (Submodule.mem_top (R := ℝ) (x := f))

/-- The odd-degree antisymmetric columns span given the scalar hypothesis. -/
theorem spans_of_odd (d : ℕ) (hd : d % 2 ≠ 0) (hs : scalarSpans d) : spans d :=
  odd_of_axes d hd (fun i j _ => hs _ _ (unitVec_ne i) (unitVec_ne j))

/-- Polarization. Six rank-one matrices suffice for the symmetric block. -/
private theorem all_sym_slices (S : Submodule ℝ (E d))
    (ha : ∀ (i : Fin 3) (f : Exp d → ℝ), slice (symFactor d (unitVec i)) f ∈ S)
    (hp : ∀ i j : Fin 3, i ≠ j → ∀ f : Exp d → ℝ,
      slice (symFactor d (unitVec i + unitVec j)) f ∈ S) : S = ⊤ := by
  apply all_slices
  intro b f
  rcases (ordered b).eq_or_lt with he | hlt
  · have hc : coord b = symFactor d (unitVec b.val.2) := by
      funext t
      rw [coord_eq, he]
      rfl
    rw [hc]
    exact ha _ f
  · have hc : slice (coord b) f =
        slice (symFactor d (unitVec b.val.1 + unitVec b.val.2)) f -
        slice (symFactor d (unitVec b.val.1)) f - slice (symFactor d (unitVec b.val.2)) f := by
      funext a t
      have hz := rev_zero b t hlt
      simp only [slice, LinearMap.coe_mk, AddHom.coe_mk, coord_eq, symFactor, Pi.sub_apply,
        Pi.add_apply]
      rw [mul_add, add_mul, add_mul, hz]
      ring
    rw [hc]
    exact S.sub_mem (S.sub_mem (hp _ _ hlt.ne f) (ha _ f)) (ha _ f)

/-- At even degrees the real symmetric amplitudes alone suffice. -/
theorem realSpans_of_even (d : ℕ) (hd : d % 2 = 0) (hs : scalarSpans d) : realSpans d := by
  let S := Submodule.span ℝ (Set.range (fun p : {q : Vec // q ≠ 0} × {c : Carrier // c.B = 0} =>
    J d p.1.val p.2.val))
  change S = ⊤
  have hx (v : Vec) (hv : v ≠ 0) (f : Exp d → ℝ) : slice (symFactor d v) f ∈ S := by
    refine slice_mem _ hs _ hv hv ?_ f
    intro q hq
    rw [← real_rank_one d hd]
    exact Submodule.subset_span ⟨(⟨q, hq⟩, ⟨pair v 0, pair_real v⟩), rfl⟩
  exact all_sym_slices S (fun i => hx _ (unitVec_ne i))
    (fun i j _ => hx _ (sum_unitVec_ne i j))

/-- Negative test for one family of contracted scalar jets. -/
def scalarNegative (d : ℕ) (v : Vec) : Prop :=
  ∀ g : (Exp d → ℝ) →ₗ[ℝ] ℝ, g ≠ 0 → ∃ q : Vec, q ≠ 0 ∧ g (scalar d q v v) < 0

/-- A direct sign criterion for an even degree. Only the three coordinate
axes and their three pairwise sums are needed. This alternative criterion
has stronger scalar hypotheses than the scalar spanning reduction above. -/
theorem even_of_axes (d : ℕ) (hd : d % 2 = 0)
    (ha : ∀ i : Fin 3, scalarNegative d (unitVec i))
    (hp : ∀ i j : Fin 3, i ≠ j → scalarNegative d (unitVec i + unitVec j))
    (g : E d →ₗ[ℝ] ℝ) (hg : g ≠ 0) :
    ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, g (J d q c) < 0 := by
  by_contra h
  have hx (v : Vec) (hv : scalarNegative d v) (f : Exp d → ℝ) :
      slice (symFactor d v) f ∈ LinearMap.ker g := by
    have he : g.comp (slice (symFactor d v)) = 0 := by
      by_contra hne
      obtain ⟨q, hq, hn⟩ := hv _ hne
      apply h
      refine ⟨q, hq, pair v 0, ?_⟩
      rw [real_rank_one d hd]
      exact hn
    exact LinearMap.mem_ker.mpr (LinearMap.congr_fun he f)
  exact hg (LinearMap.ker_eq_top.mp (all_sym_slices (LinearMap.ker g)
    (fun i => hx _ (ha i)) (fun i j hij => hx _ (hp i j hij))))

/-- Rank-one scalar tests for arbitrary nonzero vectors also suffice. -/
theorem even_of_rank_one (d : ℕ) (hd : d % 2 = 0)
    (hs : ∀ v : Vec, v ≠ 0 → ∀ g : (Exp d → ℝ) →ₗ[ℝ] ℝ, g ≠ 0 →
      ∃ q : Vec, q ≠ 0 ∧ g (scalar d q v v) < 0)
    (g : E d →ₗ[ℝ] ℝ) (hg : g ≠ 0) :
    ∃ q : Vec, q ≠ 0 ∧ ∃ c : Carrier, g (J d q c) < 0 :=
  even_of_axes d hd (fun i => hs _ (unitVec_ne i)) (fun i j _ => hs _ (sum_unitVec_ne i j)) g hg

end Bandgap.Jet
