# praca4.py: Fita 04. A rua do café da Fita 01 vista de outro lado, mais a praça de baixo a oeste: degraus, lojas, barracas, área de visitantes, elevadores guiados e o bairro de baixo.
from alto3 import *
LUZ_LOJA = []      # (objeto, instante em que acende, tamanho)
FLUTUA = []        # (objeto, base, comprimento da linha, giro, fase, linha): moradores que boiam presos durante a inversão
CARROS = []        # (objeto, base, topo, velocidade, deslocamento inicial): carga que sobe pelos trilhos guiados
RODAS = []         # (objeto, eixo, voltas por segundo)


def linha_fixa(L, a, b, m, r=.022): L.cil(a, b, r, m['fita'], 5)


def argola_piso(L, x, y, z, m): L.caixa((x, y, z + .03), (.44, .44, .07), m['cobre'], b=.03); aro(L, (x, y, z + .15), .14, m['aco'], .032)


def piso_praca(col):
    m = mats(); L = Lote(); x0, x1, y0, y1 = PRACA4; z = ZP; ya, yb = ABERT
    L.caixa(((x0 + x1) / 2, (y0 + y1) / 2, z - .45), (x1 - x0, y1 - y0, .9), m['pav'], b=.03)
    # degraus largos, com fita de risco e corrimões baixos
    for i in range(3): L.caixa((-9.35 - .52 * i - .26, (ya + yb) / 2, -.30 * (i + 1) - .20 + .0), (.56, yb - ya, .40), m['creme'] if i % 2 == 0 else m['pav'], b=.03); L.caixa((-9.35 - .52 * i - .04, (ya + yb) / 2, -.30 * i - .0 if i else .01), (.10, yb - ya, .05), m['haz'], b=.01)
    for y in (ya + .1, 6.2, yb - .1): L.tubo([(-9.1, y, 0), (-9.1, y, 2.6), (-11.0, y, 1.5), (-11.0, y, z)], .07, m['cobre'], 8); aro(L, (-10.0, y, 1.85), .13, m['aco'], .03, 'y')
    # caminhos de chapa de aço, onde a bota gruda: dos degraus à borda e um cruzando de norte a sul
    for i in range(5): L.caixa((-11.9 - 2.02 * i, 3.6, z + .012), (1.96, 2.2, .08), m['cha'], b=.015)
    for i in range(11): L.caixa((-14.9, -4.8 + 2.12 * i, z + .016), (1.9, 2.06, .08), m['cha'], b=.015)
    for s in (-1, 1): [L.caixa((-14.9 + s * 1.05, -4.8 + 2.12 * i, z + .02), (.14, 2.0, .07), m['haz'], b=.01) for i in range(11)]
    for x, y in ((-12.6, 1.2), (-17.4, 1.6), (-12.4, 8.4), (-17.6, 8.2), (-12.2, 12.4), (-18.6, -2.4)): argola_piso(L, x, y, z, m)
    # muro de arrimo e pilares que descem para o vale
    L.caixa((x0 - .1, (y0 + y1) / 2, z - 1.6), (.5, y1 - y0 + .4, 2.6), m['tijc'], b=.06); L.caixa(((x0 + x1) / 2, y0 - .1, z - 1.6), (x1 - x0, .5, 2.6), m['tijc'], b=.06)
    for y in np.arange(y0 + 1, y1, 5.6): L.caixa((x0 + .4, y, z - 11), (1.2, 1.2, 20), m['tij'], b=.08)
    for x in (-5.6 - 9, ): L.caixa((x, y0 + .4, z - 11), (1.2, 1.2, 20), m['tij'], b=.08)
    # pilares do monotrilho que agora descem até a calçada, e o do cabo da rede
    for y, h in ((2, 3.4), (11, 3.4)): L.caixa((-9.1, y, h / 2 - .05), (.42, .42, h), m['petro'], b=.05); L.caixa((-9.1, y, h), (.56, .56, .16), m['cobre'], b=.04)
    L.objeto('Praca4_piso', col); G = Lote()
    G.M = Matrix(); guarda(G, (x0 + .3, y0 + .3, z), (x0 + .3, y1, z), None, m); guarda(G, (x0 + .3, y0 + .3, z), (x1, y0 + .3, z), None, m); G.objeto('Praca4_guarda', col)
    for i, (x, y, g, lu) in enumerate(((-11.2, -3.4, 90, 0), (-18.8, 5.8, 0, 0), (-12.6, 14.6, 90, 0))): poste(col, (x, y, z), f'Poste_praca{i}', lu, 330)
    b = bpy.data.meshes['Banco']
    for x, y, g in ((-17.3, -.6, 100), (-13.0, 6.6, 262), (-18.9, 9.6, 84), (-11.6, 10.6, 268)): inst(b, col, Tr(x, y, z) @ Rz(g))
    inst(bpy.data.meshes['Lixeira'], col, Tr(-16.9, 5.6, z) @ Rz(30)); inst(bpy.data.meshes['Jardim'], col, Tr(-19.7, 1.2, z) @ Rz(90)); inst(bpy.data.meshes['Jardim'], col, Tr(-11.0, -5.0, z))
    # peças mecânicas antigas viraram enfeite: roda dentada em pé e volante num pedestal
    E = Lote(); E.caixa((-19.6, 7.7, z + .5), (1.0, 2.6, 1.0), m['tijc'], b=.06); r = 1.7; q = Tr(-19.6, 7.7, z + 2.75) @ Ry(90); E.torno([(r * .74, -.16), (r, -.16), (r, .16), (r * .74, .16), (r * .74, -.16)], m['latao'], q, 34, tampa=False); E.M = q
    [E.caixa((r * 1.05 * math.cos(k), r * 1.05 * math.sin(k), 0), (.30, .24, .28), m['latao'], rot=(0, 0, math.degrees(k)), b=.03) for k in np.linspace(0, 2 * math.pi, 19)[:-1]]; [E.caixa((0, 0, 0), (r * 1.6, .20, .14), m['cobre'], rot=(0, 0, g), b=.03) for g in (0, 45, 90, 135)]; E.torno([(.05, -.24), (.32, -.22), (.32, .22), (.05, .24)], m['cobre'], n=16); E.M = Matrix(); E.objeto('Roda_antiga', col)


