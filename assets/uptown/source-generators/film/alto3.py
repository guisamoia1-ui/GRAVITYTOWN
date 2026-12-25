# alto3.py: Fita 03. O bairro de cima inteiro: torre de chegada, praça do casco, doca, ROOF 7, varanda, passarela norte, blocos industriais, terraços e a cidade baixa vista de cima.
from estacao2 import *
from adereco import _mats as _ma
VIVOS = []         # (objeto, posição, direção do passeio, quanto anda, ritmo, fase): gente ao longe que se mexe
VIRA = []          # objetos leves que caem para cima até 18:01 e depois para baixo: a escala z vai de -1 a 1 em volta da origem
FUMACA = []        # (objeto, base, fase)
LUZES_BAIXO = []   # (objeto, instante em que acende)


def guarda(L, a, b, n=None, m=None, h=2.05, aneis=True):
    """guarda-corpo com argolas de ancoragem"""
    m = m or mats(); a, b = V(a), V(b); d = b - a; n = n or max(1, round(d.length / 1.5)); up = V((0, 0, 1))
    for z in (h * .55, h): L.cil(a + up * z, b + up * z, .055 if z < h else .075, m['cobre'], 8)
    for i in range(n + 1):
        p = a.lerp(b, i / n); L.cil(p, p + up * h, .065, m['petro'], 8); L.esfera(p + up * (h + .04), .085, m['latao'], 8, 6); L.caixa(p + up * .04, (.24, .24, .08), m['ferro'], b=.02)
        if aneis and i < n: q = p + d / n * .5 + up * (h - .20); aro(L, q, .13, m['aco'], .03, 'y' if abs(d.x) > abs(d.y) else 'x', 12)


def tabuado(L, x0, x1, y0, y1, z, m, ao_longo='x', passo=.62, esp=.16, mat='madc'):
    """piso de tábuas com viga embaixo"""
    if ao_longo == 'x':
        n = max(1, round((y1 - y0) / passo)); w = (y1 - y0) / n; [L.caixa(((x0 + x1) / 2, y0 + w * (i + .5), z - esp / 2 - .006 * (i % 2)), (x1 - x0, w - .035, esp), m[mat], b=.015) for i in range(n)]
    else:
        n = max(1, round((x1 - x0) / passo)); w = (x1 - x0) / n; [L.caixa((x0 + w * (i + .5), (y0 + y1) / 2, z - esp / 2 - .006 * (i % 2)), (w - .035, y1 - y0, esp), m[mat], b=.015) for i in range(n)]
    nx, ny = max(1, round((x1 - x0) / 2.6)), max(1, round((y1 - y0) / 2.6))
    for i in range(nx + 1): L.caixa((x0 + (x1 - x0) * i / nx, (y0 + y1) / 2, z - .42), (.22, y1 - y0, .44), m['petro'], b=.03)
    for s in (y0, y1): L.caixa(((x0 + x1) / 2, s, z - .30), (x1 - x0 + .2, .20, .56), m['cobre'], b=.04)
    for s in (x0, x1): L.caixa((s, (y0 + y1) / 2, z - .30), (.20, y1 - y0 + .2, .56), m['cobre'], b=.04)


def lanterna(L, p, m, c=.7, r=.17, mat='bulbo'):
    """lâmpada pendurada com quebra-luz esmaltado"""
    p = V(p); L.cil(p, p + V((0, 0, c)), .025, m['ferro'], 5); L.torno([(.05, .30), (.12, .26), (.34, .05), (.36, 0)], m['petro'], Tr(p), 14, tampa=False); L.esfera(p, r, m[mat], 10, 7)


def homotetia(o, k): M = Tr(FOCO0) @ Matrix.Scale(k, 4) @ Tr(-FOCO0); o.matrix_world = M @ o.matrix_basis


# ---------------------------------------------------------------- A: torre de chegada
def torre(col):
    m = mats(); fe = bpy.data.materials['casco']; L = Lote(); X, Y = (4.55, 12.65), (31.1, 41.1); zt = 78.0
    for x in X:
        for y in Y:
            L.cil((x, y, 45.6), (x, y, zt), .26, m['petro'], 10); [L.torno([(.26, -.16), (.40, -.12), (.40, .12), (.26, .16)], m['cobre'], Tr(x, y, z), 14, tampa=False) for z in (46.4, 52.0, 59.4, 64.8, 69.6, 74.0)]; L.caixa((x, y, 45.95), (1.0, 1.0, .3), m['ferro'], b=.04)
    def anel(z, lados, r=.20):
        for f in lados:
            a, b = {'N': ((X[0], Y[1]), (X[1], Y[1])), 'S': ((X[0], Y[0]), (X[1], Y[0])), 'L': ((X[1], Y[0]), (X[1], Y[1])), 'O': ((X[0], Y[0]), (X[0], Y[1]))}[f]; L.cil((*a, z), (*b, z), r, m['petro'], 8)
    anel(52.0, 'NLS'); anel(59.4, 'NLSO'); anel(69.6, 'NLSO', .24); anel(zt, 'NLSO', .30); anel(74.0, 'NLSO')
    for z0, z1 in ((46, 52), (52, 59.4), (59.4, 69.6), (69.6, 78)): L.cil((X[1], Y[0], z0), (X[1], Y[1], z1), .075, m['ferro'], 6); L.cil((X[1], Y[1], z0), (X[1], Y[0], z1), .075, m['ferro'], 6)
    for a, b in ((0, 1), (1, 0)): [L.cil((X[a], y, 69.6), (X[b], y, 78), .075, m['ferro'], 6) for y in Y]
    # roldanas no alto, com os cabos da plataforma
    for x in (-1.1, 1.1): L.cil((8.6 + x, DOCA.y + 1.9, 74.6), (8.6 + x, DOCA.y + 2.8, 74.6), .62, m['latao'], 24); L.cil((8.6 + x, DOCA.y + 1.8, 74.6), (8.6 + x, DOCA.y + 2.9, 74.6), .16, m['aco'], 10)
    L.caixa((8.6, DOCA.y + 2.35, 75.6), (8.6, .5, .6), m['petro'], b=.05); [lanterna(L, (x, y, 67.8), m, 1.6) for x, y in ((5.4, 31.3), (11.9, 40.7), (11.9, 31.3))]
    # escada marinheiro na coluna nordeste e caixa de comando
    for i in range(34): L.cil((12.95, 40.8, 46.6 + i * .66), (12.95, 41.5, 46.6 + i * .66), .035, m['aco'], 5)
    for y in (40.8, 41.5): L.cil((12.95, y, 46), (12.95, y, 69), .045, m['aco'], 6)
    L.caixa((12.35, 38.2, 62.4), (.5, 1.1, 1.5), m['cobre'], b=.05); L.caixa((12.35, 34.2, 62.0), (.4, .9, 1.1), m['petro'], b=.05)
    L.objeto('Torre', col)
    # mastro da grande hélice (a que se via da rua contra a luz)
    p = V((12.03, 54.56)).to_3d(); M_ = Lote()
    for a in (-1, 1):
        for b in (-1, 1): M_.cil((p.x + a * .8, p.y + b * .8, 46), (p.x + a * .45, p.y + b * .45, 69.6), .13, m['petro'], 8)
    for i in range(15): z = 46.5 + i * 1.6; s = 1 if i % 2 else -1; [M_.cil((p.x - s * .75, p.y + b * .75, z), (p.x + s * .75, p.y + b * .75, z + 1.6), .05, m['ferro'], 5) for b in (-1, 1)]; [M_.cil((p.x + a * .75, p.y - s * .75, z), (p.x + a * .75, p.y + s * .75, z + 1.6), .05, m['ferro'], 5) for a in (-1, 1)]
    M_.torno([(.9, 0), (1.1, .2), (1.1, .9), (.5, 1.2)], m['cobre'], Tr(p.x, p.y, 69.0), 18); M_.objeto('Mastro_helice', col)
    h0 = bpy.data.objects['Helice_alta']; h = h0.copy(); h.name = 'Helice_bairro'; col.objects.link(h); homotetia(h, 2.2)      # a pequena, as vigas e a luz da Fita 02 só valem até a viga da escotilha cobrir a lente
    # sino da doca
    S = Lote(); S.torno([(.62, 0), (.60, .06), (.47, .22), (.38, .62), (.32, .84), (.16, .98), (.05, 1.02)], m['latao'], n=28); S.torno([(.565, .02), (.43, .22), (.34, .62), (1e-3, .9)], m['ferro'], n=28, tampa=False); S.cil((0, 0, .98), (0, 0, 1.25), .06, m['aco'], 8); s = S.objeto('Sino3', col); s.location = SINO3; s.rotation_mode = 'QUATERNION'
    B = Lote(); B.cil((0, 0, -.18), (0, 0, .75), .028, m['aco'], 6); B.esfera((0, 0, -.20), .13, m['ferro'], 10, 7); b = B.objeto('Badalo', col); b.location = SINO3; b.rotation_mode = 'QUATERNION'
    return dict(sino=s, badalo=b, helice=h, helice0=h0)


