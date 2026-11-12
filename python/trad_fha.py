import numpy as np
from scipy.optimize import brentq
n=3.6; fs=90e3; w=2*np.pi*fs; Vin=340
Vs=(4/np.pi)*(Vin/2)              # fundamental of half-bridge square wave
Lr=17.6e-6; Cr=178e-9; Lm=270e-6  # traditional: each phase own Lr = 2*Ls (same fr=90 kHz)
tanks=[(Lr,Cr,Lm),(Lr,1.05*Cr,1.05*Lm)]
def Io_of(tank,Vo):
    Lr,Cr,Lm=tank
    Zs=1j*w*Lr+1/(1j*w*Cr); Vp0=(4/np.pi)*n*Vo
    def f(th):
        Vp=Vp0*np.exp(1j*th); i=(Vs-Vp)/Zs; il=i-Vp/(1j*w*Lm)
        return np.imag(il*np.conj(Vp))
    ths=np.linspace(-np.pi/2+1e-6,np.pi/2-1e-6,2001); vals=[f(t) for t in ths]
    best=None
    for a,b,fa,fb in zip(ths[:-1],ths[1:],vals[:-1],vals[1:]):
        if fa*fb<0:
            th=brentq(f,a,b); Vp=Vp0*np.exp(1j*th); i=(Vs-Vp)/Zs; il=i-Vp/(1j*w*Lm)
            P=np.real(Vp*np.conj(il))/2
            if P>=0: best=(2/np.pi)*n*abs(il)
    return 0.0 if best is None else best
for pct in (10,20,50,100):
    Ro=48**2/(10*pct)
    g=lambda Vo: Io_of(tanks[0],Vo)+Io_of(tanks[1],Vo)-Vo/Ro
    Vo=brentq(g,30,60); I1=Io_of(tanks[0],Vo); I2=Io_of(tanks[1],Vo)
    print(f"{pct:3d}%  Vo={Vo:.2f}  Io1={I1:.2f}  Io2={I2:.2f}  sigma={100*abs(I1-I2)/(I1+I2):.1f}%")
