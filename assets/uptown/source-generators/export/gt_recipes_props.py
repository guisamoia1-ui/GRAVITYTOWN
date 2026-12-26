# gt_recipes_props.py: objetos de mão, mobiliário e mercadorias dos quatro filmes.
from gt_lote import *
R, rec = lote()


def b_latas(col): return fila({'Can' + k: [elenco3.lata_cafe(col, 'Lata' + k, c)] for k, c in (('Red', 'verm'), ('Teal', 'petro'))}, .6)


rec('UPT-PRP-001', 'CoffeeCan', 'Lata de café da encomenda (2 cores)', 'props', b_latas, F('elenco3', 'lata_cafe', ['Lata0..5'], [3]), curvo=.05, tex=512, orig='centro da base, entre as duas latas', refs=['VHS-03B'], tags=['Cargo', 'Pickup'], use='Conteúdo da caixa ROOF 7; encaixa em Can1 a Can6 de CargoBoxRoof7Open.')


def b_canecas(col):
    P = {'Mug' + k: [malha(col, adereco.caneca_malha(c, 'Caneca_' + k, False), 'Caneca')] for k, c in (('Teal', '#2f7f82'), ('Copper', '#c8772e'), ('Cream', '#e6dcc2'), ('Red', '#b5482f'))}
    P['CoffeeSurface'] = [malha(col, adereco.cafe_malha(), 'CafeNivel', Matrix.Diagonal((1, 1, .05, 1)))]; P['ChainLink'] = [malha(col, adereco.elo_malha(1.0, 0), 'Elo')]; return fila(P, 1.1)


rec('UPT-PRP-002', 'CafeMugs', 'Canecas esmaltadas do café, superfície de café e elo de corrente', 'props', b_canecas, F('adereco', 'caneca_malha, cafe_malha, elo_malha', ['Caneca_*', 'CafeNivel', 'Elo_*'], [1, 2, 3, 4]), tex=512, front='-y', orig='centro da fila', refs=['VHS-01A', 'VHS-04A'], tags=['Pickup', 'GravityProp'], use='Copos do café. CoffeeSurface cresce em Y para mostrar o café inchando na virada.', notes=['Colar a corrente: repetir ChainLink girando 90 graus a cada elo.'])


def b_caneca_up(col): return dict(parts=dict(Mug=[elenco4.caneca_uptown(col)]), origin=(0, 0, 0), attach=dict(SafetyRing=elenco4.MQ_ARG, Handle=(.50, 0, .02)), coll=[((0, 0, 0), (.62, .62, .64))])


rec('UPT-PRP-003', 'UptownMug', 'Caneca UPTOWN com argola de segurança', 'props', b_caneca_up, F('elenco4', 'caneca_uptown', ['Caneca_uptown'], [4]), tex=512, front='-y', orig='centro da caneca', refs=['VHS-04A', 'VHS-04C'], tags=['Pickup', 'GravityProp', 'Reward'], use='Item de recompensa ou lembrança: é a caneca que o visitante ganha no fim da história.')


def b_copo(col): return fila(dict(PaperCup=[adereco.copo(col, 'Copo', False)], TouristCup=[adereco.copo(col, 'Copo_turista', True)]), 1.3)