# ---------------------------------------------------------------- praça sobre o casco: a primeira rua que aparece quando a plataforma sai da escotilha
def barraca(L, x, y, z, m, w=3.2, lona='lis', cor_=0):
    """barraca de feira com lona, balcão e mercadoria presa por rede"""
    for s in (-1, 1): L.cil((x + s * w / 2, y - 1.0, z), (x + s * w / 2, y - 1.0, z + 3.4), .06, m['petro'], 6); L.cil((x + s * w / 2, y + 1.0, z), (x + s * w / 2, y + 1.0, z + 4.2), .06, m['petro'], 6)
    A = [(x - w / 2 - .3, y - 1.5, z + 3.2), (x + w / 2 + .3, y - 1.5, z + 3.2), (x + w / 2 + .3, y + 1.2, z + 4.3), (x - w / 2 - .3, y + 1.2, z + 4.3)]; L.add(A, [(0, 1, 2, 3), (3, 2, 1, 0)], [], m[lona], uvq=[[(0, 0), (w + .6, 0), (w + .6, 3), (0, 3)]] * 2)
    L.caixa((x, y - .7, z + 1.25), (w - .2, 1.1, 2.5), m['mad'], b=.04); L.caixa((x, y - .7, z + 2.55), (w, 1.3, .12), m['madc'], b=.03); random.seed(int(x * 7 + y * 3))
    for i in range(int(w * 3)): L.esfera((x - w / 2 + .3 + (w - .6) * random.random(), y - .7 + random.uniform(-.4, .4), z + 2.76), .17, m[random.choice(('flor', 'folha', 'pano1', 'fita'))], 7, 5)
    lanterna(L, (x, y - 1.1, z + 2.9 + .35), m, .3, .13)


def vira(L, nome, col, z):
    """objeto com origem na altura z, para virar em volta dela"""
    for i, v in enumerate(L.v): v = np.array(v, float); v[:, 2] -= z; L.v[i] = v
    o = L.objeto(nome, col); o.location = (0, 0, z); VIRA.append(o); return o


def fio_luz(col, a, b, m, n=12, bar=.9):
    F = Lote(); F.cabo(a, b, .03, m['ferro'], bar, 16); [F.esfera(a.lerp(b, i / n) - V((0, 0, bar * 4 * i / n * (1 - i / n) + .16)), .12, m['bulbo'], 8, 6) for i in range(1, n)]; return vira(F, 'Fio_luz', col, a.z)


def praca(col, cs, gn):
    m = mats(); L = Lote(); z = 45.95; tabuado(L, -9.4, 3.9, 24.2, 52.6, z, m, 'y', 1.1); tabuado(L, 14.0, 28.4, 24.2, 52.6, z, m, 'y', 1.1); tabuado(L, 3.9, 14.0, 41.9, 52.6, z, m, 'y', 1.1)
    for a, b in (((3.9, 30.2), (3.9, 41.9)), ((14.0, 30.2), (14.0, 41.9)), ((3.9, 41.9), (14.0, 41.9))): guarda(L, (*a, z), (*b, z), None, m)
    guarda(L, (-9.6, 23.9, z), (28.6, 23.9, z), 18, m); guarda(L, (-9.6, 23.9, z), (-9.6, 52, z), 14, m)
    # casas da praça, de frente para a escotilha
    random.seed(12)
    for x, i, q, y in ((-6.6, 6, .82, 50.2), (.6, 1, .80, 50.8), (8.2, 4, .80, 51.0), (15.6, 9, .82, 50.6), (22.8, 7, .84, 50.0)):
        me, w, h = cs[i]; q = min(q, 12.6 / h); inst(me, col, Tr(x, y, z) @ Matrix.Scale(q, 4), 'casa')
    for x, y, w, lo in ((.6, 48.4, 3.0, 'lisc'), (5.6, 48.8, 3.2, 'lis'), (11.2, 48.7, 3.0, 'lisc'), (17.2, 48.0, 3.4, 'lis')): barraca(L, x, y, z, m, w, lo)
    # fio de lâmpadas atravessando a praça, caixas amarradas, bancos
    for a, b in (((-8, 45.2, 53.4), (12, 48.5, 53.4)), ((12, 48.5, 53.4), (27, 44.5, 53.4))): fio_luz(col, V(a), V(b), m)
    cx = caixote_malha('Caixote_rua', (1.5, 1.4, 1.25))
    for x, y, g, s in ((4.8, 43.0, 10, 1), (3.4, 42.9, -8, .9), (14.8, 43.0, 4, 1.1), (15.2, 40.4, 20, .9), (2.4, 34.6, 5, 1.1), (15.4, 33.0, 0, 1.2)): inst(cx, col, Tr(x, y, z + .63 * s) @ Rz(g) @ Matrix.Scale(s, 4)); L.tubo([(x - .8 * s, y, z), (x - .8 * s, y, z + 1.32 * s), (x + .8 * s, y, z + 1.32 * s), (x + .8 * s, y, z)], .04, m['fita'], 6)
    L.objeto('Praca', col)
    for i, (x, y, g, d, a) in enumerate(((-3.0, 46.0, 90, (1, 0), 3.2), (20.4, 45.4, 90, (1, 0), 3.4), (25.0, 46.0, 200, (.3, .1), .3), (-5.6, 38.0, 0, (0, 1), 3.0), (17.0, 38.0, 0, (0, 1), 3.0))): o = inst(gn[i % 5], col, Tr(x, y, z) @ Rz(g), 'gente_v'); VIVOS.append((o, V((x, y, z)), V((*d, 0)), a, .22 + .05 * (i % 3), i * 1.7, g))


