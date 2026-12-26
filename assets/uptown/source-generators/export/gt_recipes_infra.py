# gt_recipes_infra.py: redes, passarelas, trilhos, postes, luzes e lonas (fora do lote GT-002).
from gt_lote import *
from gt_recipes_arch import cena
R, rec = lote()


def inf(n, name, title, b, src, **k): rec(f'UPT-INF-{n:03d}', name, title, 'infrastructure', b, src, tile=True, front=k.pop('front', '+y'), mundo=k.pop('mundo', True), orig=k.pop('orig', 'centro da base do trecho'), status=k.pop('status', 'ADAPT'), **k)


rec('UPT-INF-040', 'StreetLamp', 'Poste de rua com dois lampiões e argolas de ancoragem', 'infrastructure', lambda col: (cenario.poste(col, (0, 0, 0), 'Poste'), dict(parts=dict(Post=raizes(col)), origin=(0, 0, 0), attach=dict(LampWest=(-1.0, 0, 5.6), LampEast=(1.0, 0, 5.6), RingWest=(-.34, 0, 2.6), RingEast=(.34, 0, 2.6)), coll=[((0, 0, 3.4), (.5, .5, 6.8))]))[1], F('cenario', 'poste', ['Poste1..4', 'Poste_praca0..2'], [1, 2, 3, 4]), tex=1024, front='-y', refs=['VHS-01B', 'REF-001-Q3'], tags=['Lamp', 'Anchor'], use='Iluminação de rua; as argolas a 2,6 studs servem de ancoragem.', notes=['PointLight nos dois pontos Lamp: cor #ffb25e, alcance em torno de 16 studs (sugestão a calibrar no Studio).'])
inf(41, 'StationNetFrame', 'Moldura da rede de segurança da estação', cena(lambda c: estacao2.moldura_rede(c), completo=False), F('estacao2', 'moldura_rede', ['Rede_moldura'], [2, 3, 4]), leve=False, vista=[(-.8, -1, .5), (.7, 1, -.5)], status='READY', refs=['VHS-02B', 'REF-004-Q2'], tags=['SafetyNet'], use='Estrutura que segura StationNet a 7 studs do chão, por cima da área de entrega.')
inf(42, 'StationNet', 'Rede da estação em corda modelada', cena(lambda c: estacao2.rede_estacao(c), completo=False), F('estacao2', 'rede_estacao', ['Rede_estacao'], [2, 3, 4]), vista=[(-.8, -1, .7), (.7, 1, .6)], refs=['VHS-02B', 'REF-004-Q2'], tags=['SafetyNet'], use='Mesma rede com os fios em volume, para close.', notes=['11 mil triângulos: para celular, um plano com o material CargoNet (fios em transparência) faz o mesmo papel com 2 triângulos.'])
inf(43, 'ArrivalNets', 'Redes e corrimão da rua de chegada', cena(lambda c: (previo(False), chegada.redes_chegada(c))[1], dict(Nets=['Redes_chegada'], Handrail=['Corrimao_chegada', 'Poste4', 'Banco', 'Jardim', 'Lixeira'])), F('chegada', 'redes_chegada', ['Redes_chegada', 'Corrimao_chegada', 'Poste4'], [1, 2, 3, 4]), leve=False, homem=((2, -20, 0), (-0.4, -1, 0.4), 9), vista=[(-.6, -1, .5), (.6, 1, .5)], refs=['VHS-01A', 'VHS-01B', 'REF-004-Q2'], tags=['SafetyNet', 'Anchor'], use='Trecho entre o portal e a rua principal.')
inf(44, 'PlazaNet', 'Rede da praça baixa', cena(lambda c: praca4.rede_praca(c), completo=False), F('praca4', 'rede_praca', ['Rede_praca'], [4]), leve=False, vista=[(-.8, -1, .5), (.8, .7, .5)], refs=['VHS-04B', 'REF-004-Q2'], tags=['SafetyNet'], use='Rede que cobre a borda da praça.')
inf(45, 'NorthWalkway', 'Passarela norte com NET ZONE e MARKET STAIRS', cena(lambda c: alto3.passarela_norte(c), dict(Walkway=['Passarela_norte'], Signs=['Placas_norte']), extra=lambda S, col, r: S['parts'].setdefault('Signs', []).extend(S['parts'].pop('Main', []))), F('alto3', 'passarela_norte', ['Passarela_norte', 'Placas_norte', 'txt_*'], [3]), homem=((10, 53.3, 60), (-0.3, -1, 0.4), 9), vista=[(-.3, -1, .5), (.5, 1, .5)], refs=['VHS-03A', 'REF-003'], tags=['Walkable', 'District'], use='Ligação entre a doca e o mercado do alto.')
inf(46, 'HighBridges', 'Pontes altas habitadas', cena(lambda c: cenario.pontes_altas(c), dict(Bridges=['Pontes_altas'], Houses=['casa'], HangingHouses=['casa_pend'], People=['gente'])), F('cenario', 'pontes_altas', ['Pontes_altas', 'casa', 'casa_pend', 'gente'], [1]), vista=[(-.5, -1, .25), (.7, -1, .5)], refs=['REF-007', 'VHS-03C'], tags=['Background', 'District'], use='Pontes com casas que cruzam o céu da rua. Fundo.')
inf(47, 'ShaftCrossings', 'Travessias do poço: torre, tubos, passarela, lâmpadas', cena(lambda c: estacao2.travessias(c), dict(Structure=['Travessias'], People=['Gente_pass0', 'Gente_pass1']), fora=('Contrapeso',)), F('estacao2', 'travessias', ['Travessias', 'Gente_pass0', 'Gente_pass1'], [2, 3, 4]), vista=[(-1, -.6, .3), (-.6, -1, .5)], refs=['VHS-02C', 'REF-004-Q1'], tags=['Station', 'Background'], use='O que passa perto do passageiro durante a subida.')
inf(48, 'MonorailTrack', 'Trilho do monotrilho, 56 studs, com três cestos', cena(lambda c: chegada.monotrilho(c), dict(Track=['Monotrilho'], Baskets=['Trole0', 'Trole1', 'Trole2', 'Cesto_trilho0', 'Cesto_trilho1', 'Cesto_trilho2']), completo=False), F('chegada', 'monotrilho', ['Monotrilho', 'Trole0..2', 'Cesto_trilho0..2'], [1, 2, 3, 4]), leve=False, vista=[(-1, -.5, .35), (1, .4, .35)], refs=['VHS-01B', 'REF-004-Q1'], tags=['Transport'], use='Trilho suspenso do lado do vale; os cestos são MonorailBasket.', notes=['Os três cestos nascem no mesmo ponto: o filme os distribui e move ao longo do trilho em tempo de cena.'])