rec('UPT-PRP-004', 'PaperCups', 'Copo de papel aberto e copo TOURIST com tampa de trava', 'props', b_copo, F('adereco', 'copo', ['Copo', 'Copo_turista'], [1]), curvo=.12, tex=512, orig='centro da fila', refs=['VHS-01A'], tags=['Pickup', 'GravityProp'], use='Copo comum e copo de visitante com trava.')
rec('UPT-PRP-005', 'Newspaper', 'Jornal dobrável', 'props', lambda col: dict(parts=dict(Newspaper=[adereco.jornal(col, 'Jornal')]), origin='auto'), F('adereco', 'jornal', ['Jornal', 'Jornal_vizinho'], [1, 4]), tex=512, refs=['VHS-04A'], tags=['Pickup', 'GravityProp'], use='Folha leve que sobe na virada.')
rec('UPT-PRP-006', 'ToyPlane', 'Aviãozinho de madeira preso por cordão', 'props', lambda col: dict(parts=dict(Plane=[elenco3.aviao(col)]), origin=(0, 0, 0), attach=dict(NoseRing=(0, .04, 0))), F('elenco3', 'aviao', ['Aviao'], [3]), tex=512, front='+y', orig='olhal do nariz', refs=['VHS-03A'], tags=['Pickup', 'GravityProp'], use='Brinquedo de criança; pode boiar preso a um cordão.')
rec('UPT-PRP-007', 'ClothSacks', 'Sacos de pano amarrados, com argola (3 cores)', 'props', lambda col: fila({'Sack' + k: [elenco3.saco(col, 'Saco' + k, c)] for k, c in (('Tan', '#b79a63'), ('Olive', '#8f9a7a'), ('Sand', '#c4a777'))}, 1.3), F('elenco3', 'saco', ['Saco_ca0', 'Saco_ca1', 'Saco_doca1'], [3]), tex=512, orig='argola do saco do meio (o volume pende para baixo)', refs=['VHS-03A'], tags=['Cargo', 'Hangable'], use='Carga leve pendurada em mosquetão.')
rec('UPT-PRP-008', 'TinBuckets', 'Baldes de lata com alça (2 cores)', 'props', lambda col: fila({'Bucket' + k: [elenco3.balde(col, 'Balde' + k, c)] for k, c in (('Teal', '#3f7f78'), ('Red', '#b5482f'))}, 1.3), F('elenco3', 'balde', ['Carga_doca2', 'Carga_praca0', 'Carga_praca2'], [3]), tex=512, orig='argola da alça (o balde pende para baixo)', refs=['VHS-03A'], tags=['Cargo', 'Hangable'], use='Carga leve pendurada.')
rec('UPT-PRP-009', 'HangingCrates', 'Caixotinhos de ripa com alça de corda (2 cores)', 'props', lambda col: fila({'SlatCrate' + k: [elenco3.caixotinho(col, 'Cx' + k, c)] for k, c in (('Brown', '#8a5a2e'), ('Rust', '#a8562f'))}, 1.4), F('elenco3', 'caixotinho', ['Carga_doca0', 'Carga_doca3', 'Carga_praca1'], [3]), tex=512, orig='argola (o caixote pende para baixo)', refs=['VHS-03A'], tags=['Cargo', 'Hangable'], use='Carga leve pendurada.')
rec('UPT-PRP-010', 'WickerBasket', 'Cesto de vime com pano', 'props', lambda col: dict(parts=dict(Basket=[elenco3.cesto(col)]), origin=(0, 0, 0)), F('elenco3', 'cesto', ['Cesto'], [3]), tex=512, refs=['VHS-03A'], tags=['Pickup'], use='Cesto que a moradora carrega.')


def b_cesto_f(col):
    o, t, k = elenco4.cesto_feira(col); t.location = (0, .52, .74); k.location = (0, -.60, .50); return dict(parts=dict(Basket=[o], Lid=[t], Latch=[k]), origin=(0, 0, 0), pivots=dict(Lid=(0, .52, .74), Latch=(0, -.60, .50)), motion=dict(Lid=('rotate', (-1, 0, 0), 0, 72), Latch=('rotate', (1, 0, 0), 0, 150)), coll=[((0, 0, .38), (1.56, 1.06, .76))], show=[dict(), dict(pose=dict(Lid=72, Latch=150))])


rec('UPT-PRP-011', 'MarketBasket', 'Cesto da feira com tampa e trinco', 'props', b_cesto_f, F('elenco4', 'cesto_feira', ['Cesto_feira', 'Cesto_feira_tampa', 'Cesto_feira_trinco'], [4]), tex=1024, front='-y', refs=['VHS-04B', 'VHS-04C'], tags=['Container', 'Lockable'], use='Fechar o cesto antes das 18h: minijogo simples de travar carga.')


