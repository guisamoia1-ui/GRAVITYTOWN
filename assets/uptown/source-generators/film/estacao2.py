# estacao2.py: Fita 02. Estação de entregas verticais ao lado do café: deck de aço, bancada, bandeja com trava, rede, vara de resgate, painel, plataforma e a estrutura alta onde o trilho some.
from chegada import *
from adereco import engrenagem, elo_malha, caixote_malha, mosquetao, _mats as _ma

ESM = dict(creme=('esmalte_placa', '#efe2c0'), petro=('esmalte_petro', '#1f6468'), verm=('esmalte_verm', '#b4281c'), verde=('esmalte_verde', '#2f8f4e'), ambar=('esmalte_ambar', '#e0a02c'))


def esm(k): n, c = ESM[k]; return material(n, c, .32, var=.06, sujeira=.22, bump=.006, coat=.35, cor3='#6b3a20')


def emp(p): return Tr(*p) @ Rz(-90)      # placa de frente para oeste (para a filmadora do poste)


def placa_esm(L, col, p, w, h, linhas, fundo='creme', tinta=None, M=None, borda='petro', tam=.3):
    """placa esmaltada com parafusos. linhas: [(texto, tamanho, dz)]"""
    m = mats(); M = M or emp(p); L.M = M; L.caixa((0, 0, 0), (w, .06, h), esm(borda), b=.03); L.caixa((0, -.028, 0), (w - .12, .03, h - .12), esm(fundo), b=.02); [L.cil((a * (w / 2 - .13), -.03, b * (h / 2 - .13)), (a * (w / 2 - .13), -.06, b * (h / 2 - .13)), .035, m['latao'], 8) for a in (-1, 1) for b in (-1, 1)]; L.M = Matrix()
    tx = m['tinta'] if fundo in ('creme', 'ambar') else m['creme']
    for t, s, dz in linhas: texto(t, s, tinta or tx, col, M @ Tr(0, -.048, dz), 'ariblk.ttf', .004, larg=w - .34)


def trilho_piso(L, m):
    """trilho rebaixado no piso, por onde corre o carrinho da linha de cada trabalhador"""
    for a, b in TRILHO_PISO:
        a, b = V((*a, PISO2)), V((*b, PISO2)); d = (b - a).normalized(); n = V((-d.y, d.x, 0)); ang = math.degrees(math.atan2(d.y, d.x)); c = (a + b) / 2; l = (b - a).length
        L.caixa(c + V((0, 0, .005)), (l + .5, .50, .03), m['haz'], rot=(0, 0, ang), b=.01); L.caixa(c + V((0, 0, .02)), (l + .3, .30, .03), m['ferro'], rot=(0, 0, ang), b=.01)
        for s in (-1, 1): L.cil(a + n * s * .11 + V((0, 0, .05)), b + n * s * .11 + V((0, 0, .05)), .035, m['aco'], 7)
        for i in range(int(l / .9) + 1): p = a + d * (.2 + i * .9); [L.cil(p + n * s * .20 + V((0, 0, .02)), p + n * s * .20 + V((0, 0, .05)), .03, m['latao'], 6) for s in (-1, 1)]


def rede_estacao(col):
    """rede de segurança. Chaves: 'cima' (18h, a rede cai para cima) e 'caixa' (o pacote empurra a malha)"""
    m = mats(); x0, x1, y0, y1 = NET; cxn, cyn = 7.90, 14.90
    def f(u, v, cima=0, cx=0):
        x, y = x0 + (x1 - x0) * u, y0 + (y1 - y0) * v; b = (math.sin(math.pi * u) * math.sin(math.pi * v)) ** .75; q = max(abs(x - cxn) / .62, abs(y - cyn) / .52); d = max(0, (q - 1)) * .55
        return (x, y, NET_Z + (-.42 + .60 * cima) * b + cx * .35 * math.exp(-(d / .95) ** 2) * min(1, 6 * min(u, 1 - u, v, 1 - v) + .1))
    def monta(c, k):
        L = Lote(); nu, nv = 20, 16
        for i in range(nu + 1): L.tubo([f(i / nu, j / 26, c, k) for j in range(27)], .024 if i % nu else .06, m['corda'], 5)
        for j in range(nv + 1): L.tubo([f(i / 32, j / nv, c, k) for i in range(33)], .024 if j % nv else .06, m['corda'], 5)
        return L
    o = monta(0, 0).objeto('Rede_estacao', col, ang=60); chave(o, 'cima', np.concatenate(monta(1, 0).v)); chave(o, 'caixa', np.concatenate(monta(0, 1).v)); return o


def moldura_rede(col):
    m = mats(); L = Lote(); x0, x1, y0, y1 = NET; a, b = x0 - .28, x1 + .1; c, d = y0 - .28, y1 + .02
    for x in (a, b):
        for y in (c, d):
            if x > 12: L.cil((x, y, PISO2), (x, y, NET_Z + .8), .15, m['petro'], 12)
            else: L.caixa((x, y, (NET_Z + .8) / 2), (.34, .34, NET_Z + .8), m['petro'], b=.05); L.caixa((x, y, .35), (.62, .62, .6), m['ferro'], b=.05); L.caixa((x, y, 1.35), (.38, .38, .9), m['haz'], b=.03)
            for z in (3.4, 6.2): L.torno([(.18, -.1), (.27, -.08), (.27, .08), (.18, .1)], m['cobre'], Tr(x, y, z), 14)
            L.torno([(.20, 0), (.30, .06), (.30, .22), (.12, .36)], m['latao'], Tr(x, y, NET_Z + .8), 14)
    for y in (c, d): L.caixa(((a + b) / 2, y, NET_Z + .42), (b - a, .16, .30), m['petro'], b=.03); L.caixa(((a + b) / 2, y, NET_Z + .60), (b - a, .30, .06), m['cobre'], b=.01); L.caixa(((a + b) / 2, y, NET_Z + .24), (b - a, .30, .06), m['petro'], b=.01)
    for x in (a, b): L.caixa((x, (c + d) / 2, NET_Z + .42), (.16, d - c, .30), m['petro'], b=.03); L.caixa((x, (c + d) / 2, NET_Z + .60), (.30, d - c, .06), m['cobre'], b=.01); L.caixa((x, (c + d) / 2, NET_Z + .24), (.30, d - c, .06), m['petro'], b=.01)
    for i in range(17): x = a + .35 + i * (b - a - .7) / 16; [L.cil((x, y + s * .02, NET_Z + .3), (x, y + s * .27, NET_Z), .02, m['ferro'], 5) for y, s in ((c, 1), (d, -1))]
    for i in range(13): y = c + .3 + i * (d - c - .6) / 12; [L.cil((x + s * .02, y, NET_Z + .3), (x + s * .27, y, NET_Z), .02, m['ferro'], 5) for x, s in ((a, 1), (b, -1))]
    for y in (c, d): L.cil((a, y, NET_Z + .9), (13.6, y, 14.2), .06, m['aco'], 7); L.caixa((13.5, y, 14.2), (.3, .6, .6), m['ferro'], b=.05); L.tubo([(a, y, NET_Z - 1.7), (a + 1.5, y, NET_Z + .2)], .07, m['petro'], 6)
    L.objeto('Rede_moldura', col)


