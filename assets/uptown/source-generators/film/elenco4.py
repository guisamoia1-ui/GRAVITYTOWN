# elenco4.py: gente e objetos novos da Fita 04. June (visitante), a bolsa, o cachecol, o fecho do cinto dela, a caneca UPTOWN dele, o cesto do feirante.
from personagens import *
from adereco import _mats as _ma, cinto_visitante, elo_malha
from estacao2 import trava
from mapa import *


def cabelo_june(b):
    """chanel curto, castanho, com franja para o lado direito dela. Chave 'sobe': as pontas abrem e levantam quando o peso inverte"""
    ca = material('june_cabelo', '#6b3f22', .50, var=.22, escala=2.2, padrao='madeira', cor2='#3f2211', sujeira=0, bump=.035, pu=6.0, pv=.06, forca=.7, coat=.12)
    def monta(up):
        L = Lote()
        def casco(u, v):
            t = 2 * math.pi * u; c, s = math.cos(t), math.sin(t); fr = max(0, s); bk = max(0, -s); lim = -.36 + .70 * min(1, fr * 1.42) ** .75 - .03 * bk; zt = HZ + .10 + .05 * fr
            z = zt - (zt - lim) * v ** 1.12; k = math.sin(math.pi / 2 * min(1, v * 1.55 + .02)) ** .55 * (1.09 + .055 * max(0, v - .55) / .45 * (1 - fr)); q = min(1, max(0, (z - HZ + .2) / .2)); k = max(k, 1 - .35 * (1 - math.sqrt(1 - q * q)) + .07) if z <= HZ else k
            r = raio(t, k) * (1 + .016 * math.sin(t * 17 + 2.5 * v) * min(1, v * 3)); p = max(0, v - .35) / .65 * (1 - fr ** .5); r += up * .20 * p ** 1.5; z += up * (.34 * p ** 1.4 + .03 * math.sin(t * 9) * p) + .014 * math.sin(t * 17) * v
            return (r * c + .02 * (1 - v), r * s * 1.0 - .015 * (1 - v), z + CZ)
        L.grade(108, 20, casco, ca, uvs=.10)
        for i in range(9):      # franja: mechas que saem do repartido, à esquerda dela, e caem para a direita
            x0 = -.30 + .02 * i; x1 = -.44 + .115 * i; zb = CZ + .345 - .035 * math.sin(math.pi * i / 8) + (.03 if i in (0, 8) else 0) + up * .05 * math.sin(i * 2.1) ** 2
            L.tubo([(x0, .18, CZ + HZ + .085), (x0 * .6 + x1 * .4, .43, CZ + HZ + .075), (x1 * .85 + x0 * .15, frente(min(.5, abs(x1 * .9))) + .055, CZ + .50), (x1, frente(min(.54, abs(x1))) + .050 + up * .05, zb)], .068, ca, 7)
        return L
    o = monta(0).objeto('June_cabelo', b.col, ang=50); chave(o, 'sobe', np.concatenate(monta(1).v)); o.parent = b.ob['cabeca']; b.extra['cabelo'] = o


