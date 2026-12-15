"""Order-five test with a slow, periodic gauge. Python + NumPy, SciPy, n5.py.

Work on an independent slow angle s=x_1 and fast angles y=x/h.
The incident wave exp(i p.x) multiplies every amplitude. A Fourier row
(j,m) therefore has physical momentum p + j/h + m*e_1. The fast index
j ranges over Z^3. The central block keeps all m and sets only j=0.
All three input polarizations are propagated simultaneously.

The frozen control drops slow derivatives only while designing the
weights. At finite h both designs are always evaluated using the same
variable-coefficient solver, complete target, and full shifted momenta.
"""
from pathlib import Path
from itertools import combinations_with_replacement as cwr
import csv
import numpy as np
from scipy.fft import fftn, ifftn, fft, ifft
from n5 import jets, modes, skew, op, outer, I

BASE = Path(__file__).resolve().parent
with np.load(BASE/'medium.npz') as ref:
    Q, C, W0 = ref['q'], ref['C'], ref['w'][0]
J, DEG = jets(Q,C)
# This off-axis probe is not used in the fit.
P = np.array([2.,1.,-3.])/np.sqrt(14)
Z0 = np.array([.3,.15,-.2])
AMPL = .25
SFIT = 9
MFIT = 16
AX = (0,1,2,3)  # fast three axes, then the slow axis
AX3 = (0,1,2)
ORIGIN = (0,0,0)
WORKERS = 2

def harm(S):
    return np.rint(np.fft.fftfreq(S)*S)

def to_modes(F):
    return fftn(F,axes=AX,norm='forward',workers=WORKERS)

def to_samples(F):
    return ifftn(F,axes=AX,norm='forward',workers=WORKERS)

def angle(S):
    return 2*np.pi*np.arange(S)/S

def target(S,p,frozen=False):
    """F1 and F0 on a plane wave; return matrices at the slow nodes."""
    s = angle(S)
    A = skew(I[0])
    Zx = skew(Z0) + AMPL*np.cos(s)[:,None,None]*A
    F1 = 1j*(skew(p)@Zx-Zx@skew(p))
    if not frozen:
        F1 -= AMPL*np.sin(s)[:,None,None]*(A@A)
    return F1,-Zx@Zx

def synth(M,b):
    """b has shape (slow nodes, carrier pairs). Return real samples."""
    S = b.shape[0]
    A = np.zeros((M,M,M,S,3,3),complex)
    A[tuple((-Q).T)] = b.T[:,:,None,None]*C[:,None]
    A[tuple(Q.T)] = b.T[:,:,None,None]*C[:,None].conj()
    return ifftn(A,axes=AX3,norm='forward',workers=WORKERS).real.copy()

def momenta(p,S,frozen=False):
    return p + (0 if frozen else 1)*harm(S)[:,None]*I[0]

def series_tensor(w):
    # w[r,s,j] for r=0..3. Order five of V itself has only fast
    # nonzero rows and cannot enter a central return through order five.
    b = [np.sqrt(w[0]/2)]
    for r in (1,2,3):
        b.append((w[r]/2-sum(b[a]*b[r-a] for a in range(1,r)))/(2*b[0]))
    return [None]+[synth(MFIT,v)+(I if r==1 else 0.) for r,v in enumerate(b)]

def residual(V,p,frozen):
    """Taylor recurrence in the fast and slow Fourier indices."""
    M,S = MFIT,SFIT
    j = modes(M)[...,None,:]
    k = momenta(p,S,frozen)
    a = (j*j).sum(-1)[...,None,None]
    a[ORIGIN] = 1
    b = (2*(j*k).sum(-1))[...,None,None]
    c = ((k*k).sum(-1)-1)[:,None,None]
    numer = [-outer(j,j),-outer(j,k)-outer(k,j),I-outer(k,k)]
    F = [None]
    U = [None]
    samples = [I]
    eff = {}
    for n in range(1,6):
        f = to_modes(sum(V[l]@samples[n-l] for l in range(1,min(n,4)+1)))
        F.append(f)
        eff[n] = -ifft(f[ORIGIN],axis=0,norm='forward')
        if n==5: break
        u = sum(numer[l]@F[n-l] for l in range(min(n,3)))
        if n>=2: u -= b*U[n-1]
        if n>=3: u -= c*U[n-2]
        u[ORIGIN] = 0
        U.append(u/a)
        samples.append(to_samples(U[-1]))
    eff[4] -= target(S,p,frozen)[0]
    return eff

def fit(frozen):
    print('Fitting',('frozen' if frozen else 'matched'),flush=True)
    w = np.zeros((4,SFIT,len(Q)))
    w[0] = W0
    for r in (1,2,3):
        V = series_tensor(w)
        def at(p):
            return residual(V,p,frozen)
        origin = at(np.zeros(3))
        if r<3:
            plus,minus = [at(p) for p in I],[at(-p) for p in I]
        rhs = []
        for d in range(4-r):
            n = 2+r+d
            for ix in cwr(range(3),d):
                if d==0: v=origin[n]
                if d==1:
                    i = ix[0]
                    v = (plus[i][n]-minus[i][n])/2
                if d==2:
                    i,j = ix
                    if i==j:
                        v = (plus[i][n]+minus[i][n])/2-origin[n]
                    else:
                        v = at(I[i]+I[j])[n]-plus[i][n]-plus[j][n]+origin[n]
                a = v.imag if d%2 else v.real
                rhs.extend(-a[:,i,j] for i,j in cwr(range(3),2) if d%2==0 or i!=j)
        rhs = np.asarray(rhs)
        Jsub = J[DEG<=3-r]
        w[r] = np.linalg.lstsq(Jsub*W0,rhs,rcond=None)[0].T*W0
        leak = np.max(abs(fft(w[r],axis=0,norm='forward')[abs(harm(SFIT))>r]))
        err = np.max(abs(Jsub@w[r].T-rhs))
        print('r',r,'rows',len(rhs),'linear residual',err,'harmonic leak',leak,
              'peak relative magnitude',np.max(abs(w[r]/W0)),flush=True)
        assert err<1e-10 and leak<1e-10
    V = series_tensor(w)
    v = residual(V,P,frozen)
    print('probe Taylor residual by order', [np.max(op(v[n])) for n in range(1,6)],flush=True)
    assert max(np.max(op(v[n])) for n in range(1,6))<1e-9
    if frozen:
        v = residual(V,P,False)
        print('frozen fit, true probe Taylor residual by order',
              [np.max(op(v[n])) for n in range(1,6)],flush=True)
        assert np.max(op(v[4]))>.1
    return w

