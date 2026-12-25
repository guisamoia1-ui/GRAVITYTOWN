# adereco.py: objetos de cena que se mexem. Cada função devolve o objeto (origem no ponto de uso).
from mapa import *


def _mats():
    return dict(papel=material('copo_papel', '#efe3c8', .75, var=.05, sujeira=.08, bump=.004), cobre=material('cobre_novo', PALETA['cobre'], .3, 1, var=.1, sujeira=.25, bump=.02), aco=material('aco_novo', '#b9bec4', .28, 1, var=.05, sujeira=.15, bump=.01),
                cafe=material('cafe', '#2a1208', .08, var=0, sujeira=0, bump=0, coat=.8), preto=material('tampa', '#1a1a1c', .38, var=.05, sujeira=.05, bump=.004), verm=material('vermelho_mun', PALETA['vermelho'], .42, var=.08, sujeira=.25, bump=.01, coat=.3),
                papelao=material('papelao', '#b1814f', .85, var=.1, escala=1.5, sujeira=.18, bump=.012), madeira=material('mad_caixote', '#a5763f', .75, var=.2, escala=1.1, padrao='madeira', cor2='#6b4523', sujeira=.3, bump=.02), ferro=material('ferro', '#4a4e53', .5, .85, var=.15, sujeira=.5, cor3='#6b3a20', bump=.02),
                jornal=material('jornal', '#ddd3b8', .9, var=.06, sujeira=.05, bump=.003), tinta=material('tinta', '#2a2723', .9, bump=0, var=0, sujeira=0), fita=material('fita_seg', '#d9822b', .75, padrao='tecido', var=.08, sujeira=.15), petro=material('petroleo_metal', PALETA['petroleo'], .45, .3, var=.12, sujeira=.35, bump=.015),
                creme=material('creme_metal', PALETA['creme'], .5, .1, var=.08, sujeira=.3, bump=.01), latao=material('latao', PALETA['latao'], .3, 1, var=.1, sujeira=.3, bump=.015))


def copo(col, nome, tampa=False):
    m = _mats(); L = Lote(); h = .84
    L.torno([(1e-3, .02), (.235, .02), (.245, 0), (.26, .02), (.335, h - .03), (.355, h - .01), (.35, h + .02), (.325, h + .005)], m['papel'], Tr(0, 0, -h / 2), 28, tampa=False)
    L.torno([(.31, .0), (.30, -.10)], m['papel'], Tr(0, 0, h / 2), 28, tampa=False)
    L.torno([(.2765, .20), (.3085, .52)], material('copo_faixa', PALETA['petroleo'] if tampa else PALETA['cobre'], .8, bump=.006, var=.05), Tr(0, 0, -h / 2) @ Matrix.Diagonal((1.012, 1.012, 1, 1)), 28, tampa=False)
    if not tampa:
        L.torno([(1e-3, 0), (.30, 0)], m['cafe'], Tr(0, 0, h / 2 - .09), 24, tampa=False)
    else:
        L.torno([(.36, -.10), (.40, -.10), (.41, -.02), (.40, .05), (.36, .08), (.34, .09), (.33, .15), (.29, .17), (1e-3, .165)], m['preto'], Tr(0, 0, h / 2), 32, tampa=False)
        L.torno([(.412, -.055), (.425, -.05), (.425, -.015), (.412, -.01)], m['cobre'], Tr(0, 0, h / 2), 32, tampa=False)
        for k in range(4):
            M = Tr(0, 0, h / 2) @ Rz(45 + 90 * k)
            L.M = M; L.caixa((.43, 0, -.06), (.07, .15, .30), m['cobre'], b=.02); L.caixa((.40, 0, .10), (.14, .12, .05), m['aco'], b=.015); L.cil((.455, -.05, .0), (.455, .05, .0), .03, m['aco'], 8); L.M = Matrix()
        L.M = Tr(0, .20, h / 2 + .16); L.caixa((0, 0, .03), (.20, .12, .09), m['preto'], b=.03); L.caixa((0, .01, .085), (.10, .05, .03), m['verm'], b=.01); L.M = Matrix()
        L.torno([(1e-3, .19), (.09, .185), (.10, .165)], m['verm'], Tr(0, -.08, h / 2), 16, tampa=False)
    o = L.objeto(nome, col, ang=40); o.rotation_mode = 'QUATERNION'
    # seta dupla da cidade (marca da cafeteria)
    if tampa:
        for a, r in ((0, .318), (180, .318)):
            t = texto('TOURIST', .15, material('papel_txt', '#f4ead2', .8, bump=0, var=0, sujeira=0), col, Rz(a) @ Tr(0, -r + .0, -.06), 'ariblk.ttf', .004, nome=f'{nome}_txt{a}', larg=.42); t.parent = o
    else:
        for a in (0, 180):
            G = Lote(); G.M = Rz(a); mt = material('papel_txt', '#f4ead2', .8, bump=0, var=0, sujeira=0)
            G.add([(-.05, -.298, -.12), (.0, -.298, -.12), (0, -.302, .0), (-.05, -.302, .0)], [(0, 1, 2, 3)], [], mt); G.add([(-.10, -.302, 0), (.05, -.302, 0), (-.025, -.306, .09)], [], [(0, 1, 2)], mt)
            q = G.objeto(f'{nome}_seta{a}', col); q.parent = o
    return o


