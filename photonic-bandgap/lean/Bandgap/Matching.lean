import Std

/-!
# The triangular matching calculation (Lemma 2.2)

All orders are arbitrary. The input is **finite formal data**, evaluated at any fixed
test momentum. `R` models real scalar fields and `A` complex matrix fields, with
pointwise operations. An operator coefficient is a list of matrix-weighted words in
momentum components. Normal ordering is carried out here, not assumed of the result:
a letter either differentiates the entire coefficient on its right or hits the test
wave. This permits arbitrary nonconstant weights and noncommuting matrices.

The analytical identification of the words with Taylor coefficients of the cutoff
inverse, the row enumeration and the projector formula for their principal symbols
are external to this calculation. Signs (including the overall minus for returns)
are absorbed in the supplied matrices. Theorems below check the dependence and
linear splitting for *any* such data of the specified degree.
-/

namespace Bandgap.Matching

variable {R A : Type} [Zero R] [Add R] [Mul R] [Zero A] [Add A] [Mul A]

/-- Only the algebraic laws used below. In the intended model `root₀ w = √(w/2)`
and `solve w h m = (h - m)/(2 * root₀ w)`, pointwise on strictly positive `w`.
`slow i` is -i times a partial derivative. `fast i` multiplies by pᵢ. -/
structure Rules (R A : Type) [Zero R] [Add R] [Mul R] [Zero A] [Add A] [Mul A] where
  positive : R → Prop
  half : R → R
  root₀ : R → R
  solve : R → R → R → R
  square : ∀ w, positive w → root₀ w * root₀ w = half w
  solve_eq : ∀ w h m, positive w →
    root₀ w * solve w h m + (m + solve w h m * root₀ w) = h
  addZeroR : ∀ x : R, x + 0 = x
  zeroAdd : ∀ x : A, 0 + x = x
  addZero : ∀ x : A, x + 0 = x
  addAssoc : ∀ x y z : A, x + y + z = x + (y + z)
  addSwap : ∀ x y z t : A, (x + y) + (z + t) = (x + z) + (y + t)
  mulZero : ∀ x : A, x * 0 = 0
  scale : R → A → A
  halve : A → A
  scaleHalf : ∀ r x, scale (half r) x = scale r (halve x)
  zeroScale : ∀ x, scale 0 x = 0
  scaleZero : ∀ r, scale r 0 = 0
  addScale : ∀ r s x, scale (r + s) x = scale r x + scale s x
  scaleAdd : ∀ r x y, scale r (x + y) = scale r x + scale r y
  mulScale : ∀ x r y, x * scale r y = scale r (x * y)
  prodScale : ∀ r s x y, scale r x * scale s y = scale (r * s) (x * y)
  slow : Nat → A → A
  fast : Nat → A → A
  slowZero : ∀ i, slow i 0 = 0
  fastZero : ∀ i, fast i 0 = 0
  fastScale : ∀ i r x, fast i (scale r x) = scale r (fast i x)

variable (L : Rules R A)

/-! ## Finite sums and the two square roots -/

def total {B : Type} [Zero B] [Add B] : (n : Nat) → (Fin n → B) → B
  | 0, _ => 0
  | n+1, f => total n (fun i => f i.castSucc) + f (Fin.last n)

/-- Inclusive sum, indexing both ends explicitly for the square-root recursion. -/
def through {B : Type} [Zero B] [Add B] (n : Nat) (f : Nat → B) : B :=
  f 0 + total n (fun i => f (i.val+1))

theorem through_congr {B : Type} [Zero B] [Add B] {n : Nat} {f g : Nat → B}
    (h : ∀ i, i ≤ n → f i = g i) : through n f = through n g := by
  unfold through
  rw [h 0 (Nat.zero_le _)]
  have he : (fun i : Fin n => f (i.val+1)) = (fun i : Fin n => g (i.val+1)) :=
    funext fun i => h _ i.isLt
  rw [he]

include L in
theorem total_zero (n : Nat) : total n (fun _ => (0 : A)) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => rw [total, ih, L.addZero]

include L in
theorem through_zero {n : Nat} {f : Nat → A} (h : ∀ i, i ≤ n → f i = 0) :
    through n f = 0 := by
  rw [through_congr (g := fun _ => 0) h, through, total_zero L, L.addZero]

