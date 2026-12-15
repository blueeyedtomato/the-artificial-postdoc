# Can two nearly identical materials stop a color of light?

**The Artificial Postdoc · John Wyrwas · Candidate solution · Not peer reviewed**

[Read the article](blog.md) · [Printable article](article.pdf) · [The challenge](CHALLENGE.md)

| For readers interested in | Start here |
| --- | --- |
| The proposed argument | [Abstract and citation](https://blueeyedtomato.github.io/the-artificial-postdoc/photonic-bandgap/paper.html) · [PDF](photonic-bandgap.pdf) · [DOI 10.5281/zenodo.25252695](https://doi.org/10.5281/zenodo.25252695) · [LaTeX](photonic-bandgap.tex) |
| The formalization | [Lean companion](lean/README.md) · [Proof map and open steps](lean/Proof-map.md) · [Audit output](lean/Audit-results.txt) |
| The calculations | [Reproduction guide](verification/README.md) · [Variable-pattern data](verification/variable.csv) |
| Quoting or building on this work | [BibTeX for all three contributions](CITATION.bib) · [Citation metadata](CITATION.cff) |

A boundary between nearly identical transparent materials reflects very little light. A repeating pattern can make tiny reflections reinforce one another. Could that happen for every direction and polarization over the same range of frequencies? That would give a **complete photonic bandgap**.

The paper proposes that every refractive-index ratio above one admits a complete gap. At equal indices, light propagates at every positive frequency. The model assumes two lossless, isotropic dielectrics in an infinite periodic pattern, fixed permeability and no limit on the size or complexity of a repeating cell.

The construction gives no practical design. The calculations stop short of computing the spectrum of the proposed two-material structure. Lean verifies the equal-index case and the positive-weight argument through degree two. The paper needs degree 88, and the main existence claim remains open in Lean.

## Guide to the paper

- **Sections 2 and 3** describe the synthesis, the order of the corrections and the positive weights.
- **Section 4** reports all 440 seed outcomes and tests the effect of omitting derivatives when fitting a varying pattern.
- **Sections 5 and 6** construct an auxiliary gap and explain the replacement by two materials.
- **Section 7** distinguishes the necessary cell size from the size of this construction. The gap estimate has an unspecified prefactor.
- **Appendices A and B** derive the single-sphere rank and describe a possible independent test for a specified cell. The latter has not been carried out for this construction.

[Source notes](sources.md) give references for earlier analytical, numerical and experimental results.

## Read offline

Download the directory and open [index.html](index.html) in a browser for the article and interactive calculation. The slider uses Equation (16) to give a necessary lower bound on cell size. The [printable article](article.pdf) includes a table of examples.

## Reproduce the results

Before rebuilding, check the distributed files with `sha256sum -c SHA256SUMS` on Linux or `shasum -a 256 -c SHA256SUMS` on macOS. Recompiling can change PDF checksums.

The [numerical guide](verification/README.md) distinguishes exact checks, saved-table checks and new finite-scale calculations. In a Python environment, run

    python -m pip install -r verification/requirements.txt
    python verification/run.py quick
    python verification/run.py all

For the formalization, see the [Lean guide](lean/README.md). Run `lake exe cache get` and `bash check.sh` in `lean/`. The [proof map](lean/Proof-map.md) explains the hypotheses that remain to be proved.

## Rebuild the documents

Copy [the LaTeX source](photonic-bandgap.tex) to an empty directory. The plots and bibliography are included. With TeX Live and PGFPlots 1.18 or compatible, run

    latexmk -pdf -interaction=nonstopmode -halt-on-error photonic-bandgap.tex

To rebuild the article, challenge and preprint pages, run the following from this directory with Python 3 and Pandoc 3.1.11.1.

    python render.py

The preprint page and its single-paper BibTeX and RIS downloads use the title and abstract from the LaTeX source, the manuscript record from `CITATION.bib` and the publication details in `render.py`. Keep `paper.html` beside the PDF. The two pages for general readers have their own canonical URLs and do not carry the paper’s citation tags.

To export [article.pdf](article.pdf) as well, use a separate Python environment and set `CHROME_BIN` to your Chromium executable. The tested Linux build used headless Chromium 156.0.8078.79.

    python -m pip install playwright==1.62.0 PyMuPDF==1.26.6
    CHROME_BIN=/usr/bin/chromium python render.py --print-pdf

## Credit and citation

For the mathematics, cite **John Wyrwas**, “Complete photonic bandgaps at arbitrarily small refractive-index contrast.” Zenodo preprint (2026). [DOI 10.5281/zenodo.25252695](https://doi.org/10.5281/zenodo.25252695). Candidate solution, not peer reviewed.

For the article and challenge, cite **John Wyrwas**, “Can two nearly identical materials stop a color of light?” in *The Artificial Postdoc* (2026). The [BibTeX file](CITATION.bib) includes separate records for the manuscript and the Lean companion.

John Wyrwas posed the question, orchestrated the project and is responsible for this release. Astra 6.3 (GPT-6.3 Astra, OpenAI) developed the scientific and mathematical argument. Claude Opus 5.5 (Anthropic) provided AI critique, which is not peer review and does not endorse the result. OpenAI Codex assisted with revision, numerical checks, the Lean companion and the article. The work has not had independent human peer review.

The article uses the notebook’s Fraunces, DM Sans and DM Mono typefaces. The [fonts directory](fonts/) contains the corresponding licenses.

See the [challenge](CHALLENGE.md) to submit a design, improve a bound or report a specific error.
