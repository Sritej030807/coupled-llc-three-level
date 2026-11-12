import matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Circle, Arc, FancyBboxPatch
ink='#222222'; sub='#5a5a5a'; blue='#2f6fb0'; coral='#c8502a'; lblue='#e9f1f9'; lcor='#fbefe9'; lg='#f4f4f2'
fig=plt.figure(figsize=(16,9),dpi=120,facecolor='white')
fig.text(0.04,0.93,'Full bridge vs our three-level (stacked) primary',fontsize=28,fontweight='bold',color=ink)
fig.text(0.04,0.885,'Both use four switches and a 680 V input. The difference is how the two legs connect to the input.',fontsize=15,color=sub)
lw=2.2
def W(ax,xs,ys,c=ink,l=lw): ax.plot(xs,ys,color=c,lw=l,solid_capstyle='round')
def sw(ax,x,y0,y1,name,c=ink):
    W(ax,[x,x],[y0,y1],'white',0); ax.add_patch(Rectangle((x-0.28,y0),0.56,y1-y0,fc='white',ec=c,lw=lw)); ax.text(x-0.45,(y0+y1)/2,name,ha='right',va='center',fontsize=14,fontweight='bold',color=c)
def cap(ax,x,y,c=ink):
    W(ax,[x-0.35,x+0.35],[y+0.12,y+0.12],c,lw+1); W(ax,[x-0.35,x+0.35],[y-0.12,y-0.12],c,lw+1)
def src(ax,x,y):
    ax.add_patch(Circle((x,y),0.42,fc='white',ec=ink,lw=lw)); ax.text(x,y+0.12,'+',ha='center',va='center',fontsize=13,color=ink); ax.text(x,y-0.18,'−',ha='center',va='center',fontsize=13,color=ink)
def tank(ax,x0,y,x1,label,c):
    ax.add_patch(FancyBboxPatch((x0,y-0.42),x1-x0,0.84,boxstyle='round,pad=0,rounding_size=0.12',fc=lg,ec=c,lw=1.6)); ax.text((x0+x1)/2,y,label,ha='center',va='center',fontsize=12,color=ink)
def ind(ax,x0,y,c=ink):
    for k in range(4): ax.add_patch(Arc((x0+0.25+0.5*k,y),0.5,0.6,theta1=0,theta2=180,color=c,lw=lw))
def dot(ax,x,y): ax.add_patch(Circle((x,y),0.09,color=ink))
def panel(rect,title,col,bg):
    ax=fig.add_axes(rect); ax.set_xlim(0,10); ax.set_ylim(-3.2,10.2); ax.axis('off')
    ax.add_patch(FancyBboxPatch((-0.1,-3.1),10.2,13.2,boxstyle='round,pad=0,rounding_size=0.25',fc=bg,ec='none'))
    ax.text(0.2,9.75,title,fontsize=18,fontweight='bold',color=col,va='center'); return ax
# ---------- full bridge
A=panel([0.035,0.04,0.455,0.82],'Full bridge',coral,lcor)
W(A,[0.9,9.2],[8.6,8.6]); W(A,[0.9,9.2],[1,1]); W(A,[0.9,0.9],[8.6,5.2]); W(A,[0.9,0.9],[4.4,1]); src(A,0.9,4.8)
A.text(1.45,5.6,'680 V',fontsize=12,color=sub)
W(A,[2.3,2.3],[8.6,4.92]); W(A,[2.3,2.3],[4.68,1]); cap(A,2.3,4.8); A.text(2.8,4.8,'C$_{in}$',va='center',fontsize=13,color=ink)
for x,(t,b) in [(4.3,('S1','S2')),(9.2,('S3','S4'))]:
    W(A,[x,x],[8.6,1]); sw(A,x,6.2,7.4,t); sw(A,x,2.2,3.4,b); dot(A,x,4.8)