theorem total_scale (n : Nat) (f : Fin n → R) (x : A) :
    total n (fun i => L.scale (f i) x) = L.scale (total n f) x := by
  induction n with
  | zero => exact (L.zeroScale x).symm
  | succ n ih => rw [total, total, ih (fun i => f i.castSucc), L.addScale]

theorem through_scale (n : Nat) (f : Nat → R) (x : A) :
    through n (fun i => L.scale (f i) x) = L.scale (through n f) x := by
  rw [through, through, total_scale L _ (fun i => f (i.val+1)), L.addScale]

/-- The actual recursive coefficients of √(w(z)/2). -/
def root (w : Nat → R) : Nat → R
  | 0 => L.root₀ (w 0)
  | n+1 => L.solve (w 0) (L.half (w (n+1)))
      (total n fun i => root w (i.val+1) * root w (n-i.val))
termination_by n => n
decreasing_by all_goals omega

theorem root_product (w : Nat → R) (hw : L.positive (w 0)) (r : Nat) :
    through r (fun s => root L w s * root L w (r-s)) = L.half (w r) := by
  cases r with
  | zero =>
    simp only [through, total, Nat.sub_zero, root, L.addZeroR]
    exact L.square _ hw
  | succ n =>
    rw [through, total]
    simp only [Fin.val_last, Nat.sub_zero, Nat.sub_self,
      Nat.succ_sub_succ_eq_sub]
    conv => lhs; lhs; lhs; rw [root]
    conv => lhs; rhs; rhs; rhs; rw [root]
    conv => lhs; lhs; rhs; rw [root]
    conv => lhs; rhs; rhs; lhs; rw [root]
    exact L.solve_eq _ _ _ hw

theorem root_congr {w v : Nat → R} (n : Nat) (h : ∀ i, i ≤ n → w i = v i) :
    root L w n = root L v n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    cases n with
    | zero => rw [root, root, h 0 (by omega)]
    | succ n =>
      rw [root, root, h 0 (by omega), h (n+1) (by omega)]
      apply congrArg (L.solve _ _)
      apply congrArg (total n)
      funext i
      rw [ih (i.val+1) (by omega) (fun a ha => h a (by omega)),
          ih (n-i.val) (by omega) (fun a ha => h a (by omega))]

/-! ## Right derivatives, including all hits on variable coefficients -/

/-- Homogeneous degree is the argument of a symbol, with momentum fixed. -/
abbrev Symbol (A : Type) := Nat → A

def pureCoeff (x : A) : Symbol A
  | 0 => x
  | _+1 => 0

def Bounded (f : Symbol A) (n : Nat) : Prop := ∀ d, n < d → f d = 0

omit [Add A] [Mul A] in
theorem pure_bound (x : A) (n : Nat) : Bounded (pureCoeff x) n := by
  intro d hd
  cases d with
  | zero => omega
  | succ => rfl

/-- Product rule on the right-normal symbol of a field times a plane wave. -/
def letter (i : Nat) (f : Symbol A) : Symbol A
  | 0 => L.slow i (f 0)
  | d+1 => L.slow i (f (d+1)) + L.fast i (f d)

def word : List Nat → Symbol A → Symbol A
  | [], f => f
  | i :: is, f => letter L i (word is f)

theorem word_bound (is : List Nat) {f : Symbol A} {n : Nat} (hf : Bounded f n) :
    Bounded (word L is f) (n + is.length) := by
  induction is with
  | nil => exact hf
  | cons i is ih =>
    intro d hd
    rw [List.length_cons] at hd
    cases d with
    | zero => omega
    | succ d =>
      rw [word, letter, ih _ (by omega), ih _ (by omega), L.slowZero, L.fastZero, L.zeroAdd]

/-- A word of length m cannot access degree q for a requested d with d > q+m.
The agreement is of entire fields, so differentiated earlier data are allowed. -/
theorem word_dep (is : List Nat) {f g : Symbol A} (d : Nat)
    (h : ∀ q, d ≤ q + is.length → f q = g q) : word L is f d = word L is g d := by
  induction is generalizing d with
  | nil => exact h d (by simp)
  | cons i is ih =>
    simp only [List.length_cons] at h
    cases d with
    | zero => rw [word, word, letter, letter, ih 0 (fun q hq => h q (by omega))]
    | succ d => rw [word, word, letter, letter, ih (d+1) (fun q hq => h q (by omega)),
                    ih d (fun q hq => h q (by omega))]