def bancada(col):
    m = mats(); L = Lote(); c = BANC; w, d = 2.7, 1.55
    for a in (-1, 1): [L.cil((c.x + a * (w / 2 - .14), c.y + b * (d / 2 - .12), PISO2), (c.x + a * (w / 2 - .14), c.y + b * (d / 2 - .12), c.z - .2), .08, m['petro'], 9) for b in (-1, 1)]; L.caixa((c.x, c.y + a * (d / 2), c.z - .06), (w, .10, .34), m['petro'], b=.03); L.caixa((c.x, c.y + a * (d / 2), c.z + .12), (w, .14, .04), m['cobre'], b=.01)
    L.caixa((c.x, c.y, c.z - .22), (w - .1, d - .1, .06), m['ferro'], b=.01); L.caixa((c.x, c.y, .75), (w - .3, d - .3, .07), m['madc'], b=.02)
    for i in range(12): x = c.x - w / 2 + .14 + i * .22; L.cil((x, c.y - d / 2 + .06, c.z - .075), (x, c.y + d / 2 - .06, c.z - .075), .075, m['aco'], 12); [L.cil((x, c.y + s * (d / 2 - .03), c.z - .075), (x, c.y + s * (d / 2 + .07), c.z - .075), .035, m['latao'], 6) for s in (-1, 1)]
    L.caixa((c.x - w / 2 - .02, c.y, c.z + .06), (.09, d, .30), m['ferro'], b=.02); L.caixa((c.x - w / 2 - .075, c.y, c.z + .06), (.03, d - .2, .16), m['haz'], b=.005)
    # encomendas embaixo e ao lado, presas por argola e corrente curta; rolo de barbante, carimbo
    cx = caixote_malha('Caixote_rua', (1.5, 1.4, 1.25)); inst(cx, col, Tr(c.x - .55, c.y, 1.28) @ Matrix.Scale(.72, 4)); inst(cx, col, Tr(c.x + .62, c.y, 1.24) @ Rz(5) @ Matrix.Scale(.66, 4))
    L.cil((c.x + 1.05, c.y - .45, c.z + .02), (c.x + 1.05, c.y - .45, c.z + .30), .13, m['corda'], 14); L.cil((c.x + 1.05, c.y - .45, c.z), (c.x + 1.05, c.y - .45, c.z + .42), .03, m['aco'], 7)
    L.objeto('Bancada', col); P = Lote(); placa_esm(P, col, (c.x - w / 2 - .06, c.y, 1.75), 1.35, .62, (('PREPARE', .20, .12), ('RING UP. TAG ON.', .12, -.13)), 'petro'); P.objeto('Placas_bancada', col)


def suporte_filmadora(col):
    """poste dos horários, na boca da estação. A filmadora fica presa no braço dele, virada para dentro"""
    m = mats(); L = Lote(); p = V((CAMF.x - .55, CAMF.y, 0)); L.torno([(.42, 0), (.42, .10), (.20, .22), (.11, .5), (.10, 5.7), (.02, 5.85)], m['petro'], Tr(*p), 14); [L.torno([(.10, -.07), (.17, -.05), (.17, .05), (.10, .07)], m['cobre'], Tr(p.x, p.y, z), 12) for z in (1.2, 3.2, 4.0)]
    L.cil((p.x, p.y, 3.72), (CAMF.x - .10, p.y, 3.72), .05, m['aco'], 9); L.caixa((CAMF.x - .10, p.y, 3.76), (.24, .30, .20), m['preto'] if 'preto' in m else m['ferro'], b=.03); L.cil((CAMF.x - .10, p.y - .28, 3.76), (CAMF.x - .10, p.y + .16, 3.76), .035, m['latao'], 8)
    L.objeto('Poste_horarios', col); Q = Lote(); placa_esm(Q, col, (0, 0, 0), 1.9, 1.5, (('VERTICAL', .26, .50), ('DELIVERIES', .26, .24), ('ROOF 3   17:20', .16, -.06), ('ROOF 5   17:40', .16, -.27), ('ROOF 7   18:00', .16, -.48)), 'creme', M=Tr(p.x - .55, p.y - .16, 5.0)); Q.objeto('Placa_horarios', col)


def bandeja(col):
    """bandeja de carga que sai da plataforma: berço, encosto da trava. Origem no centro do tampo; anda com a plataforma e recolhe"""
    m = mats(); L = Lote(); w, d = 1.62, 1.30
    L.caixa((0, 0, -.06), (w, d, .10), m['cha'], b=.02); [L.caixa((s * w / 2, 0, .06), (.08, d, .26), m['petro'], b=.02) for s in (-1, 1)]; L.caixa((0, -d / 2, .03), (w, .08, .20), m['haz'], b=.02); [L.cil((-w / 2 + .15, y, .005), (w / 2 - .15, y, .005), .03, m['aco'], 8) for y in (-.4, -.13, .13, .4)]
    for s in (-1, 1): L.caixa((s * .55, 1.55, -.18), (.13, 3.6, .14), m['aco'], b=.02); L.caixa((s * .55, 1.55, -.18), (.17, 3.6, .05), m['cobre'], b=.01)      # braços que correm dentro da plataforma
    # coluna da trava, ao norte da caixa
    y = TRAVA.y; L.caixa((.02, y + .02, .58), (.30, .20, 1.16), m['petro'], b=.03); L.caixa((0, y - .06, .05), (.80, .34, .10), m['ferro'], b=.02); z = .515 + OLHAL.z; [L.caixa((s * .10, (OLHAL.y + y) / 2 - .02, z), (.05, y - OLHAL.y - .12, .13), m['petro'], b=.015) for s in (-1, 1)]; L.cil((-.15, OLHAL.y, z), (.15, OLHAL.y, z), .055, m['latao'], 12)
    o = L.objeto('Bandeja', col); return o


def trava(col, cabo=True, nome='Trava'):
    """caixa da trava com mostrador mecânico: tambor que gira 180 graus, vermelho OPEN para verde LOCKED. Origem no centro da caixa. Tudo se lê de oeste"""
    m = mats(); L = Lote(); w, h = .74, .66      # y, z
    L.caixa((.04, 0, 0), (.30, w, h), m['cobre'], b=.05); L.caixa((-.10, 0, .02), (.10, w - .10, h - .16), m['ferro'], b=.03)
    for s in (-1, 1): L.caixa((-.17, 0, .02 + s * .235), (.10, w - .04, .07), m['latao'], b=.015); L.caixa((-.17, s * (w / 2 - .05), .02), (.10, .07, .52), m['latao'], b=.015)
    if cabo: L.tubo([(-.17, -.32, .30), (-.20, -.46, .30), (-.18, -.60, .10), (-.13, -.70, .02)], .020, m['cobre'], 6)
    o = L.objeto(nome + '_caixa', col); o.rotation_mode = 'QUATERNION'
    D = Lote(); lar, alt = w - .14, .38
    for s, k in ((-1, 'verm'), (1, 'verde')): D.caixa((s * .045, 0, 0), (.05, lar, alt), esm(k), b=.012)
    D.caixa((0, 0, 0), (.05, lar - .02, alt - .02), m['ferro'], b=.005); t = D.objeto(nome + '_tambor', col); t.rotation_mode = 'QUATERNION'
    for s, tx in ((-1, 'OPEN'), (1, 'LOCKED')): q = texto(tx, .24, m['creme'], col, Tr(s * .073, 0, 0) @ Rz(-90) @ Rx(0 if s < 0 else 180), 'ariblk.ttf', .004, larg=lar - .06); q.parent = t
    return o, t


