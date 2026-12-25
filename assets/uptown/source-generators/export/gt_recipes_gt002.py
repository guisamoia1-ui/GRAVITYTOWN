# gt_recipes_gt002.py: primeiro lote, prioridade do GT-002 (ROOF 7, central, LOCKED, gancho, corrimãos, relógios, placas, cintos).
from gt_core import *
from praca4 import *
from praca4 import engrenagem as engrenagem_p4
import adereco, elenco3, elenco4, estacao2, chegada, alto3, praca4
from adereco import _mats as mm
R = []


def rec(id, name, title, cat, build, src, **k): R.append(dict(id=id, name=name, title=title, cat=cat, build=build, src=src, **k))


def F(arq, fn, objs, fitas): return dict(generator=f'source-generators/film/{arq}.py', function=fn, filmObjects=objs, tapes=fitas)


def usa(col, *nomes): return [o for n in nomes for o in col.objects if o.name.split('.')[0] == n]


def rolha(col, *nomes):
    """tira do lote objetos que pertencem a outro ativo"""
    for n in nomes:
        for o in [o for o in col.objects if o.name.split('.')[0] == n]: bpy.data.objects.remove(o)


# ------------------------------------------------ equipamentos: carga e trava
def b_caixa(col):
    o = estacao2.pacote2(col); return dict(parts=dict(Box=[o]), origin=(0, 0, 0), attach=dict(TopRing=(0, 0, .645), HandleSouth=(0, -.775, -.21), HandleNorth=(0, .775, -.21), BaseCenter=(0, 0, -.49)), coll=[((0, 0, 0), (1.28, 1.08, .98)), ((0, 0, .63), (.30, .10, .30))])


rec('UPT-EQP-001', 'CargoBoxRoof7', 'Caixa ROOF 7 (fechada)', 'equipment', b_caixa, F('estacao2', 'pacote2', ['Pacote', 'Pacote_txt', 'Pacote_txt2'], [2, 3]), tex=1024, front='-x', gt=True, orig='centro geométrico da caixa', refs=['VHS-02A', 'VHS-02B', 'VHS-02C', 'REF-005'], tags=['Cargo', 'Lockable'], use='Encomenda do primeiro circuito. Peso, estado e dono pertencem ao servidor; o modelo é só a casca visual.', notes=['A argola do topo é o ponto que o mosquetão de trava segura.', 'Uma caixa física por entrega; a colisão tem dois volumes simples.'])


def b_caixa_abre(col):
    o, t, latas = elenco3.pacote3(col); [bpy.data.objects.remove(c) for l in latas for c in list(l.children) + [l]]; t.location = elenco3.DOBRA_CX
    return dict(parts=dict(Body=[o], Lid=[t]), origin=(0, 0, 0), pivots=dict(Lid=elenco3.DOBRA_CX), attach=dict(TopRing=(0, 0, .645), HandleSouth=(0, -.775, -.21), HandleNorth=(0, .775, -.21), **{f'Can{i + 1}': p for i, p in enumerate(elenco3.LATAS_CX)}), motion=dict(Lid=('rotate', (0, -1, 0), 0, 110)), coll=[((0, 0, -.05), (1.28, 1.08, .88)), ((0, 0, .44), (1.28, 1.08, .10))])


rec('UPT-EQP-002', 'CargoBoxRoof7Open', 'Caixa ROOF 7 que abre (oca, com tampa e palha)', 'equipment', b_caixa_abre, F('elenco3', 'pacote3', ['Pacote', 'Pacote_tampa'], [3]), tex=1024, front='-x', gt=True, orig='centro geométrico da caixa', refs=['VHS-03B', 'REF-005'], tags=['Cargo', 'Openable'], use='Cena de entrega: a tampa gira na dobradiça e mostra as latas.', notes=['Encaixes Can1 a Can6 recebem UPT-PRP-001 CoffeeCan.'])


def luz_trava(col, k, c, z):
    m = mm(); L = Lote(); L.esfera((0, 0, .05), .085, material('luz_trava_' + k, c, .25, bump=0) if k == 'off' else emissor('luz_trava_' + k, c, 1.7), 12, 8); L.cil((0, 0, -.06), (0, 0, .0), .10, m['latao'], 12); o = L.objeto('Trava_luz_' + k, col); o.location = (0, 0, z); return o


def b_trava(col):
    o, t = estacao2.trava(col, True); t.location = (-.14, 0, .02); a, b, c = (luz_trava(col, k, h, .38) for k, h in (('off', '#3a1210'), ('verm', '#ff1408'), ('verde', '#18d850')))
    return dict(parts=dict(Case=[o], Drum=[t], LampOff=[a], LampRed=[b], LampGreen=[c]), origin=(0, 0, 0), pivots=dict(Drum=(-.14, 0, .02), LampOff=(0, 0, .38), LampRed=(0, 0, .38), LampGreen=(0, 0, .38)), attach=dict(Lamp=(0, 0, .43), CableOut=(-.13, -.70, .02), Mount=(.19, 0, 0)), coll=[((.04, 0, 0), (.34, .76, .68))], motion=dict(Drum=('rotate', (0, 1, 0), 0, 180)), show=[dict(hide=['LampOff', 'LampGreen']), dict(hide=['LampOff', 'LampRed'], pose=dict(Drum=180))], prevf=True, notes=['Em repouso o modelo mostra OPEN (vermelho). Girar Drum 180 graus mostra LOCKED (verde).', 'LampOff, LampRed e LampGreen ocupam o mesmo lugar: deixar visível só uma.'])


rec('UPT-EQP-003', 'CargoLock', 'Mecanismo LOCKED: caixa, tambor OPEN/LOCKED e lâmpadas', 'equipment', b_trava, F('estacao2', 'trava', ['Trava_caixa', 'Trava_tambor', 'txt_OPEN', 'txt_LOCKED', 'Trava_luz_off', 'Trava_luz_verm', 'Trava_luz_verde'], [2, 3, 4]), tex=1024, front='-x', gt=True, orig='centro da caixa da trava', refs=['VHS-02C', 'REF-008-Q3'], tags=['Lock', 'StateDisplay'], use='Mostrador físico do estado da carga. Precisa ser lido em três tempos: OPEN, mudança, LOCKED.')


