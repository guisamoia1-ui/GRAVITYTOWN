import json, numpy as np, matplotlib.pyplot as plt
from matplotlib.patches import Polygon, Circle, Rectangle
from matplotlib.lines import Line2D
from pathlib import Path
root=Path(__file__).parent
d=json.loads((root/'spatial-contract.json').read_text())
P={a['id']:a for a in d['nodes']}; A={a['id']:a for a in d['newAnchors']}
bg='#101e32'; panel='#152b41'; gold='#e8bd69'; teal='#59d9cc'; ice='#c6e3ff'; white='#f8f1db'; faint='#7e9bb0'; grass='#6c9c79'; coral='#df8977'; violet='#c2a7f2'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'text.color':white,'axes.labelcolor':white,'axes.edgecolor':faint,'xtick.color':ice,'ytick.color':ice})
def fig(title,sub,wide=(16,10)):
 f=plt.figure(figsize=wide,facecolor=bg);f.text(.04,.952,title,fontsize=26,weight='bold',color=white);f.text(.04,.917,sub,fontsize=11,color=ice);return f
def finish(f,name):
 f.savefig(root/'boards'/name,dpi=150,facecolor=bg,bbox_inches='tight',pad_inches=.18);plt.close(f)
def xy(at): return at[0],at[2]
def axstyle(ax):ax.set_facecolor(panel);ax.grid(alpha=.13,color=faint);ax.tick_params(labelsize=9)
def base(ax):
 axstyle(ax);ax.add_patch(Polygon(d['coast'],closed=True,fc='#1f493f',ec=grass,lw=2,zorder=1,alpha=.8))
 for r in d['rifts']: ax.add_patch(Polygon(r['shore'],closed=True,fc=bg,ec=ice,lw=1.1,zorder=2,alpha=.95))
 for e in d['existingEdges']:
  pts=[P[e['from']]['target']]+[v for v in e['via']]+[P[e['to']]['target']]
  ax.plot([p[0] for p in pts],[p[2] for p in pts],color='#b6a28a',lw=1.4,zorder=3,alpha=.68)
 ax.add_patch(Rectangle((291,-683),298,246,facecolor='#24556a',edgecolor=teal,lw=1.2,ls='--',alpha=.42,zorder=4))
 ax.set_aspect('equal');ax.set_xlabel('X • East (studs)');ax.set_ylabel('Z • South (studs)')
def mark(ax,node,offset=(0,10)):
 x,z=xy(node['target']);c={'central':gold,'west':grass,'east':teal}[node['sector']]
 ax.scatter(x,z,s=62,c=c,edgecolor=white,linewidth=.55,zorder=6);ax.annotate(f"{node['id']}  Y{node['target'][1]}",(x,z),xytext=offset,textcoords='offset points',ha='center',fontsize=8.1,weight='bold',color=white,bbox=dict(fc=bg,alpha=.82,ec='none',pad=1.8),zorder=7)
f=fig("GT-S061 · T01 | PLANTA DE IMPLANTAÇÃO","Norte para cima • 21 praças reais da S06 • alturas-alvo propostas • preservação dos IDs, colisor e campos a validar")
ax=f.add_axes([.055,.12,.65,.755]);base(ax);ax.set_xlim(-800,770);ax.set_ylim(210,-1220)
for n in d['nodes']:
 off={'OBS':(0,-15),'CROSSING':(-30,-13),'PIER':(45,-13),'ROOFLINE':(-2,10),'PALACE':(0,-13),'RUIN':(24,5),'RIGGERS':(0,-14),'INST':(0,-15),'ARRIVAL':(0,13),'ARCH':(-24,13),'ORBIT':(0,10),'BOND':(8,13)}.get(n['id'],(0,9));mark(ax,n,off)
for e in d['newEdges']:
 a=A[e['from']]['at'];b=A[e['to']]['at'];c=teal if e['type']=='SkyLine' else violet
 ax.plot([a[0],b[0]],[a[2],b[2]],ls='--',color=c,lw=2.35,zorder=5)
for a in d['newAnchors']:
 if a['id'].startswith('V0') and a['id']!='V01_WEST_CREST':
  x,z=xy(a['at']);ax.scatter(x,z,marker='D',s=51,c=teal,edgecolor=bg,zorder=8);ax.annotate(a['id'].split('_')[0],(x,z),xytext=(8,-6),textcoords='offset points',color=teal,fontsize=9,weight='bold',zorder=9)
 if a['id']=='A01_ORBITAL_RAY':
  x,z=xy(a['at']);ax.add_patch(Rectangle((x-75,z-60),150,120,fc=coral,ec=coral,lw=1.2,ls=':',alpha=.18,zorder=4));ax.scatter(x,z,marker='*',s=120,c=coral,zorder=8);ax.text(x,z+33,'A01',color=coral,weight='bold',ha='center')
