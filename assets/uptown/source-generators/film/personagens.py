# personagens.py: elenco do UPTOWN. Manequim neutro (o corpo do avatar dos filmes não entra na biblioteca) + peças próprias + rosto articulado + solver de pose.
# Convenção: personagem olha para +Y local, direita = +X, cima = +Z. Lado D = direito dele, E = esquerdo dele.
from base import *


PIVO = dict(quadril=(0, 0, -.72), tronco=(0, 0, -.54), cabeca=(0, 0, .9),
            bracoE=(-1.03, 0, .62), antE=(-1.05, 0, .031), maoE=(-1.05, 0, -.63),
            bracoD=(1.03, 0, .62), antD=(1.05, 0, .031), maoD=(1.05, 0, -.63),
            coxaE=(-.29, 0, -.9), pernaE=(-.29, 0, -1.72), peE=(-.29, 0, -2.36),
            coxaD=(.29, 0, -.9), pernaD=(.29, 0, -1.72), peD=(.29, 0, -2.36))
ALT_CHAO = 2.72       # altura do centro do corpo em pé
CZ = .557             # centro da cabeça acima do pescoço


# Caixas neutras no lugar do corpo do avatar usado nos filmes (o corpo original não é distribuível).
# (centro, tamanho) relativos ao pivô de cada membro; x direita, y frente, z alto.
MANEQUIM = dict(quadril=((0, 0, 0), (1.40, .85, .36)), tronco=((0, 0, .72), (1.40, .85, 1.44)),
                bracoE=((-.02, 0, -.29), (.70, .85, 1.05)), bracoD=((.02, 0, -.29), (.70, .85, 1.05)), antE=((0, 0, -.33), (.70, .85, .70)), antD=((0, 0, -.33), (.70, .85, .70)),
                coxaE=((-.05, 0, -.36), (.62, .80, .92)), coxaD=((.05, 0, -.36), (.62, .80, .92)), pernaE=((-.05, 0, -.30), (.56, .76, .74)), pernaD=((.05, 0, -.30), (.56, .76, .74)))


def corpo_malha(L, parte, mat, esc=(1, 1, 1)):
    """membro neutro da biblioteca: caixa de cantos chanfrados, medida de projeto própria"""
    c, t = MANEQUIM[parte]; L.caixa([a * b for a, b in zip(c, esc)], [a * b for a, b in zip(t, esc)], mat, b=.10)


# superfície da cabeça: caixa de cantos bem redondos
RX, RY, HZ, EXP = .572, .572, .571, 3.3


def raio(th, k=1.0):
    c, s = abs(math.cos(th)), abs(math.sin(th))
    return k / ((c / RX) ** EXP + (s / RY) ** EXP) ** (1 / EXP)


def frente(x):
    """profundidade y da frente da cabeça em x"""
    a = min(abs(x) / RX, .985)
    return RY * (1 - a ** EXP) ** (1 / EXP)


def cabeca(L, mat, topo=.2):
    pf = []
    for i in range(6):
        a = math.pi / 2 * i / 5; pf.append((1 - topo / RX * (1 - math.sin(a)), -HZ + topo * (1 - math.cos(a))))
    for i in range(1, 6):
        pf.append((1, -HZ + topo + (2 * HZ - 2 * topo) * i / 6))
    for i in range(6):
        a = math.pi / 2 * i / 5; pf.append((1 - topo / RX * (1 - math.cos(a)), HZ - topo * (1 - math.sin(a))))
    pf = [(1e-3, -HZ)] + pf + [(1e-3, HZ)]
    n = 40; P = []; Q = []
    for k, z in pf:
        for j in range(n):
            t = 2 * math.pi * j / n; r = raio(t, k); P.append((r * math.cos(t), r * math.sin(t), z + CZ))
    for i in range(len(pf) - 1):
        for j in range(n):
            j2 = (j + 1) % n; Q.append((i * n + j, i * n + j2, (i + 1) * n + j2, (i + 1) * n + j))
    L.add(np.array(P), Q, [], mat)


def chave(ob, nome, co):
    if not ob.data.shape_keys:
        ob.shape_key_add(name='Basis', from_mix=False)
    k = ob.shape_key_add(name=nome, from_mix=False); k.slider_min = -3; k.slider_max = 3; k.value = 0.0
    k.data.foreach_set('co', np.asarray(co, np.float32).ravel())
    return k


