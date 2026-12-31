"""Reproduce the article's arithmetic with Python 3. Run: python3 check.py

These are numerical consequences of the proposed theorems, not a proof of them.
"""
# Page references are to the paper and supplement at doi:10.5281/zenodo.25579879.
from decimal import Decimal as D, ROUND_CEILING, getcontext
from math import ceil, exp, floor, isclose, log10, sqrt

getcontext().prec = 40
pi = D("3.141592653589793238462643383279502884197")
c = D(299792458)                   # metres per second
lam = D("1.55e-6")                 # vacuum wavelength in metres
f0 = c / lam
E, power = D(12), D("0.90")        # relative permittivity, minimum power fraction
length = D("50e-6")                # separate example for the slider

# Theorem 4, p. 7. A half-wave in each direction requires the (1,1) cutoff.
a, b = D("10.5"), D("4.7")
nm = lam * 10**9
sides = [nm / (2 * x.sqrt()) for x in (a, b)]
inside, cutoff = nm / E.sqrt(), nm / (a + b).sqrt()
assert [round(x) for x in (*sides, inside, cutoff)] == [239, 357, 447, 398]
print("Hole (nm): %.3f x %.3f. Wavelength inside: %.3f. Third cutoff: %.3f." %
      (*sides, inside, cutoff))

# Supplement pp. 68, 70, S80 and S82. Use just one uniform end, longer
# than 23 wavelengths. For left incidence the amplitude threshold squared
# is the required power fraction. The frequency window is [0.5, 1.008] f0.
solid = 10**5 * f0 * (-D("10.8") * 23).exp() / power
assert solid < D("3e-89") < D("0.008") * f0
print(f"Three beams, solid end: < {solid:.6g} Hz (approximate ceiling).")

# Equation (4), p. 10, and supplement p. 101. At each cutoff count one
# polarization on the axes and two elsewhere. The supremum takes the
# right-hand limit at a cutoff. Above 400 use the ellipse area plus axes.
orders = sorted(a*i*i + b*j*j for i in range(7) for j in range(10)
                if 0 < a*i*i + b*j*j <= 400 for _ in range(2 if i*j else 1))
assert orders[:5] == [b, a, a+b, a+b, 4*b]
k0 = max(E*n / max(E, x) for n, x in enumerate(orders, 1))
assert k0 == D(150) / 47 < D("3.2")
assert E * (pi / (2*(a*b).sqrt()) + (1/a.sqrt() + 1/b.sqrt())/20) < k0

# Supplement p. 106 (S19.1): K0 is nondecreasing. Thus K/3.2 works
# throughout the octave. Theorem 10, p. 11: widths scale from rad/s to Hz.
# In the length condition the dimensionless product is 2*pi*W*length/c.
W = f0 / 2
width = {}
for K in range(160, 641):
    R = D(K) / D("3.2")
    required = (4*R / (3*E.sqrt()) + D("5.4")) * c / (2*pi*W)
    assert R >= 20 and required <= length
    exponent = R * R.sqrt() / (16*E.sqrt())
    raw = W * 3500 * E / (power*R) * (-exponent).exp()
    # Cross-check the browser formula in ordinary double precision.
    r = K / 3.2
    fraction = 42000 / (0.9*r) * exp(-r**1.5 / (16*sqrt(12)))
    js = 299792458 / (2*1.55e-6) * fraction
    assert isclose(js, float(raw), rel_tol=1e-12)
    assert (fraction >= 1) == (raw >= W)
    if fraction < 1:
        # Check the displayed ceiling in engineering units against Decimal.
        unit = 3 * floor(log10(js)/3)
        value = js / 10**unit
        places = 2 - floor(log10(value))
        shown = D(ceil(value * 10**places)).scaleb(unit - places)
        assert raw <= shown < raw + D(1).scaleb(raw.adjusted() - 2)
    width[K] = min(W, raw)
    if K > 160:
        assert 0 < width[K] <= width[K-1]

print(f"All 481 counts pass. Longest required hole: {required*10**6:.6f} µm.")
assert width[160] == W
print("160: whole octave")
for K, unit, expected in [(320, "MHz", "659"), (480, "Hz", "122"),
                          (512, "Hz", "3.91"), (640, "µHz", "1.56")]:
    value = width[K] / D({"MHz": "1e6", "Hz": "1", "µHz": "1e-6"}[unit])
    rounded = value.quantize(D(expected), rounding=ROUND_CEILING)
    assert rounded == D(expected)
    print(f"{K}: {value:.9g} {unit}, rounded up to {rounded} {unit}")
ratio = width[480] / width[512]
assert round(ratio) == 31
print(f"Ratio of unrounded bounds at 480 and 512: {ratio:.6f}")

# Theorem 8 and example (ii), pp. 9–10. Test each orthonormal input at
# one watt. The mean stored energy in the hole is distinct from pulse delay.
R = D(512) / D("3.2")
assert 2*pi*W*length/c >= 4*R / (3*E.sqrt())
joules = power * length/c * (R * R.sqrt() / (16*E.sqrt())).exp() / 20
assert 54 < joules < 55
print(f"512 beams: mean stored energy lower bound ≈ {joules:.6f} J at 1 W.")

# Follow-up: 10 dB means a factor of ten in power. For a vertical
# polarizer add the two field components before squaring.
transmission = D(10) ** (-D('0.2') * 100 / 10)
assert 1000 * transmission == 10  # microwatts from 1 mW
for x, y, expected in [(1, 0, .5), (0, 1, .5), (1, 1, 1), (1, -1, 0)]:
    assert (x + y)**2 / (2*(x*x + y*y)) == expected
# doi:10.5281/zenodo.25625759, Table 1 and Theorem 3(b).
# This is a limiting ratio. Fix the minimum share before taking the limit.
assert 2**2 == 4 and D('1.343') * 1000 == 1343
print("100 km: 10 microwatts. Polarizer: 50%, 50%, 100%, 0%.")