A.text(4.55,5.1,'A',fontsize=14,fontweight='bold',color=ink); A.text(8.75,5.1,'B',fontsize=14,fontweight='bold',color=ink)
W(A,[4.3,5.0],[4.8,4.8]); W(A,[8.5,9.2],[4.8,4.8]); tank(A,5.0,4.8,8.5,'tanks + transformers\n(must be redesigned)',coral)
A.text(5.3,7.0,'each switch blocks\nthe full 680 V',fontsize=13,color=coral,va='center',fontweight='bold')
A.text(5.3,2.6,'both legs in parallel\non the same C$_{in}$',fontsize=13,color=sub,va='center')
for i,s in enumerate(['Switch voltage: V$_{in}$ = 680 V → needs 1200 V parts',
                      'Tank drive: ±680 V → new tank and turns ratio',
                      'Sharing: no new mechanism (matching only)',
                      'No midpoint to balance']):
    A.text(0.3,-0.2-0.72*i,'•  '+s,fontsize=13.5,color=coral if i<3 else ink,va='center')
# ---------- stacked three-level
B=panel([0.51,0.04,0.455,0.82],'Our three-level (stacked half-bridges)',blue,lblue)
W(B,[0.9,4.3],[8.6,8.6]); W(B,[0.9,4.3],[1,1]); W(B,[0.9,0.9],[8.6,5.2]); W(B,[0.9,0.9],[4.4,1]); src(B,0.9,4.8)
B.text(1.45,5.6,'680 V',fontsize=12,color=sub)
W(B,[2.3,2.3],[8.6,6.82]); W(B,[2.3,2.3],[6.58,2.82]); W(B,[2.3,2.3],[2.58,1]); cap(B,2.3,6.7,blue); cap(B,2.3,2.7,blue)
B.text(2.75,6.95,'C$_{in1}$',va='center',fontsize=13,color=blue); B.text(2.75,6.4,'340 V',va='center',fontsize=12,color=blue); B.text(2.75,2.95,'C$_{in2}$',va='center',fontsize=13,color=blue); B.text(2.75,2.4,'340 V',va='center',fontsize=12,color=blue)
W(B,[2.3,4.3],[4.8,4.8]); dot(B,2.3,4.8); dot(B,4.3,4.8); B.text(3.1,5.05,'N',fontsize=14,fontweight='bold',color=ink)
W(B,[4.3,4.3],[8.6,1]); sw(B,4.3,7.6,8.35,'S1',blue); sw(B,4.3,5.35,6.1,'S2',blue); sw(B,4.3,3.5,4.25,'S3',blue); sw(B,4.3,1.25,2.0,'S4',blue)
dot(B,4.3,6.72); dot(B,4.3,2.88); B.text(4.55,6.95,'A',fontsize=14,fontweight='bold',color=ink); B.text(4.55,3.1,'C',fontsize=14,fontweight='bold',color=ink)
W(B,[4.3,5.4],[6.72,6.72]); tank(B,5.4,6.72,7.9,'Tank 1 (C$_{r1}$, T1)',blue); W(B,[7.9,8.9,8.9],[6.72,6.72,4.8])
W(B,[4.3,5.4],[2.88,2.88]); tank(B,5.4,2.88,7.9,'Tank 2 (C$_{r2}$, T2)',blue); W(B,[7.9,8.9,8.9],[2.88,2.88,4.8])
W(B,[4.3,5.65],[4.8,4.8]); ind(B,5.65,4.8,ink); W(B,[7.65,8.9],[4.8,4.8]); dot(B,8.9,4.8)
B.text(6.65,5.35,'L$_s$',ha='center',fontsize=13,color=ink); B.text(9.1,4.8,'X',fontsize=14,fontweight='bold',color=ink,va='center')
B.text(4.3,9.15,'upper cell',ha='center',fontsize=12,color=sub); B.text(4.3,0.45,'lower cell',ha='center',fontsize=12,color=sub)
for i,s in enumerate(['Switch voltage: V$_{in}$/2 = 340 V → 650 V MOSFETs',
                      'Tank drive: ±170 V → paper\'s tank unchanged',
                      'Sharing: series C$_{in}$ force equal power per cell',
                      'Cost: midpoint must balance (slow at light load)']):
    B.text(0.3,-0.2-0.72*i,'•  '+s,fontsize=13.5,color=blue if i<3 else coral,va='center')
fig.savefig('full_bridge_vs_three_level_circuit.png',dpi=120,facecolor='white')