class Rosto:
    OX, OZ = .222, CZ + .045

    def __init__(s, nome, cab, col, pele, sobr, a=.135, b=.168, iris='#1a0f0a', labio='#2a0f0c', esp=.036, compr=.17, nar=None):
        s.cab = cab; s.ob = {}; s.nome = nome; s.a, s.b = a, b
        branco = material('olho_branco', '#f4f1ea', .22, var=0, sujeira=0, bump=0, coat=.6)
        preto = material(nome + '_iris', iris, .12, var=0, sujeira=0, bump=0, coat=1)
        brilho = emissor('olho_brilho', '#ffffff', 1.6, nevoa=False)
        cilio = material('cilio', '#0d0807', .7, var=0, sujeira=0, bump=0)
        dentro = material('boca_dentro', '#3a0b0c', .6, var=0, sujeira=0, bump=0); dente = material('dente', '#fbf7ee', .25, var=0, sujeira=0, bump=0)
        lingua = material('lingua', '#c65a5a', .45, var=0, sujeira=0, bump=0); lab = material(nome + '_labio', labio, .6, var=0, sujeira=0, bump=0)
        for sg, l in ((-1, 'E'), (1, 'D')):
            cx = sg * s.OX
            y0 = frente(cx) + .004
            # esclera levemente saltada
            L = Lote(); N = 28; P = [(0, .022, 0)]
            for k, r in ((1, .5), (2, .85), (3, 1.0)):
                P += [(a * r * math.cos(2 * math.pi * j / N), .022 * (1 - r * r) + (frente(cx + a * r * math.cos(2 * math.pi * j / N)) - frente(cx)), b * r * math.sin(2 * math.pi * j / N)) for j in range(N)]
            T = [(0, 1 + (j + 1) % N, 1 + j) for j in range(N)]; Q = [(1 + k * N + j, 1 + k * N + (j + 1) % N, 1 + (k + 1) * N + (j + 1) % N, 1 + (k + 1) * N + j) for k in range(2) for j in range(N)]
            L.add(P, Q, T, branco); s._filho('olho' + l, L.objeto(f'{nome}_olho{l}', col), (cx, y0, s.OZ))
            # íris com brilho
            L = Lote(); R = Rx(-90)
            L.torno([(1e-4, .012), (.05, .011), (.088, .003), (.092, 0)], preto, R, 24, tampa=False)
            L.torno([(1e-4, .002), (.027, 0)], brilho, Tr(.034 * 1, .0125, .036) @ R, 12, tampa=False)
            L.torno([(1e-4, .002), (.012, 0)], brilho, Tr(-.032, .0105, -.036) @ R, 10, tampa=False)
            s._filho('iris' + l, L.objeto(f'{nome}_iris{l}', col), (cx, y0 + .02, s.OZ))
            # pálpebras
            for tipo, sinal in (('lid', 1), ('low', -1)):
                U = 18; a2, b2 = a * 1.07, b * 1.07
                def pts(fe, inc=0.0):
                    A = []
                    for k in range(6):
                        for i in range(U + 1):
                            u = -1 + 2 * i / U; e = math.sqrt(max(0, 1 - u * u)); yt = sinal * b2 * e; yb = yt * (1 - 2 * fe) + inc * u * sg * e * b
                            z = yt * 1.04 + (yb - yt) * min(k, 3) / 3 - (sinal * .02 * (k - 3) / 2 if k > 3 else 0)
                            x = a2 * u
                            A.append((x, .046 + .006 * (k > 2) + frente(cx + x) - frente(cx) - .012 * (u * u), z))
                    return A
                L = Lote(); base_ = pts(.02); Q = []; Qc = []
                for k in range(5):
                    for i in range(U):
                        q = (k * (U + 1) + i, (k + 1) * (U + 1) + i, (k + 1) * (U + 1) + i + 1, k * (U + 1) + i + 1)
                        q = q[::-1] if sinal < 0 else q
                        (Qc if k >= 3 else Q).append(q)
                L.add(base_, Q, [], pele); L.q.append(np.array(Qc)); L.mq.append(np.full(len(Qc), L._m(cilio if sinal > 0 else pele))); L.uvq.append(Lote._uv(np.array(base_), np.array(Qc)))
                o = L.objeto(f'{nome}_{tipo}{l}', col); chave(o, 'fecha', pts(1.02)); chave(o, 'inclina', pts(.02, 1.0)); s._filho(tipo + l, o, (cx, y0, s.OZ))
            # sobrancelha: barra curva, ponta de fora mais fina
            L = Lote()
            def sob(arco):
                P = []; m = 9
                for i in range(m + 1):
                    u = -1 + 2 * i / m; x = compr * u; e = esp * (1 - .45 * max(0, u * sg)) * (1 - .25 * max(0, -u * sg)); zc = arco * (1 - u * u) * .075
                    y = frente(cx + x) - frente(cx)
                    P += [(x, y, zc - e), (x, y + .038, zc - e * .8), (x, y + .038, zc + e * .8), (x, y, zc + e)]
                return P
            Q = [(i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k) for i in range(9) for k in range(4)] + [(3, 2, 1, 0), (36, 37, 38, 39)]
            L.add(sob(.35), [q[::-1] for q in Q], [], sobr); o = L.objeto(f'{nome}_sob{l}', col); chave(o, 'arco', sob(1.35)); s._filho('sob' + l, o, (cx, y0 + .004, s.OZ + b + .062))
        # boca
        N = 40; s.BZ = CZ - .235
        def boca(W=.165, O=.010, C=0.0, A=0.0, Qd=0.0):
            P = []
            def pt(t, esc, prof, extra=0):
                c, si = math.cos(t), math.sin(t)
                x = (W + extra * .8) * c
                ab = O * si + Qd * O * .9 * si * abs(si)          # abertura
                if si > 0: ab *= .75
                z = C * (c * c - .45) + A * c + ab * esc + extra * (1 if si >= 0 else -1) * (abs(si) ** .5)
                return (x, frente(x) + prof, z)
            for j in range(N): P.append(pt(2 * math.pi * j / N, 1, .012))                  # contorno
            P.append((0, frente(0) + .010, C * -.45))                                        # centro
            for j in range(N): P.append(pt(2 * math.pi * j / N, 1, .008, .016))             # lábio por fora
            for j in range(13):                                                              # dentes de cima
                t = math.radians(18 + 144 * j / 12); P.append(pt(t, .97, .016)); q = pt(t, .97 - .62, .016); P.append(q)
            for j in range(13):                                                              # língua
                t = math.radians(205 + 130 * j / 12); P.append(pt(t, .96, .015)); P.append(pt(t, .38 - .1 * math.sin(math.pi * j / 12), .015))
            return P
        L = Lote(); B = boca()
        L.add(B, [], [(N, (j + 1) % N, j) for j in range(N)], dentro); arr = np.array(B)
        def mais(Q, m): L.q.append(np.array(Q)); L.mq.append(np.full(len(Q), L._m(m))); L.uvq.append(Lote._uv(arr, np.array(Q)))
        mais([(j, (j + 1) % N, N + 1 + (j + 1) % N, N + 1 + j) for j in range(N)][::1], lab)
        k0 = 2 * N + 1; mais([(k0 + 2 * j, k0 + 2 * j + 2, k0 + 2 * j + 3, k0 + 2 * j + 1) for j in range(12)], dente)
        k1 = k0 + 26; mais([(k1 + 2 * j, k1 + 2 * j + 2, k1 + 2 * j + 3, k1 + 2 * j + 1) for j in range(12)], lingua)
        o = L.objeto(nome + '_boca', col)
        # as faces precisam olhar para fora (+y)
        chave(o, 'aberto', boca(O=.150)); chave(o, 'larg', boca(W=.265)); chave(o, 'sorriso', boca(C=.10)); chave(o, 'torto', boca(A=.05)); chave(o, 'quadrada', boca(O=.150, Qd=.0))
        s._filho('boca', o, (0, 0, s.BZ))
        if nar:
            L = Lote(); L.esfera((0, 0, 0), .075, nar, 12, 8, (1, .9, 1.15)); s._filho('nariz', L.objeto(nome + '_nariz', col), (0, frente(0) + .015, CZ - .055))

    def _filho(s, k, o, pos):
        o.parent = s.cab; o.matrix_parent_inverse = Matrix(); o.location = pos; s.ob[k] = o; o['base'] = pos

    def estado(s, f):
        """f: dicionário de controles -> {(objeto, canal): valor}. Olhar em gx,gz de -1 a 1."""
        R = {}
        g = lambda k, d=0.0: f.get(k, d)
        for sg, l in ((-1, 'E'), (1, 'D')):
            ar = 1 + .16 * max(0, g('arreg'))
            for k in ('olho', 'lid', 'low'):
                R[(s.ob[k + l], 'scale')] = (ar, 1, ar)
            bx, by, bz = s.ob['iris' + l]['base']
            ps = g('pup', 1.0)
            gx, gz = g('gx'), g('gz'); d_ = max(1, math.hypot(gx, gz)); gx, gz = gx / d_, gz / d_; ex_, ez_ = ps * (1 - .32 * abs(gx)), ps * (1 - .32 * abs(gz))      # a íris achata perto da borda, como num globo, e nunca sai do branco
            R[(s.ob['iris' + l], 'location')] = (bx + gx * (s.a * ar - .092 * ex_), by + (frente(bx + gx * .09) - frente(bx)) * .9, bz + gz * (s.b * ar - .092 * ez_))
            R[(s.ob['iris' + l], 'scale')] = (ex_, 1, ez_)
            fe = min(1, max(0, g('lid', .16) + g('lid' + l) + (1 - g('lid', .16)) * g('pisca')))
            R[(s.ob['lid' + l], '#fecha')] = fe; R[(s.ob['lid' + l], '#inclina')] = g('inc') * .5
            R[(s.ob['low' + l], '#fecha')] = min(.6, max(0, g('low', .04) + .25 * g('pisca')))
            bx, by, bz = s.ob['sob' + l]['base']
            i, o = g('si') + g('si' + l), g('so') + g('so' + l)       # ponta de dentro e de fora
            R[(s.ob['sob' + l], 'location')] = (bx - sg * .02 * max(0, -i), by, bz + .052 * (i + o) / 2 + .018 * max(0, g('arreg')))
            R[(s.ob['sob' + l], 'rotation_quaternion')] = Quaternion((0, 1, 0), -sg * math.atan2((o - i) * .075, .30))
            R[(s.ob['sob' + l], '#arco')] = g('arco', .3)
        o = s.ob['boca']
        R[(o, '#aberto')] = g('mo'); R[(o, '#larg')] = g('ml'); R[(o, '#sorriso')] = g('ms'); R[(o, '#torto')] = g('mt')
        R[(o, 'location')] = (g('mx') * .05, 0, s.BZ - .03 * g('mo'))
        return R


