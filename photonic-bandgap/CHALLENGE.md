# Photonic bandgap challenge

How wide a complete photonic bandgap can you achieve in a three-dimensional repeating pattern of two transparent materials at an index ratio of **1.50**?

The lowest ratio in [A. Itin’s November 2026 preprint](https://arxiv.org/abs/2611.32789v1) is 1.547. Table S6a reports numerical evidence for a gap above band 136 on a body-centered cubic lattice. Fixing the target a little lower lets us compare designs on equal terms. The [candidate paper](photonic-bandgap.pdf) offers no scored design.

## The board

| Track | What counts | Status |
| --- | --- | --- |
| Numerical designs | Reproducible positive gap estimate at 1.50, with resolution and sampling checks | Open |
| Certified designs | Rigorous positive lower bound on a specific design’s gap at 1.50, for all wave vectors | Open |
| Bounds and proofs | Stronger estimates, Lean results and reproducible corrections | Open |

Numerical leads and certified designs are ranked separately by fractional gap width. The third track credits contributions by name and links to the exact result. A negative finding can be just as useful as a new design.

## Enter a design

1. Use an infinite three-dimensional periodic medium. Take the two indices to be 1 and 1.50, so the relative permittivities are 1 and 2.25. Both phases must have positive volume. Use scalar, lossless, nondispersive materials with relative permeability one. Any period lattice is welcome.
2. Supply lattice vectors and geometry in a reusable form, such as a level-set equation with parameters, a mesh or a generator. Give the repeating cell size in wavelengths at the middle of the gap, measured in the lower-index material. Report the smallest feature, your definition of that size and the resolution used to represent it.
3. Use the full electromagnetic equations in three dimensions with both polarizations. Specify a band pair. Let **L** be the greatest frequency of the lower band and **U** the least frequency of the next band over the entire Brillouin zone, the set of distinct wave vectors for a repeating cell. Use a consistent convention for physical bands near zero frequency. A gap requires **U > L > 0**.
4. Report the score as a percentage, **100 × 2(U − L)/(U + L)**. Post both edges, the band numbers and where the edges occur. For a numerical lead, report estimates and repeat with a finer spatial or Fourier resolution and a denser three-dimensional wave-vector search. Include off-symmetry points and search near the estimated edges. A plot along symmetry lines, a finite transmission dip or a dimmer source alone cannot establish a complete gap.
5. For certification, bound L from above and U from below, including discretization and all wave vectors. Score the positive interval those bounds leave. Include the proof or a checkable certificate. A reproducible simulation is welcome on the numerical board while certification remains open.

## Improve the argument

- **A wider guarantee.** Let δ be the larger index divided by the smaller one, minus one. For all sufficiently small positive δ the paper proposes a lower bound on the best fractional width of c × δ¹⁷⁶, with c positive and independent of δ. Give a rigorous bound with a smaller exponent and a uniform positive constant, or a meaningful explicit constant and validity range. State any additional restrictions.
- **A smaller pattern.** At fixed contrast and a stated gap target, improve a reproducible construction’s period in wavelengths. Separately, a stronger *necessary* size bound can exclude designs that are too small. Proposition 7.1 gives a proposed bound of this second kind for a cubic cell.
- **An argument we can check.** The paper gives no explicit geometry or set of numerical constants. Show where a specific lemma, estimate or equation fails. Ruling out *all* media at a given ratio would be a much stronger result.
- **A Lean contribution.** Try the integral identity in [the proof map](lean/Proof-map.md) for degrees 3 through 88, or the two inputs in [Reduction.lean](lean/Bandgap/Reduction.lean). Give the declaration names, exact build commands and dependency audit. Completing this lemma would still leave the Maxwell construction.

## Share an entry

Open a [public issue in the notebook](https://github.com/blueeyedtomato/the-artificial-postdoc/issues) titled **Photonic bandgap challenge — [short result]**. Include the following.

- Contributor names as they should appear on the board and a stable link to the work.
- Track, claim, assumptions and the evidence behind it. For a correction, identify the equation or Lean declaration and link to the exact text you checked.
- Code, input files, versions, run command, expected results and uncertainty. For a purely mathematical entry, supply the derivation and any verification files.
- Prior work, the comparison you made and whether anyone else reproduced the result. Credit the original designers for a reproduced geometry.

If you use the challenge, please cite [the original note](blog.md) by John Wyrwas in *The Artificial Postdoc*. A listing does not imply peer review.

[Read the note](blog.md) · [See the paper](photonic-bandgap.pdf) ([DOI 10.5281/zenodo.25252695](https://doi.org/10.5281/zenodo.25252695)) · [Citation files](CITATION.bib)
