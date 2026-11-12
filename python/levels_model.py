import numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
t=np.linspace(0,2,4001)[:-1]; ph=0.0
sq=lambda x: (np.mod(x,1)<0.5).astype(float)
s1=sq(t); s3=sq(t-ph)
vM=340*s1; d2=vM-170
vA=340*s1; vC=-340*(1-s3); d3=(vA+vC)/2
ink='#222222'; gray='#7a7a7a'; blue='#2f6fb0'; coral='#D85A30'; grid='#e3e3e3'; sub='#555555'
rows=[('Two-level  (V$_{in}$ = 340 V)',None,0.5),
 ('S1 gate','S2 = inverse',1),('Switch node v$_M$','from V$_{in-}$: 0 / 340 V',1.2),('Tank drive','v$_M$ − 170: two levels',1.4),
 ('Three-level  (V$_{in}$ = 680 V, cells in phase, as in our model)',None,0.5),
 ('S1 and S3 gates','in phase; S2, S4 = inverse',1.1),('Node A from N','v$_{AN}$: 0 / +340 V',1.2),('Node C from N','v$_{CN}$: 0 / −340 V',1.2),
 ('Tank drive','(v$_{AN}$ + v$_{CN}$)/2: ±170 V',1.6)]
fig,axs=plt.subplots(len(rows),1,figsize=(11,12.5),gridspec_kw=dict(height_ratios=[r[2] for r in rows],hspace=0.45),facecolor='white')
fig.subplots_adjust(left=0.27,right=0.90,top=0.97,bottom=0.045)
def base(ax,levels):
    ax.set_xlim(0,2); ax.set_yticks(levels); ax.set_yticklabels([f'{l:+d} V' if l else '0 V' for l in levels],fontsize=10,color=sub)
    ax.yaxis.tick_right(); ax.tick_params(axis='y',length=0); ax.set_xticks([])
    for s in ax.spines.values(): s.set_visible(False)
    for l in levels: ax.axhline(l,color=grid,lw=0.8,zorder=0)
for ax,(name,subt,_) in zip(axs,rows):
    p=ax.get_position()
    if subt is None:
        ax.axis('off'); fig.text(0.02,p.y0+p.height*0.2,name,fontsize=15,fontweight='bold',color=blue if 'Three' in name else ink); continue
    fig.text(0.02,p.y1-0.002,name,fontsize=13,fontweight='bold',color=ink,va='top')
    fig.text(0.02,p.y1-0.024,subt,fontsize=11.5,color=sub,va='top')
a=axs[1]; a.plot(t,s1,color=ink,lw=1.6); a.set_ylim(-0.2,1.3); a.set_yticks([]); [s.set_visible(False) for s in a.spines.values()]; a.set_xticks([]); a.set_xlim(0,2)
a=axs[2]; base(a,[0,340]); a.plot(t,vM,color=ink,lw=1.8); a.set_ylim(-40,390)
a=axs[3]; base(a,[-170,0,170]); a.plot(t,d2,color=ink,lw=2); a.set_ylim(-215,215)
a=axs[5]; a.plot(t,s1+1.4,color=blue,lw=1.6); a.plot(t,s3,color=blue,lw=1.6,ls=(0,(4,2)))
a.set_ylim(-0.2,2.7); a.set_yticks([]); a.set_xticks([]); a.set_xlim(0,2); [s.set_visible(False) for s in a.spines.values()]
a.text(2.01,1.9,'S1',fontsize=10,color=blue,va='center'); a.text(2.01,0.5,'S3',fontsize=10,color=blue,va='center')
a=axs[6]; base(a,[0,340]); a.plot(t,vA,color=blue,lw=1.8); a.set_ylim(-40,390)
a=axs[7]; base(a,[-340,0]); a.plot(t,vC,color=blue,lw=1.8); a.set_ylim(-390,40)
a=axs[8]; base(a,[-170,0,170]); a.set_ylim(-250,250)
a.plot(t,d3,color=blue,lw=2.2)
labs=[(0.25,'S1+S3 on'),(0.75,'S2+S4 on'),(1.25,'S1+S3 on'),(1.75,'S2+S4 on')]
for x,s in labs:
    y=170 if s.startswith('S1') else -170
    if y==0: a.text(x,-60,s,ha='center',va='top',fontsize=8.5,color=coral)
    else: a.text(x,y+(28 if y>0 else -28),s,ha='center',va='bottom' if y>0 else 'top',fontsize=10,color=sub)
fig.text(0.5,0.004,'Same ±170 V tank drive in both, so the tanks are unchanged. Each switch blocks 340 V in both, but the three-level converter takes twice the input.\nA 0 V drive level (S1+S4 or S2+S3) becomes available if the lower cell is phase-shifted; our model does not use it.',
         ha='center',fontsize=10.5,color=sub)
fig.savefig('two_vs_three_level_voltage_levels_model.png',dpi=150,facecolor='white')
