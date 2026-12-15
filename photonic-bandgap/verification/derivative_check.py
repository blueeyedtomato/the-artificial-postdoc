"""Exact central-row test through z**5 with arbitrary one-variable weights.

Run with Python and SymPy.  The calculation is local in x=x_1.  It checks
the identities for all jets of three smooth real functions, so in particular
they can be any periodic functions.  The carrier is q=e_3.  The test field
is exp(i*p*x) times an arbitrary constant vector, with p a real indeterminate.
The rows below represent S-L_0, with the free part removed exactly.
"""

import sympy as sp


N = 5
x, p, z, a, b = sp.symbols("x p z a b", real=True)
I, E, O = sp.I, sp.eye(3), sp.zeros(3)
e, q = E[:, 0], E[:, 2]
P, B, P1 = q * q.T, e * q.T + q * e.T, e * e.T
C = sp.Matrix([[1, 0, 1], [0, 1, 0], [1, 0, 2*I]])
A = {-1: C, 1: C.conjugate()}
w0 = sp.Integer(8)
w1, w2, w3 = (sp.Function(f"w{j}", real=True)(x) for j in range(1, 4))
w = w0 + z*w1 + z**2*w2 + z**3*w3


def check_zero(name, matrix):
    diff = matrix.expand()
    if diff != O:
        raise AssertionError(f"{name} failed, difference {diff}")


def D(f):
    return -I * f.diff(x)


def shifted(f):
    """Apply D to f(x) exp(i*p*x) and remove the exponential."""
    return p*f + D(f)


def coeff(f, symbol, power):
    return f.applyfunc(lambda entry: entry.expand().coeff(symbol, power))


def full_array():
    """Compute actual array iterates by clearing the rational denominator.

    The marker a counts carrier steps and b counts V_0 insertions.
    The central input is present only in degree zero.  The nonzero rows
    solve u=R(V_*0 + V_** u) by degree.  An omitted row with |k|>N-n
    cannot return to the center in the remaining powers.  The cutoff is
    identically one near the Taylor point.
    """
    root = sp.series(sp.sqrt(w/2), z, 0, 4).removeO().expand()
    if any((2*root**2 - w).expand().coeff(z, j) != 0 for j in range(4)):
        raise AssertionError("square-root coefficients")
    amp = [root.coeff(z, s) for s in range(4)]
    print("PASS  2*(sqrt(w/2))^2 = w modulo z^4, w0=8, w1,w2,w3 arbitrary")

    u = {(0, 0): E}
    forcing = {}
    central = {}
    for n in range(1, N+1):
        radius = min(n, N-n)
        for k in range(-radius, radius+1):
            f = b * u.get((k, n-2), O)
            for j in (-1, 1):
                for s in range(min(n, 4)):
                    prior = u.get((k-j, n-1-s))
                    if prior is not None:
                        f += a * amp[s] * A[j] * prior
            f = f.expand()
            if k == 0:
                central[n] = -f
                continue

            # [k^2 + z^2 (D^2-1)] u_k
            #   = [z^2 I - (k*q+z*e*D)(k*q+z*e*D)^T] f_k .
            forcing[k, n] = f
            g = forcing.get((k, n-1), O)
            h = forcing.get((k, n-2), O)
            prev = u.get((k, n-2), O)
            rhs = (-k**2 * P * f - k * B * shifted(g)
                   + h - P1 * shifted(shifted(h))
                   + prev - shifted(shifted(prev)))
            u[k, n] = (rhs/k**2).expand()
    return central


def paired(M, parity=0):
    return sum((j**parity * A[-j] * M * A[j] for j in A), O) / 2


# P(q+z*e) has coefficients P, B, P1-P, -B through order three.
J0, J1, J2 = paired(P), paired(B, 1), paired(P1-P)
J3, K = -J1, paired(E-P)


def expected():
    """Direct walk formulas, independent of the denominator recurrence."""
    two = {
        2: w0*J0,
        3: w1*J0 + w0*J1*p,
        4: w2*J0 + J1*(w1*p + D(w1)/2) + w0*(J2*p**2 - K),
        5: (w3*J0 + J1*(w2*p + D(w2)/2)
            + J2*(w1*p**2 + D(w1)*p + D(D(w1))/2) - K*w1
            + w0*(J3*p**3 + J1*p)),
    }
    # The two signs of 0 -> j -> j -> 0. At these orders R_j^2
    # uses only the constant and linear terms of the projection P.
    dc = {4: -w0*J0, 5: -w1*J0 - w0*J1*p}
    # The two signs of 0 -> j -> 2j -> j -> 0. The middle row has
    # half the linear coefficient of either outer row.
    H0, H1 = O, O
    for j in A:
        left, right = A[-j], A[j]
        H0 += left*P*left*P*right*P*right / 4
        H1 += j * (left*B*left*P*right*P*right
                   + left*P*left*B*right*P*right/2
                   + left*P*left*P*right*B*right) / 4
    four = {4: w0**2*H0, 5: 2*w0*w1*H0 + w0**2*H1*p}
    return {
        n: ((-b*E if n == 2 else O) + a**2*two.get(n, O)
            + a**2*b*dc.get(n, O) + a**4*four.get(n, O))
        for n in range(1, N+1)
    }


def adjoint(matrix):
    # All functions, their ordinary derivatives and marker variables are
    # real. In right-normal form the adjoint of M_d(x) D^d is D^d M_d^*.
    result = O
    for d in range(N-1):
        term = coeff(matrix, p, d).T.xreplace({I: -I})
        for _ in range(d):
            term = shifted(term)
        result += term
    return result


def main():
    actual = full_array()
    reference = expected()
    for n in range(1, N+1):
        check_zero(f"central order {n}", actual[n] - reference[n])
        check_zero(f"adjoint order {n}", actual[n] - adjoint(actual[n]))
    print("PASS  full S-L0 through z^5, including all powers of p and both markers")
    print("PASS  formal self-adjointness separately at all five orders")
    print("Below: q=e3, p along e1, entries after removing the path markers.")

    for r, wr in ((1, w1), (2, w2), (3, w3)):
        for d in range(N-1-r):
            n = 2+r+d
            block = coeff(actual[n], p, d)
            new = block - block.subs(wr, 0).doit()
            check_zero(f"r={r}, d={d}", new - a**2*wr*(J0, J1, J2)[d])
        print(f"PASS  r={r}, d=0..{N-2-r}: new term w{r}*J_d at order 2+r+d")

    for r, wr in ((1, w1), (2, w2)):
        block = coeff(actual[3+r], p, 0)
        correction = block - block.subs(wr, 0).doit()
        check_zero(f"half derivative r={r}", correction - a**2*J1*D(wr)/2)
        if correction.expand() == O:
            raise AssertionError("vanishing derivative test")
        entry = correction[0, 2].subs({a: 1, b: 1}).expand()
        print(f"PASS  z^{3+r} p^0, (1/2) J_1(D w{r}), entry (1,3) = {entry}")

    for n in (4, 5):
        for path, jumps, stays in (("DC", 2, 1), ("four jumps", 4, 0)):
            block = coeff(coeff(actual[n], a, jumps), b, stays)
            if block == O:
                raise AssertionError(f"missing {path} at {n}")
            print(f"PASS  z^{n} {path}: entry (3,3) = {block[2, 2]}")
    print("All identities are exact symbolic equalities.")


if __name__ == "__main__":
    main()