def gotas(col, n=30):
    m = material('gota_cafe', '#8a4a1c', .04, var=0, sujeira=0, bump=0, coat=1); n_ = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'); n_.inputs['Transmission Weight'].default_value = .80; n_.inputs['IOR'].default_value = 1.33; R = []; random.seed(7); ms = []
    for r in (.035, .05, .07):
        L = Lote(); L.esfera((0, 0, 0), r, m, 16, 11, (1, 1, 1.0)); ms.append(L.malha(f'gota{r}'))
    for i in range(n):
        R.append(inst(random.choice(ms), col, Matrix(), f'Gota{i:02d}'))
    return R


def folha(L, mat, tinta, w, h, curva=.25, nx=8, ny=8, M=None):
    f = lambda u, v: ((u - .5) * w, curva * math.sin(u * math.pi * 1.3 + .4) * .5 + curva * .4 * math.sin(v * 4), (v - .5) * h)
    L.M = M or Matrix(); L.grade(nx, ny, f, mat); L.grade(nx, ny, lambda u, v: (lambda p: (p[0], p[1] + .006, p[2]))(f(1 - u, v)), mat)
    for s in (-1, 1):
        for i in range(7):
            v = .86 - i * .115; a, b = ((.06, .46), (.54, .94))[s > 0]; hh = .055 if i == 0 else .022
            P = []
            for k in range(4):
                u = a + (b - a) * k / 3; p = f(u, v); q = f(u, v + hh); P += [(p[0], p[1] - .006, p[2]), (q[0], q[1] - .006, q[2])]
            L.add(P, [(2 * k, 2 * k + 2, 2 * k + 3, 2 * k + 1) for k in range(3)], [], tinta)
    L.M = Matrix()


def jornal(col, nome, w=2.1, h=1.5, curva=.35):
    m = _mats(); L = Lote(); folha(L, m['jornal'], m['tinta'], w, h, curva); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def caixote_malha(nome='Caixote', t=(1.7, 1.5, 1.4), cheio=True):
    m = _mats(); L = Lote(); x, y, z = t
    if cheio: L.caixa((0, 0, 0), (x - .16, y - .16, z - .16), m['madeira'], b=.02)
    for s in (-1, 1):
        for i in range(4):
            q = -z / 2 + z * (i + .5) / 4
            L.caixa((0, s * (y / 2 - .05), q), (x - .06, .07, z / 4 - .05), m['madeira'], b=.02); L.caixa((s * (x / 2 - .05), 0, q), (.07, y - .06, z / 4 - .05), m['madeira'], b=.02)
        for r in (-1, 1): L.caixa((s * (x / 2 - .06), r * (y / 2 - .06), 0), (.19, .19, z), m['madeira'], b=.03); L.caixa((s * (x / 2 - .06), r * (y / 2 - .06), z / 2 - .1), (.22, .22, .12), m['ferro'], b=.02)
    if cheio:
        for i in range(4): L.caixa((-x / 2 + x * (i + .5) / 4, 0, z / 2 - .05), (x / 4 - .05, y - .1, .07), m['madeira'], b=.02)
    return L.malha(nome)


def pacote(col):
    m = _mats(); L = Lote(); x, y, z = 1.25, 1.05, .98
    L.caixa((0, 0, 0), (x, y, z), m['papelao'], b=.03); L.caixa((0, 0, z / 2 + .004), (x * .98, .16, .012), material('fita_parda', '#c9a26a', .3, var=.05, bump=0), b=.004)
    for q in (-.38, .38): L.caixa((q, 0, 0), (.09, y + .03, z + .03), m['fita'], b=.012)
    # etiqueta vermelha nas faces oeste e sul
    lb = material('etiqueta', '#c31f1c', .5, var=.03, sujeira=.05, bump=0)
    L.caixa((0, -y / 2 - .012, .10), (.60, .02, .46), lb, b=.005); L.caixa((-x / 2 - .008, 0, .16), (.02, .74, .42), lb, b=.005)
    # alça vermelha articulada, lado oeste
    L.tubo([(-x / 2 - .02, -.30, -.18), (-x / 2 - .22, -.30, -.22), (-x / 2 - .24, -.22, -.235), (-x / 2 - .24, .22, -.235), (-x / 2 - .22, .30, -.22), (-x / 2 - .02, .30, -.18)], .055, m['verm'], 8)
    for s in (-1, 1): L.caixa((-x / 2 - .02, s * .30, -.18), (.06, .16, .16), m['aco'], b=.02)
    o = L.objeto('Pacote', col); o.rotation_mode = 'QUATERNION'; w = material('papel_txt', '#f4ead2', .8, bump=0, var=0, sujeira=0)
    for M, l in ((Tr(0, -y / 2 - .024, .10), .54), (Tr(-x / 2 - .02, 0, .16) @ Rz(-90), .66)):
        t = texto('ROOF 7', .22, w, col, M, 'ariblk.ttf', .004, nome='Pacote_txt', larg=l); t.parent = o
    return o