def loja_luz(col, p, t0, s=.8):
    me = bpy.data.meshes.get('Acende4')
    if not me: A = Lote(); A.esfera((0, 0, 0), .24, emissor('acende4', '#ffbe6a', 20), 10, 7); me = A.malha('Acende4')
    o = inst(me, col, Tr(p), 'Acende4'); o.visible_shadow = False; LUZ_LOJA.append((o, t0, s))


def lojas_praca(col, cs):
    """três lojas pequenas com sacada no lado norte, varanda corrida ligando ao pórtico, barracas na frente"""
    m = mats(); z = ZP; random.seed(44)
    for x, i, q in ((-19.0, 0, .66), (-15.2, 6, .60)):
        me, w, h = cs[i]; inst(me, col, Tr(x, 18.3, z) @ Matrix.Scale(min(q, 3.7 / w * 1.0), 4), 'casa')
    me, w, h = cs[4]; inst(me, col, Tr(-23.6, 15.4, z - 5.0) @ Rz(62) @ Matrix.Scale(.8, 4), 'casa')
    L = Lote()
    for x, w, lo in ((-19.0, 3.0, 'lisc'), (-15.1, 2.8, 'lis')): barraca(L, x, 14.9, z, m, w, lo)
    # passarela de comércio: sai do pórtico, passa por cima das lojas e termina na praça por uma escada
    zc = 6.3
    for i in range(12): L.caixa((-9.6 - i * 1.0, 24.6 - .30 * i, zc), (1.0, 2.0, .14), m['madc'], b=.02)
    for s in (-1, 1): L.tubo([(-9.1, 24.75 + s, zc + 1.9), (-21.2, 21.1 + s, zc + 1.9)], .06, m['cobre'], 7); [L.cil((-9.4 - i * 1.3, 24.66 - .39 * i + s, zc), (-9.4 - i * 1.3, 24.66 - .39 * i + s, zc + 1.9), .045, m['petro'], 5) for i in range(10)]
    for x, y in ((-13.0, 23.6), (-20.4, 21.4)): L.cil((x, y, z - 3), (x, y, zc), .16, m['petro'], 8); L.tubo([(x, y, zc - 1.6), (x + .9, y + .27, zc - .1)], .07, m['petro'], 6)
    for i in range(5): x = -11.2 - i * 2.2; lanterna(L, (x, 24.12 - .30 * (i * 2.2 + 1.6) - 1.0 + .5, zc - 1.0), m, .8, .14)
    # faixa e bandeirolas de pano entre os postes da praça
    L.objeto('Lojas_praca', col); F = Lote(); a, b = V((-12.6, 14.6, 5.0)), V((-18.8, 5.8, 5.0)); varal(F, a, b, m, 63, 8); vira(F, 'Varal_praca', col, 5.0); fio_luz(col, V((-12.6, 14.6, 5.2)), V((-20.6, 14.0, 5.4)), m, 9, .7); fio_luz(col, V((-9.1, 11.0, 5.6)), V((-18.8, 5.8, 5.3)), m, 11, .9)
    for i, (p, t0) in enumerate((((-19.0, 13.7, z + 2.9), 5.0), ((-15.1, 13.7, z + 2.9), 38.2), ((-20.2, 17.8, z + 3.6), 39.4), ((-17.6, 17.8, z + 3.6), 40.1), ((-16.4, 17.8, z + 3.2), 41.2), ((-14.0, 17.8, z + 3.2), 41.9), ((-19.0, 17.7, z + 6.3), 43.0), ((-15.2, 17.7, z + 6.1), 44.0))): loja_luz(col, p, t0, .9)