def b_caixotes(col):
    c = adereco.caixote_malha; return fila(dict(CrateLarge=[malha(col, c('Cx1', (1.7, 1.5, 1.4)))], CrateMedium=[malha(col, c('Cx2', (1.5, 1.4, 1.25)))], CrateLow=[malha(col, c('Cx3', (1.7, 1.3, 1.2)))], CrateOpen=[malha(col, c('Cx4', (1.02, 1.05, .52), False))]), 2.4)


rec('UPT-PRP-012', 'WoodCrateKit', 'Caixotes de madeira (3 fechados, 1 aberto)', 'props', b_caixotes, F('adereco', 'caixote_malha', ['Caixote', 'Caixote_pilha', 'Caixote_rua', 'Caixote_feira', 'Caixa_aberta', 'Caixa_fruta'], [1, 2, 3, 4]), tex=1024, orig='centro geométrico da fila; cada caixote tem pivô no próprio centro', refs=['VHS-02A', 'REF-005'], tags=['Cargo', 'Kit'], use='Carga genérica. Os cenários usam este kit nas listas de encaixe.')


def b_frutas(col):
    c = malha(col, adereco.caixote_malha('Caixa_aberta', (1.02, 1.05, .52), False), 'Caixa'); P = {}
    for k, (n, h) in enumerate((('Orange', '#e6841f'), ('Apple', '#a92a1d'), ('Lemon', '#d9c13a'), ('Lime', '#6d8f35'))): L = Lote(); L.esfera((0, 0, 0), .165, material('fruta_' + n, h, .45, var=.12, sujeira=.05, bump=.01), 12, 8); P[n] = [L.objeto('Fruta' + n, col)]
    S = fila(P, .5); random.seed(3); L = Lote(); mt = bpy.data.materials['fruta_Orange']; [L.esfera((-.30 + a * .30, -.30 + b * .30, .22 + random.uniform(-.02, .05)), .165, mt, 9, 6) for a in range(3) for b in range(3)]; q = L.objeto('Cheia', col); q.parent = c; c.location = (0, 1.2, 0); S['parts'] = dict(FullCrate=[c], **P); S['pivots']['FullCrate'] = (0, 1.2, 0); return S


rec('UPT-PRP-013', 'FruitSet', 'Frutas soltas e caixa cheia de laranjas', 'props', b_frutas, F('chegada/montar', 'lojas; bloco Laranja', ['Laranja', 'Caixa_fruta'], [1, 4]), tex=512, orig='centro da fila', refs=['VHS-01B', 'VHS-04B'], tags=['Pickup', 'GravityProp'], use='Quitanda e frutas que boiam na virada.')


def b_corda(col):
    m = mats(); L = Lote(); [L.tubo([((.30 + .02 * (i % 2)) * math.cos(t), -.10 + .05 * i, (.30 + .02 * (i % 2)) * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 19)[:-1]], .035, m['corda'], 6, True) for i in range(5)]; return dict(parts=dict(Coil=[L.objeto('Rolo_corda', col)]), origin=(0, 0, 0))


rec('UPT-PRP-014', 'RopeCoil', 'Rolo de corda', 'props', b_corda, F('montar da cena 3', 'bloco Rolo_corda', ['Rolo_corda'], [3]), tex=256, orig='centro do rolo', refs=['VHS-03A', 'REF-008-Q3'], tags=['Pickup'], use='Mercadoria e enfeite de doca.')


def b_vara_c(col):
    m = mm(); L = Lote(); L.cil((0, 0, -2.0), (0, 0, 2.0), .075, m['madeira'], 10); [L.torno([(.06, 0), (.11, .02), (.11, .12), (.06, .14)], m['cobre'], Tr(0, 0, z), 12) for z in (-1.98, -1.7, 1.56, 1.84)]; return dict(parts=dict(Pole=[L.objeto('Vara_carga', col)]), origin=(0, 0, 0), attach=dict(HookLeft=(0, 0, -1.77), HookRight=(0, 0, 1.77)))


