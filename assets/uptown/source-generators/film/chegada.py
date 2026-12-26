# chegada.py: o que a Fita 01 acrescenta à cidade: portal, duas lojas, mesa em pé, balcão da Mara, redes, relógio de rua, trilho de cestos, lonas que reagem.
from cenario import *
from adereco import aba_letreiro, elo_malha, caneca_malha
from personagens import chave


def portal(col):
    """portal de cobre e tijolo; o nome aparece dos dois lados"""
    m = mats(); L = Lote(); y = PORTAL_Y; xa, xb = -2.4, 8.0
    for x in (xa, xb):
        L.caixa((x, y, .8), (2.1, 2.1, 1.6), m['tijc'], b=.08); L.caixa((x, y, 1.7), (2.3, 2.3, .22), m['creme'], b=.05); L.caixa((x, y, 5.0), (1.5, 1.5, 6.6), m['tij'], b=.07); L.caixa((x, y, 8.4), (1.9, 1.9, .3), m['creme'], b=.06)
        for z in (3.0, 6.4): L.caixa((x, y, z), (1.66, 1.66, .24), m['cobre'], b=.04)
        L.tubo([(x + .95, y + .4, 0), (x + .95, y + .4, 8.0), (x + .5, y + .4, 9.4)], .13, m['cobre'], 8)
        for s in (-1, 1): L.cil((x, y + s * .78, 4.4), (x, y + s * 1.25, 4.6), .05, m['ferro'], 6); L.torno([(.05, .40), (.26, .22), (.28, .16)], m['petro'], Tr(x, y + s * 1.3, 4.35), 10); L.esfera((x, y + s * 1.3, 4.38), .17, m['bulbo'], 10, 7); L.torno([(.24, -.26), (.26, .16)], material('vidro_lamp', '#ffe0a8', .1, alfa=.22, var=0, bump=0, sujeira=.1), Tr(x, y + s * 1.3, 4.35), 10, tampa=False)
    cx = (xa + xb) / 2; W = xb - xa; arco = lambda u, r=0: (xa + W * u, y, 9.0 + r + 2.3 * math.sin(math.pi * u))
    for s in (-1, 1):
        L.tubo([(p := arco(i / 24), (p[0], y + s * .5, p[2]))[1] for i in range(25)], .17, m['cobre'], 9); L.tubo([(p := arco(i / 24, 1.0), (p[0], y + s * .5, p[2]))[1] for i in range(25)], .12, m['petro'], 8)
        for i in range(24): a = arco(i / 24, 0 if i % 2 else 1.0); b = arco((i + 1) / 24, 1.0 if i % 2 else 0); L.cil((a[0], y + s * .5, a[2]), (b[0], y + s * .5, b[2]), .055, m['petro'], 5)
    for i in range(1, 24, 3): p = arco(i / 24); L.cil((p[0], y - .5, p[2]), (p[0], y + .5, p[2]), .07, m['ferro'], 6)
    # letreiro: placa pendurada por correntes, com lâmpadas
    L.caixa((cx, y, 8.35), (7.7, .34, 1.9), m['petro'], b=.10); [L.caixa((cx, y + s * .20, 8.35 + a * .84), (7.5, .06, .09), m['latao'], b=.02) for s in (-1, 1) for a in (-1, 1)]
    for i in range(15): [L.esfera((cx - 3.6 + i * .514, y + s * .24, 8.35 + a * .84), .075, m['bulbo'], 8, 5) for s in (-1, 1) for a in (-1, 1)]
    for x in (-3.0, 3.0): [aro(L, (cx + x, y, 9.42 + i * .17), .10, m['aco'], .028, 'x' if i % 2 else 'y', 9) for i in range(9)]
    # engrenagens decorativas no alto do arco e correntes de segurança soltas
    for x, r in ((cx - 1.0, .62), (cx + .1, .85), (cx + 1.25, .55)):
        L.torno([(r * .72, -.14), (r, -.14), (r, .14), (r * .72, .14), (r * .72, -.14)], m['latao'], Tr(x, y, 12.2 + (r - .6) * .4) @ Rx(90), 26, tampa=False); [L.caixa((x + r * 1.04 * math.cos(k), y, 12.2 + (r - .6) * .4 + r * 1.04 * math.sin(k)), (.14, .24, .14), m['latao'], rot=(0, -math.degrees(k), 0), b=.02) for k in np.linspace(0, 2 * math.pi, 14)[:-1]]
        for q in (0, 60, 120): L.caixa((x, y, 12.2 + (r - .6) * .4), (r * 1.5, .10, .10), m['latao'], rot=(0, q, 0), b=.02)
    for s in (-1, 1): [aro(L, (cx + s * 4.1, y, 8.9 - i * .19), .11, m['aco'], .03, 'x' if i % 2 else 'y', 9) for i in range(16)]
    L.objeto('Portal', col); lt = emissor('letreiro', '#ffdf9e', 1.7)
    for g, s in ((0, -1), (180, 1)): texto('UPTOWN', 1.72, lt, col, Tr(cx, y + s * .20, 8.33) @ Rz(g), 'georgiab.ttf', .05, larg=6.9, nome=f'txt_portal{g}')
    luz('Chegada_rebate', (3.4, -13.2, 6.4), 430, 1.0, '#ffcf96')      # luz da rua no rosto de quem chega de costas para o sol
    luz('Portal_l', (cx, y + 1.6, 7.2), 240, .5); luz('Portal_s', (cx, y - 4, 6.0), 380, .6)
    # do lado de fora: patamar, escada que desce, muretas e dois postes
    F = Lote(); [F.caixa((cx, y - 3.2 - i * .9, -.2 - i * .42), (9.4, .95, .5), m['tijc'], b=.03) for i in range(12)]; [F.caixa((cx + s * 5.0, y - 7, .2), (.6, 12, 2.2), m['tijc'], b=.05) for s in (-1, 1)]; F.objeto('Portal_escada', col)