def mosquetao_trava(col, k=1.25):
    """mosquetão grande da plataforma, em três peças: corpo, portinhola de mola e luva de trava. Origem no olhal; o bico aponta para -y. A portinhola fica embaixo, passa por dentro da argola e abre para dentro: solta, a própria argola a empurra"""
    m = _ma(); L = Lote(); corpo = [(0, -.50, -.148), (0, -.60, -.10), (0, -.66, .03), (0, -.60, .14), (0, -.42, .165), (0, -.16, .15), (0, .02, .11), (0, .09, .0), (0, .03, -.10), (0, -.06, -.135)]; L.M = Matrix.Scale(k, 4)
    L.tubo(corpo, .050, m['aco'], 10); L.torno([(.06, -.05), (.12, -.05), (.12, .05), (.06, .05)], m['cobre'], Ry(90), 14, tampa=False); L.esfera((0, -.50, -.148), .060, m['cobre'], 10, 7); o = L.objeto('Mosq_trava', col); o.rotation_mode = 'QUATERNION'
    G = Lote(); G.M = Matrix.Scale(k, 4); G.cil((0, 0, 0), (0, -.42, -.012), .044, m['verm'], 12); G.cil((-.06, 0, 0), (.06, 0, 0), .05, m['aco'], 10); g = G.objeto('Mosq_portinhola', col); g.rotation_mode = 'QUATERNION'
    C = Lote(); C.M = Matrix.Scale(k, 4); C.torno([(.048, -.075), (.070, -.065), (.070, .065), (.048, .075)], m['cobre'], Rx(90), 14, tampa=False); [C.caixa((.068 * math.cos(a), 0, .068 * math.sin(a)), (.02, .11, .02), m['latao'], rot=(0, -math.degrees(a), 0), b=.004) for a in np.linspace(0, 2 * math.pi, 9)[:-1]]; c = C.objeto('Mosq_luva', col); c.rotation_mode = 'QUATERNION'; return o, g, c


PORTA_MQ = (0, -.075, -.169)      # eixo da portinhola, a partir do olhal (já na escala)


def pacote2(col):
    """encomenda ROOF 7. x leste, y norte. Etiqueta grande a oeste, alça vermelha ao sul, argola de carga em cima, ao norte"""
    m = _ma(); L = Lote(); x, y, z = 1.25, 1.05, .98; L.caixa((0, 0, 0), (x, y, z), m['papelao'], b=.03); L.caixa((0, 0, z / 2 + .004), (.15, y * .98, .012), material('fita_parda', '#c9a26a', .3, var=.05, bump=0), b=.004)
    for q in (-.44, .44): L.caixa((0, 0, q * .92), (x + .03, y + .03, .075), m['fita'], b=.012)      # cintas
    for s in (-1, 1):
        for r in (-1, 1): L.caixa((s * (x / 2 - .03), r * (y / 2 - .03), 0), (.10, .10, z + .02), m['cobre'], b=.02)
    lb = material('etiqueta', '#9c1111', .5, var=.03, sujeira=.05, bump=0); w = material('papel_txt', '#f4ead2', .8, bump=0, var=0, sujeira=0)
    for s in (-1, 1): L.caixa((s * (x / 2 + .008), 0, .0), (.02, .86, .56), lb, b=.005); L.caixa((s * (x / 2 + .012), 0, -.165), (.02, .80, .17), w, b=.003)
    for g in (0, 180): L.M = Rz(g); L.tubo([(-.30, -y / 2 - .02, -.16), (-.30, -y / 2 - .22, -.20), (-.22, -y / 2 - .25, -.21), (.22, -y / 2 - .25, -.21), (.30, -y / 2 - .22, -.20), (.30, -y / 2 - .02, -.16)], .055, m['verm'], 9); [L.caixa((s * .30, -y / 2 - .02, -.16), (.16, .07, .18), m['aco'], b=.02) for s in (-1, 1)]
    L.M = Matrix(); L.caixa((0, 0, z / 2 + .03), (.42, .34, .06), m['aco'], b=.015); [L.cil((a, b, z / 2 + .05), (a, b, z / 2 + .085), .03, m['latao'], 6) for a in (-.16, .16) for b in (-.12, .12)]
    L.tubo([(.13 * math.cos(t), 0, z / 2 + .155 + .13 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 19)[:-1]], .036, m['aco'], 8, True); o = L.objeto('Pacote', col, ang=40); o.rotation_mode = 'QUATERNION'
    for s, g in ((-1, -90), (1, 90)):
        M = Tr(s * (x / 2 + .026), 0, .07) @ Rz(g); t = texto('ROOF 7', .30, w, col, M, 'ariblk.ttf', .004, nome='Pacote_txt', larg=.76); t.parent = o; t = texto('UPPER DISTRICT', .13, material('etiq_txt', '#8f1512', .8, bump=0, var=0, sujeira=0), col, Tr(s * (x / 2 + .028), 0, -.165) @ Rz(g), 'ariblk.ttf', .003, nome='Pacote_txt2', larg=.72); t.parent = o
    return o


ARGOLA_CX = (0, 0, .49 + .155)      # centro da argola da caixa
ALCA_CX = (0, .775, -.21)      # meio da alça do lado +y


def vara(col):
    """vara de resgate: 4.3 de comprimento, ponta em z=0, cabo para -z. O gancho sai pela ponta quando o gatilho é puxado (peça separada)"""
    m = _ma(); L = Lote(); L.cil((0, 0, -4.3), (0, 0, -.35), .062, m['petro'], 12); [L.torno([(.062, -.05), (.085, -.04), (.085, .04), (.062, .05)], m['latao'], Tr(0, 0, z), 12, tampa=False) for z in (-.45, -1.15, -2.3, -4.15)]
    for z0, z1 in ((-4.12, -3.05), (-2.6, -1.3)): L.cil((0, 0, z0), (0, 0, z1), .078, material('punho', '#111214', .8, bump=0), 12)
    L.cil((0, 0, -.40), (0, 0, -.16), .085, m['cobre'], 12); L.caixa((0, -.12, -2.95), (.05, .14, .22), m['verm'], b=.02); L.torno([(.05, -.02), (.09, 0), (.05, .02)], m['aco'], Tr(0, 0, -4.35), 10); o = L.objeto('Vara', col); o.rotation_mode = 'QUATERNION'
    H = Lote(); H.cil((0, 0, -.50), (0, 0, .02), .040, m['aco'], 10); H.tubo([(0, 0, .0), (0, 0, .16), (0, -.05, .27), (0, -.16, .32), (0, -.27, .27), (0, -.31, .16), (0, -.30, .07)], .046, m['cobre'], 9); H.esfera((0, -.30, .06), .055, m['aco'], 9, 6); h = H.objeto('Vara_gancho', col); h.rotation_mode = 'QUATERNION'; return o, h


GANCHO_VARA = (0, -.155, .20)      # onde a alça assenta, a partir da ponta da vara (com o gancho para fora)


def rack(col):
    """coluna da ferramenta de resgate: berços, placa e carretel com catraca (a vara é presa à estação por um cabo)"""
    m = mats(); L = Lote(); r = RACK; L.caixa((r.x, r.y, 2.9), (.22, .30, 5.8), m['petro'], b=.03); L.caixa((r.x, r.y, .16), (.6, .7, .22), m['ferro'], b=.03)
    for z in (1.6, 4.35): L.caixa((r.x - .20, r.y, z), (.26, .24, .12), m['cobre'], b=.02); [L.caixa((r.x - .38, r.y + s * .13, z), (.22, .05, .14), m['aco'], b=.015) for s in (-1, 1)]
    L.cil((r.x - .02, r.y - .22, .75), (r.x - .02, r.y + .22, .75), .30, m['cobre'], 20); [L.cil((r.x - .02, r.y + s * .20, .75), (r.x - .02, r.y + s * .26, .75), .38, m['petro'], 22) for s in (-1, 1)]; L.objeto('Rack', col)
    P = Lote(); placa_esm(P, col, (r.x - .16, r.y, 5.55), 1.15, .72, (('RECOVERY', .19, .14), ('HOOK', .24, -.13)), 'verm'); P.objeto('Placas_rack', col); return carretel(col)


