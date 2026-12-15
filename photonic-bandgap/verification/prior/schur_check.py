"""Finite Fourier stress test of the formal algebra behind (1)-(3).

Run with Python 3.10+ and NumPy, e.g. python3 schur_check.py.
A real trigonometric weight has harmonics k*g. The input has momentum
t*g. Each array index (j,k) represents the separate fast and slow labels
j*q/z and (t+k)*g. Every block acts on ALL three input polarizations.
All paths through the requested power are kept, with no mode cutoff.

Arithmetic reduces Gaussian rationals modulo 65537 at BOTH i=+/-256.
Products of reduced residues and 3-term dot products fit easily in int64.
The test is exact in this ring. A nonzero mismatch there refutes equality
on these rational examples, but zero may hide a multiple of the prime.
This tests cancellation and dependence on weights along a momentum line.
The weights are illustrative and do not solve the full matching problem.
No claim about uniform estimates, convergence, positivity of a spanning set,
the N=90 construction or a spectral gap follows from these checks.
"""
from collections import defaultdict
from functools import lru_cache
import numpy as np

N = 8
P = 65537
I = np.eye(3, dtype=np.int64)
ii = np.array([256, -256], dtype=np.int64)[:, None, None, None]
Q = np.array([1, 2, -1], dtype=np.int64)
G = np.array([2, -1, 3], dtype=np.int64)
# Sample N+1 points. The differential degree in the zero row is <= N
# even using the coarse bound of one slow derivative per power of R.
T = np.arange(N + 1, dtype=np.int64)
Z = np.zeros((2, len(T), 3, 3), dtype=np.int64)
C = {
    1: (np.array([[1, 2, 0], [2, -1, 3], [0, 3, 2]])
        + ii * np.array([[2, 0, -1], [0, 4, 2], [-1, 2, 1]])) % P,
    2: (np.array([[2, 1, 1], [1, 3, 0], [1, 0, -2]])
        + ii * np.array([[1, -1, 2], [-1, 2, 1], [2, 1, 3]])) % P,
}


def inv(a):
    return pow(int(a), -1, P)


def check(test, message):
    if not test:
        raise AssertionError(message)


def weight(j, n, k):
    # w[j,0]=2. For n>=1 use constant, cosine and sine terms.
    if n == 0:
        return 2 if k == 0 else 0
    if k == 0:
        return 3 * n + j
    if abs(k) == 1:
        return (j + 2 * n + k * ii * (j - 3 * n)) % P
    return 0


def change(j, k):
    # Same spatially varying perturbation for all r>0.
    if k == 0:
        return 2 * j - 1
    return (3 * j + k * ii * (j + 1)) % P if abs(k) == 1 else 0


def potential(r=None):
    # Compute sqrt(w/2) with constant coefficient 1 by series squaring.
    # r=0 below is the unperturbed top-symbol comparison, not an edit.
    v = [[] for _ in range(N + 2)]
    v[2].append((0, 0, I))
    for j in C:
        b = [{0: 1}]
        for n in range(1, N + 1):
            prod = defaultdict(int)
            for a in range(1, n):
                for k, x in b[a].items():
                    for l, y in b[n-a].items():
                        prod[k+l] = (prod[k+l] + x*y) % P
            row = {}
            for k in range(-n, n+1):
                w = weight(j, n, k) + (change(j, k) if r == n else 0)
                row[k] = ((w - 2*prod[k]) * inv(4)) % P
            b.append(row)
        for n, row in enumerate(b):
            for k, s in row.items():
                v[n+1].append((-j, k, (s*C[j]) % P))
                v[n+1].append(( j, k, (s*C[j][::-1]) % P))
    return v


def outer(u, v):
    return u[..., :, None] * v[..., None, :]


@lru_cache(None)
def inverse_parts(j, k):
    # R = (z^2 I - a a^T) / (|a|^2-z^2), a=jQ+z(t+k)G.
    # Solve a scalar series division rather than expanding P directly.
    q, p = j*Q, (T+k)[:, None]*G
    d1 = 2 * (p @ q)[:, None, None]
    d2 = ((p*p).sum(axis=-1)-1)[:, None, None]
    return (inv(q @ q), d1, d2, -outer(q,q),
            -outer(q,p)-outer(p,q), I-outer(p,p))


def forcing(v, u, n):
    # V U, retaining all fast and slow labels for a given power.
    row = {}
    for a in range(1, min(n, len(v)-1)+1):
        for j, k, matrix in v[a]:
            for (l, m), block in u[n-a].items():
                key = (j+l, k+m)
                row[key] = (row.get(key, 0) + matrix @ block) % P
    return row