for a in d['waterfallTargets']:
 x,z=xy(a['near']);ax.scatter(x,z,marker='v',s=80,c=ice,edgecolor=bg,zorder=7)
ax.annotate('N',xy=(710,-1160),xytext=(710,-1040),arrowprops=dict(arrowstyle='-|>',color=gold,lw=2),ha='center',color=gold,weight='bold')
ax2=f.add_axes([.73,.14,.245,.72]);ax2.axis('off')
legend=[(gold,'CENTRO / chegada e Coração'),(grass,'OESTE / jardins e crista'),(teal,'LESTE / Instituto, ciência e porto'),(violet,'PONTES INFERIORES L01–L05'),(coral,'ENCONTRO AÉREO A01'),(ice,'CACHOEIRAS externas')]
for i,(c,t) in enumerate(legend):ax2.text(.01,.97-i*.057,'●',color=c,fontsize=14,va='center');ax2.text(.1,.97-i*.057,t,fontsize=10,va='center')
ax2.text(0,.58,'ROTAS FIXADAS',color=gold,weight='bold',fontsize=13)
for i,l in enumerate(['V05 ARCH → V02 ROOFLINE','V02 → V06 refúgio aéreo','V06 → V03 OBSERVATÓRIO','V03 → V04 PORTO','L01 → L02 → L05 → L03 → L04']):
 ax2.text(0,.53-i*.044,l,fontsize=10,color=ice)
ax2.text(0,.265,'GUARDAR A BASE',color=gold,weight='bold',fontsize=13)
for i,l in enumerate(['Chegada Y120 / ORBIT Y150','Instituto protegido no footprint','Costa S06 como envelope de partida','Rifts W/E = janelas, não rocha maciça','Não importar desenho como colisor']):
 ax2.text(0,.22-i*.045,l,fontsize=9.7,color=white)
f.text(.053,.05,'PLANTA TÉCNICA PROPOSTA • grelha em studs; Y é altura-alvo do piso da praça. Veja spatial-contract.json para coordenadas e tolerâncias. A arte das pranchas não autoriza mudar este grafo.',fontsize=10,color=ice)
finish(f,'GT-S061-T01-PLAN.png')
# sections
f=fig('GT-S061 · T02 | SEÇÕES E ALTURAS','Elevação proposta: preservar base do Instituto; crista oeste dominante, torre leste secundária, corredor central com céu e pontes baixas.')
a=f.add_axes([.07,.53,.87,.32]);axstyle(a)
west=['ARRIVAL','MILL','TANNER','GLASS','KITE','CHIMNEY','ROOFLINE','PALACE'];east=['ARRIVAL','TRAM','RIGGERS','BOND','INST','ARENA','OBS','PIER','CROSSING']
for seq,c,lab in [(west,grass,'OESTE'),(east,teal,'LESTE')]:
 xs=[-P[n]['target'][2] for n in seq]; ys=[P[n]['target'][1] for n in seq]
 a.plot(xs,ys,'o-',color=c,lw=2.5,ms=6,label=lab)
 for n,x,y in zip(seq,xs,ys):
  if n=='ARRIVAL' and lab=='LESTE':continue
  delta=10 if lab=='OESTE' else -15
  if n in ['RIGGERS','CROSSING','BOND']:delta=-22
  a.annotate(f'{n} {y}',(x,y),xytext=(0,delta),textcoords='offset points',fontsize=8,ha='center',color=white,bbox=dict(fc=bg,alpha=.75,ec='none',pad=1))
a.axhspan(75,120,color=violet,alpha=.12);a.text(18,88,'FAIXA INFERIOR (local, não plano contínuo)',color=violet,fontsize=9)
a.set_xlim(-30,1100);a.set_ylim(60,470);a.set_ylabel('Y piso (studs)');a.set_xlabel('Distância para o norte (−Z)');a.legend(loc='upper left',facecolor=bg,labelcolor=white);a.set_title('SUL → NORTE  |  progressão de altura, não rampa única',loc='left',color=gold,weight='bold')
b=f.add_axes([.07,.12,.87,.30]);axstyle(b);b.set_xlim(-750,720);b.set_ylim(40,480);b.set_xlabel('X oeste → leste');b.set_ylabel('Y (studs)')
# schematic distinct terraces, not geological section survey
for points,c in [([(-700,230),(-600,268),(-560,312),(-372,350),(-252,400)],grass), ([(0,150),(248,166),(440,204),(510,264),(396,304)],teal)]:
 b.plot([q[0] for q in points],[q[1] for q in points],'-o',lw=2.5,color=c)
