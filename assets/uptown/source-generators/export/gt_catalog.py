# uso: python gt_catalog.py (Python comum, sem Blender). Lê os manifestos e reescreve ASSET_CATALOG.md.
import collections, glob, json, os
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')); os.chdir(RAIZ)
CAT = dict(equipment='Equipamentos gravitacionais', infrastructure='Infraestrutura, relógios e placas', transport='Transporte e máquinas', architecture='Arquitetura e cenários', characters='Personagens', props='Objetos')
L = [json.load(open(j, encoding='utf8')) for j in sorted(glob.glob('*/*/*.json')) if not j.endswith('placements.json') and not j.startswith(('materials', 'source'))]; L.sort(key=lambda J: J['id'])
TRECHO = 'Trecho grande: recortar para StreamingEnabled e definir colisão caminhável à mão (a automática é aproximada).'
FUNDO = 'Cenário de fundo: usar sem colisão e longe do jogador, ou reduzir com LOD.'
SEM_COL = 'Sem colisão no arquivo: criar zona ou caixa conforme a regra do jogo.'
FALTA = dict(ArrivalShops='Só fachada: loja onde se entra precisa de interior.', CityHullHatch=FUNDO + ' O plano SkyGlow é truque de câmera do filme e pode sair.', CityUnderside=FUNDO, CliffFace='Fundo sem colisão; para caminhar, trocar por Terrain.', ClockGatehouse=TRECHO, DispatchHallEarly='Versão antiga da central, guardada como variante.',
    DispatchHall='Colisão interna aproximada: conferir em playtest. Trilhos sobem até 73 studs e podem ser cortados.', HighQuarter=FUNDO, HullPlaza=TRECHO, IndustrialBlocks=FUNDO + ' Fumaça: refazer com ParticleEmitter.', LiftTower=TRECHO, LookoutBalcony=TRECHO, LowerPlaza=TRECHO, MainStreet=TRECHO, MarasCafe='Interior raso, só até a vitrine: café onde se entra precisa de planta própria.',
    PlazaShops='Só fachada. Fumaça: refazer com ParticleEmitter.', Roof7Dock=TRECHO, Roof7Shop='Conferir colisão interna em playtest. 31 malhas: juntar o que não se move se pesar no celular.', SouthCity='Fundo com quase 2 mil studs: LOD, Terrain ou imagem de horizonte.', SouthStreetBuildings='Só volumes de fachada, sem interior.', TerraceCity=FUNDO, UptownGate=TRECHO, ValleyHorizon='Fundo distante sem colisão: LOD ou imagem de horizonte.', WestCity='Fundo sem colisão.',
    ShoulderBag='Virar Accessory e ajustar ao corpo R15. Não é mochila de carga.', SteelSoles='Virar Accessory nos dois pés e ajustar ao R15.', VisitorBeltIndicator='Virar Accessory e ajustar ao R15; o tambor gira por código.', VisitorBelt='Virar Accessory. Aberto e fechado são duas malhas: trocar visibilidade ou refazer com ossos.',
    ArrivalNets=SEM_COL, GuidedLifts='Gaiolas nascem na base: distribuir e mover por código.', HighBridges=FUNDO, MonorailTrack='Cestos nascem no mesmo ponto: distribuir e mover por código. ' + SEM_COL, NorthWalkway=TRECHO, PlazaNet=SEM_COL, ShaftCrossings=TRECHO, StationNet='11 mil triângulos: em celular, trocar por plano com o material CargoNet.', StreetAwnings='Dois estados prontos (Down/Up): trocar visibilidade ou refazer com ossos.',
    CargoNetCover='Dois estados prontos: trocar visibilidade ou refazer com ossos.', Planter='Criar LOD com menos folhas para celular.', CargoLiftOpen='Substituído por CargoLift2 desde a Fita 02; variante só de carga.')
PERSONAGEM = '15 peças com pivô na junta: ligar com Motor6D ou refazer com skinning. Rosto fixo, sem piscar nem falar.'
n = lambda x: f'{x:,}'.replace(',', '.')