def cachecol(b):
    """volta grossa em torno do pescoço e duas pontas: uma na frente (esquerda dela), outra atrás. Chaves: meio (para fora), sobe, onda"""
    lã = material('june_lenco', '#e59a1f', .92, var=.20, escala=2.5, padrao='listra', cor2='#c9601c', cor3='#f1c14a', sujeira=.05, bump=.03, pu=.9, forca=.5); fr = material('june_franja', '#d9781f', .95, bump=0); tr = b.ob['tronco']; L = Lote(); n = 44
    for dz, r, e in ((0, .585, .135), (.13, .555, .115)): L.tubo([(r * math.cos(t) * (1.03), r * math.sin(t) * .98 + .02, 1.395 + dz + .030 * math.sin(3 * t + dz * 9)) for t in np.linspace(0, 2 * math.pi, n + 1)[:-1]], e, lã, 10, True)
    L.esfera((-.30, .60, 1.40), .145, lã, 12, 8, (1.0, .8, 1.0)); o = L.objeto('June_cachecol', b.col, ang=60); o.parent = tr; b.extra['cachecol'] = o
    def ponta(nome, raiz, lar, comp, fora, lado, sob_alca=False):      # sob_alca: a alça da bolsa segura a ponta, que só faz barriga
        def monta(est, onda=0.0):      # 0 pende, 1 na horizontal para fora, 2 para cima
            L = Lote(); R_ = V(raiz)
            def f(u, v, s):
                a = {0: 0.0, 1: math.pi / 2, 2: math.pi * .93}[est]; a = 0.0 if sob_alca else a; g_ = sob_alca * (0, .07, .11)[est]; d = V((lado * .10 * v, 0, 0)); w = comp * v; ex_ = fora * (.30 * math.sin(math.pi * min(1, v * 1.3)) if est == 2 and not sob_alca else .035 * math.sin(3 * v)); y = fora * w * math.sin(a) * .92 + ex_ + onda * fora * .10 * math.sin(3.4 * v) * v + g_ * math.sin(math.pi * v)
                return tuple(R_ + d + V(((u - .5) * lar * (1 - .10 * math.sin(math.pi * v)) + lado * (1.35 * v ** 1.2 if est == 2 else .55 * v if est else 0) * (not sob_alca) + onda * .06 * v * v, y + s * .022 * (1 if fora > 0 else -1), -w * math.cos(a) + .012 * math.sin(9 * v + 3 * u))))
            for s in (1, -1): L.grade(5, 12, lambda u, v: f(u if s * fora > 0 else 1 - u, v, s), lã, uvs=.5)
            for i in range(6): u = (i + .5) / 6; p = V(f(u, 1.0, 0)); q = V(f(u, .92, 0)); L.cil(p, p + (p - q).normalized() * .10, .022, fr, 5)
            return L
        o = monta(0).objeto(nome, b.col, ang=70); [chave(o, k, np.concatenate(m_.v)) for k, m_ in (('meio', monta(1)), ('sobe', monta(2)), ('onda', monta(0, 1.0)))]; o.parent = tr; b.extra[nome] = o
    ponta('June_ponta_f', (-.33, .66, 1.32), .27, .80, 1, -.6, True); ponta('June_ponta_t', (-.12, -.60, 1.36), .27, .95, -1, -.4)


def june(col):
    pele = material('june_pele', '#dba07a', .52, var=.05, escala=1.4, bump=.012, sujeira=0, sss=.09, forca=.12); jaq = material('june_jaqueta', '#1d3a6b', .80, var=.12, escala=1.4, padrao='tecido', cor3='#122546', sujeira=.10, bump=.018, forca=.35); jaq2 = material('june_jaqueta_b', '#142a50', .85, padrao='tecido', bump=.012); forro = material('june_forro', '#e9dcc0', .95, padrao='tecido', bump=.03)
    cal = material('june_calca', '#8c7657', .85, padrao='tecido', bump=.015, sujeira=.15); couro = material('couro', '#5a3820', .55); met = material('cobre_novo', PALETA['cobre'], .3, 1); lat = material('latao_j', '#d0a24a', .3, 1, var=.1, bump=0); b = Boneco('June', col, dict(pele=pele, tronco=jaq, quadril=cal, coxaE=cal, coxaD=cal, pernaE=cal, pernaD=cal, bracoE=jaq, bracoD=jaq, antE=jaq, antD=jaq), esc=.94, larg=.92); T, Q = b.L['tronco'], b.L['quadril']; g = .92
    # jaqueta: gola, zíper, bolsos, barra sanfonada, punhos, ombreiras costuradas
    T.caixa((0, 0, .62), (1.44 * g, .90, 1.36), jaq, b=.10); T.caixa((0, 0, -.06), (1.46 * g, .92, .22), jaq2, b=.06); T.caixa((0, .455, .66), (.075, .03, 1.30), lat, b=.01); T.caixa((.035, .475, .98), (.05, .02, .12), lat, b=.01)
    for s in (-1, 1): T.caixa((s * .37, .462, .34), (.40, .035, .34), jaq2, b=.025); T.caixa((s * .37, .476, .50), (.42, .03, .09), jaq, b=.02); T.esfera((s * .37, .496, .49), .030, lat, 8, 5, (1, .5, 1)); T.caixa((s * .13, .462, .66), (.04, .02, 1.28), jaq2, b=.006)
    T.caixa((.36, .470, 1.02), (.24, .02, .17), material('june_remendo', '#e59a1f', .8, padrao='tecido', bump=.01), rot=(0, -5, 0), b=.008); T.esfera((.36, .485, 1.02), .05, material('patch', '#f2f0ea', .7, bump=.01), 10, 6, (1, .2, 1))
    Q.caixa((0, 0, .14), (1.44 * g, .90, .16), couro, b=.04)
    for l in 'ED': b.L['ant' + l].caixa((0, 0, -.40), (.78, .93, .20), jaq2, b=.06); b.L['ant' + l].caixa((0, 0, -.05), (.76, .91, .60), jaq, b=.08); b.L['braco' + l].caixa((0, 0, .18), (.78, .93, .12), jaq2, b=.05) if False else None
    for l in 'ED': b.L['perna' + l].caixa((0, 0, -.30), (.64, .82, .13), cal, b=.05)      # barra dobrada
    botas(b, material('june_bota', '#7a4a28', .6, var=.2, bump=.03, sujeira=.25), material('sola', '#1b1816', .9), met, material('june_meia', '#e59a1f', .9), bico=False, alta=False)
    b.fecha(dict(pele=pele, sobr=material('june_sobr', '#4a2a16', .85, bump=.02), a=.130, b=.158, iris='#4d3216', labio='#a8504a', esp=.026, compr=.150, nar=pele)); cabelo_june(b); cachecol(b)
    L = Lote(); bo = material('june_bochecha', '#e08f72', .55, var=.05, sss=.09, bump=0, sujeira=0); sa = material('june_sarda', '#b87650', .7, bump=0)
    for s in (-1, 1): L.esfera((s * .335, frente(.335) - .030, CZ - .13), .10, bo, 16, 10, (1.0, .34, .70)); [L.esfera((s * (.20 + .055 * i), frente(.20 + .055 * i) + .001, CZ - .075 - .022 * (i % 2)), .0085, sa, 6, 4, (1, .4, 1)) for i in range(4)]
    o = L.objeto('June_marcas', b.col); o.parent = b.ob['cabeca']
    # alça da bolsa: cruza por cima do ombro direito; a bolsa em si pende de uma argola atrás dele
    L = Lote(); al = material('june_alca', '#6d4526', .6, var=.15, bump=.01); L.tubo([(.62, -.47, 1.24), (.62, -.40, 1.44), (.60, -.10, 1.475), (.56, .20, 1.46), (.44, .43, 1.30), (.24, .475, .92), (.02, .485, .52), (-.30, .478, .20), (-.62, .30, .02), (-.70, -.02, -.02), (-.58, -.36, .10), (-.20, -.475, .52), (.25, -.478, .98), (.62, -.47, 1.24)], .042, al, 7); L.tubo([(.62 + .08 * math.cos(t), -.50, 1.22 + .08 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 15)[:-1]], .020, lat, 6, True); o = L.objeto('June_alca', b.col, ang=60); o.parent = b.ob['tronco']; return b


