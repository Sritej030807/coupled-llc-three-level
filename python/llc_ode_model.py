import numpy as np, sys
from scipy.integrate import solve_ivp
Vin=340; Ls=8.8e-6; Cr=178e-9; Lm=270e-6; n=18/5; Ro=48**2/1000
Llk=0.3e-6; Cp=100e-12; Rp=20e3; Ron=0.01; Vf=0.0; Coss=200e-12; td=300e-9
Co=100e-6; Resr=0.02
def run(fs, b=1.0, c=1.0, T=3e-3, Rload=Ro):
    Cr1,Cr2=Cr,b*Cr; Lm1,Lm2=Lm,c*Lm
    # state: iLs-free? use i1,i2,im1,im2,vc1,vc2,vp1,vp2,vo,vmid
    def f(t,x,mode):
        i1,i2,im1,im2,vc1,vc2,vp1,vp2,vo,vm=x
        iLs=i1+i2
        if mode==1: vmid=Vin; dvm=0
        elif mode==2: vmid=0; dvm=0
        else:
            vmid=min(max(vm,0),Vin); dvm=-iLs/(2*Coss)
            if (vm>=Vin and dvm>0) or (vm<=0 and dvm<0): dvm=0
        a1=-Vin-vc1-vp1-Resr*i1; a2=-vc2-vp2-Resr*i2
        vX=(vmid/Ls-(a1+a2)/Llk)/(2/Llk+1/Ls)
        d1=(vX+a1)/Llk; d2=(vX+a2)/Llk
        is1=max(0,(abs(vp1)/n-vo-Vf)/Ron); is2=max(0,(abs(vp2)/n-vo-Vf)/Ron)
        dvp1=((i1-im1)-vp1/Rp-np.sign(vp1)*is1/n)/Cp
        dvp2=((i2-im2)-vp2/Rp-np.sign(vp2)*is2/n)/Cp
        dvo=(is1+is2-vo/Rload)/Co
        return [d1,d2,vp1/Lm1,vp2/Lm2,i1/Cr1,i2/Cr2,dvp1,dvp2,dvo,dvm]
    x=np.array([0,0,0,0,-Vin/2,Vin/2,0,0,48.0,0.0]); Ts=1/fs; t=0
    out=[]
    while t<T:
        segs=[(td,3),(Ts/2-td,1),(td,3),(Ts/2-td,2)]
        for dur,m in segs:
            if m==3: x[9]= x[9]
            s=solve_ivp(f,(t,t+dur),x,args=(m,),method='LSODA',rtol=1e-6,atol=1e-9,max_step=dur/20)
            if m==1: s.y[9,:]=Vin
            if m==2: s.y[9,:]=0
            out.append(np.vstack([s.t,s.y])); x=s.y[:,-1].copy(); t+=dur
    return np.hstack(out)
if __name__=="__main__":
    for fs in map(float,sys.argv[1:]):
        Y=run(fs); t=Y[0]; m=t>t[-1]-0.5e-3
        vo=Y[9][m].mean(); iLs=(Y[1]+Y[2])[m]
        print(f"fs={fs/1e3:.1f}k Vo={vo:.2f} iLs_pk={abs(iLs).max():.1f} i1_pk={abs(Y[1][m]).max():.1f}",flush=True)