def modo(J):
    m = 'D' if J['category'] == 'characters' and J['name'] not in ('TownsfolkSimple', 'CorgiCourier') else 'B' if J['texture'].get('mode') == 'tile' else 'A'
    return m + ('+C' if J.get('placements') else '')


def origem(J):
    """caminhos do código do filme; montar.py ficou fora porque também monta o avatar pessoal"""
    k = J['source']['generator'].replace('source-generators/film/', '').removesuffix('.py'); o = []
    for q in k.split('/'): o.append('`montar.py` (local; geometria transcrita na receita)' if q.startswith('montar') else f'[`film/{q}.py`](source-generators/film/{q}.py)')
    return '<br>'.join(o)


def estado(J): return 'READY' if J['status'] == 'READY' else 'ADAPT<br>' + (PERSONAGEM if J['category'] == 'characters' else FALTA[J['name']])


def proc(J): return ('P3' if modo(J) == 'D' else 'P2' if J.get('labels') or any(c['kind'].startswith('text') for c in J['components']) else 'P1')


def linha(J):
    s = J['source']; c = J['category']; nome = J['name']; b = J['boundsStuds']['size']; pc = sorted({c['component'] for c in J['components']}); mv = J.get('motion') or {}
    tx = ('atlas ' + str(J['texture']['size'])) if J['texture'].get('mode') != 'tile' else f"{len(J['texture']['materials'])} materiais"
    return f"| [{J['id']}]({c}/{nome}/) | **{nome}**{' ★' if J['gt002'] else ''}<br>{J['title']} | {J['use']} | [prévia](previews/{nome}.jpg)<br>{', '.join(J['refs'])} | {origem(J)}<br>`{s['function']}`<br>fitas {', '.join(map(str, s['tapes']))} | {estado(J)} | {n(J['triangles'])} tri · {tx}<br>{len(pc)} peça{'s' if len(pc) > 1 else ''}{f', {len(mv)} móveis' if len(mv) > 1 else ', 1 móvel' if mv else ''}<br>{b[0]:.1f}×{b[1]:.1f}×{b[2]:.1f} | {proc(J)} | {modo(J)} |"


o = ['# ASSET_CATALOG — biblioteca visual UPTOWN para GRAVITYTOWN', '', f'{len(L)} ativos em {len(CAT)} categorias, mais 38 materiais. Gerado por `source-generators/export/gt_catalog.py` a partir dos manifestos: edite a receita ou o manifesto, não esta página.', '', 'Como ler:', '',
     '- **★** = prioridade do GT-002.', '- **Estado:** `READY` pode ser importado como está; `ADAPT` funciona, mas pede o trabalho escrito na própria coluna. O que precisa ser refeito do zero ou não existe está em [EXTRACTION_REPORT.md](EXTRACTION_REPORT.md).', '- **Medida:** largura × altura × profundidade em studs. 1 unidade = 1 stud.',
     '- **Procedência:** `P1` modelagem original da produção UPTOWN, gerada por código próprio, sem malha nem textura de terceiros. `P2` igual a P1, com letreiro desenhado em Arial Black, Georgia Bold ou Segoe Print: a letra virou imagem ou malha plana e nenhum arquivo de fonte acompanha o repositório. `P3` cabeça, rosto, cabelo, roupa e acessórios originais sobre um manequim neutro próprio; o corpo de avatar usado nos filmes não está aqui.',
     '- **Importação:** `A` atlas próprio dentro do GLB; `B` materiais repetidos da pasta `materials/`; `+C` depende de kits por lista de encaixes; `D` personagem em 15 peças. Passo a passo em [IMPORT_GUIDE.md](IMPORT_GUIDE.md).', '- **Referências:** `VHS-…` são quadros dos filmes (pasta `references/vhs-stills/`, no PR #3) e `REF-…` são as pranchas de `references/boards/`.', '- **Arquivo original:** caminho em `source-generators/`. As cenas `.blend` completas ficam fora do repositório; hashes em [ORIGINALS.md](ORIGINALS.md).', '',
     '| Categoria | Ativos | READY | ADAPT | Triângulos |', '|---|---|---|---|---|']
