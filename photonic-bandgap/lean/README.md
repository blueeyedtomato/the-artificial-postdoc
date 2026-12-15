# Can an arbitrarily small index contrast give a complete photonic bandgap?

**Lean 4 companion · Partial verification · Candidate solution · No human peer review**

[Paper](../photonic-bandgap.pdf) ([DOI 10.5281/zenodo.25252695](https://doi.org/10.5281/zenodo.25252695)) · [Proof map and open steps](Proof-map.md) · [Maxwell formulation](Bandgap/Maxwell.lean) · [Dependency audit](Audit.lean) · [Checked output](Audit-results.txt)

The paper asks whether two transparent materials with almost identical refractive indices can be arranged so that a whole interval of frequencies has no propagating light modes in any direction or polarization.

**Lean has not verified the existence claim.** Lean checks that equal indices cannot give a gap. A proof for every larger ratio would give an unattained infimum of one. That existence step, including the passage to an actual periodic medium made of two materials, remains to be verified.

## What to read first

| In the paper | Lean entry point | Status |
| --- | --- | --- |
| §1, definition and Theorem 1.1 | [`Maxwell.Candidate`](Bandgap/Maxwell.lean) | Precise statement over full square-integrable fields, all real Bloch vectors and both polarizations. |
| Maxwell equations | [`Maxwell.mode_iff_electric`](Bandgap/Maxwell.lean) | At nonzero frequency, the electric equation and the first-order mode equations are equivalent in this model. |
| Equal indices | [`Maxwell.no_gap_at_one`](Bandgap/Maxwell.lean) | Plane-wave proof. |
| §2, Lemma 2.2 | [`Matching.step`](Bandgap/Matching.lean) and [`Fields.matrix_step`](Bandgap/Fields.lean) | Formal dependence calculation for arbitrary finite order, including derivatives of variable coefficients. |
| §§2–3, simultaneous matching | [`Assembly.eliminate`](Bandgap/Assembly.lean) | Conditional on the polynomial description of the operator data and the positive realization. |
| §3, Lemma 3.1 | [`Weights.of_signs`](Bandgap/Weights.lean) | From individual sign tests to positive weights on distinct integer wavevectors, with a linear right inverse. |
| §3, low degrees | [Degree zero](Bandgap/Weights.lean), [one](Bandgap/FirstOrder.lean) and [two](Bandgap/SecondOrder.lean) | Exact checks without high-degree hypotheses. |
| §3, degree bound 88 | [`Reduction.order_ninety`](Bandgap/Reduction.lean) | Conditional on scalar spanning and the invariant tensor pairing. |
| Alternative to the §3 reduction | [`Moments.of_slab_identities`](Bandgap/Moments.lean) | Conditional on an integral formula in degrees three and above. The proposed calculation is in the proof map. |
| §§5–7, conclusion | [`Maxwell.candidate_of_windows_and_comparison`](Bandgap/Maxwell.lean) | Conditional on the constructed gaps and a free-frequency comparison. |

## Reproduce the checks

Install [Lean via elan](https://lean-lang.org/install/) and Git. Run these commands in this directory. The first build needs internet access and several gigabytes of disk space.

```sh
lean --version
lake exe cache get
bash check.sh
```

The project pins Lean 4.19.0 and Mathlib v4.19.0 in [lean-toolchain](lean-toolchain) and [lake-manifest.json](lake-manifest.json). The cache command downloads precompiled Mathlib dependencies. Building them from source is slower. The check script runs `lake build` and `lake env lean -DwarningAsError=true Audit.lean`.

The audit traverses the kernel dependencies of the safe project declarations, including private proofs. It fails if any axiom other than `propext`, `Classical.choice` or `Quot.sound` is used. It also prints theorem types so readers can inspect their hypotheses. Passing this check cannot turn a conditional result into a proof of its premises.

### Clean build on 15 December 2026 (UTC)

The clean build used the Lean subtree of commit `2041eb262c9439818552a1546130d76bd199b503`. Subsequent edits to this directory affected only documentation and comments. The project was rebuilt after those edits with identical audit output.

| Input | Version or digest |
| --- | --- |
| System | Linux x86-64 |
| Lean | 4.19.0, commit `6caaee842e94` |
| Lake | 5.0.0-6caaee8 |
| Mathlib | v4.19.0, commit `c44e0c8ee63ca166450922a373c7409c5d26b00b` |
| SHA-256 of `lake-manifest.json` | `5880b3ac9a647a08b08004699722daaae75ac25783726a20dbc738513ec439c7` |

The binary cache was unavailable, so Lake built the pinned dependencies from source without overrides. The output of `bash check.sh` reproduced [the recorded audit](Audit-results.txt) byte for byte.

The audit counted **1,130 safe declarations**, including generated declarations, definitions and helper results. It found only `propext`, `Quot.sound` and `Classical.choice`. The existence claim remains open in Lean.

To inspect a result interactively, open this directory with the Lean 4 extension in VS Code and follow the declarations in [Audit.lean](Audit.lean). For the separate numerical experiments, see the [verification archive](../verification/README.md).

## Credits and scope

John Wyrwas posed the question, orchestrated the project and is responsible for this release. Astra 6.3 (GPT-6.3 Astra, OpenAI) developed the scientific and mathematical argument. Claude Opus 5.5 (Anthropic) provided AI critique, which is not peer review and does not endorse the result. OpenAI Codex assisted with revision, numerical checks, the Lean companion and the article. The work has not had independent human peer review.
