# cenario.py: cidade definitiva. Módulos em malha única + instâncias; detalhe perto da lente, volume simples ao longe.
from mapa import *
from adereco import _mats, caixote_malha
from personagens import *
from movimento import T, sv, janela
from mathutils import noise
LUZ = []           # (objeto, energia, grupo)


def mats():
    m = _mats(); M = material
    m.update(tij=M('par_tijolo', '#99563f', .85, var=.22, escala=.25, padrao='tijolo', cor2='#74382a', cor3='#a08f7a', pu=.85, pv=.85, sujeira=.35, bump=.05, forca=.7), tijc=M('par_tijolo_creme', '#cdb48d', .85, var=.18, escala=.25, padrao='tijolo', cor2='#b3936b', cor3='#8d7b66', pu=.85, pv=.85, sujeira=.4, bump=.05, forca=.7),
             ond=M('metal_ond', '#2b6d70', .5, .35, var=.2, escala=.3, padrao='ondulado', cor2='#1d5053', cor3='#7a4326', sujeira=.6, bump=.06, forca=.8), ondc=M('metal_ond_cobre', '#a8623a', .45, .6, var=.2, escala=.3, padrao='ondulado', cor2='#78401f', cor3='#3f6b5c', sujeira=.55, bump=.06, forca=.8), reb=M('reboco', '#dcc9a2', .9, var=.16, escala=.35, cor3='#8f7a5e', sujeira=.55, bump=.03), rebv=M('reboco_verde', '#3d7a74', .88, var=.16, escala=.35, cor3='#c9b48f', sujeira=.45, bump=.03),
             pav=M('piso_pedra', '#a39480', .7, var=.18, escala=.4, padrao='pedra', cor2='#857663', cor3='#4b4238', pu=1.5, pv=1.4, sujeira=.35, bump=.06, forca=.8), cha=M('piso_chapa', '#5d646a', .42, .85, var=.15, escala=.5, padrao='chapa', cor3='#7b4a2b', sujeira=.45, bump=.02, forca=.8), mad=M('mad_escura', '#6b4227', .6, var=.2, padrao='madeira', cor2='#452716', sujeira=.3, bump=.015), madc=M('mad_clara', '#b98a55', .6, var=.2, padrao='madeira', cor2='#8a5f35', sujeira=.25, bump=.012),
             lis=M('lona_listra', '#efe0bd', .85, var=.08, escala=.4, padrao='listra', cor2='#23676b', sujeira=.3, bump=.01, pu=1.7, transl=.42), lisc=M('lona_cobre', '#efe0bd', .85, var=.08, escala=.4, padrao='listra', cor2='#b9622f', sujeira=.3, bump=.01, pu=1.5, transl=.42), corda=M('corda', '#cdb68a', .95, var=.15, escala=3, bump=.01, sujeira=.1), rocha=M('rocha', '#7a6a5c', .95, var=.1, padrao='rocha', cor2='#58504c', cor3='#8c7a5e', sujeira=0, bump=.9, forca=.9), folha=M('folhagem', '#5f7f3b', .8, var=.35, escala=1.2, bump=.05, sujeira=.1), flor=M('flor', '#d9743c', .8, var=.3, bump=0),
             telha=M('telhado', '#3c4a50', .55, .3, var=.18, escala=.4, padrao='ondulado', cor3='#7a4a2c', sujeira=.45, bump=.05, pu=1.4), blg=emissor('bulbo_longe', '#ffc476', 6), haz=M('faixa_risco', '#e0a02c', .55, var=.1, padrao='listra', cor2='#222326', pu=.6, sujeira=.35, bump=0), lousa=M('lousa', '#1f2a28', .9, var=.1, sujeira=.3, bump=0), giz=M('giz', '#f3ecd8', .95, var=0, sujeira=0, bump=0),
             j1=janela_acesa('jan_quente', '#ffb765', 2.0), j2=janela_acesa('jan_ambar', '#ff9e45', 1.4), j3=janela_acesa('jan_noite', '#ffc987', 1.7), jl1=janela_acesa('jan_l1', '#ffb45c', 5.5), jl2=janela_acesa('jan_l2', '#ff9a3e', 3.6), jl3=janela_acesa('jan_l3', '#ffcb8a', 4.4), vid=M('vidro_escuro', '#27343a', .08, .2, var=.1, sujeira=.25, bump=0, coat=.5), bulbo=emissor('bulbo', '#ffbe66', 13), bulb2=emissor('bulbo_b', '#ffbe66', 13), pano1=M('pano_verm', '#b0402c', .9, padrao='tecido'), pano2=M('pano_creme', '#e9dcc0', .9, padrao='tecido'), pano3=M('pano_petro', '#2a7074', .9, padrao='tecido'))
    return m


def luz(nome, p, e, r=.25, c='#ffb25e', grupo=0):
    l = bpy.data.lights.new(nome, 'POINT'); l.energy = e; l.shadow_soft_size = r; l.color = cor(c)[:3]; o = bpy.data.objects.new(nome, l); o.location = p; colecao('LUZES').objects.link(o); LUZ.append((o, e, grupo)); return o


def aro(L, c, r, mat, e=.03, eixo='y', n=14):
    f = {'y': lambda t: (c[0] + r * math.cos(t), c[1], c[2] + r * math.sin(t)), 'x': lambda t: (c[0], c[1] + r * math.cos(t), c[2] + r * math.sin(t)), 'z': lambda t: (c[0] + r * math.cos(t), c[1] + r * math.sin(t), c[2])}[eixo]
    L.tubo([f(2 * math.pi * i / n) for i in range(n)], e, mat, 6, True)


# ---------------------------------------------------------------- janelas (vão no plano xz, frente para -y)
def janela_mod(nome, w, h, moldura, vidro, tipo=0):
    m = mats(); L = Lote(); L.caixa((0, .10, 0), (w, .06, h), vidro, b=.005)
    for s in (-1, 1): L.caixa((s * (w / 2 + .06), .0, 0), (.16, .30, h + .28), moldura, b=.03)
    L.caixa((0, 0, h / 2 + .07), (w + .28, .32, .16), moldura, b=.03); L.caixa((0, -.10, -h / 2 - .08), (w + .46, .50, .16), moldura, b=.04)
    if tipo != 2: L.caixa((0, .03, 0), (.06, .08, h), moldura, b=.01); [L.caixa((0, .03, h * q), (w, .08, .06), moldura, b=.01) for q in (-.17, .17)]
    if tipo == 1:
        for s in (-1, 1):
            L.caixa((s * (w * .5 + .42), -.12, 0), (.62, .09, h + .1), m['petro'], b=.03); [L.caixa((s * (w * .5 + .42), -.17, -h / 2 + .2 + q * .22), (.5, .06, .12), m['petro'], rot=(28, 0, 0), b=.01) for q in range(int((h - .2) / .22))]
    if tipo == 2:
        for i in range(5): L.cil((-w / 2 + w * (i + .5) / 5, -.22, -h / 2 - .1), (-w / 2 + w * (i + .5) / 5, -.22, h / 2 + .1), .025, m['ferro'], 6)
        for q in (-.4, 0, .4): L.caixa((0, -.22, h * q), (w + .3, .05, .07), m['ferro'], b=.01)
    if tipo == 3:   # floreira com grade
        L.caixa((0, -.42, -h / 2 - .02), (w + .5, .5, .34), m['madc'], b=.04); random.seed(len(nome))
        for i in range(12): L.esfera((-w / 2 + w * i / 11, -.42 + random.uniform(-.1, .1), -h / 2 + .28 + random.uniform(0, .12)), .17, m['folha'] if i % 3 else m['flor'], 7, 5)
        [L.tubo([(-w / 2 - .2 + (w + .4) * i / 6, -.66, -h / 2), (-w / 2 - .2 + (w + .4) * i / 6, -.66, -h / 2 + .7), (-w / 2 - .2 + (w + .4) * i / 6, -.12, -h / 2 + .85)], .018, m['ferro'], 5) for i in range(7)]
    return L.malha(nome)


def olhar(d): return {'O': Rz(-90), 'S': Matrix(), 'L': Rz(90), 'N': Rz(180)}[d]     # face da parede: oeste, sul...


