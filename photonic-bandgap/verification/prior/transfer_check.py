"""Local 1D transfer test for photonic-bandgap.md. Run with Python, NumPy and SciPy.

Integrate the two columns of the fundamental matrix. Use the directly computed
trace, without renormalizing determinants or replacing the trace by an expansion.
No full periodic medium, spectral sum or three-dimensional Maxwell fiber is tested.
"""
import math as m
import numpy as np
import scipy
from scipy.integrate import quad, solve_ivp
from scipy.optimize import brentq

D = 0.1
J = np.array([[0., 1.], [-1., 0.]])
H = np.diag([-1., 1.])
I = np.eye(2)


def bump(x):
    z = (x - 0.05) / 0.04
    return m.exp(1 - 1 / (1 - z*z)) if abs(z) < 1 else 0.


def rotation(a):
    return m.cos(a)*I + m.sin(a)*J


def transfer(t, k, plateau=False, refine=False):
    length = m.ceil(t**-2) if plateau else D

    def rhs(x, y):
        w = t if plateau else t*bump(x)
        return ((k*J + w*H) @ y.reshape(2, 2)).ravel()

    tol = 5e-14 if refine else 5e-13
    step = np.inf if plateau else D / (64 if refine else 32)
    sol = solve_ivp(rhs, (0, length), I.ravel(), method="DOP853",
                    rtol=tol, atol=tol*0.01, max_step=step, t_eval=[length])
    if not sol.success:
        raise RuntimeError(sol.message)
    return sol.y[:, -1].reshape(2, 2)


def check(t, k0, n, errors):
    u = transfer(t, k0)
    # tr(R(a)U) = cos(a) tr(U) + sin(a) tr(JU).
    d = (m.atan2(np.trace(J @ u), np.trace(u)) % m.tau) / k0
    assert 0 <= d <= m.tau/k0

    def surplus(k):
        return np.trace(rotation(k*d) @ transfer(t, k)) - 2

    # Bracket a trace-2 boundary in each direction, holding d fixed.
    edges = [brentq(lambda h: surplus(k0 + sign*h), 0., 0.1/(d+D),
                    xtol=1e-16) for sign in (-1, 1)]
    # Independent leading coefficient |integral f(x) exp(2ik0 x) dx|^2.
    lead = sum(quad(lambda x: bump(x)*fn(2*k0*x), .01, .09,
                    epsabs=1e-14, epsrel=1e-13)[0]**2 for fn in (m.cos, m.sin))
    values, powers = [], []
    for k in (k0 - t**4, k0, k0 + t**4):
        r = rotation(k*d)
        f = r @ transfer(t, k)
        s = np.trace(f) - 2
        values.append(s)
        powers.append(np.trace(np.linalg.matrix_power(f, n)))
        errors[0] = max(errors[0], abs(np.linalg.det(f) - 1))
        errors[1] = max(errors[1], abs(np.trace(r @ transfer(t, k, refine=True))-2-s))
        if s > 0:
            exact_det1 = 2*m.cosh(n*m.acosh(1+s/2))
            errors[2] = max(errors[2], abs(powers[-1]/exact_det1 - 1))
    assert (min(values) > 0) == (min(edges) > t**4)
    return (d, values[1]/t**2, lead, min(values[0], values[2]),
            *(h / t**4 for h in edges), min(powers), np.trace(u)-2, surplus(k0+t**3))


def main():
    print(f"NumPy {np.__version__}, SciPy {scipy.__version__}. Run python3 transfer_check.py")
    print("W=t*exp(1-1/(1-z^2)) for |z|<1, z=(x-0.05)/0.04, zero elsewhere.")
    print("Centers k0=t/2, 0.25, 1, 2. Fixed d per center. Both offsets ±t^4")
    print("are tested even outside [t/2,2]. S=tr(F)-2. Lead=|integral f exp(2ik0 x)|^2.")
    print("Edge ratios are measured distances to tr(F)=2 on each side divided by t^4.")
    print("min tr(B) includes center and offsets, B=F^N, N=ceil(1/t^2).")
    print("Last two columns give S with d=0 at center and with tuned d at k0+t^3.")
    print(" 1/t     k0        d     S0/t^2       lead   min S(±t^4)  left/t^4 right/t^4  min tr(B)    S(d=0)     S(+t^3)")
    errors = np.zeros(4)
    for j in range(3, 10):
        t = 2.**(-j)
        n = m.ceil(t**-2)
        for k in (0., t/4, t/2):
            tr = np.trace(transfer(t, k, plateau=True))
            theory = 2*m.cosh(n*m.sqrt(t*t-k*k))
            errors[3] = max(errors[3], abs(tr/theory - 1))
            assert m.log(tr)*t >= 0.86
        for k0 in (t/2, 0.25, 1., 2.):
            d, s, lead, worst, left, right, power, zero, coarse = check(t, k0, n, errors)
            label = "t/2" if k0 == t/2 else f"{k0:g}"
            print(f"{1/t:4.0f} {label:>7} {d:8.3f} {s:10.8f} {lead:10.8f} {worst:+13.5e}"
                  f" {left:9.3g} {right:9.3g} {power:11.4g} {zero:+11.3e} {coarse:+11.3e}")
            assert zero < 0 and abs(s/lead-1) < 1e-4
            if j >= 5:
                assert worst > 0 and t*m.log(power) > 0.04
    print("Max absolute determinant error and change in S on tighter integration",
          *(f"{v:.3g}" for v in errors[:2]))
    print("Max relative error of direct trace of hyperbolic powers vs 2 cosh(N acosh(tr(F)/2))",
          f"{errors[2]:.3g}")
    print("Plateau at k=0,t/4,t/2. Max relative trace error vs 2 cosh(N sqrt(t^2-k^2))",
          f"{errors[3]:.3g}")
    assert max(errors[:2]) < 1e-11 and max(errors[2:]) < 1e-5
    print("Finite sample of local transfers only. No test of the full period or 3D spectrum.")


if __name__ == "__main__":
    main()