def b_mosq(col):
    b, g, l = estacao2.mosquetao_trava(col); g.location = estacao2.PORTA_MQ; l.location = V(estacao2.PORTA_MQ) + V((0, -.12, 0)); return dict(parts=dict(Body=[b], Gate=[g], Sleeve=[l]), origin=(0, 0, 0), pivots=dict(Gate=estacao2.PORTA_MQ, Sleeve=tuple(l.location)), attach=dict(Eye=(0, 0, 0), HookSeat=(0, -.72, 0), GateTip=(0, -.60, -.184)), coll=[((0, -.36, 0), (.15, 1.0, .44))], motion=dict(Gate=('rotate', (1, 0, 0), 0, -34), Sleeve=('slide', (0, -1, 0), 0, .28)), show=[dict(pose=dict(Sleeve=.28)), dict(pose=dict(Gate=-34), hide=['Sleeve'])], notes=['Ordem de travar: Gate fecha, Sleeve corre 0,28 stud e gira 137 graus sobre o próprio eixo.', 'Sleeve é filha de Gate: ao abrir a portinhola, a luva vai junto.'])


rec('UPT-EQP-004', 'LockCarabiner', 'Mosquetão de trava, três peças móveis', 'equipment', b_mosq, F('estacao2', 'mosquetao_trava', ['Mosq_trava', 'Mosq_portinhola', 'Mosq_luva'], [2, 4]), tex=512, front='-y', gt=True, orig='centro do olhal', refs=['VHS-02C', 'VHS-04C', 'REF-008-Q3'], tags=['Anchor', 'Lock'], use='Segura a argola da caixa ou a argola do cinto. É a peça que faz o clique.')


def b_mosq_p(col): o = adereco.mosquetao(col, 'Mosquetao', 1.0); return dict(parts=dict(Carabiner=[o]), origin=(0, 0, 0), attach=dict(Top=(0, 0, .25), Bottom=(0, 0, -.24)), coll=[((0, 0, 0), (.36, .10, .60))])


rec('UPT-EQP-005', 'CarabinerSmall', 'Mosquetão pessoal', 'equipment', b_mosq_p, F('adereco', 'mosquetao', ['Mosquetao', 'Mosq_visitante', 'Mosq_plataforma', 'Mosq_mara'], [1, 2, 3, 4]), tex=256, front='-y', gt=True, orig='centro', refs=['VHS-01A', 'REF-008-Q3'], tags=['Anchor'], use='Ponta da linha pessoal, presa no corrimão ou nas argolas.')


def b_vara(col):
    o, h = estacao2.vara(col); return dict(parts=dict(Pole=[o], Hook=[h]), origin=(0, 0, 0), pivots=dict(Hook=(0, 0, 0)), attach=dict(HookSeat=estacao2.GANCHO_VARA, GripFront=(0, 0, -1.95), GripRear=(0, 0, -3.6), Trigger=(0, -.12, -2.95), TetherTail=(0, 0, -4.38)), coll=[((0, 0, -2.15), (.17, .17, 4.3))], motion=dict(Hook=('slide', (0, 0, -1), 0, .34)), notes=['Hook sai 0,34 stud quando o gatilho é puxado; o modelo está com o gancho para fora.'])


rec('UPT-EQP-006', 'RecoveryHookPole', 'Gancho gravitacional: vara de resgate com gancho retrátil', 'equipment', b_vara, F('estacao2', 'vara', ['Vara', 'Vara_gancho'], [2]), tex=1024, front='-y', gt=True, orig='ponta da vara', refs=['VHS-02B', 'REF-009-Q1'], tags=['Tool', 'CargoRecovery'], use='Recupera a carga que subiu para a rede. É o gancho que existe nos filmes; não dispara nem puxa o jogador.', notes=['Os filmes não têm um lançador de gancho estilo grapple. Se GT-006 pedir um, precisa ser modelado do zero.'])


def b_rack(col):
    c = estacao2.rack(col); r = RACK; m = mm(); return dict(parts=dict(Frame=usa(col, 'Rack', 'Placas_rack') + [o for o in col.objects if 'gt_texto' in o and not o.parent], Reel=[c]), origin=(r.x, r.y, 0), pivots=dict(Reel=tuple(c.location)), attach=dict(PoleCradleTop=(r.x - .40, r.y, 4.35), PoleCradleBottom=(r.x - .40, r.y, 1.6), TetherOut=(r.x - .02, r.y + .32, 1.0)), coll=[((r.x, r.y, 2.95), (.6, .7, 5.9)), ((r.x - .02, r.y, .75), (.78, .60, .78))])


rec('UPT-EQP-007', 'RecoveryRack', 'Suporte do gancho com carretel de catraca', 'equipment', b_rack, F('estacao2', 'rack + carretel', ['Rack', 'Carretel', 'Placas_rack'], [2]), tex=1024, front='-x', gt=True, refs=['VHS-02B', 'REF-005'], tags=['Station', 'Animatable'], use='Lugar fixo da vara na central. O carretel gira enquanto o cabo sai.', motion=dict(Reel=('rotate', (0, 1, 0), 0, 360)))


def b_visit(col):
    praca4.estacao_visitante(col); x = TRILHO_X; m = mats(); L = Lote(); L.cil((x, -5.0, TRILHO_Z), (x, 0, TRILHO_Z), .10, m['cobre'], 12); L.cil((x, -5.0, 1.45), (x, 0, 1.45), .05, m['cobre'], 8)
    for y in (-5.0, -1.9 + .02): L.cil((x, y, 0), (x, y, 2.86), .085, m['petro'], 10); L.torno([(.24, 0), (.24, .08), (.12, .18)], m['ferro'], Tr(x, y, .04), 12); L.torno([(.09, -.10), (.15, -.08), (.15, .08), (.09, .10)], m['latao'], Tr(x, y, 2.72), 12); L.caixa((x, y, 1.7), (.18, .18, .5), m['haz'], b=.02)
    q = L.objeto('Trecho', col); ob = col.objects['Estacao_visitante']; p = solta_partes(ob, lambda c, s: 0 if (c - ARG_F).length < .5 else None, ['ArgF'], col); bpy.data.objects.remove(p['ArgF'])
    return dict(parts=dict(Station=[ob] + [o for o in col.objects if 'gt_texto' in o], Rail=[q]), origin=(x, -2.5, 0), attach=dict(VisitorHook=tuple(GANCHO4), LineLock1=(x - .13, -3.25, 2.58), LineLock2=(x - .13, -4.05, 2.58)), coll=[((x, -2.5, 3.0), (.22, 5.0, .22)), ((x, -2.5, 1.45), (.12, 5.0, .12)), ((x, -5.0, 1.45), (.3, .3, 2.9)), ((x, -1.88, 1.45), (.3, .3, 2.9))])