def carretel(col):
    m = _ma(); L = Lote(); [L.caixa((.40 * math.cos(a), 0, .40 * math.sin(a)), (.07, .06, .10), m['latao'], rot=(0, -math.degrees(a), 0), b=.01) for a in np.linspace(0, 2 * math.pi, 15)[:-1]]; L.torno([(.05, -.03), (.38, -.03), (.38, .03), (.05, .03)], m['latao'], Rx(90), 22); [L.caixa((0, .035, 0), (.6, .03, .07), m['aco'], rot=(0, q, 0), b=.01) for q in (0, 60, 120)]; o = L.objeto('Carretel', col); o.location = (RACK.x - .02, RACK.y + .32, .75); o.rotation_mode = 'QUATERNION'; return o


def painel(col):
    """painel mecânico: volante, manômetros, alavanca e dois mostradores de trava"""
    m = mats(); L = Lote(); p = PAINEL; L.caixa((p.x, p.y, 1.2), (.9, 2.5, 2.4), m['petro'], b=.08); L.caixa((p.x - .10, p.y, 2.55), (1.0, 2.7, .22), m['cobre'], b=.05); L.caixa((p.x + .1, p.y, 3.75), (.5, 2.5, 2.2), m['petro'], b=.08); L.caixa((p.x + .05, p.y, 4.95), (.6, 2.7, .18), m['cobre'], b=.04)
    for y, z, r in ((-.75, 4.1, .34), (.05, 4.1, .34), (.80, 4.15, .26)): L.M = Tr(p.x - .16, p.y + y, z) @ Rz(-90) @ Rx(90); L.torno([(1e-3, .02), (r, .02), (r + .03, .05), (r + .07, .02), (r + .07, -.06)], m['latao'], n=22, tampa=False); L.torno([(1e-3, .03), (r, .03)], esm('creme'), n=22, tampa=False); L.M = Tr(p.x - .20, p.y + y, z); L.caixa((0, -.05, .08), (.02, .03, r * .75), m['tinta'], rot=(35, 0, 0), b=.004); L.M = Matrix()
    for y in (-.85, -.40): L.cil((p.x - .15, p.y + y, 3.3), (p.x - .22, p.y + y, 3.3), .10, emissor('painel_amb', '#ffab3d', 5), 12)
    L.tubo([(p.x, p.y - 1.1, 5.0), (p.x, p.y - 1.1, 6.0), (13.5, p.y - 1.1, 6.4)], .10, m['cobre'], 8); L.tubo([(p.x, p.y + 1.0, 5.0), (p.x, p.y + 1.0, 5.6), (p.x - .2, 17.4, 5.8), (12.6, 21.8, 5.8)], .08, m['latao'], 7); L.objeto('Painel', col)
    V_ = Lote(); V_.torno([(.42, -.04), (.50, -.05), (.55, 0), (.50, .05), (.42, .04), (.42, -.04)], m['verm'], Ry(90), 26, tampa=False); [V_.caixa((0, 0, 0), (.06, .92, .07), m['aco'], rot=(q, 0, 0), b=.01) for q in (0, 60, 120)]; V_.cil((-.10, 0, 0), (.25, 0, 0), .08, m['latao'], 12); v = V_.objeto('Volante', col); v.location = (p.x - .52, p.y + .75, 3.15); v.rotation_mode = 'QUATERNION'
    A = Lote(); A.caixa((0, 0, .45), (.10, .12, .9), m['aco'], b=.03); A.torno([(.05, 0), (.10, .04), (.11, .16), (.05, .30)], m['verm'], Tr(0, 0, .85), 12); A.cil((0, -.14, 0), (0, .14, 0), .13, m['latao'], 14); a = A.objeto('Alavanca_painel', col); a.location = (p.x - .42, p.y - .25, 2.62); a.rotation_mode = 'QUATERNION'; return v, a


def plataforma2(col):
    """plataforma de carga com espaço de passageiro. Origem no centro do piso; piso em z .17. Passageiro a oeste, caixotes a leste, trilhos da bandeja ao sul"""
    m = mats(); mm = _ma(); L = Lote(); W = 5.0
    for s in (-1, 1): L.caixa((0, s * 2.42, 0), (W, .22, .42), m['petro'], b=.04); L.caixa((s * 2.42, 0, 0), (.22, W, .42), m['petro'], b=.04); L.caixa((0, s * 2.42, .215), (W + .02, .26, .03), m['haz'], b=.005)
    L.caixa((0, 0, .11), (4.7, 4.7, .12), m['cha'], b=.01); [L.caixa((0, -1.9 + i * .95, -.05), (4.8, .16, .2), m['ferro'], b=.02) for i in range(5)]
    # colunas de guia, travessa, polias
    for x in (-2.67, 2.67):
        L.caixa((x, 2.35, 3.1), (.30, .34, 6.2), m['petro'], b=.05); L.caixa((x, 2.35, 6.2), (.5, .5, .3), m['cobre'], b=.05)
        for z in (.1, 3.0, 5.8): L.cil((x * 1.086 - .20, 2.4, z), (x * 1.086 + .20, 2.4, z), .30, m['aco'], 18); L.cil((x * 1.086 - .23, 2.4, z), (x * 1.086 + .23, 2.4, z), .10, m['latao'], 10)
        L.cil((x, 2.35, .2), (x * .2, 2.35, 6.0), .06, m['ferro'], 7)
    L.caixa((0, 2.35, 6.2), (5.4, .26, .36), m['petro'], b=.04)
    for x in (-1.1, 1.1): L.cil((x, 2.12, 6.55), (x, 2.58, 6.55), .34, m['cobre'], 20); L.caixa((x, 2.35, 6.5), (.16, .7, .6), m['ferro'], b=.03)
    # guarda-corpo: sul inteiro menos a passagem da bandeja, leste, oeste com a barra móvel
    def guarda(a, b, n):
        a, b = V(a), V(b); [L.cil(a + V((0, 0, z)), b + V((0, 0, z)), .055, m['cobre'], 8) for z in (1.15, 2.05)]
        for i in range(n + 1): p = a.lerp(b, i / n); L.cil(p, p + V((0, 0, 2.05)), .06, m['petro'], 8); L.esfera(p + V((0, 0, 2.08)), .075, m['latao'], 8, 6)
    guarda((-2.42, -2.42, .2), (-1.92, -2.42, .2), 1); guarda((-.02, -2.42, .2), (2.42, -2.42, .2), 3); guarda((2.42, -2.42, .2), (2.42, 2.1, .2), 4); guarda((-2.42, -2.42, .2), (-2.42, -.62, .2), 2); guarda((-2.42, 1.78, .2), (-2.42, 2.1, .2), 1)
    a = ANCORA; L.caixa((a.x - .24, a.y, 1.35), (.20, .26, 2.5), m['petro'], b=.03); L.caixa((a.x - .12, a.y, a.z), (.10, .34, .34), m['cobre'], b=.03); L.tubo([(a.x + .13 * math.cos(t) , a.y, a.z + .13 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 17)[:-1]], .036, m['aco'], 8, True)
    # carga a leste
    cx = caixote_malha('Caixote'); o = L.objeto('Plataforma', col); o.rotation_mode = 'QUATERNION'
    for k, (x, y, z, r, s) in enumerate(((1.35, 1.35, .90, 2, 1), (1.40, -.35, .90, -3, 1), (1.35, 1.30, 2.24, -6, .88), (.95, -1.75, .74, 4, .72))): q = inst(cx, col, Matrix(), f'Carga{k}'); q.parent = o; q.matrix_local = Tr(x, y, z) @ Rz(r) @ Matrix.Scale(s, 4)
    L = Lote(); jt = material('juta', '#b69a63', .95, padrao='tecido', var=.15, bump=.02); L.esfera((1.40, -.35, 1.98), .60, jt, 16, 10, (1.1, 1.0, .72)); [L.tubo([(x_, .55, .2), (x_, .56, 1.7), (x_, .50, 2.86), (x_, 2.0, 2.90), (x_, 2.12, .2)], .045, m['fita'], 6) for x_ in (.95, 1.75)]; [L.tubo([(x_, -1.12, .2), (x_, -1.10, 1.5), (x_, -.35, 2.48), (x_, .40, 1.5), (x_, .42, .2)], .045, m['fita'], 6) for x_ in (1.0, 1.8)]
    q = L.objeto('Carga_macia', col); q.parent = o; L = Lote()
    for x in (-2.67, 2.67): L.cil((x, 2.35, 6.35), (x, 2.35, 6.6), .12, m['cobre'], 10); L.esfera((x, 2.35, 6.75), .19, emissor('lamp_plat', '#ffb14a', 14), 12, 8)
    q = L.objeto('Plataforma_luz', col); q.parent = o
    for M, t_, s_ in ((Tr(1.15, -2.55, 0), 'LIFT 2', .34), (Tr(-2.55, -1.55, 1.62) @ Rz(-90), 'PASSENGER', .15)): t = texto(t_, s_, mm['creme'], col, M, 'ariblk.ttf', .01, nome='Plat_txt', larg=2.2); t.parent = o
    L = Lote(); L.caixa((-2.50, -1.55, 1.62), (.05, .95, .34), esm('petro'), b=.02); q = L.objeto('Plat_placa', col); q.parent = o
    B = Lote(); B.cil((0, 0, 0), (0, 2.0, 0), .065, m['haz'], 10); B.cil((-.12, 0, 0), (.12, 0, 0), .13, m['latao'], 12); B.esfera((0, 2.0, 0), .10, m['aco'], 9, 6); barra = B.objeto('Plat_barra', col); barra.rotation_mode = 'QUATERNION'      # gira em x; origem no lado sul da passagem
    return o, barra