def mosquetao(col, nome='Mosquetao', k=1.0):
    m = _mats(); L = Lote(); P = [(.10, -.20), (.13, -.06), (.17, .12), (.13, .24), (.0, .29), (-.13, .24), (-.17, .12), (-.13, -.12), (-.09, -.22), (0, -.27)]
    L.tubo([(x * k, 0, z * k) for x, z in P], .036 * k, m['aco'], 8, True); L.cil((.105 * k, 0, -.18 * k), (.165 * k, 0, .11 * k), .043 * k, m['cobre'], 10)
    for q in (-.05, .02): L.cil((.135 * k, 0, q * k), (.142 * k, 0, (q + .03) * k), .055 * k, m['cobre'], 10)
    o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def fita(col, nome='Cinta'):
    """tira de 1 unidade no eixo z, esticada por escala"""
    L = Lote(); L.caixa((0, 0, .5), (.17, .035, 1), _mats()['fita'], b=.01); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def carrinho(col, nome='Deslizador'):
    m = _mats(); L = Lote(); L.caixa((0, 0, 0), (.34, .40, .34), m['latao'], b=.06); L.tubo([(.0, .0, .17), (-.09, 0, .25), (-.09, 0, .35), (0, 0, .42), (.09, 0, .35), (.09, 0, .25), (0, 0, .17)], .034, m['aco'], 7); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def plataforma(col):
    m = _mats(); L = Lote(); W = 5.0
    for s in (-1, 1): L.caixa((0, s * 2.42, 0), (W, .22, .42), m['petro'], b=.04); L.caixa((s * 2.42, 0, 0), (.22, W, .42), m['petro'], b=.04)
    for i in range(16): L.caixa((-2.25 + i * .3, 0, .10), (.07, 4.8, .14), m['ferro'], b=.01)
    for i in range(5): L.caixa((0, -1.9 + i * .95, -.05), (4.8, .16, .2), m['ferro'], b=.02)
    # guarda e guia dos trilhos
    for x in (-2.9, 2.9):
        L.caixa((x * .92, 2.35, 1.6), (.3, .34, 3.4), m['petro'], b=.05); L.caixa((x * .92, 2.35, 3.2), (.5, .5, .3), m['cobre'], b=.05)
        for z in (.1, 3.0): L.cil((x - .20, 2.4, z), (x + .20, 2.4, z), .30, m['aco'], 18)
    L.caixa((0, 2.4, 3.2), (5.2, .22, .3), m['petro'], b=.04); L.tubo([(-2.4, -2.4, .2), (-2.4, -2.4, 1.2), (-2.4, -1.0, 1.2)], .06, m['cobre'], 8); L.tubo([(2.4, -2.4, .2), (2.4, -2.4, 2.0), (2.4, 2.2, 2.0)], .06, m['cobre'], 8); L.tubo([(-2.4, .4, .2), (-2.4, .4, 2.0), (-2.4, 2.2, 2.0)], .06, m['cobre'], 8)
    # gancho do pacote (ENGATE)
    e = ENGATE; L.caixa((e.x + .72, e.y, e.z - .2), (.3, 1.1, .2), m['petro'], b=.03); L.caixa((e.x + .85, e.y, e.z - .9), (.16, .3, 1.5), m['petro'], b=.03)
    for s in (-1, 1): L.caixa((e.x + .70, e.y + s * .62, e.z), (.5, .10, 1.2), m['aco'], b=.03); L.caixa((e.x, e.y + s * .62, e.z + .50), (.9, .10, .14), m['aco'], b=.03)
    # carga: caixotes, sacos, garrafas térmicas, com cintas
    cx = caixote_malha('Caixote'); o = L.objeto('Plataforma', col); o.rotation_mode = 'QUATERNION'; k = 0
    for x, y, z, r, s in ((-.55, 1.0, .92, 4, 1), (1.35, .95, .92, -3, 1), (1.3, -.75, .92, 2, 1), (-.35, .95, 2.32, -8, .95), (1.35, .85, 2.30, 6, .9), (-.3, -.65, .80, 0, .82)):
        q = inst(cx, col, Matrix(), f'Carga{k}'); q.parent = o; q.matrix_local = Tr(x, y, z) @ Rz(r) @ Matrix.Scale(s, 4); k += 1
    L = Lote(); jt = material('juta', '#b69a63', .95, padrao='tecido', var=.15, bump=.02); vt = material('vaso', '#a5522f', .8); fo = material('folha_v', '#55763a', .8, var=.3, bump=.02)
    L.esfera((1.25, -.75, 2.05), .62, jt, 16, 10, (1.1, 1.0, .75)); L.esfera((-.3, -.7, 1.72), .52, jt, 16, 10, (1.0, .9, .7)); L.torno([(.30, 0), (.38, .5), (.42, .52), (.42, .6)], vt, Tr(-.1, .9, 3.0), 16)
    for i in range(16): a = i * 2.4; L.esfera((-.1 + .28 * math.cos(a) * (i % 3 / 2), .9 + .28 * math.sin(a) * (i % 3 / 2), 3.75 + .06 * (i % 5)), .22, fo, 8, 6, (1, 1, .7))
    for q in ((-.55, 1.0), (1.35, .95)): L.tubo([(q[0] - .4, -1.6, .2), (q[0] - .4, -1.62 if q[0] > 0 else -1.4, 1.5), (q[0] - .4, .05, 3.15), (q[0] - .4, 1.8, 3.1), (q[0] - .4, 1.95, .2)], .05, m['fita'], 6)
    q = L.objeto('Carga_macia', col); q.parent = o
    # lanternas
    L = Lote()
    for x in (-2.4, 2.4): L.cil((x, 2.4, 3.4), (x, 2.4, 3.65), .12, m['cobre'], 10); L.esfera((x, 2.4, 3.8), .19, emissor('lamp_plat', '#ffb14a', 14), 12, 8)
    q = L.objeto('Plataforma_luz', col); q.parent = o
    t = texto('LIFT 2', .42, m['creme'], col, Tr(.4, -2.55, .0), 'ariblk.ttf', .01, nome='Plat_txt'); t.parent = o
    return o