rec('UPT-EQP-008', 'VisitorAnchorStation', 'Estação de ancoragem do visitante no corrimão', 'equipment', b_visit, F('praca4', 'estacao_visitante', ['Estacao_visitante', 'txt_VISITOR LINE'], [4]), tex=1024, front='-x', gt=True, refs=['VHS-04C', 'REF-004-Q3'], tags=['AnchorStation', 'Tutorial'], use='Primeira ancoragem do jogador: pega a trava no gancho e prende no trilho.', notes=['O trecho de corrimão veio de cenario.rua(), encurtado para 5 studs.'])


def b_desl(col):
    o = adereco.carrinho(col); m = mats(); L = Lote(); L.caixa((0, 0, 0), (.30, .34, .30), m['cobre'], b=.05); L.caixa((-.155, 0, 0), (.03, .22, .18), m['verm'], b=.01); L.cil((-.02, 0, .12), (-.02, 0, .22), .06, m['aco'], 10); v = L.objeto('Deslizador_visitante', col); v.location = (0, 1.0, 0); c = estacao2.carro_piso(col, 'Carro'); c.location = (0, 2.0, 0); f = estacao2.pinca(col, 'Pinca'); f.location = (0, 3.0, 0)
    return dict(parts=dict(RailSlider=[o], VisitorSlider=[v], FloorCar=[c], RailBrake=[f]), origin=(0, 0, 0), pivots=dict(VisitorSlider=(0, 1, 0), FloorCar=(0, 2, 0), RailBrake=(0, 3, 0)), attach=dict(RailSliderRing=(0, 0, .38), VisitorSliderPin=(-.02, 1, .20), FloorCarRing=(0, 2, .30)))


rec('UPT-EQP-009', 'LineSliders', 'Conjunto de deslizadores: corrimão, visitante, trilho de piso e freio', 'equipment', b_desl, F('adereco/estacao2/montar', 'carrinho, Deslizador_visitante, carro_piso, pinca', ['Deslizador', 'Deslizador_visitante', 'Carro_visitante', 'Pinca0'], [1, 2, 3, 4]), tex=512, front='-x', gt=True, orig='centro do RailSlider', refs=['VHS-01C', 'VHS-04C', 'REF-004-Q3'], tags=['Anchor', 'RailAttachment'], use='Peça que corre no trilho e prende a linha do personagem.', notes=['Quatro peças independentes espaçadas em 1 stud: separar depois de importar.'])


def b_cinto(col):
    a = adereco.cinto_visitante(col); b = adereco.cinto_visitante(col, 'Cinto_aberto'); b.data.shape_keys.key_blocks['abre3'].value = 1; b.location = (0, 0, -1.2)
    return dict(parts=dict(BeltClosed=[a], BeltOpen=[b]), origin=(0, 0, 0), pivots=dict(BeltOpen=(0, 0, -1.2)), attach=dict(FrontRing=(0, .74, -.02), BackHandle=(-.92, 0, .02)), coll=[((0, 0, 0), (1.9, 1.5, .42))], notes=['No filme o cinto abre por chave de forma. Aqui são dois estados em malhas separadas: trocar a visibilidade ou recriar com ossos.', 'Largura interna para tronco R15 de 1,66 x 1,12 stud: ajustar por acessório.'])


rec('UPT-EQP-010', 'VisitorBelt', 'Cinto de visitante (fechado e aberto)', 'equipment', b_cinto, F('adereco', 'cinto_visitante', ['Cinto_visitante'], [1, 2, 3, 4]), tex=512, front='+y', gt=True, orig='centro da cintura', refs=['VHS-01C', 'VHS-04C', 'REF-008-Q3'], tags=['Wearable', 'Anchor'], status='ADAPT', use='Equipamento inicial de ancoragem do jogador.')


def b_cinto_j(col):
    ci, cx, tb, ar = elenco4.fecho_june(col); p = V((0, .70, .02)); M = Tr(*p) @ Rz(-90) @ Matrix.Scale(.62, 4)
    cx.matrix_world = M; tb.matrix_world = M @ Tr(-.14, 0, .02); pt = tuple((M @ Tr(-.14, 0, .02)).translation)
    ar.matrix_world = Tr(0, .74, -.18); return dict(parts=dict(Belt=[ci], IndicatorCase=[cx], IndicatorDrum=[tb], Ring=[ar]), origin=(0, 0, 0), pivots=dict(IndicatorCase=tuple(p), IndicatorDrum=pt, Ring=(0, .74, -.18)), attach=dict(FrontRing=(0, .74, -.34)), coll=[((0, 0, 0), (1.9, 1.6, .5))], motion=dict(IndicatorDrum=('rotate', (1, 0, 0), 0, 180), Ring=('rotate', (1, 0, 0), 0, 70)), show=[dict(), dict(pose=dict(IndicatorDrum=180))], prevf=True)


rec('UPT-EQP-011', 'VisitorBeltIndicator', 'Cinto de visitante com mostrador OPEN/LOCKED', 'equipment', b_cinto_j, F('elenco4', 'fecho_june', ['Cinto_june', 'Fecho_june_caixa', 'Fecho_june_tambor', 'Argola_june'], [4]), tex=1024, front='+y', gt=True, orig='centro da cintura', refs=['VHS-04C', 'REF-009-Q2'], tags=['Wearable', 'StateDisplay'], status='ADAPT', use='Mostra no próprio personagem se a ancoragem está travada.')


def b_sola(col):
    m = mm(); obs = {}
    for l, x in (('Left', -.6), ('Right', .6)):
        L = Lote(); L.caixa((0, .10, -.40), (.68, 1.16, .05), m['aco'], b=.015); L.caixa((0, .22, -.20), (.63, .15, .40), m['cobre'], b=.03); L.caixa((0, -.42, -.27), (.62, .12, .26), m['cobre'], b=.03); L.caixa((.33 if l == 'Right' else -.33, .22, -.12), (.06, .20, .14), m['verm'], b=.015); o = L.objeto('Sola_aco', col); o.location = (x, 0, 0); obs['Sole' + l] = [o]
    return dict(parts=obs, origin=(0, 0, 0), pivots=dict(SoleLeft=(-.6, 0, 0), SoleRight=(.6, 0, 0)), attach=dict(LeftAnkle=(-.6, 0, 0), RightAnkle=(.6, 0, 0)))


rec('UPT-EQP-012', 'SteelSoles', 'Solas de aço (aderência nas placas da cidade)', 'equipment', b_sola, F('montar da cena 4', 'bloco Sola_aco', ['Sola_aco'], [2, 3, 4]), tex=256, front='+y', gt=True, orig='entre os tornozelos', refs=['VHS-02B', 'REF-009-Q2'], tags=['Wearable'], status='ADAPT', use='Equipamento inicial de aderência. Usar como acessório nos pés.')


