# What the Lean proofs establish

[Project overview](README.md) · [Paper](../photonic-bandgap.pdf) · [Audit](Audit.lean)

The paper proposes a gap at every index ratio greater than one. This companion gives the statement a precise meaning and checks parts of the reasoning. **The existence proof remains incomplete in Lean.** All the assumptions discussed below appear as parameters of theorems or definitions of propositions.

## 1. What counts as a gap?

[Maxwell.lean](Bandgap/Maxwell.lean) puts three complex field components in each of the electric, magnetic and displacement fields. Each component belongs to the full square-integrable space on a unit three-torus. Fractional cell coordinates make the periodic boundary condition automatic. Physical reciprocal lattice vectors come from an invertible real linear map $B$.

A mode has at least one nonzero electric or magnetic field. At every integer Fourier index $n$, write $p=k+Bn$. The equations tested by `Mode` are

$$
p\times\widehat E_n=\omega\widehat H_n,\qquad
p\times\widehat H_n=-\omega\widehat D_n,
\qquad D(x)=\varepsilon(x) E(x)\quad\text{almost everywhere}.
$$

The last equality is in physical space. It preserves coupling between Fourier coefficients. Testing all frequencies in an open interval and all real $k$ rules out gaps that exist only for sampled directions, one polarization or a finite matrix truncation.

- `Mode.gauss` derives both divergence conditions for nonzero frequency. `mode_iff_electric` also reconstructs the magnetic field from the electric equation. To keep the reconstruction in the square-integrable space, it applies the bounded Fourier multiplier $p/(1+|p|^2)$ by cross product to $\widehat E + \omega^2 \widehat D$, then divides by $\omega$. The electric equation gives the required curl identity even at $p=0$.
- `Geometry` requires positive measure for each phase. `Polyhedral` uses a finite collection of affine planes on a half-open cell. `Cubic` specializes the reciprocal map.
- `PolyhedralExistence` uses the exact permittivities $1$ and $\rho^2$. `QuantitativeClaim` uses the unrestricted supremum over periodic binary media. The width is $2(\omega_+-\omega_-)/(\omega_++\omega_-)$.
- `Candidate` combines these propositions. A Lean definition of a proposition gives no proof of it.
- `no_gap_at_one` constructs a transverse plane wave. `infimum_of_existence` uses the **hypothesis** that gaps exist at every larger ratio. This distinction is why the paper asks for an infimum.
- `candidate_of_windows_and_comparison` isolates `ScaledWindows` and `FrequencyComparison`. The first includes the construction of a medium and an actual interval with no modes. The second requires a mode somewhere in $[s/\rho,s]$ for every free frequency $s>0$. These are substantial open inputs.

The theorem `gSup_pos_iff` checks that a strictly positive supremum is equivalent to the existence of a gap at the given ratio. The formal statement uses the absence of real Bloch modes as in §1. A separate spectral theorem identifying it with a resolvent interval for a specific infinite-space operator has not been formalized here.

## 2. How a new coefficient can enter

[Matching.lean](Bandgap/Matching.lean) treats finite words in a differential operator expansion. The order used in code is $k=n-2$, and the index of the new coefficient is $r=k-d$ at homogeneous degree $d$. In the paper's notation a path of length $\ell$ has

$$
r=(\ell-2)+\sum_i s_i+(m-d).
$$

An extra factor or a derivative landing on a coefficient uses up order. Only a two-factor return with every derivative on the test wave can carry the new weight. Squaring the amplitude series accounts for all its partitions. The code implements the action of words and the two square roots. It permits variable coefficients and noncommuting products.

| Declaration | What to inspect |
| --- | --- |
| `Matching.degree_bound` | Terms above the allowed degree vanish. |
| `Matching.B_initial` and `Matching.B_dep` | The initial residual and dependence only on earlier weights. |
| `Matching.step` and `Matching.earlier_unchanged` | Linear entry of the new coefficient and preservation of previously matched equations. |
| [`Fields.matrix_step`](Bandgap/Fields.lean) | The calculation for real scalar fields and complex three-by-three matrix fields, pointwise. |
| [`Assembly.eliminate`](Bandgap/Assembly.lean) | A single right inverse produces corrections independent of test momentum, assuming `PolynomialData` and `Cone.Realizes`. |

