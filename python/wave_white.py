import numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
N=2000; t=np.linspace(0,1,N+1); tp=0.8; Im=1.9; A=4.2; n=3.6; Vc=174.6
h=np.where(t<0.5,1,-1); u=(t%0.5)/0.5; u[-1]=1.0; on=u<tp
im=np.where(on,h*(-Im+2*Im*u/tp),h*Im)
pulse=np.where(on,A*np.sin(np.pi*u/tp),0)
ir=im+h*pulse
vM=np.where(t<0.5,340,0); drv=np.where(t<0.5,170,-170)
vp=np.where(on,h*Vc,h*(Vc-35*(u-tp)/(1-tp)))
d12=np.where(t<0.5,n*pulse,0); d11=np.where(t>=0.5,n*pulse,0)
itot=2*n*pulse; avg=itot.mean()
q=np.cumsum(itot-avg); q-=q.mean(); vo=48+0.9*q/np.abs(q).max()
ink='#222222'; blue='#378ADD'; coral='#D85A30'; gray='#888780'; grid='#d9d9d9'; sub='#555555'
rows=[('1. Switch node vM',['square, 0 / 340 V']),('2. Tank drive',['Cr removes the DC:','±170 V square']),
('3. Tank current',['i2 solid, im2 dashed','near-sine, ≈ ±4.8 A']),('4. Winding voltage',['primary ±175 V clamped','secondary half ±48.5 V']),
('5. Diode currents',['D12 blue, D11 coral','half-sines ≈ 15 A peak']),('6. Into Co and load',['both transformers add','average ≈ 20.8 A']),
('7. Output voltage',['48 V DC','ripple exaggerated'])]
hr=[0.8,1,1.4,1.2,1.2,1.3,0.9]
fig,axs=plt.subplots(7,1,figsize=(11,10.5),gridspec_kw=dict(height_ratios=hr,hspace=0.35),facecolor='white')
fig.subplots_adjust(left=0.29,right=0.98,top=0.94,bottom=0.02)
def base(ax,zero=False):
    ax.set_xlim(0,1); ax.axis('off')
    for x in (0.4,0.9): ax.axvline(x,color=grid,lw=0.8,ls=(0,(3,4)))
    ax.axvline(0.5,color='#aaaaaa',lw=0.8,ls=(0,(3,4)))
    if zero: ax.axhline(0,color=grid,lw=0.8)
a=axs[0]; base(a); a.plot(t,vM,color=ink,lw=1.8); a.set_ylim(-30,370)
a=axs[1]; base(a,True); a.plot(t,drv,color=ink,lw=1.8); a.set_ylim(-210,210)
a=axs[2]; base(a,True); a.plot(t,ir,color=blue,lw=1.8); a.plot(t,im,color=gray,lw=1.6,ls=(0,(4,3))); a.set_ylim(-5.8,5.8)
a=axs[3]; base(a,True); a.plot(t,vp,color=ink,lw=1.8); a.set_ylim(-215,215)
a.text(0.06,Vc+12,'+n(Vo + Vf)',fontsize=11,color=ink,va='bottom'); a.text(0.56,-Vc-12,'−n(Vo + Vf)',fontsize=11,color=ink,va='top')
a=axs[4]; base(a); a.plot(t,d12,color=blue,lw=1.8); a.plot(t,d11,color=coral,lw=1.8); a.set_ylim(-1,17.5)
a=axs[5]; base(a); a.plot(t,itot,color=ink,lw=1.8); a.axhline(avg,color=coral,lw=1.3,ls=(0,(5,4))); a.set_ylim(-1,33)
a.text(0.995,avg+1.2,'Io ≈ 20.8 A',ha='right',va='bottom',fontsize=11,color=ink)
a=axs[6]; base(a); a.plot(t,vo,color=ink,lw=1.8); a.set_ylim(46.6,49.4)
for ax,(name,subs) in zip(axs,rows):
    y0=ax.get_position().y1
    fig.text(0.02,y0-0.005,name,fontsize=14,fontweight='bold',color=ink,va='top')
    for i,s in enumerate(subs): fig.text(0.02,y0-0.033-0.026*i,s,fontsize=12,color=sub,va='top')
for x,s in [(0.2,'S1 on: power delivery'),(0.45,'Lm only'),(0.7,'S2 on: power delivery'),(0.95,'Lm only')]:
    p=axs[0].get_position(); fig.text(p.x0+x*p.width,0.975,s,ha='center',va='top',fontsize=12,color=sub)
fig.savefig('llc_2level_primary_to_secondary_white.png',dpi=150,facecolor='white')