def x_elev(S, col, r):
    o = [x for x in col.objects if x.name.split('.')[0] == 'Engrenagem4']; piv = {}; mo = {}
    for i, g in enumerate(o): k = f'BaseWheel{i + 1}'; S['parts'][k] = [g]; piv[k] = tuple(g.matrix_world.translation); mo[k] = ('rotate', (0, 1, 0), 0, 360)
    S['parts']['Tracks'] = [x for x in S['parts']['Tracks'] if x not in o]; S['pivots'] = piv; S['motion'] = mo; S['attach'] = {n: tuple(p) for n, p in (('Track1Base', MONTA_L1[0]), ('Track1Top', MONTA_L1[1]), ('Track2Base', MONTA_L2[0]), ('Track2Top', MONTA_L2[1]), ('ChainBase', MONTA_L3[0]), ('ChainTop', MONTA_L3[1]))}


inf(49, 'GuidedLifts', 'Três elevadores guiados: trilhos, casas de máquina, rodas', cena(lambda c: praca4.elevadores(c), dict(Tracks=['Elevadores', 'Eng_pe', 'Engrenagem4'], Cages=['Gaiola'], Baskets=['Cesto_guia']), completo=False, extra=x_elev), F('praca4', 'elevadores', ['Elevadores', 'Eng_pe', 'Engrenagem4', 'Gaiola', 'Cesto_guia'], [4]), homem=((-14, 9, -1.2), (-1, -0.6, 0.25), 9), vista=[(-1, -.8, .25), (.6, -1, .4)], refs=['VHS-04B', 'REF-004-Q1'], tags=['Transport', 'Station'], use='Carga que sobe da praça baixa ao nível alto. Os pontos Base e Top dão o caminho de cada gaiola.', notes=['As gaiolas e os cestos nascem todos na base: o filme os distribui ao longo do trilho em tempo de cena.'])
rec('UPT-INF-050', 'VisitorsRack', 'Barra VISITORS com cintos pendurados', 'infrastructure', lambda col: (praca4.visitantes(col), dict(parts=dict(Rack=raizes(col)), origin='auto'))[1], F('praca4', 'visitantes', ['Visitantes', 'txt_VISITORS', 'txt_CLIP IN BEFORE SIX'], [4]), tex=1024, front='+x', refs=['VHS-04B', 'REF-005'], tags=['Station', 'Tutorial', 'Sign'], use='Ponto onde o jogador recebe o cinto na praça baixa.')