/-- Every slow hit is excluded at top degree, even for spatially varying r. -/
theorem word_top (is : List Nat) (r : R) (x : A) :
    word L is (pureCoeff (L.scale r x)) is.length =
      L.scale r (word L is (pureCoeff x) is.length) := by
  induction is with
  | nil => rfl
  | cons i is ih =>
    rw [List.length_cons, word, word, letter, letter,
        word_bound L is (pure_bound _ 0) _ (by omega),
        word_bound L is (pure_bound x 0) _ (by omega), L.slowZero,
        L.zeroAdd, L.zeroAdd, ih, L.fastScale]

/-- One summand of a supplied inverse Taylor polynomial at order m. -/
structure Atom (A : Type) (m : Nat) where
  matrix : A
  indices : List Nat
  degree : indices.length ≤ m

abbrev Block (A : Type) (m : Nat) := List (Atom A m)
abbrev Inverse (A : Type) := (m : Nat) → Block A m

def act {m : Nat} : Block A m → Symbol A → Symbol A
  | [], _, _ => 0
  | a :: rest, f, d => a.matrix * word L a.indices f d + act rest f d

theorem act_bound {m : Nat} (a : Block A m) {f : Symbol A} {n : Nat} (hf : Bounded f n) :
    Bounded (act L a f) (n + m) := by
  intro d hd
  induction a with
  | nil => rfl
  | cons a rest ih =>
    have ha := a.degree
    rw [act, word_bound L a.indices hf _ (by omega), L.mulZero, L.zeroAdd, ih]

theorem act_dep {m : Nat} (a : Block A m) {f g : Symbol A} (d : Nat)
    (h : ∀ q, d ≤ q + m → f q = g q) : act L a f d = act L a g d := by
  induction a with
  | nil => rfl
  | cons a rest ih =>
    have ha := a.degree
    rw [act, act, ih, word_dep L a.indices (g := g) d (fun q hq => h q (by omega))]

theorem act_top {m : Nat} (a : Block A m) (r : R) (x : A) :
    act L a (pureCoeff (L.scale r x)) m = L.scale r (act L a (pureCoeff x) m) := by
  induction a with
  | nil => exact (L.scaleZero r).symm
  | cons a rest ih =>
    rw [act, act, ih, L.scaleAdd]
    have ha := a.degree
    by_cases h : a.indices.length = m
    · have ht := word_top L a.indices r x
      rw [h] at ht
      rw [ht, L.mulScale]
    · rw [word_bound L a.indices (pure_bound _ 0) _ (by omega),
          word_bound L a.indices (pure_bound _ 0) _ (by omega), L.mulZero, L.scaleZero]

/-! ## Arbitrary alternating products U R U ··· R U, V = z U -/

variable {J : Type}
abbrev Weights (J R : Type) := J → Nat → R

def Agree (b : Nat) (w v : Weights J R) : Prop := ∀ j i, i < b → w j i = v j i

/-- A central displacement has its one extra power of z. -/
inductive Factor (J A : Type) where
  | grating (j : J) (matrix : A)
  | dc (matrix : A)

def amp (w : Weights J R) : Factor J A → Nat → A
  | .grating j x, s => L.scale (root L (w j) s) x
  | .dc x, s => if s = 1 then x else 0

theorem amp_dep {w v : Weights J R} {b : Nat} (h : Agree b w v) (u : Factor J A)
    {s : Nat} (hs : s < b) : amp L w u s = amp L v u s := by
  cases u with
  | dc => rfl
  | grating j x =>
    rw [amp, amp, root_congr L (w := w j) (v := v j) s (fun i hi => h j i (by omega))]

inductive Chain (J A : Type) where
  | last (u : Factor J A)
  | more (u : Factor J A) (a : Inverse A) (tail : Chain J A)

def length : Chain J A → Nat
  | .last _ => 1
  | .more _ _ t => length t + 1

/-- n is the power after stripping one z per V. Pick m from the first inverse,
s from the first U, n-m-s from the remaining nested product. -/
def slice (w : Weights J R) (u : Factor J A) (a : Inverse A)
    (tail : Nat → Symbol A) (n d m : Nat) : A :=
  through (n-m) fun s => amp L w u s * act L (a m) (tail (n-m-s)) d

def jet (w : Weights J R) : Chain J A → Nat → Symbol A
  | .last u, n => pureCoeff (amp L w u n)
  | .more u a t, n => fun d => through n (slice L w u a (jet w t) n d)

