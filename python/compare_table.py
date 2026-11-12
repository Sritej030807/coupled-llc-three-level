import matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, FancyBboxPatch
ink='#222222'; sub='#5a5a5a'; blue='#2f6fb0'; lblue='#e6eff8'; coral='#c8502a'; lcoral='#fbede7'; line='#e0e0e0'; hdr='#f3f3f1'; mute='#8a8a8a'
# (group, item, 2L, 3L, better: 'L3' | 'L2' | None)
R=[('Structure','Input voltage','340 V','680 V (split by C$_{in1}$, C$_{in2}$)',None),
('','Switches / gate drivers','2 / 2  (one half-bridge)','4 / 4  (two stacked half-bridges)','L2'),
('','Tanks, transformers, rectifier, 90 kHz','Paper values','Unchanged',None),
('','Tank drive','±170 V','±170 V  (0 V level possible with φ)',None),
('Stress','Voltage each switch blocks','340 V  (= V$_{in}$)','340 V  (= V$_{in}$/2)','L3'),
('','Highest bus with 650 V MOSFETs','below 650 V','up to 1300 V','L3'),
('','Current through each switch','both tanks, ≈ 9 A peak','one tank, ≈ 4.8 A peak','L3'),
('Losses','Switch conduction loss, full load','4.2 W','2.1 W','L3'),
('','Total loss, full load','18.2 W','16.1 W','L3'),
('','Efficiency, full load','98.13 %','98.35 %','L3'),
('Sharing','Current-sharing error σ','0.6 – 2.4 %','0.06 – 0.3 %','L3'),
('','How sharing is achieved','Component matching only','Input-capacitor self-balancing','L3'),
('','Midpoint balancing','Not needed','Needed; slow at light load (≈ 18 ms at 10 %, 2 µF)','L2'),
('Soft switching','ZVS (switches) / ZCS (diodes)','Yes / yes','Yes / yes',None)]
fig=plt.figure(figsize=(16,9),dpi=120,facecolor='white'); ax=fig.add_axes([0,0,1,1]); ax.set_xlim(0,1600); ax.set_ylim(900,0); ax.axis('off')
ax.text(60,58,'Two-level vs three-level coupled LLC',fontsize=30,fontweight='bold',color=ink,va='center')
ax.text(60,100,'Same tanks and 90 kHz; only the switching stage changes · 48 V, 1 kW · C$_r$ and L$_m$ mismatched by 5 % · Simscape',fontsize=14.5,color=sub,va='center')
x_g,x_i,x_2,x_3,x_end=60,230,660,1060,1540
y=130; hh=52; rh=48
ax.add_patch(Rectangle((x_g,y),x_end-x_g,hh,color=hdr,lw=0))
ax.text(x_i+10,y+hh/2,'Quantity',fontsize=14,fontweight='bold',color=ink,va='center')
ax.text(x_2+14,y+hh/2,'Two-level (paper)',fontsize=15,fontweight='bold',color=ink,va='center')
ax.text(x_3+14,y+hh/2,'Three-level (ours)',fontsize=15,fontweight='bold',color=blue,va='center')
y+=hh; prev=None; gstart=y
for i,(g,it,a,b,best) in enumerate(R):
    if g:
        if i: ax.plot([x_g,x_end],[y,y],color='#bdbdbd',lw=1.2)
        ax.text(x_g+8,y+rh/2,g,fontsize=13.5,fontweight='bold',color=mute,va='center')
    else: ax.plot([x_i,x_end],[y,y],color=line,lw=0.8)
    if best=='L3': ax.add_patch(Rectangle((x_3,y+3),x_end-x_3,rh-6,color=lblue,lw=0))
    if best=='L2': ax.add_patch(Rectangle((x_3,y+3),x_end-x_3,rh-6,color=lcoral,lw=0))
    ax.text(x_i+10,y+rh/2,it,fontsize=13.5,color=ink,va='center')
    ax.text(x_2+14,y+rh/2,a,fontsize=13.5,color=ink,va='center')
    ax.text(x_3+14,y+rh/2,b,fontsize=13.5,color=blue if best=='L3' else (coral if best=='L2' else ink),va='center',fontweight='bold' if best=='L3' else 'normal')
    y+=rh
ax.plot([x_g,x_end],[y,y],color='#bdbdbd',lw=1.2)
yl=y+28
ax.add_patch(Rectangle((x_g,yl-9),26,18,color=lblue,lw=0)); ax.text(x_g+36,yl,'three-level better',fontsize=12.5,color=sub,va='center')
ax.add_patch(Rectangle((x_g+230,yl-9),26,18,color=lcoral,lw=0)); ax.text(x_g+266,yl,'cost of the three-level design',fontsize=12.5,color=sub,va='center')
ax.text(x_end,yl,'Paper hardware σ: 3.3 – 4.9 %. Losses exclude core, switching and gate drive in both models.',fontsize=12,color=mute,va='center',ha='right')
fig.savefig('two_vs_three_level_comparison_table.png',dpi=120,facecolor='white')
print(y)