def trava_plataforma(col):
    m = _mats(); L = Lote(); L.caixa((0, 0, .75), (.10, .10, 1.5), m['verm'], b=.03); L.caixa((0, 0, 1.55), (.18, .42, .18), m['aco'], b=.06); L.cil((0, -.16, 0), (0, .16, 0), .16, m['aco'], 14); o = L.objeto('Trava_plataforma', col); o.rotation_mode = 'QUATERNION'; return o


def trinco_suporte(col):
    m = _mats(); L = Lote(); L.caixa((-.02, 0, .34), (.09, .30, .70), m['aco'], b=.03); L.caixa((.17, 0, .68), (.44, .26, .09), m['aco'], b=.03); L.caixa((-.10, 0, .52), (.12, .12, .34), m['verm'], b=.03); L.cil((0, -.18, 0), (0, .18, 0), .09, m['cobre'], 12); o = L.objeto('Trinco', col); o.rotation_mode = 'QUATERNION'; return o


def alavanca(col):
    m = _mats(); L = Lote(); L.caixa((0, 0, .78), (.13, .16, 1.5), m['aco'], b=.04); L.torno([(.05, 0), (.10, .04), (.115, .20), (.10, .42), (.05, .47)], m['verm'], Tr(0, 0, 1.45), 14); L.cil((-.22, 0, 0), (.22, 0, 0), .2, m['latao'], 18); L.caixa((.0, -.12, .55), (.05, .08, .9), m['cobre'], b=.02); o = L.objeto('Alavanca', col); o.rotation_mode = 'QUATERNION'; return o


def engrenagem(col, nome, r, dentes, esp=.35, mat='latao'):
    m = _mats(); L = Lote(); a0 = 2 * math.pi / dentes; P = []; Rr = Rx(90)
    L.torno([(r * .70, -esp / 2), (r * .93, -esp / 2), (r * .93, esp / 2), (r * .70, esp / 2), (r * .70, -esp / 2)], m[mat], Rr, 48, tampa=False); L.torno([(r * .10, -esp * .7), (r * .24, -esp * .7), (r * .24, esp * .7), (r * .10, esp * .7)], m[mat], Rr, 24)
    for i in range(dentes): L.M = Ry(math.degrees(a0 * i)); L.caixa((0, 0, r), (a0 * r * .48, esp, r * .17), m[mat], b=.03)
    for i in range(6): L.M = Ry(60 * i); L.caixa((0, 0, r * .47), (r * .13, esp * .55, r * .52), m[mat], b=.03)
    L.M = Matrix(); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def relogio(col):
    m = _mats(); L = Lote(); R = Rx(90); b = material('esmalte', '#f3e6c4', .35, var=.05, sujeira=.18, bump=.004, emis=.35)
    L.torno([(1e-3, .02), (2.25, .02), (2.30, .0)], b, R, 48, tampa=False); L.torno([(2.28, .0), (2.28, .30), (2.42, .42), (2.62, .40), (2.72, .22), (2.72, -.4)], m['cobre'], R, 56, tampa=False)
    for i in range(60):
        L.M = Ry(6 * i); g = i % 5 == 0; L.caixa((0, -.05, 2.10 if g else 2.16), (.11 if g else .045, .03, .30 if g else .16), m['tinta'], b=.008)
        if g: L.esfera((0, -.40, 2.52), .055, m['latao'], 8, 5)
    L.M = Matrix(); L.cil((0, -.02, 0), (0, -.26, 0), .13, m['latao'], 16); o = L.objeto('Relogio', col); o.location = RELOGIO
    for i in range(1, 13):
        a = rad(30 * i); t = texto(str(i), .52, m['tinta'], col, Tr(RELOGIO + V((1.68 * math.sin(a), -.05, 1.68 * math.cos(a)))), 'georgiab.ttf', .01, nome=f'Rel_{i}')
    P = []
    for nome, c, w, mt, y in (('Ponteiro_h', 1.12, .17, 'tinta', -.10), ('Ponteiro_m', 1.72, .11, 'tinta', -.14), ('Ponteiro_s', 1.92, .05, 'verm', -.20)):
        L = Lote(); L.caixa((0, 0, c / 2 - .15), (w, .03, c + .3), m[mt], b=.012); L.caixa((0, 0, c * .80), (w * 1.7, .03, c * .22), m[mt], b=.03); q = L.objeto(nome, col); q.location = RELOGIO + V((0, y, 0)); q.rotation_mode = 'QUATERNION'; P.append(q)
    return P


