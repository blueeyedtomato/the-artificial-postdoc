# Reproducing the numerical and symbolic checks

The distributed files include input coefficients, raw numerical outputs, and code. They cover selected finite-dimensional and analytic steps. **No program verifies the complete Maxwell theorem.** There is no binary spectrum file for the order-90 construction.

These checks accompany the [preprint](../photonic-bandgap.pdf) ([DOI 10.5281/zenodo.25252695](https://doi.org/10.5281/zenodo.25252695)).

## Environment

Tested with CPython 3.12.14, NumPy 2.3.5, SciPy 1.17.0 and SymPy 1.14.0 on Linux. In this directory, one option on macOS or Linux is

    python3 -m venv .venv
    . .venv/bin/activate
    python -m pip install -r requirements.txt
    python run.py quick

For the full computation allow several minutes and a few GB of available memory. Runtime depends on the CPU. The supplied runner works in a fresh temporary copy, sets single-threaded BLAS, and leaves the distributed inputs and results intact. Some FFTs use two workers. Keep assertions enabled. Network access is unnecessary after dependency installation.

| Command in this directory | Work performed |
|---|---|
| `python run.py quick` | Inspect saved tables, perform the exact derivative test, evaluate the varying Taylor coefficients and sixth-order predictions from the saved design, and check measured convergence and resolution changes. |
| `python run.py sweep` | Rebuild 440 candidate matrices. Check positive initial solutions or strict infeasibility witnesses with integers. Refit the three quartile examples and the reference example. |
| `python run.py constant` | Check the stored tensor by direct lattice convolution and generate profile samples. Refit seed 1713 and run all constant finite-scale probes. |
| `python run.py variable` | Fit both varying tensors, evaluate all ten cases, refine the slow grid at both endpoints, and compare with the analytic control and the sixth-order calculation. |
| `python run.py components` | Run the five component checks in `prior/`. |
| `python run.py all` | Run all five groups, with the refit of the original seed last. |

All groups first read the reference tables. The quick run does not recalculate the finite-scale data or the 440 exact feasibility classifications. The other commands recompute their respective experiments. Each run reports to the terminal. Redirect stdout to a file to preserve a transcript. To retain newly generated arrays, run the individual scripts on a separate writable copy. Running them directly can replace their own outputs. In particular, run `python variable.py --refine > variable_refine.log` after `python variable.py` and before `python variable_checks.py` on that copy. Rebuild medium.npz last if you want to compare with the distributed design.

## Constant field and the initial search

- **medium.npz** is the order-five tensor in Equation (11). Load with NumPy using allow_pickle=False. Arrays q and C have shapes (171,3) and (171,3,3). C is complex symmetric. Arrays w, Z and probes contain the ascending polynomial coefficients of the weights (four active rows and a zero padding row), the three-vector, and six unit input momenta. For the convention exp(i q·y), the coefficient at −q is h sqrt(w/2) C and the coefficient at +q is its conjugate. The constant part is (1+h²) I.
- **n5.py** generates the tensor, fits the corrections and applies the unexpanded shifted inverse. **n5.log** includes the uncorrected control on the first direction and the estimated tail. **probe_errors.csv** has 30 rows with zero-based probe indices. The maximum spectral norm over the six directions at each scale gives the matched curve in Figure 2. The final observed order is 6.025.
- **independent.py** has no dependency on the fitting module. It uses direct, noncyclic lattice sums for a 20-node interpolation including off-sphere momenta. The maximum sixth-order coefficient norm is 68.61. One finite-h convolution is compared with the saved FFT result. **profile.py** reconstructs the 101 samples of Figure 1.
- **seeds.py** uses the same random-number prescription and full 81-by-171 matrix as the example. The 0–39 subset is included in 0–399. The second disjoint block is 1700–1739. The archive records all 440 outcomes, including 205 infeasible ones. The exact sign check concerns dyadic input coefficients and the initial equations. Matrix conditioning, fitted weights and relative margins are numerical. The reported hit rates do not predict success at degree 88.
- **other_seeds.py** uses the positive fits closest to the three margin quartiles among seeds 0–399. It recalculates all corrections and finite-h errors for those seeds and seed 1713. These data use one direction and a different h grid from the six-direction plot.

## Varying field and control

The coordinate s=x₁ is 2π-periodic. In **variable.npz**, w and frozen have shape (4,9,171). The axes are the polynomial order, slow-angle nodes and opposite carrier pairs. For coefficient r, interpolate the nine samples by Fourier modes |m| ≤ r, ignoring numerical leakage. The file also stores q, C, s, p, Z0 and ampl. The target vector is Z0 + ampl cos(s) e₁.

**variable.py** fits all three weight corrections. The control freezes the coefficients only in the fit. Both evaluations use the same varying target and shifted momenta. **variable.csv** contains the norms and observed orders of the full residual (all retained rows after five corrections) and the separate central elimination through 13 factors. In the scaled columns the matched divisor is h⁶ and the frozen divisor is h⁴. The first halving order in each block is undefined and saved as nan. The largest fast grid displacement and the no-alias conditions are described in Section 4.5. **variable_refine.log** repeats the endpoints on 21 rather than 13 slow nodes. These comparisons do not enclose the continuum error.

**variable_checks.py** also computes the first unmatched coefficients. At h=1/1024 the full matched residual divided by h⁶ is about 45.89, compared with a Taylor prediction of 45.91. The frozen residual divided by h⁴ is about 0.176801, compared with 1/(4 sqrt(2)). Final orders are approximately 6.000 and 4.000. Small floating-point errors can dominate at finer scales. The finite-h evaluations have no outward rounding.

**derivative_check.py** uses symbolic functions through order five, including nonzero half-derivative terms. **prior/schur_check.py** instead tests a variable-amplitude series through order eight modulo a prime. That calculation does not measure the operator at a finite h. The remaining component checks and their limits are described in [prior/README.md](prior/README.md).

## Reading differences

Keep the supplied designs for direct comparisons. Linear-program solvers can select different optima and numerical libraries can differ in their last digits. The integer feasibility checks and the symbolic identities are separate from the floating-point plots. A passing finite calculation does not control all momenta, the actual gapped profile, the three binary replacements or the full proof.