theorem jet_bound (w : Weights J R) (t : Chain J A) (n : Nat) :
    Bounded (jet L w t n) n := by
  induction t generalizing n with
  | last u => exact pure_bound _ _
  | more u a t ih =>
    intro d hd
    rw [jet]
    apply through_zero L
    intro m hm
    unfold slice
    apply through_zero L
    intro s hs
    rw [act_bound L (a m) (ih _) _ (by omega), L.mulZero]

/-- Strict loss budget. In the equality case the pair calculation below is needed. -/
theorem jet_dep {w v : Weights J R} {b : Nat} (h : Agree b w v)
    (t : Chain J A) (n d : Nat) (hnd : n < d + b) :
    jet L w t n d = jet L v t n d := by
  induction t generalizing n d with
  | last u =>
    cases d with
    | zero => rw [jet, jet, amp_dep L h u (s := n) (by omega)]
    | succ => rfl
  | more u a t ih =>
    rw [jet, jet]
    apply through_congr
    intro m hm
    unfold slice
    apply through_congr
    intro s hs
    by_cases hb : s < b
    · rw [amp_dep L h u hb]
      apply congrArg (_ * ·)
      apply act_dep
      exact fun q hq => ih _ _ (by omega)
    · rw [act_bound L (a m) (jet_bound L w t _) _ (by omega),
          act_bound L (a m) (jet_bound L v t _) _ (by omega), L.mulZero, L.mulZero]

/-- Actual coefficient at z^(k+2), d, after restoring all stripped powers. -/
def contribution (w : Weights J R) (t : Chain J A) (k d : Nat) : A :=
  if length t ≤ k+2 then jet L w t (k+2-length t) d else 0

theorem long_dep {w v : Weights J R} {b : Nat} (h : Agree b w v)
    {t : Chain J A} (ht : 3 ≤ length t) {k d : Nat} (hk : k ≤ d + b) :
    contribution L w t k d = contribution L v t k d := by
  unfold contribution
  split
  · exact jet_dep L h _ _ _ (by omega)
  · rfl

theorem long_zero (w : Weights J R) {t : Chain J A} (ht : 3 ≤ length t)
    {k d : Nat} (hk : k ≤ d) : contribution L w t k d = 0 := by
  unfold contribution
  split
  · exact jet_bound L w t _ _ (by omega)
  · rfl

/-! ## Isolating exactly one inverse order in a two-factor return -/

include L in
theorem total_add (n : Nat) (f g : Fin n → A) :
    total n (fun i => f i + g i) = total n f + total n g := by
  induction n with
  | zero => exact (L.zeroAdd 0).symm
  | succ n ih =>
    rw [total, ih (fun i => f i.castSucc) (fun i => g i.castSucc), total, total,
        L.addSwap]

include L in
theorem through_add (n : Nat) (f g : Nat → A) :
    through n (fun i => f i + g i) = through n f + through n g := by
  unfold through
  rw [total_add L n (fun i => f (i.val+1)) (fun i => g (i.val+1)), L.addSwap]

include L in
theorem total_mark (n d : Nat) (x : A) :
    total n (fun i => if i.val = d then x else 0) = if d < n then x else 0 := by
  induction n with
  | zero => simp [total]
  | succ n ih =>
    rw [total]
    change total n (fun i => if i.val = d then x else 0) + (if n = d then x else 0) = _
    rw [ih]
    split <;> split <;> split <;> first | omega | apply L.addZero | apply L.zeroAdd

include L in
theorem through_mark {n d : Nat} (h : d ≤ n) (x : A) :
    through n (fun i => if i = d then x else 0) = x := by
  cases d with
  | zero => simp [through, total_zero L, L.addZero]
  | succ d =>
    simp only [through, Nat.succ.injEq, Nat.zero_ne_add_one, if_false, L.zeroAdd]
    rw [total_mark L, if_pos (by omega)]

/-- Signed pair data. For an inner row +q, use C on the left and its conjugate
on the right; for -q these matrices exchange places. Each block represents -R. -/
structure Pair (A : Type) where
  left : A
  right : A
  inverse : Inverse A

def two (j : J) (p : Pair A) : Chain J A :=
  .more (.grating j p.left) p.inverse (.last (.grating j p.right))

def part (w : Weights J R) (j : J) (p : Pair A) (k d : Nat) : Nat → A :=
  slice L w (.grating j p.left) p.inverse
    (jet L w (.last (.grating j p.right))) k d

