# elenco3.py: gente e objetos novos da Fita 03. Nico, a caixa que abre com as latas de café, o avião da criança, os sacos presos por mosquetão, o cesto.
from personagens import *
from adereco import _mats as _ma
from alto3 import lata, mats, ALCA_CX
from mapa import *


def cabelo_nico(b):
    """cabelo curto, cinza-escuro, repartido de lado, com topete penteado para a direita dele; bigode e barba curta"""
    gr = material('nico_cabelo', '#5b6068', .60, var=.25, escala=2.4, padrao='madeira', cor2='#30343b', sujeira=.03, bump=.04, pu=6.0, pv=.06, forca=.8); L = Lote()
    def casco(u, v):
        t = 2 * math.pi * u; c, s = math.cos(t), math.sin(t); fr = max(0, s); bk = max(0, -s); lim = .02 + .33 * fr ** .5 - .30 * bk ** .5 + .05 * abs(c) * fr; zt = HZ + .135 + .07 * fr * max(0, 1 - abs(c - .15)) + .05 * max(0, c) * fr
        z = zt - (zt - lim) * v ** 1.15; k = math.sin(math.pi / 2 * min(1, v * 1.6 + .02)) ** .52 * (1.100 - .05 * max(0, v - .6) / .4); s_ = min(1, max(0, (z - HZ + .2) / .2)); k = max(k, 1 - .35 * (1 - math.sqrt(1 - s_ * s_)) + .07) if z <= HZ else k
        r = raio(t, k) * (1 + .018 * math.sin(t * 15 + 2 * v) * min(1, v * 3)); dx = .05 * (1 - v)
        return (r * c + dx, r * s * 1.01, z + CZ + .012 * math.sin(t * 15) * v)
    L.grade(104, 18, casco, gr, uvs=.10)
    for i in range(12): x = -.34 + i * .062; L.tubo([(x - .10, .10, CZ + HZ + .05), (x - .02, .40, CZ + HZ + .085 + .025 * math.sin(math.pi * i / 11)), (x + .09, frente(min(.5, abs(x + .09))) + .03, CZ + .49)], .066, gr, 7)      # topete penteado de lado
    for s in (-1, 1): L.caixa((s * .585, .10, CZ + .06), (.05, .22, .34), gr, b=.02)
    # barba curta e bigode
    def f(u, v): t = math.pi * (-.02 + 1.04 * u); q = abs(2 * u - 1); a = -.40 + .42 * q ** 2.4; c = -.615 + .18 * q ** 3; w = math.sin(math.pi * v); r = raio(t, 1.012 + .045 * w ** .6 - .16 * max(0, v - .75) / .25) * (1 + .008 * math.sin(u * 70)); return (r * math.cos(t), r * math.sin(t), CZ + a + (c - a) * v)
    L.grade(60, 10, f, gr, uvs=.1)
    for sg in (-1, 1): L.tubo([(sg * x, frente(x) + .040 - .018 * i / 4, CZ - .135 - .008 * i - .012 * (i > 3)) for i, x in enumerate((.005, .06, .12, .18, .235))], .040, gr, 7)
    return L


