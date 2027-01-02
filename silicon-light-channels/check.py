"""Numbers for the silicon note. Run with Python 3. This checks the geometry, not the theorems."""
from math import pi, sqrt

def silicon_fraction(diameter_nm):
    radius_um = diameter_nm / 2000
    cell_um2 = sqrt(3) / 2  # 1 micrometer between nearest centers
    return 1 - pi * radius_um ** 2 / cell_um2

print('Solid silicon at 1.55 micrometers:', 2*pi*12.1 / 1.55**2, 'channels per square micrometer')
print('Frequency ratio at half maximum:', 2**1.22)
for d in (600, 700):
    print(f'{d} nm: {silicon_fraction(d):.1%} silicon')
assert round(100 * silicon_fraction(600), 1) == 67.4
assert round(100 * silicon_fraction(700), 1) == 55.6
assert silicon_fraction(685) > 0.57435 > silicon_fraction(690)
print('Theorem 2 applies from diameter', 2000*sqrt((1-.57435)*sqrt(3)/(2*pi)), 'nm up to touching.')