def b_bolsa(col): o = elenco4.bolsa(col); return dict(parts=dict(Bag=[o]), origin=(0, 0, 0), attach=dict(StrapRing=(0, 0, 0)), coll=[((0, 0, -.62), (.86, .42, .58))])


rec('UPT-EQP-013', 'ShoulderBag', 'Bolsa de viagem pequena', 'equipment', b_bolsa, F('elenco4', 'bolsa', ['June_bolsa'], [4]), tex=512, front='-y', gt=True, orig='argola da alça', refs=['VHS-04A'], tags=['Wearable', 'Bag'], status='ADAPT', use='Única bolsa vestível dos filmes. Serve de base visual para a primeira bolsa de carga.', notes=['Não é uma mochila de carga: os filmes não têm nenhuma.'])


def b_cabos(col):
    f = adereco.fita(col); f.rotation_mode = 'XYZ'; a = bpy.data.objects.new('EloA', adereco.elo_malha(1.0, 0)); b = bpy.data.objects.new('EloB', adereco.elo_malha(1.0, 90)); c = bpy.data.objects.new('EloG', adereco.elo_malha(1.6, 0)); m = mats(); L = Lote(); L.cil((0, 0, 0), (0, 0, 1), .055, m['aco'], 8); d = L.objeto('Cabo_aco', col); [col.objects.link(o) for o in (a, b, c)]; a.location = (.6, 0, .5); b.location = (.6, 0, .645); c.location = (1.2, 0, .5); d.location = (1.8, 0, 0)
    return dict(parts=dict(StrapUnit=[f], ChainLinkA=[a], ChainLinkB=[b], ChainLinkLarge=[c], SteelCableUnit=[d]), origin=(0, 0, 0), pivots=dict(ChainLinkA=(.6, 0, .5), ChainLinkB=(.6, 0, .645), ChainLinkLarge=(1.2, 0, .5), SteelCableUnit=(1.8, 0, 0)), notes=['StrapUnit e SteelCableUnit medem 1 stud: esticar pelo comprimento.', 'Para cabos longos, preferir Beam ou RopeConstraint; os elos servem de textura e de detalhe perto da câmera.'])


rec('UPT-EQP-014', 'TetherParts', 'Partes de linha: fita, elos de corrente e cabo de aço', 'equipment', b_cabos, F('adereco', 'fita, elo_malha', ['Cinta', 'Elo_*', 'Cabo_aco'], [1, 2, 3, 4]), tex=256, front='-y', gt=True, orig='base da fita', refs=['VHS-01A', 'REF-008-Q3'], tags=['Tether'], use='Blocos de montar a linha entre o cinto e a argola.')


# ------------------------------------------------ central de entregas e esteira
def b_banc(col):
    estacao2.bancada(col); rolha(col, 'Caixote_rua'); c = BANC; o = col.objects['Bancada']; w = 2.7; z = c.z - .075
    def t(ce, s): i = round((ce.x - (c.x - w / 2 + .14)) / .22); return i if 0 <= i < 12 and abs(ce.z - z) < .02 and s.x < .2 and s.z < .2 and abs(ce.x - (c.x - w / 2 + .14 + i * .22)) < .02 else None
    p = solta_partes(o, t, [f'Roller{i + 1:02d}' for i in range(12)], col); piv = {k: (c.x - w / 2 + .14 + i * .22, c.y, z) for i, k in enumerate(p)}
    return dict(parts=dict(Frame=[o] + usa(col, 'Placas_bancada') + [q for q in col.objects if 'gt_texto' in q], **{k: [v] for k, v in p.items()}), origin=(c.x, c.y, PISO2), pivots=piv, motion={k: ('rotate', (0, 1, 0), 0, 360) for k in p}, show=[dict(), dict()], attach=dict(BoxSeat=tuple(CX_MESA), BeltStart=(c.x + w / 2, c.y, c.z), BeltEnd=(c.x - w / 2, c.y, c.z)), coll=[((c.x, c.y, c.z - .10), (2.7, 1.6, .24)), ((c.x, c.y - .80, c.z), (2.7, .14, .40)), ((c.x, c.y + .80, c.z), (2.7, .14, .40)), ((c.x, c.y, .75), (2.4, 1.25, .1))] + [((c.x + a * 1.21, c.y + b * .655, 1.0), (.18, .18, 1.9)) for a in (-1, 1) for b in (-1, 1)], notes=['Doze roletes separados: giram no próprio eixo.', 'A caixa anda sobre os roletes: usar um volume liso invisível com AssemblyLinearVelocity, não a colisão dos roletes.'])


rec('UPT-INF-001', 'DispatchConveyor', 'Central de entregas: bancada com esteira de roletes', 'infrastructure', b_banc, F('estacao2', 'bancada', ['Bancada', 'Placas_bancada', 'txt_PREPARE', 'txt_RING UP. TAG ON.'], [2, 3, 4]), tex=1024, front='-x', gt=True, refs=['VHS-02A', 'VHS-02B', 'REF-005'], tags=['Station', 'Animatable', 'Dispatch'], use='Onde a caixa ROOF 7 é preparada e etiquetada.')


def b_bandeja(col): o = estacao2.bandeja(col); y = TRAVA.y; return dict(parts=dict(Tray=[o]), origin=(0, 0, 0), attach=dict(BoxSeat=(0, 0, .515), LockMount=(0, 1.02, 1.315), CarabinerEye=(0, .32, 1.315)), coll=[((0, 0, -.06), (1.70, 1.38, .12)), ((-.81, 0, .06), (.1, 1.3, .28)), ((.81, 0, .06), (.1, 1.3, .28)), ((.02, y + .02, .58), (.32, .24, 1.2)), ((0, 1.9, -.18), (1.3, 3.0, .16))], motion=dict(Tray=('slide', (0, 1, 0), 0, 2.0)), show=[dict(), dict()], notes=['A bandeja desliza 2,0 studs para dentro da plataforma.', 'UPT-EQP-003 encaixa em LockMount e UPT-EQP-004 em CarabinerEye.'])


rec('UPT-INF-002', 'DispatchTray', 'Bandeja de carga deslizante com berço e coluna da trava', 'infrastructure', b_bandeja, F('estacao2', 'bandeja', ['Bandeja'], [2]), tex=512, front='-x', gt=True, orig='centro do tampo', refs=['VHS-02C', 'REF-005'], tags=['Station', 'Animatable', 'Dispatch'], use='Recebe a caixa, trava e entra na plataforma.')