def nico(col):
    pele = material('nico_pele', '#b9825f', .55, var=.06, escala=1.4, bump=.015, sujeira=0, sss=.08, forca=.15); cam = material('nico_camisa', '#6d8296', .85, var=.10, padrao='tecido', bump=.015, sujeira=.10, forca=.3); av = material('nico_avental', '#c99a2e', .85, var=.22, escala=1.6, padrao='tecido', cor3='#7a5a22', sujeira=.45, bump=.02, forca=.35); cal = material('nico_calca', '#3d3a36', .85, padrao='tecido', bump=.015)
    couro = material('couro', '#5a3820', .55); met = material('cobre_novo', PALETA['cobre'], .3, 1); aco = material('aco_novo', '#b9bec4', .28, 1); b = Boneco('Nico', col, dict(pele=pele, tronco=cam, quadril=cal, coxaE=cal, coxaD=cal, pernaE=cal, pernaD=cal, bracoE=cam, bracoD=cam), esc=1.0, larg=.98); T, Q = b.L['tronco'], b.L['quadril']
    for l in 'ED': b.L['ant' + l].caixa((0, 0, -.02), (.78, .93, .30), cam, b=.08); b.L['ant' + l].caixa((0, 0, -.18), (.80, .95, .08), material('nico_dobra', '#7f93a6', .85, padrao='tecido', bump=.01), b=.03)      # manga arregaçada
    T.caixa((0, .035, .46), (1.42, .87, .88), av, b=.06); T.caixa((0, .445, .98), (.92, .05, .50), av, b=.02)
    for s in (-1, 1): T.caixa((s * .39, .0, 1.44), (.12, .85, .05), av, b=.02); T.caixa((s * .39, .445, 1.33), (.12, .05, .2), av, b=.02); T.esfera((s * .39, .48, 1.19), .045, met, 10, 6, (1, .5, 1))
    T.caixa((-.05, .475, .52), (.70, .05, .34), av, b=.03); T.caixa((.20, .50, .74), (.09, .03, .20), material('papel_txt', '#f4ead2', .8, bump=0, var=0, sujeira=0), rot=(0, 6, 0), b=.01); T.caixa((-.02, .50, .78), (.05, .05, .26), material('lapis', '#e0a02c', .5), rot=(0, -6, 0), b=.02)
    T.caixa((.50, .47, 1.02), (.26, .02, .12), material('patch', '#f2f0ea', .7, bump=.01), b=.008); [T.caixa((0, .44, z), (.05, .03, .05), met, b=.01) for z in (1.32,)]; T.caixa((0, .02, 1.42), (.74, .72, .10), cam, b=.04)
    Q.caixa((0, .02, -.03), (1.42, .93, .40), av, b=.06); Q.caixa((0, 0, .17), (1.47, .97, .14), couro, b=.05); Q.tubo([(.50 + .08 * math.cos(t), .54, .04 + .12 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 15)[:-1]], .026, aco, 7, True); Q.caixa((-.50, .53, -.02), (.34, .05, .40), material('pano_prato', '#e2d6bd', .9, padrao='tecido'), b=.02)
    for l in 'ED': b.L['coxa' + l].caixa((-.01 if l == 'E' else .01, .39, -.40), (.62, .07, .86), av, b=.03)
    botas(b, couro, material('sola', '#1b1816', .9), met, bico=True, alta=True); H = cabelo_nico(b)
    b.fecha(dict(pele=pele, sobr=material('nico_sobr', '#3b3c40', .85, bump=.02), a=.118, b=.135, iris='#33434d', labio='#7a4437', esp=.034, compr=.155, nar=pele)); o = H.objeto('Nico_cabelo', b.col, ang=50); o.parent = b.ob['cabeca']
    # óculos de trabalho pendurados no pescoço por um cordão
    L = Lote(); ar = material('oculos_nico', '#2a2c30', .3, var=.1, bump=0, coat=.7); vi = material('lente', '#cfe5e4', .05, var=0, sujeira=0, bump=0, alfa=.25)
    for s in (-1, 1): L.tubo([(s * .205 + .165 * math.cos(t), 0, -.02 + .135 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 21)[:-1]], .028, ar, 7, True); L.torno([(1e-4, 0), (.15, 0)], vi, Tr(s * .205, 0, -.02) @ Rx(-90) @ Matrix.Diagonal((1, .84, 1, 1)), 16, tampa=False); L.tubo([(s * .37, 0, .03), (s * .40, -.03, .10), (s * .36, -.02, .16)], .022, ar, 6)
    L.tubo([(-.045, .01, .0), (0, .02, .03), (.045, .01, .0)], .024, ar, 6); L.tubo([(-.36, -.02, .16), (-.34, -.05, .46), (-.30, -.14, .70)], .016, material('cordao_oc', '#8a2f22', .8, bump=0), 5); L.tubo([(.36, -.02, .16), (.34, -.05, .46), (.30, -.14, .70)], .016, material('cordao_oc', '#8a2f22', .8, bump=0), 5)
    o = L.objeto('Nico_oculos', b.col); o.parent = b.ob['tronco']; o.location = (0, .555, .78); o.rotation_mode = 'QUATERNION'; b.extra['oculos'] = o
    L = Lote(); r = material('nico_ruga', '#a06d4d', .7, bump=0)
    for s in (-1, 1): L.tubo([(s * .36, frente(.36) + .002, CZ + .07), (s * .42, frente(.42) + .002, CZ + .045), (s * .46, frente(.46) + .002, CZ + .08)], .007, r, 5); L.tubo([(s * .15, frente(.15) + .002, CZ - .080), (s * .22, frente(.22) + .002, CZ - .095), (s * .30, frente(.3) + .002, CZ - .075)], .007, r, 5); L.esfera((s * .32, frente(.32) - .030, CZ - .12), .105, material('nico_bochecha', '#bd8361', .55, var=.05, sss=.08, bump=0, sujeira=0), 16, 10, (1.0, .36, .72))
    o = L.objeto('Nico_marcas', b.col); o.parent = b.ob['cabeca']; return b


