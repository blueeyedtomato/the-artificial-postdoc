"""Seed sensitivity of the order-five initial weight problem.

Use exactly n5.seed and n5.jets.  The primary LP maximizes the absolute
minimum weight.  The reported margin divides this minimum by the mean
AFTER the solve, and is not itself the maximized objective.

HiGHS and the SVD give candidates. For each seed, test the sign of
feasibility by integer arithmetic, treating the normalized binary64
matrices as exact rationals.  This does not certify the draw distribution,
the LP optimum, the higher weight steps, or a spectral gap.
"""
import csv
import math
from pathlib import Path
from itertools import combinations_with_replacement as cwr

import numpy as np
from scipy.optimize import linprog
import n5

HERE = Path(__file__).resolve().parent
SEEDS = (*range(400), *range(1700, 1740))
S = 2**100
as_int = np.frompyfunc(int, 1, 1)


def dyadic(x):
    """Return integer numerators with denominator S, without rounding."""
    z = as_int(x * float(S))
    if not np.array_equal(np.array(z, dtype=float) / float(S), x):
        raise ValueError("Increase dyadic scale")
    return z


def projection(q):
    """Independent multivariate coefficient comparison in exact arithmetic."""
    # For u=|q|^2, Y_a = u^(|a|+1) [p^a] P(q+p).
    q = q.astype(object)
    u = (q*q).sum(axis=1)[:, None, None]
    common = math.lcm(*map(int, u.ravel()))**4
    Y = {}
    eye = np.eye(3, dtype=int).astype(object)
    blocks = []
    for d in range(4):
        block = []
        for a in cwr(range(3), d):
            num = np.zeros((len(q), 3, 3), dtype=object)
            if d == 0:
                num = q[:, :, None] * q[:, None, :]
            if d == 1:
                num = q[:, :, None] * eye[a[0], :] + q[:, None, :] * eye[a[0], :, None]
            if d == 2:
                for i, j in set((a, a[::-1])):
                    num[:, i, j] += 1
            y = num*u**d
            for j in set(a):
                b = list(a)
                b.remove(j)
                y -= 2*q[:, j, None, None]*Y[tuple(b)]
                if j in b:
                    b.remove(j)
                    y -= u*Y[tuple(b)]
            Y[a] = y
            block.append(y*(common//(u**(d+1))))
        blocks.append(np.stack(block))
    return blocks, common*S**2


def integer_columns(C, blocks):
    """Numerator of the exact jet matrix in n5.jets monomial order."""
    A, B = dyadic(C.real), dyadic(C.imag)
    rows = []
    for d, X in enumerate(blocks):
        vals = A@X@A + B@X@B if d%2 == 0 else B@X@A - A@X@B
        i, j = np.triu_indices(3, k=d%2)
        rows.extend(vals[:, :, i, j].transpose(0, 2, 1).reshape(-1, len(C)))
    return np.array(rows, dtype=object)


def positive_check(J, b, w, Jnum, den):
    """A strict perturbation inequality gives an exact positive solution.

    Write R for any dyadic approximation to a right inverse, and let
    e=||I-JR||_inf, r=||Jw-b||_inf.  If e<1, the correction
    R(JR)^(-1)(b-Jw) has infinity norm <= ||R||_inf*r/(1-e).
    All comparisons for the sign test use integer numerators.
    """
    wn = dyadic(w)
    # Quantize R to 2^-24 to make the exact matrix product cheaper.
    D = 2**24
    R = as_int(np.rint(np.linalg.pinv(J)*D))
    rnum = max(abs(Jnum@wn - b.astype(object)*den*S))
    Enum = den*D*np.eye(len(b), dtype=int).astype(object) - Jnum@R
    enum = max(abs(Enum).sum(axis=1))
    Rnum = max(abs(R).sum(axis=1))
    slack = den*D-enum
    passed = slack > 0 and min(wn)*slack > Rnum*rnum
    return dict(exact_sign="positive" if passed else "unresolved",
                residual_exact_float=rnum/(den*S), right_defect=enum/(den*D),
                correction_bound=Rnum*rnum/(S*slack) if slack > 0 else "")


def negative_check(J, b, Jnum, den):
    """Search for y with J^T y >= 1 and b^T y <= -1, then check exact signs."""
    dual = linprog(np.zeros(len(b)), A_ub=np.vstack((-J.T, b)),
                   b_ub=-np.ones(J.shape[1]+1), bounds=(None, None), method="highs-ds")
    report = dict(dual_status=dual.status, exact_sign="unresolved")
    if dual.success:
        yn = dyadic(dual.x)
        lower = min(yn@Jnum)
        upper = yn@b.astype(object)
        report.update(dual_min=lower/(den*S), dual_b=upper/S)
        if lower > 0 and upper < 0:
            report.update(exact_sign="infeasible")
    return report


def run(seed, base_q, blocks, den):
    q, C = n5.seed(3, seed)
    assert np.array_equal(base_q, q)
    J, _ = n5.jets(q, C)
    Jnum = integer_columns(C, blocks)
    discrepancy = np.max(abs(Jnum.astype(float)/float(den)-J))
    assert discrepancy < 1e-12
    n = J.shape[1]
    b = np.zeros(len(J), dtype=int)
    b[[0, 3, 5]] = 1
    # Same LP as n5.fit0 with status exposed, including rho>=0.
    result = linprog(np.r_[np.zeros(n), -1.], A_eq=np.column_stack([J, J.sum(axis=1)]),
                     b_eq=b.astype(float), method="highs-ds")
    report = dict(seed=seed, rank=np.linalg.matrix_rank(J), cond2=np.linalg.cond(J),
                  status=result.status, matrix_discrepancy=discrepancy)
    if result.success:
        w = result.x[:n]+result.x[n]
        w += np.linalg.lstsq(J, b-J@w, rcond=None)[0]
        err = max(abs(J@w-b))
        report.update(rho=result.x[-1], minimum=w.min(), mean=w.mean(),
                      margin=w.min()/w.mean(), residual=err)
        report.update(positive_check(J, b, w, Jnum, den))
        if seed == 1713:
            with np.load(HERE/"medium.npz", allow_pickle=False) as ref:
                assert np.array_equal(q, ref["q"])
                assert np.allclose(C, ref["C"], atol=1e-14, rtol=0)
                print("seed 1713 max difference vs stored initial weights",
                      np.max(abs(ref["w"][0]-w)), flush=True)
    else:
        report.update(negative_check(J, b, Jnum, den))
    return report


def summarize(rows, low, high):
    selected = [r for r in rows if low <= r["seed"] <= high]
    pos = [r for r in selected if r["exact_sign"]=="positive"]
    neg = [r for r in selected if r["exact_sign"]=="infeasible"]
    vals = np.array([r["margin"] for r in pos])
    demo = next(r for r in rows if r["seed"]==1713)["margin"]
    print(f"seeds {low}-{high} ({len(selected)})")
    print(" positive", len(pos), "infeasible", len(neg), "unresolved", len(selected)-len(pos)-len(neg))
    print(" LP status counts", {s:sum(r["status"]==s for r in selected) for s in (0,1,2,3,4)})
    print(" ranks", sorted({int(r["rank"]) for r in selected}))
    print(" condition min/median/max", *np.quantile([r["cond2"] for r in selected], [0,.5,1]))
    print(" margin min/Q1/median/Q3/max", *np.quantile(vals, [0,.25,.5,.75,1]))
    print(" minimum/maximum margin seeds", pos[np.argmin(vals)]["seed"], pos[np.argmax(vals)]["seed"])
    print(" positive margins strictly below / equal / above 1713", (vals<demo).sum(),
          (vals==demo).sum(), (vals>demo).sum())


def main():
    if not __debug__:
        raise RuntimeError("Enable Python assertions.")
    q, _ = n5.seed(3, 1713)
    blocks, den = projection(q)
    rows = [run(i, q, blocks, den) for i in SEEDS]
    cols = list(dict.fromkeys(k for row in rows for k in row))
    with (HERE/"seeds.csv").open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=cols)
        writer.writeheader()
        writer.writerows(rows)
    print("Status 0 = HiGHS success, 2 = HiGHS infeasible. Exact sign checks separate.")
    print("Block 0-39 is contained in block 0-399.")
    for low, high in ((0,39), (1700,1739), (0,399)):
        summarize(rows, low, high)
    demo = next(r for r in rows if r["seed"]==1713)
    print("1713 margin", demo["margin"], "minimum", demo["minimum"])
    print("All seeds, largest discrepancy with rational matrix", max(r["matrix_discrepancy"] for r in rows))
    pos = [r for r in rows if r["exact_sign"]=="positive"]
    neg = [r for r in rows if r["exact_sign"]=="infeasible"]
    for key in ("residual", "residual_exact_float", "right_defect", "correction_bound"):
        print(" largest", key, max(r[key] for r in pos))
    print(" smallest raw positive weight", min(r["minimum"] for r in pos))
    print(" smallest dual column pairing", min(r["dual_min"] for r in neg))
    print(" least negative dual target", max(r["dual_b"] for r in neg))
    assert len(pos)+len(neg)==len(rows)
    assert all(r["residual"]<1e-12 and r["rank"]==81 for r in pos)
    assert all(r["status"]==2 for r in neg)
    print("All exact sign checks passed. Numerical LP margins only, no optimality certificate.")


if __name__ == "__main__":
    main()
