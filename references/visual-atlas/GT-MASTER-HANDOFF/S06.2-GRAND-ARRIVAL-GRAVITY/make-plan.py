import json
from pathlib import Path
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon, Rectangle, Circle, FancyArrowPatch, Ellipse
import numpy as np
from matplotlib import patheffects

p=Path(__file__).parent
d=json.loads((p/'map-source.json').read_text())
plt.rcParams.update({'font.family':'DejaVu Sans','text.color':'#e6eef5','axes.labelcolor':'#b5c6d4','xtick.color':'#9fb5c6','ytick.color':'#9fb5c6'})
fig=plt.figure(figsize=(15,9),facecolor='#101b28')
ax=fig.add_axes([.045,.115,.56,.75],facecolor='#182d40')
ax.set_aspect('equal'); ax.set_xlim(-785,755); ax.set_ylim(635,-1190)
ax.grid(color='#365069',alpha=.45,lw=.4); ax.set_xticks(np.arange(-600,701,200)); ax.set_yticks(np.arange(-1000,601,200))
ax.set_xlabel('X  Oeste − / Leste +  · studs');ax.set_ylabel('Z  Norte − / Sul +')
for sp in ax.spines.values(): sp.set_color('#42627b')
coast=np.array(d['coast'])
ax.add_patch(Polygon(coast,closed=True,fc='#284c4c',ec='#71b4aa',lw=1.5))
n={v['id']:v for v in d['nodes']}
for s in d['streets']:
    if s['from'] in n and s['to'] in n:
        a,b=n[s['from']]['at'],n[s['to']]['at']
        ax.plot([a[0],b[0]],[a[2],b[2]],color='#c1bca2',lw=1.15,alpha=.65,zorder=2)
for v in d['nodes']:
    x,y,z=v['at']
    ax.add_patch(Circle((x,z),v['r'],ec='#a0c0be',fc='#3f6964',lw=.65,zorder=3))
    if v['id'] in ['ARRIVAL','ORBIT','PALACE','INST','RUIN','ARENA','MEADOW','ROOFLINE','OBS','KITE']:
        ox,oz = (11, -10)
        ax.text(x+ox,z+oz,v['id'],fontsize=7.1,fontweight='bold',color='#f4f4df',zorder=5,path_effects=[patheffects.withStroke(linewidth=2,foreground='#152e36')])
ax.add_patch(Circle((0,-630),100,fill=False,ec='#eac47a',lw=1.6,zorder=3))
ax.add_patch(Circle((0,-630),52,fill=False,ec='#eac47a',lw=.8,zorder=3))
ax.text(0,-630,'CORAÇÃO',ha='center',va='center',fontsize=10,fontweight='bold',color='#f9d88f')
# Proposed annex centered x=0, z=485 radius ~110; bridge city end +65/annex +375
ax.add_patch(Ellipse((0,485),240,220,fc='#8e6333',ec='#f2c17f',lw=2,zorder=5))
ax.add_patch(Rectangle((-15,65),30,310,fc='#e8d3a0',ec='#f8e6c8',lw=1.25,zorder=6))
ax.add_patch(Rectangle((-36,201),72,36,fc='#e8d3a0',ec='#f8e6c8',lw=1.25,zorder=6))
ax.plot([0,0],[555,-200],color='#ffdf93',lw=1.5,ls='--',zorder=7)
ax.add_patch(FancyArrowPatch((0,530),(0,88),arrowstyle='-|>',mutation_scale=15,color='#ffe9af',lw=2,zorder=8))
ax.text(0,504,'I · INTRO',ha='center',va='center',fontsize=10,fontweight='bold',zorder=9)
ax.text(16,315,'PONTE',fontsize=8,fontweight='bold',color='#ffe0a1',zorder=9)
ax.annotate('NORTE',xy=(680,-1080),xytext=(680,-830),color='#b6d1de',ha='center',fontsize=8,arrowprops=dict(arrowstyle='-|>',color='#b6d1de',lw=1.2))
ax.annotate('Vista esquerda\n(−X / oeste)',xy=(-705,220),xytext=(-250,300),ha='center',fontsize=10,color='#99e2e4',arrowprops=dict(arrowstyle='-|>',color='#66d1d7',lw=2))
ax.text(-745,585,'Contorno: isle.json S06.1.\nDourado: proposta a validar.',fontsize=7.8,color='#b3cbd7',va='bottom')
# Panel: horizon
ax2=fig.add_axes([.63,.49,.33,.37],facecolor='#182d40'); ax2.set_aspect('equal'); ax2.set_xlim(-6000,6000); ax2.set_ylim(1400,-6500)
for s in ax2.spines.values():s.set_color('#42627b')
ax2.set_xticks([-5000,0,5000]);ax2.set_yticks([-5000,0]);ax2.grid(color='#365069',alpha=.4,lw=.5)
ax2.set_title('HORIZONTE REAL ATUAL · vista de cima',fontsize=11,color='#e6eef5',loc='left',pad=8)
ax2.add_patch(Ellipse((0,-470),1300,1220,fc='#284c4c',ec='#71b4aa',lw=1.1))
ax2.add_patch(Circle((0,485),220,fc='#f2c17f',ec='none'))
ax2.add_patch(FancyArrowPatch((0,485),(0,-3300),arrowstyle='-|>',mutation_scale=14,color='#f2c17f',lw=1.2,linestyle='--'))
for h in d['horizon']:
    x,y,z=h['position']; colour='#78d5dc' if x<0 else '#8193a0'
    ax2.add_patch(Circle((x,z),220,fc=colour,ec='none'))
    ax2.text(x+270,z-80,h['name'],fontsize=7,color=colour,fontweight='bold')
