"""N=5 constant-vector synthesis and numerical central Schur complement.
Coordinates y=x/h are 2*pi periodic. Fourier convention exp(i q.y).
See README for execution, controls, and convergence error qualification.
"""
from pathlib import Path
import numpy as np
from scipy.optimize import linprog
from scipy.fft import fftn, ifftn
from itertools import combinations_with_replacement as cwr, product
from math import comb
import json, csv
HERE = Path(__file__).resolve().parent
I = np.eye(3)
Z = np.array([0.3,-0.4,0.5])
def skew(v):
    x,y,z = v
    return np.array([[0,-z,y],[z,0,-x],[-y,x,0]])
def first(p): return 1j*(skew(p)@skew(Z)-skew(Z)@skew(p))
def target(h,p): return h**4*first(p)-h**8*(skew(Z)@skew(Z))
def op(x): return np.linalg.norm(x,ord=2,axis=(-2,-1))

def seed(B=3,seed=1706):
    rng=np.random.default_rng(seed)
    q=np.array([x for x in product(range(-B,B+1),repeat=3) if x>(0,0,0)])
    A,Bb=rng.normal(size=(2,len(q),3,3))
    C=A+1j*Bb
    C=C+C.transpose(0,2,1)
    C/=np.linalg.norm(C,axis=(1,2))[:,None,None]
    return q,C

def jets(q,C):
    pcoef={}; columns=[]; degrees=[]
    u=(q*q).sum(axis=1)[:,None,None]
    for d in range(4):
        for ix in cwr(range(3),d):
            N=np.zeros((len(q),3,3))
            if d==0: N=q[:,:,None]*q[:,None,:]
            if d==1: N=q[:,:,None]*I[ix[0],:]+q[:,None,:]*I[ix[0],:,None]
            if d==2:
                for i,j in set((ix,ix[::-1])): N[:,i,j]+=1
            for j in set(ix):
                sub=list(ix); sub.remove(j)
                N-=2*q[:,j,None,None]*pcoef[tuple(sub)]
                if j in sub:
                    sub.remove(j); N-=pcoef[tuple(sub)]
            pcoef[ix]=N/u
            val=C@pcoef[ix]@C.conj()
            val=val.imag if d%2 else val.real
            columns.extend(val[:,i,j] for i,j in cwr(range(3),2) if d%2==0 or i!=j)
            degrees.extend([d]*(3 if d%2 else 6))
    return np.array(columns),np.array(degrees)

def fit0(J):
    n=J.shape[1]
    rhs=np.zeros(len(J)); rhs[[0,3,5]]=1
    # w=v+rho 1, v>=0. Maximize the minimum weight rho.
    a=np.column_stack([J,J.sum(axis=1)])
    res=linprog(np.r_[np.zeros(n),-1.],A_eq=a,b_eq=rhs,method='highs-ds')
    if not res.success: return None
    w=res.x[:n]+res.x[n]
    w+=np.linalg.lstsq(J,rhs-J@w,rcond=None)[0]
    assert min(w)>0
    return w


AX=(0,1,2)
def realspace(x): return ifftn(x,axes=AX,norm='forward')
def fourier(x): return fftn(x,axes=AX,norm='forward')
def synth(M,q,C,b):
    a=np.zeros((M,M,M,3,3),complex)
    a[tuple((-q).T)]=b[:,None,None]*C
    a[tuple(q.T)]=b[:,None,None]*C.conj()
    return realspace(a).real
def modes(M):
    r=np.rint(np.fft.fftfreq(M)*M)
    return np.stack(np.meshgrid(r,r,r,indexing='ij'),axis=-1)
def outer(v,w): return v[..., :,None]*w[...,None,:]
def poly(V,p):
    # Solve L_j u_j = (V u)_j for each nonzero fast j by coefficient
    # comparison through n=4, multiplying the numerator and dividing by
    # |j+hp|^2-h^2. The -1 longitudinal eigenvalue is included.
    M=len(V[1])
    j=modes(M)
    a=(j*j).sum(axis=-1)[...,None,None]; a[0,0,0]=1
    b=2*(j@p)[...,None,None]; c=p@p-1
    N=[-outer(j,j), -outer(j,p)-outer(p,j),I-outer(p,p)]
    f=[0]; u=[0]; v=[I]; eff={}
    for n in range(1,6):
        F=fourier(sum(V[l]@v[n-l] for l in range(1,n+1)))
        f.append(F)
        eff[n]=-F[0,0,0].copy()
        if n==5: break
        val=sum(N[l]@f[n-l] for l in range(min(n,3)))
        if n>=2: val-=b*u[n-1]
        if n>=3: val-=c*u[n-2]
        val[0,0,0]=0
        u.append(val/a); v.append(realspace(u[-1]))
    return eff

