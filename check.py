"""Reproduce the bias sweep in The Artificial Postdoc. Run with Python 3."""
from math import sin, cos, radians, isclose, tan


def difference(x, bias):
    # Relative phase = pi/2 - (x + bias). Units are radians.
    a = sin(x + bias)
    plus, minus = (1 + a) / 2, (1 - a) / 2
    return plus - minus


def response(x, bias):
    return (difference(x, bias) - difference(0, bias)) / cos(bias)


def check():
    for degree in range(-45, 46):
        b = radians(degree)
        for i in range(-100, 101):
            x = i / 100
            y = response(x, b)
            odd = (y - response(-x, b)) / 2
            assert isclose(y, sin(x) + tan(b) * (cos(x) - 1), abs_tol=1e-12)
            assert isclose(odd, sin(x), abs_tol=1e-12)
        # Estimate the cubic coefficient from the third central difference.
        h = 0.002
        f = lambda x: response(x, b)
        c3 = (f(2*h) - 2*f(h) + 2*f(-h) - f(-2*h)) / (12*h**3)
        assert isclose(c3, -1/6, abs_tol=1e-6)
    print("Passed 18,291 response and odd-part checks, plus 91 cubic checks.")
    print("  Bias    y(-1)    y(+1)      Odd    Deficit")
    for degree in (-45, -30, -15, 0, 15, 30, 45):
        b = radians(degree)
        neg, pos = response(-1, b), response(1, b)
        odd = (pos - neg) / 2
        print(f"{degree:5}° {neg:+8.4f} {pos:+8.4f} {odd:8.4f} {1-odd:9.2%}")


if __name__ == "__main__":
    check()