def placa(col):
    """painel mecânico de abas: duas linhas; aba = bloco com o texto pintado dos dois estados"""
    m = _mats(); L = Lote(); L.caixa((0, .1, 0), (9.6, .5, 3.0), m['petro'], b=.10); L.caixa((0, -.12, 0), (9.1, .2, 2.6), m['ferro'], b=.05)
    for s in (-1, 1):
        for i in range(5): L.esfera((s * 4.62, -.18, -1.1 + i * .55), .10, emissor('lamp_placa', '#ffb14a', 9), 10, 6)
    L.caixa((0, .3, 1.75), (6.4, .3, .5), m['cobre'], b=.1); o = L.objeto('Placa', col); o.location = PLACA; ab = []
    tx = material('txt_placa', '#ffe9b8', .5, var=.03, sujeira=.0, bump=0, emis=1.6); fd = material('aba', '#14171b', .55, var=.1, sujeira=.1, bump=.004)
    linhas = {'A': ('GRAVITY UP', '60 SECONDS'), 'B': ('GRAVITY DOWN', 'MIND YOUR HEAD')}
    for k, z in ((0, .62), (1, -.62)):
        n = 12 if k == 0 else 14
        for e in 'AB':
            L = Lote(); w = 8.6 / 12
            for i in range(12): L.caixa((-4.3 + w * (i + .5), 0, .275), (w - .05, .06, .54), fd, b=.02); L.caixa((-4.3 + w * (i + .5), 0, -.275), (w - .05, .06, .54), fd, b=.02)
            q = L.objeto(f'Aba{k}{e}', col); q.location = PLACA + V((0, -.27, z)); q.rotation_mode = 'QUATERNION'
            t = texto(linhas[e][k], 1.18, tx, col, Tr(0, -.035, 0), 'ariblk.ttf', .006, nome=f'Aba{k}{e}_t', larg=8.4); t.parent = q; ab.append(q)
    return ab


def farol(col, p, nome):
    """giroflex âmbar: base fixa e refletor que gira"""
    m = _mats(); L = Lote(); L.cil((0, 0, 0), (0, 0, .14), .26, m['cobre'], 16); L.torno([(.21, .14), (.21, .42), (.15, .52), (1e-3, .55)], material('vidro_amb', '#ff9d2e', .1, alfa=.35, var=0, sujeira=0, bump=0), n=18, tampa=False); o = L.objeto(nome, col); o.location = p
    L = Lote(); L.caixa((0, 0, .28), (.05, .26, .24), m['aco'], b=.01); L.esfera((.07, 0, .28), .10, emissor('farol_luz', '#ff9a1f', 60), 10, 7); q = L.objeto(nome + '_giro', col); q.location = p; q.rotation_mode = 'QUATERNION'; return q


def cachorro(col):
    """corgi de blocos com colete de segurança; patas e rabo separados para nadar no ar"""
    m = _mats(); pelo = material('cao_pelo', '#c97a35', .85, var=.12, bump=.02); br = material('cao_branco', '#f1e6d2', .85, var=.05, bump=.02); pr = material('cao_preto', '#17120f', .4, bump=0); L = Lote()
    L.caixa((0, 0, .06), (.58, 1.22, .52), pelo, b=.14); L.caixa((0, .10, -.14), (.44, .92, .20), br, b=.08); L.caixa((0, .52, .02), (.50, .24, .46), br, b=.10)
    L.caixa((0, .74, .40), (.56, .50, .50), pelo, b=.13); L.caixa((0, 1.02, .30), (.28, .28, .22), br, b=.07); L.caixa((0, 1.16, .37), (.12, .06, .08), pr, b=.02); L.caixa((0, 1.0, .48), (.13, .1, .26), br, b=.04)
    for s in (-1, 1): L.caixa((s * .19, .66, .74), (.17, .10, .32), pelo, rot=(0, s * 12, 0), b=.05); L.esfera((s * .15, .985, .47), .045, pr, 8, 6)
    L.caixa((0, .02, .07), (.62, .20, .56), m['fita'], b=.05); L.caixa((0, .30, .07), (.61, .10, .55), m['petro'], b=.04); L.tubo([(-.07, .02, .36), (-.07, .02, .44), (.07, .02, .44), (.07, .02, .36)], .025, m['aco'], 6); o = L.objeto('Cao', col); R = {'cao': o}
    for i, (x, y) in enumerate(((-.19, .40), (.19, .40), (-.19, -.42), (.19, -.42))):
        L = Lote(); L.caixa((0, 0, -.13), (.19, .22, .32), pelo, b=.05); L.caixa((0, .03, -.29), (.20, .26, .12), br, b=.04); q = L.objeto(f'Cao_pata{i}', col); q.parent = o; q.location = (x, y, -.12); R[f'cao_pata{i}'] = q
    L = Lote(); L.caixa((0, -.10, .12), (.18, .22, .30), pelo, b=.08); L.caixa((0, -.12, .28), (.13, .16, .14), br, b=.05); q = L.objeto('Cao_rabo', col); q.parent = o; q.location = (0, -.58, .18); R['cao_rabo'] = q
    return R