# ---------------------------------------------------------------- terraços do penhasco (os mesmos da V2, sem a doca antiga)
def terracos(col, cs, gn):
    m = mats(); random.seed(31); L = Lote()
    for k, (z, y) in enumerate(NIVEIS):
        x = -62 + 5 * (k % 2)
        while x < 78:
            w = random.uniform(12, 20); xc = x + w / 2; yf = y - random.uniform(1.5, 2.7); fu = y + 9
            L.caixa((xc, (yf + fu) / 2, z - .3), (w - .5, fu - yf, .5), m['madc'], b=.05); L.caixa((xc, yf, z - .35), (w - .3, .4, .8), random.choice([m['petro'], m['cobre'], m['petro']]), b=.06)
            for i in range(int(w // 1.6) + 1): L.cil((x + .4 + i * 1.6, yf + .1, z), (x + .4 + i * 1.6, yf + .1, z + 1.7), .05, m['petro'], 5)
            for h_ in (.85, 1.7): L.cil((x + .3, yf + .1, z + h_), (x + w - .5, yf + .1, z + h_), .05 if h_ < 1 else .08, m['cobre'], 6)
            for i in range(int(w // 7) + 1): X = x + .5 + i * 7; L.tubo([(X, yf + .4, z - .6), (X, yf + 4, z - 4), (X, y + 9, z - 10)], .24, m['petro'], 7)
            for i in range(int(w // 8)): X = x + 4 + i * 8; L.cil((X, yf + .3, z - .6), (X, yf + .3, z - 1.3), .04, m['ferro'], 5); L.esfera((X, yf + .3, z - 1.55), .20, m['blg'], 8, 6)
            X = x + .3
            while X < x + w - 3:
                me, cw, ch = random.choice(cs)
                if X + cw > x + w + 1.2: break
                inst(me, col, Tr(X + cw / 2, y + random.uniform(-.3, .9), z), 'casa'); X += cw + random.uniform(.1, .6)
            X = x + random.uniform(.5, 2)
            while k > 1 and X < x + w - 3:
                me, cw, ch = random.choice(cs); q = min(.82, random.uniform(6.5, 10) / ch)
                if X + cw * q > x + w + .5: break
                if random.random() < .72: inst(me, col, Tr(X + cw * q / 2, yf + random.uniform(.5, 2.2), z - .7 - ch * q) @ Matrix.Diagonal((q, q, q, 1)), 'casa_pend'); [L.cil((X + cw * q / 2 + a, yf + 3, z - .4), (X + cw * q / 2 + a, yf + 3, z - 3), .1, m['ferro'], 5) for a in (-2, 2)]
                X += cw * q + random.uniform(.5, 2.2)
            for i in range(3):
                if random.random() < .8: gx = random.uniform(x + 2, x + w - 3); g = 180 + random.uniform(-35, 35); an = random.random() < .5; o = inst(random.choice(gn), col, Tr(gx, yf + 1.0, z) @ Rz(g), 'gente_v'); VIVOS.append((o, V((gx, yf + 1.0, z)), V((1, 0, 0)) if an else V((.12, 0, 0)), random.uniform(1.2, 2.6) if an else .2, random.uniform(.12, .22), random.uniform(0, 6), g))
            x += w + random.uniform(-.4, 2.6)
        if k < 4:
            z2, y2 = NIVEIS[k + 1]
            for X in (-34 + k * 9, 24 - k * 3, 48): n = 22; dx = 14 * (1 if k % 2 else -1); [L.caixa((X + dx * i / n, y - 3.6 + (y2 - y) * i / n, z + (z2 - z) * i / n), (.95, 1.8, .16), m['ferro'], b=.02) for i in range(n + 1)]; [L.cil((X, y - 4.5 + s * 1.8, z + 1.6), (X + dx, y2 - 4.5 + s * 1.8, z2 + 1.6), .06, m['cobre'], 5) for s in (0, 1)]
    # passarelas que cruzam o céu, cabos, varais, tubos
    for (xa, ya, za), (xb, yb, zb) in (((-46, 44, 66), (-14, 56, 60)), ((30, 46, 74), (62, 54, 62)), ((-22, 58, 82), (30, 60, 80)), ((33, 40, 58), (60, 56, 62))):
        a, b = V((xa, ya, za)), V((xb, yb, zb)); n = 26; d = b - a; w_ = d.cross(V((0, 0, 1))).normalized() * 1.2; f = lambda t: a.lerp(b, t) - V((0, 0, 3.0 * 4 * t * (1 - t)))
        for i in range(n): L.caixa(f((i + .5) / n), (d.length / n * .9, 2.4, .16), m['mad'], rot=Quaternion((0, 0, 1), math.atan2(d.y, d.x)), b=.02)
        for s in (-1, 1): L.tubo([f(i / 16) + w_ * s + V((0, 0, 1.9)) for i in range(17)], .06, m['corda'], 5); [L.cil(f(i / 13) + w_ * s, f(i / 13) + w_ * s + V((0, 0, 1.9)), .035, m['ferro'], 4) for i in range(14)]
        for i in range(1, 5): L.esfera(f(i / 5) + V((0, 0, -.4)), .16, m['blg'], 7, 5)
        for t in (.35, .62): o = inst(random.choice(gn), col, Tr(f(t)) @ Rz(150), 'gente_v'); VIVOS.append((o, f(t), d.normalized() * 1.0, .9, .2, t * 9, 150))
    random.seed(17)
    for i in range(20): a = V((random.uniform(-50, 55), random.uniform(56, 60), random.uniform(62, 120))); b = a + V((random.uniform(-30, 30), random.uniform(-6, 4), random.uniform(-10, 14))); L.cabo(a, b, .05, m['ferro'], random.uniform(1.5, 4), 10, 4)
    for i in range(7): a = V((-40 + i * 14, NIVEIS[i % 4 + 1][1] - 4.5, NIVEIS[i % 4 + 1][0] + 4)); F = Lote(); varal(F, a, a + V((9, 1, 0)), m, 40 + i, 6); vira(F, 'Varal_ci', col, a.z)
    for x, z0_, z1_ in ((-9, 20, 70), (21, 20, 96), (36, 30, 118), (-30, 30, 98)): L.tubo([(x, 57.5 + .3 * (z_ - 42), z_) for z_ in (z0_, (z0_ + z1_) / 2, z1_)], .40, m['cobre'], 9)
    L.objeto('Terracos', col)


# ---------------------------------------------------------------- blocos industriais antigos, de onde nascem as passarelas
def blocos(col, cs):
    m = mats(); jan = [bpy.data.meshes[n] for n in ('jan_a', 'jan_b', 'jan_c', 'jan_e')]
    predio(col, 'Bloco_leste', 18.2, 31, 30, 45, 45.9, 57.4, m['tij'], 'OSN', jan, 3.8, 2.9, seed=51); predio(col, 'Bloco_leste2', 27.5, 41, 38, 52, 40, 71, m['ond'], 'OS', jan, 4.4, 3.0, seed=52); predio(col, 'Bloco_oeste', -30, -17, 50, 60, 12, 63, m['ond'], 'LS', jan, 4.6, 3.1, seed=53); predio(col, 'Bloco_oeste2', -46, -33, 44, 58, 0, 52, m['tijc'], 'LSO', jan, 4.4, 3.0, seed=54); predio(col, 'Bloco_sudeste', 27, 42, 4, 29, 0, 46, m['tij'], 'OSN', jan, 4.4, 3.0, seed=55)
    L = Lote()
    # telhados: caixas d'água, dutos, chaminés, ventiladores
    def dagua(x, y, z, r=1.5, h=3.0): L.torno([(r, 0), (r * 1.05, .2), (r * 1.05, h), (r * .9, h + .3), (.1, h + 1.4)], m['madc'], Tr(x, y, z + 1.6), 18); [L.torno([(r * 1.04, -.06), (r * 1.09, -.05), (r * 1.09, .05), (r * 1.04, .06)], m['ferro'], Tr(x, y, z + 1.6 + q), 18, tampa=False) for q in (.6, 1.6, 2.6)]; [L.cil((x + a * r * .7, y + b * r * .7, z), (x + a * r * .7, y + b * r * .7, z + 1.7), .10, m['petro'], 6) for a in (-1, 1) for b in (-1, 1)]
    dagua(29.0, 33.0, 57.7); dagua(-20.5, 54, 63.4, 1.8, 3.6); dagua(37, 42, 71.3, 2.0, 4.0); dagua(36, 12, 46.3, 1.8, 3.4)
    for x, y, z, h in ((34, 49, 71, 13), (-27, 57, 63, 12), (-24, 57.5, 63, 9), (31, 24, 46, 12), (-41, 54, 52, 14)): L.torno([(1.0, 0), (.72, h), (.86, h + .3), (.86, h + .7)], m['tij'], Tr(x, y, z), 16); L.torno([(.78, -.3), (.86, 0), (.78, .3)], m['creme'], Tr(x, y, z + h * .8), 16, tampa=False); fumaca(col, V((x, y, z + h + .8)))
    for x, y, z in ((24.6, 42.5, 57.7), (-26.0, 52.5, 63.4)): L.caixa((x, y, z + .9), (2.6, 2.4, 1.8), m['petro'], b=.06); L.torno([(1.1, 0), (1.15, .5), (1.0, .5)], m['cobre'], Tr(x, y, z + 1.8), 22, tampa=False); [L.caixa((x + .5 * math.cos(a), y + .5 * math.sin(a), z + 2.1), (.95, .30, .05), m['aco'], rot=(20, 0, math.degrees(a)), b=.01) for a in np.linspace(0, 2 * math.pi, 6)[:-1]]
    guarda(L, (18.0, 29.8, 57.75), (18.0, 45.2, 57.75), 9, m); guarda(L, (18.0, 45.2, 57.75), (27.4, 45.2, 57.75), 6, m); guarda(L, (18.0, 29.8, 57.75), (31.0, 29.8, 57.75), 8, m)
    L.tubo([(20, 44.4, 58), (20, 44.4, 60.4), (24, 44.4, 60.4), (24, 43.6, 60.4)], .22, m['cobre'], 9); L.tubo([(-16.6, 58, 40), (-16.6, 58, 62), (-14, 58, 62.6)], .30, m['cobre'], 9)
    L.objeto('Telhados_ind', col)


def fumaca(col, p, n=6, k=1.0):
    """baforadas macias: bordas transparentes, sobem e somem"""
    mt = bpy.data.materials.get('fumaca')
    if not mt:
        mt = bpy.data.materials.new('fumaca'); mt.use_nodes = True; t = mt.node_tree; t.nodes.clear(); q = Nos(t); lw = q.no('ShaderNodeLayerWeight', ins={0: .5}); oi = q.no('ShaderNodeObjectInfo'); f = q.mat('MULTIPLY', q.mat('POWER', q.mat('SUBTRACT', 1.0, lw.outputs['Facing'], clamp=True), 2.2), q.mat('MULTIPLY', oi.outputs['Alpha'], .30)); e = q.no('ShaderNodeEmission', ins={'Color': cor('#f3cfa8'), 'Strength': .85}); tr = q.no('ShaderNodeBsdfTransparent'); mx = q.no('ShaderNodeMixShader', ins={0: f}); t.links.new(tr.outputs[0], mx.inputs[1]); t.links.new(e.outputs[0], mx.inputs[2]); o = q.no('ShaderNodeOutputMaterial'); t.links.new(mx.outputs[0], o.inputs[0])
    me = bpy.data.meshes.get('Baforada')
    if not me: S = Lote(); S.esfera((0, 0, 0), 1, mt, 18, 12); me = S.malha('Baforada', 180)
    for i in range(n): o = inst(me, col, Tr(p), 'Baforada'); o.visible_shadow = o.visible_diffuse = o.visible_glossy = False; FUMACA.append((o, V(p), i / n, k))


# ---------------------------------------------------------------- passarela norte: carregador e cesto na rede
def passarela_norte(col):
    m = mats(); L = Lote(); x0, x1, y0, y1 = PASS_N; tabuado(L, x0, x1, y0, y1, Z3, m, 'y', .8); guarda(L, (x0, y0, Z3), (-9.6, y0, Z3), None, m); guarda(L, (-7.1, y0, Z3), (2.6, y0, Z3), None, m); guarda(L, (7.4, y0, Z3), (x1, y0, Z3), None, m); guarda(L, (x0, y1, Z3), (x1, y1, Z3), 26, m)
    # corredor que liga a doca à passarela, entre a loja e a torre
    tabuado(L, -9.6, -7.0, 38.6, y0, Z3, m, 'x', .8); guarda(L, (-9.6, 38.6, Z3), (-9.6, y0, Z3), None, m); guarda(L, (-9.6, 38.6, Z3), (-7.0, 38.6, Z3), None, m); guarda(L, (-7.0, 46.6, Z3), (-7.0, y0, Z3), None, m)
    # trilho aéreo onde correm os mosquetões da carga, com pórticos e lanternas
    for x in np.arange(x0 + .6, x1, 5.2): L.cil((x, y1 - .1, Z3), (x, y1 - .1, Z3 + 5.9), .10, m['petro'], 8); L.cil((x, y1 - .1, Z3 + 5.8), (x, y0 + .7, Z3 + 5.8), .08, m['petro'], 7); lanterna(L, (x, y0 + 1.5, Z3 + 5.0), m, .8, .15)
    L.cil((x0, y0 + .9, Z3 + 5.7), (x1, y0 + .9, Z3 + 5.7), .075, m['aco'], 8)
    # plataforma do cesto: 13.4 a 18.6, com rede em cima
    tabuado(L, 2.6, 7.4, 48.6, y0, Z3, m, 'x', .8); guarda(L, (2.6, 48.6, Z3), (7.4, 48.6, Z3), None, m); guarda(L, (7.4, 48.6, Z3), (7.4, y0, Z3), None, m); guarda(L, (2.6, 48.6, Z3), (2.6, y0, Z3), None, m)
    X0, X1, Y0, Y1, zr = 2.8, 7.2, 48.7, 52.4, Z3 + 6.9
    for x in (X0, X1):
        for y in (Y0, Y1): L.cil((x, y, Z3), (x, y, zr), .09, m['petro'], 8)
    for a, b in (((X0, Y0), (X1, Y0)), ((X1, Y0), (X1, Y1)), ((X1, Y1), (X0, Y1)), ((X0, Y1), (X0, Y0))): L.cil((*a, zr), (*b, zr), .08, m['cobre'], 7)
    rede(L, lambda u, v: (X0 + (X1 - X0) * u, Y0 + (Y1 - Y0) * v, zr - .05 + .30 * math.sin(math.pi * u) * math.sin(math.pi * v)), 9, 7, m['corda'], .03)
    # rede embaixo das passarelas
    rede(L, lambda u, v: (-12 + 24 * u, 49.4 + 2.4 * v, Z3 - 2.2 - .7 * math.sin(math.pi * v)), 30, 4, m['corda'], .03)
    # pilares até o casco
    for x in (-8, 0, 6, 14, 22, 28): L.cil((x, 53.3, 45.6), (x, 53.3, Z3 - .5), .22, m['petro'], 8); L.cil((x, 53.3, Z3 - 5), (x + 2.2, 53.3, Z3 - .6), .09, m['ferro'], 6); L.cil((x, 53.3, Z3 - 5), (x - 2.2, 53.3, Z3 - .6), .09, m['ferro'], 6)
    # subida para o terraço de cima
    n = 16; [L.caixa((23.5 + i * .42, 55.6 + i * .42, Z3 + i * .0), (.9, 1.8, .14), m['ferro'], b=.02) for i in range(n)]
    tabuado(L, 10.8, 14.2, y1, 61.6, Z3, m, 'x', .9); [guarda(L, (x, y1, Z3), (x, 61.4, Z3), None, m) for x in (10.8, 14.2)]
    L.objeto('Passarela_norte', col); Q = Lote(); placa_esm(Q, col, None, 2.4, .8, (('NET ZONE', .34, .0),), 'verm', M=Tr(5.0, 48.5, zr + .15)); placa_esm(Q, col, None, 3.2, .8, (('MARKET  STAIRS', .28, .0),), 'petro', M=Tr(12.5, 52.05, Z3 + 6.3)); Q.objeto('Placas_norte', col)


# ---------------------------------------------------------------- C: doca, trava e placa de contagem
def doca(col):
    m = mats(); L = Lote(); x0, x1, y0, y1 = DECK; yp0, yp1 = DOCA.y - .62, DOCA.y + 1.85
    tabuado(L, x0, x1, y0, y1, Z3 - .02, m, 'x', .7); L.caixa((2.9, (yp0 + yp1) / 2, Z3 - .012), (5.7, yp1 - yp0, .05), m['cha'], b=.01); L.caixa((-1.6, 38.7, Z3 - .012), (6.6, 2.3, .05), m['cha'], b=.01); L.caixa((.6, 37.6, Z3 - .014), (2.4, 2.6, .05), m['cha'], b=.01); L.caixa((x1 - .10, (yp0 + yp1) / 2, Z3 + .005), (.22, yp1 - yp0, .04), m['haz'], b=.01)
    guarda(L, (x1 - .1, y0, Z3), (x1 - .1, yp0 - .1, Z3), 3, m); guarda(L, (x1 - .1, yp1 + .1, Z3), (x1 - .1, y1 - .1, Z3), 3, m); guarda(L, (x0, y0, Z3), (VAR[0], y0, Z3), 1, m); guarda(L, (VAR[1], y0, Z3), (x1, y0, Z3), 5, m); guarda(L, (x0, y0, Z3), (x0, 38.6, Z3), 5, m); guarda(L, (2.7, y1 - .1, Z3), (x1, y1 - .1, Z3), 2, m)
    for x, y in ((x0 + .3, y0 + .3), (x0 + .3, 41.5), (1.0, y0 + .3), (5.2, 41.6), (-6, 48.6), (1.8, 48.6)): L.cil((x, y, 45.6), (x, y, Z3 - .5), .24, m['petro'], 8); [L.cil((x, y, Z3 - 4), (x + a * 2, y, Z3 - .6), .09, m['ferro'], 6) for a in (-1, 1)]
    for x, y in ((-4, 33), (0, 34.5), (3.5, 32.5), (2.5, 40), (-4, 39)): lanterna(L, (x, y, Z3 - 1.7), m, 1.1, .2, 'blg')
    # braço da trava: poste na doca, viga por cima do guarda-corpo da plataforma
    c = V((DOCA.x, DOCA.y, PLAT_D)) + CABECA; px = 5.30; L.caixa((px, c.y, Z3 + 2.0), (.34, .38, 4.0), m['petro'], b=.04); L.caixa((px, c.y, Z3 + .1), (.7, .7, .2), m['ferro'], b=.03); L.caixa((px, c.y, Z3 + 4.05), (.46, .50, .20), m['cobre'], b=.04); L.caixa(((px + c.x) / 2 + .1, c.y, Z3 + 3.72), (c.x - px + .55, .24, .30), m['petro'], b=.04); L.cil((px, c.y, Z3 + 2.7), ((px + c.x) / 2, c.y, Z3 + 3.6), .06, m['cobre'], 7); L.caixa((c.x, c.y + .04, Z3 + 3.45), (.30, .26, .34), m['ferro'], b=.03); [L.caixa((px - .18, c.y, Z3 + z), (.04, .30, .16), m['haz'], b=.01) for z in (.6, 1.4)]
    # carretel de corda, caixas presas, vasos, barril, banco
    L.torno([(.62, 0), (.62, .1), (.34, .1), (.34, .9), (.62, .9), (.62, 1.0)], m['madc'], Tr(4.5, 32.4, Z3 + .62) @ Rx(90) @ Tr(0, 0, -.5), 20); L.torno([(.34, .12), (.52, .16), (.52, .84), (.34, .88)], m['corda'], Tr(4.5, 32.4, Z3 + .62) @ Rx(90) @ Tr(0, 0, -.5), 20, tampa=False)
    cx = caixote_malha('Caixote_rua', (1.5, 1.4, 1.25)); [inst(cx, col, Tr(x, y, Z3 + z) @ Rz(g) @ Matrix.Scale(s, 4)) for x, y, z, g, s in ((4.6, 40.9, .60, 4, .95), (4.7, 40.7, 1.72, -9, .8), (-6.1, 36.8, .60, 3, .95), (-6.0, 35.2, .52, -6, .82))]; [L.tubo([(4.0 + d, 41.5, Z3), (4.0 + d, 41.5, Z3 + 2.3), (4.0 + d, 40.1, Z3 + 2.3), (4.0 + d, 40.1, Z3)], .045, m['fita'], 6) for d in (.35, .9)]
    for x, y, r in ((-6.4, 33.6, .42), (2.2, 31.6, .36), (-6.5, 32.2, .34)): vt = material('vaso', '#a5522f', .8); L.torno([(r * .7, 0), (r, .7), (r * 1.1, .74), (r * 1.1, .86)], vt, Tr(x, y, Z3), 16); random.seed(int(x * 10)); [L.esfera((x + random.uniform(-.35, .35), y + random.uniform(-.35, .35), Z3 + 1.05 + random.uniform(0, .5)), .22, m['folha'] if random.random() < .75 else m['flor'], 7, 5) for _ in range(12)]; L.caixa((x, y, Z3 + .4), (r * 2.3, .09, .09), m['fita'], b=.01)
    # pórtico da placa
    p = PLACA3
    L.caixa((p.x - .15, 31.7, Z3 + 4.4), (.26, .26, 8.8), m['petro'], b=.04); L.caixa((p.x - .15, 31.7, Z3 + .1), (.6, .6, .2), m['ferro'], b=.03); lanterna(L, (p.x + .25, 31.7, Z3 + 5.1), m, .5, .16); L.cil((p.x - .15, 31.7, Z3 + 6.6), (p.x - .15, 33.2, Z3 + 8.6), .07, m['cobre'], 7)
    L.caixa((p.x - .15, 37.0, Z3 + 8.75), (.3, 10.9, .3), m['cobre'], b=.05); L.objeto('Doca', col)
    Q = Lote(); placa_esm(Q, col, None, 1.5, .8, (('LOCK', .30, .17), ('BEFORE 6:01', .18, -.18)), 'verm', M=Tr(4.02, yp0 - 1.9, Z3 + 3.0) @ Rz(90) @ Tr(-1.6, 0, 0)); Q.objeto('Placas_doca', col)
    luz('Doca_luz', (2.6, 36.6, Z3 + 6.0), 260, .5); luz('Doca_luz2', (-4.2, 35.6, Z3 + 6.2), 150, .5)


def trava_doca(col):
    """cabeça da trava: carcaça com mostrador OPEN/LOCKED virado para o sul, lâmpada, alavanca e duas garras que mordem o corrimão da plataforma. Origem no centro da carcaça"""
    m = mats(); tc, tt = trava(col, False, 'Trava_doca'); L = Lote(); L.caixa((0, 0, 0), (.16, .20, .30), m['aco'], b=.02); L.cil((0, -.02, 0), (0, .10, 0), .14, m['latao'], 14); L.caixa((0, 0, .46), (.10, .11, .74), m['aco'], b=.03); L.torno([(.05, 0), (.105, .04), (.12, .20), (.10, .40), (.05, .45)], m['verm'], Tr(0, 0, .72), 14); al = L.objeto('Alavanca_doca', col); al.rotation_mode = 'QUATERNION'; G = []
    for s in (-1, 1): L = Lote(); L.tubo([(0, 0, 0), (s * .16, 0, -.14), (s * .20, 0, -.40), (s * .11, 0, -.60), (0, 0, -.66)], .055, m['aco'], 8); L.cil((0, -.10, 0), (0, .10, 0), .09, m['latao'], 12); L.caixa((s * .19, 0, -.34), (.07, .16, .22), m['verm'], b=.02); g = L.objeto(f'Garra_doca{s}', col); g.rotation_mode = 'QUATERNION'; G.append(g)
    return tc, tt, al, G


def placa_contagem(col, t_vira, seg0, n):
    """placa de abas de frente para quem chega (leste). Antes: GRAVITY RETURNS e os segundos. Depois: GRAVITY DOWN / WATCH YOUR STEP"""
    m = _ma(); L = Lote(); L.caixa((0, .1, 0), (5.2, .4, 2.3), m['petro'], b=.08); L.caixa((0, -.10, 0), (4.9, .16, 2.0), m['ferro'], b=.04); [L.esfera((s * 2.5, -.14, -.8 + i * .53), .075, emissor('lamp_placa', '#ffb14a', 9), 9, 6) for i in range(4) for s in (-1, 1)]; o = L.objeto('Placa3', col); o.matrix_world = Tr(PLACA3) @ Rz(90)
    tx = material('txt_placa', '#ffe9b8', .5, var=.03, sujeira=.0, bump=0, emis=1.6); fd = material('aba', '#14171b', .55, var=.1, sujeira=.1, bump=.004); ab = []; w = 4.5 / 9
    def aba(t_, k, a, b):
        L = Lote(); [L.caixa((-2.25 + w * (i + .5), 0, s * .21), (w - .04, .05, .41), fd, b=.015) for i in range(9) for s in (-1, 1)]; q = L.objeto(f'Aba3_{len(ab)}', col); q.parent = o; q.location = (0, -.22, (.48, -.48)[k]); q.rotation_mode = 'QUATERNION'; t = texto(t_, .80, tx, col, Tr(0, -.03, 0), 'ariblk.ttf', .005, nome=f'Aba3_{len(ab)}_t', larg=4.35); t.parent = q; ab.append((q, a, b))
    aba('GRAVITY RETURNS', 0, -9, t_vira); aba('GRAVITY DOWN', 0, t_vira, 999); aba('WATCH YOUR STEP', 1, t_vira, 999)
    for i in range(n): aba(f'IN {seg0 - i:02d} SECONDS' if seg0 - i > 1 else 'IN 01 SECOND', 1, -9 if i == 0 else t_vira - seg0 + i, t_vira - seg0 + i + 1)
    return ab


def prancha(col):
    """prancha de embarque: dobradiça na borda da doca; em pé quando fechada, deitada sobre a plataforma quando aberta. Origem na dobradiça, estende-se para +x"""
    m = mats(); L = Lote(); yp0, yp1 = DOCA.y - .50, DOCA.y + 1.72; c = (yp0 + yp1) / 2; L.caixa((.48, 0, .02), (.98, yp1 - yp0, .07), m['cha'], b=.015); L.caixa((.93, 0, .025), (.09, yp1 - yp0, .075), m['haz'], b=.01); [L.cil((0, s * (yp1 - yp0) / 2 - .05, 0), (0, s * (yp1 - yp0) / 2 + .05, 0), .09, m['latao'], 12) for s in (-1, 0, 1)]; o = L.objeto('Prancha', col); o.location = (DECK[1] - .02, c, Z3 + .06); o.rotation_mode = 'QUATERNION'; return o


# ---------------------------------------------------------------- D: ROOF 7
def garrafa(L, p, m, h=.62, r=.13, mat='vidro_v'):
    c = {'vidro_v': '#4d7a56', 'vidro_a': '#8a4f22', 'vidro_c': '#a9c4bd'}[mat]; g = material(mat, c, .10, var=.08, sujeira=.12, bump=0, coat=.6); L.torno([(r * .9, 0), (r, .04), (r, h * .55), (r * .38, h * .74), (r * .36, h), (r * .44, h + .02)], g, Tr(*p), 12); L.cil((p[0], p[1], p[2] + h), (p[0], p[1], p[2] + h + .06), r * .34, m['madc'], 8)


def lata(L, p, m, r=.15, h=.34, c='verm', M=None):
    M = M or Tr(*p); L.torno([(r, 0), (r, h)], m[c], M, 18); L.torno([(r * .94, h), (r * 1.03, h), (r * 1.03, h + .025), (r * .94, h + .025)], m['aco'], M, 18, tampa=False); L.torno([(r * 1.03, -.0), (r * 1.03, .025)], m['aco'], M, 18, tampa=False); L.torno([(1e-3, h + .012), (r, h + .012)], m['latao'], M, 18, tampa=False); L.torno([(r * 1.012, h * .24), (r * 1.012, h * .76)], m['creme'], M, 18, tampa=False)


def roof7(col):
    m = mats(); L = Lote(); x0, x1, y0, y1 = LOJA; zf = Z3 + .02; zt = Z3 + 7.9; tabuado(L, x0, x1, y0, y1 + 2.6, Z3, m, 'x', .7, mat='mad')
    # paredes: fundo e leste em tijolo creme com forro de madeira; oeste com a janelinha
    L.caixa(((x0 + x1) / 2, y1 + .12, Z3 + 3.95), (x1 - x0, .24, 7.9), m['tijc'], b=.03); L.caixa(((x0 + x1) / 2, y1 - .02, Z3 + 1.6), (x1 - x0 - .3, .06, 3.2), m['madc'], b=.02)
    L.caixa((x1 - .12, (y0 + y1) / 2 + .2, Z3 + 3.95), (.24, y1 - y0 - .4, 7.9), m['tijc'], b=.03); L.caixa((x1 - .27, (y0 + y1) / 2 + .2, Z3 + 1.6), (.05, y1 - y0 - .5, 3.2), m['madc'], b=.02)
    wy, ww, wz, wh = 44.3, 1.9, Z3 + 4.35, 1.9      # janela oeste aberta: a cidade baixa aparece de verdade
    for a, b, z0, z1 in ((y0 + .1, wy - ww / 2, 0, 7.9), (wy + ww / 2, y1, 0, 7.9), (wy - ww / 2, wy + ww / 2, 0, wz - wh / 2 - Z3), (wy - ww / 2, wy + ww / 2, wz + wh / 2 - Z3, 7.9)): L.caixa((x0 + .12, (a + b) / 2, Z3 + (z0 + z1) / 2), (.24, b - a, z1 - z0), m['tijc'], b=.02)
    for s in (-1, 1): L.caixa((x0 + .14, wy + s * (ww / 2 + .04), wz), (.36, .14, wh + .3), m['petro'], b=.03); L.caixa((x0 + .14, wy, wz + s * (wh / 2 + .04)), (.40, ww + .4, .14), m['petro'], b=.03)
    L.caixa((x0 + .14, wy, wz), (.10, .07, wh), m['petro'], b=.01); L.caixa((x0 + .14, wy, wz + .25), (.10, ww, .07), m['petro'], b=.01); L.caixa((x0 + .34, wy, wz - wh / 2 - .10), (.5, ww + .3, .10), m['madc'], b=.02)
    # telhado, beiral, chaminé, caixa d'água pequena
    L.caixa(((x0 + x1) / 2, (y0 + y1) / 2 + .1, zt + .12), (x1 - x0 + .8, y1 - y0 + .9, .24), m['cobre'], b=.04); L.grade(20, 1, lambda u, v: (x0 - .6 + (x1 - x0 + 1.2) * u, (y0 - .5) + (y1 - y0 + 1.4) * v, zt + .30 + 1.7 * v), m['telha'], uvs=.5); L.grade(20, 1, lambda u, v: (x1 + .6 - (x1 - x0 + 1.2) * u, (y0 - .5) + (y1 - y0 + 1.4) * v, zt + .26 + 1.7 * v), m['ferro'], uvs=.5); L.torno([(.42, 0), (.42, 3.0), (.60, 3.1), (.60, 3.3), (.2, 3.7)], m['cobre'], Tr(x1 - 1.4, y1 - .8, zt + .6), 14); fumaca(col, V((x1 - 1.4, y1 - .8, zt + 4.3)), 5, .55)
    # postes e lona do balcão
    for x in (x0 + .38, x1 - .5): L.cil((x, 41.15 if x < -2 else 40.5, Z3), (x, 41.15 if x < -2 else 40.5, Z3 + 7.0), .10, m['petro'], 10); [L.torno([(.10, -.08), (.17, -.06), (.17, .06), (.10, .08)], m['cobre'], Tr(x, 41.15 if x < -2 else 40.5, Z3 + z), 12, tampa=False) for z in (.3, 3.4, 6.7)]
    lo = lambda u, v: (x0 - .2 + (x1 - x0 + .5) * u, 42.0 - 2.9 * v, Z3 + 7.7 - .95 * v - .14 * math.sin(math.pi * v)); L.grade(40, 8, lo, m['lisc'], uvs=.42); L.grade(40, 8, lambda u, v: (lambda p: (p[0], p[1], p[2] - .03))(lo(1 - u, v)), m['lisc'], uvs=.42); F = Lote(); F.grade(40, 1, lambda u, v: (x0 - .2 + (x1 - x0 + .5) * u, 39.1, Z3 + 6.75 - v * (.42 + .10 * math.cos(u * math.pi * 20))), m['lisc'], uvs=.42); F.grade(40, 1, lambda u, v: (x1 + .3 - (x1 - x0 + .5) * u, 39.12, Z3 + 6.75 - v * (.42 + .10 * math.cos((1 - u) * math.pi * 20))), m['lisc'], uvs=.42); vira(F, 'Babado_roof7', col, Z3 + 6.75); L.cil((x0 - .3, 39.1, Z3 + 6.78), (x1 + .4, 39.1, Z3 + 6.78), .06, m['cobre'], 8)
    # balcão de madeira com faixa de cobre, trilho de argolas e cintas
    bx0, bx1, by0, by1, bz = BALC; cx, w = (bx0 + bx1) / 2, bx1 - bx0; n = int(w / .46)
    for i in range(n): L.caixa((bx0 + w * (i + .5) / n, by0 + .12, Z3 + 1.35), (w / n - .03, .10, 2.6), m['madc' if i % 3 else 'mad'], b=.02)
    L.caixa((cx, by0 + .10, Z3 + .16), (w + .06, .22, .30), m['cobre'], b=.03); L.caixa((cx, by0 + .07, Z3 + 2.42), (w + .06, .14, .22), m['cobre'], b=.03); [L.caixa((x, (by0 + by1) / 2, Z3 + 1.35), (.14, by1 - by0 - .1, 2.6), m['mad'], b=.02) for x in (bx0 + .07, bx1 - .07)]; L.caixa((cx, by1 - .1, Z3 + 1.35), (w - .2, .08, 2.6), m['mad'], b=.02)
    for i in range(3): L.caixa((cx, by0 + .16 + i * .42, bz - .08), (w + .35, .40, .16), m['mad'], b=.03)
    L.caixa((cx, by0 - .06, bz - .08), (w + .38, .05, .18), m['latao'], b=.015)
    for x in (-4.6, .9): argola(L, (x, by0 + .55, bz), m, 0, .12)
    L.cil((bx0 + .3, by0 - .16, Z3 + 2.15), (bx1 - .3, by0 - .16, Z3 + 2.15), .045, m['aco'], 8); [L.cil((x, by0 - .16, Z3 + 2.15), (x, by0 + .08, Z3 + 2.15), .04, m['aco'], 6) for x in np.linspace(bx0 + .4, bx1 - .4, 6)]
    # prateleiras: fundo e leste, com barra que segura tudo quando o peso muda
    random.seed(77)
    for z in (3.35, 4.55, 5.75):
        L.caixa((cx, y1 - .38, Z3 + z), (x1 - x0 - .6, .62, .09), m['mad'], b=.02); L.cil((x0 + .4, y1 - .70, Z3 + z + .30), (x1 - .5, y1 - .70, Z3 + z + .30), .028, m['latao'], 7); x = x0 + .65
        while x < x1 - .7:
            q = random.random(); p = (x, y1 - .36, Z3 + z + .045)
            if q < .42: garrafa(L, p, m, random.uniform(.5, .74), random.uniform(.11, .15), random.choice(('vidro_v', 'vidro_a', 'vidro_c')))
            elif q < .72: lata(L, p, m, random.uniform(.14, .19), random.uniform(.32, .48), random.choice(('verm', 'petro', 'cobre', 'fita')))
            else: L.torno([(.16, 0), (.20, .06), (.20, .34), (.14, .42), (.17, .50)], m[random.choice(('creme', 'cobre', 'madc'))], Tr(*p), 14)
            x += random.uniform(.36, .58)
    for z in (3.35, 4.75):
        L.caixa((x1 - .52, 44.6, Z3 + z), (.52, 2.6, .09), m['mad'], b=.02); L.cil((x1 - .80, 43.4, Z3 + z + .30), (x1 - .80, 45.8, Z3 + z + .30), .028, m['latao'], 7); y = 43.6
        while y < 45.7:
            p = (x1 - .50, y, Z3 + z + .045); (garrafa(L, p, m, random.uniform(.5, .7), .13, random.choice(('vidro_v', 'vidro_a', 'vidro_c'))) if random.random() < .5 else lata(L, p, m, .17, random.uniform(.34, .46), random.choice(('verm', 'petro', 'cobre')))); y += random.uniform(.40, .55)
    # utensílios pendurados na viga da frente: canecas, conchas, corda; lampiões
    L.cil((x0 + .4, 42.35, Z3 + 6.55), (x1 - .4, 42.35, Z3 + 6.55), .05, m['cobre'], 8)
    F = Lote(); [(F.cil((x, 42.35, Z3 + 6.5), (x, 42.35, Z3 + 6.0), .018, m['aco'], 5), F.torno([(.16, 0), (.19, .05), (.19, .10), (.05, .16)], m['cobre' if i % 2 else 'aco'], Tr(x, 42.35, Z3 + 5.86), 14)) for i, x in enumerate((-5.6, -5.0, 1.5))]; vira(F, 'Panelas', col, Z3 + 6.55)
    for x in (-4.1, -.4): lanterna(L, (x, 42.7, Z3 + 6.15), m, .6, .17)
    lanterna(L, (-2.2, 44.4, Z3 + 6.3), m, 1.2, .17); lanterna(L, (1.9, 39.6, Z3 + 5.9), m, .8, .15); L.torno([(.16, 0), (.14, .03), (.09, .15), (.04, .22)], m['latao'], Tr(x1 - .5, 40.15, Z3 + 5.4), 14); L.cil((x1 - .5, 40.15, Z3 + 5.6), (x1 - .5, 40.5, Z3 + 5.75), .025, m['aco'], 6)
    # coisas sobre o balcão: moedor, vidro de biscoitos, pano, bilhetes
    L.caixa((.85, 41.7, bz + .28), (.44, .44, .5), m['mad'], b=.03); L.torno([(.10, 0), (.24, .20), (.25, .26)], m['cobre'], Tr(.85, 41.7, bz + .54), 16); L.tubo([(.85, 41.7, bz + .80), (.85, 41.7, bz + .92), (1.15, 41.7, bz + .92)], .025, m['aco'], 6); L.esfera((1.15, 41.7, bz + .98), .06, m['verm'], 8, 6); L.caixa((.85, 41.7, bz + .56), (.52, .06, .03), m['fita'], b=.01)
    L.torno([(.20, 0), (.24, .05), (.24, .42), (.18, .50)], material('vidro_pote', '#cfe0dc', .06, alfa=.35, var=0, bump=0, sujeira=.08), Tr(-4.65, 41.85, bz), 16); [L.esfera((-4.65 + .1 * math.cos(i * 2.4), 41.85 + .1 * math.sin(i * 2.4), bz + .08 + i * .045), .075, m['madc'], 7, 5) for i in range(8)]; L.torno([(.19, 0), (.20, .08), (.04, .14)], m['verm'], Tr(-4.65, 41.85, bz + .50), 14)
    L.objeto('Roof7', col)
    # cardápio à mão no lado leste, letreiros, bilhetes
    Q = Lote(); Q.caixa((x1 - .30, 43.05, Z3 + 5.0), (.08, 1.5, 2.3), m['mad'], b=.03); Q.caixa((x1 - .35, 43.05, Z3 + 5.0), (.03, 1.3, 2.1), m['lousa'], b=.01); M = Tr(x1 - .372, 43.05, Z3 + 5.0) @ Rz(-90); [texto(t, s, m['giz'], col, M @ Tr(0, 0, dz) @ Ry(g), 'segoeprb.ttf', .002, larg=1.15) for t, s, dz, g in (('TODAY', .30, .78, 2), ('coffee', .27, .40, 0), ('soup (hold it)', .22, .06, -1), ('rope & clips', .22, -.28, 1), ('good advice: free', .20, -.66, -1))]
    placa_esm(Q, col, None, 4.6, 1.35, (('ROOF 7', .95, .0),), 'verde' if False else 'petro', M=Tr(-1.6, 40.6, Z3 + 9.05), tinta=emissor('letreiro', '#ffdf9e', 1.7), borda='verm'); [Q.cil((-1.6 + s * 1.9, 41.0, Z3 + 7.4), (-1.6 + s * 1.9, 40.75, Z3 + 8.6), .06, m['ferro'], 6) for s in (-1, 1)]; [Q.esfera((-1.6 - 2.1 + i * .7, 40.52, Z3 + 9.05 + s * .80), .085, m['bulbo'], 9, 6) for i in range(7) for s in (-1, 1)]
    placa_esm(Q, col, None, 2.3, 1.5, (('ROOF 7', .46, .28), ('DELIVERIES', .24, -.32)), 'creme', M=Tr(x1 + .62, 40.9, Z3 + 5.55) @ Rz(90), borda='verm'); Q.cil((x1 - .4, 40.95, Z3 + 6.45), (x1 + .55, 40.95, Z3 + 6.45), .05, m['ferro'], 6); placa_esm(Q, col, None, 1.75, 1.25, (('CLIP IN', .34, .24), ('BEFORE YOU GO', .155, -.27)), 'petro', M=Tr(x1 + .55, 41.22, Z3 + 5.55) @ Rz(-90), borda='verm'); L.caixa((-1.75, 43.30, Z3 + ESTRADO / 2 - .05), (6.3, 1.7, ESTRADO - .10), m['mad'], b=.03); [L.caixa((-1.75, 42.58 + .36 * i_, Z3 + ESTRADO - .04), (6.4, .30, .08), m['mad'], b=.02) for i_ in range(5)]; L.cil((-6.62, 37.9, Z3 + 6.32), (-6.62, 41.2, Z3 + 6.32), .40, m['creme'], 14); [L.cil((-6.62, y_, Z3 + 6.32), (-6.62, y_ + .12, Z3 + 6.32), .425, m['fita'], 14) for y_ in (38.4, 39.5, 40.6)]; placa_esm(Q, col, None, 1.7, .62, (('CLIP YOUR CUP', .20, .0),), 'creme', M=Tr(-4.4, by0 + .03, Z3 + 1.55)); placa_esm(Q, col, None, 3.3, 1.15, (('ROOF 7', .72, .0),), 'petro', M=Tr(-1.75, by0 + .02, Z3 + 1.55), borda='verm'); placa_esm(Q, col, None, 1.3, .54, (('RING FOR NICO', .19, .0),), 'verm', M=Tr(.82, by0 + .03, Z3 + 1.75)); Q.objeto('Roof7_placas', col)
    luz('Roof7_a', (-3.4, 42.9, Z3 + 5.6), 120, .35, '#ffb867'); luz('Roof7_b', (.4, 42.9, Z3 + 5.6), 120, .35, '#ffb867'); luz('Roof7_c', (-2.0, 44.6, Z3 + 5.4), 110, .35, '#ffb867'); luz('Roof7_d', (-1.4, 39.4, Z3 + 6.0), 70, .5, '#ffc98a')


# ---------------------------------------------------------------- B: varanda
def varanda(col):
    m = mats(); L = Lote(); x0, x1, y0, y1 = VAR; tabuado(L, x0, x1, y0, y1, Z3 - .02, m, 'y', .62); guarda(L, (x0, y0, Z3), (x1, y0, Z3), 4, m, 1.95); guarda(L, (x0, y0, Z3), (x0, y1, Z3), 4, m, 1.95); guarda(L, (x1, y0, Z3), (x1, y1, Z3), 4, m, 1.95)
    for x in (x0 + .3, x1 - .3): L.tubo([(x, y0 + .4, Z3 - .5), (x, y0 + 2.6, Z3 - 5), (x, 30, Z3 - 12)], .22, m['petro'], 8)
    # caramanchão baixo por onde ele passa: fecha antes de abrir
    for x in (x0 + .1, x1 - .1): L.cil((x, 31.3, Z3), (x, 31.3, Z3 + 6.3), .10, m['petro'], 8); L.cil((x, 35.4, Z3), (x, 35.4, Z3 + 6.3), .10, m['petro'], 8); L.cil((x, 31.0, Z3 + 6.3), (x, 35.8, Z3 + 6.3), .08, m['cobre'], 8)
    for i in range(9): L.caixa(((x0 + x1) / 2, 31.2 + i * .55, Z3 + 6.42), (x1 - x0 + .7, .10, .16), m['mad'], b=.02)
    random.seed(8); [L.esfera((random.uniform(x0, x1), random.uniform(31, 35.8), Z3 + 6.55 + random.uniform(-.12, .2)), random.uniform(.18, .34), m['folha'] if random.random() < .85 else m['flor'], 7, 5) for _ in range(120)]; [L.tubo([(x0 + .1 + .16 * math.sin(k * 1.1), 31.3 + .16 * math.cos(k * 1.1), Z3 + k * .45) for k in range(15)], .035, m['folha'], 5)]; [L.esfera((x0 + .1 + .2 * math.sin(k * 1.1), 31.3 + .2 * math.cos(k * 1.1), Z3 + .4 + k * .42), .15, m['folha'], 6, 5) for k in range(14)]
    for x, y in ((-5.4, 32.2), (-3.8, 33.6), (-2.3, 32.4)): lanterna(L, (x, y, Z3 + 5.5), m, .8, .15)
    for x in (x0 + .55, x1 - .55): L.caixa((x, y0 + .52, Z3 + .32), (.9, .55, .55), m['madc'], b=.03); [L.esfera((x + random.uniform(-.4, .4), y0 + .5 + random.uniform(-.2, .2), Z3 + .72 + random.uniform(0, .18)), .17, m['folha'] if random.random() < .6 else m['flor'], 7, 5) for _ in range(12)]
    # poste de canto com lanterna e uma luneta velha
    L.cil((x1, y0, Z3), (x1, y0, Z3 + 6.6), .09, m['petro'], 8); L.tubo([(x1, y0, Z3 + 6.5), (x1 - .4, y0, Z3 + 6.9), (x1 - .8, y0, Z3 + 6.7)], .05, m['petro'], 7); lanterna(L, (x1 - .8, y0, Z3 + 6.05), m, .6, .16)
    L.cil((x0 + .9, y0 + 1.5, Z3), (x0 + .9, y0 + 1.5, Z3 + 2.9), .07, m['cobre'], 8); L.cil((x0 + 1.3, y0 + 2.0, Z3 + 3.3), (x0 + .5, y0 + 1.0, Z3 + 2.9), .13, m['latao'], 14, .17); L.objeto('Varanda', col); Q = Lote(); placa_esm(Q, col, None, 2.2, .66, (('LOOKOUT', .34, .0),), 'petro', M=Tr(-3.8, 35.75, Z3 + 5.6) @ Rz(180)); Q.objeto('Placa_varanda', col)
    luz('Caramanchao', (-3.8, 33.2, Z3 + 5.0), 90, .4, '#ffc07a')


# ---------------------------------------------------------------- a cidade baixa, para ser vista de cima
def cidade_baixa(col, cs, gn):
    m = mats(); random.seed(91); T_ = Lote(); f = lambda x, y: -13 - .055 * max(0, -45 - y) - .02 * abs(x) + 2.5 * noise.noise(V((x * .02, y * .02, 4)))
    T_.grade(60, 60, lambda u, v: (lambda x, y: (x, y, f(x, y)))(-9.4 + 330 * u, -420 + 380 * v), m['rocha']); T_.grade(40, 40, lambda u, v: (lambda x, y: (x, y, f(x, y)))(21 + 300 * u, -42 + 140 * v), m['rocha']); T_.objeto('Solo_sul', col, ang=60)
    # telhados: ruas em grade irregular, cada vez mais longe
    for i in range(330):
        q = random.random() ** .8; y = -62 - 230 * q; x = random.uniform(-9, 40 + 170 * q)
        if i % 3 == 0: x, y = random.uniform(44, 190), random.uniform(-60, 60)
        x = round(x / 11) * 11 + random.uniform(-1.2, 1.2); inst(random.choice(cs)[0], col, Tr(x, y, f(x, y) - .8) @ Rz(random.choice((0, 0, 180, 90, -90)) + random.uniform(-4, 4)) @ Matrix.Diagonal((1, 1, random.uniform(.8, 1.35), 1)), 'casa_sul')
    L = Lote()
    for x, y, h in ((30, -78, 46), (58, -120, 54), (-4, -150, 40), (96, -90, 60), (20, -190, 58), (130, -160, 64), (75, -30, 44)): z = f(x, y); L.torno([(2.2, 0), (1.5, h), (1.75, h + .5), (1.75, h + 1.2)], m['tij'], Tr(x, y, z), 16); L.torno([(1.62, -.6), (1.74, 0), (1.62, .6)], m['creme'], Tr(x, y, z + h * .8), 16, tampa=False); fumaca(col, V((x, y, z + h + 1.4)), 7, 2.2)
    # galpões grandes com telhado em serra e torres de água, silhuetas
    for x, y, w, d, h in ((52, -84, 34, 22, 16), (14, -118, 28, 20, 15), (100, -130, 40, 26, 20), (-2, -88, 18, 20, 13), (70, 6, 26, 40, 24)):
        z = f(x, y) - 1; L.caixa((x, y, z + h / 2), (w, d, h), m[random.choice(('tij', 'ond', 'tijc'))], b=.2); n = max(2, int(d // 6))
        for i in range(n): a = y - d / 2 + d * i / n; b = d / n; L.add([(x - w / 2, a, z + h), (x + w / 2, a, z + h), (x + w / 2, a, z + h + 3.4), (x - w / 2, a, z + h + 3.4), (x - w / 2, a + b, z + h), (x + w / 2, a + b, z + h)], [(0, 1, 2, 3), (3, 2, 5, 4)], [(1, 5, 2), (0, 3, 4)], m['telha'] if i % 2 else m['ferro'])
        [L.caixa((x - w / 2 + w * (i + .5) / 7, y - d / 2 - .1, z + h * .5), (w / 11, .2, h * .35), m['jl2'], b=.02) for i in range(7)]; [L.caixa((x - w / 2 - .1, y - d / 2 + d * (i + .5) / 4, z + h * .5), (.2, d / 7, h * .35), m['jl1'], b=.02) for i in range(4)]
    for x, y, h in ((40, -58, 34), (110, -60, 40), (8, -170, 36)): z = f(x, y); [L.cil((x + a * 3, y + b * 3, z), (x + a * 1.8, y + b * 1.8, z + h), .28, m['petro'], 6) for a in (-1, 1) for b in (-1, 1)]; L.torno([(3.0, 0), (3.2, .4), (3.2, 5), (2.8, 5.6), (.2, 8)], m['madc'], Tr(x, y, z + h), 18)
    L.objeto('Cidade_sul', col)
    # serras a sul e a sudeste
    S = Lote()
    for k, (d, h, b, s) in enumerate(((420, 60, -70, .006), (640, 120, -90, .0035))):
        def g(u, v): a = rad(196 + 160 * u); r = d * (1 + .5 * v); t = noise.fractal(V((math.cos(a) * d * s * 3, math.sin(a) * d * s * 3, k * 7 + 30)), 1, 2.1, 7) * .5 + .5; return (r * math.cos(a), r * math.sin(a), b + (h * t * 1.5) * math.sin(math.pi * min(1, v * 1.15 + .02)) ** .8)
        S.grade(150, 12, g, m['rocha'])
    S.objeto('Serras_sul', col, ang=70)
    # lâmpadas que acendem enquanto ele olha: rua, telhados, bairro ao longe
    lam = Lote(); lam.esfera((0, 0, 0), .30, emissor('acende', '#ffc06a', 16), 8, 6); lm = lam.malha('Acende'); rj = random.Random(5)
    for i in range(150):
        if i < 34: p = (rj.choice((-8.6, 9.3)) + rj.uniform(-.2, .2), -40 + i * 1.7, rj.uniform(5.5, 7.5)); s = .8
        elif i < 60: p = (rj.uniform(10, 21), rj.uniform(-38, 8), rj.uniform(24.6, 31)); s = .7
        else: y = -60 - 210 * rj.random(); x = rj.uniform(-9, 60 + .5 * -y); p = (x, y, f(x, y) + rj.uniform(8, 17)); s = 1.1 + .006 * -y
        o = inst(lm, col, Tr(p), 'Acende'); o.scale = (s,) * 3; o.visible_shadow = False; LUZES_BAIXO.append((o, 48.6 + 6.2 * rj.random() ** .9 if i % 5 else -9, s))
    # gente na rua lá embaixo
    for i in range(16): x, y = rj.uniform(-7.5, 4.2), rj.uniform(-34, 22); g_ = rj.choice((0, 180, 170, 10)); o = inst(gn[i % 5], col, Tr(x, y, 0) @ Rz(g_), 'gente_v'); VIVOS.append((o, V((x, y, 0)), V((.1, 1, 0)), rj.uniform(2, 5), rj.uniform(.10, .16), rj.uniform(0, 6), g_))


def construir_fita3():
    r = construir_fita2(); ce = bpy.data.collections['CENARIO']; cs, gn = casas(), gente(); c = colecao('UPPER', ce)
    r.update(torre(colecao('TORRE', c))); praca(colecao('PRACA', c), cs, gn); terracos(colecao('TERRACOS', c), cs, gn); blocos(colecao('BLOCOS', c), cs); passarela_norte(colecao('PASSARELA_NORTE', c)); doca(colecao('DOCA', c)); roof7(colecao('ROOF7', c)); varanda(colecao('VARANDA', c)); cidade_baixa(colecao('CIDADE_BAIXA', c), cs, gn); return r