def b_toldos(col):
    chegada.lonas_vivas(col); P = {}; piv = {}
    for n, k, l in (('StreetCanvas', 'Lona_rua', ('infla', 'abre')), ('AwningValance', 'Babado', ('vira',)), ('CafeStringLights', 'Cordao_cafe', ('cima',))):
        o = usa(col, k)[0]; P[n + 'Down'] = [o]; q = o.copy(); q.data = o.data.copy(); col.objects.link(q); q.data.shape_keys.key_blocks[l[0]].value = 1; P[n + 'Up'] = [q]
    P['CanvasRopes'] = usa(col, 'Lona_cordas'); return dict(parts=P, origin='auto', show=[dict(hide=[k for k in P if k.endswith('Up')]), dict(hide=[k for k in P if k.endswith('Down')])], notes=['Cada pano tem dois estados prontos, Down (antes das 18h) e Up (gravidade virada). No filme a passagem é uma deformação contínua: trocar visibilidade com um corte curto ou refazer com ossos.'])


inf(51, 'StreetAwnings', 'Lona da rua, babado do toldo e cordão de luzes, nos dois estados', b_toldos, F('chegada', 'lonas_vivas', ['Lona_rua', 'Lona_cordas', 'Babado', 'Cordao_cafe'], [1, 2, 3, 4]), vista=[(-.6, -1, .35), (-.8, -1, .2)], refs=['VHS-01B', 'VHS-01C'], tags=['GravityProp', 'Ambient'], use='Panos e luzes que caem para cima: a leitura mais barata da virada.')


def b_piso(col): estacao2.TRILHO_PISO, g = [((0, 0), (4, 0))], estacao2.TRILHO_PISO; m = mats(); m.update(cobre=m['cobre']); L = Lote(); estacao2.trilho_piso(L, m); estacao2.TRILHO_PISO = g; return dict(parts=dict(Track=[L.objeto('Trilho', col)]), origin=(2, 0, PISO2), attach=dict(Start=(0, 0, PISO2 + .05), End=(4, 0, PISO2 + .05)))


rec('UPT-INF-052', 'FloorLineTrack', 'Trilho de piso da linha pessoal, módulo de 4 studs', 'infrastructure', b_piso, F('estacao2', 'trilho_piso', ['Estacao (trecho)'], [2, 3, 4]), tex=512, front='-y', refs=['VHS-02A', 'REF-005'], tags=['Anchor', 'Kit'], use='Trilho embutido por onde corre o FloorCar da linha do trabalhador.')


def b_luzes(col):
    m = mats(); alto3.mats(); P = {}
    a = alto3.fio_luz(col, V((-5, 0, 0)), V((5, 0, 0)), m, 10, .7); P['StringLights'] = [a]; L = Lote(); alto3.lanterna(L, (0, 0, 0), m); q = L.objeto('Lanterna', col); q.location = (7.5, 0, -.5); P['HangingLantern'] = [q]
    g = adereco.farol(col, V((9.5, 0, -.5)), 'Farol'); f = usa(col, 'Farol')[0]; P['BeaconBase'] = [f]; P['BeaconReflector'] = [g]; return dict(parts=P, origin=(0, 0, 0), pivots=dict(HangingLantern=(7.5, 0, -.5), BeaconBase=(9.5, 0, -.5), BeaconReflector=(9.5, 0, -.5)), motion=dict(BeaconReflector=('rotate', (0, 0, 1), 0, 360)))


rec('UPT-INF-053', 'LightKit', 'Cordão de luzes de 10 studs, lanterna e giroflex', 'infrastructure', b_luzes, F('alto3/adereco', 'fio_luz, lanterna, farol', ['Fio_luz', 'Farol0', 'Farol0_giro', 'Praca (lanternas)'], [1, 3, 4]), tex=512, front='-y', orig='ponto de fixação do cordão', refs=['VHS-01C', 'VHS-03A', 'REF-008'], tags=['Lamp', 'Alert', 'Kit'], use='Luzes de ambiente e aviso giratório da virada.')


def b_sinal(col):
    b, h = adereco.sinaleiro(col, (0, 0, 0)); c = [o for o in raizes(col) if o not in (b, h)]; return dict(parts=dict(Box=c, Flag=[b], Hammer=[h]), origin=(0, 0, 0), pivots=dict(Flag=tuple(b.location), Hammer=tuple(h.location)), motion=dict(Flag=('rotate', (0, 1, 0), 0, 80), Hammer=('rotate', (1, 0, 0), 0, 35)))


rec('UPT-INF-054', 'RailSignaler', 'Aviso mecânico do corrimão: bandeira e martelo', 'infrastructure', b_sinal, F('adereco', 'sinaleiro', ['Sinaleiro', 'Sinal_bandeira', 'Sinal_martelo'], [1]), tex=512, front='-x', orig='centro da caixa', refs=['VHS-01C', 'REF-008-Q3'], tags=['Alert', 'Animatable'], use='Toca e levanta a bandeira pouco antes das 18h.')