ALCA_J = (.62, -.52, 1.16)      # argola da alça, no tronco dela


def bolsa(col):
    """bolsa de viagem pequena, caramelo, com adesivos e etiqueta. Origem na argola de cima; pende para -z"""
    m = _ma(); L = Lote(); c = material('bolsa_june', '#b8682c', .55, var=.18, escala=1.8, sujeira=.25, bump=.025, cor3='#6d3a18'); e = material('june_alca', '#6d4526', .6); lat = material('latao_j', '#d0a24a', .3, 1)
    L.tubo([(.06 * math.cos(t), 0, -.02 + .06 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 13)[:-1]], .018, lat, 6, True); L.tubo([(-.27, 0, -.36), (-.20, 0, -.16), (-.04, 0, -.05), (.04, 0, -.05), (.20, 0, -.16), (.27, 0, -.36)], .028, e, 7)
    L.caixa((0, 0, -.62), (.80, .34, .50), c, b=.09); L.caixa((0, 0, -.40), (.82, .36, .08), e, b=.03); [L.caixa((s * .22, 0, -.60), (.08, .37, .56), e, b=.02) for s in (-1, 1)]; [L.caixa((s * .22, .19, -.50), (.12, .03, .10), lat, b=.012) for s in (-1, 1)]; [L.caixa((s * .41, 0, -.62), (.03, .28, .40), e, b=.02) for s in (-1, 1)]
    for s in (-1, 1): L.cil((0, s * .165, -.64), (0, s * .180, -.64), .085, material('patch', '#f2f0ea', .7, bump=.01), 16); L.caixa((0, s * .178, -.64), (.09, .012, .09), m['verm'], rot=(0, 45, 0), b=.005)
    L.caixa((.33, .20, -.80), (.14, .02, .20), m['creme'], rot=(0, 10, 0), b=.01); return L.objeto('June_bolsa', col, ang=45)


def fecho_june(col):
    """o que falta prender: argola grande, giratória, embaixo do mostrador OPEN/LOCKED do cinto de visitante. Devolve cinto, caixa e tambor do mostrador, argola"""
    m = _ma(); ci = cinto_visitante(col, 'Cinto_june', False); cx, tb = trava(col, False, 'Fecho_june'); L = Lote(); L.tubo([(.165 * math.cos(t), 0, -.155 + .165 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 25)[:-1]], .036, m['aco'], 9, True); L.caixa((0, 0, .0), (.13, .07, .08), m['cobre'], b=.02); return ci, cx, tb, L.objeto('Argola_june', col)