def mao(L, mat, lado, mat_p=None):
    """palma; os dedos são objetos separados. Eixo -Z sai do punho, palma virada para dentro."""
    s = 1 if lado == 'E' else -1                       # para dentro
    L.caixa((s * -.02, 0, -.20), (.46, .74, .46), mat, b=.1)


class Boneco:
    def __init__(s, nome, col, mats, esc=1.0, larg=1.0, dedos=True, rosto=None):
        s.nome = nome; s.col = colecao('P_' + nome, col); s.L = {k: Lote() for k in PIVO}; s.ob = {}; s.mats = mats; s.esc = esc; s.larg = larg
        s.dedos = dedos; s.extra = {}
        for k in MANEQUIM:
            corpo_malha(s.L[k], k, mats.get(k, mats['pele']), (larg if k in ('tronco', 'quadril') else 1, 1, 1))
        cabeca(s.L['cabeca'], mats['pele'])
        for l in 'ED':
            mao(s.L['mao' + l], mats.get('mao', mats['pele']), l)

    def fecha(s, rosto=None):
        for k, L in s.L.items():
            s.ob[k] = L.objeto(f'{s.nome}_{k}', s.col, ang=38)
        if s.dedos:
            mt = s.mats.get('mao', s.mats['pele'])
            for l in 'ED':
                for i in range(4):
                    for j in range(2):
                        L = Lote(); c = (.17, .205, .27) if i < 3 else (.19, .20, .25)
                        L.caixa((0, 0, -c[2] / 2 + .03), c, mt, b=.055)
                        s.ob[f'dedo{l}{i}{j}'] = L.objeto(f'{s.nome}_dedo{l}{i}{j}', s.col)
        for o in s.ob.values():
            o.rotation_mode = 'QUATERNION'
        s.rosto = Rosto(s.nome, s.ob['cabeca'], s.col, **rosto) if rosto else None
        if s.rosto:
            for o in s.rosto.ob.values():
                o.rotation_mode = 'QUATERNION'
        return s

    # ------------------------------------------------------------ solver
    @staticmethod
    def _eixo(d, frente_):
        """matriz com -Z = d e +Y o mais perto de frente_"""
        z = -d.normalized(); y = (frente_ - z * frente_.dot(z))
        if y.length < 1e-4:
            y = V((0, 1, 0)) - z * z.y
        y.normalize(); x = y.cross(z)
        return Matrix((x, y, z)).transposed()

    def _membro(s, A, alvo, l1, l2, polo, frente_ref):
        """dois ossos de A até alvo. devolve R1, junta, R2, ponta, esticada"""
        d = alvo - A; D = d.length; k = 1.0
        if D > (l1 + l2) * .999:
            k = min(1.35, D / ((l1 + l2) * .999)); D = min(D, (l1 + l2) * k * .999)
        a, b = l1 * k, l2 * k
        u = d.normalized(); D = max(D, abs(a - b) + .02)
        c = max(-1, min(1, (a * a + D * D - b * b) / (2 * a * D))); h = math.sqrt(1 - c * c)
        p = polo - u * polo.dot(u)
        if p.length < 1e-3:
            p = V((0, 0, -1)) - u * -u.z
        p.normalize()
        J = A + (u * c + p * h) * a; F = A + u * D
        f1 = -p if frente_ref is None else frente_ref
        R1 = s._eixo(J - A, f1); R2 = s._eixo(F - J, f1)
        return R1, J, R2, F, k

    def pose(s, p):
        """p: pos (V, centro do corpo), rot (Quaternion do corpo), tronco (Quaternion local), cabeca (Quaternion local ao tronco),
        maoE/maoD: dict(p=ponto do punho no mundo, polo=V, dedos=V, palma=V, fecha=0..1, polegar=0..1) ; peE/peD: dict(p=tornozelo, polo=V, rot=Quaternion)"""
        O = {}
        e = s.esc
        R0 = p['rot'].to_matrix(); C = p['pos']
        def loc(q): return V(q) * e
        O['quadril'] = (C + R0 @ loc(PIVO['quadril']), R0, 1)
        Rt = R0 @ p.get('tronco', Quaternion()).to_matrix(); Pt = C + R0 @ loc(PIVO['tronco'])
        O['tronco'] = (Pt, Rt, 1)
        def no_tronco(q): return Pt + Rt @ (loc(q) - loc(PIVO['tronco']))
        Rc = Rt @ p.get('cabeca', Quaternion()).to_matrix(); O['cabeca'] = (no_tronco(PIVO['cabeca']) + Rc @ V((0, 0, p.get('pescoco', 0))), Rc, 1)
        for l, sg in (('E', -1), ('D', 1)):
            m = p['mao' + l]
            q = V(PIVO['braco' + l]); q.x *= s.larg if abs(s.larg - 1) > .01 else 1; q += V((0, p.get('ombroF' + l, 0), p.get('ombro' + l, 0)))
            A = no_tronco(q)
            l1 = .589 * e; l2 = .661 * e
            polo = m.get('polo') or (Rt @ V((sg * 1.15, -.6, -.45)))
            R1, J, R2, F, k = s._membro(A, m['p'], l1, l2, polo, None)
            O['braco' + l] = (A, R1, k); O['ant' + l] = (J, R2, k)
            if m.get('dedos') is not None:
                Rm = s._eixo(m['dedos'], V((0, 1, 0)))
                if m.get('palma') is not None:
                    # palma = eixo x para dentro (E:+x, D:-x)
                    z = -m['dedos'].normalized(); x = m['palma'] * (1 if l == 'E' else -1); x = (x - z * x.dot(z)).normalized(); y = z.cross(x)
                    Rm = Matrix((x, y, z)).transposed()
                w = m.get('mix', 1.0)
                if w < 1:
                    Rm = R2.to_quaternion().slerp(Rm.to_quaternion(), w).to_matrix()
            else:
                Rm = R2 @ Euler((m.get('dobra', 0), 0, m.get('gira', 0))).to_matrix()
            O['mao' + l] = (F, Rm, 1)
            if s.dedos:
                f = m.get('fecha', .3); ab = m.get('abre', 0.0); s_in = 1 if l == 'E' else -1; an = m.get('ang')
                for i in range(4):
                    fi = f if i < 3 else m.get('polegar', f)
                    if i < 3:
                        o0 = V((s_in * .0, (-.235 + .235 * i), -.40)); a0 = math.radians(an[i][0] if an else 8 + 82 * fi + (i - 1) * 4 * (1 - fi)); a1 = math.radians(an[i][1] if an else 10 + 92 * fi)
                        Q0 = Quaternion((0, 1, 0), -s_in * a0) @ Quaternion((1, 0, 0), (i - 1) * .16 * ab); Q1 = Quaternion((0, 1, 0), -s_in * a1); c0 = -.21
                    else:
                        o0 = V((s_in * .14, .30, -.12)); Q0 = Quaternion((0, 0, 1), s_in * .1) @ Quaternion((1, 0, 0), .75 - .35 * fi) @ Quaternion((0, 1, 0), -s_in * math.radians(20 + 45 * fi)); Q1 = Quaternion((0, 1, 0), -s_in * math.radians(12 + 40 * fi)); c0 = -.19
                    if i == 3 and m.get('opoe', 0) > .01:      # segurando copo: o polegar fecha por trás, em oposição aos dedos
                        def op_(b): b = math.radians(b); z = -V((s_in * math.cos(b), .15, math.sin(b))).normalized(); y = (V((0, 1, 0)) - z * z.y).normalized(); x = y.cross(z); return Matrix((x, y, z)).transposed().to_quaternion()
                        w = m['opoe']; A0, A1 = op_(m['be'][0]), op_(m['be'][1]); q1 = (Q0 @ Q1).slerp(A1, w); Q0 = Q0.slerp(A0, w); Q1 = Q0.inverted() @ q1; o0 = o0.lerp(V((s_in * .14, .16, -.02)), w)
                    M0 = Rm @ Q0.to_matrix(); p0 = F + Rm @ (o0 * e); p1 = p0 + M0 @ V((0, 0, c0)) * e
                    O[f'dedo{l}{i}0'] = (p0, M0, 1); O[f'dedo{l}{i}1'] = (p1, M0 @ Q1.to_matrix(), 1)
            t = p['pe' + l]; H = C + R0 @ loc(PIVO['coxa' + l])
            polo = t.get('polo') or (R0 @ V((sg * .12, 1, 0)))
            R1, J, R2, F, k = s._membro(H, t['p'], .82 * e, .64 * e, polo, None)
            # nas pernas a frente é o lado do joelho
            R1 = R1 @ Matrix.Rotation(math.pi, 3, 'Z'); R2 = R2 @ Matrix.Rotation(math.pi, 3, 'Z')
            O['coxa' + l] = (H, R1, k); O['perna' + l] = (J, R2, k)
            O['pe' + l] = (F, t['rot'].to_matrix() if t.get('rot') is not None else R2, 1)
        return O