def fachada(col, nome, y0, y1, pele, mold, titulo, lona, seed):
    """frente de loja na parede leste (x 9,5): base, vitrine iluminada, letreiro, toldo, placa pendurada vista por quem chega"""
    m = mats(); L = Lote(); x = FACHADA; cy, w = (y0 + y1) / 2, y1 - y0; L.caixa((x - .16, cy, .7), (.42, w, 1.4), pele, b=.05); L.caixa((x - .12, cy, 7.15), (.36, w, 1.9), pele, b=.05)
    for y in (y0 + .3, y1 - .3): L.caixa((x - .2, y, 4.0), (.5, .6, 8.0), mold, b=.05); L.caixa((x - .26, y, 1.5), (.62, .76, .24), m['cobre'], b=.04)
    L.caixa((x - .3, cy, 8.2), (.8, w + .3, .34), m['creme'], b=.08); L.caixa((x - .36, cy, 7.25), (.20, w - .9, 1.15), m['petro'], b=.05); [L.caixa((x - .47, cy, 7.25 + s * .56), (.08, w - .8, .08), m['latao'], b=.02) for s in (-1, 1)]
    vw = w - 1.2; L.caixa((x + .55, cy, 3.8), (.1, vw, 4.9), m['j1'], b=.01); L.caixa((x - .02, cy, 3.85), (.05, vw, 4.7), material('vidro_vitrine', '#dfeeee', .04, alfa=.16, var=0, sujeira=0, bump=0, spec=.8), b=.005)
    for z in (1.45, 6.2): L.caixa((x - .16, cy, z), (.36, vw + .3, .24), m['mad'], b=.04)
    for i in range(5): L.caixa((x - .12, y0 + .6 + vw * i / 4, 3.85), (.16, .12, 4.7), m['mad'], b=.02)
    f = lambda u, v: (x - .2 - 2.3 * v, y0 + .1 + (w - .2) * u, 6.75 - .75 * v - .08 * math.sin(math.pi * v)); L.grade(26, 6, f, lona, uvs=.33); L.grade(26, 6, lambda u, v: (lambda p: (p[0], p[1], p[2] - .03))(f(1 - u, v)), lona, uvs=.33)
    L.cil((x - 2.5, y0 + .1, 5.98), (x - 2.5, y1 - .1, 5.98), .05, m['cobre'], 7); [L.cil((x - .1, y, 4.9), (x - 2.45, y, 5.96), .04, m['cobre'], 6) for y in (y0 + .2, y1 - .2)]
    L.objeto(nome, col); texto(titulo, .82, emissor('letreiro', '#ffdf9e', 1.7), col, Tr(x - .49, cy, 7.22) @ Rz(-90), 'georgiab.ttf', .04, larg=w - 1.4)
    luz(nome + '_luz', (x - 1.0, cy, 5.4), 150, .4)