rec('UPT-PRP-015', 'ShoulderPole', 'Vara de ombro para levar sacos', 'props', b_vara_c, F('montar da cena 3', 'bloco Vara_carga', ['Vara_carga'], [3]), tex=256, orig='meio da vara', refs=['VHS-03A'], tags=['Tool'], use='O carregador pendura um saco em cada ponta.')


def b_rede_c(col):
    P = {}
    for i, (n, k) in enumerate((('NetFolded', None), ('NetOverCrates', 'cobre'))): o = adereco.rede_carga(col, (0, 0, 0)); o = o[0] if isinstance(o, tuple) else o; k and setattr(o.data.shape_keys.key_blocks[k], 'value', 1); P[n] = [o]
    return fila(P, 5.0)


rec('UPT-PRP-016', 'CargoNetCover', 'Rede de carga: dobrada e cobrindo a pilha', 'props', b_rede_c, F('adereco', 'rede_carga', ['Rede_carga'], [1]), tex=512, orig='chão, entre os dois estados', refs=['VHS-01B', 'REF-004-Q2'], tags=['Cargo', 'Net'], status='ADAPT', use='Cobrir a pilha de caixotes antes da virada.', notes=['No filme é uma malha só que se deforma (dobrada, no ar, cobrindo). Aqui são dois estados prontos: animar trocando a visibilidade, ou refazer com ossos.', 'Cobre uma pilha de 3,4 x 3,4 studs com 2,2 de altura.'])
rec('UPT-PRP-017', 'Teaspoon', 'Colher', 'props', lambda col: dict(parts=dict(Spoon=[adereco.talher(col)]), origin=(0, 0, 0)), F('adereco', 'talher', ['Colher'], [1, 4]), tex=256, orig='meio do cabo', refs=['VHS-01A'], tags=['Pickup', 'GravityProp'], use='Objeto leve de mesa.')
rec('UPT-PRP-018', 'StreetBench', 'Banco de rua com ponto de ancoragem', 'props', lambda col: dict(parts=dict(Bench=[malha(col, cenario.banco_malha())]), origin=(0, 0, 0)), F('cenario', 'banco_malha', ['Banco'], [1, 2, 3, 4]), tex=1024, refs=['VHS-01B', 'REF-001-Q3'], tags=['Seat', 'Furniture'], use='Mobiliário de rua. Os cenários o posicionam pela lista de encaixes.')
rec('UPT-PRP-019', 'TrashBin', 'Lixeira com tampa', 'props', lambda col: dict(parts=dict(Bin=[malha(col, cenario.lixeira_malha())]), origin=(0, 0, 0)), F('cenario', 'lixeira_malha', ['Lixeira'], [1, 2, 3, 4]), tex=512, refs=['VHS-01B', 'REF-001-Q3'], tags=['Furniture'], use='Mobiliário de rua.')
rec('UPT-PRP-020', 'CafeTable', 'Mesa do café', 'props', lambda col: dict(parts=dict(Table=[malha(col, cenario.mesa_malha())]), origin=(0, 0, 0)), F('cenario', 'mesa_malha', ['Mesa'], [1, 2, 3, 4]), tex=512, refs=['VHS-01A', 'REF-002'], tags=['Furniture'], use='Mobiliário do café.')
rec('UPT-PRP-021', 'CafeChair', 'Cadeira do café', 'props', lambda col: dict(parts=dict(Chair=[malha(col, cenario.cadeira_malha())]), origin=(0, 0, 0)), F('cenario', 'cadeira_malha', ['Cadeira'], [1, 2, 3, 4]), tex=512, refs=['VHS-01A', 'REF-002'], tags=['Seat', 'Furniture'], use='Mobiliário do café.')


def b_jardim(col): previo(False); return dict(parts=dict(Planter=[malha(col, next(m for m in bpy.data.meshes if m.name.startswith('Jardim')), 'Jardim')]), origin=(0, 0, 0))