def caneca_uptown(col):
    """a caneca dele: verde-escura, um pouco gasta, emblema da cidade, alça de metal e argola de segurança embaixo da alça. Origem no centro, alça para +x"""
    m = _ma(); e = material('esmalte_uptown', '#1d4a34', .30, var=.16, escala=2.2, sujeira=.42, bump=.010, coat=.45, cor3='#6b5a3a'); f = material('filete_up', '#c9a04e', .35, .9, var=.12, sujeira=.25, bump=.005); L = Lote(); h = .62
    L.torno([(1e-3, .02), (.26, .02), (.285, 0), (.300, .035), (.300, h), (.274, h), (.274, .05), (1e-3, .05)], e, Tr(0, 0, -h / 2), 34, tampa=False); L.torno([(.270, h - .012), (.274, h + .014), (.300, h + .014), (.307, h - .012)], f, Tr(0, 0, -h / 2), 34, tampa=False); L.torno([(.297, .02), (.308, .03), (.308, .07), (.299, .08)], f, Tr(0, 0, -h / 2), 34, tampa=False)
    L.tubo([(.285, 0, .20), (.42, 0, .21), (.50, 0, .11), (.50, 0, -.08), (.42, 0, -.18), (.285, 0, -.17)], .040, m['aco'], 10); [L.caixa((.30, 0, z), (.05, .12, .12), m['aco'], b=.015) for z in (.20, -.17)]
    L.tubo([(.47 + .075 * math.cos(t), 0, -.215 + .075 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 17)[:-1]], .020, f, 7, True)
    # emblema: duas setas opostas dentro de uma engrenagem, nas duas faces
    for g in (0, 180):
        L.M = Rz(g); q = lambda x, z: (x, -.300 - .004 + .5 * x * x / .30 * .95, z); L.tubo([q(.135 * math.cos(t), .135 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 25)[:-1]], .013, f, 6, True)
        for k in np.linspace(0, 2 * math.pi, 11)[:-1]: L.esfera(q(.160 * math.cos(k), .160 * math.sin(k)), .018, f, 6, 4)
        for s, x in ((1, -.045), (-1, .045)): L.tubo([q(x, -s * .070), q(x, s * .070)], .013, f, 6); L.tubo([q(x - .034, s * .035), q(x, s * .075), q(x + .034, s * .035)], .012, f, 6)
        L.M = Matrix()
    L.torno([(1e-3, 0), (.274, 0)], m['cafe'], Tr(0, 0, h / 2 - .09), 26, tampa=False); return L.objeto('Caneca_uptown', col, ang=45)


MQ_ARG = (.47, 0, -.215)      # argola de segurança da caneca, no referencial dela


def cesto_feira(col):
    """cesto de verduras com tampa de ripas e trinco de alavanca. Devolve corpo, tampa (dobradiça em +y, fundo) e trinco"""
    m = _ma(); L = Lote(); p = material('vime', '#b98a4a', .85, var=.25, padrao='palha', cor2='#7a5427', bump=.05, pu=.4, pv=.4, sujeira=.2); L.caixa((0, 0, .36), (1.5, 1.0, .72), p, b=.05); [L.caixa((0, 0, z), (1.56, 1.06, .07), m['madeira'], b=.02) for z in (.08, .68)]; random.seed(6)
    for i in range(22): L.esfera((random.uniform(-.6, .6), random.uniform(-.36, .36), .74 + random.uniform(0, .07)), .15, material(f'fruta{i % 3}', ('#d9772a', '#7f9b3a', '#b5382a')[i % 3], .6, bump=.01), 8, 6)
    L.caixa((0, -.55, .52), (.22, .06, .20), m['aco'], b=.02); o = L.objeto('Cesto_feira', col); T_ = Lote(); [T_.caixa((-.62 + i * .31, -.52, .03), (.20, 1.04, .05), m['madeira'], b=.012) for i in range(5)]; [T_.caixa((0, y, .07), (1.54, .12, .05), m['madeira'], b=.012) for y in (-.14, -.90)]; t = T_.objeto('Cesto_feira_tampa', col); K = Lote(); K.caixa((0, 0, .10), (.12, .05, .24), m['verm'], b=.015); K.cil((-.09, 0, 0), (.09, 0, 0), .035, m['aco'], 8); k = K.objeto('Cesto_feira_trinco', col); return o, t, k