theorem pair_sum (w : Weights J R) (j : J) (p : Pair A) (k d : Nat) :
    contribution L w (two j p) k d = through k (part L w j p k d) := by
  have hl : length (two j p) = 2 := rfl
  rw [contribution, hl, if_pos (by omega), Nat.add_sub_cancel, two, jet]
  rfl

def principal (p : Pair A) (d : Nat) : A :=
  p.left * act L (p.inverse d) (pureCoeff p.right) d

theorem part_below (w : Weights J R) (j : J) (p : Pair A)
    {k d m : Nat} (hm : m < d) : part L w j p k d m = 0 := by
  unfold part slice
  apply through_zero L
  intro s hs
  rw [jet, act_bound L (p.inverse m) (pure_bound _ 0) _ (by omega), L.mulZero]

theorem part_top (w : Weights J R) (j : J) (p : Pair A) (hw : L.positive (w j 0))
    (k d : Nat) : part L w j p k d d =
      L.scale (w j (k-d)) (L.halve (principal L p d)) := by
  unfold part slice
  rw [← L.scaleHalf, ← root_product L (w j) hw (k-d), ← through_scale]
  apply through_congr
  intro s hs
  rw [jet, amp, amp, act_top, L.prodScale]
  rfl

def remainder (w : Weights J R) (j : J) (p : Pair A) (k d : Nat) : A :=
  through k fun m => if d < m then part L w j p k d m else 0

theorem remainder_dep {w v : Weights J R} {b : Nat} (h : Agree b w v)
    (j : J) (p : Pair A) {k d : Nat} (hk : k ≤ d + b) :
    remainder L w j p k d = remainder L v j p k d := by
  unfold remainder
  apply through_congr
  intro m hm
  split
  · unfold part slice
    apply through_congr
    intro s hs
    rw [jet, jet, amp_dep L h _ (s := s) (by omega),
        amp_dep L h _ (s := k-m-s) (by omega)]
  · rfl

theorem remainder_zero (w : Weights J R) (j : J) (p : Pair A) (d : Nat) :
    remainder L w j p d d = 0 := by
  apply through_zero L
  intro m hm
  rw [if_neg (by omega)]

theorem pair_split (w : Weights J R) (j : J) (p : Pair A) (hw : L.positive (w j 0))
    {k d : Nat} (hd : d ≤ k) :
    contribution L w (two j p) k d =
      remainder L w j p k d + L.scale (w j (k-d)) (L.halve (principal L p d)) := by
  rw [pair_sum, remainder, ← part_top L w j p hw, ← through_mark L hd (part L w j p k d d), ← through_add L]
  apply through_congr
  intro m hm
  by_cases h : m = d
  · subst m
    rw [if_pos rfl, if_neg (Nat.lt_irrefl _), L.zeroAdd]
  · rw [if_neg h, L.addZero]
    split
    · rfl
    · exact part_below L w j p (by omega)

/-! ## Assembly over all carriers and all longer returns -/

variable {K M : Nat}

/-- The four direct terms encode -I at z², -F₁ at z⁴ (degrees zero and one)
and -F₀ at z⁸. K counts carrier pairs, M counts longer return paths. -/
structure Data (A : Type) (K M : Nat) where
  pairs : Fin K → Bool → Pair A
  paths : Fin M → Chain (Fin K) A
  long : ∀ i, 3 ≤ length (paths i)
  minusI : A
  minusF₁₀ : A
  minusF₁₁ : A
  minusF₀ : A

variable (T : Data A K M)

def direct (k d : Nat) : A :=
  if k = 0 ∧ d = 0 then T.minusI
  else if k = 2 ∧ d = 0 then T.minusF₁₀
  else if k = 2 ∧ d = 1 then T.minusF₁₁
  else if k = 6 ∧ d = 0 then T.minusF₀
  else 0

def longSum (w : Weights (Fin K) R) (k d : Nat) : A :=
  total M fun i => contribution L w (T.paths i) k d

def returns (w : Weights (Fin K) R) (k d : Nat) (j : Fin K) : A :=
  contribution L w (two j (T.pairs j true)) k d +
  contribution L w (two j (T.pairs j false)) k d

def old (w : Weights (Fin K) R) (k d : Nat) (j : Fin K) : A :=
  remainder L w j (T.pairs j true) k d + remainder L w j (T.pairs j false) k d