def grampo(col):
    """garra que prende o bastão da filmadora no corrimão"""
    m = _mats(); L = Lote()
    for s in (-1, 1): L.caixa((s * .19, 0, -.06), (.07, .26, .40), m['graf'] if 'graf' in m else m['preto'], b=.02)
    L.caixa((0, 0, .15), (.46, .28, .09), m['preto'], b=.02); L.cil((-.34, 0, -.12), (.26, 0, -.12), .035, m['aco'], 8); L.caixa((-.38, 0, -.12), (.05, .05, .24), m['cobre'], b=.01); L.cil((0, 0, .15), (0, 0, .34), .075, m['preto'], 12); return L.objeto('Grampo', col)


# ---------------------------------------------------------------- Fita 01
def aba_letreiro(L, col, p, titulo, mat, m):
    """placa pendurada de viga, com o nome dos dois lados, de frente para quem anda pela rua"""
    x, y, z = p; L.cil((9.5, y, z + 1.05), (x - 1.25, y, z + 1.05), .06, m['ferro'], 7); L.tubo([(9.4, y, z + .3), (x + .9, y, z + 1.0)], .04, m['ferro'], 6); [L.cil((x + s * .85, y, z + 1.05), (x + s * .85, y, z + .5), .03, m['aco'], 5) for s in (-1, 1)]
    L.caixa((x, y, z), (2.5, .16, 1.0), mat, b=.05); [L.caixa((x, y + s * .09, z + a * .43), (2.4, .03, .06), m['latao'], b=.01) for s in (-1, 1) for a in (-1, 1)]
    a, b = titulo.split(' ', 1); tx = material('txt_aba', '#f7e9c6', .6, var=.03, sujeira=.03, bump=0, emis=.35)
    for g, s in ((0, -1), (180, 1)): [texto(t, .40, tx, col, Tr(x, y + s * .095, z + dz) @ Rz(g), 'ariblk.ttf', .008, larg=2.1) for t, dz in ((a, .20), (b, -.21))]


def elo_malha(k=1.0, giro=0):
    """um elo de corrente ao longo do eixo z"""
    L = Lote(); L.M = Rz(giro); P = [(.045 * math.cos(t) * k, 0, (.045 * math.sin(t) + (.05 if math.sin(t) >= 0 else -.05)) * k) for t in np.linspace(0, 2 * math.pi, 15)[:-1]]; L.tubo(P, .021 * k, _mats()['aco'], 6, True); return L.malha(f'Elo{k}_{giro}')


def caneca_malha(cor_='#2f7f82', nome='Caneca', cheia=True):
    """caneca esmaltada com filete e alça; origem no centro, alça para +x"""
    m = _mats(); e = material('esmalte_' + nome, cor_, .28, var=.08, sujeira=.18, bump=.006, coat=.5); f = material('filete', '#20262a', .4, bump=0); L = Lote(); h = .60
    L.torno([(1e-3, .02), (.25, .02), (.27, 0), (.285, .03), (.285, h), (.262, h), (.262, .05), (1e-3, .05)], e, Tr(0, 0, -h / 2), 30, tampa=False); L.torno([(.258, h - .012), (.262, h + .012), (.285, h + .012), (.291, h - .012)], f, Tr(0, 0, -h / 2), 30, tampa=False)
    L.tubo([(.27, 0, .19), (.40, 0, .20), (.47, 0, .10), (.47, 0, -.08), (.40, 0, -.17), (.27, 0, -.16)], .042, e, 9)
    if cheia: L.torno([(1e-3, 0), (.262, 0)], m['cafe'], Tr(0, 0, h / 2 - .10), 24, tampa=False)
    return L.malha(nome)


def cafe_malha():
    """superfície do café dele: domo de altura 1 (a escala z diz quanto incha); fosco para o reflexo não parecer esmalte vazio"""
    c = material('cafe_vivo', '#3a1a0a', .30, var=.05, sujeira=0, bump=0, spec=.18); L = Lote()
    L.torno([(1e-3, 1.0), (.07, .93), (.14, .72), (.20, .42), (.245, .12), (.2605, 0)], c, Tr(0, 0, 0), 30, tampa=False); return L.malha('CafeNivel')