def b_painel(col):
    v, a = estacao2.painel(col); p = PAINEL; o = col.objects['Painel']; T_ = solta_partes(o, lambda c, s: 0 if c.z + s.z / 2 > 5.3 else None, ['Canos'], col); bpy.data.objects.remove(T_['Canos'])
    return dict(parts=dict(Body=[o], Wheel=[v], Lever=[a]), origin=(p.x, p.y, 0), pivots=dict(Wheel=tuple(v.location), Lever=tuple(a.location)), attach=dict(LeverHandle=(p.x - .42, p.y - .25, 3.6), WheelHub=tuple(v.location)), coll=[((p.x, p.y, 1.25), (1.0, 2.7, 2.6)), ((p.x + .1, p.y, 3.8), (.6, 2.7, 2.5))], motion=dict(Lever=('rotate', (0, 1, 0), 0, -55), Wheel=('rotate', (1, 0, 0), 0, 360)), notes=['Os canos que subiam pela parede do galpão ficaram fora.'])


rec('UPT-INF-003', 'DispatchControlPanel', 'Painel mecânico da central: volante, manômetros e alavanca', 'infrastructure', b_painel, F('estacao2', 'painel', ['Painel', 'Volante', 'Alavanca_painel'], [2, 3, 4]), tex=1024, front='-x', gt=True, refs=['VHS-02C', 'REF-005'], tags=['Station', 'Animatable', 'Interactable'], use='Ponto de interação que chama a plataforma.')


def b_alav(col):
    o = adereco.alavanca(col); m = mats(); L = Lote(); a = V((0, 0, 3.05)); L.caixa((a.x + .02, a.y, 1.35), (.62, .95, 2.7), m['petro'], b=.08); L.caixa((a.x + .02, a.y, 2.78), (.74, 1.15, .22), m['cobre'], b=.05); L.caixa((a.x - .32, a.y, 1.9), (.04, .7, .9), m['creme'], b=.02); [L.caixa((a.x + s_ * .30, a.y, 3.02), (.10, 1.0, .36), m['latao'], b=.04) for s_ in (-1, 1)]; k = L.objeto('Console', col); o.location = a; o.rotation_mode = 'XYZ'; o.rotation_euler = (0, 0, math.pi / 2); t = [texto('UP', .26, m['tinta'], col, Tr(-.345, 0, 2.16) @ Rz(-90), prof=.004), texto('HOLD', .22, m['tinta'], col, Tr(-.345, 0, 1.62) @ Rz(-90), prof=.004)]
    return dict(parts=dict(Console=[k] + t, Lever=[o]), origin=(0, 0, 0), pivots=dict(Lever=tuple(a)), attach=dict(LeverHandle=(0, 0, 4.7)), motion=dict(Lever=('rotate', (0, 1, 0), 0, 35)), coll=[((0, 0, 1.45), (.75, 1.15, 2.9))])


rec('UPT-INF-004', 'LiftLeverConsole', 'Console de alavanca UP / HOLD', 'infrastructure', b_alav, F('adereco/cenario', 'alavanca, estacao (console)', ['Alavanca'], ['V1', 'V2']), tex=512, front='-x', gt=True, refs=['REF-005', 'REF-006'], tags=['Interactable', 'Animatable'], use='Acionamento simples de máquina. Veio do primeiro corte (V1/V2).', notes=['Peça da versão V1/V2 do filme, anterior às fitas numeradas.'])


# ------------------------------------------------ corrimãos, argolas
def poste_rua(L, m, y, x=0): L.cil((x, y, 0), (x, y, 2.86), .085, m['petro'], 10); L.torno([(.24, 0), (.24, .08), (.12, .18)], m['ferro'], Tr(x, y, .04), 12); L.torno([(.09, -.10), (.15, -.08), (.15, .08), (.09, .10)], m['latao'], Tr(x, y, 2.72), 12); L.caixa((x, y, 1.7), (.18, .18, .5), m['haz'], b=.02)


def b_rail(col):
    m = mats(); L = Lote(); L.cil((0, 0, 3), (0, 4, 3), .10, m['cobre'], 12); L.cil((0, 0, 1.45), (0, 4, 1.45), .05, m['cobre'], 8); t = L.objeto('Trilho', col); L = Lote(); poste_rua(L, m, 0); p = L.objeto('Poste', col); L = Lote(); L.esfera((0, 4, 3), .15, m['latao'], 10, 7); L.esfera((0, 4, 1.45), .09, m['latao'], 8, 6); e = L.objeto('Ponta', col)
    return dict(parts=dict(Rail=[t], Post=[p], EndCap=[e]), origin=(0, 0, 0), pivots=dict(EndCap=(0, 4, 3)), attach=dict(RailStart=(0, 0, 3), RailEnd=(0, 4, 3), GripPoint=(0, 2, 3)), coll=[((0, 2, 3), (.22, 4, .22)), ((0, 2, 1.45), (.12, 4, .12)), ((0, 0, 1.45), (.24, .24, 2.9))], notes=['Repetir a cada 4 studs no eixo Z do Roblox. EndCap só na última peça.', 'Altura da mão: 3,0 studs, medida no avatar R15 dos filmes.'])


rec('UPT-INF-010', 'SafetyRailStreet4', 'Corrimão de segurança da rua, módulo de 4 studs', 'infrastructure', b_rail, F('cenario/chegada', 'rua, redes_chegada', ['Rua', 'Corrimao_chegada'], [1, 2, 3, 4]), tex=512, front='-x', gt=True, orig='base do poste', refs=['VHS-01B', 'VHS-01C', 'REF-004-Q3', 'REF-001-Q3'], tags=['AnchorRail', 'Modular', 'Traversal'], use='Trilho que o jogador segura durante a inversão.')


def b_guarda(col):
    m = mats(); L = Lote(); alto3.guarda(L, (0, 0, 0), (0, 4.5, 0), 3, m); o = L.objeto('Guarda', col); p = solta_partes(o, lambda c, s: 0 if c.y > 4.3 and s.y < .4 else None, ['Fim'], col)
    return dict(parts=dict(Rail=[o], EndPost=[p['Fim']]), origin=(0, 0, 0), pivots=dict(EndPost=(0, 4.5, 0)), attach=dict(Ring1=(0, .75, 1.72), Ring2=(0, 2.25, 1.72), Ring3=(0, 3.75, 1.72), RailEnd=(0, 4.5, 2.05)), coll=[((0, 2.25, 1.05), (.2, 4.5, 2.1))], notes=['Repetir a cada 4,5 studs. EndPost só na última peça.', 'Colisão única: barreira fina que não deixa o avatar atravessar.'])