The input words already have the prescribed degree bounds. The construction still has to supply them from the actual cutoff inverse, enumerate the return paths and verify the polynomial data for the residual and columns. Pointwise matching does not supply the smoothness and operator estimates required in the paper.

## 3. How the weights are chosen

[Jet.lean](Bandgap/Jet.lean) stores the monomial coefficients of $P(q+zp)$, where $P(q)=qq^T/|q|^2$. Multiplying by the denominator motivates a three-term recurrence. Even degrees store six symmetric entries per monomial. Odd degrees store three skew entries after removing the factor $i$. The recurrence itself defines the formal jets. The analytic Taylor expansion of the inverse is a separate obligation.

[Weights.lean](Bandgap/Weights.lean) defines `PositiveWeights D` using a finite family of integer wavevectors, distinct up to sign, and complex symmetric amplitudes. The joint column includes every degree from zero through $D$. [`Cone.Realizes`](Bandgap/Cone.lean) gives positive weights at the target, a linear right inverse, and a positive affine choice throughout a neighborhood. Its `span` theorem recovers full row rank.

The reduction `Weights.of_signs` takes a sign test at each positive degree. The remaining chain is

1. [ZeroDegree.lean](Bandgap/ZeroDegree.lean) supplies the degree-zero sign test using rank-one matrices. A single diagonal coordinate orients the identity ray.
2. [Scaling.lean](Bandgap/Scaling.lean) isolates the highest nonzero block of a functional by changing the grating length. Lower degrees cannot cancel a strictly negative top coefficient for all large reciprocal radii.
3. [Cone.lean](Bandgap/Cone.lean) uses compactness and separation to select finitely many columns and retain a uniform tolerance for perturbations.
4. [Residues.lean](Bandgap/Residues.lean) and [Lattice.lean](Bandgap/Lattice.lean) round all labels with one denominator. For $N$ labels, the first coordinates have different residues in $1,\ldots,N$ modulo $2N+1$. Neither zero nor an opposite pair can occur. A common dilation acts invertibly on the degree blocks and fixes the target.

### Checks that require no high-degree inputs

At degree one, [FirstOrder.lean](Bandgap/FirstOrder.lean) tests the off-diagonal entry $q_iq_j/|q|^2$ at three wavevectors. The first derivatives at $e_i$ and $e_j$ give the two coordinate monomials $p_j$ and $p_i$. The derivative at $(1,1,1)$ supplies the missing coordinate.

At degree two, [SecondOrder.lean](Bandgap/SecondOrder.lean) tests the rank-one case $v=w$. With $t=(v\cdot q)/|q|^2$, its quadratic coefficient multiplied by $|q|^2$ is

$$
\big((v-2tq)\cdot p\big)^2 - t^2|q|^2|p|^2.
$$

The first term reflects $v$ in the plane perpendicular to $q$. The proof checks the diagonal and cross terms separately. Testing a hypothetical nonnegative functional on the coordinate axes and on tilted directions from a 3–4–5 triangle forces it to vanish. This gives a direct degree-two check without invoking the general averaging argument.

### The paper's route for general degree

[`Reduction.positive_weights`](Bandgap/Reduction.lean) requires `Reduction.Inputs D`. The following two families of inputs are open.

1. **Scalar spanning.** For each degree from three through $D$ and nonzero $v,w$, the degree-$d$ Taylor coefficients of $(v\cdot q)(w\cdot q)/|q|^2$ as $q$ varies must span the scalar coefficient space. The polynomial divisibility argument in §3.1 is outside the checked proof. [JetSpan.lean](Bandgap/JetSpan.lean) handles the subsequent passage to matrix coefficients.
2. **Rotation and pairing.** For each even degree from four through $D$, one must construct the continuous action preserving the real columns and identify every invariant functional with a homogeneous equivariant tensor whose evaluation gives the stated contractions. [Averaging.lean](Bandgap/Averaging.lean) handles the compact-group averaging implication. [Invariants.lean](Bandgap/Invariants.lean) checks the rotation classification from the ray law, the algebra of the contractions and the sign witnesses. The representation and derivative pairing have to be justified for the actual coefficients.