# ---------------------------------------------------------------- roupas e acessórios
def botas(b, couro, sola, metal, meia=None, bico=False, alta=False):
    for l in 'ED':
        L = b.L['pe' + l]
        L.caixa((0, .10, -.23), (.56, 1.02, .30), couro, b=.12); L.caixa((0, -.06, .02), (.54, .66, .46), couro, b=.12)
        L.caixa((0, .10, -.355), (.62, 1.10, .11), sola, b=.035)
        if bico:
            L.caixa((0, .50, -.24), (.585, .28, .27), metal, b=.1); L.caixa((0, -.41, -.27), (.58, .12, .2), metal, b=.03)
            for y in (-.2, .18): L.caixa((0, y, -.40), (.5, .2, .05), metal, b=.02)
        else:
            for i in range(3): L.tubo([(-.17, .22 + i * .1 - .06, .16 - i * .11), (0, .28 + i * .1, .17 - i * .11), (.17, .22 + i * .1 - .06, .16 - i * .11)], .022, material('cadarco', '#d9c48f', .8), 5)
        k = b.L['perna' + l]
        if meia: k.caixa((0, 0, -.40), (.545, .75, .16), meia, b=.05)
        if alta: k.caixa((0, 0, -.42), (.57, .77, .5), couro, b=.08); k.caixa((0, .02, -.24), (.6, .8, .08), metal, b=.03)