def solve(v, depth, freeze=False):
    # U_* = R (V U)_* . Never propagate through the zero row.
    u = [{(0, 0): I + Z}]
    f = [{}]
    for n in range(1, depth+1):
        f.append(forcing(v, u, n))
        row = {}
        for key in f[n].keys() | u[n-1].keys() | u[max(n-2,0)].keys():
            j, k = key
            if not j:
                continue
            a, d1, d2, b0, b1, b2 = inverse_parts(j, 0 if freeze else k)
            w = b0 @ f[n].get(key, Z)
            w += b1 @ f[n-1].get(key, Z) - d1*u[n-1].get(key, Z)
            if n >= 2:
                w += b2 @ f[n-2].get(key, Z) - d2*u[n-2].get(key, Z)
            row[key] = (w*a) % P
        u.append(row)
    return u


@lru_cache(None)
def green(j, k, d):
    # Independently expand the displayed longitudinal and transverse terms.
    # For a fast label j and slow harmonic k, never need more than N-2
    # Taylor coefficients beyond the constant.
    q, p = j*Q, (T+k)[:, None]*G
    first = 2*(p@q)[:, None, None]
    second = (p*p).sum(axis=1)[:, None, None]
    scale = inv(q@q)
    numerator = [outer(q,q), outer(p,q)+outer(q,p), outer(p,p)]
    projection = numerator[d] if d <= 2 else 0
    transverse = 0
    if d:
        prev_p, prev_t = green(j,k,d-1)
        projection = projection - first*prev_p
        transverse = transverse - first*prev_t
    if d >= 2:
        old_p, old_t = green(j,k,d-2)
        projection = projection - second*old_p
        transverse = transverse + (I if d == 2 else 0) - old_p - (second-1)*old_t
    return (projection*scale) % P, (transverse*scale) % P


def path_sum(v):
    # Independent Eq. (2) computation. Advance one potential per iteration,
    # terminating a path on its first return to fast label zero.
    paths = {(0,0,0): I + Z}
    result = {}
    for _ in range(N):
        scattered = {}
        for (n,j,k), src in paths.items():
            for a in range(1,N-n+1):
                for l,m,b in v[a]:
                    if j+l == 0:
                        key = n+a,k+m
                        result[key] = (result.get(key,0) - b @ src) % P
                    elif n+a < N:
                        key = n+a,j+l,k+m
                        scattered[key] = (scattered.get(key,0) + b @ src) % P
        paths = {}
        for (n,j,k), src in scattered.items():
            for d in range(N-n):
                long, trans = green(j,k,d)
                key = n+d,j,k
                paths[key] = (paths.get(key,0) + (trans-long) @ src) % P
    return result


def cross(v):
    x, y, z = v
    return np.array([[0,-z,y], [z,0,-x], [-y,x,0]], dtype=np.int64)


def free(j, k):
    # Independent physical curl-curl calculation. Its three coefficients
    # are exactly the z^-2, z^-1, z^0 multipliers, in this order.
    a = cross(j*Q)
    b = (T+k)[:,None,None]*cross(G)
    return -(a@a), -(a@b + b@a), -(b@b)-I


def multiply(v, u, last, limit=N):
    # Reapply L in Laurent powers -2 .. limit. Zero row omits L0(D)
    # on input, so the result there represents S-L0.
    bad = defaultdict(int)
    zero, tested = {}, 0
    for n in range(-2, limit+1):
        out = {}
        for shift in range(3):
            a = n+2-shift
            if 0 <= a <= last:
                for key, block in u[a].items():
                    if key[0]:
                        out[key] = out.get(key, 0) + free(*key)[shift] @ block
        if n > 0:
            for key, block in forcing(v, u, n).items():
                out[key] = out.get(key, 0) - block
        for (j, k), block in out.items():
            val = block % P
            if j:
                tested += 1
                if val.any():
                    bad[n] += 1
            elif val.any():
                zero[n,k] = val
    return dict(bad), zero, tested


def interpolation():
    # Invert the Vandermonde matrix using Lagrange polynomials mod P.
    m = np.zeros((len(T), len(T)), dtype=np.int64)
    for t in T:
        f = np.array([1], dtype=np.int64)
        for s in T:
            if t != s:
                f = np.convolve(f, [-s, 1]) % P * inv(t-s) % P
        m[: ,t] = f
    return m


INTERP = interpolation()


def symbols(zero):
    coeff = {}
    for (n,k), v in zero.items():
        a = np.einsum('dt,btij->dbij', INTERP, v) % P
        for d, block in enumerate(a):
            if block.any():
                check(d <= n-2, f'order bound at n={n}, k={k}, d={d}')
                coeff[n,k,d] = block
    return coeff