rec('UPT-INF-011', 'GuardRailUpper45', 'Guarda-corpo do bairro alto com anéis de ancoragem, módulo de 4,5 studs', 'infrastructure', b_guarda, F('alto3', 'guarda', ['Doca', 'Passarela_norte', 'Varanda', 'Praca4_guarda'], [3, 4]), tex=512, front='-x', gt=True, orig='base do primeiro poste', refs=['VHS-03A', 'REF-004-Q3', 'REF-001-Q2'], tags=['AnchorRail', 'Modular'], use='Passarelas, varandas e docas.')


def b_argolas(col):
    m = mats(); P = {}
    for i, (n, f) in enumerate((('TableRing', lambda L: chegada.argola(L, (0, 0, 0), m)), ('CounterRing', lambda L: praca4.argola4(L, (0, 0, 0), m)), ('FloorRing', lambda L: praca4.argola_piso(L, 0, 0, 0, m)))):
        L = Lote(); f(L); o = L.objeto(n, col); o.location = (i * 1.0, 0, 0); P[n] = [o]
    L = Lote(); d = V((0, 0, .015)); L.caixa(d, (.20, .30, .035), m['latao'], b=.01); [L.cil((0, s * .11, .03), (0, s * .11, .05), .024, m['aco'], 6) for s in (-1, 1)]; L.tubo([(0, .17 * math.cos(t), .15 + .17 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 25)[:-1]], .030, m['aco'], 8, True); o = L.objeto('BarRing', col); o.location = (3, 0, 0); P['BarRing'] = [o]
    return dict(parts=P, origin=(0, 0, 0), pivots={n: (i, 0, 0) for i, n in enumerate(P)}, attach=dict(TableRingCenter=(0, 0, .206), CounterRingCenter=(1, 0, .10), FloorRingCenter=(2, 0, .15), BarRingCenter=(3, 0, .15)), notes=['Quatro anéis independentes espaçados em 1 stud: separar depois de importar.'])


rec('UPT-INF-012', 'AnchorRings', 'Anéis de ancoragem: mesa, balcão, piso e barra', 'infrastructure', b_argolas, F('chegada/praca4', 'argola, argola4, argola_piso, estacao_visitante', ['Mesa_alta', 'Quiosque', 'Praca4_piso', 'Estacao_visitante'], [1, 2, 3, 4]), tex=512, front='-y', gt=True, orig='centro da TableRing', refs=['VHS-01A', 'VHS-04C', 'REF-008-Q3'], tags=['Anchor', 'AnchorPoint'], use='Pontos de prender linha, caneca, caixa e jogador.')


# ------------------------------------------------ relógios
def p_relogio(col, P, corpo, c, nomes, eixo): bpy.context.view_layer.update(); return dict(motion={n: ('rotate', eixo, 0, 360) for n in nomes}, show=[dict(pose=dict(HandHour=172.5, HandMinute=270, HandSecond=60)), dict(pose=dict(HandHour=180, HandMinute=0, HandSecond=0))], prevf=True, parts={corpo[0]: corpo[1], **{n: [o] for n, o in zip(nomes, P)}}, pivots={n: tuple(o.matrix_world.translation) for n, o in zip(nomes, P)})


def b_rel1(col):
    P = adereco.relogio(col); bpy.context.view_layer.update(); c = RELOGIO; d = p_relogio(col, P, ('Clock', [col.objects['Relogio']] + [o for o in col.objects if 'gt_texto' in o]), c, ('HandHour', 'HandMinute', 'HandSecond'), (0, 1, 0)); d.update(origin=tuple(c), attach=dict(Hub=tuple(c)), coll=[(tuple(c + V((0, .05, 0))), (5.4, .9, 5.4))], notes=['Os três ponteiros partem de 12h.', 'O ponteiro dos segundos faz a contagem para as 18h.']); return d


rec('UPT-INF-020', 'StationTowerClock', 'Relógio grande da estação, com números e três ponteiros', 'infrastructure', b_rel1, F('adereco', 'relogio', ['Relogio', 'Rel_1..12', 'Ponteiro_h', 'Ponteiro_m', 'Ponteiro_s'], [1, 2, 3, 4]), tex=1024, front='-y', gt=True, orig='centro do mostrador', refs=['VHS-04B', 'VHS-01B', 'REF-002-Q4', 'REF-005'], tags=['Clock', 'Animatable'], use='Relógio mestre da cidade: lê o ciclo de gravidade do servidor.')


def b_rel2(col):
    P = chegada.relogio_rua(col); p = REL_RUA; d = p_relogio(col, P, ('Clock', [col.objects['Relogio_rua']]), p, ('HandHour', 'HandMinute', 'HandSecond'), (0, 1, 0)); d.update(origin=(p.x, p.y, 0), attach=dict(Hub=tuple(p)), coll=[((p.x, p.y, 2.75), (.5, .5, 5.5)), (tuple(p), (2.3, .7, 2.3))], notes=['O mostrador existe dos dois lados; os ponteiros só do lado da frente. Duplicar os três para o verso.']); return d


rec('UPT-INF-021', 'StreetPostClock', 'Relógio público de poste', 'infrastructure', b_rel2, F('chegada', 'relogio_rua', ['Relogio_rua', 'RuaP_h', 'RuaP_m', 'RuaP_s'], [1, 2, 3, 4]), tex=1024, front='-y', gt=True, refs=['VHS-01B', 'REF-002-Q4'], tags=['Clock', 'Animatable'], use='Relógio de rua lido por quem anda na avenida.')


def b_rel3(col):
    P = praca4.relogio_cafe(col); p = REL4; d = p_relogio(col, P, ('Clock', [col.objects['Relogio_cafe']]), p, ('HandHour', 'HandMinute', 'HandSecond'), (1, 0, 0)); d.update(origin=tuple(p), attach=dict(Hub=tuple(p), CeilingMount=(p.x + .10, p.y, 7.66)), coll=[(tuple(p), (.45, 1.4, 1.4))]); return d


rec('UPT-INF-022', 'HangingCafeClock', 'Relógio pendurado do café', 'infrastructure', b_rel3, F('praca4', 'relogio_cafe', ['Relogio_cafe', 'CafeP_h', 'CafeP_m', 'CafeP_s'], [4]), tex=512, front='-x', gt=True, orig='centro do mostrador', refs=['VHS-04B', 'REF-002-Q4'], tags=['Clock', 'Animatable'], use='Relógio de interior ou de toldo.')