def garra(col, nome):
    """trava de chão que segura a plataforma: gira para fora quando abre. Origem no eixo"""
    m = _ma(); L = Lote(); L.caixa((0, 0, .45), (.20, .34, 1.0), m['verm'], b=.04); L.caixa((.26, 0, .92), (.66, .34, .20), m['aco'], b=.04); L.caixa((.52, 0, .80), (.14, .30, .18), m['aco'], b=.03); L.cil((0, -.26, 0), (0, .26, 0), .16, m['latao'], 14); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def carro_piso(col, nome):
    """carrinho da linha de segurança: corre no trilho do piso e recolhe a fita sozinho. Origem no trilho; a fita sai da argola (z .26)"""
    m = _ma(); L = Lote(); L.caixa((0, 0, .10), (.36, .30, .10), m['latao'], b=.03); L.cil((-.10, 0, .16), (.10, 0, .16), .10, m['verm'], 14); L.tubo([(-.07, 0, .18), (-.07, 0, .27), (0, 0, .33), (.07, 0, .27), (.07, 0, .18)], .028, m['aco'], 7); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def pinca(col, nome):
    """freio mecânico no trilho: duas sapatas que abraçam o tubo"""
    m = _ma(); L = Lote(); L.caixa((0, 0, 0), (.16, .50, .60), m['cobre'], b=.04); L.caixa((.10, 0, 0), (.06, .40, .46), m['preto'], b=.02); L.cil((-.20, 0, 0), (0, 0, 0), .10, m['aco'], 12); o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def estacao2(col):
    m = mats(); jan = [janela_mod('jan_e', 1.5, 2.3, m['ferro'], m['j2'], 2), janela_mod('jan_f', 1.5, 2.3, m['cobre'], m['j1'], 0), janela_mod('jan_g', 1.5, 2.3, m['cobre'], m['vid'], 2), bpy.data.meshes['jan_d']]
    predio(col, 'Galpao', 13.6, 26, 9.6, 30, 9.2, 38, m['ond'], 'OS', jan, 4.6, 3.1, seed=8); predio(col, 'Predio_norte', 10.2, 13.6, 25.2, 37, 0, 17, m['tijc'], 'OS', jan, 4.4, 2.8, seed=12); L = Lote()
    # térreo do galpão: parede de rebites petróleo e tijolo, pilares e cornija de cobre
    L.caixa((20, 19.8, 4.6), (12.8, 20.2, 9.2), m['tij'], b=.05); L.caixa((13.46, 16.6, 1.0), (.3, 14.0, 2.0), m['tij'], b=.05); L.caixa((13.50, 16.6, 5.3), (.24, 14.0, 6.6), m['petro'], b=.03); L.caixa((13.36, 16.6, 2.05), (.30, 14.0, .16), m['cobre'], b=.03); L.caixa((13.30, 16.6, 8.75), (.60, 14.2, .34), m['cobre'], b=.05); L.caixa((13.34, 16.6, 9.05), (.40, 14.2, .26), m['creme'], b=.04)
    for y in (9.85, 12.05 - 1.0, 16.05, 19.4, 22.7): L.caixa((13.36, y, 4.4), (.24, .30, 8.6), m['ferro'], b=.03); [L.cil((13.25, y, z), (13.20, y, z), .045, m['latao'], 6) for z in np.arange(.6, 8.6, .62)]
    # deck de aço em chapas, com borda listrada
    for i in range(4):
        for j in range(4): L.caixa((5.95 + i * 2.14, 10.75 + j * 1.60, PISO2 - .05), (2.10, 1.56, .10), m['cha'], b=.012); [L.cil((5.95 + i * 2.14 + a * .92, 10.75 + j * 1.60 + b * .64, PISO2), (5.95 + i * 2.14 + a * .92, 10.75 + j * 1.60 + b * .64, PISO2 + .015), .05, m['aco'], 7) for a in (-1, 1) for b in (-1, 1)]
    L.caixa((4.83, 13.2, .02), (.16, 6.7, .10), m['haz'], b=.01); trilho_piso(L, m); L.caixa((4.4, 15.6, .015), (1.0, 15.8, .07), m['cha'], b=.01); L.caixa((3.05, 13.2, .012), (1.66, 3.6, .06), m['cha'], b=.01)
    # base da plataforma, faixa de risco, eixos das garras
    L.caixa((8.6, 19.6, .015), (6.6, 6.2, .07), m['ferro'], b=.02); [L.caixa((8.6 + a * 3.05, 19.6, .05), (.30, 5.4, .10), m['haz'], b=.02) for a in (-1, 1)]; L.caixa((5.40, 20.3, .14), (.9, 2.4, .20), m['cha'], b=.02)
    for y in (17.45, 21.75): L.caixa((5.72, y, .22), (.5, .62, .34), m['ferro'], b=.04)
    for x in (-1.6, 1.6): [L.torno([(.12, .0), (.12, .20)], m['aco'], Tr(8.6 + x, 19.6 + y, .04), 12) for y in (-1.5, 1.5)]
    # trilhos: verticais e depois inclinando com o penhasco, até entrar na escotilha da estrutura alta
    zt = 73.0; zs = [0, 4, 8, 12] + list(np.linspace(14, zt, 60))      # Fita 03: o trilho segue pela torre de chegada
    for x in (-2.9, 2.9):
        L.tubo([ponto_trilho(z, x, 2.4) for z in zs], .17, m['aco'], 9); L.tubo([ponto_trilho(z, x, 3.3) for z in zs], .20, m['petro'], 8)
        for i, z in enumerate(np.arange(1.5, zt - 2, 1.9)): L.tubo([ponto_trilho(z, x, 2.4), ponto_trilho(z + .95, x, 3.3), ponto_trilho(z + 1.9, x, 2.4)], .07, m['petro'], 6); L.caixa(ponto_trilho(z, x, 2.75), (.5, .5, .16), m['cobre'], b=.03)
    for i, z in enumerate(np.arange(9.5, 42, 3.8)): L.cil(ponto_trilho(z, -2.9, 3.3), ponto_trilho(z, 2.9, 3.3), .13, m['petro'], 8); L.cil(ponto_trilho(z, -2.9, 3.3), ponto_trilho(z + 3.8, 2.9, 3.3), .05, m['ferro'], 6)
    for z in (13, 20, 27, 34): [L.esfera(ponto_trilho(z, x, 3.4), .22, m['bulb2'], 10, 7) for x in (-3.3, 3.3)]
    for z, x2 in ((16, 13.6), (24, 13.6)): L.cil(ponto_trilho(z, 2.9, 3.3), (x2, ponto_trilho(z).y + 3.3, z + 1.5), .12, m['petro'], 8)
    z = 33; p = ponto_trilho(z, 0, 3.3); [L.cil(p + V((x, 0, 0)), (ELEV.x + x * 1.6, 33.5, 16), .2, m['petro'], 8) for x in (-2.9, 2.9)]
    # quadro das engrenagens grandes, na parede ao lado do poço
    L.caixa((13.28, 18.6, 6.3), (.14, 5.2, 4.2), m['ferro'], b=.04); [L.caixa((13.18, 18.6, 6.3 + a * 2.05), (.26, 5.4, .22), m['cobre'], b=.03) for a in (-1, 1)]; [L.caixa((13.18, 18.6 + a * 2.6, 6.3), (.26, .22, 4.2), m['cobre'], b=.03) for a in (-1, 1)]
    # tubos, manivelas, correntes de carga e prateleira com encomendas presas por argola
    L.tubo([(13.2, 10.2, 2.1), (13.2, 10.2, 26), (11.6, 10.2, 27), (9.6, 10.0, 27)], .20, m['cobre'], 10); L.tubo([(13.25, 10.75, 8.8), (13.25, 10.75, 37)], .14, m['latao'], 9); [L.torno([(.20, -.1), (.30, -.08), (.30, .08), (.20, .1)], m['ferro'], Tr(13.2, 10.2, z), 14, tampa=False) for z in (3.4, 6.4, 11, 15, 19, 23)]
    L.caixa((12.75, 16.95, 2.45), (1.0, 1.7, .10), m['madc'], b=.02); [L.caixa((12.95, 16.95 + a * .75, 2.2), (.6, .08, .5), m['petro'], b=.02) for a in (-1, 1)]; cx = caixote_malha('Caixote_rua', (1.5, 1.4, 1.25)); inst(cx, col, Tr(12.75, 16.55, 2.88) @ Matrix.Scale(.60, 4)); inst(cx, col, Tr(12.80, 17.40, 2.85) @ Rz(6) @ Matrix.Scale(.56, 4)); L.cil((12.75, 16.15, 3.45), (12.75, 17.8, 3.45), .035, m['aco'], 7)
    # carrinho de carga preso ao trilho de parede, com calço
    for s in (-1, 1): L.cil((12.4 + s * .38, 15.6, .10), (12.4 + s * .38, 20.6, .10), .05, m['aco'], 7)
    L.caixa((12.4, 18.9, .55), (1.0, 1.7, .16), m['petro'], b=.03); [L.cil((12.4 + s * .38 - .07, 18.9 + b * .6, .27), (12.4 + s * .38 + .07, 18.9 + b * .6, .27), .18, m['ferro'], 14) for s in (-1, 1) for b in (-1, 1)]; [L.cil((12.4 + s * .42, 18.12, .6), (12.4 + s * .42, 18.12, 2.4), .045, m['cobre'], 7) for s in (-1, 1)]; L.cil((11.98, 18.12, 2.4), (12.82, 18.12, 2.4), .045, m['cobre'], 7); inst(cx, col, Tr(12.4, 18.95, 1.12) @ Matrix.Scale(.78, 4)); L.tubo([(11.9, 18.5, .6), (11.9, 18.5, 1.66), (12.9, 18.5, 1.66), (12.9, 18.5, .6)], .04, m['fita'], 6)
    L.objeto('Estacao', col)
    # avisos e quadro de horários
    Q = Lote(); placa_esm(Q, col, (13.30, 14.25, 7.25), 3.1, 2.5, (('VERTICAL DELIVERIES', .30, .92), ('ROOF 3   17:20', .27, .42), ('ROOF 5   17:40', .27, .04), ('ROOF 7   18:00', .27, -.34), ('RINGS CLOSED BY 17:59', .20, -.86)), 'creme')
    placa_esm(Q, col, (13.22, 11.55, 4.35), 1.0, 1.0, (('CLIP', .28, .24), ('FIRST', .24, -.02), ('THEN CARGO', .13, -.29)), 'verm'); placa_esm(Q, col, (13.18, 17.0, 4.35), 1.5, .74, (('LISTEN FOR', .17, .16), ('THE CLICK', .21, -.13)), 'petro')
    placa_esm(Q, col, (8.6, 16.93, NET_Z + .42), 3.6, .62, (('LIFT 2   ROOF 7', .32, 0),), 'petro', M=Tr(8.4, NET[2] - .40, NET_Z + .42)); Q.objeto('Avisos', col)
    placa_g = Lote(); placa_esm(placa_g, col, None, 5.4, 1.0, (('CARGO LIFT 2', .60, .0),), 'petro', M=Tr(4.70, 13.7, NET_Z + 1.25) @ Rz(-90), tinta=emissor('letreiro', '#ffdf9e', 1.7)); [placa_g.cil((4.92, 13.7 + a * 2.2, NET_Z + .5), (4.80, 13.7 + a * 2.2, NET_Z + 1.0), .05, m['ferro'], 6) for a in (-1, 1)]; placa_g.objeto('Placa_carga', col)
    # relógio da estação
    R = Lote(); c = REL_EST; R.M = Tr(*c) @ Rz(-90) @ Rx(90); R.torno([(1e-3, .02), (.72, .02), (.75, .0)], esm('creme'), n=36, tampa=False); R.torno([(.74, 0), (.74, .10), (.80, .15), (.88, .13), (.92, .05), (.92, -.14)], m['cobre'], n=40, tampa=False)
    for i in range(12): R.M = Tr(*c) @ Rz(-90) @ Ry(30 * i); R.caixa((0, -.035, .60), (.09 if i % 3 == 0 else .05, .02, .20 if i % 3 == 0 else .13), m['tinta'], b=.004)
    R.M = Matrix(); R.objeto('Relogio_estacao', col); pont = []
    for n, h, w, mt, dx in (('Est_h', .38, .085, 'tinta', -.05), ('Est_m', .58, .055, 'tinta', -.07), ('Est_s', .62, .025, 'verm', -.09)):
        G = Lote(); G.caixa((0, 0, h / 2 - .05), (.02, w, h + .10), m[mt], b=.006); o = G.objeto(n, col); o.location = c + V((dx, 0, 0)); o.rotation_mode = 'QUATERNION'; pont.append(o)
    # luminárias
    B = Lote()
    for p in ((7.2, 13.4, 8.05), (10.6, 14.6, 8.05)): B.cil((p[0], p[1], 8.72), (p[0], p[1], 8.3), .03, m['ferro'], 6);
    for p in ((12.75, 14.3, 5.75), (12.75, 11.7, 5.45), (12.75, 17.0, 5.15)): B.tubo([(13.4, p[1], p[2] + .35), (12.95, p[1], p[2] + .5), (12.75, p[1], p[2] + .32)], .035, m['ferro'], 6); B.torno([(.05, .32), (.34, .05), (.36, .0)], m['petro'], Tr(*p), 16, tampa=False); B.esfera(p, .13, m['bulbo'], 10, 7)
    B.objeto('Est_lampadas', col); luz('Est_painel', (12.3, 14.3, 5.5), 210, .4, grupo=0); luz('Est_banc', (12.2, 11.7, 5.2), 170, .4, grupo=0); luz('Est_prat', (12.2, 17.0, 5.0), 130, .4, grupo=0); luz('Est_apoio', (6.2, 13.2, 7.6), 330, 1.0, grupo=0); luz('Est_poco', (8.6, 21.4, 10.4), 240, .5, grupo=0); luz('Rua_apoio', (2.6, 8.0, 7.8), 210, 1.2, grupo=0)
    return pont