def bainha(b, k, mat, tam, c, bv=.06):
    b.L[k].caixa(c, tam, mat, b=bv)


def cabelo_mara(b):
    gr = material('cab_grisalho', '#a7a6a4', .55, var=.22, escala=2.2, padrao='madeira', cor2='#66666a', sujeira=.05, bump=.04, pu=6.0, pv=.06, forca=.8)
    L = Lote()
    def casco(u, v):
        t = 2 * math.pi * u; fr = max(0, math.sin(t)); bk = max(0, -math.sin(t))
        lim = -.02 + .36 * fr ** .5 + .05 * math.cos(t * 2) * fr - .30 * bk ** .5       # linha do cabelo
        zt = HZ + .085; z = zt - (zt - lim) * v ** 1.15
        k = math.sin(math.pi / 2 * min(1, v * 1.55 + .02)) ** .62 * (1.075 - .06 * max(0, v - .6) / .4)
        s_ = min(1, max(0, (z - HZ + .2) / .2)); k = max(k, 1 - .35 * (1 - math.sqrt(1 - s_ * s_)) + .065) if z <= HZ else max(k, .715 * math.sqrt(max(0, 1 - ((z - HZ) / .085) ** 2)))
        on = 1 + .022 * math.sin(t * 13 + 1.5 * math.sin(v * 3)) * min(1, v * 3)
        r = raio(t, k) * on
        return (r * math.cos(t), r * math.sin(t) * 1.01 - .02 * (1 - v), z + CZ + .012 * math.sin(t * 13) * v)
    L.grade(104, 18, casco, gr, uvs=.10)
    L.esfera((0, -.40, CZ + .62), .31, gr, 20, 12, (1.0, .95, .88)); L.tubo([(.20 * math.cos(t), -.30 + .16 * math.sin(t), CZ + .56) for t in np.linspace(0, 2 * math.pi, 15)[:-1]], .05, material('petroleo_pano', PALETA['petroleo'], .85, bump=.02), 7, True)
    for s in (-1, 1): L.tubo([(s * .50, .34, CZ + .30), (s * .585, .37, CZ + .08), (s * .60, .33, CZ - .12)], .035, gr, 6)
    L.cil((-.42, -.52, CZ + .56), (.42, -.33, CZ + .74), .022, material('madeira_clara', '#b08050', .6), 7)      # palito/lápis no coque
    # óculos apoiados na cabeça
    ar = material('oculos', '#6b3b1f', .3, var=.1, bump=0, coat=.7); vi = material('lente', '#cfe5e4', .05, var=0, sujeira=0, bump=0, alfa=.25)
    for s in (-1, 1):
        M = Tr(s * .235, .50, CZ + .56) @ Rx(-38)
        L.tubo([tuple(M @ V((.19 * math.cos(t) * (abs(math.cos(t)) ** -.15 if abs(math.cos(t)) > .1 else 1), 0, .15 * math.sin(t)))) for t in np.linspace(0, 2 * math.pi, 19)[:-1]], .028, ar, 7, True)
        L.torno([(1e-4, 0), (.17, 0)], vi, M @ Rx(-90) @ Matrix.Diagonal((1, .82, 1, 1)), 16, tampa=False)
        L.tubo([tuple(M @ V((s * .19, 0, .02))), (s * .60, .25, CZ + .50), (s * .63, -.10, CZ + .30)], .024, ar, 6)
    L.tubo([(-.06, .53, CZ + .575), (0, .55, CZ + .60), (.06, .53, CZ + .575)], .024, ar, 6)
    return L