DIM_CX = (1.25, 1.05, .98)


def pacote3(col):
    """a mesma encomenda ROOF 7 por fora, agora oca e com tampa. Tampa com dobradiça no lado -x. Dentro: palha e seis latas de café. Origem no centro da caixa"""
    m = _ma(); L = Lote(); x, y, z = DIM_CX; e = .05; pa = m['papelao']; zt = z / 2 - .10      # a tampa leva os últimos .10
    for s in (-1, 1): L.caixa((s * (x / 2 - e / 2), 0, (zt - z / 2) / 2), (e, y, zt + z / 2), pa, b=.012); L.caixa((0, s * (y / 2 - e / 2), (zt - z / 2) / 2), (x, e, zt + z / 2), pa, b=.012)
    L.caixa((0, 0, -z / 2 + e / 2), (x, y, e), pa, b=.01); q = -.44
    for s in (-1, 1): L.caixa((s * (x / 2 + .004), 0, q * .92), (.03, y + .03, .075), m['fita'], b=.01); L.caixa((0, s * (y / 2 + .004), q * .92), (x + .03, .03, .075), m['fita'], b=.01)
    for s in (-1, 1):
        for r in (-1, 1): L.caixa((s * (x / 2 - .02), r * (y / 2 - .02), (zt - z / 2) / 2 - .005), (.085, .085, zt + z / 2 + .01), m['cobre'], b=.02)
    lb = material('etiqueta', '#9c1111', .5, var=.03, sujeira=.05, bump=0); w = material('papel_txt', '#f4ead2', .8, bump=0, var=0, sujeira=0)
    for s in (-1, 1): L.caixa((s * (x / 2 + .008), 0, .0), (.02, .86, .56), lb, b=.005); L.caixa((s * (x / 2 + .012), 0, -.165), (.02, .80, .17), w, b=.003)
    for g in (0, 180): L.M = Rz(g); L.tubo([(-.30, -y / 2 - .02, -.16), (-.30, -y / 2 - .22, -.20), (-.22, -y / 2 - .25, -.21), (.22, -y / 2 - .25, -.21), (.30, -y / 2 - .22, -.20), (.30, -y / 2 - .02, -.16)], .055, m['verm'], 9); [L.caixa((s * .30, -y / 2 - .02, -.16), (.16, .07, .18), m['aco'], b=.02) for s in (-1, 1)]
    L.M = Matrix(); pl = material('palha_caixa', '#d8b566', .9, padrao='palha', cor2='#8a6428', bump=.05, pu=.5, pv=.5); L.grade(14, 12, lambda u, v: ((u - .5) * (x - 2 * e), (v - .5) * (y - 2 * e), -.02 + .06 * math.sin(u * 19) * math.cos(v * 17)), pl, uvs=.2); random.seed(3)
    for i in range(34): a = V((random.uniform(-.5, .5), random.uniform(-.42, .42), random.uniform(.0, .12))); d = V((random.uniform(-.2, .2), random.uniform(-.2, .2), random.uniform(-.02, .10))); L.cil(a, a + d, .010, pl, 4)
    o = L.objeto('Pacote', col, ang=40); o.rotation_mode = 'QUATERNION'
    for s, g in ((-1, -90), (1, 90)): M = Tr(s * (x / 2 + .026), 0, .07) @ Rz(g); t = texto('ROOF 7', .30, w, col, M, 'ariblk.ttf', .004, nome='Pacote_txt', larg=.76); t.parent = o; t = texto('UPPER DISTRICT', .13, material('etiq_txt', '#8f1512', .8, bump=0, var=0, sujeira=0), col, Tr(s * (x / 2 + .028), 0, -.165) @ Rz(g), 'ariblk.ttf', .003, nome='Pacote_txt2', larg=.72); t.parent = o
    # tampa: origem na dobradiça (-x/2, 0, zt)
    T = Lote(); T.M = Tr(x / 2, 0, -zt); T.caixa((0, 0, z / 2 - .05), (x, y, .10), pa, b=.02); T.caixa((0, 0, z / 2 + .004), (.15, y * .98, .012), material('fita_parda', '#c9a26a', .3, var=.05, bump=0), b=.004); T.caixa((0, 0, .44 * .92 + .012), (x + .03, y + .03, .060), m['fita'], b=.012); [T.caixa((s * (x / 2 - .02), r * (y / 2 - .02), z / 2 - .045), (.09, .09, .115), m['cobre'], b=.02) for s in (-1, 1) for r in (-1, 1)]
    T.caixa((0, 0, z / 2 + .03), (.42, .34, .06), m['aco'], b=.015); [T.cil((a, b, z / 2 + .05), (a, b, z / 2 + .085), .03, m['latao'], 6) for a in (-.16, .16) for b in (-.12, .12)]; T.tubo([(.13 * math.cos(t), 0, z / 2 + .155 + .13 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 19)[:-1]], .036, m['aco'], 8, True); T.caixa((x / 2 + .02, 0, zt + .01), (.05, .16, .14), m['latao'], b=.015)
    t = T.objeto('Pacote_tampa', col, ang=40); t.rotation_mode = 'QUATERNION'
    latas = [lata_cafe(col, f'Lata{i}', ('verm', 'petro', 'verm', 'petro', 'verm', 'petro')[i]) for i in range(6)]; return o, t, latas