def travessias(col):
    """o que passa perto da lente na subida: torre de apoio, feixe de tubos, passarela habitada, cabo de lâmpadas, varal"""
    m = mats(); L = Lote(); tx, ty = 2.7, 18.9
    for a in (-1, 1): [L.cil((tx + a * .5, ty + b * .5, 0), (tx + a * .5, ty + b * .5, 27), .085, m['petro'], 8) for b in (-1, 1)]
    for i in range(18):
        z = .4 + i * 1.5; s = 1 if i % 2 else -1; [L.cil((tx - s * .5, ty + b * .5, z), (tx + s * .5, ty + b * .5, z + 1.5), .04, m['ferro'], 5) for b in (-1, 1)]; [L.cil((tx + a * .5, ty - s * .5, z), (tx + a * .5, ty + s * .5, z + 1.5), .04, m['ferro'], 5) for a in (-1, 1)]
        if i % 4 == 0: L.caixa((tx, ty, z), (1.2, 1.2, .12), m['cobre'], b=.02)
    L.esfera((tx, ty, 27.5), .35, m['bulb2'], 12, 8)
    # feixe de tubos
    for dz, r, mt in ((0, .20, 'cobre'), (.44, .13, 'latao'), (-.34, .10, 'petro')): L.cil((tx + .3, 15.7, 11.4 + dz), (13.6, 15.7, 11.4 + dz), r, m[mt], 10)
    [L.caixa((x, 15.7, 11.42), (.14, .44, 1.1), m['ferro'], b=.02) for x in (4.2, 7.2, 10.2, 13.0)]; [L.torno([(.20, -.08), (.29, -.06), (.29, .06), (.20, .08)], m['ferro'], Tr(x, 15.7, 11.4) @ Ry(90), 14, tampa=False) for x in (5.6, 8.8, 11.8)]; L.cil((tx, ty, 11.4), (tx + .4, 15.7, 11.4), .10, m['petro'], 7)
    # passarela com gente, lanternas embaixo
    y0, y1, zp = 13.4, 15.5, 17.2; L.caixa((8.1, (y0 + y1) / 2, zp), (11.2, y1 - y0, .16), m['ferro'], b=.03); [L.caixa((8.1, y, zp - .1), (11.2, .16, .38), m['petro'], b=.03) for y in (y0, y1)]
    for y in (y0, y1): [L.cil((2.6, y, zp + h), (13.6, y, zp + h), .06, m['cobre'], 7) for h in (1.0, 2.0)]; [L.cil((2.7 + i * 1.36, y, zp), (2.7 + i * 1.36, y, zp + 2.0), .05, m['petro'], 6) for i in range(9)]
    for i in range(4): x = 3.6 + i * 2.9; L.cil((x, y1, zp - .3), (x, y1, zp - .9), .03, m['ferro'], 5); L.torno([(.05, .26), (.26, .04), (.28, 0)], m['petro'], Tr(x, y1, zp - 1.1), 12, tampa=False); L.esfera((x, y1, zp - 1.12), .13, m['bulbo'], 9, 6)
    L.cil((tx, ty, zp), (tx + .3, y1, zp), .12, m['petro'], 7)
    # cabo com lâmpadas e roupa
    a, b = V((tx, ty, 23.5)), V((13.6, 15.0, 22.5)); L.cabo(a, b, .03, m['ferro'], -.7, 18)
    for i in range(1, 10): t = i / 10; p = a.lerp(b, t) + V((0, 0, .7 * 4 * t * (1 - t))); L.cil(p, p + V((0, 0, .16)), .035, m['ferro'], 6); L.esfera(p + V((0, 0, .26)), .10, m['bulbo'], 8, 6)
    # passarelas do galpão, a leste
    for z, y in ((19.5, 13.0), (27.5, 15.0)): L.caixa((12.7, y + 2, z), (1.9, 12, .22), m['ferro'], b=.03); L.cil((11.8, y - 4, z + 2.0), (11.8, y + 8, z + 2.0), .06, m['cobre'], 7); [L.cil((11.8, y - 4 + i * 1.5, z), (11.8, y - 4 + i * 1.5, z + 2.0), .05, m['petro'], 6) for i in range(9)]
    L.objeto('Travessias', col); G = gente(); inst(G[1], col, Tr(5.0, 14.6, zp + .08) @ Rz(-30) @ Matrix.Scale(.93, 4), 'Gente_pass0'); inst(G[3], col, Tr(10.9, 14.3, zp + .08) @ Rz(-10) @ Matrix.Scale(.93, 4), 'Gente_pass1'); luz('Passarela', (6.2, 14.6, 15.6), 160, .4, grupo=0)
    # contrapeso: desce quando a plataforma sobe
    C = Lote(); C.caixa((0, 0, 0), (1.0, .8, 2.6), m['ferro'], b=.06); [C.caixa((0, 0, z), (1.08, .88, .16), m['haz'], b=.02) for z in (-1.1, 0, 1.1)]; C.caixa((0, 0, 1.42), (.5, .5, .24), m['cobre'], b=.04); o = C.objeto('Contrapeso', col); return o