def lojas(col):
    m = mats(); fachada(col, 'Knots_frente', -19.6, -12.9, m['ond'], m['creme'], 'KNOTS & HOOKS', m['ondc'], 1); fachada(col, 'Pip_frente', -12.6, -6.2, m['reb'], m['petro'], "PIP'S PRODUCE", m['lisc'], 2); x = FACHADA; L = Lote(); random.seed(15)
    # vitrine da loja de cordas: rolos, arneses e mosquetões grandes pendurados
    cores = [m['corda'], m['fita'], m['pano3'], m['pano1'], m['corda']]
    for i in range(6):
        y = -18.6 + i * .98
        for k in range(3): aro(L, (x + .25, y, 5.0), .34 - k * .06, cores[i % 5], .07, 'x', 16)
        L.cil((x + .1, y, 5.4), (x + .4, y, 5.4), .04, m['latao'], 6)
        for z in (3.9, 3.1): P = [(.07, -.18), (.12, .1), (.0, .24), (-.12, .1), (-.07, -.18)]; L.tubo([(x + .12, y + .22 * (1 if z > 3.5 else -1) + a * 1.35, z + b * 1.35) for a, b in P], .042, m['aco'] if (i + int(z)) % 2 else m['latao'], 7, True); L.cil((x + .02, y + .22 * (1 if z > 3.5 else -1), z + .30), (x + .4, y + .22 * (1 if z > 3.5 else -1), z + .30), .03, m['ferro'], 5)
        L.torno([(.30, 0), (.34, .06), (.34, .5), (.30, .56)], cores[(i + 2) % 5], Tr(x + .15, y, 1.62), 14)
    # placas penduradas, de frente para quem chega
    for (y, t, k) in ((-19.2, 'KNOTS & HOOKS', 'ondc'), (-12.75, "PIP'S PRODUCE", 'petro')): aba_letreiro(L, col, (x - 1.75, y, 7.55), t, m[k], m)
    # bancada da quitanda: três degraus de caixas com frutas, argolas na ponta para a corrente
    cx = caixote_malha('Caixa_fruta', (1.02, 1.05, .52), False); B = BANCA
    for k, (dx, z) in enumerate(((-.95, 1.25), (0, 1.78), (.85, 2.30))):
        L.caixa((B.x + dx, B.y, z - .32), (1.05, 4.1, .10), m['madc'], b=.03); [L.caixa((B.x + dx, B.y + s * 1.95, (z - .32) / 2), (.9, .12, z - .32), m['petro'], b=.03) for s in (-1, 0, 1)]
        for i in range(4):
            y = B.y - 1.55 + i * 1.03; inst(cx, col, Tr(B.x + dx, y, z)); fr = [('laranja', '#e6841f'), ('maca', '#a92a1d'), ('limao', '#d9c13a'), ('verde_f', '#6d8f35')][(i + k) % 4]; mt = material('fruta_' + fr[0], fr[1], .45, var=.12, sujeira=.05, bump=.01)
            for a in range(3):
                for b in range(3): L.esfera((B.x + dx - .30 + a * .30, y - .30 + b * .30, z + .22 + random.uniform(-.02, .05)), .165, mt, 9, 6)
    for y in (B.y - 2.25, B.y + 2.25): L.cil((B.x - 1.5, y, 0), (B.x - 1.5, y, 2.1), .07, m['petro'], 8); aro(L, (B.x - 1.5, y, 2.25), .14, m['aco'], .035, 'x')
    L.objeto('Lojas_detalhe', col)


def mesa_alta(col):
    """mesa em pé: tampo de madeira gasta, aro de cobre, argolas de aço numeradas"""
    m = mats(); L = Lote(); x, y, _ = MESA; z = TAMPO; L.torno([(.05, -.14), (1.02, -.14), (1.06, -.08), (1.05, -.01), (1.0, 0), (.05, 0)], m['madc'], Tr(x, y, z), 40); L.torno([(1.04, -.13), (1.10, -.11), (1.10, -.02), (1.04, .0)], m['cobre'], Tr(x, y, z), 40, tampa=False)
    L.torno([(.62, 0), (.62, .08), (.18, .2), (.11, .5), (.11, z - .35), (.36, z - .13)], m['petro'], Tr(x, y, 0), 18); aro(L, (x, y, .62), .62, m['cobre'], .045, 'z', 24); [L.cil((x, y, .62), (x + .62 * math.cos(a), y + .62 * math.sin(a), .62), .03, m['ferro'], 6) for a in (0, math.pi / 2, math.pi, 4.71)]
    for px, py, g in ((ANEL.x, ANEL.y, 0), (7.55, -14.05, 60), (6.2, -14.3, 100), (6.85, -13.75, 20)): argola(L, (px, py, z), m, g)
    L.objeto('Mesa_alta', col)


def argola(L, p, m, giro=0, r=.17):
    """chapinha aparafusada com argola de aço em pé"""
    q = Tr(*p) @ Rz(giro); G = L.M; L.M = G @ q; L.caixa((0, 0, .018), (.50, .26, .04), m['latao'], b=.012); [L.cil((s * .18, 0, .03), (s * .18, 0, .058), .042, m['aco'], 8) for s in (-1, 1)]
    L.tubo([(r * math.cos(t), 0, .05 + r * .92 + r * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 21)[:-1]], .036, m['aco'], 8, True); L.M = G