def cinto_visitante(col, nome='Cinto_visitante', com_argola=True):
    """cinto de mola: um C que abraça a cintura e fecha na catraca. Referencial do corpo dele (x direita, y frente). Chaves abre1..3 desenrolam as pontas"""
    m = _mats(); lar, prof, r = 1.66, 1.12, .16; n = 14
    def meia(sg, ab):
        """metade do laço, da espinha (lado esquerdo, -x) até a ponta (lado direito); sg +1 pela frente"""
        q1, q2 = 90 * (1 - .22 * ab), 90 * (1 - ab); a, b = prof / 2 - r, lar - 2 * r; seg_ = [(a, 0, 8), (r * math.pi / 2, q1, 7), (b, 0, 16), (r * math.pi / 2, q2, 7), (a, 0, 8)]; p = np.array((-lar / 2, 0.0)); ang = 90.0; P = [(p.copy(), ang)]
        for L_, g, k in seg_:
            for _ in range(k): ang -= g / k / 2; p = p + L_ / k * np.array((math.cos(rad(ang)), math.sin(rad(ang)))); ang -= g / k / 2; P.append((p.copy(), ang))
        return [((x[0], sg * x[1]), sg * g) for x, g in P]
    def monta(ab):
        L = Lote(); fr, tr = meia(1, ab), meia(-1, ab)
        for lado, h, e0, e1, mt in ((fr, .30, 0, .055, m['fita']), (tr, .30, 0, .055, m['fita']), (fr, .07, .05, .066, m['creme']), (tr, .07, .05, .066, m['creme'])):
            sg = 1 if lado is fr else -1; V_ = []
            for (x, y), g in lado: nx, ny = -math.sin(rad(g)) * sg, math.cos(rad(g)) * sg; V_ += [(x + nx * e, y + ny * e, z) for e, z in ((e0, -h / 2), (e1, -h / 2), (e1, h / 2), (e0, h / 2))]
            k = len(lado); Q = [(4 * i + a, 4 * i + 4 + a, 4 * i + 4 + (a + 1) % 4, 4 * i + (a + 1) % 4) for i in range(k - 1) for a in range(4)]; Q = [q[::-1] for q in Q] if sg > 0 else Q; L.add(V_, Q, [], mt)
        def presa(lado, i, faz): (x, y), g = lado[i]; L.M = Tr(x, y, 0) @ Rz(g); faz(1 if lado is fr else -1); L.M = Matrix()
        # espinha: caixa da catraca com alça; frente: argola grande e etiqueta; ponta: trava
        L.M = Tr(-lar / 2 - .06, 0, 0); L.caixa((0, 0, 0), (.16, .46, .40), m['cobre'], b=.04); L.caixa((-.09, 0, .02), (.05, .30, .14), m['verm'], b=.02); L.cil((-.05, -.25, 0), (-.05, .25, 0), .06, m['aco'], 10); L.M = Matrix()
        def arg(s): L.caixa((0, .075 * s, .0), (.34, .06, .22), m['aco'], b=.02); L.tubo([(.17 * math.cos(t), .16 * s, -.02 + .17 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 21)[:-1]], .040, m['aco'], 8, True)
        def etq(s): L.caixa((0, .075 * s, 0), (.66, .03, .24), m['creme'], b=.01)
        def tra(s): L.caixa((0, .05 * s, 0), (.30, .14, .36), m['cobre'], b=.03)
        com_argola and presa(fr, 18, arg); presa(fr, 27, etq); presa(fr, 45, tra); presa(tr, 45, tra); return L
    o = monta(0).objeto(nome, col); o.rotation_mode = 'QUATERNION'
    for k, ab in (('abre1', .34), ('abre2', .67), ('abre3', 1.0)): __import__('personagens').chave(o, k, np.concatenate(monta(ab).v))
    return o


