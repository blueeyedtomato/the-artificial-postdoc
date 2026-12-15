"""Independent Fourier-space Taylor and finite-h checks of the stored N=5 realization.

Requires only NumPy and medium.npz. No imports from n5.py, no FFT, no LP.
The checks are floating-point consistency tests, not interval enclosures.
All coefficient arrays are dictionaries keyed by the power of h; each value
lives on an odd cube centered at mode zero, with two final matrix axes.
"""
from itertools import product
from pathlib import Path
import numpy as np

I = np.eye(3)
data = np.load(Path(__file__).resolve().with_name("medium.npz"))
q, C, w, Z, probes = (data[k] for k in ("q", "C", "w", "Z", "probes"))
B = int(np.max(np.abs(q)))
assert np.allclose(C, C.swapaxes(-2, -1)) and np.all(w[0] > 0)
assert not np.any(w[4])


def blank(radius):
    return np.zeros((2 * radius + 1,) * 3 + (3, 3), dtype=complex)


def medium():
    """Fourier coefficients V of A-I; binomial expansion through order 5."""
    a, b, c = w[1:4] / w[0]
    amps = [np.ones_like(a), a/2, b/2-a*a/8,
            c/2-a*b/4+a**3/16,
            -(2*a*c+b*b)/8+3*a*a*b/16-5*a**4/128]
    V = {}
    for degree, alpha in enumerate(amps, 1):
        Y = blank(B)
        A = (np.sqrt(w[0]/2)*alpha)[:, None, None] * C
        Y[tuple((B+q).T)] = A.conj()
        Y[tuple((B-q).T)] = A
        V[degree] = Y
    V[2][B,B,B] = I
    return V


V = medium()


def shifted_inverse(p, radius, max_degree):
    """Expand the rational inverse R by scalar geometric series."""
    j = np.moveaxis(np.indices((2*radius+1,)*3), 0, -1) - radius
    den = np.sum(j*j, axis=-1).astype(float)
    den[radius,radius,radius] = np.inf
    a, b = -2 * (j @ p) / den, (1 - p@p) / den
    # 1/(1-a h-b h^2), multiplied by 1/|j|^2, with mode zero killed.
    scalars = [np.ones_like(a), a, a*a+b, a**3+2*a*b, a**4+3*a*a*b+b*b]
    J = j[..., :, None]
    numerator = [-J*j[..., None, :], -J*p - p[:, None]*j[..., None, :],
                 I - np.outer(p,p)]
    return {k: sum((scalars[k-i] / den)[..., None, None]*num
                   for i, num in enumerate(numerator) if i <= k)
            for k in range(max_degree+1)}


def inverse_times(F, p, radius, last):
    R = shifted_inverse(p, radius, last-min(F))
    return {k: sum(R[k-i] @ F[i] for i in F if i <= k)
            for k in range(min(F), last+1)}