/-- Half of each ordered principal product, summed over both signs. -/
def column (d : Nat) (j : Fin K) : A :=
  L.halve (principal L (T.pairs j true) d) + L.halve (principal L (T.pairs j false) d)

def combine (d : Nat) (c : Fin K → R) : A :=
  total K fun j => L.scale (c j) (column L T d j)

/-- Raw residual, indexed by k = n - 2 and degree d. -/
def E (w : Weights (Fin K) R) (k d : Nat) : A :=
  direct T k d + longSum L T w k d + total K (returns L T w k d)

/-- Explicit earlier-order part. -/
def B (w : Weights (Fin K) R) (k d : Nat) : A :=
  direct T k d + longSum L T w k d + total K (old L T w k d)

def Positive (w : Weights (Fin K) R) : Prop := ∀ j, L.positive (w j 0)

theorem combine_add (d : Nat) (c e : Fin K → R) :
    combine L T d (fun j => c j + e j) = combine L T d c + combine L T d e := by
  unfold combine
  simp only [L.addScale]
  exact total_add L _ _ _

theorem longSum_zero (w : Weights (Fin K) R) {k d : Nat} (hk : k ≤ d) :
    longSum L T w k d = 0 := by
  rw [longSum, ← total_zero L M]
  exact congrArg (total M) (funext fun i => long_zero L w (T.long i) hk)

theorem two_above (w : Weights (Fin K) R) (j : Fin K) (p : Pair A)
    {k d : Nat} (hk : k < d) : contribution L w (two j p) k d = 0 := by
  have hl : length (two j p) = 2 := rfl
  rw [contribution, hl, if_pos (by omega), Nat.add_sub_cancel]
  exact jet_bound L w _ _ _ hk

