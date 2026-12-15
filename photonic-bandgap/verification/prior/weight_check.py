"""Small, simultaneous positive-weight example. Python 3.10+, scipy, numpy and sympy.
LP is for discovery only. Integer reconstruction verifies signs, equality and rank.
"""
import numpy as np
from scipy.optimize import linprog
from sympy.polys.matrices import DomainMatrix
from itertools import combinations_with_replacement as cwr

assert __debug__
rng=np.random.default_rng(1706)
D=3
n=2400
qbank=np.array([[a,b,c] for a in range(1,13) for b in range(-11,12) for c in range(-11,12)
                if 3**2<=a*a+b*b+c*c<=12**2],dtype=np.int64)
q=rng.permutation(qbank)[:n]
assert len(set(map(tuple,q)))==n and min(q[:,0])>0
a,b=rng.integers(-3,4,(2,n,3,3))
A=a+a.transpose(0,2,1)
B=b+b.transpose(0,2,1)
# Exact integers. Store |q|^(2d+2) times [h^d] P(q+h p) by monomial.
u=(q*q).sum(axis=1)
I=np.eye(3,dtype=np.int64)
pcoef={}
features=[]
degrees=[]
for d in range(D+1):
    for ix in cwr(range(3),d):
        numerator=np.zeros((n,3,3),dtype=np.int64)
        if d==0: numerator=q[:,:,None]*q[:,None,:]
        if d==1: numerator=q[:,:,None]*I[ix[0],:]+q[:,None,:]*I[ix[0],:,None]
        if d==2:
            for i,j in set((ix,ix[::-1])): numerator[:,i,j]+=1
        value=numerator*u[:,None,None]**d
        for j in set(ix):
            sub=list(ix)
            sub.remove(j)
            value-=2*q[:,j,None,None]*pcoef[tuple(sub)]
            if j in sub:
                sub.remove(j)
                value-=u[:,None,None]*pcoef[tuple(sub)]
        pcoef[ix]=value
        if d%2: col=B@value@A-A@value@B
        else: col=A@value@A+B@value@B
        col*=u[:,None,None]**(D-d)
        features.extend(col[:,i,j] for i,j in cwr(range(3),2) if d%2==0 or i!=j)
        degrees.extend([d]*(6 if d%2==0 else 3))
# Independently rebuild numerator recurrence via arbitrary precision scalar
# evaluation at unisolvent directions for polynomials of degree <=3.
def check(p):
    S=np.array(p,dtype=object)
    v=q.astype(object)
    aa,bb=A.astype(object),B.astype(object)
    R=(v*v).sum(axis=1)[:,None,None]
    poly=[]
    for d in range(D+1):
        N=sum((np.prod(S[list(ix)])*pcoef[ix].astype(object) for ix in cwr(range(3),d)))
        raw=N.copy()
        if d>=1: raw+=2*(v@S)[:,None,None]*poly[-1]
        if d>=2: raw+=(S@S)*R*poly[-2]
        T=[v[:,:,None]*v[:,None,:],v[:,:,None]*S[None,None,:]+S[None,:,None]*v[:,None,:],
           S[:,None]*S[None,:],0][d]
        assert (raw==T*(R**d)).all()
        poly.append(N)
        if d%2: H=bb@N@aa-aa@N@bb
        else: H=aa@N@aa+bb@N@bb
        target=H*R**(D-d)
        expected=np.stack([target[:,i,j] for i,j in cwr(range(3),2) if d%2==0 or i!=j])
        combined=(np.array(features,dtype=object)[np.array(degrees)==d]
                  .reshape(-1,len(expected),n))
        assert (sum(np.prod(S[list(ix)])*block for ix,block in zip(cwr(range(3),d),combined))==expected).all()
        assert ((R>0)).all()
F=np.asarray(features)
rhs=np.zeros(len(F),dtype=np.int64);rhs[[0,3,5]]=1
J=F/u**(D+1)
J*=6.**np.array(degrees)[:,None]
norm=np.linalg.norm(J,axis=0)
result=linprog(rng.random(n),A_eq=J/np.maximum(norm,1e-9),b_eq=rhs,bounds=(0,None),method='highs-ds')
assert result.success
idx=np.flatnonzero(result.x>1e-12)
print('through degree',D,'; candidate count',n,'; active count and target dimension',len(idx),len(rhs))
assert len(idx)==len(rhs)
# Exact independent verification on the selected subset.
q=q[idx]; A=A[idx]; B=B[idx]; n=len(idx)
features=F[:,idx]
pcoef={key:val[idx] for key,val in pcoef.items()}
for i in range(D+1):
    for j in range(D+1-i): check((i,j,1))
C=DomainMatrix.from_list_sympy(n,n,features.tolist()).to_dense()
target=DomainMatrix.from_list_sympy(n,1,rhs[:,None].tolist()).to_dense()
# solve_den with nonzero denominator on square C certifies full rank.
x,den=C.solve_den(target,method='rref')
assert den!=0 and C*x==target*den
weights=[int(row[0])*int(u[k])**(D+1) for row,k in zip(x.to_list(),idx)]
assert all(num*int(den)>0 for num in weights)
print('Exact full rank with positive rational weights and zero residual at all degrees tested.')
print('Distinct radii:',len(set(u[idx])),'; minimum weight (rounded):',min(num/int(den) for num in weights))
print('Selected column indices:',*idx)
print('This small example is NOT a degree-88 certificate.')