LATAS_CX = [(-.36 + .36 * (i % 3), -.21 + .42 * (i // 3), -.13) for i in range(6)]; DOBRA_CX = (-.625, 0, .39)


def lata_cafe(col, nome, c, r=.155, h=.44):
    """latinha de café com rótulo creme dos dois lados. Origem na base"""
    m = _ma(); L = Lote(); m = dict(m, verm=m['verm'], petro=m['petro']); lata(L, (0, 0, 0), m, r, h, c); o = L.objeto(nome, col, ang=50); o.rotation_mode = 'QUATERNION'; tx = material('etiq_txt', '#8f1512', .8, bump=0, var=0, sujeira=0)
    for g in (0, 90, 180, 270): t = texto('COFFEE', .115, tx, col, Rz(g) @ Tr(0, -r * 1.02, h * .5), 'ariblk.ttf', .004, nome=nome + '_t', larg=.20); t.parent = o
    return o


def aviao(col):
    """aviãozinho de madeira pintado, com rodas. Olha para +y; origem no olhal do nariz. Preso por um cordão"""
    m = _ma(); L = Lote(); vm = material('brinq_verm', '#c23a22', .5, var=.1, sujeira=.2, coat=.3); am = material('brinq_amar', '#e2a92f', .5, var=.1, sujeira=.2, coat=.3)
    L.caixa((0, -.42, 0), (.19, .84, .20), vm, b=.07); L.caixa((0, -.30, .06), (1.05, .26, .05), am, b=.02); L.caixa((0, -.78, .03), (.44, .15, .04), am, b=.015); L.caixa((0, -.79, .13), (.04, .15, .22), am, b=.015); L.esfera((0, -.44, .13), .075, m['aco'], 10, 6); L.caixa((0, .015, 0), (.40, .025, .06), m['madeira'], rot=(0, 25, 0), b=.01)
    for s in (-1, 1): L.cil((s * .16, -.22, -.17), (s * .21, -.22, -.17), .085, m['ferro'], 14); L.cil((s * .10, -.22, -.08), (s * .16, -.22, -.17), .018, m['aco'], 5)
    L.tubo([(.0 + .04 * math.cos(t), .04, .04 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 9)[:-1]], .012, m['latao'], 5, True); o = L.objeto('Aviao', col); o.rotation_mode = 'QUATERNION'; return o


def saco(col, nome, c='#b79a63'):
    """saco de pano amarrado no alto, com alça e argola. Origem na argola; o volume pende para -z"""
    m = _ma(); L = Lote(); p = material('saco_' + c, c, .95, var=.2, padrao='tecido', bump=.03, sujeira=.35, forca=.4); L.torno([(.05, -.10), (.11, -.18), (.08, -.24), (.26, -.40), (.40, -.66), (.42, -.95), (.32, -1.18), (.1, -1.25)], p, n=16); L.torno([(.10, -.20), (.12, -.215), (.10, -.235)], m['corda'] if 'corda' in m else m['fita'], n=12, tampa=False); L.tubo([(.07 * math.cos(t), 0, -.03 + .07 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 11)[:-1]], .022, m['aco'], 6, True); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def argola(L, m): L.tubo([(.07 * math.cos(t), 0, -.03 + .07 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 11)[:-1]], .022, m['aco'], 6, True)


def balde(col, nome, c='#3f7f78'):
    """balde de lata com alça. Origem na argola da alça, no alto; o balde pende para -z e tem a boca virada para a argola"""
    m = _ma(); L = Lote(); p = material('balde_' + c, c, .45, .35, var=.15, sujeira=.35); argola(L, m)
    L.torno([(1e-3, -1.24), (.30, -1.24), (.44, -.52), (.47, -.50), (.44, -.48), (.40, -.52), (.27, -1.18), (1e-3, -1.18)], p, n=20, tampa=False); L.torno([(.355, -.98), (.375, -.98), (.392, -.90), (.37, -.90)], m['aco'], n=20, tampa=False)
    L.tubo([(.45 * math.cos(t), 0, -.52 + .45 * math.sin(t)) for t in np.linspace(0, math.pi, 13)], .022, m['aco'], 6); return L.objeto(nome, col)


def caixotinho(col, nome, c='#8a5a2e'):
    """caixote de ripas com alça de corda. Origem na argola, no alto; pende para -z"""
    m = _ma(); L = Lote(); p = material('ripa_' + c, c, .8, var=.25, padrao='madeira', sujeira=.3); esc = material('ripa_dentro', '#2c1c10', .95, bump=0); argola(L, m); L.caixa((0, 0, -.86), (.78, .78, .70), esc)
    for z in (-.60, -.86, -1.12):
        for q in (-1, 1): L.caixa((0, q * .41, z), (.90, .06, .20), p, b=.012); L.caixa((q * .41, 0, z), (.06, .90, .20), p, b=.012)
    for x in (-1, 1):
        for y in (-1, 1): L.caixa((x * .43, y * .43, -.86), (.10, .10, .78), p, b=.012); L.tubo([(0, 0, -.10), (x * .43, y * .43, -.48)], .026, m['fita'], 6)
    for x in (-.28, 0, .28): L.caixa((x, 0, -.49), (.25, .86, .05), p, b=.012); L.caixa((x, 0, -1.22), (.25, .86, .05), p, b=.012)
    return L.objeto(nome, col)


def cesto(col):
    """cesto de vime com alça e pano. Origem no centro do fundo; a boca fica para +z"""
    m = _ma(); L = Lote(); v = material('vime', '#b8863f', .8, var=.2, padrao='palha', cor2='#6e4a1e', bump=.05, sujeira=.2, forca=.8, pu=.4, pv=.4); L.torno([(.36, 0), (.42, .08), (.50, .44), (.52, .50), (.47, .50), (.44, .40), (.36, .06), (1e-3, .05)], v, n=22, tampa=False); L.torno([(1e-3, 0), (.36, 0)], v, Rx(180), 22, tampa=False); L.tubo([(.50 * math.cos(t), 0, .48 + .52 * math.sin(t)) for t in np.linspace(0, math.pi, 13)], .035, v, 7); pn = material('pano_cesto', '#e8ddc4', .9, padrao='tecido', bump=.02); L.grade(16, 4, lambda a, b: ((.10 + .42 * b) * math.cos(2 * math.pi * a), (.10 + .42 * b) * math.sin(2 * math.pi * a), .50 + .05 * math.sin(a * 31) * b - .10 * (1 - b)), pn)
    for a, r in ((.4, .17), (2.4, .17), (4.4, .16)): L.esfera((.20 * math.cos(a), .20 * math.sin(a), .52), r, m['madeira'], 10, 7, (1.4, .8, .7))
    o = L.objeto('Cesto', col); o.rotation_mode = 'QUATERNION'; return o
