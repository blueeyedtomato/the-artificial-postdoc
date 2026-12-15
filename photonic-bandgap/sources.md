# Source notes for the photonic bandgap manuscript

Page numbers refer to the linked texts.

## Low-contrast designs, quasiperiodic and periodic

L. Maiwald et al., [The limits for complete photonic bandgaps in low-contrast media](https://arxiv.org/abs/1909.09521) (2019). The abstract (p. 1) and conclusion (p. 10) describe an analytical estimate predicting a positive complete gap at arbitrarily small contrast in two and three dimensions. In the 3D simulation at an index ratio of 1.6, the emitted power approached a nonzero level as the sample grew (Fig. 7, p. 9). The authors report almost 10 dB of suppression and leave the residual leakage unexplained.

L. Maiwald et al., [Control over Light Emission in Low-Refractive-Index Artificial Materials Inspired by Reciprocal Design](https://doi.org/10.1002/adom.202100785), *Advanced Optical Materials* **10**, 2100785 (2022). The [journal article](https://mediatum.ub.tum.de/doc/1654784/document.pdf) extends the 2019 study.

- The abstract, first-order approximation on p. 2 and Eqs. (4)–(5) on p. 3 describe quasiperiodic leveled-wave structures. Optimizing the number of superposed gratings gives a predicted complete gap at arbitrarily small positive index contrast in 2D and 3D.
- Section 5 and Fig. 4 (p. 5) report almost 10 dB of emission suppression in 3D at index ratios of 1.6 and 1.38. The simulations still show propagating channels.
- Section 6 and Fig. 5 (pp. 5–6) describe a separate transmission experiment. The authors printed structures with a 2.825 mm grating period in a polymer of index about 1.59. They measured about 6 dB of microwave transmission suppression near 40 GHz over the sampled angles. These finite-sample measurements do not establish a complete gap.

S. Saha, M. E. Mustafa, M. Eich and A. Yu. Petrov, [10 dB emission suppression in a structured low index medium](https://doi.org/10.1364/JOSAB.477576), *Journal of the Optical Society of America B* **40**(4), 900–904 (2023). The journal abstract reports nearly contrast-independent suppression down to an index ratio of 1.30. Section IV and Fig. 4 of the [preprint](https://arxiv.org/abs/2209.15463) (p. 5) put the best simulated emission level near −10 dB after optimizing the grating count. The model misses the remaining leakage. In §V (p. 7 of the preprint), the authors say they cannot confirm an omnidirectional gap. They expect comparable suppression at still lower contrasts with more gratings, allow that a complete gap may be impossible in low-index 3D structures, and leave the minimum leakage open. They give no impossibility proof.

A. Itin, [Packing the Bragg sphere: complete three-dimensional photonic band gaps at the refractive index of polymers (1.55)](https://arxiv.org/abs/2611.32789v1), arXiv:2611.32789v1 (November 2026).

- The abstract and introduction (p. 1) place earlier established complete 3D gaps in ordinary dielectrics at index ratios around 1.9 or higher. Itin searches periodic crystals with large cells.
- Tables I (p. 4) and S6a (p. 15) report the lowest ratio in this study as 1.5468, rounded to 1.547. The gap above band 136 is 0.252% of the midgap frequency at resolution 40 and 0.308% at resolution 80 on the refined band-edge set. The body-centered cubic label refers to the translation lattice. Band numbers use its primitive cell (§S1, p. 8).
- Itin describes these results as strong numerical evidence. Section S5 (pp. 11–13) explains the limits of the finite plane-wave checks and why they do not constitute a computer-assisted proof for the full Maxwell equations.
- Section S7, Eq. (S6) (p. 14), gives a separate necessary condition on the index ratio in terms of the free bands for the specified lattice, band number and target fractional width. Satisfying the condition alone cannot establish a gap.

## A rigorous planar high-contrast example

A. Figotin and P. Kuchment, [Band-Gap Structure of Spectra of Periodic Dielectric and Acoustic Media. II. Two-Dimensional Photonic Crystals](https://doi.org/10.1137/S0036139995285236), *SIAM Journal on Applied Mathematics* **56** (1996), 1561–1620.

The [indexed abstract](https://api.openalex.org/works/https://doi.org/10.1137/S0036139995285236) describes a series of gaps for parallel square air columns in a lossless dielectric host, at sufficiently large host permittivity ζ with relative spacing d such that ζd ≫ 1 and ζd² ≪ 1. This is a planar photonic-crystal result. The parameter ζ is the dielectric constant, not the refractive-index ratio.

## A periodic Maxwell construction with piecewise constant coefficients

N. Filonov, [Gaps in the Spectrum of the Maxwell Operator with Periodic Coefficients](https://doi.org/10.1007/s00220-003-0904-7), *Communications in Mathematical Physics* **240** (2003), 161–170. The [publisher’s abstract](https://link.springer.com/article/10.1007/s00220-003-0904-7) confirms the periodic Maxwell gap construction with piecewise constant coefficients. The abstract leaves the relation between permittivity and permeability unspecified.

N. Filonov and F. Klopp, [Absolutely Continuous Spectrum for the Isotropic Maxwell Operator with Coefficients that are Periodic in Some Directions and Decay in Others](https://doi.org/10.1007/s00220-005-1303-z), *Communications in Mathematical Physics* **258** (2005), 75–85. In [arXiv:math-ph/0406045v1](https://arxiv.org/abs/math-ph/0406045v1), pp. 2–3, Theorem 0.3 and Remark 0.1, the authors describe a matrix Schrödinger reduction of an augmented Maxwell system and explicitly credit Filonov (2003), their Ref. [2], with using the simplification when εμ is constant. For varying ε this requires varying μ. Thus a fixed-permeability gap theorem does not follow from this simplification. The 2005 paper addresses absolute continuity and is cited here for the reduction and authors’ attribution.

P. Kuchment, [An overview of periodic elliptic operators](https://arxiv.org/abs/1510.00971v4), §6.1.4, p. 48, discusses both 1996 and 2003 works in the high-contrast setting. B. M. Brown et al., [On the spectrum of waveguides in planar photonic bandgap structures](https://arxiv.org/abs/1204.0998v1), p. 2, identify Filonov’s 2003 work as the full Maxwell case, Ref. [8].

## Fixed windows, separability and normalization

M. Vorobets, [On the Bethe–Sommerfeld conjecture for certain periodic Maxwell operators](https://doi.org/10.1016/j.jmaa.2010.10.067), *Journal of Mathematical Analysis and Applications* **377** (2011), 370–383, [arXiv:0910.2742v2](https://arxiv.org/abs/0910.2742v2), pp. 3–5 and 16–18.

- The scalar branch −ΔE = λεE for fields independent of the third coordinate is contained in the Maxwell spectrum. Here λ = (ω/c)².
- Theorems 2.1 and 2.3 treat ε = ε₁(x₁) + ε₂(x₂) with positive C², unit-periodic summands. The spectrum contains a ray. Theorem 2.1 also states absence of gaps near constants. The high-energy threshold in Theorem 2.3 depends on bounds for the functions, their first two derivatives and their reciprocals.
- Theorem 2.4 is a separate fixed-window result. For every Λ > 0 there exists δ > 0 so that every positive continuous unit-periodic planar ε with sup |ε−1| < δ has bounded nonzero solutions throughout 0 ≤ λ ≤ Λ. No separability is required for that theorem. It supplies a window-dependent tolerance, without asserting a strictly decreasing dependence or a 3D result.
- For a cell side L, rescaling to the unit cell puts (Lω/c)² in the scalar equation. It is the normalized frequency that matters. A 3D conclusion requires a separate argument, such as a transverse free-wave crossing away from Bragg planes and perturbation by magnetic min–max.

## A contemporaneous thin-layer induction

H. Ammari, Y. Gao and J. Qiu, [The Maxwell Bethe–Sommerfeld problem I. Thin-layer induction and results for planar TE modes](https://arxiv.org/abs/2611.20188v1), arXiv:2611.20188v1 (15 November 2026).

Theorem 1.1, p. 2, gives infinitely many bounded open gap components tending to infinity for planar TE divergence-form operators −div(A∇) with real symmetric, measurable, uniformly elliptic periodic matrices. For some ellipticity bounds such fields form a dense Gδ in the specified L¹ class. Section 2, Lemma 2.1, pp. 7–8, constructs a binary scalar seed at sufficiently large coefficient contrast. Sections 3 and 5 insert rapidly rescaled gapped seeds into thin layers. Section 1.3, p. 5, announces a separate treatment of full 3D Maxwell at μ = 1 and identifies the extra seed and divergence-constraint arguments. This preprint does not prove the proposed binary 3D weak-contrast statement.