def casco(col):
    """estrutura enorme lá em cima, com a escotilha por onde os trilhos entram. Dá para ver só a barriga, as bordas e a luz que vaza"""
    m = mats(); fe = material('casco', '#3b3f42', .6, .6, var=.2, escala=.3, sujeira=.6, cor3='#6b3a20', bump=.05); c = CASCO; hx, hy = ESCOTILHA; x0, x1, y0, y1 = c.x - 19, c.x + 20, c.y - 12.5, c.y + 17; ex0, ex1, ey0, ey1 = c.x - hx / 2, c.x + hx / 2, c.y - hy / 2, c.y + hy / 2; L = Lote()
    for a, b, d, e in ((x0, ex0, y0, y1), (ex1, x1, y0, y1), (ex0, ex1, y0, ey0), (ex0, ex1, ey1, y1)): L.caixa(((a + b) / 2, (d + e) / 2, c.z + 1.0), (b - a, e - d, 1.6), fe, b=.12)
    for i in range(14):
        x = x0 + 1.4 + i * 2.8
        for d, e in (((y0, ey0), (ey1, y1)) if ex0 - .4 < x < ex1 + .4 else ((y0, y1),)): L.caixa((x, (d + e) / 2, c.z - .10), (.55, e - d - .4, 1.2), m['ferro'], b=.06)
    for y in (y0 + 4, ey0 - .9, ey1 + .9, y1 - 4): L.caixa((c.x, y, c.z - .85), (x1 - x0 - 1, .8, .8), fe, b=.08)
    for x in (x0, x1): L.caixa((x, (y0 + y1) / 2, c.z + .5), (1.0, y1 - y0 + .4, 2.9), m['cobre'], b=.15)
    for y in (y0, y1): L.caixa((c.x, y, c.z + .5), (x1 - x0 + .6, 1.0, 2.9), m['cobre'], b=.15); [L.caixa((x0 + 1 + i * 2.1, y, c.z + .5), (.3, 1.3, 3.0), fe, b=.04) for i in range(19)]
    # moldura da escotilha: cobre, listras, guinchos
    for s in (-1, 1): L.caixa((c.x + s * hx / 2, c.y, c.z - .3), (.5, hy + 1.0, 1.9), m['cobre'], b=.10); L.caixa((c.x, c.y + s * hy / 2, c.z - .3), (hx + 1.0, .5, 1.9), m['cobre'], b=.10); L.caixa((c.x + s * (hx / 2 + .02), c.y, c.z - 1.32), (.56, hy + .9, .10), m['haz'], b=.02); L.caixa((c.x, c.y + s * (hy / 2 + .02), c.z - 1.32), (hx + .9, .56, .10), m['haz'], b=.02)
    for x, y, r in ((c.x - 8.6, c.y - 4.5, 2.6), (c.x + 8.8, c.y + 2, 3.0), (c.x - 9.5, c.y + 5, 3.3), (c.x + 9.0, c.y - 6.0, 2.0)):
        L.torno([(r * .55, -.4), (r, -.4), (r, .3), (r * .55, .3), (r * .55, -.4)], m['latao'], Tr(x, y, c.z - 1.7), 34, tampa=False); [L.caixa((x + r * 1.05 * math.cos(k), y + r * 1.05 * math.sin(k), c.z - 1.75), (.34, .30, .6), m['latao'], rot=(0, 0, math.degrees(k)), b=.04) for k in np.linspace(0, 2 * math.pi, int(r * 9))[:-1]]; [L.caixa((x, y, c.z - 1.7), (r * 1.7, .34, .34), m['latao'], rot=(0, 0, q), b=.04) for q in (0, 60, 120)]
    for i in range(12): x = x0 + 2 + i * 3.2; [(L.cil((x, y, c.z - .8), (x, y, c.z - 1.9), .05, m['ferro'], 5), L.esfera((x, y, c.z - 2.2), .30, m['blg'], 9, 6)) for y in (y0 + .3,)]
    for x, y, n in ((c.x - 6.3, c.y - 7.0, 12), (c.x + 6.6, c.y - 7.4, 9)): [aro(L, (x, y, c.z - 1.0 - i * .62), .40, m['aco'], .10, 'x' if i % 2 else 'y', 10) for i in range(n)]
    # tubos que sobem da cidade para a estrutura, e pontes que a ligam a outras duas
    for x, y in ((c.x - 14, c.y + 4), (c.x + 15, c.y + 7)): L.tubo([(x, y + 6, 14), (x, y + 2, 32), (x, y, c.z)], .55, m['cobre'], 10)
    for s, xa in ((-1, x0), (1, x1)): L.caixa((xa + s * 9, c.y + 3, c.z + 2.6), (18, 3.0, .4), m['ferro'], b=.05); [L.cil((xa, c.y + 3 + q * 1.5, c.z + 4.6), (xa + s * 18, c.y + 3 + q * 1.5, c.z + 4.6), .09, m['cobre'], 7) for q in (-1, 1)]; [L.cil((xa + s * (1 + i * 2.6), c.y + 3 + q * 1.5, c.z + 2.6), (xa + s * (1 + i * 2.6), c.y + 3 + q * 1.5, c.z + 4.6), .07, m['petro'], 6) for i in range(7) for q in (-1, 1)]
    for xc, yc, zc, w, d in ((c.x - 48, c.y + 2, c.z + 3, 22, 26), (c.x + 50, c.y + 6, c.z + 5, 24, 30)):
        L.caixa((xc, yc, zc), (w, d, 1.6), fe, b=.15); [L.caixa((xc - w / 2 + 1.5 + i * 2.8, yc, zc - 1.1), (.6, d - .8, 1.1), m['ferro'], b=.06) for i in range(int(w / 2.8))]; [L.caixa((xc, yc + s * d / 2, zc - .2), (w + .6, 1.0, 2.6), m['cobre'], b=.15) for s in (-1, 1)]; [L.caixa((xc + s * w / 2, yc, zc - .2), (1.0, d + .4, 2.6), m['cobre'], b=.15) for s in (-1, 1)]
    o = L.objeto('Casco', col); o.visible_shadow = False
    # o que se adivinha por dentro: silhueta de pás e vigas contra uma luz clara
    luzm = emissor('luz_alta', '#bfeaf2', 1.0); G = Lote(); G.caixa((c.x, c.y + 3.0, c.z + 21), (hx + 16, hy + 20, .2), luzm, b=.02); g = G.objeto('Luz_alta', col); g.visible_shadow = False
    S = Lote(); [S.caixa((c.x - 3.2 + i * 3.2, c.y, c.z + 9.0), (.35, hy + 6, .8), fe, b=.05) for i in range(3)]; [S.caixa((c.x, c.y - 4 + i * 4, c.z + 12.0), (hx + 6, .3, .6), fe, b=.05) for i in range(3)]; S.objeto('Alto_vigas', col).visible_shadow = False
    A = Lote(); [A.caixa((2.2 * math.cos(k), 2.2 * math.sin(k), 0), (3.7, 1.0, .12), fe, rot=(18, 0, math.degrees(k)), b=.03) for k in np.linspace(0, 2 * math.pi, 7)[:-1]]; A.cil((0, 0, -.5), (0, 0, .5), .6, m['latao'], 16); h = A.objeto('Helice_alta', col); h.location = (c.x + 1.2, c.y + 1.5, c.z + 5.6); h.rotation_mode = 'QUATERNION'; h.visible_shadow = False
    return h


