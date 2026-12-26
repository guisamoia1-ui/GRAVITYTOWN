# gt_recipes_transport.py: plataformas, travas, gaiolas, cestos, engrenagens e contrapesos.
from gt_lote import *
R, rec = lote()


def b_lift(col):
    p, b = estacao2.plataforma2(col); b.location = (-2.42, -.62, 1.35); return dict(parts=dict(Platform=[p], PassengerBar=[b]), origin=(0, 0, 0), pivots=dict(PassengerBar=(-2.42, -.62, 1.35)), motion=dict(PassengerBar=('rotate', (1, 0, 0), 0, 84)), attach=dict(PassengerAnchor=tuple(ANCORA), GuideWest=(-2.9, 2.4, .1), GuideEast=(2.9, 2.4, .1), CableWest=(-1.1, 2.35, 6.9), CableEast=(1.1, 2.35, 6.9), PassengerSpot=(-1.4, .6, .17), CargoTray=(-.97, -2.42, .4)), coll=[((0, 0, -.03), (5.06, 5.06, .40)), ((1.2, -2.42, 1.2), (2.44, .15, 2.1)), ((-2.17, -2.42, 1.2), (.5, .15, 2.1)), ((2.42, -.16, 1.2), (.15, 4.5, 2.1)), ((-2.42, -1.52, 1.2), (.15, 1.8, 2.1)), ((-2.42, 1.94, 1.2), (.15, .32, 2.1)), ((0, 2.35, 3.2), (5.6, .34, 6.2))])


rec('UPT-TRN-001', 'CargoLift2', 'Plataforma CARGO LIFT 2 com passageiro e barra', 'transport', b_lift, F('estacao2', 'plataforma2', ['Plataforma', 'Plat_barra', 'Carga0..3', 'Carga_macia', 'Plat_placa', 'Plataforma_luz', 'Plat_txt'], [2, 3, 4]), tile=True, leve=False, status='READY', front='-y', orig='centro do piso da plataforma (piso 0,17 acima)', refs=['VHS-02C', 'VHS-03A', 'REF-004-Q1'], tags=['Transport', 'Animatable'], use='Elevador de carga da central até a doca da ROOF 7. A posição pertence ao servidor.', notes=['Caixotes entram pela lista de encaixes: dá para tirar ou trocar.', 'Trilho, cabos e roldanas ficam em DispatchHall e LiftTower.'])


def b_lift1(col): p = adereco.plataforma(col); return dict(parts=dict(Platform=[p]), origin=(0, 0, 0), attach=dict(BoxHook=tuple(ENGATE)), coll=[((0, 0, -.02), (5.06, 5.06, .38)), ((0, 2.35, 1.7), (5.6, .34, 3.4))])


rec('UPT-TRN-002', 'CargoLiftOpen', 'Plataforma de carga aberta (primeiro desenho do LIFT 2)', 'transport', b_lift1, F('adereco', 'plataforma', ['Plataforma', 'Carga0..5', 'Carga_macia', 'Plataforma_luz'], [1]), tile=True, leve=False, front='-y', orig='centro do piso', refs=['VHS-01C'], tags=['Transport'], use='Variante só de carga, sem guarda-corpo de passageiro.', notes=['Foi substituída por CargoLift2 a partir da Fita 02. Tem o gancho em U que segura a caixa pelo lado de fora.'])


def b_garra(col):
    g = estacao2.garra(col, 'Garra'); t = adereco.trava_plataforma(col); t.location = (1.6, 0, 0); s = adereco.trinco_suporte(col); s.location = (3.0, 0, 0)
    return dict(parts=dict(FloorClaw=[g], LatchLever=[t], CargoLatch=[s]), origin=(0, 0, 0), pivots=dict(LatchLever=(1.6, 0, 0), CargoLatch=(3.0, 0, 0)), motion=dict(FloorClaw=('rotate', (0, -1, 0), 0, 58), LatchLever=('rotate', (0, 1, 0), 0, 60), CargoLatch=('rotate', (0, -1, 0), 0, 60)))


rec('UPT-TRN-003', 'PlatformLatches', 'Travas de plataforma: garra de chão, alavanca e trinco de carga', 'transport', b_garra, F('estacao2/adereco', 'garra, trava_plataforma, trinco_suporte', ['Garra0', 'Garra1', 'Trava_plataforma', 'Trinco'], [1, 2]), tex=512, front='-y', orig='eixo da garra de chão', refs=['VHS-02C', 'REF-008-Q3'], tags=['Lock', 'Animatable'], use='Seguram a plataforma e a carga antes da subida.', notes=['Três peças independentes espaçadas: separar depois de importar.'])


