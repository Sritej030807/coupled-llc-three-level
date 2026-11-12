import numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyBboxPatch, Arc
ink='#222222'; sub='#5a5a5a'; blue='#2f6fb0'; coral='#D85A30'; grid='#e6e6e6'; box='#f6f6f4'
Ls=8.8e-6; Lr=2*Ls; Cr=178e-9; fr=1/(2*np.pi*np.sqrt(Lr*Cr)); Xr=2*np.pi*fr*Lr
fig=plt.figure(figsize=(16,9),dpi=120,facecolor='white')
fig.text(0.045,0.925,'Why the tank resonates at 90 kHz',fontsize=30,fontweight='bold',color=ink)
fig.text(0.045,0.875,'Each tank sees the shared inductor twice (L$_r$ = 2L$_s$) in series with its resonant capacitor C$_r$',fontsize=15,color=sub)
# ---- left: formulas
L=fig.add_axes([0.04,0.06,0.46,0.78]); L.set_xlim(0,1); L.set_ylim(0,1); L.axis('off')
def card(y,h,title,col=ink):
    L.add_patch(FancyBboxPatch((0.01,y),0.98,h,boxstyle='round,pad=0,rounding_size=0.02',fc=box,ec='#e2e2e2',lw=1))
    L.text(0.04,y+h-0.04,title,fontsize=15,fontweight='bold',color=col,va='top')
card(0.73,0.27,'1. Reactances of the two series parts')
L.text(0.04,0.86,r'$X_L = \omega L_r = 2\pi f \cdot 2L_s$',fontsize=18,color=ink,va='center'); L.text(0.62,0.86,'rises with f',fontsize=13,color=sub,va='center')
L.text(0.04,0.775,r'$X_C = 1/(\omega C_r) = 1/(2\pi f\, C_r)$',fontsize=18,color=ink,va='center'); L.text(0.62,0.775,'falls with f',fontsize=13,color=sub,va='center')
card(0.41,0.29,'2. They cancel when equal',blue)
L.text(0.04,0.585,r'$\omega L_r = 1/(\omega C_r) \;\Rightarrow\; \omega_r = 1/\sqrt{L_r C_r}$',fontsize=18,color=ink,va='center')
L.text(0.04,0.47,r'$f_r = \dfrac{1}{2\pi\sqrt{2L_s\,C_r}} = \dfrac{1}{2\pi\sqrt{17.6\,\mu\mathrm{H} \times 178\,\mathrm{nF}}} \approx 90\ \mathrm{kHz}$',fontsize=17,color=blue,va='center')
card(0.0,0.38,'3. Why they cancel')
for i,(t,c) in enumerate([('Inductor voltage leads the current by 90°; capacitor voltage lags it by 90°.',ink),
 ('So the two voltages always point in opposite directions.',ink),
 (f'At f$_r$ they are also equal in size: X$_L$ = X$_C$ ≈ {Xr:.1f} Ω.',ink),
 (f'At 4.8 A peak, each is about ±{4.8*Xr:.0f} V, and together they sum to zero.',ink),
 ('So the full ±170 V drive reaches the transformer: gain = 1 at every load.',coral)]):
    L.text(0.04,0.27-i*0.055,t,fontsize=13,color=c,va='center',fontweight='bold' if c==coral else 'normal')
# ---- right top: circuit
C=fig.add_axes([0.53,0.50,0.44,0.34]); C.set_xlim(-1,10); C.set_ylim(0,5); C.axis('off'); C.set_aspect('equal')
lw=2
C.add_patch(Circle((1,2.5),0.45,fill=False,ec=ink,lw=lw)); C.text(1,2.5,'~',ha='center',va='center',fontsize=20,color=ink)
C.text(0.35,2.5,'±170 V\ndrive',ha='right',va='center',fontsize=12,color=sub)
C.plot([1,1],[2.95,4],color=ink,lw=lw); C.plot([1,2.3],[4,4],color=ink,lw=lw)
for k in range(4): C.add_patch(Arc((2.55+0.5*k,4),0.5,0.6,theta1=0,theta2=180,color=blue,lw=lw+0.5))
C.text(3.3,4.55,'L$_r$ = 2L$_s$',ha='center',fontsize=14,color=blue)
C.plot([4.3,5.3],[4,4],color=ink,lw=lw); C.plot([5.3,5.3],[3.55,4.45],color=coral,lw=lw+1); C.plot([5.6,5.6],[3.55,4.45],color=coral,lw=lw+1)
C.text(5.45,4.65,'C$_r$',ha='center',fontsize=14,color=coral)
C.plot([5.6,7.2],[4,4],color=ink,lw=lw); C.plot([7.2,7.2],[4,3.6],color=ink,lw=lw)
for k in range(4): C.add_patch(Arc((7.2,3.35-0.5*k),0.6,0.5,theta1=-90,theta2=90,color=ink,lw=lw))
C.plot([7.2,7.2],[1.6,1.0],color=ink,lw=lw); C.plot([1,7.2],[1.0,1.0],color=ink,lw=lw); C.plot([1,1],[1.0,2.05],color=ink,lw=lw)
C.text(7.7,2.6,'L$_m$ + transformer\n(clamped at n·V$_o$)',fontsize=12,color=sub,va='center')
C.text(3.7,0.45,'v$_L$ + v$_C$ = 0 at f$_r$',ha='center',fontsize=14,color=ink,fontweight='bold')
# ---- right bottom: reactance plot
P=fig.add_axes([0.58,0.09,0.38,0.36])
f=np.linspace(40e3,160e3,600); XL=2*np.pi*f*Lr; XC=1/(2*np.pi*f*Cr)
P.plot(f/1e3,XL,color=blue,lw=2.4,label='X$_L$ = ωL$_r$'); P.plot(f/1e3,XC,color=coral,lw=2.4,label='X$_C$ = 1/ωC$_r$')
P.plot(f/1e3,np.abs(XL-XC),color=ink,lw=1.6,ls='--',label='|X$_L$ − X$_C$| (net)')
P.axvline(fr/1e3,color='#999999',lw=1,ls=':'); P.plot(fr/1e3,Xr,'o',color=ink,ms=7)
P.annotate(f'f$_r$ ≈ {fr/1e3:.0f} kHz\nX$_L$ = X$_C$ ≈ {Xr:.1f} Ω',xy=(fr/1e3,Xr),xytext=(fr/1e3+6,20.5),fontsize=12,color=ink,arrowprops=dict(arrowstyle='-',color='#888888',lw=0.8))
P.text(50,1.2,'capacitive',fontsize=11.5,color=coral); P.text(128,1.2,'inductive',fontsize=11.5,color=blue)
P.set_xlim(40,160); P.set_ylim(0,25); P.set_xlabel('Frequency (kHz)',fontsize=12,color=sub); P.set_ylabel('Reactance (Ω)',fontsize=12,color=sub)
for s in ['top','right']: P.spines[s].set_visible(False)
for s in ['left','bottom']: P.spines[s].set_color('#bbbbbb')
P.tick_params(colors=sub,labelsize=11); P.grid(color=grid,lw=0.8)
P.legend(frameon=False,fontsize=11.5,loc='upper center',ncol=3,bbox_to_anchor=(0.5,1.14))
fig.savefig('resonance_formula_slide.png',dpi=120,facecolor='white')
print(fr, Xr)