def construir_fita2():
    ce = colecao('CENARIO'); mats(); rua(colecao('RUA', ce)); cafe(colecao('CAFETERIA', ce)); c2 = colecao('ESTACAO', ce); pont = estacao2(c2); portico(colecao('PORTICO', ce)); casas(); horizonte(colecao('HORIZONTE', ce)); penhasco(colecao('PENHASCO', ce)); m = mats(); jan = [bpy.data.meshes[n] for n in ('jan_a', 'jan_b', 'jan_c', 'jan_d')]
    c = colecao('RUA_SUL', ce); predio(c, 'Sul1', 9.5, 21, -20, -6, 8.4, 24, m['reb'], 'ON', jan, seed=41); predio(c, 'Sul2', 9.8, 21, -40, -20, 0, 30, m['tijc'], 'ON', jan, seed=42); predio(c, 'Sul_fundo', -9, 9.5, -56, -44, -8, 20, m['tij'], 'N', jan, seed=43); Q = Lote(); Q.caixa((15.8, -13, 4.2), (10.5, 14, 8.4), m['reb'], b=.05); Q.objeto('Sul1_terreo', c)
    c = colecao('CHEGADA', ce); portal(c); lojas(c); mesa_alta(c); balcao(c); redes_chegada(c); ceu_e_sol(); lv = lonas_vivas(c); r = dict(ponteiros=relogio_rua(c), cestos=monotrilho(c), babado=lv['babado'], cordao_luz=lv['cordao_luz'], pont_est=pont)
    for n in ('Lona_rua', 'Lona_cordas'): bpy.data.objects.remove(bpy.data.objects[n])      # hoje a lona da rua está recolhida
    moldura_rede(c2); bancada(c2); suporte_filmadora(c2); r['rede'] = rede_estacao(c2); r['carretel'] = rack(c2); r['volante'], r['alavanca'] = painel(c2); r['contrapeso'] = travessias(colecao('TRAVESSIAS', ce)); r['helice'] = casco(colecao('ALTO', ce))
    cx = caixote_malha('Caixote_pilha', (1.7, 1.5, 1.4)); [inst(cx, c, Tr(PILHA.x + dx, PILHA.y + dy, z) @ Rz(g) @ Matrix.Scale(s, 4)) for dx, dy, z, g, s in ((-.55, -.42, .60, 4, .85), (.62, -.38, .60, -5, .85), (-.5, .72, .60, -3, .8), (.60, .74, .56, 6, .8), (.05, .05, 1.66, 12, .72))]
    return r