ax2.text(-5600,1060,'Oeste / esquerda: Meridian · Frost · Tempest',fontsize=7,color='#78d5dc')
# Panel: longitudinal section
ax3=fig.add_axes([.64,.18,.32,.235],facecolor='#182d40');ax3.set_xlim(-15,410);ax3.set_ylim(-135,190);ax3.axis('off')
ax3.text(-10,180,'CORTE SUL → NORTE · proposta',fontsize=11,fontweight='bold')
ax3.add_patch(Polygon([(-10,120),(55,120),(55,110),(27,0),(-10,-30)],fc='#577666',ec='#a3c5ac'))
ax3.add_patch(Polygon([(365,120),(410,120),(410,-110),(390,-130),(365,-45)],fc='#577666',ec='#a3c5ac'))
ax3.add_patch(Rectangle((55,111),310,9,fc='#efdbad',ec='#f8e6c8'))
x=np.linspace(55,365,200); y=-60+166*np.sin(np.pi*(x-55)/310)
ax3.plot(x,y,lw=5,color='#d8bd89',solid_capstyle='round')
for xx in np.arange(75,365,29):
    yy=-60+166*np.sin(np.pi*(xx-55)/310)
    ax3.plot([xx,xx],[yy,111],lw=2,color='#d8bd89')
ax3.plot([55,365],[131,131],color='#a9d9d7',lw=1,ls='--')
ax3.text(210,145,'tabuleiro Y≈120 · 310 studs',ha='center',fontsize=8,color='#f7deaa')
ax3.text(26,81,'I',ha='center',fontsize=12,fontweight='bold')
ax3.text(384,135,'ARRIVAL',ha='center',fontsize=7,fontweight='bold')
ax3.text(210,-110,'Arco inferior + percurso invertido opcional e segregado',fontsize=7.5,ha='center',color='#b5c6d4')
fig.text(.045,.94,'GRAVITY TOWN / S06.2',fontsize=25,fontweight='bold',color='#f6e6c3')
fig.text(.047,.903,'PLANTA DE CHEGADA   •   localização vinculada à candidata bf900528   •   NÃO é captura do jogo',fontsize=11,color='#b5c6d4')
fig.text(.64,.1,'Legenda: verde = ilha atual; dourado = nova proposta; ciano = ilhas à esquerda.\nMedidas iniciais para teste; preservar mapa e progressão.',fontsize=8,color='#b5c6d4')
fig.savefig(p/'boards'/'GT-S062-T01-ENTRY-PLAN.png',dpi=150,facecolor=fig.get_facecolor())
