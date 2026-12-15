"""Data for the paper's line section of the fast tensor, y=(2*pi*s,0,0)."""
from pathlib import Path
import numpy as np
base=Path(__file__).resolve().parent
with np.load(base/'medium.npz') as data:
    q,C,w=(data[k] for k in ('q','C','w'))
h=.02
s=np.linspace(0.,1.,101)
phase=2*np.pi*s[:,None]*q[None,:,0]
a=h*np.sqrt(2*np.polynomial.polynomial.polyval(h,w))
V=h*h*np.eye(3)+np.einsum('sj,j,jab->sab',np.exp(-1j*phase),a,C).real
np.savetxt(base/'profile.csv',np.c_[s,V[:,0,0],V[:,0,2],V[:,2,2]],
           delimiter=',',header='s,A11minus1,A13,A33minus1',comments='',fmt='%.12g')