rec('UPT-PRP-022', 'Planter', 'Canteiro com plantas presas', 'props', b_jardim, F('cenario', 'rua', ['Jardim'], [1, 2, 3, 4]), tex=1024, refs=['VHS-01B', 'REF-001-Q3'], tags=['Furniture', 'Vegetation'], status='ADAPT', use='Verde de rua.', notes=['Folhagem feita de esferas (cerca de 5 mil triângulos): para celular, criar um LOD com menos folhas.'])
rec('UPT-PRP-023', 'StandingTable', 'Mesa alta em pé com argola de copo', 'props', lambda col: (chegada.mesa_alta(col), dict(parts=dict(Table=raizes(col)), origin=tuple(MESA), attach=dict(CupRing=tuple(ANEL))))[1], F('chegada', 'mesa_alta', ['Mesa_alta'], [1, 2, 3, 4]), tex=512, refs=['VHS-01A'], tags=['Furniture', 'CupLock'], use='O copo prende na argola antes das 18h.')


def b_barraca(col):
    m = mats(); alto3.mats(); P = {}
    for n, lo in (('StallTeal', 'lis'), ('StallCopper', 'lisc')): L = Lote(); alto3.barraca(L, 0, 0, 0, m, 3.2, lo); P[n] = [L.objeto(n, col)]
    return fila(P, 5.0)


rec('UPT-PRP-024', 'MarketStalls', 'Barracas de feira com lona listrada (2)', 'props', b_barraca, F('alto3', 'barraca', ['Praca', 'Lojas_praca'], [3, 4]), tex=1024, front='-y', orig='chão, entre as duas', refs=['VHS-03A', 'VHS-04B'], tags=['Shop', 'Furniture'], use='Feira das praças.')


def b_varal(col):
    m = mats(); L = Lote(); cenario.varal(L, V((-4, 0, 6)), V((4, 0, 6)), m, 63, 8); return dict(parts=dict(Clothesline=[L.objeto('Varal', col)]), origin=(0, 0, 6), notes=['Panos de folha dupla. O filme vira os panos para cima na inversão espelhando a altura em volta da corda.'])


rec('UPT-PRP-025', 'Clothesline', 'Varal com roupas, 8 studs', 'props', b_varal, F('cenario', 'varal', ['Varal_ci', 'Varal_praca'], [1, 2, 3, 4]), tex=512, orig='altura da corda, no meio do vão', refs=['VHS-04B', 'REF-003'], tags=['GravityProp'], use='Pano que cai para cima: mostra a gravidade sem texto.')


def b_lousa(col): cenario.cafe(col); q = usa(col, 'Lousa') + [o for o in col.objects if o.get('gt_texto') in ('SOUP', 'UNTIL 5:55')]; return dict(parts=dict(Board=q), origin='auto')


rec('UPT-PRP-026', 'MenuBoard', 'Lousa SOUP UNTIL 5:55', 'props', b_lousa, F('cenario', 'cafe', ['Lousa', 'txt_SOUP', 'txt_UNTIL 5:55'], [1, 2, 3, 4]), curvo=.2, tex=512, front='-y', refs=['VHS-01A', 'REF-002'], tags=['Sign'], use='Lousa do café, com o horário da última sopa.')
rec('UPT-PRP-027', 'AntiqueGear', 'Roda dentada antiga em pedestal, enfeite de praça', 'props', lambda col: (previo(False), praca4.piso_praca(col), dict(parts=dict(Monument=usa(col, 'Roda_antiga')), origin='auto'))[2], F('praca4', 'piso_praca', ['Roda_antiga'], [4]), tex=1024, front='-x', refs=['VHS-04B', 'REF-007'], tags=['Landmark'], use='Marco visual da praça baixa.')


def b_sino(col): previo(); h = malha(col, bpy.data.meshes[next(m.name for m in bpy.data.meshes if m.name.startswith('Helice_alta'))], 'Helice_alta'); alto3.torre(col); return dict(parts=dict(Bell=usa(col, 'Sino3'), Clapper=usa(col, 'Badalo')), origin=tuple(SINO3), pivots=dict(Bell=tuple(SINO3), Clapper=tuple(SINO3)), motion=dict(Bell=('rotate', (1, 0, 0), -20, 20), Clapper=('rotate', (1, 0, 0), -32, 32)), show=[dict(), dict(pose=dict(Bell=20, Clapper=32))], attach=dict(Hanger=tuple(SINO3 + V((0, 0, 1.25)))))