def mara(col):
    pele = material('mara_pele', '#c98f6c', .55, var=.06, escala=1.4, bump=.015, sujeira=0, sss=.08, forca=.15)
    blusa = material('mara_blusa', '#e6d8bc', .85, var=.08, padrao='tecido', bump=.015, sujeira=.12, forca=.3); av = material('mara_avental', '#1f6468', .82, var=.16, escala=1.6, padrao='tecido', cor3='#4a3a2a', sujeira=.45, bump=.02, forca=.3)
    calca = material('mara_calca', '#3b3a3d', .85, padrao='tecido', bump=.015); couro = material('couro', '#5a3820', .55); met = material('cobre_novo', PALETA['cobre'], .3, 1); aco = material('aco_novo', '#b9bec4', .28, 1)
    b = Boneco('Mara', col, dict(pele=pele, tronco=blusa, quadril=calca, coxaE=calca, coxaD=calca, pernaE=calca, pernaD=calca, bracoE=blusa, bracoD=blusa), esc=.95, larg=.94)
    T = b.L['tronco']; Q = b.L['quadril']
    for l in 'ED': b.L['ant' + l].caixa((0, 0, .0), (.77, .92, .36), blusa, b=.08)          # manga dobrada
    T.caixa((0, .035, .50), (1.36, .86, .92), av, b=.06); T.caixa((0, .44, 1.0), (.86, .05, .52), av, b=.02)
    for s in (-1, 1): T.caixa((s * .36, .0, 1.44), (.13, .84, .05), av, b=.02); T.caixa((s * .36, .44, 1.33), (.13, .05, .2), av, b=.02); T.esfera((s * .36, .475, 1.21), .045, met, 10, 6, (1, .5, 1))
    T.caixa((0, .47, .62), (.62, .05, .34), av, b=.03); T.caixa((.12, .49, .82), (.07, .04, .22), material('lapis', '#e0a02c', .5), rot=(0, 8, 0), b=.02)
    for x, z, r in ((-.3, .36, .09), (.22, .2, .06), (.35, .5, .05)): T.torno([(1e-4, 0), (r, 0)], material('mancha', '#2b2119', .9, bump=0), Tr(x, .4685 if z < .45 else .4965, z) @ Rx(-90), 12, tampa=False)
    # saia do avental, cinto de ferramentas, mosquetão
    Q.caixa((0, .02, -.03), (1.36, .92, .40), av, b=.06)
    Q.caixa((0, 0, .17), (1.42, .97, .20), couro, b=.05); Q.caixa((0, .5, .17), (.30, .06, .26), met, b=.03)
    for x, w in ((-.52, .32), (.5, .34)): Q.caixa((x, .54, -.04), (w, .20, .36), couro, b=.05); Q.caixa((x, .65, .06), (w * .9, .03, .14), couro, b=.02)
    Q.cil((.44, .58, .0), (.42, .60, .46), .035, aco, 8); Q.caixa((.42, .60, .50), (.17, .07, .13), aco, b=.03); Q.cil((.58, .56, 0), (.60, .58, .36), .045, material('cabo_verm', '#a3341f', .5), 8)
    Q.tubo([(-.52 + .085 * math.cos(t), .62, .42 + .14 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 15)[:-1]], .028, aco, 7, True)
    for l in 'ED':
        s = -1 if l == 'E' else 1
        b.L['coxa' + l].caixa((s * .01, .39, -.40), (.60, .07, .86), av, b=.03)
    botas(b, couro, material('sola', '#1b1816', .9), met, bico=True, alta=True)
    cab_L = cabelo_mara(b)
    b.fecha(dict(pele=pele, sobr=material('sobr_cinza', '#77747a', .8, bump=.02), a=.118, b=.135, iris='#2d3a2c', labio='#8a4038', esp=.026, compr=.15, nar=pele))
    o = cab_L.objeto('Mara_cabelo', b.col, ang=50); o.parent = b.ob['cabeca']; b.extra['cabelo'] = o
    # marcas de expressão
    L = Lote(); r = material('mara_ruga', '#b57a5b', .7, bump=0)
    for s in (-1, 1):
        L.tubo([(s * .235, frente(.235) + .002, CZ - .11), (s * .275, frente(.275) + .002, CZ - .19), (s * .275, frente(.275) + .002, CZ - .27)], .009, r, 5)
        L.tubo([(s * .15, frente(.15) + .002, CZ - .085), (s * .22, frente(.22) + .002, CZ - .10), (s * .30, frente(.3) + .002, CZ - .08)], .007, r, 5)
        L.esfera((s * .32, frente(.32) - .030, CZ - .14), .115, material('mara_bochecha', '#cc8d6b', .55, var=.05, sss=.08, bump=0, sujeira=0), 16, 10, (1.0, .36, .72))
    o = L.objeto('Mara_marcas', b.col); o.parent = b.ob['cabeca']
    return b