b.plot([-320,36,415,286],[366,326,320,306],ls='--',color=gold,lw=2,marker='D',label='SkyLines V02–V06–V03–V04')
b.scatter([-184,-83,0,83,186],[110,110,118,108,108],color=violet,s=45,marker='s',zorder=5)
b.plot([-184,-83,0,83,186],[110,110,118,108,108],ls='--',color=violet,lw=2.5,label='Pontes L01–L05')
for x,y,label in [(-252,400,'WHITE PALACE'),(-372,350,'ROOFLINE'),(0,150,'ORBIT'),(440,204,'INSTITUTO'),(396,304,'OBS'),(36,326,'REFÚGIO')]:
 b.annotate(label,(x,y),xytext=(0,13 if label!='REFÚGIO' else -20),textcoords='offset points',fontsize=9,ha='center',color=white,bbox=dict(fc=bg,alpha=.8,ec='none',pad=1))
b.annotate('JANELAS DE CÉU / espaços de voo',xy=(0,260),ha='center',color=ice,fontsize=10);b.legend(loc='lower right',facecolor=bg,labelcolor=white,fontsize=9);b.set_title('OESTE → LESTE  |  seção composta dos marcos, não perfil no mesmo Z',loc='left',color=gold,weight='bold')
f.text(.07,.045,'Alturas são targets de blockout; manter ligações públicas, gradientes, patamares e retornos. Região do Instituto e seus campos/chamber não podem ser deslocados por decoração.',color=ice,fontsize=10)
finish(f,'GT-S061-T02-SECTIONS.png')
# Lower map two schematic technical panels
f=fig('GT-S061 · T03 | FACE INFERIOR & DUAS PONTES','Corredor ORBIT / rifts W e E: implantação local, separada do caminho superior, com cobertura, âncoras e recuperação.')
a=f.add_axes([.06,.17,.55,.68]);base(a);a.set_xlim(-280,280);a.set_ylim(-240,-490)
for n in [P['ORBIT'],P['ARCH'],P['BOND']]: mark(a,n)
for e in d['newEdges']:
 if e['type']=='SkyLine':continue
 at=A[e['from']]['at'];bt=A[e['to']]['at'];a.plot([at[0],bt[0]],[at[2],bt[2]],color=violet,lw=5,solid_capstyle='round',zorder=5)
for n in ['L01_WEST_LIP','L02_CENTER_W','L05_GALLERY_LINK','L03_CENTER_E','L04_EAST_LIP']:
 at=A[n]['at'];a.scatter(at[0],at[2],s=82,c=violet,edgecolor=white,zorder=8);a.annotate(f"{n[:3]}\nY{at[1]}",xy(at),xytext=((0,15) if n=='L05_GALLERY_LINK' else (0,-22)),textcoords='offset points',ha='center',color=white,fontsize=10,weight='bold',zorder=9)
a.scatter(0,-378,c=gold,s=135,marker='*',zorder=9);a.text(0,-432,'LOWER GALLERY EXISTENTE\n(0,130,−378)',ha='center',fontsize=10,color=gold,weight='bold')
a.text(-141,-330,'RIFT W',ha='center',color=ice,weight='bold');a.text(144,-330,'RIFT E',ha='center',color=ice,weight='bold')
b=f.add_axes([.65,.17,.30,.68]);b.set_xlim(-210,210);b.set_ylim(20,200);axstyle(b);b.set_aspect('auto');b.set_xlabel('X');b.set_ylabel('Y')
b.add_patch(Rectangle((-95,147),190,15,facecolor=gold,alpha=.8));b.text(0,168,'ORBIT / piso superior',ha='center',color=gold,weight='bold')
b.add_patch(Rectangle((-38,126),76,10,facecolor=gold,alpha=.45));b.text(0,138,'galeria existente',ha='center',fontsize=8,color=gold)
for x0,x1,y in [(-184,-83,110),(83,186,108)]:
 b.plot([x0,x1],[y,y],lw=8,color=violet,solid_capstyle='round')
 xs=np.linspace(x0,x1,40);ys=y-27*np.sqrt(np.maximum(0,1-((xs-(x0+x1)/2)/((x1-x0)/2))**2));b.plot(xs,ys,color=violet,lw=3)
 b.annotate('UP: face sólida',xy=((x0+x1)/2,y-6),xytext=((x0+x1)/2,45),arrowprops=dict(arrowstyle='-|>',color=teal),ha='center',color=teal,fontsize=9)
b.plot([-83,0,83],[110,118,108],ls='--',color=violet,lw=2.4);b.scatter([-184,0,186],[110,118,108],color=white,s=24,zorder=5)
b.text(0,29,'Não é escala de colisor. Validar espessura, clearance, campos e retorno.',ha='center',color=ice,fontsize=8,wrap=True)
f.text(.065,.07,'Deck/soffit físicos separados de decoração. Vão livre para avatar, gancho e câmera. Nenhuma ponte é obrigatória para missões iniciais; a rota normal permanece aberta. Fases UP/DOWN reais.',color=ice,fontsize=10)
finish(f,'GT-S061-T03-LOWER-DETAIL.png')