rec('UPT-PRP-028', 'DockBell', 'Sino da doca com badalo', 'props', b_sino, F('alto3', 'torre', ['Sino3', 'Badalo'], [3]), tex=512, front='-y', orig='boca do sino', refs=['VHS-03A', 'REF-008-Q3'], tags=['Animatable', 'Alert'], use='Aviso das 18h na doca.', notes=['O badalo passa do sino: girar Bell e Clapper em volta do Hanger, não do centro.'])


def b_abas(col):
    m = mats(); P = {}
    for i, (t, k, n) in enumerate((('KNOTS & HOOKS', 'ondc', 'SignKnots'), ("PIP'S PRODUCE", 'petro', 'SignPips'))): a = set(col.objects); L = Lote(); adereco.aba_letreiro(L, col, (7.75, i * 3.0, 0), t, m[k], m); L.objeto(n, col); P[n] = [o for o in col.objects if o not in a]
    return dict(parts=P, origin=(9.5, 1.5, 0), pivots=dict(SignKnots=(9.5, 0, 0), SignPips=(9.5, 3.0, 0)), notes=['Texto nos dois lados. O pivô de cada placa fica na parede, na altura do centro da placa.'])


rec('UPT-PRP-029', 'ShopHangingSigns', "Placas penduradas KNOTS & HOOKS e PIP'S PRODUCE", 'props', b_abas, F('adereco', 'aba_letreiro', ['Lojas_detalhe', 'txt_KNOTS', "txt_PIP'S"], [1]), tex=1024, front='-y', orig='parede, entre as duas placas', refs=['VHS-01B', 'REF-002'], tags=['Sign', 'Shop'], use='Fachadas de loja da rua de chegada.')


def b_cam(col):
    m = mm(); L = Lote(); L.caixa((0, 0, -.02), (.22, .24, .20), m['aco'], b=.03); L.cil((-.16, 0, .0), (.16, 0, .0), .045, m['cobre'], 10); L.cil((0, 0, .06), (0, 0, .20), .07, m['ferro'], 12); a = L.objeto('Grampo_plat', col)
    L = Lote(); L.cil((0, 0, 0), (0, 0, 1), .018, material('bastao', '#22252a', .4, .3, bump=0), 12); L.cil((0, 0, 0), (0, 0, .22), .055, material('punho', '#111214', .8, bump=0), 12); b = L.objeto('Bastao', col); return fila(dict(RailClamp=[adereco.grampo(col)], PostClamp=[a], CameraStick=[b]), 1.2)


rec('UPT-PRP-030', 'CameraMounts', 'Bastão e braçadeiras da filmadora', 'props', b_cam, F('adereco/montar', 'grampo; blocos Grampo_plat e Bastao', ['Grampo', 'Grampo_plat', 'Grampo_balcao', 'Bastao'], [1, 2, 3, 4]), tex=256, orig='centro da fila', refs=['VHS-01C'], tags=['Tool'], use='Só se o jogo tiver um modo de filmagem; a filmadora em si nunca aparece nos filmes e não existe como modelo.')


def b_folhas(col):
    P = {}
    for i, (n, c, w, h) in enumerate((('LeafOlive', '#8a7a35', .20, .12), ('LeafRust', '#c8772e', .17, .12), ('PaperScrap', '#e6dcc2', .26, .18), ('LeafGreen', '#5d7a3a', .18, .10))):
        L = Lote(); [L.grade(3, 2, lambda u, v: ((u - .5) * w * s, (v - .5) * h * (1 if i == 2 else math.sin(math.pi * (u * .8 + .1)) * 1.3), .04 * math.sin((u if s > 0 else 1 - u) * 3) - (.004 if s < 0 else 0)), material(f'detrito{i}', c, .8, bump=0)) for s in (1, -1)]; P[n] = [L.objeto(n, col)]
    return fila(P, .4)