def b_doca(col):
    c, t, al, G = alto3.trava_doca(col); t.location = (-.14, 0, .02); al.location = (0, -.47, .16); al.rotation_mode = 'XYZ'; al.rotation_euler = (0, 0, math.radians(90)); g = -GIRO_TR; ax = Rz(g).to_3x3() @ V((0, 1, 0)); P = dict(Case=[c], Drum=[t], Lever=[al]); mo = dict(Drum=('rotate', (0, 1, 0), 0, 180), Lever=('rotate', tuple(Rz(90).to_3x3() @ V((0, 1, 0))), 16, -78))
    for s, q in zip((-1, 1), G): n = 'ClawA' if s < 0 else 'ClawB'; q.location = (0, 0, -.36); q.rotation_mode = 'XYZ'; q.rotation_euler = (0, 0, math.radians(g)); P[n] = [q]; mo[n] = ('rotate', tuple(ax * -s), 62, 0)
    m = mm(); K = {}
    for k, n, h in (('off', 'LampOff', '#3a1210'), ('verm', 'LampRed', '#ff1408'), ('verde', 'LampGreen', '#18d850')): L = Lote(); L.esfera((0, 0, .05), .085, material('luz_trava_' + k, h, .25, bump=0) if k == 'off' else emissor('luz_trava_' + k, h, 1.7), 12, 8); L.cil((0, 0, -.06), (0, 0, .0), .10, m['latao'], 12); o = L.objeto(n, col); o.location = (0, 0, .38); P[n] = [o]
    pv = dict(Drum=(-.14, 0, .02), Lever=(0, -.47, .16), ClawA=(0, 0, -.36), ClawB=(0, 0, -.36), LampOff=(0, 0, .38), LampRed=(0, 0, .38), LampGreen=(0, 0, .38))
    return dict(parts=P, origin=(0, 0, 0), pivots=pv, motion=mo, coll=[((.04, 0, 0), (.34, .76, .68))], attach=dict(RailGrip=(0, 0, -.90)), show=[dict(hide=['LampOff', 'LampGreen'], pose=dict(Lever=16, ClawA=62, ClawB=62)), dict(hide=['LampOff', 'LampRed'], pose=dict(Drum=180, Lever=-78))])


rec('UPT-TRN-004', 'DockLock', 'Trava da doca: mostrador OPEN/LOCKED, alavanca e duas garras', 'transport', b_doca, F('alto3', 'trava_doca', ['Trava_doca_caixa', 'Trava_doca_tambor', 'Alavanca_doca', 'Garra_doca-1', 'Garra_doca1'], [3]), tex=1024, front='-x', orig='centro da carcaça', refs=['VHS-03A', 'VHS-02C', 'REF-008-Q3'], tags=['Lock', 'StateDisplay', 'Animatable'], use='Mesmo idioma visual do LOCKED da caixa, em escala de máquina: puxa a alavanca, as garras mordem o corrimão da plataforma, o tambor vira.', notes=['Lever: 16 graus aberta, -78 travada. Garras: 62 graus abertas, 0 fechadas.', 'LampOff, LampRed e LampGreen ocupam o mesmo lugar: deixar visível só uma.'])


def b_mono(col): chegada.monotrilho(col); a, b = (malha(col, bpy.data.meshes[n], n) for n in ('Trole', 'Cesto_trilho')); return dict(parts=dict(Trolley=[a], Basket=[b]), origin=(0, 0, 0), pivots=dict(Trolley=(0, 0, 0), Basket=(0, 0, 0)), motion=dict(Basket=('rotate', (1, 0, 0), -10, 10)), attach=dict(RailCenter=(0, 0, 0)))


rec('UPT-TRN-005', 'MonorailBasket', 'Trole e cesto do monotrilho', 'transport', b_mono, F('chegada', 'monotrilho', ['Trole0..2', 'Cesto_trilho0..2'], [1, 2, 3, 4]), tex=1024, front='-y', orig='centro do trilho', refs=['VHS-01B', 'REF-004-Q1'], tags=['Transport', 'Animatable'], use='Corre no trilho de MonorailTrack; o cesto balança em volta do trole e vira para cima às 18h.')


def b_gaiola(col): praca4.elevadores(col); return dict(parts=dict(Cage=[malha(col, bpy.data.meshes['Gaiola'], 'G')]), origin=(0, 0, 0), attach=dict(GuideWest=(-1.02, .35, 1.3), GuideEast=(1.02, .35, 1.3)), coll=[((0, 0, 1.35), (2.1, 1.75, 2.8))])


rec('UPT-TRN-006', 'GuidedCage', 'Gaiola de carga dos trilhos inclinados', 'transport', b_gaiola, F('praca4', 'elevadores', ['Gaiola'], [4]), tex=1024, front='-y', orig='piso da gaiola', refs=['VHS-04B', 'REF-004-Q1'], tags=['Transport', 'Animatable'], use='Sobe pelos trilhos de GuidedLifts levando carga presa.')


def b_cg(col): praca4.elevadores(col); return dict(parts=dict(Basket=[malha(col, bpy.data.meshes['Cesto_guia'], 'C')]), origin=(0, 0, 0), attach=dict(Hanger=(0, 0, .02)))