def rede_praca(col):
    """rede que apanha o que escapa: por baixo dela batem cestas, papéis e laranjas durante a inversão"""
    m = mats(); L = Lote(); g = lambda u, v: (-20.6 + 9.4 * u, 11.4 + 5.0 * v, 6.7 + .9 * math.sin(math.pi * u) * math.sin(math.pi * v)); rede(L, g, 20, 11, m['corda'], .024)
    for x, y in ((-20.6, 11.4), (-20.6, 16.4), (-11.2, 11.4), (-11.2, 16.4)): L.cil((x, y, ZP), (x, y, 6.9), .09, m['petro'], 8); L.torno([(.26, 0), (.26, .1), (.12, .22)], m['ferro'], Tr(x, y, ZP), 12)
    L.objeto('Rede_praca', col)


def visitantes(col):
    """área de ancoragem dos visitantes, ao pé dos degraus: barra em U, cintos nos ganchos e a placa"""
    m = mats(); L = Lote(); z = ZP; x, y = -12.3, 3.6 + 4.6
    for q in (-1.9, 1.9): L.cil((x, y + q, z), (x, y + q, z + 4.6), .10, m['petro'], 9); L.torno([(.26, 0), (.26, .1), (.12, .22)], m['ferro'], Tr(x, y + q, z), 12)
    L.cil((x, y - 1.9, z + 3.0), (x, y + 1.9, z + 3.0), .10, m['cobre'], 10); L.cil((x, y - 1.9, z + 1.45), (x, y + 1.9, z + 1.45), .05, m['cobre'], 8); L.caixa((x, y, z + 4.35), (.16, 4.3, 1.05), m['petro'], b=.05); L.caixa((x + .09, y, z + 4.35), (.04, 4.1, .88), m['creme'], b=.02)
    for i in range(4): py = y - 1.35 + i * .9; L.cil((x + .02, py, z + 2.92), (x + .16, py, z + 2.80), .03, m['aco'], 6); L.tubo([(x + .16, py + .19 * math.sin(t), z + 2.36 + .44 * math.cos(t)) for t in np.linspace(0, 2 * math.pi, 19)[:-1]], .055, m['fita'], 6, True); L.caixa((x + .20, py, z + 1.92), (.08, .20, .16), m['cobre'], b=.02)
    L.objeto('Visitantes', col); texto('VISITORS', .62, m['verm'], col, Tr(x + .115, y, z + 4.50) @ Rz(90), 'ariblk.ttf', .004, larg=3.5); texto('CLIP IN BEFORE SIX', .30, m['tinta'], col, Tr(x + .115, y, z + 4.08) @ Rz(90), 'ariblk.ttf', .004, larg=3.5)