rec('UPT-PRP-031', 'DriftDebris', 'Folhas e papel que flutuam', 'props', b_folhas, F('montar da cena 1', 'bloco detrito', ['Detrito00..55'], [1, 2, 3, 4]), tex=256, orig='centro da fila', refs=['VHS-01C'], tags=['GravityProp', 'Ambient'], use='Detritos leves que denunciam a direção da gravidade. Em quantidade, preferir ParticleEmitter com esta cor.')


def b_garrafas(col):
    m = mats(); P = {}
    for n, mt in (('BottleGreen', 'vidro_v'), ('BottleAmber', 'vidro_a'), ('BottleClear', 'vidro_c')): L = Lote(); alto3.garrafa(L, (0, 0, 0), m, mat=mt); P[n] = [L.objeto(n, col)]
    for n, c in (('TinRed', 'verm'), ('TinTeal', 'petro')): L = Lote(); alto3.lata(L, (0, 0, 0), m, c=c); P[n] = [L.objeto(n, col)]
    return fila(P, .5)


rec('UPT-PRP-032', 'ShelfGoods', 'Garrafas e latas de prateleira', 'props', b_garrafas, F('alto3', 'garrafa, lata', ['Roof7'], [3]), tex=256, orig='base, centro da fila', refs=['VHS-03B', 'REF-002'], tags=['Pickup'], use='Mercadoria das prateleiras da ROOF 7.')
def b_panelas(col):
    previo(False); alto3.roof7(col); o = usa(col, 'Panelas')[0]; me = o.data; lv, _ = soltas(me); co = np.array([o.matrix_world @ v.co for v in me.vertices]); G = []
    for k in np.unique(lv):          # cada panela é um grupo de peças em volta do mesmo gancho
        c = (co[lv == k].min(0) + co[lv == k].max(0)) / 2; g = next((g for g in G if np.hypot(*(g[0][:2] - c[:2])) < .45), None); g[1].append(c) if g else G.append([c, [c]])
    n = ['PanSmall', 'PanCopper', 'PanLarge', 'PanExtra1', 'PanExtra2'][:len(G)]; iv = o.matrix_world.inverted(); Q = solta_partes(o, lambda c, s: min(range(len(G)), key=lambda i: ((o.matrix_world @ c) - V(G[i][0])).to_2d().length), n, col); P, piv = {}, {}
    for i, (k, q) in enumerate(Q.items()): T = max(v[2] for v in [tuple(q.matrix_world @ V(b)) for b in q.bound_box]); q.matrix_world = Tr(i * 1.4, 0, 0) @ Tr(-G[i][0][0], -G[i][0][1], -T) @ q.matrix_world; P[k] = [q]; piv[k] = (i * 1.4, 0, 0)
    return dict(parts=P, origin=(0, 0, 0), pivots=piv, notes=['Pivô de cada panela no gancho: é em volta dele que ela balança.'])


rec('UPT-PRP-033', 'HangingPans', 'Panelas penduradas da ROOF 7', 'props', b_panelas, F('alto3', 'roof7', ['Panelas'], [3]), tex=512, orig='gancho da primeira panela', refs=['VHS-03B'], tags=['GravityProp', 'Hangable'], use='Panelas que batem quando a gravidade vira.')


def b_pano(col): L = Lote(); [L.grade(10, 8, lambda u, v: (s_ * (u - .5) * .74, (v - .5) * .52, s_ * .007 + .028 * math.sin((u if s_ > 0 else 1 - u) * 9) * math.sin(v * 7)), material('pano_mara', '#d8cba8', .95, padrao='tecido', var=.1)) for s_ in (1, -1)]; return dict(parts=dict(Cloth=[L.objeto('Pano', col)]), origin=(0, 0, 0))


rec('UPT-PRP-034', 'CounterCloth', 'Pano de balcão', 'props', b_pano, F('montar das cenas 1 e 4', 'bloco Pano', ['Pano'], [1, 4]), tex=256, orig='centro do pano', refs=['VHS-04A'], tags=['Pickup', 'GravityProp'], use='Pano que a dona do café usa no balcão.')