def b_rel4(col):
    m = mats(); R_ = Lote(); c = REL_EST; esm = estacao2.esm; R_.M = Tr(*c) @ Rz(-90) @ Rx(90); R_.torno([(1e-3, .02), (.72, .02), (.75, .0)], esm('creme'), n=36, tampa=False); R_.torno([(.74, 0), (.74, .10), (.80, .15), (.88, .13), (.92, .05), (.92, -.14)], m['cobre'], n=40, tampa=False)
    for i in range(12): R_.M = Tr(*c) @ Rz(-90) @ Ry(30 * i); R_.caixa((0, -.035, .60), (.09 if i % 3 == 0 else .05, .02, .20 if i % 3 == 0 else .13), m['tinta'], b=.004)
    R_.M = Matrix(); o = R_.objeto('Relogio_estacao', col); P = []
    for n, h, w, mt, dx in (('Est_h', .38, .085, 'tinta', -.05), ('Est_m', .58, .055, 'tinta', -.07), ('Est_s', .62, .025, 'verm', -.09)): G = Lote(); G.caixa((0, 0, h / 2 - .05), (.02, w, h + .10), m[mt], b=.006); q = G.objeto(n, col); q.location = c + V((dx, 0, 0)); P.append(q)
    bpy.context.view_layer.update(); d = p_relogio(col, P, ('Clock', [o]), c, ('HandHour', 'HandMinute', 'HandSecond'), (1, 0, 0)); d.update(origin=tuple(c), attach=dict(Hub=tuple(c)), coll=[(tuple(c), (.35, 1.86, 1.86))]); return d


rec('UPT-INF-023', 'DispatchWallClock', 'Relógio de parede da central de entregas', 'infrastructure', b_rel4, F('estacao2', 'estacao2 (bloco relógio da estação)', ['Relogio_estacao', 'Est_h', 'Est_m', 'Est_s'], [2, 3, 4]), tex=512, front='-x', gt=True, orig='centro do mostrador', refs=['VHS-02A', 'REF-005'], tags=['Clock', 'Animatable'], use='Relógio visível ao preparar a caixa.')


# ------------------------------------------------ placas
def b_abas(col):
    ab = adereco.placa_viva(col, 0, 60, 1); bpy.context.view_layer.update(); p = PLACA; N = ('FlapWelcome', 'FlapUptown', 'FlapGravityUp', 'FlapSeconds'); P = {n: [q] for n, (q, _, _) in zip(N, ab)}
    return dict(parts=dict(Board=[col.objects['Placa']], **P), origin=tuple(p), pivots={n: tuple(P[n][0].matrix_world.translation) for n in N}, attach=dict(TopRow=(p.x, p.y - .32, p.z + .62), BottomRow=(p.x, p.y - .32, p.z - .62)), coll=[((p.x, p.y + .05, p.z), (9.6, .7, 3.4))], peso=dict(Board=.6), motion={n: ('rotate', (1, 0, 0), 0, 90) for n in N}, show=[dict(hide=['FlapGravityUp', 'FlapSeconds']), dict(hide=['FlapWelcome', 'FlapUptown'])], prevf=True, notes=['Cada linha tem duas fileiras de 12 abas. Girar 90 graus esconde a linha durante a troca.', 'FlapWelcome e FlapGravityUp ocupam a linha de cima; FlapUptown e FlapSeconds a de baixo: deixar visível um par.', 'Para contagem ao vivo usar SurfaceGui em TopRow e BottomRow, com a aba lisa atrás.'])


rec('UPT-INF-030', 'GravityFlipBoard', 'Painel de abas da estação: WELCOME TO UPTOWN / GRAVITY UP 60 SECONDS', 'infrastructure', b_abas, F('adereco', 'placa_viva', ['Placa', 'Aba_0..n'], [1, 2, 4]), tex=1024, front='-y', gt=True, orig='centro do painel', refs=['VHS-01B', 'VHS-04B', 'REF-002-Q4'], tags=['Sign', 'Animatable', 'GravityCycle'], use='Aviso público do ciclo. Os textos dos segundos devem vir do relógio do servidor.')


def b_abas3(col):
    ab = alto3.placa_contagem(col, 0, 8, 1); bpy.context.view_layer.update(); o = col.objects['Placa3']; N = ('FlapReturns', 'FlapDown', 'FlapWatch', 'FlapSeconds'); P = {n: [q] for n, (q, _, _) in zip(N, ab)}; c = o.matrix_world.translation.copy()
    return dict(parts=dict(Board=[o], **P), origin=tuple(c), pivots={n: tuple(P[n][0].matrix_world.translation) for n in N}, coll=[(tuple(c), (.6, 5.2, 2.3))], attach=dict(TopRow=tuple(c + V((.26, 0, .48))), BottomRow=tuple(c + V((.26, 0, -.48)))), peso=dict(Board=.6), motion={n: ('rotate', (0, 1, 0), 0, 90) for n in N}, show=[dict(hide=['FlapDown', 'FlapWatch']), dict(hide=['FlapReturns', 'FlapSeconds'])], prevf=True, notes=['FlapReturns/FlapSeconds antes do retorno; FlapDown/FlapWatch depois.', 'Mesma mecânica de UPT-INF-030.'])


rec('UPT-INF-031', 'GravityReturnBoard', 'Painel de contagem do retorno: GRAVITY RETURNS IN 08 SECONDS', 'infrastructure', b_abas3, F('alto3', 'placa_contagem', ['Placa3', 'Aba3_0..n'], [3]), tex=1024, front='+x', gt=True, orig='centro do painel', refs=['VHS-03A', 'REF-002-Q4'], tags=['Sign', 'Animatable', 'GravityCycle'], use='Aviso do fim da janela de gravidade invertida.')


def grade_placas(itens, larg):
    x = z = alt = 0; r = []
    for it in itens:
        if x and x + it[1] > larg: x = 0; z += alt + .35; alt = 0
        r.append((x + it[1] / 2, z + it[2] / 2)); x += it[1] + .35; alt = max(alt, it[2])
    return r