The specialization `Reduction.order_ninety` has the hypothesis `Inputs 88`. No family of 549,720 or more grating pairs has been numerically constructed by this project.

## 4. An alternative calculation for future verification

This companion explores a second route, independent of the rotation argument. The analysis in this section is a **proposed derivation for review**. The resulting integral identity remains a hypothesis in [Moments.lean](Bandgap/Moments.lean). It is not a result of the axiom audit.

For $d\ge3$, let $f(q)=(v\cdot q)(w\cdot q)/|q|^2$. A linear functional $g$ on monomial coefficients acts on the degree-$d$ jet as $H_g(\partial)f$, with

$$
H_g(n)=\sum_{|a|=d}g(e_a)\frac{n^a}{a!},\qquad
Q(v,w,n)=3(v\cdot n)(w\cdot n)-(v\cdot w)|n|^2.
$$

Here $e_a$ denotes a coefficient basis vector. For $n\ne0$, the proposed identity is

$$
\int_{1<n\cdot q<2} H_g(\partial) f(q)\,dq
= c_d(n)\,Q(v,w,n)\,H_g(n),
$$

$$
c_d(n)=2\pi(-1)^{d-2}(d-3)!\,|n|^{-5}
\int_1^2 s^{2-d}\,ds.
$$

**Why this could work.** Set $u=n/|n|$ and $q=tu+y$, $y\perp u$. In the slab, $1/|n|<t<2/|n|$. Order-$d$ derivatives decay as $O(|q|^{-d})$, integrable over the two unbounded coordinates for $d>2$. Integrate first over the disk $|y|<R$. Any term with a tangential derivative is a boundary integral of a derivative of order $d-1$, bounded by $O(R^{2-d})$ uniformly in $t$. This leaves the pure normal derivative with multiplier $H_g(u)$.

The disk integral before differentiation, by angular averaging, is

$$
\frac{\pi}{2}\big(v\cdot w-(v\cdot u)(w\cdot u)\big)R^2
+\frac{\pi}{2}\,Q(v,w,u)\,t^2\log\frac{R^2+t^2}{t^2}.
$$

Differentiate at finite $R$. For $d\ge3$ the $R^2$ and $t^2\log R^2$ terms drop out. Derivatives of $t^2\log(1+t^2/R^2)$ tend uniformly to zero on the fixed interval. The remaining term is $-\pi Q(v,w,u)t^2\log t$. Its $d$th derivative gives the factor $2\pi(-1)^{d-2}(d-3)!\,t^{2-d}$. Substitution $s=|n|t$ contributes $|n|^{d-3}$, and the homogeneous factors contribute $|n|^{-2-d}$.

**What the identity would buy.** [Dual.lean](Bandgap/Dual.lean) uses the nonvanishing of a product of polynomials to detect any nonzero functional. For a rank-one amplitude $v=w$, a normal satisfying $Q(v,v,n)=0$ makes the integral zero. [Magic.lean](Bandgap/Magic.lean) supplies such slabs through any nonzero point for the six directions used in polarization. A continuous nonnegative response with zero integral must vanish on the entire open slab. This contradicts detection at a point where the response is nonzero. Odd degrees use spanning and conjugation. Degrees one and two require their own checks because the slab integrability argument starts at three.

## 5. What would still be needed for the paper

Even an unconditional proof of the positive-weights lemma would leave the analytic construction. Substantial steps include cutoff Taylor and remainder estimates uniform in Bloch phase, the auxiliary separable gap, exclusion of all physical modes, transfer to binary media by homogenization and compactness, and the frequency comparison. A successful build does not establish a usable bandwidth, a finite design, or tolerance to disorder or absorption.