def balcao(col):
    """balcão de rua da Mara, encostado no corrimão: é aqui que ele chega e é aqui que ela trabalha"""
    m = mats(); L = Lote(); x0, x1, y0, y1, z = BALCAO; cx, cy, w, d = (x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0
    L.caixa((cx, cy, z - .07), (w + .16, d + .14, .14), m['madc'], b=.04); L.caixa((cx, y0 - .08, z - .07), (w + .2, .06, .17), m['cobre'], b=.02); L.caixa((x0 - .09, cy, z - .07), (.06, d + .2, .17), m['cobre'], b=.02)
    L.caixa((cx, cy + .05, (z - .14) / 2 + .1), (w - .1, d - .22, z - .34), m['petro'], b=.05); L.caixa((cx, cy, .12), (w, d, .24), m['ferro'], b=.03)
    for i in range(int(w / .38)): L.caixa((x0 + .2 + i * .38, y0 + .03, 1.35), (.10, .07, 2.0), m['cobre'], b=.02)
    L.cil((x0, y0 - .32, .55), (x1, y0 - .32, .55), .06, m['cobre'], 9); [L.tubo([(x, y0 + .05, .55), (x, y0 - .32, .55)], .045, m['cobre'], 7) for x in (x0 + .3, cx, x1 - .3)]
    for x in (6.35, 6.95, 8.45): argola(L, (x, y0 + .22, z), m, 0, .13)
    # máquina de café de cobre, moedor, xícaras presas por barra
    q = V((7.75, cy + .05, z)); L.caixa(q + V((0, 0, .10)), (1.25, .74, .20), m['ferro'], b=.04); L.caixa(q + V((0, .08, .72)), (1.15, .56, .62), m['cobre'], b=.12); L.torno([(.42, 0), (.44, .08), (.36, .34), (.16, .50), (.05, .56), (.05, .68)], m['cobre'], Tr(q + V((0, .08, 1.0))), 22); L.esfera(q + V((0, .08, 1.72)), .09, m['latao'], 10, 7)
    for s in (-1, 1): L.cil(q + V((s * .32, -.20, .78)), q + V((s * .32, -.36, .78)), .11, m['aco'], 14); L.cil(q + V((s * .32, -.36, .70)), q + V((s * .32, -.62, .66)), .045, m['mad'], 8); L.torno([(.09, 0), (.10, .1)], m['aco'], Tr(q + V((s * .32, -.34, .55))), 12)
    L.torno([(.001, 0), (.13, 0), (.14, .03)], m['creme'], Tr(q + V((0, -.22, .92))) @ Rx(90), 18); L.caixa(q + V((0, -.26, .95)), (.02, .02, .10), m['verm'], b=.004); L.tubo([q + V((.62, 0, .9)), q + V((.80, -.1, .85)), q + V((.82, -.14, .35))], .03, m['aco'], 7); L.tubo([q + V((-.1, .3, 1.1)), q + V((-.1, .5, 1.6)), q + V((.3, 1.2, 3.0)), q + V((1.7, 1.4, 3.4))], .09, m['cobre'], 8)
    # barra das canecas, pendurada no toldo
    L.cil((x0 + .1, cy, 6.32), (x1, cy, 6.32), .055, m['cobre'], 9); [L.cil((x, cy, 6.32), (x, cy, zt), .035, m['ferro'], 6) for x, zt in ((x0 + .25, 7.8), (x1 - .2, 8.6))]
    # cintos de visitante pendurados na ponta, com a plaquinha
    L.caixa((x0 + .62, y0 - .06, 2.30), (1.05, .06, .34), m['creme'], b=.02)
    for i in range(2): px = x0 + .36 + i * .52; L.cil((px, y0 + .02, 2.02), (px, y0 - .20, 2.04), .035, m['latao'], 7); L.tubo([(px + .17 * math.sin(t), y0 - .15, 1.62 + .42 * math.cos(t)) for t in np.linspace(0, 2 * math.pi, 19)[:-1]], .055, m['fita'], 6, True); L.caixa((px, y0 - .16, 1.22), (.20, .07, .15), m['cobre'], b=.02)
    L.objeto('Balcao', col); texto('VISITORS', .21, m['tinta'], col, Tr(x0 + .62, y0 - .095, 2.30), 'ariblk.ttf', .003, larg=.92); texto('COFFEE', .52, emissor('letreiro', '#ffdf9e', 1.7), col, Tr(7.35, y0 - .02, 1.55), 'georgiab.ttf', .03, larg=1.9)
    luz('Balcao_luz', (6.9, .2, 6.9), 130, .35)


def redes_chegada(col):
    """rede de corda sobre a chegada, lona cobre-listrada e postes: a cidade vive com o teto protegido"""
    m = mats(); L = Lote(); g = lambda u, v: (9.2 - 12.4 * v, -19.4 + 7.0 * u, 9.0 + .9 * math.sin(math.pi * min(1, v * 1.1)) - .45 * math.sin(math.pi * u) * math.sin(math.pi * v)); rede(L, g, 16, 26, m['corda'], .022)
    for y in (-19.4, -12.4): L.cil((-3.2, y, 0), (-3.2, y, 9.9), .11, m['petro'], 10); L.torno([(.30, 0), (.30, .1), (.14, .25)], m['ferro'], Tr(-3.2, y, 0), 12); L.cabo((-3.2, y, 9.7), (-9.1, y, 3.2), .03, m['ferro'], .3); aro(L, (-3.2, y - .16, 2.8), .15, m['aco'], .035, 'x')
    lo = lambda u, v: (-7.4 + 16.6 * u, -12.2 + 5.4 * v, 10.6 + .3 * v - .55 * math.sin(math.pi * u) - .18 * math.sin(math.pi * v)); L.grade(40, 9, lo, m['lis'], uvs=.34); L.grade(40, 9, lambda u, v: (lambda p: (p[0], p[1], p[2] - .03))(lo(1 - u, v)), m['lis'], uvs=.34)
    for u, v in ((0, 0), (0, 1), (1, 0), (1, 1)): p = V(lo(u, v)); L.cabo(p, (-9.1 if u == 0 else 9.6, p.y, p.z + (-1 if u == 0 else 1.0)), .035, m['corda'], .1)
    # cordões de lâmpadas atravessando a rua
    for a, b in (((-3.2, -19.4, 8.6), (9.0, -22, 8.4)), ((-3.2, -12.4, 8.4), (8.6, -12.6, 8.2))):
        a, b = V(a), V(b); L.cabo(a, b, .022, m['ferro'], .9, 20)
        for i in range(1, 11): t = i / 11; p = a.lerp(b, t) - V((0, 0, .9 * 4 * t * (1 - t))); L.cil(p, p - V((0, 0, .14)), .035, m['ferro'], 6); L.esfera(p - V((0, 0, .22)), .085, m['bulbo'], 8, 6)
    L.objeto('Redes_chegada', col, ang=60); poste(col, (-5.2, -16.0, 0), 'Poste4', 0); inst(bpy.data.meshes['Banco'], col, Tr(-6.7, -20, 0) @ Rz(92)); inst(bpy.data.meshes['Jardim'], col, Tr(-7.0, -23.5, 0) @ Rz(90)); inst(bpy.data.meshes['Lixeira'], col, Tr(8.6, -20.6, 0) @ Rz(-90))
    # corrimão até o portal e argolas no chão da chegada
    C = Lote(); C.cil((TRILHO_X, -23.2, TRILHO_Z), (TRILHO_X, -16, TRILHO_Z), .10, m['cobre'], 12); C.cil((TRILHO_X, -23.2, 1.45), (TRILHO_X, -16, 1.45), .05, m['cobre'], 8); C.esfera((TRILHO_X, -23.2, TRILHO_Z), .15, m['latao'], 10, 7)
    for y in (-22, -18): C.cil((TRILHO_X, y, 0), (TRILHO_X, y, 2.86), .085, m['petro'], 10); C.torno([(.24, 0), (.24, .08), (.12, .18)], m['ferro'], Tr(TRILHO_X, y, .04), 12); C.torno([(.09, -.10), (.15, -.08), (.15, .08), (.09, .10)], m['latao'], Tr(TRILHO_X, y, 2.72), 12); C.caixa((TRILHO_X, y, 1.7), (.18, .18, .5), m['haz'], b=.02)
    for y in (-22, -17, -12): C.caixa((1.2, y, .03), (.5, .5, .07), m['cobre'], b=.03); aro(C, (1.2, y, .16), .15, m['aco'], .035)
    C.objeto('Corrimao_chegada', col)


def relogio_rua(col):
    """relógio público de poste, de frente para quem chega"""
    m = mats(); L = Lote(); p = REL_RUA; b = material('esmalte', '#f3e6c4', .35, var=.05, sujeira=.18, bump=.004, emis=.35)
    L.torno([(.46, 0), (.46, .14), (.30, .26), (.24, .9), (.15, 1.0), (.12, 1.5), (.11, p.z - 1.2), (.2, p.z - 1.05)], m['petro'], Tr(p.x, p.y, 0), 14); [L.torno([(.12, -.08), (.20, -.06), (.20, .06), (.12, .08)], m['cobre'], Tr(p.x, p.y, z), 12, tampa=False) for z in (2.4, 4.4)]
    R = Rx(90); L.M = Tr(p); L.torno([(1.02, -.30), (1.12, -.24), (1.12, .24), (1.02, .30)], m['cobre'], R, 40, tampa=False); L.torno([(1e-3, .25), (1.03, .25)], b, R, 40, tampa=False); L.torno([(1.03, -.25), (1e-3, -.25)], b, R, 40, tampa=False); L.torno([(.95, .26), (1.05, .31), (1.12, .26)], m['latao'], R, 40, tampa=False)
    for i in range(12): L.M = Tr(p) @ Ry(30 * i); L.caixa((0, -.27, .80), (.09 if i % 3 else .13, .02, .20 if i % 3 else .28), m['tinta'], b=.006)
    L.M = Matrix(); L.torno([(.5, 0), (.34, .2), (.10, .42), (.05, .75)], m['cobre'], Tr(p.x, p.y, p.z + 1.08), 14); L.objeto('Relogio_rua', col); P = []
    for n, c, w, mt, y in (('RuaP_h', .50, .10, 'tinta', -.29), ('RuaP_m', .78, .065, 'tinta', -.315), ('RuaP_s', .86, .03, 'verm', -.34)):
        L = Lote(); L.caixa((0, 0, c / 2 - .07), (w, .02, c + .14), m[mt], b=.008); o = L.objeto(n, col); o.location = p + V((0, y, 0)); o.rotation_mode = 'QUATERNION'; P.append(o)
    return P


def monotrilho(col):
    """trilho de transporte do lado do vale: três cestos andam devagar por ele"""
    m = mats(); L = Lote(); x, z = MONOTRILHO; L.caixa((x, 0, z + .22), (.42, 56, .08), m['petro'], b=.02); L.caixa((x, 0, z), (.10, 56, .40), m['petro'], b=.02); L.caixa((x, 0, z - .22), (.36, 56, .08), m['cobre'], b=.02)
    for y in range(-25, 29, 9): L.tubo([(-9.1, y, 1.0), (-9.1, y, z - 1.0), (-8.6, y, z + .4), (x, y, z + .5)], .13, m['petro'], 8); L.cil((-9.1, y, z - 2.2), (x - .6, y, z + .4), .06, m['ferro'], 6)
    L.objeto('Monotrilho', col); L = Lote(); [L.cil((-.24, s * .3, 0), (.24, s * .3, 0), .16, m['aco'], 14) for s in (-1, 1)]; L.caixa((0, 0, .02), (.12, 1.0, .5), m['latao'], b=.04); L.caixa((0, 0, -.35), (.12, .3, .4), m['latao'], b=.03); L.objeto; roda = L.malha('Trole')
    L = Lote(); [L.tubo([(s * .62, 0, -1.55), (s * .5, 0, -.7), (0, 0, -.30)], .04, m['ferro'], 6) for s in (-1, 1)]; L.torno([(.05, -2.4), (.55, -2.4), (.70, -1.6), (.74, -1.55), (.66, -1.55), (.52, -2.3), (.05, -2.3)], m['madc'], n=16, tampa=False); [L.torno([(.62 + .10 * k, -.05), (.65 + .10 * k, -.03), (.65 + .10 * k, .03), (.62 + .10 * k, .05)], m['cobre'], Tr(0, 0, -2.12 + k * .4), 16, tampa=False) for k in (0, 1)]; L.esfera((0, 0, -1.62), .60, m['fita'], 14, 8, (1, 1, .45)); [L.cil((math.cos(a) * .7, math.sin(a) * .7, -1.6), (-math.cos(a) * .7, -math.sin(a) * .7, -1.38), .02, m['corda'], 5) for a in (0, 1.05, 2.1)]; cesto = L.malha('Cesto_trilho')
    return [(inst(roda, col, Tr(x, 0, z), f'Trole{i}'), inst(cesto, col, Tr(x, 0, z), f'Cesto_trilho{i}')) for i in range(3)]


def lonas_vivas(col):
    """lona da rua e babado do toldo em objetos próprios, com chaves: 'infla' (o pano cai para cima) e 'abre' (o vento levanta a borda sul)"""
    m = mats(); R = {}
    def lo(u, v, inf=0.0, ab=0.0):
        b = math.sin(math.pi * u) * math.sin(math.pi * (.12 + .88 * v)); k = max(0, 1 - v / .62) ** 1.3 * (.35 + .65 * math.sin(math.pi * u) ** .5)
        return (-7.6 + 16.6 * u, LONA_SUL + 8.7 * v + ab * k * 4.4, 10.1 + .7 * v - .63 * math.sin(math.pi * u) * (1 - 1.9 * inf) - .25 * math.sin(math.pi * v) * (1 - 2 * inf) + inf * .9 * b + ab * k * (3.2 + .5 * math.sin(9 * u)))
    def monta(inf, ab): L = Lote(); L.grade(48, 18, lambda u, v: lo(u, v, inf, ab), m['lisc'], uvs=.34); L.grade(48, 18, lambda u, v: (lambda p: (p[0], p[1], p[2] - .03))(lo(1 - u, v, inf, ab)), m['lisc'], uvs=.34); return L
    o = monta(0, 0).objeto('Lona_rua', col, ang=60); chave(o, 'infla', np.concatenate(monta(1, 0).v)); chave(o, 'abre', np.concatenate(monta(0, 1).v)); R['lona'] = o; C = Lote()
    for v in (0, 1):
        for u in (0, 1): p = V(lo(u, v)); C.cabo(p, (-9.1 if u == 0 else 9.6, p.y, p.z + (-1 if u == 0 else 1.2)), .035, m['corda'], .1)
    C.objeto('Lona_cordas', col)
    def bab(inv):
        L = Lote()
        for i in range(33):
            y = -5.6 + .4125 * i; mt = m['lis'] if i % 2 else m['pano3']; q = lambda u, v, s: (5.20 + s - .30 * v * (1 - v) * inv, y + .4125 * (u if s > 0 else 1 - u), 7.72 + (-.42 + .86 * inv) * v * (1 - .35 * (2 * u - 1) ** 2)); L.grade(2, 3, lambda u, v: q(u, v, -.01), mt); L.grade(2, 3, lambda u, v: q(u, v, .01), mt)
        return L
    o = bab(0).objeto('Babado', col, ang=60); chave(o, 'vira', np.concatenate(bab(1).v)); R['babado'] = o
    def luzes(q):      # cordão de lâmpadas da frente do café: pende às 17h59 e arqueia para cima às 18h
        G = Lote(); a, b = V((5.1, -5.4, 7.2)), V((5.1, 7.4, 7.2)); G.cabo(a, b, .022, m['ferro'], .9 * q if q > 0 else .55 * q, 20)
        for i in range(1, 13): t = i / 13; p = a.lerp(b, t) - V((0, 0, (.9 if q > 0 else .55) * q * 4 * t * (1 - t))); G.cil(p, p - V((0, 0, .14 * q)), .035, m['ferro'], 6); G.esfera(p - V((0, 0, .22 * q)), .085, m['bulbo'], 8, 6)
        return G
    o = luzes(1).objeto('Cordao_cafe', col); chave(o, 'cima', np.concatenate(luzes(-1).v)); R['cordao_luz'] = o; return R


def penhasco(col):
    m = mats(); R_ = Lote()
    def f(u, v):
        x, z = -170 + 360 * u, -70 + 250 * v; n1 = noise.fractal(V((x * .018, z * .024, 3)), 1, 2, 6); n2 = noise.noise(V((x * .07, z * .02, 9))); return (x, 77 + .29 * (z - 42) - 6 * n1 - 4 * n2 - .0008 * (x - 5) ** 2, z)
    R_.grade(150, 110, f, m['rocha']); R_.objeto('Penhasco', col, ang=60)


def base_enorme(col):
    """o que ele vê pela fresta: só a barriga e a borda de uma estrutura grande demais para o quadro. Nada do bairro aparece"""
    m = mats(); L = Lote(); W, D = 48, 40; fe = material('casco', '#3b3f42', .6, .6, var=.2, escala=.3, sujeira=.6, cor3='#6b3a20', bump=.05); L.caixa((0, 0, 1.0), (W, D, 1.4), fe, b=.2)
    for i in range(17): x = -W / 2 + 1.5 + i * 2.8; L.caixa((x, 0, -.10), (.6, D - .8, 1.3), m['ferro'], b=.06); [L.cil((x + s * .18, -D / 2 + 1.5 + k * 2.4, -.72), (x + s * .18, -D / 2 + 1.5 + k * 2.4, -.84), .12, m['latao'], 6) for s in (-1, 1) for k in range(16)]
    for y in (-13, -4.5, 4.5, 13): L.caixa((0, y, -1.15), (W - 1, .9, .9), fe, b=.08)
    for x in (-W / 2, W / 2): L.caixa((x, 0, .4), (1.0, D + .4, 2.9), m['cobre'], b=.15); [L.caixa((x, -D / 2 + 1 + i * 2.1, .4), (1.3, .3, 3.0), fe, b=.04) for i in range(19)]
    for y in (-D / 2, D / 2): L.caixa((0, y, .4), (W + .6, 1.0, 2.9), m['cobre'], b=.15)
    for x, y, r in ((17.5, -8.5, 3.3), (13.0, -4.4, 2.1), (17.8, 6.5, 2.7), (4, -9, 3.0), (2, 8, 3.4), (-12, 0, 3.6)):      # guinchos por baixo
        L.torno([(r * .55, -.4), (r, -.4), (r, .3), (r * .55, .3), (r * .55, -.4)], m['latao'], Tr(x, y, -2.1), 34, tampa=False); [L.caixa((x + r * 1.05 * math.cos(k), y + r * 1.05 * math.sin(k), -2.15), (.34, .30, .6), m['latao'], rot=(0, 0, math.degrees(k)), b=.04) for k in np.linspace(0, 2 * math.pi, int(r * 9))[:-1]]; [L.caixa((x, y, -2.1), (r * 1.7, .34, .34), m['latao'], rot=(0, 0, q), b=.04) for q in (0, 60, 120)]; L.cil((x, y, -2.7), (x, y, -.8), .45, m['aco'], 16)
    # borda da frente: guarda-corpo com lanternas penduradas e um arco de porta recortado contra o céu
    X = W / 2 + .9
    for i in range(14): y = -18.2 + i * 2.8; L.cil((X, y, 1.2), (X, y, 4.6), .09, m['petro'], 6); L.cil((X, y, -.6), (X, y, -1.7), .05, m['ferro'], 5); L.torno([(.05, 0), (.36, -.25), (.40, -.45)], m['petro'], Tr(X, y, -1.6), 10); L.esfera((X, y, -2.25), .34, m['blg'], 10, 7)
    for z in (2.8, 4.6): L.cil((X, -19.5, z), (X, 19.5, z), .10, m['cobre'], 7)
    for y in (-8.0, -1.0): L.caixa((X + .3, y, 4.6), (1.0, 1.0, 7.0), fe, b=.1)
    L.tubo([(X + .3, -4.5 + 3.5 * math.cos(a), 8.0 + 3.2 * math.sin(a)) for a in np.linspace(0, math.pi, 17)], .5, fe, 8)
    for y in (-15, 11.5): [aro(L, (X - .6, y, -1.0 - i * .62), .40, m['aco'], .10, 'x' if i % 2 else 'y', 10) for i in range(13)]
    return L.objeto('Base_enorme', col)


def luzes_chegada(P, curva):
    t = T
    for i, p in enumerate(((-4.6, 28.6, 12.4), (6.6, 28.6, 12.4))): o = luz(f'Farol_luz{i}', p, 1, .2, '#ff8c1a', 9); curva(o.data, 'energy', 0, P['ligado'] * 900 * np.clip(np.sin(2 * np.pi * 1.25 * t + i), 0, 1) ** 2)
    o = luz('Sinal_luz', V(P['sinal_p']) + V((-.35, -.35, .1)), 1, .12, '#ff8c1a', 9); curva(o.data, 'energy', 0, P['sinal_v'] * 46)


def construir_fita1():
    ce = colecao('CENARIO'); mats(); rua(colecao('RUA', ce)); cafe(colecao('CAFETERIA', ce)); estacao(colecao('ESTACAO', ce)); portico(colecao('PORTICO', ce)); casas(); horizonte(colecao('HORIZONTE', ce)); penhasco(colecao('PENHASCO', ce)); m = mats(); jan = [bpy.data.meshes[n] for n in ('jan_a', 'jan_b', 'jan_c', 'jan_d')]
    c = colecao('RUA_SUL', ce); predio(c, 'Sul1', 9.5, 21, -20, -6, 8.4, 24, m['reb'], 'ON', jan, seed=41); predio(c, 'Sul2', 9.8, 21, -40, -20, 0, 30, m['tijc'], 'ON', jan, seed=42); predio(c, 'Sul_fundo', -9, 9.5, -56, -44, -8, 20, m['tij'], 'N', jan, seed=43); Q = Lote(); Q.caixa((15.8, -13, 4.2), (10.5, 14, 8.4), m['reb'], b=.05); Q.objeto('Sul1_terreo', c)
    c = colecao('CHEGADA', ce); portal(c); lojas(c); mesa_alta(c); balcao(c); redes_chegada(c); ceu_e_sol(); r = dict(ponteiros=relogio_rua(c), cestos=monotrilho(c), base=base_enorme(c), **lonas_vivas(c))
    # cestos e caixas da pilha coberta pela rede
    cx = caixote_malha('Caixote_pilha', (1.7, 1.5, 1.4)); [inst(cx, c, Tr(PILHA.x + dx, PILHA.y + dy, z) @ Rz(g) @ Matrix.Scale(s, 4)) for dx, dy, z, g, s in ((-.55, -.42, .60, 4, .85), (.62, -.38, .60, -5, .85), (-.5, .72, .60, -3, .8), (.60, .74, .56, 6, .8), (.05, .05, 1.66, 12, .72))]
    return r