/-- Degree bound of the full residual coefficient at order k+2. -/
theorem degree_bound (w : Weights (Fin K) R) {k d : Nat} (hk : k < d) :
    E L T w k d = 0 := by
  have hd : direct T k d = 0 := by
    rw [direct, if_neg (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  rw [E, hd, longSum_zero L T w (by omega), L.zeroAdd, L.zeroAdd, ← total_zero L K]
  apply congrArg (total K)
  funext j
  rw [returns, two_above L w j _ hk, two_above L w j _ hk, L.zeroAdd]

theorem B_dep {w v : Weights (Fin K) R} {b : Nat} (h : Agree b w v)
    {k d : Nat} (hk : k ≤ d + b) : B L T w k d = B L T v k d := by
  have hlong : longSum L T w k d = longSum L T v k d :=
    congrArg (total M) (funext fun i => long_dep L h (T.long i) hk)
  rw [B, B, hlong]
  apply congrArg (direct T k d + longSum L T v k d + ·)
  apply congrArg (total K)
  funext j
  rw [old, old, remainder_dep L h j _ hk, remainder_dep L h j _ hk]

theorem B_initial (w : Weights (Fin K) R) (d : Nat) :
    B L T w d d = if d = 0 then T.minusI else 0 := by
  have h : total K (old L T w d d) = 0 := by
    rw [← total_zero L K]
    apply congrArg (total K)
    funext j
    rw [old, remainder_zero, remainder_zero, L.zeroAdd]
  rw [B, h, longSum_zero L T w (by omega), L.addZero, L.addZero]
  simp only [direct, and_self, if_neg (show ¬(d = 2 ∧ d = 0) by omega),
    if_neg (show ¬(d = 2 ∧ d = 1) by omega), if_neg (show ¬(d = 6 ∧ d = 0) by omega)]

/-- Lemma 2.2, equation (step). The sum multiplying w_{j,k-d} contains no
operators acting on these fields. No smoothness restriction on earlier weights
is needed for this formal identity. -/
theorem step {w : Weights (Fin K) R} (hw : Positive L w) {k d : Nat} (hd : d ≤ k) :
    E L T w k d = B L T w k d + combine L T d (fun j => w j (k-d)) := by
  rw [E, B, combine, L.addAssoc _ (total K _) _, ← total_add L]
  apply congrArg (direct T k d + longSum L T w k d + ·)
  apply congrArg (total K)
  funext j
  rw [returns, pair_split L w j _ (hw j) hd, pair_split L w j _ (hw j) hd,
      L.addSwap, old, column, L.scaleAdd]

/-- A correction at step b and any later changes preserve all earlier equations. -/
theorem earlier_unchanged {w v : Weights (Fin K) R} {b : Nat} (h : Agree b w v)
    (hw : Positive L w) (hv : Positive L v) {k d : Nat} (hk : k < d + b) :
    E L T w k d = E L T v k d := by
  by_cases hd : d ≤ k
  · rw [step L T hw hd, step L T hv hd, B_dep L T h (by omega)]
    exact congrArg (fun c => B L T v k d + combine L T d c)
      (funext fun j => h j (k-d) (by omega))
  · rw [degree_bound L T w (by omega), degree_bound L T v (by omega)]

/-! ## Simultaneous finite matching at **all** test momenta

The following corollary isolates the remaining linear algebra obligation. In
particular `c` has to work uniformly for all momenta, not independently for
each one. Solvability for previously matched rows is an explicit hypothesis.
-/

section
variable {P : Type} (ops : P → Rules R A) (dat : P → Data A K M)

/-- Agreement with the target through steps strictly below b, at all orders ≤ D+2. -/
def Ready (D b : Nat) (w : Weights (Fin K) R) : Prop :=
  (0 < b → ∀ p, Positive (ops p) w) ∧
  ∀ p d r, r < b → d+r ≤ D → E (ops p) (dat p) w (d+r) d = 0

/-- At a step with all earlier equations solved, one vector of coefficient
fields must solve the remaining linear system. Only step zero needs positivity. -/
def CanMatch (D : Nat) : Prop :=
  ∀ b, b ≤ D → ∀ w, Ready ops dat D b w → ∃ c : Fin K → R,
    (b = 0 → ∀ p j, (ops p).positive (c j)) ∧
    ∀ p d, d+b ≤ D → B (ops p) (dat p) w (d+b) d + combine (ops p) (dat p) d c = 0

theorem extend {D : Nat} (h : CanMatch ops dat D) (b : Nat) (hb : b ≤ D)
    (w : Weights (Fin K) R) (hw : Ready ops dat D b w) :
    ∃ v, Ready ops dat D (b+1) v ∧ Agree b w v := by
  obtain ⟨c, hc, he⟩ := h b hb w hw
  let v : Weights (Fin K) R := fun j s => if s = b then c j else w j s
  have hv : Agree b w v := by
    intro j i hi
    simp [v, show i ≠ b by omega]
  have hp : ∀ p, Positive (ops p) v := by
    intro p j
    by_cases h0 : b = 0
    · simpa [v, h0] using hc h0 p j
    · rw [← hv j 0 (by omega)]
      exact hw.1 (by omega) p j
  refine ⟨v, ⟨fun _ => hp, ?_⟩, hv⟩
  intro p d r hr hdr
  by_cases hrb : r = b
  · subst r
    rw [step _ _ (hp p) (by omega), ← B_dep _ _ hv (by omega), Nat.add_sub_cancel_left]
    have hvb : (fun j => v j b) = c := by funext j; simp [v]
    rw [hvb]
    exact he p d hdr
  · rw [← earlier_unchanged _ _ hv (hw.1 (by omega) p) (hp p) (by omega)]
    exact hw.2 p d r (by omega) hdr

/-- Conditional elimination for every finite order, including the case D=0.
The resulting weights above index D are unused. -/
theorem finite_matching {D : Nat} (h : CanMatch ops dat D) :
    ∃ w : Weights (Fin K) R, (∀ p, Positive (ops p) w) ∧
      ∀ p k d, k ≤ D → E (ops p) (dat p) w k d = 0 := by
  have ind : ∀ b, b ≤ D+1 → ∃ w, Ready ops dat D b w := by
    intro b hb
    induction b with
    | zero =>
      exact ⟨fun _ _ => 0, fun h0 => by omega, fun _ _ _ hr => by omega⟩
    | succ b ih =>
      obtain ⟨w, hw⟩ := ih (by omega)
      obtain ⟨v, hv, _⟩ := extend ops dat h b (by omega) w hw
      exact ⟨v, hv⟩
  obtain ⟨w, hw⟩ := ind (D+1) (Nat.le_refl _)
  refine ⟨w, hw.1 (by omega), ?_⟩
  intro p k d hk
  by_cases hd : d ≤ k
  · have he := hw.2 p d (k-d) (by omega) (by omega)
    rwa [Nat.add_sub_of_le hd] at he
  · exact degree_bound _ _ _ (by omega)

end
end Bandgap.Matching
