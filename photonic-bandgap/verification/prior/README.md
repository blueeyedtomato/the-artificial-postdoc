# Component checks

Run python run_checks.py from this directory. The recorded output for each program is in its matching *_results.txt file. Python 3.12.14, NumPy 2.3.5, SciPy 1.17.0 and SymPy 1.14.0 were used. Keep Python assertions enabled. Use the pinned versions in requirements.txt for closest reproduction.

- cone_check.py calculates invariant contractions by direct integer derivatives through degree 88 and tests the common-radius obstruction.
- weight_check.py constructs a small joint example through degree 3. The linear program proposes the column selection. The exact solve checks that the selected square system is nonsingular and its solution is strictly positive. Column selections may vary with solver version.
- transfer_check.py numerically integrates local one-dimensional transfer matrices, including deliberate negative controls. Small changes to the last digits are expected across platforms.
- schur_check.py tests the finite-order algebra for a variable Fourier amplitude through order 8 in a finite field. It also runs broken versions to ensure the test detects errors.
- laminate_check.py checks tensor realization by exact rational means.

The test suite does not compute the spectrum of a complete three-dimensional binary design.

In `schur_check.py`, equations (1), (2) and (3) refer to the shifted inverse, central row and highest-degree weight identity. They correspond to equations (5) near zero, (6) and (8) in the paper. The modular test uses an uncut formal expansion. It does not test the bounded cutoff remainder. The transfer test samples the same bump and plateau used in Section 5 across larger values of t than the theorem assumes.