def predio(col, nome, x0, x1, y0, y1, z0, z1, mat, faces='O', jan=None, andar=4.2, passo=2.7, seed=0, base=None, topo=True):
    """volume com cornijas, pilastras, tubos e janelas instanciadas"""
    m = mats(); L = Lote(); random.seed(seed); cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; L.caixa((cx, cy, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), mat, b=.08); md = random.choice([m['cobre'], m['petro'], m['creme']])
    if topo: L.caixa((cx, cy, z1 + .1), (x1 - x0 + .7, y1 - y0 + .7, .5), m['creme'], b=.1); L.caixa((cx, cy, z1 - .5), (x1 - x0 + .35, y1 - y0 + .35, .22), md, b=.05)
    na = int((z1 - z0) // andar)
    for f in faces:
        lado = (y1 - y0) if f in 'OL' else (x1 - x0); n = max(1, int(lado // passo)); R = olhar(f); c = {'O': (x0, cy), 'L': (x1, cy), 'S': (cx, y0), 'N': (cx, y1)}[f]
        for a in range(na):
            z = z0 + a * andar + andar * .55
            if a and a % 2 == 0: L.M = Tr(c[0], c[1], z0 + a * andar) @ R; L.caixa((0, -.1, 0), (lado + .1, .3, .2), md, b=.05); L.M = Matrix()
            for i in range(n):
                if random.random() < .10: continue
                q = Tr(c[0], c[1], z) @ R @ Tr(-lado / 2 + lado * (i + .5) / n, -.02, 0); inst(random.choice(jan), col, q, 'jan')
        # pilastras, tubos e caixas
        L.M = Tr(c[0], c[1], 0) @ R
        for s in (-1, 1): L.caixa((s * (lado / 2 - .25), -.12, (z0 + z1) / 2), (.55, .3, z1 - z0), m['creme'] if mat is m['tij'] else md, b=.05)
        for k in range(max(1, int(lado // 7))):
            x = random.uniform(-lado / 2 + 1, lado / 2 - 1); zt = random.uniform(z0 + 6, z1 - 1); L.tubo([(x, -.35, z0), (x, -.35, zt), (x + .7, -.35, zt + .5), (x + .7, -.35, z1 + .8)], .16, random.choice([m['cobre'], m['ferro'], m['latao']]), 9)
            for z in np.arange(z0 + 1.5, zt, 3.0): L.caixa((x, -.25, z), (.5, .3, .16), m['ferro'], b=.03)
        L.M = Matrix()
    return L.objeto(nome, col)


def rede(L, f, nu, nv, mat, r=.022):
    for i in range(nu + 1): L.tubo([f(i / nu, j / 14) for j in range(15)], r, mat, 4)
    for j in range(nv + 1): L.tubo([f(i / 14, j / nv) for i in range(15)], r, mat, 4)
    for s in (0, 1): L.tubo([f(s, j / 14) for j in range(15)], r * 2.6, mat, 6); L.tubo([f(i / 14, s) for i in range(15)], r * 2.6, mat, 6)


def varal(L, a, b, m, seed, n=6):
    random.seed(seed); a, b = V(a), V(b); L.cabo(a, b, .025, m['corda'], .5); d = b - a
    for i in range(n):
        t = (i + .8) / (n + .6); p = a + d * t - V((0, 0, .5 * 4 * t * (1 - t))); w, h = random.uniform(.7, 1.3), random.uniform(1.0, 1.7); u = d.normalized(); k = random.choice([m['pano1'], m['pano2'], m['pano3'], m['pano2']]); fz = random.uniform(0, 6)
        for sg in (1, -1): L.grade(5, 5, lambda x, y: tuple(p + u * ((x - .5) * w * sg) - V((0, 0, h * y)) + V((-u.y, u.x, 0)) * (.10 * math.sin(3 * y + fz) * y + .01 * sg)), k)


def poste(col, p, nome, grupo=0, e=260):
    m = mats(); L = Lote(); L.torno([(.42, 0), (.42, .12), (.30, .22), (.26, .9), (.16, 1.0), (.12, 1.3), (.10, 6.6), (.14, 6.7), (.10, 6.8)], m['petro'], n=14)
    for a in (0, 90, 180, 270): L.M = Rz(a); L.caixa((.38, 0, .06), (.12, .12, .14), m['aco'], b=.02); L.M = Matrix()
    for z in (2.6, 3.1): L.torno([(.10, -.08), (.18, -.06), (.18, .06), (.10, .08)], m['cobre'], Tr(0, 0, z), 12, tampa=False)
    for s in (-1, 1): aro(L, (s * .34, 0, 2.6), .16, m['aco'], .04); L.tubo([(s * .1, 0, 6.2), (s * .6, 0, 6.6), (s * 1.0, 0, 6.5), (s * 1.0, 0, 6.2)], .055, m['petro'], 7)
    L.cil((0, -.17, 3.0), (0, -.17, 2.2), .05, m['cobre'], 8)
    for s in (-1, 1):
        q = Tr(s * 1.0, 0, 5.6); L.torno([(.05, .62), (.30, .48), (.33, .40), (.28, .40)], m['petro'], q, 10); L.torno([(.27, -.30), (.29, .42)], material('vidro_lamp', '#ffe0a8', .1, alfa=.22, var=0, bump=0, sujeira=.1), q, 10, tampa=False); L.torno([(.28, -.34), (.30, -.28), (.10, -.44), (.03, -.52)], m['petro'], q, 10); L.esfera((s * 1.0, 0, 5.66), .15, m['bulbo'] if grupo == 0 else m['bulb2'], 10, 7)
        for a in range(5): t = a * 2 * math.pi / 5; L.cil((s + .29 * math.cos(t), .29 * math.sin(t), 5.3), (s + .30 * math.cos(t), .30 * math.sin(t), 6.02), .016, m['petro'], 5)
    o = L.objeto(nome, col); o.location = p; luz(nome + '_luz', V(p) + V((0, 0, 5.4)), e, .5, grupo=grupo); return o


def banco_malha():
    m = mats(); L = Lote()
    for i in range(4): L.caixa((0, -.42 + i * .28, 1.36), (4.2, .23, .12), m['madc'], b=.03)
    for i in range(3): L.caixa((0, .62 + i * .06, 1.75 + i * .33), (4.2, .10, .27), m['madc'], rot=(-10, 0, 0), b=.03)
    for s in (-1, 0, 1):
        L.caixa((s * 1.85, .0, .66), (.14, 1.1, .12), m['petro'], b=.03); L.tubo([(s * 1.85, -.48, .0), (s * 1.85, -.45, 1.25), (s * 1.85, .45, 1.28), (s * 1.85, .60, 1.5), (s * 1.85, .78, 2.75)], .075, m['petro'], 8); L.tubo([(s * 1.85, .55, 0), (s * 1.85, .52, 1.3)], .075, m['petro'], 8)
        for y in (-.48, .55): L.caixa((s * 1.85, y, .05), (.42, .42, .10), m['ferro'], b=.03); [L.cil((s * 1.85 + q, y, .08), (s * 1.85 + q, y, .16), .05, m['aco'], 6) for q in (-.14, .14)]
    for s in (-1, 1): L.tubo([(s * 1.98, -.42, 1.3), (s * 2.0, -.46, 2.05), (s * 2.0, .1, 2.12), (s * 1.98, .66, 2.0)], .06, m['cobre'], 8)
    for x in (-1.2, 1.2): L.caixa((x, .16, 1.44), (.18, .95, .03), m['fita'], b=.01); L.caixa((x, -.45, 1.35), (.18, .05, .25), m['fita'], b=.01); L.caixa((x, -.40, 1.47), (.26, .22, .06), m['aco'], b=.02)
    return L.malha('Banco')


def lixeira_malha():
    m = mats(); L = Lote(); L.torno([(.52, .12), (.56, .2), (.60, 2.0), (.63, 2.06)], m['ond'], n=20); L.torno([(.66, 2.04), (.68, 2.18), (.50, 2.42), (.12, 2.50), (1e-3, 2.5)], m['petro'], n=20, tampa=False)
    for z in (.5, 1.3): L.torno([(.60, -.05), (.635, -.04), (.635, .04), (.60, .05)], m['cobre'], Tr(0, 0, z), 20, tampa=False)
    L.caixa((0, -.70, 2.05), (.24, .14, .40), m['aco'], b=.03); L.caixa((0, -.80, 1.95), (.10, .10, .34), m['verm'], b=.03); L.caixa((0, .70, 2.05), (.4, .16, .22), m['cobre'], b=.04); L.tubo([(-.2, 0, 2.48), (-.2, 0, 2.66), (.2, 0, 2.66), (.2, 0, 2.48)], .04, m['cobre'], 7)
    for a in (45, 135, 225, 315): L.M = Rz(a); L.caixa((.58, 0, .08), (.36, .22, .16), m['ferro'], b=.03); L.M = Matrix()
    return L.malha('Lixeira')


def mesa_malha():
    m = mats(); L = Lote(); L.torno([(.05, 0), (1.05, 0), (1.10, .05), (1.08, .11), (.05, .12)], m['madc'], Tr(0, 0, 2.62), 28); L.torno([(1.09, .01), (1.13, .03), (1.13, .09), (1.09, .11)], m['cobre'], Tr(0, 0, 2.62), 28, tampa=False); L.torno([(.62, 0), (.62, .08), (.16, .22), (.10, .5), (.10, 2.4), (.34, 2.62)], m['petro'], n=16)
    for s in (0, 90): L.M = Rz(s + 20) @ Tr(0, 0, 2.755); L.caixa((0, 0, 0), (2.24, .16, .03), m['fita'], b=.008); [L.caixa((q * 1.12, 0, -.14), (.04, .16, .30), m['fita'], b=.008) for q in (-1, 1)]; L.caixa((.55, 0, .025), (.2, .24, .05), m['aco'], b=.015); L.M = Matrix()
    for a in range(4): L.M = Rz(45 + a * 90); L.caixa((.52, 0, .06), (.2, .2, .12), m['aco'], b=.03); L.M = Matrix()
    # porta-copos com presilha e açucareiro travado
    for x, y in ((-.5, .4), (.15, -.62)): L.torno([(.30, 0), (.33, .02), (.33, .22), (.30, .22)], m['latao'], Tr(x, y, 2.75), 18, tampa=False)
    L.torno([(.2, 0), (.22, .3), (.24, .32), (.2, .42), (.05, .47)], m['petro'], Tr(-.45, -.35, 2.75), 14); L.caixa((-.45, -.35, 3.0), (.06, .52, .34), m['aco'], b=.02); return L.malha('Mesa')


def cadeira_malha():
    m = mats(); L = Lote(); L.torno([(.05, 0), (.52, 0), (.54, .06), (.5, .12)], m['madc'], Tr(0, 0, 1.38), 18); [L.tubo([(x * .42, y * .42, 0), (x * .36, y * .36, 1.4)], .05, m['petro'], 7) for x in (-1, 1) for y in (-1, 1)]; aro(L, (0, 0, .55), .42, m['petro'], .035, 'z')
    L.tubo([(-.44, .3, 1.42), (-.50, .52, 2.6), (0, .66, 2.95), (.50, .52, 2.6), (.44, .3, 1.42)], .05, m['petro'], 8); L.caixa((0, .56, 2.35), (.82, .08, .34), m['madc'], rot=(-8, 0, 0), b=.03); L.caixa((0, .02, 1.53), (1.04, .15, .03), m['fita'], b=.01); [L.caixa((x * .42, y * .42, .05), (.24, .24, .1), m['aco'], b=.03) for x in (-1, 1) for y in (-1, 1)]; return L.malha('Cadeira')


# ---------------------------------------------------------------- rua
def rua(col):
    m = mats(); L = Lote(); L.caixa((.25, 0, -.5), (18.5, 80, 1), m['pav'], b=.02)
    for x, w in ((3.25, 2.6), (6.0, 1.55)):
        for i in range(20): L.caixa((x, -22 + i * 4, .012), (w, 3.94, .08), m['cha'], b=.015); [L.cil((x + a * (w / 2 - .18), -22 + i * 4 + b * 1.75, .05), (x + a * (w / 2 - .18), -22 + i * 4 + b * 1.75, .075), .06, m['aco'], 8) for a in (-1, 1) for b in (-1, 0, 1)]
    for i in range(20): L.caixa((1.72, -22 + i * 4, .02), (.24, 3.9, .07), m['haz'], b=.01)
    # sarjeta com grade e anéis de ancoragem no chão
    for i in range(70): L.caixa((-1.0 + 0, -12 + i * .58, .012), (.62, .12, .05), m['ferro'], b=.01)
    for s in (-1, 1): L.caixa((-1.0 + s * .36, 8, .015), (.10, 40, .06), m['ferro'], b=.01)
    for y in range(-10, 28, 5): L.caixa((-3.2, y, .03), (.5, .5, .07), m['cobre'], b=.03); aro(L, (-3.2, y, .16), .15, m['aco'], .035)
    L.torno([(.05, .02), (.80, .02), (.84, .05), (.80, .06), (.05, .05)], m['ferro'], Tr(-3.9, 3.0, 0), 24)
    # balaustrada e mureta oeste
    vao = lambda y: ABERT[0] - .05 < y < ABERT[1] + .05      # Fita 04: a balaustrada abre para os degraus da praça de baixo
    for ya, yb in ((-40, ABERT[0]), (ABERT[1], 40)): c_, d_ = (ya + yb) / 2, yb - ya; L.caixa((-9.1, c_, .5), (.7, d_, 1.0), m['tijc'], b=.05); L.caixa((-9.1, c_, 3.05), (.34, d_, .20), m['cobre'], b=.05); L.caixa((-9.1, c_, 1.05), (.9, d_, .16), m['creme'], b=.04)
    for y in [-39 + i * 3 for i in range(27)] + list(ABERT): (vao(y) and y not in ABERT) or (L.caixa((-9.1, y, 2.0), (.24, .24, 2.1), m['petro'], b=.04), L.esfera((-9.1, y, 3.3), .20, m['latao'], 10, 7))
    for i in range(160): vao(-39.5 + i * .5) or L.cil((-9.1, -39.5 + i * .5, 1.1), (-9.1, -39.5 + i * .5, 3.0), .03, m['ferro'], 5)
    # corrimão de segurança
    for y in range(-14, 11, 4):
        L.cil((TRILHO_X, y, 0), (TRILHO_X, y, 2.86), .085, m['petro'], 10); L.torno([(.24, 0), (.24, .08), (.12, .18)], m['ferro'], Tr(TRILHO_X, y, .04), 12); L.torno([(.09, -.10), (.15, -.08), (.15, .08), (.09, .10)], m['latao'], Tr(TRILHO_X, y, 2.72), 12); L.caixa((TRILHO_X, y, 1.7), (.18, .18, .5), m['haz'], b=.02)
    L.cil((TRILHO_X, -16, TRILHO_Z), (TRILHO_X, 10, TRILHO_Z), .10, m['cobre'], 12); L.cil((TRILHO_X, -16, 1.45), (TRILHO_X, 10, 1.45), .05, m['cobre'], 8); L.esfera((TRILHO_X, 10.05, TRILHO_Z), .15, m['latao'], 10, 7); L.objeto('Rua', col)
    for y in (-3.9, 8.15):
        P = Lote(); P.caixa((0, 0, 0), (.05, 1.25, .62), m['petro'], b=.02); o = P.objeto('Plaquinha', col); o.location = (TRILHO_X, y, 2.28); texto('CLIP IN', .34, m['giz'], col, Tr(TRILHO_X - .035, y, 2.28) @ Rz(-90), larg=1.05, prof=.004)
    b = banco_malha(); lx = lixeira_malha(); inst(b, col, Tr(-2.6, 13.75, 0) @ Rz(196)); inst(b, col, Tr(-6.6, 2.0, 0) @ Rz(100)); inst(b, col, Tr(-6.8, 20, 0) @ Rz(92)); inst(lx, col, Tr(-4.9, 11.6, 0) @ Rz(20)); inst(lx, col, Tr(8.7, 9.0, 0) @ Rz(-90)); inst(lx, col, Tr(-7.8, -2, 0) @ Rz(60))
    poste(col, (-5.2, 8.0, 0), 'Poste1', 0); poste(col, (-5.6, 24.0, 0), 'Poste2', 1); poste(col, (-5.0, -7.0, 0), 'Poste3', 0)
    # jardim gradeado
    G = Lote(); G.caixa((0, 0, .5), (3.4, 1.7, 1.0), m['tijc'], b=.06); G.caixa((0, 0, 1.0), (3.6, 1.9, .14), m['creme'], b=.03); random.seed(9)
    for i in range(46): G.esfera((random.uniform(-1.4, 1.4), random.uniform(-.6, .6), 1.25 + random.uniform(0, .7)), random.uniform(.18, .36), m['folha'] if random.random() < .8 else m['flor'], 8, 6)
    for i in range(11): x = -1.6 + i * .32; G.tubo([(x, -.85, 1.05), (x, -.80, 2.2), (x, -.4, 2.65), (x, .4, 2.65), (x, .80, 2.2), (x, .85, 1.05)], .028, m['ferro'], 5)
    for y, z in ((-.83, 1.6), (.83, 1.6), (-.6, 2.45), (.6, 2.45)): G.cil((-1.65, y, z), (1.65, y, z), .032, m['ferro'], 6)
    g = G.malha('Jardim'); inst(g, col, Tr(-6.9, 13.8, 0) @ Rz(90)); inst(g, col, Tr(-7.1, 28.2, 0) @ Rz(0)); inst(g, col, Tr(-6.8, -12, 0) @ Rz(90))


def cafe(col):
    m = mats(); jan = [janela_mod('jan_a', 1.35, 2.2, m['creme'], m['j1'], 1), janela_mod('jan_b', 1.35, 2.2, m['creme'], m['j2'], 0), janela_mod('jan_c', 1.35, 2.2, m['cobre'], m['vid'], 0), janela_mod('jan_d', 1.4, 2.1, m['creme'], m['j3'], 3)]
    predio(col, 'Cafe_alto', FACHADA, 21, -6, 9.6, 9.6, 27, m['tij'], 'ON', jan, seed=3); L = Lote(); x = FACHADA
    # térreo: base verde, vitrines, porta
    L.caixa((x + 7.1, 1.8, 4.8), (8.8, 15.6, 9.6), m['madc'], b=.02); L.caixa((x + 1.35, 1.8, 8.0), (2.7, 15.6, 3.2), m['rebv'], b=.05); L.caixa((x + 1.35, 1.8, .8), (2.7, 15.6, 1.6), m['rebv'], b=.05)
    for a_, b_ in ((-6, -5.25), (-1.15, .75), (3.25, 5.0), (9.0, 9.6)): L.caixa((x + 1.35, (a_ + b_) / 2, 4.0), (2.7, b_ - a_, 5.2), m['rebv'], b=.04)
    random.seed(12)
    for z in (3.0, 4.35, 5.6):      # estante de fundo
        for a_, b_ in ((-5.2, -1.2), (5.05, 8.95)): L.caixa((x + 2.45, (a_ + b_) / 2, z), (.5, b_ - a_, .10), m['mad'], b=.02); [L.torno([(.2, 0), (.22, .5), (.14, .58), (.15, .75)], random.choice([m['latao'], m['petro'], m['creme'], m['cobre'], m['verm'], m['papel']]), Tr(x + 2.42, a_ + .35 + q * .55, z + .05), 10) for q in range(int((b_ - a_) / .55)) if random.random() < .85]; L.caixa((x + 2.16, (a_ + b_) / 2, z + .4), (.03, b_ - a_, .09), m['fita'], b=.01)
    for y in (-3.2, 7.0): L.caixa((x + 1.5, y, 2.1), (.9, 3.0, 1.2), m['cobre'], b=.12); L.caixa((x + 1.5, y + .4, 3.0), (.8, 1.3, .8), m['aco'], b=.1); [L.torno([(.05, .3), (.42, .0), (.44, -.03)], m['cobre'], Tr(x + 1.1, y + q, 5.6), 14, tampa=False) for q in (-1.1, 1.1)]; [L.esfera((x + 1.1, y + q, 5.55), .16, m['bulbo'], 10, 7) for q in (-1.1, 1.1)]; [L.cil((x + 1.1, y + q, 5.9), (x + 1.1, y + q, 6.5), .025, m['ferro'], 5) for q in (-1.1, 1.1)]
    L.caixa((x - .15, 1.8, .55), (.4, 15.6, 1.1), m['tijc'], b=.05); L.caixa((x - .30, 1.8, 9.35), (.8, 16.0, .6), m['creme'], b=.1); L.caixa((x - .2, 1.8, 8.95), (.5, 15.9, .22), m['cobre'], b=.05)
    for y, w in ((-3.2, 4.2), (7.0, 4.0)):
        L.caixa((x - .06, y, 3.9), (.05, w, 4.4), material('vidro_vitrine', '#dfeeee', .04, alfa=.16, var=0, sujeira=0, bump=0, spec=.8), b=.005); [L.caixa((x - .20, y + s * w / 2, 3.9), (.34, .24, 4.9), m['mad'], b=.04) for s in (-1, 1)]; [L.caixa((x - .20, y, z), (.36, w + .3, .26), m['mad'], b=.04) for z in (1.6, 6.2)]; [L.caixa((x - .17, y - w / 2 + w * i / 4, 3.9), (.12, .08, 4.4), m['mad'], b=.01) for i in (1, 2, 3)]; L.caixa((x - .17, y, 5.1), (.12, w, .09), m['mad'], b=.01)
        # prateleira com potes presos por cinta
        L.caixa((x - .30, y, 2.45), (.42, w - .3, .08), m['mad'], b=.02); [L.torno([(.17, 0), (.18, .45), (.12, .5), (.13, .62)], random.choice([m['latao'], m['petro'], m['creme'], m['cobre']]), Tr(x - .36, y - w / 2 + .5 + i * .48, 2.5), 12) for i in range(int((w - .6) / .48))]; L.caixa((x - .56, y, 2.78), (.03, w - .4, .09), m['fita'], b=.01)
    L.caixa((x - .08, 2.0, 3.35), (.12, 2.3, 6.1), m['j2'], b=.01); [L.caixa((x - .22, 2.0 + s * 1.25, 3.4), (.4, .3, 6.6), m['mad'], b=.05) for s in (-1, 1)]; L.caixa((x - .22, 2.0, 6.75), (.4, 2.8, .3), m['mad'], b=.05); L.caixa((x - .16, 2.0, 1.3), (.16, 2.2, 1.9), m['mad'], b=.03); L.caixa((x - .16, 2.0, 4.9), (.14, 2.2, .14), m['mad'], b=.02); L.caixa((x - .30, 2.85, 3.2), (.12, .10, 1.0), m['latao'], b=.03)
    # letreiro
    L.caixa((x - .42, 1.8, 7.72), (.22, 9.4, 1.35), m['petro'], b=.06); [L.caixa((x - .52, 1.8, 7.72 + s * .66), (.12, 9.5, .09), m['latao'], b=.02) for s in (-1, 1)]; L.objeto('Cafe_terreo', col); texto("MARA'S CAFÉ", 1.05, emissor('letreiro', '#ffdf9e', 1.7), col, Tr(x - .56, 1.8, 7.68) @ Rz(-90), 'georgiab.ttf', .05, larg=8.4)
    # toldo listrado + rede sobre a rua
    T_ = Lote(); f = lambda u, v: (9.1 - 3.9 * v, -5.6 + 13.2 * u, 8.75 - 1.05 * v - .10 * math.sin(math.pi * v) + .03 * math.sin(u * 40) * v); T_.grade(40, 8, f, m['lis'], uvs=.33); T_.grade(40, 8, lambda u, v: (lambda p: (p[0], p[1], p[2] - .03))(f(1 - u, v)), m['lis'], uvs=.33)
    for y in (-5.5, 1.0, 7.5): T_.cil((9.3, y, 6.2), (5.25, y, 7.68), .06, m['cobre'], 8)
    T_.cil((5.2, -5.7, 7.72), (5.2, 7.7, 7.72), .07, m['cobre'], 9); g = lambda u, v: (5.2 - 8.4 * v, -5.6 + 7.4 * u, 7.75 + 1.25 * min(1, v * 1.9) - .30 * math.sin(math.pi * v) - .10 * math.sin(math.pi * u)); rede(T_, g, 18, 20, m['corda'], .020)
    for y in (-5.6, 1.8): T_.cil((-3.2, y, 0), (-3.2, y, 9.4), .11, m['petro'], 10); T_.cabo((-3.2, y, 9.2), (-9.1, y, 3.2), .03, m['ferro'], .3)
    T_.cil((-3.2, -5.6, 8.95), (-3.2, 1.8, 8.95), .06, m['cobre'], 8)
    T_.objeto('Toldo_rede_lona', col, ang=60)
    # mesas, cadeiras, lousa, cardápio
    mm, cc = mesa_malha(), cadeira_malha()
    for i, (tx, ty) in enumerate(((7.75, 8.15),)):
        inst(mm, col, Tr(tx, ty, 0) @ Rz(30 * i)); [inst(cc, col, Tr(tx, ty, 0) @ Rz(a + 25 * i) @ Tr(0, 1.55, 0)) for a in ((20, 200) if i else (185,))]
    B = Lote(); B.caixa((0, 0, 1.75), (1.7, .10, 2.6), m['mad'], rot=(-9, 0, 0), b=.04); B.caixa((0, -.06, 1.80), (1.45, .06, 2.2), m['lousa'], rot=(-9, 0, 0), b=.01); B.caixa((0, .55, 1.6), (.1, .1, 3.2), m['mad'], rot=(14, 0, 0), b=.02); B.caixa((0, .2, .06), (1.6, 1.0, .1), m['ferro'], b=.03); o = B.objeto('Lousa', col); o.location = (6.7, 5.0, 0); o.rotation_euler = (0, 0, rad(-28))
    for k, (t, s) in enumerate((('SOUP', .34), ('UNTIL 5:55', .22))): q = texto(t, s, m['giz'], col, Tr(6.7, 5.0, 0) @ Rz(-28) @ Tr(0, -.12, 2.52 - k * .44) @ Rx(-9), 'segoeprb.ttf', .003, larg=1.25)
    luz('Cafe_v1', (10.5, -3.2, 5.0), 260, .4, grupo=0); luz('Cafe_v2', (10.5, 7.0, 5.0), 260, .4, grupo=0); luz('Cafe_porta', (8.2, 2.0, 6.6), 120, .4, grupo=0)
    # cordão de lâmpadas
    G = Lote()
    for a, b in (((-9.1, -10.0, 5.6), (-9.1, 9.0, 5.6)), ((-9.1, 9.0, 5.6), (-9.1, 28.0, 5.6)), ((-5.6, 24, 6.7), (9.5, 26, 7.6))):
        a, b = V(a), V(b); G.cabo(a, b, .022, m['ferro'], .9, 20); n = 13
        for i in range(1, n): t = i / n; p = a.lerp(b, t) - V((0, 0, .9 * 4 * t * (1 - t))); G.cil(p, p - V((0, 0, .14)), .035, m['ferro'], 6); G.esfera(p - V((0, 0, .22)), .085, m['bulbo'], 8, 6)
    [G.cil((-9.1, y, 3.0), (-9.1, y, 5.7), .06, m['petro'], 7) for y in (-10, 9, 28)]; G.objeto('Cordao_luz', col)


def estacao(col):
    m = mats(); jan = [janela_mod('jan_e', 1.5, 2.3, m['ferro'], m['j2'], 2), janela_mod('jan_f', 1.5, 2.3, m['cobre'], m['j1'], 0), janela_mod('jan_g', 1.5, 2.3, m['cobre'], m['vid'], 2), bpy.data.meshes['jan_d']]
    predio(col, 'Galpao', 13.6, 26, 9.6, 30, 0, 38, m['ond'], 'OS', jan, 4.6, 3.1, seed=8); predio(col, 'Predio_norte', 10.2, 13.6, 25.2, 37, 0, 17, m['tijc'], 'OS', jan, 4.4, 2.8, seed=12); L = Lote()
    # rodapé do galpão com porta de enrolar e listras
    L.caixa((13.45, 17, 1.0), (.3, 14.8, 2.0), m['tij'], b=.05); L.caixa((13.4, 13.2, 3.6), (.2, 4.2, 7.0), m['ondc'], b=.03); L.caixa((13.3, 13.2, 7.3), (.5, 4.8, .6), m['petro'], b=.08); L.caixa((13.35, 9.75, 4.8), (.5, .5, 9.6), m['creme'], b=.06)
    # suporte do pacote
    s = SUPORTE
    for a in (-1, 1): [L.cil((s.x + a * .62, s.y + b * .62, 0), (s.x + a * .62, s.y + b * .62, 3.0), .075, m['petro'], 9) for b in (-1, 1)]
    L.caixa((s.x, s.y, 3.04), (1.55, 1.55, .14), m['aco'], b=.03); L.caixa((s.x, s.y, 1.2), (1.4, 1.4, .10), m['madc'], b=.03); [L.caixa((s.x, s.y + a * .74, 3.20), (1.5, .08, .26), m['petro'], b=.02) for a in (-1, 1)]; L.caixa((s.x + .74, s.y, 3.25), (.08, 1.5, .34), m['petro'], b=.02); L.caixa((s.x, s.y, 1.55), (.9, .8, .6), m['papelao'], b=.03); L.caixa((s.x - .80, s.y, 2.75), (.06, 1.1, .4), m['haz'], b=.01); L.caixa((s.x - .76, s.y, 3.2), (.16, .5, .28), m['ferro'], b=.03)
    # escada fixa
    e = ESCADA
    for a in (-1, 1): L.cil((e.x, e.y + a * .55, 0), (e.x, e.y + a * .55, 8.5), .065, m['petro'], 9); [L.caixa((e.x + .1, e.y + a * .55, z), (.3, .2, .12), m['ferro'], b=.02) for z in (.1, 3.0, 8.2)]
    for i in range(9): L.cil((e.x, e.y - .55, .9 + i * .85), (e.x, e.y + .55, .9 + i * .85), .055, m['aco'], 8)
    # toldo da estação
    T_ = Lote(); y0, y1 = 10.9, 16.7; zt = lambda y: TOLDO_Z + (y - 13.8) * .0524
    for sg in (1, -1): T_.grade(24, 4, lambda u, v: (lambda x, y: (x, y, zt(y) + .05 * sg + .5 * (x - 5) / 8))(4.95 + 8.6 * (u if sg > 0 else 1 - u), y0 + (y1 - y0) * v), m['ondc'], uvs=.5)
    for y in (y0, (y0 + y1) / 2, y1): T_.caixa((9.2, y, zt(y) - .12 + .27), (8.8, .20, .24), m['petro'], rot=(0, -3.3, 0), b=.04)
    T_.caixa((4.95, 13.8, TOLDO_Z - .05), (.24, 5.9, .36), m['petro'], rot=(3, 0, 0), b=.05); T_.caixa((5.0, 13.8, TOLDO_Z + .3), (.12, 5.9, .2), m['haz'], rot=(3, 0, 0), b=.02); T_.caixa((6.6, 16.55, 8.05), (3.0, .16, .8), m['petro'], b=.03)
    for y in (y0, y1): T_.cil((5.2, y, zt(y) + .1), (13.6, y, 14.5), .06, m['aco'], 7); T_.caixa((13.5, y, 14.5), (.3, .6, .6), m['ferro'], b=.05)
    T_.objeto('Toldo_estacao', col, ang=50); P = Lote(); P.caixa((0, 0, 0), (5.2, .22, 1.15), m['petro'], b=.06); [P.caixa((0, -.12, a * .54), (5.2, .06, .08), m['latao'], b=.01) for a in (-1, 1)]; o = P.objeto('Placa_carga', col); o.matrix_world = Tr(4.75, 13.8, TOLDO_Z + 1.1) @ Rz(-90); texto('CARGO LIFT 2', .62, emissor('letreiro', '#ffdf9e', 1.7), col, Tr(4.60, 13.8, TOLDO_Z + 1.08) @ Rz(-90), larg=4.6)
    # poço do elevador, base e molas
    L.caixa((8.6, 19.6, .06), (6.6, 6.4, .14), m['cha'], b=.03); [L.caixa((8.6, 19.6 + a * 3.1, .10), (6.6, .3, .16), m['haz'], b=.02) for a in (-1, 1)]; [L.caixa((8.6 + a * 3.2, 19.6, .10), (.3, 6.4, .16), m['haz'], b=.02) for a in (-1, 1)]
    for x in (-1.7, 1.7): [L.tubo([(8.6 + x + .28 * math.cos(t * 1.2), 19.6 + y + .28 * math.sin(t * 1.2), .15 + t * .032) for t in range(30)], .05, m['aco'], 6) for y in (-1.6, 1.6)]
    # trilhos do elevador: verticais na estação, inclinando com o penhasco
    zs = [0, 4, 8, 12] + list(np.linspace(14, DOCA_Z + 5, 34))
    for x in (-2.9, 2.9):
        L.tubo([ponto_trilho(z, x, 2.4) for z in zs], .17, m['aco'], 9); L.tubo([ponto_trilho(z, x, 3.3) for z in zs], .20, m['petro'], 8)
        for i, z in enumerate(np.arange(1.5, DOCA_Z + 4, 1.9)): L.tubo([ponto_trilho(z, x, 2.4), ponto_trilho(z + .95, x, 3.3), ponto_trilho(z + 1.9, x, 2.4)], .07, m['petro'], 6); L.caixa(ponto_trilho(z, x, 2.75), (.5, .5, .16), m['cobre'], b=.03)
    for i, z in enumerate(np.arange(9.5, DOCA_Z + 4, 3.8)): L.cil(ponto_trilho(z, -2.9, 3.3), ponto_trilho(z, 2.9, 3.3), .13, m['petro'], 8); L.cil(ponto_trilho(z, -2.9, 3.3), ponto_trilho(z + 3.8, 2.9, 3.3), .05, m['ferro'], 6)
    for i, z in enumerate((13, 26, 39, 52)): p = ponto_trilho(z, 0, 3.4); [L.esfera(ponto_trilho(z, x, 3.4), .24, m['bulb2'], 10, 7) for x in (-3.3, 3.3)]
    for z, x2 in ((16, 13.6), (24, 13.6)): L.cil(ponto_trilho(z, 2.9, 3.3), (x2, ponto_trilho(z).y + 3.3, z + 1.5), .12, m['petro'], 8)
    for z in (33, 45): p = ponto_trilho(z, 0, 3.3); [L.cil(p + V((x, 0, 0)), (ELEV.x + x * 1.6, 33.5 if z < 40 else 66, 16 if z < 40 else z - 9), .2, m['petro'], 8) for x in (-2.9, 2.9)]
    # painel de engrenagens atrás da carga
    L.caixa((8.6, 23.15, 7.4), (6.6, .24, 4.6), m['ferro'], b=.05); [L.caixa((8.6, 23.0, 7.4 + a * 2.25), (6.8, .34, .24), m['cobre'], b=.04) for a in (-1, 1)]; [L.caixa((8.6 + a * 3.3, 23.0, 7.4), (.24, .34, 4.6), m['cobre'], b=.04) for a in (-1, 1)]; L.tubo([(11.9, 23, 8), (12.6, 23, 8), (12.6, 23, 14), (13.6, 23, 15)], .16, m['cobre'], 9); [L.cil((x, 22.9, 5.1), (x, 22.9, .2), .10, m['petro'], 8) for x in (5.7, 11.5)]
    # console da alavanca, balança, pilhas, ganchos
    a = ALAVANCA; L.caixa((a.x + .02, a.y, 1.35), (.62, .95, 2.7), m['petro'], b=.08); L.caixa((a.x + .02, a.y, 2.78), (.74, 1.15, .22), m['cobre'], b=.05); L.caixa((a.x - .32, a.y, 1.9), (.04, .7, .9), m['creme'], b=.02); [L.caixa((a.x + s_ * .30, a.y, 3.02), (.10, 1.0, .36), m['latao'], b=.04) for s_ in (-1, 1)]
    cx = caixote_malha('Caixote_pilha', (1.7, 1.5, 1.4)); random.seed(2)
    for p in ((11.7, 11.2, .7), (12.3, 12.9, .7), (11.9, 11.6, 2.1), (12.2, 14.6, .7), (12.4, 24.2, .7), (10.9, 24.4, .7), (11.6, 24.3, 2.1), (8.6, 25.6, .7), (6.9, 26.2, .7)): inst(cx, col, Tr(*p) @ Rz(random.uniform(-12, 12)))
    for p in ((11.95, 11.9), (11.7, 24.3)): L.tubo([(p[0] - 1.1, p[1], .1), (p[0] - 1.0, p[1], 2.9), (p[0] + 1.0, p[1], 2.9), (p[0] + 1.1, p[1], .1)], .05, m['fita'], 6)
    for y in (18.2, 20.6): L.tubo([(13.4, y, 6.6), (12.6, y, 6.9), (12.4, y, 6.4)], .06, m['ferro'], 7); [aro(L, (12.4, y, 6.2 - i * .20), .11, m['aco'], .03, 'x' if i % 2 else 'y', 9) for i in range(14)]
    L.objeto('Estacao', col); texto('UP', .26, m['tinta'], col, Tr(a.x - .345, a.y, 2.16) @ Rz(-90), prof=.004); texto('HOLD', .22, m['tinta'], col, Tr(a.x - .345, a.y, 1.62) @ Rz(-90), prof=.004)
    # passarelas do galpão perto do trajeto da plataforma
    Q = Lote()
    for z, y in ((19.5, 15.5), (30.5, 17.0)):
        Q.caixa((12.3, y + 1, z), (2.6, 14, .22), m['ferro'], b=.03); Q.cil((11.05, y - 6, z + 2.0), (11.05, y + 8, z + 2.0), .06, m['cobre'], 7); [Q.cil((11.05, y - 6 + i * 1.75, z), (11.05, y - 6 + i * 1.75, z + 2.0), .05, m['petro'], 6) for i in range(9)]; [Q.tubo([(13.6, y - 5 + i * 4, z - 2.2), (11.3, y - 5 + i * 4, z - .1)], .09, m['petro'], 6) for i in range(4)]
    Q.tubo([(13.2, 10.2, 8), (13.2, 10.2, 26), (11.6, 10.2, 27), (9.6, 10.0, 27)], .26, m['cobre'], 10); Q.tubo([(13.2, 11.2, 8.8), (13.2, 11.2, 37)], .18, m['latao'], 9); [Q.torno([(.26, -.1), (.36, -.08), (.36, .08), (.26, .1)], m['ferro'], Tr(13.2, 10.2, z), 14, tampa=False) for z in (11, 15, 19, 23)]
    Q.torno([(.15, 0), (1.5, .2), (1.6, .5), (1.6, 4.0), (1.5, 4.3), (.2, 5.0)], m['madc'], Tr(16.5, 12.5, 40), 18); [Q.torno([(1.6, -.06), (1.66, -.05), (1.66, .05), (1.6, .06)], m['ferro'], Tr(16.5, 12.5, 40 + z), 18, tampa=False) for z in (.8, 2.2, 3.6)]; varal(Q, (13.4, 12, 25.5), (9.9, 9.4, 23.5), m, 4, 3); Q.objeto('Galpao_passarelas', col)
    luz('Est_toldo', (7.4, 13.0, 7.9), 520, .5, grupo=0); luz('Est_toldo2', (8.8, 14.6, 7.2), 260, .7, grupo=0); [luz(f'Doca_luz{i}', p, e, 1.0, grupo=1) for i, (p, e) in enumerate((((3.2, 41.5, 66), 2600), ((8.6, 52, 66.5), 2600), ((-8, 52, 58), 5200), ((26, 54, 76), 5200)))]; luz('Est_eng', (8.6, 21.4, 9.6), 220, .4, grupo=1); luz('Rua_apoio', (3.4, 8.0, 7.8), 210, 1.2, grupo=0); luz('Est_fundo', (12.2, 17.0, 5.5), 160, .5, grupo=1); B = Lote()
    for p in ((7.4, 13.0, 8.15), (8.6, 21.6, 9.9), (12.9, 17.0, 5.8)): B.torno([(.05, .32), (.42, .05), (.44, .0)], m['petro'], Tr(*p), 16, tampa=False); B.esfera(V(p) + V((0, 0, .0)), .15, m['bulbo'], 10, 7)
    B.objeto('Est_lampadas', col)


def portico(col):
    m = mats(); jan = [bpy.data.meshes[n] for n in ('jan_a', 'jan_b', 'jan_d', 'jan_f')]; L = Lote(); x0, x1, y0, y1 = -14, 14, 30, 37
    # corpo em três partes, com arco
    L.caixa((-9.7, 33.5, 8.5), (8.6, 7, 17), m['tij'], b=.08); L.caixa((9.8, 33.5, 8.5), (8.8, 7, 17), m['tij'], b=.08); L.caixa((.2, 33.5, 12.7), (11.2, 7, 8.6), m['tij'], b=.08); n = 14
    for i in range(n): a = math.pi * (i + .5) / n; L.caixa((.0 + 5.4 * math.cos(a), 29.92, 5.2 + 3.4 * math.sin(a)), (1.25, .4, .9), m['creme'], rot=(0, -math.degrees(a) + 90 - 90, 0), b=.05)
    for s in (-1, 1): L.caixa((s * 5.45, 29.95, 2.6), (.9, .5, 5.2), m['creme'], b=.06); [L.caixa((s * 5.45, 29.9, z), (1.1, .56, .18), m['cobre'], b=.03) for z in (.4, 5.1)]
    for z in (8.5, 17.0): L.caixa((0, 33.4, z), (28.6, 7.7, .45), m['creme'], b=.1); L.caixa((0, 33.4, z - .36), (28.3, 7.4, .2), m['cobre'], b=.04)
    # torre do relógio
    L.caixa((1, 32.5, 14.6), (7.0, 5.6, 7.4), m['creme'], b=.12); L.caixa((1, 29.75, 14.6), (6.4, .3, 6.6), m['petro'], b=.1); L.caixa((1, 33, 18.0), (6.6, 6, 2), m['tijc'], b=.1); L.torno([(5.2, 0), (4.9, .25), (3.2, 1.5), (1.2, 2.6), (.3, 3.1), (.10, 4.6)], m['cobre'], Tr(1, 33, 19) @ Rz(45), 4); L.esfera((1, 33, 23.7), .22, m['latao'], 10, 7); L.caixa((1, 33, 19), (7.4, 6.8, .4), m['creme'], b=.08)
    for s in (-1, 1): L.torno([(.7, 0), (.7, .3), (.45, .5), (.45, 2.2), (.9, 2.4), (.9, 2.7)], m['petro'], Tr(1 + s * 11.5, 31.2, 17.2), 14); L.esfera((1 + s * 11.5, 31.2, 20.3), .55, m['bulb2'], 12, 8)
    # sirene em corneta, tubos, telhados
    for s in (-1, 1): L.torno([(.12, 0), (.16, .7), (.30, 1.1), (.62, 1.5), (.66, 1.5), (.30, 1.0)], m['latao'], Tr(1 + s * 4.3, 29.9, 16.0) @ Rx(80) @ Ry(s * 18), 18, tampa=False)
    L.tubo([(-6.5, 29.7, 0), (-6.5, 29.7, 9.4), (-4.6, 29.7, 10.2)], .18, m['cobre'], 9); L.tubo([(7.0, 29.7, 0), (7.0, 29.7, 9.2), (6.2, 29.7, 10.2)], .18, m['cobre'], 9); L.tubo([(-12.5, 29.6, 0), (-12.5, 29.6, 16.5)], .22, m['ferro'], 9)
    for s in (-9.7, 9.8): L.torno([(6.2, 0), (6.0, .3), (3.2, 1.8), (3.0, 1.9)], m['telha'], Tr(s, 33.5, 17.2) @ Rz(45) @ Matrix.Diagonal((1, .85, 1, 1)), 4)
    L.objeto('Portico', col); random.seed(6)
    for x in (-12.2, -9.6, -7.2, 7.9, 10.4, 12.7):
        for z in (4.6, 12.6): inst(random.choice(jan), col, Tr(x, 29.97, z))
    for x in (-3.9, 5.9): [inst(jan[1], col, Tr(x, 29.97, z)) for z in (13.0,)]
    # fundo da rua, visto pelo arco
    F = Lote(); F.caixa((0, 44, -.5), (20, 16, 1), m['pav']); [F.caixa((0, 45 + i * .8, i * .42), (11, .9, .84), m['tijc'], b=.03) for i in range(16)]; F.objeto('Fundo_rua', col); predio(col, 'Casa_fundo', -12, 12, 58, 66, 4, 26, m['reb'], 'S', jan, seed=21); predio(col, 'Casa_f1', -14, -6, 40, 52, 0, 18, m['rebv'], 'SL', jan, seed=22); predio(col, 'Casa_f2', 6.5, 15, 40, 52, 0, 15, m['ondc'], 'SO', jan, seed=23)
    luz('Arco', (0, 35, 7.2), 420, .5, grupo=0); luz('Fundo', (0, 47, 11), 700, .6, grupo=0)


# ---------------------------------------------------------------- bairro superior
def casas():
    """12 casas em malha única; pequenas variações vêm da instância"""
    m = mats(); R = []; par = [m['tij'], m['reb'], m['ond'], m['rebv'], m['tijc'], m['ondc']]
    for k in range(12):
        random.seed(100 + k); L = Lote(); w, h, d = random.uniform(5.2, 8.8), random.uniform(7.5, 15), 7.0; mt = par[k % 6]; md = random.choice([m['creme'], m['cobre'], m['petro']]); L.caixa((0, d / 2, h / 2), (w, d, h), mt, b=.1); L.caixa((0, d / 2, h * .48), (w + .3, d + .3, .28), md, b=.06)
        if k % 3 == 0: [L.add([(-w / 2 - .4, -.5, h), (w / 2 + .4, -.5, h), (w / 2 + .4, d / 2, h + 2.6), (-w / 2 - .4, d / 2, h + 2.6), (w / 2 + .4, d + .5, h), (-w / 2 - .4, d + .5, h)], [(0, 1, 2, 3), (3, 2, 4, 5), (1, 0, 5, 4)], [(0, 3, 5), (1, 4, 2)], m['telha'])]
        elif k % 3 == 1: L.caixa((0, d / 2, h + .15), (w + .7, d + .7, .4), md, b=.08); L.torno([(1.0, 0), (1.1, .2), (1.1, 2.4), (.9, 2.8), (.1, 3.2)], m['madc'], Tr(w * .2, d * .5, h + 1.0), 12); [L.cil((w * .2 + a, d * .5 + b, h), (w * .2 + a, d * .5 + b, h + 1.1), .08, m['ferro'], 5) for a in (-.7, .7) for b in (-.7, .7)]
        else: L.grade(14, 1, lambda u, v: (-(w / 2 + .3) * math.cos(math.pi * u), -.4 + (d + .8) * v, h + 1.6 * math.sin(math.pi * u)), m['telha']); L.grade(14, 1, lambda u, v: ((w / 2 + .2) * math.cos(math.pi * u), -.38 + (d + .7) * v, h - .02 + 1.55 * math.sin(math.pi * u)), m['ferro']); L.add([(-(w / 2) * math.cos(math.pi * i / 10), 0, h + 1.5 * math.sin(math.pi * i / 10)) for i in range(11)] + [(0, 0, h)], [], [(11, i + 1, i) for i in range(10)] + [(11, i, i + 1) for i in range(10)], mt)
        nx = max(2, int(w // 2.1)); na = max(2, int(h // 3.5)); loja = k % 2 == 0
        for a in range(na):
            for i in range(nx):
                x = -w / 2 + w * (i + .5) / nx; z = 2.0 + a * 3.5
                if a == 0 and loja: continue
                v = random.choices([m['jl1'], m['jl2'], m['jl3'], m['vid']], (4, 4, 3, 3))[0]; L.caixa((x, -.03, z), (1.1, .12, 1.75), v, b=.01); L.caixa((x, -.06, z - .98), (1.5, .36, .14), md, b=.02); L.caixa((x, -.05, z + .96), (1.4, .22, .14), md, b=.02); [L.caixa((x + s * .62, -.05, z), (.12, .2, 1.9), md, b=.02) for s in (-1, 1)]; L.caixa((x, -.10, z), (.07, .05, 1.75), md, b=.005)
        if loja: L.caixa((0, -.05, 1.7), (w - 1.0, .16, 2.4), m['jl1'], b=.02); [L.caixa((-w / 2 + .5 + (w - 1) * i / 4, -.12, 1.7), (.12, .12, 2.4), m['mad'], b=.02) for i in range(5)]; L.add([(-w / 2 + .3, -.05, 3.6), (w / 2 - .3, -.05, 3.6), (w / 2 - .3, -1.9, 2.95), (-w / 2 + .3, -1.9, 2.95)], [(3, 2, 1, 0), (0, 1, 2, 3)], [], m['lis'] if k % 4 else m['lisc'])
        if k % 3 != 2:      # sacada
            z = 3.5 * (na - 1) + .7; L.caixa((0, -.8, z), (w * .7, 1.7, .2), m['ferro'], b=.04); [L.cil((-w * .35 + w * .7 * i / 8, -1.6, z), (-w * .35 + w * .7 * i / 8, -1.6, z + 1.5), .035, m['petro'], 5) for i in range(9)]; L.caixa((0, -1.6, z + 1.5), (w * .72, .1, .1), m['cobre'], b=.02); [L.esfera((-w * .3 + i * .6, -1.35, z + .35), .32, m['folha'], 7, 5) for i in range(int(w * .6 / .6)) if random.random() < .7]
        L.tubo([(w / 2 - .4, -.25, 0), (w / 2 - .4, -.25, h + 1.5)], .13, m['cobre'], 7); L.esfera((-w / 2 + .5, -.45, 3.1), .15, m['blg'], 8, 6)
        # parte de baixo, visível da rua: escotilha, viga e lanterna
        L.caixa((0, d / 2, -.15), (w + .2, d + .2, .3), m['ferro'], b=.03); L.caixa((w * .1, d * .4, -.34), (1.9, 1.9, .12), m['jl2'], b=.02); [L.caixa((w * .1 + s * 1.05, d * .4, -.38), (.16, 2.3, .22), m['cobre'], b=.03) for s in (-1, 1)]; [L.caixa((w * .1, d * .4 + s * 1.05, -.38), (2.3, .16, .22), m['cobre'], b=.03) for s in (-1, 1)]
        R.append((L.malha(f'Casa{k:02d}', 40), w, h))
    return R


def gente():
    """moradores ao longe: figuras simples com silhueta e cinto"""
    m = mats(); R = []
    for i, (c1, c2, c3, ch) in enumerate((('pano1', 'tinta', '#8d5a3c', 0), ('pano3', 'mad', '#d9a37f', 1), ('pano2', 'petro', '#6d4530', 2), ('fita', 'tinta', '#c98f6c', 1), ('cobre', 'mad', '#5b3a28', 0))):
        L = Lote(); pl = material(f'gente_pele{i}', c3, .7, bump=0)
        for s in (-1, 1): L.caixa((s * .3, 0, 1.0), (.52, .7, 2.0), m[c2], b=.08); L.caixa((s * .3, .1, .2), (.56, 1.0, .4), m['mad'], b=.08); L.caixa((s * 1.0, .28 if i % 2 else .0, 2.95), (.6, .75, 1.7), m[c1], rot=(35 if i % 2 else 5, 0, 0), b=.1)
        L.caixa((0, 0, 2.9), (1.4, .85, 1.9), m[c1], b=.1); L.caixa((0, 0, 2.0), (1.45, .9, .2), m['fita'], b=.04); L.caixa((0, 0, 4.4), (1.1, 1.1, 1.1), pl, b=.2)
        for q in (-1, 1): L.caixa((q * .25, .555, 4.52), (.23, .03, .27), m['creme'], b=.01); L.caixa((q * .25, .575, 4.50), (.12, .02, .17), m['tinta']); L.caixa((q * .25, .57, 4.74), (.27, .03, .06), m['tinta']); L.caixa((q * 1.0, .28 + .62 if i % 2 else .1, 2.28 if i % 2 else 1.98), (.46, .5, .46), pl, b=.08)
        L.caixa((0, .565, 4.16), (.42, .03, .07), m['tinta'])
        if ch == 0: L.caixa((0, .05, 5.0), (1.2, 1.25, .35), m['tinta'], b=.1)
        elif ch == 1: L.torno([(.95, 0), (.62, .06), (.55, .5), (.1, .6)], m[c2], Tr(0, 0, 4.9), 12)
        else: L.esfera((0, -.1, 4.85), .66, m['pano1'], 12, 8, (1, 1, .7))
        R.append(L.malha(f'Gente{i}'))
    return R


def bairro(col):
    m = mats(); cs, gn = casas(), gente(); random.seed(31); L = Lote(); vao = lambda x, z: abs(x - ELEV.x) < 7.6 and z < 66
    for k, (z, y) in enumerate(NIVEIS):
        # deques em trechos, com vigas em leque, guarda-corpo e lanternas embaixo
        x = -62 + 5 * (k % 2)
        while x < 78:
            w = random.uniform(12, 20); xc = x + w / 2; yf = y - random.uniform(1.5, 2.7); fu = y + 9
            L.caixa((xc, (yf + fu) / 2, z - .3), (w - .5, fu - yf, .5), m['madc'], b=.05); L.caixa((xc, yf, z - .35), (w - .3, .4, .8), random.choice([m['petro'], m['cobre'], m['petro']]), b=.06)
            for i in range(int(w // 1.6) + 1): L.cil((x + .4 + i * 1.6, yf + .1, z), (x + .4 + i * 1.6, yf + .1, z + 1.7), .05, m['petro'], 5)
            for h_ in (.85, 1.7): L.cil((x + .3, yf + .1, z + h_), (x + w - .5, yf + .1, z + h_), .05 if h_ < 1 else .08, m['cobre'], 6)
            for i in range(int(w // 7) + 1): X = x + .5 + i * 7; L.tubo([(X, yf + .4, z - .6), (X, yf + 4, z - 4), (X, y + 9, z - 10)], .24, m['petro'], 7)
            for i in range(int(w // 8)): X = x + 4 + i * 8; L.cil((X, yf + .3, z - .6), (X, yf + .3, z - 1.3), .04, m['ferro'], 5); L.esfera((X, yf + .3, z - 1.55), .20, m['blg'], 8, 6)
            # casas em cima, com a fachada junto da passarela
            X = x + .3
            while X < x + w - 3:
                me, cw, ch = random.choice(cs)
                if X + cw > x + w + 1.2: break
                inst(me, col, Tr(X + cw / 2, y + random.uniform(-.3, .9), z), 'casa'); X += cw + random.uniform(.1, .6)
            # casas penduradas embaixo do deque: é a fachada que a rua vê
            X = x + random.uniform(.5, 2)
            while k and X < x + w - 3:
                me, cw, ch = random.choice(cs); q = min(.82, random.uniform(6.5, 10) / ch)
                if X + cw * q > x + w + .5: break
                if random.random() < .72: inst(me, col, Tr(X + cw * q / 2, yf + random.uniform(.5, 2.2), z - .7 - ch * q) @ Matrix.Diagonal((q, q, q, 1)), 'casa_pend'); [L.cil((X + cw * q / 2 + a, yf + 3, z - .4), (X + cw * q / 2 + a, yf + 3, z - 3), .1, m['ferro'], 5) for a in (-2, 2)]
                X += cw * q + random.uniform(.5, 2.2)
            for _ in range(3): 
                if random.random() < .8: inst(random.choice(gn), col, Tr(random.uniform(x + 1, x + w - 1), yf + 1.0, z) @ Rz(180 + random.uniform(-35, 35)), 'gente')
            x += w + random.uniform(-.4, 2.6)
        # escadas entre níveis
        if k < 4:
            z2, y2 = NIVEIS[k + 1]
            for X in (-34 + k * 9, 24 - k * 3, 48): 
                n = 22; dx = 14 * (1 if k % 2 else -1); [L.caixa((X + dx * i / n, y - 3.6 + (y2 - y) * i / n, z + (z2 - z) * i / n), (.95, 1.8, .16), m['ferro'], b=.02) for i in range(n + 1)]; [L.cil((X, y - 4.5 + s * 1.8, z + 1.6), (X + dx, y2 - 4.5 + s * 1.8, z2 + 1.6), .06, m['cobre'], 5) for s in (0, 1)]
    # doca do elevador 2 (nível 60): laterais de grade para ver quem está em cima
    yb = ELEV.y + inclina(DOCA_Z)
    for xa, xb in ((1.4, 5.7), (11.5, 16.0)):
        for i in range(int((xb - xa) / .42) + 1): L.caixa((xa + i * .42, yb + 7.1, DOCA_Z - .08), (.10, 19.6, .16), m['ferro'], b=.01)
        for i in range(8): L.caixa(((xa + xb) / 2, yb - 2.5 + i * 2.3, DOCA_Z - .22), (xb - xa + .3, .18, .28), m['petro'], b=.03)
        s = xa if xa < 5 else xb; L.caixa((s, yb + 5.5, DOCA_Z - .15), (.24, 16.6, .5), m['petro'], b=.04); [L.cil((s, yb - 2.5 + i * 2, DOCA_Z), (s, yb - 2.5 + i * 2, DOCA_Z + 2.0), .06, m['petro'], 6) for i in range(9)]; L.cil((s, yb - 2.6, DOCA_Z + 2.0), (s, yb + 13.6, DOCA_Z + 2.0), .08, m['cobre'], 7); L.cil((xa, yb - 2.6, DOCA_Z + 1.1), (xb - 1.6 if xa < 5 else xb, yb - 2.6, DOCA_Z + 1.1), .07, m['cobre'], 7); [L.cil((xa + i * 1.35, yb - 2.6, DOCA_Z), (xa + i * 1.35, yb - 2.6, DOCA_Z + 1.1), .05, m['petro'], 6) for i in range(3)]
    L.caixa((8.6, yb + 10.5, DOCA_Z - .15), (6.4, 14, .3), m['ferro'], b=.03); [L.tubo([(X, yb - 2, DOCA_Z - .4), (X, yb + 6, DOCA_Z - 5), (X, 74, DOCA_Z - 18)], .34, m['petro'], 8) for X in (1.6, 15.8)]; L.caixa((8.6, yb + 3.2, DOCA_Z + 7.2), (8.8, .5, .6), m['petro'], b=.06); [L.cil((X, yb + 3.2, DOCA_Z), (X, yb + 3.2, DOCA_Z + 7.2), .18, m['petro'], 8) for X in (4.4, 12.8)]; [L.esfera((X, yb + 3.0, DOCA_Z + 6.7), .32, m['blg'], 10, 7) for X in (5.6, 8.6, 11.6)]
    for z0_, xc in ((79, -15), (60, 27), (60, -27)): [L.tubo([(xc + s * 2.2, 47 + .12 * (z - 2) + 2.2, z) for z in np.linspace(2, z0_ + 4, 12)], .16, m['aco'], 6) for s in (-1, 1)]; [L.cil((xc - 2.2, 47 + .12 * (z - 2) + 2.2, z), (xc + 2.2, 47 + .12 * (z - 2) + 2.2, z), .08, m['petro'], 5) for z in np.arange(6, z0_, 5)]
    # passarelas que cruzam o céu e cabos
    for (xa, ya, za), (xb, yb_, zb) in (((-46, 40, 44), (2, 52, 60)), ((26, 40, 72), (62, 50, 62)), ((-18, 48, 80), (24, 50, 80)), ((14, 26, 34), (34, 50, 43))):
        a, b = V((xa, ya, za)), V((xb, yb_, zb)); n = 26; d = b - a; w_ = d.cross(V((0, 0, 1))).normalized() * 1.2; f = lambda t: a.lerp(b, t) - V((0, 0, 3.0 * 4 * t * (1 - t)))
        for i in range(n): L.caixa(f((i + .5) / n), (d.length / n * .9, 2.4, .16), m['mad'], rot=Quaternion((0, 0, 1), math.atan2(d.y, d.x)), b=.02)
        for s in (-1, 1): L.tubo([f(i / 16) + w_ * s + V((0, 0, 1.9)) for i in range(17)], .06, m['corda'], 5); [L.cil(f(i / 13) + w_ * s, f(i / 13) + w_ * s + V((0, 0, 1.9)), .035, m['ferro'], 4) for i in range(14)]
        for i in range(1, 5): L.esfera(f(i / 5) + V((0, 0, -.4)), .16, m['blg'], 7, 5)
        inst(random.choice(gn), col, Tr(f(.35)) @ Rz(150)); inst(random.choice(gn), col, Tr(f(.62)) @ Rz(200))
    random.seed(17)
    for i in range(20): a = V((random.uniform(-50, 55), random.uniform(48, 60), random.uniform(48, 120))); b = a + V((random.uniform(-30, 30), random.uniform(-10, 4), random.uniform(-14, 14))); L.cabo(a, b, .05, m['ferro'], random.uniform(1.5, 4), 10, 4)
    for i in range(7): a = V((-40 + i * 14, NIVEIS[i % 4 + 1][1] - 4.5, NIVEIS[i % 4 + 1][0] + 4)); varal(L, a, a + V((9, 1, 1)), m, 40 + i, 6)
    for x, z0_, z1_ in ((-9, 20, 70), (-7.8, 20, 58), (21, 20, 96), (36, 30, 118), (-30, 30, 98)): L.tubo([(x, 56.5 + .3 * (z_ - 42), z_) for z_ in (z0_, (z0_ + z1_) / 2, z1_)], .40, m['cobre'], 9)
    L.objeto('Bairro_estrutura', col)
    # penhasco
    R_ = Lote()
    def f(u, v):
        x, z = -170 + 360 * u, -70 + 250 * v; n1 = noise.fractal(V((x * .018, z * .024, 3)), 1, 2, 6); n2 = noise.noise(V((x * .07, z * .02, 9))); return (x, 77 + .29 * (z - 42) - 6 * n1 - 4 * n2 - .0008 * (x - 5) ** 2, z)
    R_.grade(150, 110, f, m['rocha']); R_.objeto('Penhasco', col, ang=60)


def pontes_altas(col):
    """pontes habitadas penduradas em arcos sobre a rua: enchem o alto do quadro quando a filmadora abre para 0.5x"""
    m = mats(); cs, gn = casas(), gente(); random.seed(64); L = Lote()
    for k, (y, z, xa, xb, ap) in enumerate(((52, 97, -46, 62, 30), (33, 92, -40, 54, 27), (13, 101, -44, 50, 26))):
        cx, w = (xa + xb) / 2, xb - xa; lar = 8.5; arco = lambda u, dy, e=0: V((xa + w * u, y + dy, z - 34 + (34 + ap + e) * math.sin(math.pi * u) ** .62))
        for dy in (-lar / 2 - .6, lar / 2 + .6):
            L.tubo([arco(i / 36, dy) for i in range(37)], .62, m['petro'], 9); L.tubo([arco(i / 36, dy, 3.6) for i in range(2, 35)], .34, m['cobre'], 7)
            for i in range(3, 34): L.cil(arco(i / 36, dy), arco((i + (1 if i % 2 else -1) * .5) / 36, dy, 3.6), .15, m['petro'], 5)
            for i in range(5, 32, 2): p = arco(i / 36, dy); L.cil(p, V((p.x, y + dy * .9, z)), .10, m['ferro'], 5)
        for i in range(3, 34, 3): L.cil(arco(i / 36, -lar / 2 - .6), arco(i / 36, lar / 2 + .6), .22, m['petro'], 6)
        x = xa + 9
        while x < xb - 9:
            t = random.uniform(11, 17); t = min(t, xb - 7 - x); xc = x + t / 2; L.caixa((xc, y, z - .3), (t - .4, lar, .5), m['madc'], b=.05); [L.caixa((xc, y + s * lar / 2, z - .4), (t - .3, .45, .95), random.choice([m['petro'], m['cobre']]), b=.06) for s in (-1, 1)]
            for i in range(int(t // 2.6) + 1): L.caixa((x + .5 + i * 2.6, y, z - .75), (.28, lar - .2, .5), m['petro'], b=.03)
            for s in (-1, 1):
                for h_ in (.85, 1.7): L.cil((x + .3, y + s * (lar / 2 - .2), z + h_), (x + t - .5, y + s * (lar / 2 - .2), z + h_), .07, m['cobre'], 6)
                for i in range(int(t // 5) + 1): X = x + 1.5 + i * 5; L.cil((X, y + s * lar / 2, z - .6), (X, y + s * lar / 2, z - 1.6), .05, m['ferro'], 5); L.esfera((X, y + s * lar / 2, z - 1.9), .34, m['blg'], 9, 6)
            X = x + .4
            while X < x + t - 4:
                me, cw, ch = random.choice(cs); q = min(1.0, random.uniform(8, 12) / ch)
                if X + cw * q > x + t + 1: break
                inst(me, col, Tr(X + cw * q / 2, y - 2.4, z) @ Matrix.Diagonal((q, q, q, 1)), 'casa')
                if random.random() < .62: g = q * .92; inst(me, col, Tr(X + cw * q / 2, y - random.uniform(3.0, 4.1), z - .8 - ch * g) @ Matrix.Diagonal((g, g, g, 1)), 'casa_pend'); [L.cil((X + cw * q / 2 + a, y, z - .4), (X + cw * q / 2 + a, y, z - 3), .12, m['ferro'], 5) for a in (-2, 2)]
                X += cw * q + random.uniform(.6, 3.0)
            for _ in range(2): inst(random.choice(gn), col, Tr(random.uniform(x + 1, x + t - 1), y - lar / 2 + .8, z) @ Rz(180 + random.uniform(-40, 40)), 'gente')
            x += t + random.uniform(-.3, 1.2)
        # cestos e cargas subindo pelos cabos da ponte
        for i in range(3): X = xa + w * (.24 + .26 * i) + random.uniform(-2, 2); L.cil((X, y - lar / 2 - 1.2, z - 40), (X, y - lar / 2 - 1.2, z), .07, m['ferro'], 4); zc = z - random.uniform(9, 26); L.torno([(.9, -.8), (1.15, .6), (1.2, .7)], m['madc'], Tr(X, y - lar / 2 - 1.2, zc), 12); L.esfera((X, y - lar / 2 - 1.2, zc + .6), .9, m['fita'], 9, 6, (1, 1, .6)); L.esfera((X, y - lar / 2 - 1.2, zc - 1.2), .22, m['blg'], 7, 5)
    L.objeto('Pontes_altas', col)


def horizonte(col):
    m = mats(); L = Lote(); random.seed(77)
    for k, (d, h, b, s) in enumerate(((190, 34, -70, .012), (330, 78, -80, .007), (560, 130, -90, .004))):
        def f(u, v):
            a = rad(62 + 150 * u); r = d * (1 + .5 * v); t = noise.fractal(V((math.cos(a) * d * s * 3, math.sin(a) * d * s * 3, k * 7)), 1, 2.1, 7) * .5 + .5; return (r * math.cos(a), r * math.sin(a), b + (h * t * 1.5) * math.sin(math.pi * min(1, v * 1.15 + .02)) ** .8)
        L.grade(170, 12, f, m['rocha']); L.grade(170, 12, lambda u, v: f(1 - u, v), m['rocha'])
    L.objeto('Serras', col, ang=70); cs = [me for me in bpy.data.meshes if me.name.startswith('Casa0') or me.name.startswith('Casa1')]
    for i in range(110):
        q = random.random(); x = -16 - 95 * q ** 1.3; y = random.uniform(-70, 75); z = -14 - .34 * (-x - 16) + random.uniform(-3, 1); inst(random.choice(cs), col, Tr(x, y, z - 5) @ Rz(random.choice((90, 60, 110, 180))) @ Matrix.Scale(random.uniform(.8, 1.15), 4), 'casa_vale')
    G = Lote(); G.grade(30, 40, lambda u, v: (-9.4 - 170 * u, -140 + 280 * v, -16 - 58 * u + 3 * noise.noise(V((u * 9, v * 14, 1)))), m['rocha']); G.objeto('Encosta', col, ang=60); C = Lote()
    for x, y, h in ((-34, 34, 26), (-52, 6, 30), (-70, 48, 34)): C.torno([(1.9, 0), (1.3, h), (1.5, h + .4), (1.5, h + 1)], m['tij'], Tr(x, y, -24 - .3 * (-x - 16)), 14); C.torno([(1.42, -.5), (1.5, 0), (1.42, .5)], m['creme'], Tr(x, y, -24 - .3 * (-x - 16) + h * .8), 14, tampa=False)
    C.objeto('Chamines', col)


def construir():
    ce = colecao('CENARIO'); mats(); rua(colecao('RUA', ce)); cafe(colecao('CAFETERIA', ce)); estacao(colecao('ESTACAO', ce)); portico(colecao('PORTICO', ce)); bairro(colecao('BAIRRO_ALTO', ce)); pontes_altas(colecao('PONTES_ALTAS', ce)); horizonte(colecao('HORIZONTE', ce)); m = mats(); jan = [bpy.data.meshes[n] for n in ('jan_a', 'jan_b', 'jan_c', 'jan_d')]
    c = colecao('RUA_SUL', ce); predio(c, 'Sul1', 9.5, 21, -20, -6, 0, 24, m['reb'], 'ON', jan, seed=41); predio(c, 'Sul2', 9.8, 21, -40, -20, 0, 30, m['tijc'], 'O', jan, seed=42); predio(c, 'Sul_fundo', -9, 9.5, -52, -40, 0, 22, m['tij'], 'N', jan, seed=43); ceu_e_sol()


def animar_luzes(P, curva):
    """acende a cidade durante o filme; faróis âmbar piscam nos avisos"""
    t = T; g1 = np.clip(.15 + .85 * sv((t - 15.8) / .3) * (1 - .8 * janela(16.15, 16.25, .02, .05)), 0, 1); g2 = .45 + .55 * sv((t - 40) / 5)
    for o, e, g in LUZ:
        if g == 1: curva(o.data, 'energy', 0, e * g1)
    for n, v in (('bulbo_b', 13 * g1), ('bulbo_longe', 6 * g2)):
        nt = bpy.data.materials[n].node_tree; e = [x for x in nt.nodes if x.type == 'EMISSION'][0]; curva(nt, f'nodes["{e.name}"].inputs[1].default_value', 0, v)
    for i, p in enumerate(((-4.6, 28.6, 12.4), (6.6, 28.6, 12.4), (4.6, 16.0, 9.2))):
        o = luz(f'Farol_luz{i}', p, 1, .2, '#ff8c1a', 9); curva(o.data, 'energy', 0, P['ligado'] * (900 if i < 2 else 420) * np.clip(np.sin(2 * np.pi * 1.25 * t + i), 0, 1) ** 2)