def quiosque(col):
    """balcão pequeno e solto da Mara, no meio da rua: base de chapa, rodas travadas, tampo com argolas, poste com braçadeira"""
    m = mats(); L = Lote(); x0, x1, y0, y1, zt = QUI; cx, cy, w, d = (x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0
    L.caixa((.52, .25, .018), (2.95, 4.1, .07), m['cha'], b=.015); [L.caixa((.52, .25 + s * 2.0, .02), (2.95, .12, .075), m['haz'], b=.01) for s in (-1, 1)]; [L.cil((.52 + a * 1.32, .25 + b * 1.75, .05), (.52 + a * 1.32, .25 + b * 1.75, .085), .07, m['aco'], 8) for a in (-1, 1) for b in (-1, 1)]
    L.caixa((cx, cy, zt - .07), (w + .10, d + .10, .14), m['madc'], b=.04); [L.caixa((cx + s * (w / 2 + .05), cy, zt - .08), (.05, d + .16, .18), m['cobre'], b=.02) for s in (-1, 1)]; [L.caixa((cx, cy + s * (d / 2 + .05), zt - .08), (w + .16, .05, .18), m['cobre'], b=.02) for s in (-1, 1)]
    L.caixa((cx, cy, 1.48), (w - .10, d - .10, 1.95), m['petro'], b=.05); L.caixa((cx, cy, .46), (w - .02, d - .02, .16), m['ferro'], b=.03)
    for i in range(5): L.caixa((x1 - .035, y0 + .32 + i * .39, 1.5), (.05, .09, 1.7), m['cobre'], b=.015); L.caixa((x0 + .035, y0 + .32 + i * .39, 1.5), (.05, .09, 1.7), m['cobre'], b=.015)
    for s in (-1, 1): L.caixa((cx, y0 + .03 if s < 0 else y1 - .03, 1.62), (w - .2, .05, .52), m['creme'], b=.02)
    for y in (y0 + .35, y1 - .35):
        for s in (-1, 1): L.torno([(.20, -.05), (.24, -.04), (.24, .04), (.20, .05), (.03, .05), (.03, -.05), (.20, -.05)], m['ferro'], Tr(cx + s * (w / 2 - .02), y, .26) @ Ry(90), 18, tampa=False); L.caixa((cx + s * (w / 2 - .02), y + .27, .12), (.16, .12, .16), m['verm'], b=.02)
    # argolas do tampo e o que mora ali: açucareiro com cinta, porta-guardanapo de mola, colheres com cordão
    for x, y in ((ARG_J.x, ARG_J.y), (.32, .95), (-.32, 1.28), (-.32, .64)): argola4(L, (x, y, zt), m)
    L.torno([(.13, 0), (.145, .24), (.16, .26), (.13, .34), (.03, .38)], m['latao'], Tr(-.20, -.42, zt), 14); L.caixa((-.20, -.42, zt + .20), (.05, .38, .26), m['aco'], b=.015); L.caixa((.12, 1.18, zt + .12), (.22, .16, .24), m['cobre'], b=.03); L.caixa((.12, 1.18, zt + .27), (.15, .10, .12), m['papel'], b=.01)
    # poste da braçadeira: é aqui que a filmadora fica
    q = BASE4; L.tubo([(q.x, y0 + .02, 1.3), (q.x, y0 - .14, 1.42), (q.x, q.y, 1.6), (q.x, q.y, q.z - .14)], .045, m['cobre'], 9); L.caixa((q.x, y0 - .02, 1.3), (.22, .08, .30), m['aco'], b=.02); L.caixa((q.x, y0 - .02, 2.2), (.16, .30, .08), m['aco'], b=.02); L.caixa((q.x, q.y, q.z - .06), (.20, .20, .20), m['aco'], b=.03); L.cil((q.x - .16, q.y, q.z - .05), (q.x + .16, q.y, q.z - .05), .040, m['verm'], 10); L.cil((q.x, q.y, q.z + .02), (q.x, q.y, q.z + .14), .065, m['ferro'], 12)
    L.objeto('Quiosque', col)
    for s, g in ((-1, 0), (1, 180)): texto("MARA'S", .26, m['tinta'], col, Tr(cx, (y0 + .005 if s < 0 else y1 - .005), 1.56) @ Rz(g), 'georgiab.ttf', .004, larg=.62)


def argola4(L, p, m, r=.105): p = V(p); L.caixa(p + V((0, 0, .015)), (.26, .20, .035), m['latao'], b=.01); [L.cil(p + V((s * .09, 0, .03)), p + V((s * .09, 0, .05)), .022, m['aco'], 6) for s in (-1, 1)]; L.tubo([p + V((r * math.cos(t), 0, .075 + r * math.sin(t))) for t in np.linspace(0, math.pi, 11)], .024, m['aco'], 7)


def estacao_visitante(col):
    """trecho do corrimão original usado por visitantes: placa, ganchos e três travas de linha estacionadas"""
    m = mats(); L = Lote(); x, zt = TRILHO_X, TRILHO_Z
    L.caixa((x, -.95, 2.22), (.05, 1.10, .40), m['creme'], b=.02); [L.cil((x, -.95 + s * .42, 2.42), (x, -.95 + s * .42, 2.92), .020, m['aco'], 5) for s in (-1, 1)]
    for y in (GANCHO4.y, -3.25, -4.05): L.caixa((x, y, zt), (.26, .12, .26), m['latao'], b=.03); L.tubo([(x - .10, y, zt - .05), (x - .17, y, zt - .14), (x - .14, y, zt - .26), (x - .06, y, zt - .24)], .024, m['aco'], 7)
    for y in (-3.25, -4.05): L.tubo([(x - .13, y + .09 * math.cos(t), zt - .42 + .17 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 15)[:-1]], .034, m['aco'], 7, True); L.cil((x - .13, y + .10, zt - .50), (x - .13, y + .10, zt - .34), .05, m['verm'], 9); L.cil((x - .13, y, zt - .58), (x - .02, y + .05, 1.5), .030, m['fita'], 5); L.caixa((x, y + .05, 1.45), (.24, .26, .24), m['cobre'], b=.03)
    # argola nova na ponta do balcão: o lugar dele
    L.caixa(ARG_F + V((0, 0, .015)), (.20, .30, .035), m['latao'], b=.01); [L.cil(ARG_F + V((0, s * .11, .03)), ARG_F + V((0, s * .11, .05)), .024, m['aco'], 6) for s in (-1, 1)]; L.tubo([ARG_F + V((0, .17 * math.cos(t), .15 + .17 * math.sin(t))) for t in np.linspace(0, 2 * math.pi, 25)[:-1]], .030, m['aco'], 8, True); L.objeto('Estacao_visitante', col); t_ = texto('VISITOR LINE', .22, m['tinta'], col, Tr(x - .03, -.95, 2.24) @ Rz(-90), 'ariblk.ttf', .003, larg=.96)


def relogio_cafe(col):
    """relógio do café: pende do toldo e olha para oeste, para o quiosque. Ponteiros giram em torno de x"""
    m = mats(); L = Lote(); p = REL4; r = .62; b = material('esmalte', '#f3e6c4', .35, var=.05, sujeira=.18, bump=.004, emis=.35); R = Tr(p) @ Ry(-90)
    L.torno([(r, -.20), (r * 1.10, -.15), (r * 1.10, .15), (r, .20)], m['cobre'], R, 40, tampa=False); L.torno([(1e-3, .15), (r * 1.01, .15)], b, R, 40, tampa=False); L.torno([(r * 1.01, -.15), (1e-3, -.15)], b, R, 40, tampa=False); L.torno([(r * .93, .16), (r * 1.03, .21), (r * 1.10, .16)], m['latao'], R, 40, tampa=False)
    for i in range(12): L.M = Tr(p) @ Rx(30 * i); L.caixa((-.165, 0, r * .78), (.02, .05 if i % 3 else .075, .11 if i % 3 else .17), m['tinta'], b=.005)
    L.M = Matrix(); L.cil(p + V((0, 0, r * 1.08)), (p.x + .10, p.y, 7.66), .035, m['ferro'], 8); L.torno([(.05, .26), (.18, .12), (.24, 0)], m['cobre'], Tr(p.x, p.y, p.z + r * 1.05), 14); L.objeto('Relogio_cafe', col); P = []
    for n, c, w, mt, x in (('CafeP_h', .30, .065, 'tinta', -.185), ('CafeP_m', .47, .045, 'tinta', -.200), ('CafeP_s', .52, .020, 'verm', -.215)):
        A = Lote(); A.caixa((0, 0, c / 2 - .05), (.015, w, c + .10), m[mt], b=.005); o = A.objeto(n, col); o.location = p + V((x, 0, 0)); o.rotation_mode = 'QUATERNION'; P.append(o)
    return P


def elevadores(col):
    """três sistemas guiados: dois trilhos inclinados com gaiolas de carga e uma corrente contínua de cestos. A carga 'cai' para cima; o trilho e o freio seguram"""
    m = mats(); L = Lote()
    for (a, b), w, r in ((MONTA_L1, 1.15, .13), (MONTA_L2, .95, .11)):
        d = b - a; n = int(d.length / 3.2)
        for s in (-1, 1): L.cil(a + V((s * w, 0, 0)), b + V((s * w, 0, 0)), r, m['aco'], 9); L.cil(a + V((s * w, .9, -.4)), b + V((s * w, .9, -.4)), r * .9, m['petro'], 8)
        for i in range(n):
            p, q = a.lerp(b, i / n), a.lerp(b, (i + 1) / n)
            for s in (-1, 1): L.cil(p + V((s * w, 0, 0)), q + V((s * w, .9, -.4)), .05, m['petro'], 5); L.cil(p + V((s * w, 0, 0)), p + V((s * w, .9, -.4)), .06, m['cobre'], 5)
            L.cil(p + V((-w, .9, -.4)), p + V((w, .9, -.4)), .06, m['petro'], 5); L.cil(p + V((-w, .9, -.4)), q + V((w, .9, -.4)), .035, m['ferro'], 5)
            if i % 4 == 2: L.esfera(p + V((w + .3, .4, 0)), .20, m['blg'], 8, 6)
        for t in (.30, .62): p = a.lerp(b, t); L.cil(p + V((0, .9, -.4)), (p.x, max(p.y + 6, 30.5), p.z - 4), .13, m['petro'], 7)
        L.caixa(a + V((0, 0, .10)), (w * 2 + 1.2, 2.6, .20), m['cha'], b=.03); [L.caixa(a + V((0, s * 1.35, .16)), (w * 2 + 1.2, .16, .22), m['haz'], b=.02) for s in (-1, 1)]
        # casa de máquinas no topo, com roldana
        L.caixa(b + V((0, .6, 1.0)), (w * 2 + .8, 1.0, 1.4), m['cobre'], b=.08)
    a, b = MONTA_L3
    for s in (-1, 1): L.cil(a + V((s * .75, 0, 0)), b + V((s * .75, 0, 0)), .09, m['aco'], 8); [L.cil(a.lerp(b, i / 14) + V((-.75, 0, 0)), a.lerp(b, (i + (s > 0)) / 14) + V((.75, 0, 0)), .04, m['petro'], 5) for i in range(14)]
    L.caixa(a + V((0, 0, .5)), (2.2, 1.6, 1.0), m['petro'], b=.06); L.caixa(a + V((0, 0, 1.05)), (2.4, 1.8, .14), m['cobre'], b=.03); L.objeto('Elevadores', col, ang=50)
    # gaiola de carga: piso, teto e malha; caixas presas por cinta
    G = Lote(); [G.caixa((0, 0, z), (2.0, 1.7, .14), m['madc'] if z < 1 else m['petro'], b=.03) for z in (0, 2.7)]; [G.cil((a_ * .95, b_ * .8, 0), (a_ * .95, b_ * .8, 2.7), .055, m['cobre'], 6) for a_ in (-1, 1) for b_ in (-1, 1)]; [G.caixa((0, s * .84, .6), (2.0, .05, .12), m['cobre'], b=.01) for s in (-1, 1)]; [G.caixa((a_ * 1.02, .35, z), (.20, .30, .34), m['latao'], b=.03) for a_ in (-1, 1) for z in (.4, 2.2)]
    G.caixa((-.35, 0, .68), (1.0, 1.1, 1.2), m['papelao'], b=.03); G.caixa((.52, -.1, .52), (.66, .9, .88), m['mad'], b=.03); G.caixa((-.3, 0, 1.62), (.8, .8, .62), m['mad'], b=.03); G.caixa((-.30, 0, 1.0), (.14, 1.2, 1.90), m['fita'], b=.01); G.caixa((.52, -.1, .55), (.70, .10, .94), m['fita'], b=.01); G.esfera((0, -.70, 2.52), .13, m['bulbo'], 9, 6); ga = G.malha('Gaiola')
    C = Lote(); C.torno([(.05, -1.35), (.50, -1.35), (.62, -.66), (.55, -.66), (.44, -1.26), (.05, -1.26)], m['madc'], n=14, tampa=False); C.torno([(.60, -.76), (.65, -.74), (.65, -.66), (.60, -.64)], m['cobre'], n=14, tampa=False); C.esfera((0, 0, -.72), .50, m['pano1'], 12, 7, (1, 1, .5)); [C.cil((math.cos(q) * .6, math.sin(q) * .6, -.66), (0, 0, 0), .025, m['ferro'], 5) for q in (0, 2.1, 4.2)]; C.caixa((0, 0, .02), (1.5, .12, .12), m['latao'], b=.02); ce = C.malha('Cesto_guia')
    qn = lambda o: (setattr(o, 'rotation_mode', 'QUATERNION'), o)[1]
    for (a, b), v, s0 in ((MONTA_L1, 2.10, 2.5), (MONTA_L1, 2.10, 21.0), (MONTA_L1, 2.10, 39.5), (MONTA_L2, 1.35, .5), (MONTA_L2, 1.35, 15.0), (MONTA_L2, 1.35, 30.0)): CARROS.append((qn(inst(ga, col, Tr(a), 'Gaiola')), a + V((0, -.75, .15)), b + V((0, -.75, .15)), v, s0, 'gaiola'))
    for i in range(8): CARROS.append((qn(inst(ce, col, Tr(MONTA_L3[0]), 'Cesto_guia')), MONTA_L3[0] + V((0, -.45, 1.4)), MONTA_L3[1] + V((0, -.45, 0)), .95, i * 5.4, 'cesto'))
    # manivelas e engrenagens das bases: giram enquanto a carga sobe
    for (a, b), r in ((MONTA_L1, .85), (MONTA_L2, .70), (MONTA_L3, .60)): o = engrenagem(col, 'Engrenagem4', r, 16, .22, 'latao'); o.location = a + V((-1.9 if r > .65 else -1.25, -.2, 1.5)); RODAS.append((o, 'x', .40 / r)); K = Lote(); K.cil(a + V(((-1.9 if r > .65 else -1.25), .3, 0)), a + V(((-1.9 if r > .65 else -1.25), .3, 1.6)), .09, m['petro'], 7); K.objeto('Eng_pe', col)


def engrenagem(col, nome, r, dentes, esp, mat):
    m = mats(); L = Lote(); q = Rx(90); L.torno([(r * .70, -esp / 2), (r, -esp / 2), (r, esp / 2), (r * .70, esp / 2), (r * .70, -esp / 2)], m[mat], q, 28, tampa=False); [L.caixa((r * 1.06 * math.cos(k), 0, r * 1.06 * math.sin(k)), (.18, esp, .16), m[mat], rot=(0, -math.degrees(k), 0), b=.02) for k in np.linspace(0, 2 * math.pi, dentes + 1)[:-1]]; [L.caixa((0, 0, 0), (r * 1.5, esp * .6, .12), m['cobre'], rot=(0, g, 0), b=.02) for g in (0, 60, 120)]; o = L.objeto(nome, col); o.rotation_mode = 'QUATERNION'; return o


def cidade_oeste(col, cs):
    """bairro de baixo: telhados e janelas que aparecem por cima da borda da praça, descendo para o vale; duas chaminés e uma caixa d'água"""
    m = mats(); random.seed(808); olho = V((1.2, 3.0, 4.7))
    for i in range(70):
        a = random.uniform(-150, -12); d = 26 + 85 * random.random() ** 1.5; x, y = olho.x + d * math.sin(rad(a)), olho.y + d * math.cos(rad(a))
        if x > -25.5 or (y > 38 and x > -52): continue
        me, w, h = random.choice(cs); q = random.uniform(.75, 1.1); borda = (x + 21) / (olho.x - (-21)); visto = 4.7 - (4.7 + 1.2) / 22.4 * d; topo = visto + random.uniform(-1.5, 3.8) + d * .018; inst(me, col, Tr(x, y, topo - h * q) @ Rz(random.choice((90, 70, 110, 50))) @ Matrix.Scale(q, 4), 'casa_oeste')
    L = Lote()
    for x, y, h, zt in ((-44, -8, 30, 9), (-58, 26, 34, 12)): L.torno([(1.7, 0), (1.15, h), (1.35, h + .4), (1.35, h + 1)], m['tij'], Tr(x, y, zt - h), 16); L.torno([(1.24, -.5), (1.34, 0), (1.24, .5)], m['creme'], Tr(x, y, zt - h * .2), 16, tampa=False)
    x, y, zt = -34, 9, 2.0; [L.cil((x + a * 2.0, y + b * 2.0, zt - 16), (x + a * 1.3, y + b * 1.3, zt), .20, m['petro'], 6) for a in (-1, 1) for b in (-1, 1)]; L.torno([(2.1, 0), (2.2, .3), (2.2, 3.4), (1.9, 3.9), (.2, 5.4)], m['madc'], Tr(x, y, zt), 18); [L.torno([(2.21, -.06), (2.27, -.05), (2.27, .05), (2.21, .06)], m['ferro'], Tr(x, y, zt + q), 18, tampa=False) for q in (.8, 2.0, 3.0)]
    L.objeto('Marcos_oeste', col)
    for i, (x, y, z_) in enumerate(((-44, -8, 9.6), (-58, 26, 12.6))): fumaca(col, V((x, y, z_ + 1)), 5, 1.4)


def gente_praca(col, gn):
    """gente de longe: na chapa, em pé; ou boiando na linha, sem pressa"""
    m = mats(); z = ZP; L = Lote(); LI = Lote(); LI.cil((0, 0, 0), (0, 0, 1), .028, m['fita'], 5); lm = LI.malha('Linha_gente')
    for i, (x, y, g, d, a) in enumerate(((-14.9, -1.5, 0, (0, 1), 3.0), (-14.6, 10.6, 180, (0, 1), 2.6), (-17.0, 15.1, 168, (.2, 0), .2), (-19.0, 13.5, 184, (.2, 0), .2), (-12.2, 3.8, 270, (.1, 0), .2), (-7.6, 16.8, 160, (.1, 0), .2), (-4.6, 19.6, 200, (.1, .1), .2))):
        zf = 0 if x > -9 else z; o = inst(gn[i % 5], col, Tr(x, y, zf) @ Rz(g), 'gente_v'); VIVOS.append((o, V((x, y, zf)), V((*d, 0)), a, .16 + .04 * (i % 3), i * 1.3, g))
    for i, (x, y, l, g) in enumerate(((-17.4, 1.6, 3.4, 300), (-12.6, 1.2, 2.7, 250), (-17.6, 8.2, 3.9, 280), (-12.2, 12.4, 3.0, 215), (-19.2, 11.2, 2.6, 250), (-3.2, 23, 3.6, 190))):
        zf = 0 if x > -9 else z; o = inst(gn[(i * 2 + 1) % 5], col, Tr(x + .8, y, zf) @ Rz(g), 'gente_f'); li = inst(lm, col, Tr(x, y, zf), 'Linha_gente'); li.rotation_mode = 'QUATERNION'; FLUTUA.append((o, V((x, y, zf)), l, g, i * 1.9, li))


def construir_fita4():
    r = construir_fita2(); ce = bpy.data.collections['CENARIO']; cs, gn = casas(), gente(); c = colecao('UPPER', ce); terracos(colecao('TERRACOS', c), cs, gn); blocos(colecao('BLOCOS', c), cs); p = colecao('PRACA4', ce)
    for o in list(bpy.data.objects):      # casas do vale que ficariam dentro da praça nova
        if o.name.startswith('casa_vale') and o.location.x > -27 and -12 < o.location.y < 26: bpy.data.objects.remove(o)
    [bpy.data.objects.remove(bpy.data.objects[n]) for n in ('Alto_vigas', 'Helice_alta', 'Luz_alta') if n in bpy.data.objects]      # fecho falso da Fita 02: aqui a escotilha mostra o céu
    r.pop('helice', None); piso_praca(p); lojas_praca(p, cs); rede_praca(p); visitantes(p); quiosque(p); estacao_visitante(p); r['cafe_p'] = relogio_cafe(p); elevadores(p); cidade_oeste(p, cs); gente_praca(p, gn); return r