def touca(L, mat, zf, zb, k=1.06, topo=.10, n=48):
    def f(u, v):
        t = 2 * math.pi * u; a = (math.sin(t) + 1) / 2; lim = zb + (zf - zb) * a; zt = HZ + topo
        return (*[raio(t, k * math.sin(math.pi / 2 * min(1, v * 1.45 + .01)) ** .55) * c for c in (math.cos(t), math.sin(t))], CZ + zt - (zt - lim) * v ** 1.3)
    L.grade(n, 14, f, mat, uvs=.1)


def figurante(col, nome, pele_c, camisa_c, calca_c, chapeu_tipo, esc=1.0, larg=1.0, colete=None, barba=None):
    pele = material(nome + '_pele', pele_c, .55, var=.05, bump=.01, sujeira=0, sss=.05, forca=.15); cam = material(nome + '_camisa', camisa_c, .85, padrao='tecido', bump=.015); cal = material(nome + '_calca', calca_c, .85, padrao='tecido', bump=.015)
    couro = material('couro', '#5a3820', .55); met = material('cobre_novo', PALETA['cobre'], .3, 1); aco = material('aco_novo', '#b9bec4', .28, 1)
    b = Boneco(nome, col, dict(pele=pele, tronco=cam, quadril=cal, coxaE=cal, coxaD=cal, pernaE=cal, pernaD=cal, bracoE=cam, bracoD=cam), esc=esc, larg=larg)
    Q = b.L['quadril']; T = b.L['tronco']
    Q.caixa((0, 0, .17), (1.46 * larg, .95, .18), couro, b=.05); Q.caixa((0, .5, .17), (.24, .06, .24), met, b=.03)
    Q.tubo([(.42 + .08 * math.cos(t), .55, .02 + .13 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 15)[:-1]], .026, aco, 7, True)
    if colete:
        cl = material(nome + '_colete', colete, .7, padrao='tecido', bump=.02, sujeira=.3)
        for s in (-1, 1): T.caixa((s * .43 * larg, .02, .72), (.60 * larg, .93, 1.30), cl, b=.06); T.caixa((s * .43, .49, .95), (.36, .03, .09), material('refletivo', '#f3e7c0', .3, emis=.25), b=.01)
    else:
        for s in (-1, 1): T.caixa((s * .38, 0, .75), (.10, .90, 1.40), couro, b=.02)
    botas(b, couro, material('sola', '#1b1816', .9), met, bico=True, alta=True)
    C = b.L['cabeca']
    if chapeu_tipo == 'boina':
        m = material(nome + '_boina', '#4a4038', .9, padrao='tecido', var=.2); C.esfera((0, .02, CZ + .52), .66, m, 22, 12, (1.02, 1.08, .36)); C.caixa((0, .60, CZ + .43), (.72, .36, .06), m, rot=(-12, 0, 0), b=.03)
    elif chapeu_tipo == 'capacete':
        m = material(nome + '_capac', '#d8973a', .35, var=.1, sujeira=.45, coat=.4, bump=.01); M = Tr(0, -.01, CZ + .33) @ Matrix.Diagonal((1, 1.06, 1, 1))
        C.torno([(.78, -.03), (.80, .0), (.66, .05), (.65, .16), (.60, .32), (.47, .47), (.27, .56), (1e-3, .59)], m, M, 32, tampa=False); C.torno([(.62, .04), (.78, -.035)], m, M, 32, tampa=False); C.caixa((0, 0, CZ + .88), (.14, .9, .10), m, b=.04)
        C.cil((0, .60, CZ + .55), (0, .78, CZ + .55), .11, met, 14); C.torno([(1e-4, 0), (.085, 0)], emissor('lampada_cap', '#ffe2a8', 6), Tr(0, .785, CZ + .55) @ Rx(-90), 14, tampa=False)
    elif chapeu_tipo == 'lenco':
        m = material(nome + '_lenco', '#c9813a', .85, padrao='tecido'); touca(C, m, .36, -.12, 1.06); C.esfera((0, -.63, CZ - .02), .12, m, 10, 7); C.caixa((.07, -.68, CZ - .2), (.12, .04, .34), m, rot=(8, 14, 0), b=.015)
    for l in 'ED': b.L['ant' + l].caixa((0, 0, -.04), (.77, .92, .34), cam, b=.08)
    if barba:
        m = material(nome + '_barba', barba, .9, var=.25, escala=4, bump=.05, padrao='madeira', cor2=tuple(x * .55 for x in cor(barba)[:3]) + (1,), pu=5, pv=.08)
        def f(u, v):
            t = math.pi * (-.04 + 1.08 * u); q = abs(2 * u - 1); topo_ = -.43 + .44 * q ** 2.6 ; base_ = -.70 + .22 * q ** 3
            w = math.sin(math.pi * min(1, v * 1.0)) ; k = 1.015 + .085 * w ** .6 - .22 * max(0, v - .7) / .3; r = raio(t, k) * (1 + .012 * math.sin(u * 60))
            return (r * math.cos(t), r * math.sin(t), CZ + topo_ + (base_ - topo_) * v)
        C.grade(56, 10, f, m, uvs=.1)
        for sg in (-1, 1): C.tubo([(sg * x, frente(x) + .045 - .02 * i / 5, CZ - .125 - .02 * i - .012 * (i > 3)) for i, x in enumerate((.005, .06, .12, .18, .24, .29))], .048, m, 7)
    b.fecha(dict(pele=pele, sobr=material(nome + '_sobr', barba or '#2a1c14', .85), a=.115, b=.135, esp=.030, compr=.15, nar=pele))
    return b


REPOUSO = dict(pos=V((0, 0, ALT_CHAO)), rot=Quaternion())


def pose_neutra(b, pos=V((0, 0, 0)), yaw=0.0):
    e = b.esc; R = Quaternion((0, 0, 1), rad(yaw)); C = V(pos) + V((0, 0, ALT_CHAO * e))
    f = lambda q: C + R @ (V(q) * e)
    return dict(pos=C, rot=R, maoE=dict(p=f((-1.12, .12, -.60))), maoD=dict(p=f((1.12, .12, -.60))), peE=dict(p=f((-.31, 0, -2.31)), rot=R), peD=dict(p=f((.31, 0, -2.31)), rot=R))


def aplica(b, O):
    for k, (p, R, z) in O.items():
        o = b.ob[k]; o.location = p; o.rotation_quaternion = R.to_quaternion() if isinstance(R, Matrix) else R; o.scale = (b.esc, b.esc, b.esc * z)


def aplica_rosto(R):
    for (o, c), v in R.items():
        if c[0] == '#':
            o.data.shape_keys.key_blocks[c[1:]].value = v
        else:
            setattr(o, c, v)
