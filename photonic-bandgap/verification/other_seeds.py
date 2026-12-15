"""Finite-h constant-Z checks selected by initial margin, before fitting.

Choose the positive draws nearest the 25th, 50th, and 75th percentiles
of min/mean among seeds 0-399. Ties go to the smaller seed. Include the
original demonstration as a separate reference. No seed is replaced on
failure. Inputs are seeds.csv and medium.npz. No original data are edited.
"""
from pathlib import Path
import csv

import numpy as np
import n5

HERE = Path(__file__).resolve().parent
H = [2.0**(-i) for i in range(7, 11)]
P = n5.probes[5]  # (3,1,-2)/sqrt(14)
M, K, FINE = 40, 13, 96


def selected():
    with (HERE/"seeds.csv").open(newline="") as f:
        rows = [r for r in csv.DictReader(f) if 0 <= int(r["seed"]) < 400]
    assert sorted(int(r["seed"]) for r in rows) == list(range(400))
    assert all(r["exact_sign"] in ("positive", "infeasible") for r in rows)
    vals = [(float(r["margin"]), int(r["seed"]))
            for r in rows if r["exact_sign"] == "positive"]
    qs = np.quantile([m for m, _ in vals], [.25, .50, .75])
    chosen = [min(vals, key=lambda x: (abs(x[0]-q), x[1]))[1] for q in qs]
    print("Initial margins of", len(vals), "positive fits among seeds 0-399")
    print("Quartiles", *qs, "nearest seeds", *chosen, flush=True)
    return list(zip(("Q1", "median", "Q3", "reference"), chosen+[1713]))


def design(seed):
    if seed == 1713:
        with np.load(HERE/"medium.npz", allow_pickle=False) as a:
            assert np.array_equal(a["Z"], n5.Z)
            assert np.array_equal(a["probes"][5], P)
            return a["q"], a["C"], a["w"]
    q, C = n5.seed(3, seed)
    J, d = n5.jets(q, C)
    w = np.zeros((5, len(q)))
    w[0] = n5.fit0(J)
    assert min(w[0]) > 0
    return q, C, n5.match(q, C, J, d, w)


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions.")
    print("Probe", P, "three input components, spectral norm")
    print("M", M, "K", K, "Bernstein grid", FINE)
    results = []
    for label, seed in selected():
        print(label, "seed", seed, flush=True)
        q, C, w = design(seed)
        margin = w[0].min()/w[0].mean()
        # Positive for all h in [0,H[0]], evaluated in floating point.
        lb = (w[0]-sum(H[0]**r*abs(w[r]) for r in range(1,len(w)))).min()
        assert lb > 0
        print("margin", margin, "weight lower estimate", lb)
        prev = None
        for h in H:
            fine = n5.tensor(q, C, w, h, FINE)
            beta = np.max(np.linalg.norm(fine, axis=(-2,-1)))/(1-9*np.pi/FINE)
            del fine
            assert beta < 1
            V = n5.tensor(q, C, w, h, M)
            S = n5.actual(V, h, P, K)
            error = n5.op(S-n5.target(h, P))
            order = np.log2(prev/error) if prev is not None else ""
            row = dict(label=label, seed=seed, margin=margin, w_lower=lb,
                       h=h, beta=beta, tail=beta**(K+1)/(1-beta),
                       error=error, scaled=error/h**6, order=order)
            results.append(row)
            print("h", h, "error", error, "scaled", row["scaled"],
                  "tail", row["tail"], "order", order, flush=True)
            prev = error
    with (HERE/"other_seeds.csv").open("w", newline="") as f:
        out = csv.DictWriter(f, fieldnames=results[0].keys())
        out.writeheader()
        out.writerows(results)
    assert all(r["tail"] < .01*r["error"] for r in results)
    assert all(abs(r["order"]-6)<.25 for r in results if r["h"]==H[-1])
    print("All final orders within 0.25 of six. Tail estimates omit roundoff.")


if __name__ == "__main__":
    main()
