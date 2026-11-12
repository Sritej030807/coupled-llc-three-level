import numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
N=6000; t=np.linspace(0,1,N,endpoint=False)
d=0.016; tp=0.39; Im=2.0; A=2.9; n=3.6; Vc=175.0; Vr=42.0
half=np.where(t<0.5,1,-1); s=np.mod(t,0.5)
deliver=s<tp; dead=s>=0.5-d
im=np.where(deliver,half*(-Im+2*Im*s/tp),half*Im)
pul=np.where(deliver,A*np.sin(np.pi*s/tp),0.0)
i1=im+half*pul; iLs=-2*i1
# gates (G1 = S1,S3 ; G2 = S2,S4), dead time at end of each half
G1=((t<0.5-d)).astype(float); G2=((t>=0.5)&(t<1-d)).astype(float)
# node voltages from N, swing during first 40% of each dead time
def node(hi,lo):
    v=np.where(t<0.5,hi,lo).astype(float)
    sw=0.4*d
    m1=(t>=0.5-d)&(t<0.5-d+sw); v[m1]=hi+(lo-hi)*(t[m1]-(0.5-d))/sw; v[(t>=0.5-d+sw)&(t<0.5)]=lo
    m2=(t>=1-d)&(t<1-d+sw); v[m2]=lo+(hi-lo)*(t[m2]-(1-d))/sw; v[t>=1-d+sw]=hi
    return v
vAN=node(340,0); vCN=node(0,-340)
q=np.cumsum(i1); q-=0.5*(q.max()+q.min()); q/=np.abs(q).max()
vCr1=170+Vr*q; vCr2=170-Vr*q
vLm=np.where(deliver,half*Vc,half*(Vc-10*(s-tp)/(0.5-d-tp)))
vLm=np.where(dead,np.nan,vLm)
# dead-time flip of vLm: connect linearly
idx=np.where(np.isnan(vLm))[0]
vLm=np.interp(np.arange(N),np.where(~np.isnan(vLm))[0],vLm[~np.isnan(vLm)])
dpos=n*pul
iD11=np.where(t<0.5,dpos,0); iD12=np.where(t>=0.5,dpos,0)
# mode boundaries
z1=t[(t<0.5)&deliver][np.argmax(i1[(t<0.5)&deliver]>0)]
b=[0,z1,tp,0.5-d,0.5,0.5+z1,0.5+tp,1-d,1]
ink='#222222'; sub='#666666'
C=dict(G1='#d6601c',G2='#1f78c8',vA='#222222',vC='#25b5cc',iLs='#2b1b8f',iCr='#d4501a',iLm='#1f6fc0',vCr1='#b0174f',vCr2='#7a1fa2',vLm='#165f9f',iD12='#3cb44b',iD11='#f07f10')
bandc=['#eceff8','#fbf0ea']
rows=[('Gates',[('G1  (S1, S3)','G1'),('G2  (S2, S4)','G2')],(-0.2,1.3),None),
('vAN, vCN (V)',[('vAN','vA'),('vCN','vC')],(-400,400),('340','-340')),
('iLs (A)',[('iLs, + = toward X','iLs'),('(same sign as two-level)','iLs')],(-7.5,7.5),('7.5','-7.5')),
('Tank 1 (A)',[('iCr1','iCr'),('iLm1','iLm')],(-3.7,3.7),('3.7','-3.7')),
('|vCr| (V)',[('vCr1','vCr1'),('vCr2','vCr2')],(126,214),('214','126')),
('vLm (V)',[('vLm1 = vLm2','vLm')],(-213,213),('213','-213')),
('Diodes (A)',[('iD11 = iD22','iD11'),('iD12 = iD21','iD12')],(-1.6,11.2),('11.2','-1.6'))]
fig=plt.figure(figsize=(13.4,8.9),dpi=100,facecolor='white')
L,R,T,B=0.145,0.978,0.955,0.125
H=(T-B)/len(rows)
for k,(name,items,(lo,hi),ticks) in enumerate(rows):
    ax=fig.add_axes([L,T-(k+1)*H+0.006,R-L,H-0.012]); ax.set_xlim(0,1); ax.set_ylim(lo,hi); ax.axis('off')
    for j in range(8): ax.axvspan(b[j],b[j+1],color=bandc[j%2],lw=0,zorder=0)
    for x in b[1:-1]: ax.axvline(x,color='#d8d8de',lw=0.6,zorder=1)
    if ticks: ax.axhline(0 if lo<0<hi else (lo+hi)/2,color='#c9c9c9',lw=0.8,ls=(0,(2,3)),zorder=1)
    y0=ax.get_position().y1
    fig.text(0.012,y0-0.004,name,fontsize=10.5,color=sub,va='top')
    for i,(lab,key) in enumerate(items): fig.text(0.012,y0-0.025-0.02*i,lab,fontsize=10.5,color=C[key],va='top',fontweight='bold' if key=='vA' else 'normal')
    if ticks:
        fig.text(L-0.006,y0-0.004,ticks[0],ha='right',va='top',fontsize=10,color=sub)
        fig.text(L-0.006,ax.get_position().y0+0.004,ticks[1],ha='right',va='bottom',fontsize=10,color=sub)
    if k==0:
        ax.plot(t,G1*0.9+0.05+0*t,color=C['G1'],lw=1.8); ax.plot(t,G2*0.9+0.05-0.0,color=C['G2'],lw=1.8)
        ax.set_ylim(-0.2,1.15)
        for j in range(8): fig.text(L+(R-L)*(b[j]+b[j+1])/2,0.975,str(j+1),ha='center',fontsize=11,color=sub)
    if k==1: ax.plot(t,vAN,color=C['vA'],lw=1.8); ax.plot(t,vCN,color=C['vC'],lw=1.8)
    if k==2: ax.plot(t,iLs,color=C['iLs'],lw=1.8)
    if k==3:
        ax.fill_between(t,i1,im,where=deliver,color='#cfe8c8',alpha=0.8,lw=0,zorder=1)
        ax.plot(t,i1,color=C['iCr'],lw=1.8); ax.plot(t,im,color=C['iLm'],lw=1.8)
    if k==4: ax.plot(t,vCr1,color=C['vCr1'],lw=1.8); ax.plot(t,vCr2,color=C['vCr2'],lw=1.8)
    if k==5: ax.plot(t,vLm,color=C['vLm'],lw=1.8)
    if k==6: ax.plot(t,iD12,color=C['iD12'],lw=1.8); ax.plot(t,iD11,color=C['iD11'],lw=1.8)
fig.add_artist(plt.Line2D([L,L],[B,T],color=ink,lw=1.4))
cap=('Three-level coupled LLC, cells in phase (φ = 0). Shaded bands = modes (numbers on top). Green shading = the gap iCr1 − iLm1 that becomes diode current.\n'
     'Compared with the two-level converter the tanks swap roles: in modes 1–3 C$_{in1}$ feeds tank 1 (C$_{r1}$ charging) and C$_{r2}$ drives tank 2 (discharging), with D11 and D22 conducting.\n'
     'iLs uses the two-level sign (+ = flowing toward X), so it is inverted: the tank currents now return through Ls to N. Tank-2 currents equal tank 1.\n'
     '|vCr| shows magnitudes: C$_{r1}$ holds +170 V and C$_{r2}$ holds −170 V on average.')
fig.text(0.012,0.012,cap,fontsize=10,color='#444444',va='bottom',linespacing=1.55)
fig.savefig('waveforms_modes_three_level.png',dpi=100,facecolor='white')
print(b)
