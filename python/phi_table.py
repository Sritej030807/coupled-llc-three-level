import numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, FancyBboxPatch
ink='#222222'; sub='#5a5a5a'; blue='#2f6fb0'; lblue='#e8f0f8'; coral='#D85A30'; lcoral='#fbeee8'; line='#dddddd'; hdr='#f3f3f1'
rows=[(0,'Our model','Both cells, full margin','Baseline'),
(15,'Sharing-loop limit','Both cells','Negligible (< 0.1 pt)'),
(30,'Moderate trim','Both cells','Very small'),
(45,'Figure example','Both cells, margin shrinking','Small, measurable'),
(60,'','Lagging cell margin reduced','Noticeable drop'),
(90,'','Lagging cell: ZVS at risk','Clear drop'),
(180,'Drive cancels out','No power transferred','Not usable')]
fig=plt.figure(figsize=(16,9),dpi=120,facecolor='white'); ax=fig.add_axes([0,0,1,1]); ax.set_xlim(0,1600); ax.set_ylim(900,0); ax.axis('off')
ax.text(70,75,'Effect of phase shift φ between the two cells',fontsize=30,fontweight='bold',color=ink,va='center')
ax.text(70,122,'Three-level coupled LLC · 680 V in · 48 V, 1 kW out · 90 kHz · lower cell (S3, S4) delayed by φ',fontsize=15,color=sub,va='center')
cols=[('φ',70,90),('Zero-level time\nper half-cycle',160,150),('Fundamental drive\n(4/π)·170 V·cos(φ/2)',320,300),('Vo at 90 kHz\n(approx.)',630,150),('ZVS',790,320),('Expected\nefficiency effect',1120,220),('Use',1350,190)]
y0=165; hh=78; rh=74
ax.add_patch(Rectangle((60,y0),1480,hh,color=hdr,lw=0))
for name,x,w in cols: ax.text(x+10,y0+hh/2,name,fontsize=13.5,fontweight='bold',color=ink,va='center',linespacing=1.3)
for i,(phi,use,zvs,eff) in enumerate(rows):
    y=y0+hh+i*rh; c=np.cos(np.radians(phi/2)); vo=46.3*c
    fill = lblue if phi==0 else (lcoral if phi==45 else None)
    if fill: ax.add_patch(Rectangle((60,y),1480,rh,color=fill,lw=0))
    ax.plot([60,1540],[y+rh,y+rh],color=line,lw=1)
    cy=y+rh/2
    ax.text(80,cy,f'{phi}°',fontsize=19,fontweight='bold',color=blue if phi==0 else ink,va='center')
    ax.text(170,cy,f'{phi/360*100:.1f} % of T' if phi else 'none',fontsize=15,color=ink,va='center')
    bx=330; bw=170
    ax.add_patch(Rectangle((bx,cy-11),bw,22,color='#ececec',lw=0))
    ax.add_patch(Rectangle((bx,cy-11),bw*c,22,color=blue if c>0.9 else (coral if c<0.75 else '#7aa3cc'),lw=0))
    ax.text(bx+bw+14,cy,f'{c*100:.0f} %',fontsize=15,color=ink,va='center')
    ax.text(640,cy,f'≈ {vo:.1f} V' if phi<180 else '0 V',fontsize=15,color=ink,va='center')
    ax.text(800,cy,zvs,fontsize=14,color=coral if 'risk' in zvs or 'No power' in zvs else ink,va='center')
    ax.text(1130,cy,eff,fontsize=14,color=coral if phi>=60 else ink,va='center',fontweight='bold' if phi==0 else 'normal')
    ax.text(1360,cy,use,fontsize=13,color=sub,va='center',wrap=True)
yb=y0+hh+len(rows)*rh+30
ax.add_patch(FancyBboxPatch((60,yb),1480,95,boxstyle='round,pad=0,rounding_size=10',fc='#fafafa',ec=line,lw=1))
notes=['Why efficiency falls as φ grows: in the 0 V intervals (S1+S4 or S2+S3) tank current still circulates through the switches but no energy comes from the input,',
'and the lagging cell switches at a lower current, so its ZVS margin shrinks. Small φ is a fine-tuning control (current sharing, output trim), not an operating mode.',
'Vo column scales the simulated 46.3 V at φ = 0 by cos(φ/2). Efficiency column is expected behaviour from circuit analysis, not simulated.']
for k,s in enumerate(notes): ax.text(80,yb+24+k*26,s,fontsize=12.5,color=sub if k<2 else '#888888',va='center',style='italic' if k==2 else 'normal')
fig.savefig('phi_effect_table_slide.png',dpi=120,facecolor='white')