def rede_carga(col, pilha):
    """rede de carga: começa dobrada atrás da pilha e cobre as caixas (chave 'cobre')"""
    m = _mats(); c = material('corda', '#cdb68a', .95, var=.15, escala=3, bump=.01, sujeira=.1); x0, y0, _ = pilha
    def topo(x, y):      # altura da pilha com folga
        q = max(abs(x) / 1.32, abs(y) / 1.28); alto = 2.30 - .95 * sv_(max(0, (max(abs(x), abs(y)) - .42) / .5)); return alto if q < 1 else max(.10, alto - (q - 1) * 5.2)
    def sv_(t): t = min(1, max(0, t)); return t * t * (3 - 2 * t)
    def f(u, v, k):      # 0 dobrada nas mãos, 1 sobre as caixas, 2 no ar
        x = (u - .5) * 3.5; y = -1.75 + 3.5 * v
        if k == 1: return (x0 + x * .97, y0 + y * .97, topo(x, y) + .05)
        if k == 0: q = abs((v * 4) % 2 - 1); return (x0 + x * .34, y0 + 1.30 + .07 * (v - .5) + .05 * math.sin(9 * u + 5 * v), 2.72 - .85 * (1 - q) - .10 * math.sin(math.pi * u))
        return (x0 + x * .86, y0 + 1.15 - 2.7 * (1 - v), 3.15 + 1.35 * math.sin(math.pi * (1 - v) * .85) + .16 * math.sin(7 * u + 4 * v))
    def monta(k):
        L = Lote(); [L.tubo([f(i / 9, j / 22, k) for j in range(23)], .024, c, 5) for i in range(10)]; [L.tubo([f(i / 22, j / 9, k) for i in range(23)], .024, c, 5) for j in range(10)]; [L.tubo([f(i / 22, s, k) for i in range(23)], .055, m['fita'], 6) for s in (0, 1)]; [L.tubo([f(s, j / 22, k) for j in range(23)], .055, m['fita'], 6) for s in (0, 1)]; return L
    o = monta(0).objeto('Rede_carga', col, ang=60); __import__('personagens').chave(o, 'arco', np.concatenate(monta(2).v)); __import__('personagens').chave(o, 'cobre', np.concatenate(monta(1).v)); return o, f


def sinaleiro(col, p):
    """aviso mecânico no poste do corrimão: caixinha de cobre, bandeira vermelha que levanta e martelo que bate"""
    m = _mats(); L = Lote(); L.caixa((0, 0, 0), (.30, .34, .52), m['cobre'], b=.05); L.caixa((0, 0, .32), (.36, .40, .10), m['petro'], b=.03); L.torno([(.05, 0), (.15, .02), (.17, .10), (.12, .17), (.02, .20)], m['latao'], Tr(0, 0, .36), 16); L.esfera((-.02, -.20, .08), .10, emissor('sinal_luz', '#ff9a1f', 1), 12, 8); o = L.objeto('Sinaleiro', col); o.location = p
    L = Lote(); L.caixa((0, 0, .26), (.05, .05, .52), m['aco'], b=.01); L.caixa((-.24, 0, .44), (.46, .035, .26), m['verm'], b=.01); b = L.objeto('Sinal_bandeira', col); b.location = V(p) + V((-.18, 0, -.10)); b.rotation_mode = 'QUATERNION'
    L = Lote(); L.cil((0, 0, 0), (0, 0, .30), .018, m['aco'], 6); L.esfera((0, 0, .33), .055, m['aco'], 9, 6); h = L.objeto('Sinal_martelo', col); h.location = V(p) + V((.02, .22, .20)); h.rotation_mode = 'QUATERNION'; return b, h


def placa_viva(col, t_vira, seg0, n):
    """painel mecânico da torre. Antes: WELCOME TO / UPTOWN. Depois: GRAVITY UP e a contagem dos segundos, aba por aba. Devolve [(objeto, começo, fim)]"""
    m = _mats(); L = Lote(); L.caixa((0, .1, 0), (9.6, .5, 3.0), m['petro'], b=.10); L.caixa((0, -.12, 0), (9.1, .2, 2.6), m['ferro'], b=.05)
    for s in (-1, 1): [L.esfera((s * 4.62, -.18, -1.1 + i * .55), .10, emissor('lamp_placa', '#ffb14a', 9), 10, 6) for i in range(5)]
    L.caixa((0, .3, 1.75), (6.4, .3, .5), m['cobre'], b=.1); o = L.objeto('Placa', col); o.location = PLACA; tx = material('txt_placa', '#ffe9b8', .5, var=.03, sujeira=.0, bump=0, emis=1.6); fd = material('aba', '#14171b', .55, var=.1, sujeira=.1, bump=.004); ab = []; w = 8.6 / 12
    def aba(texto_, k, a, b):
        L = Lote(); [L.caixa((-4.3 + w * (i + .5), 0, s * .275), (w - .05, .06, .54), fd, b=.02) for i in range(12) for s in (-1, 1)]; q = L.objeto(f'Aba_{len(ab)}', col); q.location = PLACA + V((0, -.27, (.62, -.62)[k])); q.rotation_mode = 'QUATERNION'; t = texto(texto_, 1.18, tx, col, Tr(0, -.035, 0), 'ariblk.ttf', .006, nome=f'Aba_{len(ab)}_t', larg=8.4); t.parent = q; ab.append((q, a, b))
    aba('WELCOME TO', 0, -9, t_vira); aba('UPTOWN', 1, -9, t_vira); aba('GRAVITY UP', 0, t_vira, 999); [aba(f'{seg0 - i} SECONDS', 1, t_vira if i == 0 else t_vira + i, t_vira + i + 1) for i in range(n)]; return ab


def talher(col, nome='Colher'):
    m = _mats(); L = Lote(); L.esfera((0, 0, .30), .075, m['aco'], 12, 7, (1, .35, 1.4)); L.tubo([(0, 0, .22), (0, .01, 0), (0, 0, -.30)], .020, m['aco'], 7); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o