def convolve(U, last):
    """V U as direct, noncyclic lattice convolution without aliasing."""
    side = len(U[min(U)])
    out = {k: blank(B+side//2) for k in range(min(U)+1,last+1)}
    for index in np.ndindex((2*B+1,)*3):
        box = tuple(slice(x, x+side) for x in index)
        for i, X in U.items():
            for l in range(1, last-i+1):
                out[l+i][box] += V[l][index] @ X
    return out


def subtract_pairing(S, X, Y):
    """S <- S - X*Y, summed over the common modes, through h^6."""
    for i, x in X.items():
        for j, y in Y.items():
            if i+j > 6:
                continue
            d = (len(y)-len(x))//2
            if d:
                y = y[(slice(d,-d),)*3]
            S[i+j] -= x.reshape(-1,3).conj().T @ y.reshape(-1,3)


def residual(p):
    # F_a = V (R V)^(a-1) E, U_a = R F_a, E = injection at mode zero.
    # Split the Hermitian Schur series at the middle of each path.
    # Contributions with 2a and 2a+1 factors are -F_a* U_a and -U_a* F_(a+1).
    S = np.zeros((7,3,3), complex)
    S[2] -= I
    F1 = V
    U1 = inverse_times(F1, p, B, 5)
    F2 = convolve(U1, 5)
    U2 = inverse_times(F2, p, 2*B, 4)
    F3 = convolve(U2, 4)
    U3 = inverse_times(F3, p, 3*B, 3)
    for x, y in [(F1,U1), (U1,F2), (F2,U2), (U2,F3), (F3,U3)]:
        subtract_pairing(S, x, y)
    # [i p cross, Z cross] = i (Z p^T - p Z^T).
    S[4] -= 1j * (np.outer(Z,p) - np.outer(p,Z))
    return S


def norm(X):
    return np.linalg.norm(X, ord=2, axis=(-2,-1))


def direct(h, p, order=13):
    """One Neumann truncation without expanding in h; no cyclic convolution."""
    W = np.polynomial.polynomial.polyval(h,w)
    assert np.all(W > 0)
    dielectric = blank(B)
    amplitudes = h*np.sqrt(W/2)[:,None,None]*C
    dielectric[tuple((B+q).T)] = amplitudes.conj()
    dielectric[tuple((B-q).T)] = amplitudes
    dielectric[B,B,B] = h*h*I
    S = -h*h*I + 0j
    F = dielectric
    for a in range(1, order//2 + 1):
        # R = -P_parallel + P_perp/(|k|^2-1) on all nonzero modes.
        radius = a*B
        j = np.moveaxis(np.indices((2*radius+1,)*3),0,-1) - radius
        k = j/h + p
        s = np.sum(k*k, axis=-1)[...,None,None]
        s[radius,radius,radius] = np.inf
        P = k[..., :, None]*k[...,None,:] / s
        U = (-P + (I-P)/(s-1)) @ F
        S -= F.reshape(-1,3).conj().T @ U.reshape(-1,3)
        if 2*a+1 <= order:
            F = blank(radius+B)
            for index in np.ndindex((2*B+1,)*3):
                box = tuple(slice(x, x+len(U)) for x in index)
                F[box] += dielectric[index] @ U
            S -= U.reshape(-1,3).conj().T @ F[B:-B,B:-B,B:-B].reshape(-1,3)
    T = 1j*h**4*(np.outer(Z,p)-np.outer(p,Z)) + h**8*((Z@Z)*I-np.outer(Z,Z))
    return norm(S-T)


def main():
    # Orders <= 5 have total momentum degree <= 3. This integer simplex
    # is unisolvent for that polynomial space, including off-shell p.
    alpha = np.array([v for v in product(range(4),repeat=3) if sum(v)<=3])
    points = alpha.astype(float)
    M = np.prod(points[:,None,:]**alpha[None,:,:],axis=2)
    samples = np.array([residual(p) for p in points])
    coeffs = np.linalg.solve(M,samples[:,:6].reshape(20,-1)).reshape(20,6,3,3)
    print("Independent check using direct lattice convolution")
    print("Momentum interpolation points", len(points), "rank", np.linalg.matrix_rank(M))
    print("Largest residual norms by order, h^1 to h^5")
    print("  on simplex nodes:", norm(samples[:,1:6]).max(axis=0))
    print("  on monomial coefficients:", norm(coeffs[:,1:6]).max(axis=0))
    assert np.max(norm(coeffs)) < 1e-10
    extra = np.array([residual(p) for p in probes])
    print("Largest residual through order 5 on six unit probes:", np.max(norm(extra[:,:6])))
    assert np.max(norm(extra[:,:6])) < 1e-10
    print("Predicted error/h^6 at leading order for six unit probes:", norm(extra[:,6]))
    print("Maximum leading coefficient norm:", np.max(norm(extra[:,6])))
    assert np.max(np.abs(extra[:,6]-extra[:,6].conj().swapaxes(-2,-1))) < 1e-9
    finite = direct(0.02, probes[5])
    print("Direct finite-h residual for h=0.02, probe 5, K=13:", finite)
    source = Path(__file__).resolve().with_name("probe_errors.csv")
    if source.exists():
        table = np.genfromtxt(source, delimiter=",", names=True)
        reference = table["error"][(table["h"]==0.02) & (table["probe"]==5)].item()
        print("Absolute difference from FFT residual norm:", abs(finite-reference))
        assert abs(finite-reference) < 1.e-14


if __name__ == "__main__":
    main()