def b_placas(col):
    esm = estacao2.placa_esm; P = {}; piv = {}
    itens = (('SignPrepare', 1.35, .62, (('PREPARE', .20, .12), ('RING UP. TAG ON.', .12, -.13)), 'petro', 'petro'), ('SignClipFirst', 1.0, 1.0, (('CLIP', .28, .24), ('FIRST', .24, -.02), ('THEN CARGO', .13, -.29)), 'verm', 'petro'), ('SignListen', 1.5, .74, (('LISTEN FOR', .17, .16), ('THE CLICK', .21, -.13)), 'petro', 'petro'), ('SignRecoveryHook', 1.15, .72, (('RECOVERY', .19, .14), ('HOOK', .24, -.13)), 'verm', 'petro'), ('SignLockBefore', 1.5, .8, (('LOCK', .30, .17), ('BEFORE 6:01', .18, -.18)), 'verm', 'petro'), ('SignClipInBefore', 1.75, 1.25, (('CLIP IN', .34, .24), ('BEFORE YOU GO', .155, -.27)), 'petro', 'verm'), ('SignRoof7Deliveries', 2.3, 1.5, (('ROOF 7', .46, .28), ('DELIVERIES', .24, -.32)), 'creme', 'verm'))
    for (n, w, h, li, fu, bo), (x, z) in zip(itens, grade_placas(itens, 5.6)):
        L = Lote(); a = set(col.objects); esm(L, col, None, w, h, li, fu, M=Tr(x, 0, z), borda=bo); o = L.objeto(n, col); P[n] = [o] + [q for q in col.objects if q not in a and q is not o]; piv[n] = (x, 0, z)
    return dict(parts=P, origin=(0, 0, 0), pivots=piv, notes=['Sete placas independentes numa folha só (uma textura para todas): separar depois de importar.', 'Os textos fazem parte da textura. Para traduzir, trocar por SurfaceGui sobre a placa lisa.'])


rec('UPT-INF-032', 'StationSignsA', 'Placas esmaltadas de instrução (7 peças)', 'infrastructure', b_placas, F('estacao2/alto3', 'placa_esm', ['Placas_bancada', 'Avisos', 'Placas_rack', 'Placas_doca', 'Roof7_placas'], [2, 3, 4]), tex=1024, front='-y', gt=True, orig='canto inferior esquerdo da folha', refs=['VHS-02A', 'VHS-02B', 'VHS-03B', 'REF-005'], tags=['Sign'], use='Ensinam o circuito sem interface: preparar, prender, ouvir o clique, travar.')


def b_placas2(col):
    esm = estacao2.placa_esm; P = {}; piv = {}; m = mats(); cob = emissor('letreiro', '#ffdf9e', 1.7)
    itens = (('SignVerticalDeliveries', 3.1, 2.5, (('VERTICAL DELIVERIES', .30, .92), ('ROOF 3   17:20', .27, .42), ('ROOF 5   17:40', .27, .04), ('ROOF 7   18:00', .27, -.34), ('RINGS CLOSED BY 17:59', .20, -.86)), 'creme', None, 'petro'), ('SignCargoLift2', 5.4, 1.0, (('CARGO LIFT 2', .60, .0),), 'petro', cob, 'petro'), ('SignLift2Roof7', 3.6, .62, (('LIFT 2   ROOF 7', .32, 0),), 'petro', None, 'petro'), ('SignNetZone', 2.4, .8, (('NET ZONE', .34, .0),), 'verm', None, 'petro'), ('SignMarketStairs', 3.2, .8, (('MARKET  STAIRS', .28, .0),), 'petro', None, 'petro'), ('SignLookout', 2.2, .66, (('LOOKOUT', .34, .0),), 'petro', None, 'petro'))
    for (n, w, h, li, fu, ti, bo), (x, z) in zip(itens, grade_placas(itens, 9.0)):
        L = Lote(); a = set(col.objects); esm(L, col, None, w, h, li, fu, tinta=ti, M=Tr(x, 0, z), borda=bo); o = L.objeto(n, col); P[n] = [o] + [q for q in col.objects if q not in a and q is not o]; piv[n] = (x, 0, z)
    return dict(parts=P, origin=(0, 0, 0), pivots=piv, notes=['Seis placas independentes numa folha só (uma textura para todas): separar depois de importar.', 'CARGO LIFT 2 acende no filme: a textura traz o mapa Emissive.'])


rec('UPT-INF-033', 'StationSignsB', 'Placas grandes de orientação (6 peças)', 'infrastructure', b_placas2, F('estacao2/alto3', 'placa_esm', ['Avisos', 'Placa_carga', 'Placas_norte', 'Placa_varanda'], [2, 3, 4]), tex=1024, front='-y', gt=True, orig='canto inferior esquerdo da folha', refs=['VHS-02C', 'VHS-04B', 'REF-005'], tags=['Sign'], use='Horários e direções da estação e do bairro alto.')


def b_poste_h(col):
    estacao2.suporte_filmadora(col); p = V((CAMF.x - .55, CAMF.y, 0)); ob = col.objects['Poste_horarios']; q = solta_partes(ob, lambda c, s: 0 if abs(c.z - 3.74) < .16 and (s.x < .6 or s.y > .3) and abs(c.z - 3.74) < .1 and c.x > p.x + .05 else None, ['Braco'], col); bpy.data.objects.remove(q['Braco'])
    return dict(parts=dict(Post=[ob], Sign=usa(col, 'Placa_horarios') + [o for o in col.objects if 'gt_texto' in o]), origin=tuple(p), pivots=dict(Sign=(p.x - .55, p.y - .16, 5.0)), coll=[((p.x, p.y, 2.9), (.3, .3, 5.8)), ((p.x - .55, p.y - .16, 5.0), (1.9, .12, 1.5))], notes=['O braço que segurava a filmadora foi retirado.'])


rec('UPT-INF-034', 'DeliverySchedulePost', 'Poste com o quadro VERTICAL DELIVERIES', 'infrastructure', b_poste_h, F('estacao2', 'suporte_filmadora', ['Poste_horarios', 'Placa_horarios'], [2, 3, 4]), tex=1024, front='-y', gt=True, refs=['VHS-04B', 'REF-005'], tags=['Sign', 'Station'], use='Quadro de entregas do dia, na boca da estação.')


def b_clip(col):
    m = mats(); P = Lote(); P.caixa((0, 0, 0), (.05, 1.25, .62), m['petro'], b=.02); o = P.objeto('Plaquinha', col); t = [texto('CLIP IN', .34, m['giz'], col, Tr(s * .035, 0, 0) @ Rz(g), larg=1.05, prof=.004) for s, g in ((-1, -90), (1, 90))]; return dict(parts=dict(Sign=[o] + t), origin=(0, 0, 0), notes=['No filme o texto existe só na face oeste; aqui está nas duas.'])


rec('UPT-INF-035', 'ClipInRailSign', 'Plaquinha CLIP IN do corrimão', 'infrastructure', b_clip, F('cenario', 'rua', ['Plaquinha', 'txt_CLIP IN'], [1, 2, 3, 4]), tex=256, front='-x', gt=True, orig='centro da placa', refs=['VHS-01B', 'REF-001-Q3'], tags=['Sign'], use='Prende no corrimão da rua, a 2,28 studs do chão.')
