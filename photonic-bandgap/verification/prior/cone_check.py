"""Exact check. Python 3.10+, standard library, run with assertions enabled."""
from functools import lru_cache
from itertools import combinations_with_replacement as cwr, product
from math import comb, factorial, prod
from fractions import Fraction as F

assert __debug__
coords = range(3)
pairs = list(cwr(coords,2))
I = [[int(i==j) for i in coords] for j in coords]
def triple(i,j):
    return tuple(I[i][s]+I[j][s] for s in coords)

def reciprocal(a,b,c):
    # Coefficients at the north pole via the series in x^2+y^2,
    # then the binomial expansion of (1+z)^(-2k-2).
    if min(a,b,c)<0 or a%2 or b%2: return 0
    k=(a+b)//2
    return (-1)**(k+c)*comb(k,a//2)*comb(2*k+1+c,c)

@lru_cache(None)
def partial(a,b,c):
    # Cartesian partial derivatives of P at e3, with exact integers.
    ans={}
    for i,j in pairs:
        r,s,t=triple(i,j)
        coeff=sum(comb(t,h)*reciprocal(a-r,b-s,c-h) for h in range(t+1))
        ans[i,j]=ans[j,i]=coeff*factorial(a)*factorial(b)*factorial(c)
    return ans

def contractions(n):
    # Build Delta^n (partial_i partial_j P_ab) by multinomial expansion.
    out={(i,j,a,b):0 for i,j,a,b in product(coords,repeat=4)}
    for x in range(n+1):
        for y in range(n+1-x):
            z=n-x-y
            mult=comb(n,x)*comb(n-x,y)
            for i,j in pairs:
                r,s,t=triple(i,j)
                for (a,b),value in partial(2*x+r,2*y+s,2*z+t).items():
                    out[i,j,a,b]+=mult*value
                    if i!=j: out[j,i,a,b]+=mult*value
    return out

def independent(A,derivs):
    l1=l2=0
    for i,j,a,b in product(coords,repeat=4):
        l1+=A[i][a]*derivs[j,j,a,b]*A[b][i]
        l2+=A[i][a]*derivs[i,j,a,b]*A[b][j]
    return l1,l2

def manuscript(A,m):
    s=sum(e*e for row in A for e in row)
    g=A[2][2]
    t=sum(A[i][i] for i in coords)
    w=sum(e*e for e in A[2])
    return ((m*(m-1)-6)*(w-F(s,3)),
            (1+F(m,3))*s+t*t-(m+2)*(3+F(m,3))*w-2*(m+2)*t*g+(m+2)*(m+4)*g*g)

def with_ones(*ix):
    A=[[0]*3 for _ in coords]
    for k in ix:
        i,j=pairs[k]
        A[i][j]=A[j][i]=1
    return A

# Values on coordinate vectors and on their pairwise sums determine a
# quadratic form on all of Sym(3). No sampling of floating-point angles.
samples=[with_ones(*{i,j}) for i,j in cwr(range(6),2)]
Aplus=[[-1,0,0],[0,-1,0],[0,0,1]]
Aminus=[[1,0,1],[0,0,0],[1,0,0]]
for m in range(0,88,2):
    c=prod(j*(j-1)-6 for j in range(0,m,2))
    assert c
    T=contractions(m//2)
    for A in samples:
        got=independent(A,T)
        assert got==tuple(c*x for x in manuscript(A,m)), (m,A,got)
    plus,minus=[tuple(F(v,c) for v in independent(A,T)) for A in (Aplus,Aminus)]
    assert plus==(0,F(2*m*m+16*m+30,3))
    assert minus==(0,-F(m*m+8*m+6,3))
    if m in [0,2,4,86]: print('d=',m+2,' L2/c_m signs and values:',plus[1],minus[1])
    partial.cache_clear()
print('Matched both contractions at 44 even degrees on 21 determining symmetric matrices,',
      44*21*2,'exact scalar checks.')
print('Matched all',44*2,'signed witnesses.')
dim=sum(comb(d+2,2)*(6 if d%2==0 else 3) for d in range(89))
print('Dimension of full weight target space:',dim)
# No single shell can even cancel even degrees 2,4,6 with a nonzero
# positive combination. Extrapolate the normalized L2 quadratic to m=-2.
T0,T1,T2=(contractions(n) for n in range(3))
for A in samples:
    y=[F(independent(A,T)[1],c) for T,c in zip((T0,T1,T2),(1,-6,24))]
    value=3*y[0]-3*y[1]+y[2]
    assert value==F(sum(e*e for row in A for e in row),3)+sum(A[i][i] for i in coords)**2
    assert value>0
print('Negative control: common-radius cancellation at d=2,4,6 fails by a positive quadratic form.')