rec('UPT-TRN-007', 'ChainBasket', 'Cesto da corrente contínua', 'transport', b_cg, F('praca4', 'elevadores', ['Cesto_guia'], [4]), tex=512, front='-y', orig='travessa de suspensão', refs=['VHS-04B', 'REF-004-Q1'], tags=['Transport', 'Animatable'], use='Oito cestos em fila na corrente de GuidedLifts.')


def b_eng(col):
    P = {}; x = 0; piv = {}
    for n, f in (('GearLarge', lambda: adereco.engrenagem(col, 'E0', 1.25, 20, .3, 'latao')), ('GearMedium', lambda: adereco.engrenagem(col, 'E1', .82, 13, .3, 'cobre')), ('GearSmall', lambda: adereco.engrenagem(col, 'E2', .80, 13, .3, 'latao')), ('Pinion', lambda: adereco.engrenagem(col, 'E3', .45, 11, .16, 'latao')), ('LiftWheel', lambda: praca4.engrenagem(col, 'E4', .85, 16, .22, 'latao'))): o = f(); r = max(o.dimensions) / 2; x += r + (.25 if P else -r); o.location = (x, 0, 0); piv[n] = (x, 0, 0); P[n] = [o]; x += r
    return dict(parts=P, origin=(0, 0, 0), pivots=piv, motion={k: ('rotate', (0, 1, 0), 0, 360) for k in P})


rec('UPT-TRN-008', 'GearSet', 'Engrenagens da central e dos elevadores (5)', 'transport', b_eng, F('adereco/praca4', 'engrenagem', ['Eng0', 'Eng1', 'Eng2', 'Pinhao', 'Engrenagem4'], [1, 2, 3, 4]), tex=1024, front='-y', orig='eixo da engrenagem grande', refs=['VHS-02C', 'REF-008'], tags=['Animatable', 'Kit'], use='Máquinas aparentes. Dentes: 20, 13, 13, 11 e 16.', notes=['Para engrenar, a velocidade angular é inversa ao número de dentes.'])


def b_contra(col): estacao2.travessias(col); return dict(parts=dict(Counterweight=usa(col, 'Contrapeso')), origin=(0, 0, 0), attach=dict(Cable=(0, 0, 1.54)), coll=[((0, 0, 0), (1.08, .88, 2.6))])


rec('UPT-TRN-009', 'Counterweight', 'Contrapeso do elevador', 'transport', b_contra, F('estacao2', 'travessias', ['Contrapeso'], [2, 3]), tex=512, front='-y', orig='centro do bloco', refs=['VHS-02C', 'REF-004-Q1'], tags=['Transport', 'Animatable'], use='Desce quando a plataforma sobe, na mesma velocidade.')


def b_helice(col): estacao2.casco(col); h = usa(col, 'Helice_alta')[0]; h.location = (0, 0, 0); return dict(parts=dict(Rotor=[h]), origin=(0, 0, 0), motion=dict(Rotor=('rotate', (0, 0, 1), 0, 360)))


rec('UPT-TRN-010', 'GiantFan', 'Hélice de seis pás', 'transport', b_helice, F('estacao2', 'casco', ['Helice_alta', 'Helice_bairro'], [2, 3]), tex=1024, front='-y', orig='cubo da hélice', refs=['VHS-03A', 'REF-007'], tags=['Animatable', 'Landmark'], use='Ventilador da cidade. No bairro alto o filme o usa 2,2 vezes maior, sobre o mastro de LiftTower.')


def b_prancha(col): o = alto3.prancha(col); o.location = (0, 0, 0); return dict(parts=dict(Plank=[o]), origin=(0, 0, 0), motion=dict(Plank=('rotate', (0, -1, 0), 0, 88)))


rec('UPT-TRN-011', 'BoardingPlank', 'Prancha de embarque articulada', 'transport', b_prancha, F('alto3', 'prancha', ['Prancha'], [3]), tex=512, front='+x', orig='dobradiça', refs=['VHS-03A'], tags=['Animatable', 'Walkable'], use='Ponte entre a doca e a plataforma encostada.')


def b_cabo(col): m = mm(); L = Lote(); L.cil((0, 0, 0), (0, 0, 10), .055, m['aco'], 8); return dict(parts=dict(Cable=[L.objeto('Cabo_aco', col)]), origin=(0, 0, 0))


rec('UPT-TRN-012', 'LiftCable', 'Cabo de aço, módulo de 10 studs', 'transport', b_cabo, F('montar das cenas 2 e 3', 'bloco Cabo_aco', ['Cabo0', 'Cabo1'], [2, 3]), tex=256, orig='ponta de baixo', refs=['VHS-02C'], tags=['Transport'], use='Escalar só na altura. Para cabo que muda de tamanho, uma Part cilíndrica ou RodConstraint resolve melhor.')
