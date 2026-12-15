"""Exact reverse/forward laminate test including arbitrarily weak contrasts.
Each case uses all three principal directions and all three layer replacements.
"""
from fractions import Fraction as Q
from itertools import product
assert __debug__
count=0
minimum=Q(1)
for delta in [Q(1,10**n) for n in (100,30,10,6,3,2,1,0)]+[Q(2),Q(10),Q(1000)]:
    tau=(1+delta)**2-1
    a=(6+tau)/(6+4*tau)
    b=a*(1+tau)
    r=(1-a)*tau/(4*(6+tau))
    for v in product((-1,0,1), repeat=3):
        ds=[1+r*j for j in v]
        f=(3/(b-a)+1/a)/(sum(1/(d-a) for d in ds)+1/a)
        ws=[a*(f/(d-a)-1/(b-a)) for d in ds]
        assert sum(ws)+f==1
        assert f>0 and min(ws)>0
        if v==(0,0,0): assert f==Q(1,2) and ws==[Q(1,6)]*3
        vals=[b]*3
        old=Q(1)
        for k,w in enumerate(ws):
            theta=(old-w)/old
            assert 0<theta<1
            minimum=min(minimum,theta,1-theta)
            vals=[1/(theta/d+(1-theta)/a) if k==j else theta*d+(1-theta)*a
                  for j,d in enumerate(vals)]
            old-=w
        assert vals==ds and old==f
        count+=1
print(count,'exact tensor reconstructions; three successive normal/tangential means each.')
print('Extremes: delta=10^-100 through delta=1000. Smallest fraction (rounded):',float(minimum))
print('Tests effective tensor arithmetic only, not Maxwell convergence or finite-cell performance.')

