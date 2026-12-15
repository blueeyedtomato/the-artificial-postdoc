"""Quick checks on stored variable-Z weights, predictions and error tables.
No calls to the full finite-h evaluator. Use variable.py to generate the data.
"""
import csv
import numpy as np
from variable import (BASE, P, C, Q, I, W0, AMPL, SFIT, angle, residual,
                      series_tensor, gram_norm, op, Z0, fft, harm)
def order_six(w):
    """At h^6, the central correction has six or fewer factors V.
    The noncentral residual has exactly six, hence only leading V and R.
    """
    # A central return through order six has total displacement <=18
    # per coordinate, slow degree <=4. M=20 and S=9 suffice for it.
    import variable as v
    from scipy.fft import fftn, ifftn
    M,S=20,9
    j=v.modes(M)[...,None,:]
    k=v.momenta(v.P,S)
    a=(j*j).sum(-1)[...,None,None]
    a[v.ORIGIN]=1.
    inv=[-v.outer(j,j),-v.outer(j,k)-v.outer(k,j),v.I-v.outer(k,k)]
    b=(2*(j*k).sum(-1))[...,None,None]
    c=((k*k).sum(-1)-1)[:,None,None]
    U=[None]
    F=[None]
    u=[v.I]
    sqrt=[np.sqrt(w[0]/2)]
    # Keep V through power five. Its direct sixth coefficient has
    # no central component. No fitted weight beyond w_3 is used.
    for r in range(1,5):
        sqrt.append(((w[r]/2 if r<4 else 0.)-sum(sqrt[l]*sqrt[r-l] for l in range(1,r)))/(2*sqrt[0]))
    V=[None]+[v.synth(M,j1)+(v.I if i==1 else 0.) for i,j1 in enumerate(sqrt)]
    for n in range(1,7):
        f=v.to_modes(sum(V[l]@u[n-l] for l in range(1,min(n,5)+1)))
        F.append(f)
        if n==6: break
        g=sum(inv[l]@F[n-l] for l in range(min(n,3)))
        if n>=2: g-=b*U[n-1]
        if n>=3: g-=c*U[n-2]
        g[v.ORIGIN]=0.
        U.append(g/a)
        u.append(v.to_samples(U[-1]))
    # The center is represented by the collection of slow Fourier rows.
    s=-F[6][v.ORIGIN].reshape(-1,3)
    # Noncentral coefficient by a six-factor product in fast y.
    # At this order every factor uses its leading symbol. No slow shifts
    # occur since w_0 is constant. All fast output rows fit in M=40.
    M=40
    j=v.modes(M)
    norm2=(j*j).sum(-1)
    norm2[v.ORIGIN]=1.
    R=-v.outer(j,j)/norm2[...,None,None]
    V=v.synth(M,np.sqrt(v.W0[None,:]/2))[...,0,:,:]
    F=fftn(V,axes=v.AX3,norm='forward')
    for n in range(2,7):
        F=fftn(V@ifftn(R@F,axes=v.AX3,norm='forward'),axes=v.AX3,norm='forward')
    F[v.ORIGIN]=0.
    t=F.reshape(-1,3)
    return np.linalg.norm(s,2),np.sqrt(np.linalg.eigvalsh(s.conj().T@s+t.conj().T@t)[-1])
def checks():
    with np.load(BASE/'variable.npz') as data:
        for k,value in dict(p=P,q=Q,C=C,s=angle(SFIT),ampl=AMPL,Z0=Z0).items():
            assert np.array_equal(data[k],value)
        designs={'matched':data['w'],'frozen':data['frozen']}
    for design,w in designs.items():
        assert np.allclose(w[0],W0,rtol=1e-10,atol=1e-14)
        # L1 Fourier bounds for all h <= 1/64 (floating point, no intervals).
        b=abs(fft(w,axis=1,norm='forward'))
        for r in range(4):
            b[r,abs(harm(SFIT))>r]=0.
        h=1/64
        excess=(h**np.arange(1,4)) @ b[1:].sum(axis=1)
        w_min=min(W0-excess)
        w_max=W0+excess
        V_bound=h*h+h*np.sqrt(2)*np.dot(np.sqrt(w_max),np.linalg.norm(C,axis=(1,2)))
        print(design,'all h<=1/64, min weight lower estimate',w_min,
              'max tensor deviation upper estimate',V_bound)
        assert w_min>.0025 and V_bound<.692
        Taylor=residual(series_tensor(w),P,False)
        print(design,'Taylor coefficient norms through five on the incident wave',
              [float(gram_norm(Taylor[n])) for n in range(1,6)])
        if design=='frozen':
            pred=-AMPL*np.sin(angle(SFIT))[:,None,None]*np.diag([0,1,1])
            delta=gram_norm(Taylor[4]-pred)
            print('frozen fourth coefficient, predicted',AMPL/np.sqrt(2),
                  'norm of computed minus predicted',delta)
            assert delta<1.e-10
        else:
            assert max(gram_norm(Taylor[n]) for n in range(1,6))<1.e-10
    central6,full6=order_six(designs['matched'])
    print('matched predicted sixth coefficient, full',full6,'central',central6)
    with open(BASE/'variable.csv') as fp:
        rows=list(csv.DictReader(fp))
    assert len(rows)==10
    endpoints={}
    for design in designs:
        group=[x for x in rows if x['design']==design]
        assert len(group)==5
        err=np.array([[float(x['full']),float(x['central'])] for x in group])
        rates=np.log2(err[:-1]/err[1:])
        print(design,'full and central orders\n',rates)
        e=6 if design=='matched' else 4
        assert max(abs(rates[-1]-e))<.05
        if design=='matched':
            measured=err[-1]/float(group[-1]['h'])**6
            assert np.max(abs(measured/np.array([full6,central6])-1))<.03
        for ind in (0,-1):
            endpoints[design,float(group[ind]['h'])]=err[ind]
    # Compare values of the norms, not the norm of the difference of fields.
    with open(BASE/'variable_refine.log') as fp:
        for row in fp:
            v=row.split()
            if not v or v[0]!='RESULT': continue
            assert v[2:5]==['40','21','13']
            key=v[1],float(v[5])
            rel=abs(np.array([float(v[6]),float(v[9])])/endpoints.pop(key)-1)
            print(key,'relative changes in full and central norms',rel)
            assert max(rel)<.001
    assert not endpoints
if __name__=='__main__':
    checks()