def verify_symmetries(coeff):
    # Reality and adjointness in left symbols are different. The adjoint
    # evaluates the reversed Fourier shift at t+k, including derivatives.
    from math import comb
    for (n,k,d), block in coeff.items():
        rev = coeff.get((n,-k,d), np.zeros_like(block))
        check(np.array_equal(block, ((-1)**d * rev[::-1]) % P), 'reality')
        dual = np.zeros_like(block)
        for m in range(d, n-1):
            dual += comb(m,d)*k**(m-d)*coeff.get((n,-k,m), 0)
        check(np.array_equal(block, dual[::-1].swapaxes(-1,-2) % P), 'adjointness')


def jets(j):
    # Compute J via the pure projection, independently of inverse_parts.
    q = j*Q
    numer = [outer(q,q), outer(q,G)+outer(G,q), outer(G,G)]
    p = []
    a, b = C[j][:,0], C[j][::-1,0]
    for d in range(N-1):
        val = numer[d] if d < 3 else 0
        if d:
            val = val - 2*(q@G)*p[d-1]
        if d >= 2:
            val = val - (G@G)*p[d-2]
        p.append((val * inv(q@q)) % P)
        jet = ((a @ p[d] @ b + (-1)**d * (b @ p[d] @ a)) % P * inv(2)) % P
        check(np.array_equal(jet, ((-1)**d*jet.swapaxes(-1,-2)) % P), 'transpose parity')
        check(np.array_equal(jet, ((-1)**d*jet[::-1]) % P), 'conjugate parity')
        check(jet.any(), 'degenerate probe')
        yield jet


def triangular(base):
    J = {j:list(jets(j)) for j in C}
    for r in range(N-1):
        if r:
            v = potential(r)
            u = solve(v, N-1)
            other = symbols(multiply(v, u, N-1)[1])
            verify_symmetries(other)
            diff = {key:(other.get(key,0)-base.get(key,0)) % P
                    for key in base.keys() | other.keys()}
        else:
            diff = base
        active = 0
        for d in range(N-1-r):
            n = d+2+r
            for k in range(-N,N+1):
                # Earlier steps must be unchanged, including every slow mode.
                if r:
                    for e in range(d+1,n-1):
                        check(not np.any(diff.get((n,k,e),0)), 'earlier symbol changed')
                want = np.zeros((2,3,3), dtype=np.int64)
                if not r and d == 0 and k == 0:
                    want -= I
                for j in C:
                    w = change(j,k) if r else weight(j,0,k)
                    want += np.asarray(w).reshape(-1,1,1) * J[j][d]
                got = diff.get((n,k,d), 0)
                check(not np.any((got-want) % P), f'(3) mismatch at {n,k,d}')
                active += int(np.any(want % P))
        # At n<r+2 all allowed differential degrees belong to earlier steps.
        check(not any(n < r+2 and np.any(b) for (n,k,d), b in diff.items()), 'early power')
        check(active > 0, 'empty jet test')
        print(f'  r={r}, degrees 0..{N-2-r}, {active} nonzero (degree, slow shift) blocks, PASS')


def main():
    print(f'N={N}, F_{P}, both roots of i^2=-1, t=0..{N}')
    print(f'Carriers +/-Q, +/-2Q with Q={tuple(Q.tolist())}, slow direction G={tuple(G.tolist())}')
    v = potential()
    u = solve(v, N+2)
    bad, zero, count = multiply(v, u, N+2)
    check(not bad, f'nonzero rows failed: {bad}')
    print(f'Nonzero rows through z^{N}, U through z^{N+2}: {count} (power,j,k) blocks, all zero')
    for depth in [N+1,N]:
        bad = multiply(v, u, depth)[0]
        check(bad and min(bad)==depth-1, 'missing truncation failure')
        print(f'Control U through z^{depth}: failing blocks by power {bad}')
    bad = multiply(v, solve(v, N+2, freeze=True), N+2)[0]
    check(bad and min(bad) == 1, 'missing derivative failure')
    print(f'Control ignoring amplitude derivatives in R: first failure at z^{min(bad)}')
    expected = path_sum(v)
    for key in zero.keys() | expected.keys():
        check(not np.any(zero.get(key,0)-expected.get(key,0)), f'(2) mismatch at {key}')
    print('Independent path-length sum of (2) agrees with the directly multiplied zero row, PASS')
    base = symbols(zero)
    verify_symmetries(base)
    print(f'S-L0: {len(base)} nonzero (power,k,degree) blocks, degree bound, reality and adjointness PASS')
    print('Checking (3) including odd imaginary jets and invariance of earlier steps')
    triangular(base)
    print('Finite modular checks only. Weights are unmatched, and no gap or analytic bound is tested.')


if __name__ == '__main__':
    main()