# Scalar coefficient of h^n p^ix, with differentiated terms already
# accounted for by evaluating at constant p on the full high block.
def match(q,C,J,degs,w):
    M=16
    assert M>5*np.max(abs(q))
    for r in (1,2,3,4):
        beta=[np.sqrt(w[0]/2)]
        for j in range(1,5):
            beta.append((w[j]/2-sum(beta[k]*beta[j-k] for k in range(1,j)))/(2*beta[0]))
        V=[None]+[synth(M,q,C,b)+(I if k==1 else 0.) for k,b in enumerate(beta)]
        def residual(p):
            S=poly(V,p); S[4]-=first(p)
            return S
        if r==4:
            err=max(op(residual(p)[n]) for p in probes for n in (1,2,3,4,5))
            print("Maximum unmatched coefficient on validation momenta",err)
            assert err < 1.e-10
            return w
        origin=residual(np.zeros(3))
        plus=[residual(p) for p in I];minus=[residual(-p) for p in I]
        rhs=[]
        for d in range(4-r):
            n=2+r+d
            for ix in cwr(range(3),d):
                if d==0: val=origin[n]
                elif d==1:
                    a=ix[0]; val=(plus[a][n]-minus[a][n])/2
                else:
                    a,b=ix
                    if a==b: val=(plus[a][n]+minus[a][n])/2-origin[n]
                    else: val=residual(I[a]+I[b])[n]-plus[a][n]-plus[b][n]+origin[n]
                mat=val.imag if d%2 else val.real
                rhs.extend(-mat[i,j] for i,j in cwr(range(3),2) if d%2==0 or i!=j)
        # Relative minimum-norm correction. Baseline weights stay positive.
        Mj=J[degs<=3-r]
        w[r]=np.linalg.lstsq(Mj*w[0],rhs,rcond=None)[0]*w[0]
        print('r =',r,'equations',len(rhs),'max relative weight coefficient',np.max(abs(w[r]/w[0])),
              'max absolute linear residual',max(abs(Mj@w[r]-rhs)))
    return w

probes=np.array([[1,0,0],[0,1,0],[0,0,1],[2,-1,2],[1,2,3],[3,1,-2]],float)
probes/=np.linalg.norm(probes,axis=1)[:,None]
def design():
    q,C=seed(3,1713); J,degs=jets(q,C)
    w=np.zeros((5,len(q)))
    w[0]=fit0(J)
    print("Carrier pairs",len(q),"radii",len(set((q*q).sum(axis=1))),"rank",np.linalg.matrix_rank(J),"condition",np.linalg.cond(J))
    print("w0: range",w[0].min(),w[0].max(),"relative to mean",w[0].min()/w[0].mean())
    w=match(q,C,J,degs,w)
    np.savez(HERE/'medium.npz',q=q,C=C,w=w,Z=Z,probes=probes)
    return q,C,w

def tensor(q,C,w,h,M):
    W=sum(h**r*v for r,v in enumerate(w))
    assert min(W)>0
    V=h*synth(M,q,C,np.sqrt(W/2))+h*h*I
    return V


def actual(V,h,p,K):
    # Actual shifted inverse for each Fourier momentum. No expansion in h.
    # Return the correction to L0, keeping up to K factors of V.
    M=len(V)
    assert M>3*K
    k=modes(M)/h+p
    den=(k*k).sum(-1)-1
    den[0,0,0]=1
    R=(I-outer(k,k))/den[...,None,None]
    R[0,0,0]=0
    G=V
    S=-h*h*I+0j
    for j in range(2,K+1):
        G=V@realspace(R@fourier(G))
        S-=G.mean(axis=AX)
    return S

def main():
    q,C,w=design()
    rows=[]
    for h in [.02,.01,.005,.0025,.00125]:
        W=sum(h**r*x for r,x in enumerate(w))
        # Bernstein norm bound |V|_inf <= gridmax/(1-9*pi/M).
        # Node evaluation in floating point, not interval arithmetic.
        Mfine=96
        fine=tensor(q,C,w,h,Mfine)
        beta=np.max(np.linalg.norm(fine,axis=(-2,-1)))/(1-9*np.pi/Mfine)
        del fine
        assert beta<1
        V=tensor(q,C,w,h,40)
        negative=tensor(q,C,np.vstack([w[0],np.zeros_like(w[1:])]),h,28)
        V2=tensor(q,C,w,h,48)
        Es=[];ctrl=[];herm=[];refs=[]
        for i,p in enumerate(probes):
            S=actual(V,h,p,13)
            E=op(S-target(h,p))
            Es.append(E)
            herm.append(op(S-S.conj().T))
            if i==0:
                refs.append(op(actual(V2,h,p,15)-S))
                ctrl.append(op(actual(negative,h,p,9)-target(h,p)))
            rows.append([h,i,E,E/h**6,herm[-1]])
        print('RESULT',h,'beta',beta,'tail',beta**14/(1-beta),'wmin',W.min(),
              'maxerr',max(Es),'scaled',max(Es)/h**6,'adjoint',max(herm),'M48diff',refs[0],'nomatch',ctrl[0],flush=True)
        with open(HERE/'probe_errors.csv','w',newline='') as f:
            csv.writer(f).writerows([['h','probe','error','error_over_h6','skew_error']]+rows)
if __name__=='__main__':
    main()