for c, t in CAT.items(): K = [J for J in L if J['category'] == c]; e = collections.Counter(J['status'] for J in K); o.append(f"| [{t}](#{c}) | {len(K)} | {e['READY']} | {e['ADAPT']} | {n(sum(J['triangles'] for J in K))} |")
assert {J['name'] for J in L if J['status'] == 'ADAPT' and J['category'] != 'characters'} == set(FALTA)
e = collections.Counter(J['status'] for J in L); o += [f"| **Total** | **{len(L)}** | **{e['READY']}** | **{e['ADAPT']}** | **{n(sum(J['triangles'] for J in L))}** |", '']
PRI = [('Caixa ROOF 7', 'CargoBoxRoof7 CargoBoxRoof7Open'), ('Central de entregas e esteira', 'DispatchConveyor DispatchTray DispatchControlPanel LiftLeverConsole DispatchHall'), ('Mecanismo LOCKED', 'CargoLock LockCarabiner'), ('Gancho gravitacional', 'RecoveryHookPole RecoveryRack'), ('Corrimões e anéis de ancoragem', 'SafetyRailStreet4 GuardRailUpper45 AnchorRings VisitorAnchorStation'), ('Relógios e placas', 'StationTowerClock StreetPostClock HangingCafeClock DispatchWallClock GravityFlipBoard GravityReturnBoard StationSignsA StationSignsB DeliverySchedulePost ClipInRailSign'), ('Mochilas e equipamentos iniciais', 'ShoulderBag VisitorBelt VisitorBeltIndicator SteelSoles TetherParts LineSliders CarabinerSmall')]
D = {J['name']: J for J in L}; o += ['## Prioridade GT-002', '', '![Prioridade GT-002](previews/_sheet-gt002.jpg)', '', '| Pedido | Ativos | Observação |', '|---|---|---|']
OBS = {'Central de entregas e esteira': 'A “esteira” dos filmes é uma bancada de roletes: cada rolete é uma peça que gira.', 'Mecanismo LOCKED': 'Tambor OPEN/LOCKED e lâmpadas são peças separadas.', 'Gancho gravitacional': 'Nos filmes é uma vara de resgate com gancho. Lançador de gancho não existe.', 'Mochilas e equipamentos iniciais': '**Mochila: NOT FOUND.** Só há a bolsa de ombro da June, cintos e solas.'}
usados = set()
for t, ns in PRI: usados |= set(ns.split()); o.append(f"| {t} | {', '.join(f'[{k}]({D[k]['category']}/{k}/)' for k in ns.split())} | {OBS.get(t, '')} |")
assert usados == {J['name'] for J in L if J['gt002']}, usados ^ {J['name'] for J in L if J['gt002']}
for c, t in CAT.items():
    o += ['', f'<a id="{c}"></a>', '', f'## {t}', '', f'![{t}](previews/_sheet-{c}.jpg)', '', '| ID | Nome | Função | Imagem e referência | Arquivo original | Estado | Otimização | Procedência | Importação |', '|---|---|---|---|---|---|---|---|---|']; o += [linha(J) for J in L if J['category'] == c]
o += ['', '## Materiais', '', 'Azulejos originais, sem emenda, para `SurfaceAppearance` ou `MaterialVariant`. A luz e a paleta dos filmes estão em [materials/lighting-atmosphere.json](materials/lighting-atmosphere.json).', '', '![Materiais](previews/_sheet-materials.jpg)', '', '| Material | Tipo | Studs por repetição | Resolução | Material base sugerido | Mapas |', '|---|---|---|---|---|---|']
for j in sorted(glob.glob('materials/*/*.json')): m = json.load(open(j, encoding='utf8')); k = os.path.basename(j)[:-5]; o.append(f"| [{k}](materials/{k}/) | {m['kind']} | {m.get('studsPerTile', '—')} | {m.get('resolution', '—')} | {m.get('baseMaterial', '—')} | {', '.join(x.rsplit('_', 1)[-1].split('.')[0] for x in m['maps'])} |")
open('ASSET_CATALOG.md', 'w', encoding='utf8', newline='\n').write('\n'.join(o) + '\n'); print(len(L), 'ativos', dict(e), len(o), 'linhas')