def prepare():
    w = fit(False)
    f = fit(True)
    np.savez(BASE/'variable.npz',q=Q,C=C,w=w,frozen=f,s=angle(SFIT),p=P,Z0=Z0,ampl=AMPL)

def tensor(h,w,M,S):
    # Interpolate the low-degree weight polynomials, then take the
    # positive square roots themselves. No Taylor truncation here.
    Wseries = fft(w,axis=1,norm='forward')
    for r in range(4):
        Wseries[r,abs(harm(SFIT))>r] = 0.
    Wm = np.polynomial.polynomial.polyval(h,Wseries)
    margin = np.min(Wm[0].real-np.sum(abs(Wm[1:]),axis=0))
    assert margin > 0
    W = np.exp(1j*np.outer(angle(S),harm(SFIT))) @ Wm
    assert np.max(abs(W.imag))<1.e-12
    V = synth(M,h*np.sqrt(W.real/2))
    V += h*h*I
    return V,margin

def gram_norm(U):
    """Norm of three columns into all L2 rows, normalized cell measure."""
    F = U.reshape(-1,3)
    gram = (F.conj().T @ F)/(F.shape[0]/3)
    return np.sqrt(np.linalg.eigvalsh(gram)[-1])

def evaluate(w,h,M,S,K):
    """Unexpanded finite-h multiplication and shifted Maxwell inverse.

    G_a=V(RV)^(a-1) acting on all three incident columns. R vanishes
    only for j=0. On the retained slow modes the cutoff is identically 1.
    For the finite parametrix, after five corrections all noncentral
    rows telescope to -G_6 off the central block. We keep that residual
    as well as the central return. Separately accumulate the Schur
    correction with returns of lengths <= K.
    """
    assert M>max(36,3*K) and 2/h>2*S and round(1/h)==1/h
    k = momenta(P,S)
    assert h*np.max(np.linalg.norm(k,axis=1))<=.25
    V,margin = tensor(h,w,M,S)
    beta = np.max(np.linalg.norm(V,axis=(-2,-1)))
    assert beta<1
    j = modes(M)[...,None,:]
    a = j+h*k
    den = (a*a).sum(axis=-1)-h*h
    den[ORIGIN] = 1
    R = (h*h*I-outer(a,a))/den[...,None,None]
    R[ORIGIN] = 0
    del a,den
    F1,F0 = target(S,P,False)
    center = -h*h*I - h**4*F1 - h**8*F0
    G = V
    for ell in range(1,K+1):
        F = to_modes(G)
        if ell==6:
            # Subtract all G_6 (all fast AND slow output modes) from
            # the central residual through five. Parseval by sampling.
            full = gram_norm(center-G)
        if ell>=2:
            center -= ifft(F[ORIGIN],axis=0,norm='forward')
        if ell==K: break
        G = V @ to_samples(R@F)
        del F
    return full,gram_norm(center),margin,beta

def refine():
    # Additional slow collocation nodes test sensitivity to the infinite
    # Fourier tails of the square roots. All fast outputs of the finite
    # parametrix already fit on M=40. K=13 is for the separate central test.
    global WORKERS
    WORKERS=1
    with np.load(BASE/'variable.npz') as data:
        designs = {'matched':data['w'],'frozen':data['frozen']}
    M,S,K = 40,21,13
    for scale in (64,1024):
        for label,w in designs.items():
            h=1/scale
            full,central,margin,beta=evaluate(w,h,M,S,K)
            exponent=6 if label=='matched' else 4
            print('RESULT',label,M,S,K,h,full,np.nan,full/h**exponent,
                  central,np.nan,central/h**exponent,margin,beta,flush=True)

def main():
    prepare()
    with np.load(BASE/'variable.npz') as data:
        designs = {'matched':data['w'],'frozen':data['frozen']}
    rows = []
    for M,S,K in [(40,13,13)]:
        for label,w in designs.items():
            previous = None
            for scale in (64,128,256,512,1024):
                h = 1/scale
                full,central,margin,beta = evaluate(w,h,M,S,K)
                a,b = (np.log2(previous/np.array([full,central])) if previous is not None else (np.nan,np.nan))
                previous = np.array([full,central])
                exponent=6 if label=='matched' else 4
                row = [label,M,S,K,h,full,a,full/h**exponent,central,b,central/h**exponent,margin,beta]
                print('RESULT',*row,flush=True)
                rows.append(row)
                with open(BASE/'variable.csv','w',newline='') as file:
                    writer = csv.writer(file)
                    writer.writerow(['design','M','S','K','h','full','order_full','scaled_full','central',
                                     'order_central','scaled_central','weight_lb','node_bound'])
                    writer.writerows(rows)
            assert max(abs(a-exponent),abs(b-exponent))<.25

if __name__=='__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--refine',action='store_true',
                        help='Recheck both endpoints with more slow modes using variable.npz.')
    if parser.parse_args().refine: refine()
    else: main()
