# base.py: ferramentas de construção do UPTOWN (malhas em lote, materiais procedurais, névoa, textos).
import bpy, math, random
import numpy as np
from mathutils import Matrix, Vector, Quaternion, Euler

V = Vector
rad = math.radians


def limpar():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def colecao(nome, pai=None):
    c = bpy.data.collections.get(nome)
    if not c:
        c = bpy.data.collections.new(nome)
        (pai or bpy.context.scene.collection).children.link(c)
    return c


# ---------------------------------------------------------------- materiais
def cor(h):
    """'#rrggbb' sRGB -> linear rgba"""
    h = h.lstrip('#')
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c) + (1.0,)


PALETA = dict(cobre='#b5673a', cobre_esc='#7d4327', creme='#e9d9b6', petroleo='#1f5f63', petroleo_esc='#153f44',
              grafite='#34383f', grafite_esc='#1d2025', ambar='#ffb347', tijolo='#8c4a34', tijolo_esc='#5f3228',
              madeira='#7b5232', latao='#c79a4b', aco='#7b838a', vermelho='#c4261d')


class Nos:
    """atalho para montar nós"""
    def __init__(s, arvore):
        s.t = arvore

    def no(s, tipo, **k):
        n = s.t.nodes.new(tipo)
        ins = k.pop('ins', {})
        for a, b in k.items():
            setattr(n, a, b)
        for a, b in ins.items():
            s.liga(b, n.inputs[a])
        return n

    def liga(s, a, b):
        if isinstance(a, bpy.types.NodeSocket):
            s.t.links.new(a, b)
        else:
            b.default_value = a

    def mat(s, op, a, b=0.0, c=0.0, clamp=False):
        n = s.t.nodes.new('ShaderNodeMath')
        n.operation = op
        n.use_clamp = clamp
        s.liga(a, n.inputs[0]); s.liga(b, n.inputs[1]); s.liga(c, n.inputs[2])
        return n.outputs[0]

    def mix(s, f, a, b, modo='MIX'):
        n = s.t.nodes.new('ShaderNodeMix')
        n.data_type = 'RGBA'; n.blend_type = modo; n.clamp_factor = True
        s.liga(f, n.inputs[0]); s.liga(a, n.inputs[6]); s.liga(b, n.inputs[7])
        return n.outputs[2]

    def rampa(s, f, a, b, suave=True):
        n = s.t.nodes.new('ShaderNodeMapRange')
        n.interpolation_type = 'SMOOTHSTEP' if suave else 'LINEAR'
        s.liga(f, n.inputs[0]); n.inputs[1].default_value = a; n.inputs[2].default_value = b
        n.inputs[3].default_value = 0; n.inputs[4].default_value = 1
        return n.outputs[0]

    def ruido(s, vec, escala, det=3, rough=.55, dist=0):
        n = s.no('ShaderNodeTexNoise', ins={'Scale': escala, 'Detail': det, 'Roughness': rough, 'Distortion': dist})
        s.liga(vec, n.inputs['Vector'])
        return n.outputs[0]


def grupo_nevoa():
    g = bpy.data.node_groups.get('Nevoa')
    if g:
        return g
    g = bpy.data.node_groups.new('Nevoa', 'ShaderNodeTree')
    g.interface.new_socket('Shader', in_out='INPUT', socket_type='NodeSocketShader')
    g.interface.new_socket('Shader', in_out='OUTPUT', socket_type='NodeSocketShader')
    n = Nos(g)
    ent = n.no('NodeGroupInput'); sai = n.no('NodeGroupOutput')
    cam = n.no('ShaderNodeCameraData'); lp = n.no('ShaderNodeLightPath')
    d = n.mat('MAXIMUM', n.mat('SUBTRACT', cam.outputs['View Distance'], 14.0), 0.0)
    f = n.mat('SUBTRACT', 1.0, n.mat('EXPONENT', n.mat('DIVIDE', d, -430.0)))
    f = n.mat('MULTIPLY', n.mat('MULTIPLY', f, .9), lp.outputs['Is Camera Ray'])
    # cor da névoa: âmbar perto do horizonte do sol, violeta frio no alto
    geo = n.no('ShaderNodeNewGeometry')
    sep = n.no('ShaderNodeSeparateXYZ', ins={0: geo.outputs['Incoming']})
    alto = n.rampa(n.mat('MULTIPLY', sep.outputs[2], -1.0), -.05, .95)
    oeste = n.rampa(sep.outputs[0], -.6, .9)   # Incoming aponta para a câmera: +x = olhando para oeste
    c1 = n.mix(oeste, cor('#e3ab80'), cor('#ffcf92'))
    c = n.mix(alto, c1, cor('#d6a98c'))
    em = n.no('ShaderNodeEmission', ins={'Color': c, 'Strength': .72})
    mx = n.no('ShaderNodeMixShader', ins={0: f})
    g.links.new(ent.outputs[0], mx.inputs[1]); g.links.new(em.outputs[0], mx.inputs[2]); g.links.new(mx.outputs[0], sai.inputs[0])
    return g


def material(nome, base, rough=.6, metal=0.0, var=.18, escala=.7, bump=.12, sujeira=.35, padrao=None, cor2=None, cor3=None,
             emis=0.0, trans=0.0, alfa=None, pu=1.0, pv=1.0, spec=.5, coat=0.0, sss=0.0, nevoa=True, forca=.5, transl=0.0):
    """material procedural. padrao: tijolo, pedra, ondulado, listra, madeira, palha, camo, rocha, rebite, janela, tecido, chapa"""
    m = bpy.data.materials.get(nome)
    if m:
        return m
    m = bpy.data.materials.new(nome); m.diffuse_color = cor(base) if isinstance(base, str) else tuple(base[:3]) + (1,)   # cor da prévia rápida
    m.use_nodes = True
    t = m.node_tree
    t.nodes.clear()
    n = Nos(t)
    base = cor(base) if isinstance(base, str) else base
    cor2 = cor(cor2) if isinstance(cor2, str) else (cor2 or tuple(x * .55 for x in base[:3]) + (1,))
    cor3 = cor(cor3) if isinstance(cor3, str) else (cor3 or cor('#2a211b'))
    tc = n.no('ShaderNodeTexCoord')
    obj, uv = tc.outputs['Object'], tc.outputs['UV']
    suv = n.no('ShaderNodeSeparateXYZ', ins={0: uv})
    u, v = suv.outputs[0], suv.outputs[1]
    r1 = n.ruido(obj, escala, 4)
    c = base
    alt = None      # altura para o relevo
    rg = rough
    if padrao == 'tijolo':
        b = n.no('ShaderNodeTexBrick', offset=.5, ins={'Color1': base, 'Color2': cor2, 'Mortar': cor3, 'Scale': 1.0, 'Mortar Size': .022,
                                                     'Mortar Smooth': .25, 'Bias': -.1, 'Brick Width': 1.05 * pu, 'Row Height': .36 * pv})
        t.links.new(uv, b.inputs['Vector'])
        c = b.outputs[0]
        alt = n.mat('SUBTRACT', n.mat('MULTIPLY', r1, .3), b.outputs[1])
    elif padrao == 'pedra':
        d = n.no('ShaderNodeTexNoise', ins={'Scale': .9, 'Detail': 2.0}); t.links.new(uv, d.inputs['Vector'])
        w = n.no('ShaderNodeVectorMath', operation='ADD'); t.links.new(uv, w.inputs[0])
        s2 = n.no('ShaderNodeVectorMath', operation='SCALE', ins={'Scale': .18}); t.links.new(d.outputs[1], s2.inputs[0]); t.links.new(s2.outputs[0], w.inputs[1])
        b = n.no('ShaderNodeTexBrick', offset=.5, ins={'Color1': base, 'Color2': cor2, 'Mortar': cor3, 'Scale': 1.0, 'Mortar Size': .045,
                                                     'Mortar Smooth': .6, 'Bias': 0.0, 'Brick Width': 1.0 * pu, 'Row Height': .72 * pv})
        t.links.new(w.outputs[0], b.inputs['Vector'])
        c = b.outputs[0]
        alt = n.mat('SUBTRACT', n.mat('MULTIPLY', r1, .5), b.outputs[1])
        rg = n.mat('ADD', .32, n.mat('MULTIPLY', r1, .55))
    elif padrao == 'ondulado':
        alt = n.mat('SINE', n.mat('MULTIPLY', u, 2 * math.pi / (.34 * pu)))
        c = n.mix(n.rampa(alt, -1, -.2), cor2, base)
    elif padrao == 'listra':
        f = n.mat('GREATER_THAN', n.mat('FRACT', n.mat('DIVIDE', u, pu)), .5)
        c = n.mix(f, base, cor2)
        alt = n.ruido(obj, 14, 2)
    elif padrao == 'madeira':
        mp = n.no('ShaderNodeMapping', ins={'Scale': (1.2 * pu, 14.0 * pv, 1.0)}); t.links.new(uv, mp.inputs['Vector'])
        g = n.ruido(mp.outputs[0], 1.0, 4, .6, .6)
        c = n.mix(n.rampa(g, .3, .72), base, cor2)
        alt = g
    elif padrao == 'palha':
        a1 = n.mat('SINE', n.mat('MULTIPLY', u, 95 * pu)); a2 = n.mat('SINE', n.mat('MULTIPLY', v, 95 * pv))
        alt = n.mat('MULTIPLY', a1, a2)
        c = n.mix(n.rampa(alt, -.7, .5), cor2, base)
    elif padrao == 'camo':
        q = n.ruido(obj, 3.4 * pu, 3, .6, .8); q2 = n.ruido(obj, 6.5 * pu, 3, .6, 1.2)
        c = n.mix(n.mat('GREATER_THAN', q, .52), base, cor2)
        c = n.mix(n.mat('GREATER_THAN', q2, .59), c, cor3)
        alt = n.ruido(obj, 30, 2)
    elif padrao == 'rocha':
        q = n.ruido(obj, .09, 6, .62, .4); q2 = n.ruido(obj, .55, 6, .65)
        c = n.mix(n.rampa(q, .35, .65), base, cor2)
        c = n.mix(n.rampa(q2, .5, .75), c, cor3)
        alt = n.mat('ADD', n.mat('MULTIPLY', q, 3.0), q2)
    elif padrao == 'chapa':       # chapa de aço xadrez com emendas e rebites
        x = n.mat('FRACT', n.mat('MULTIPLY', n.mat('ADD', u, v), 1.9)); y = n.mat('FRACT', n.mat('MULTIPLY', n.mat('SUBTRACT', u, v), 1.9))
        a = n.mat('MULTIPLY', n.rampa(n.mat('ABSOLUTE', n.mat('SUBTRACT', x, .5)), .32, .22), n.rampa(n.mat('ABSOLUTE', n.mat('SUBTRACT', y, .5)), .2, .1))
        alt = a
        c = n.mix(a, base, tuple(min(1, x * 1.7) for x in base[:3]) + (1,))
    elif padrao == 'tecido':
        alt = n.mat('MULTIPLY', n.mat('SINE', n.mat('MULTIPLY', u, 210)), n.mat('SINE', n.mat('MULTIPLY', v, 210)))
    if var:
        k = n.mat('ADD', 1.0 - var, n.mat('MULTIPLY', r1, 2 * var))
        hs = n.no('ShaderNodeHueSaturation', ins={'Value': k}); n.liga(c, hs.inputs['Color'])
        oi = n.no('ShaderNodeObjectInfo')
        n.liga(n.mat('ADD', .49, n.mat('MULTIPLY', oi.outputs['Random'], .02)), hs.inputs['Hue'])
        c = hs.outputs[0]
    if sujeira:
        q = n.ruido(obj, escala * 2.7, 6, .7)
        c = n.mix(n.mat('MULTIPLY', n.rampa(q, .52, .78), sujeira), c, cor3)
        if not isinstance(rg, bpy.types.NodeSocket):
            rg = n.mat('ADD', rg, n.mat('MULTIPLY', n.mat('SUBTRACT', q, .5), .35), clamp=True)
    p = n.no('ShaderNodeBsdfPrincipled')
    n.liga(c, p.inputs['Base Color']); n.liga(rg, p.inputs['Roughness'])
    p.inputs['Metallic'].default_value = metal
    p.inputs['Specular IOR Level'].default_value = spec
    if coat:
        p.inputs['Coat Weight'].default_value = coat; p.inputs['Coat Roughness'].default_value = .15
    if sss:
        p.inputs['Subsurface Weight'].default_value = sss; p.inputs['Subsurface Radius'].default_value = (.12, .05, .03); p.inputs['Subsurface Scale'].default_value = .6
    if trans:
        p.inputs['Transmission Weight'].default_value = trans; p.inputs['IOR'].default_value = 1.3
    if emis:
        if padrao == 'janela':
            pass
        n.liga(c if not isinstance(c, tuple) else base, p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = emis
    if padrao == 'tecido':
        alt = n.mat('ADD', n.mat('MULTIPLY', alt, .22), n.mat('MULTIPLY', n.ruido(obj, 3.2, 3), 2.0)); bump = .03; forca = .5
    if alt is None and bump:
        alt = n.ruido(obj, escala * 9, 4)
    if bump:
        b = n.no('ShaderNodeBump', ins={'Strength': forca, 'Distance': bump, 'Height': alt})
        t.links.new(b.outputs[0], p.inputs['Normal'])
    sh = p.outputs[0]
    if transl:
        tl = n.no('ShaderNodeBsdfTranslucent'); n.liga(c, tl.inputs['Color']); mx = n.no('ShaderNodeMixShader', ins={0: transl}); t.links.new(sh, mx.inputs[1]); t.links.new(tl.outputs[0], mx.inputs[2]); sh = mx.outputs[0]
    if alfa is not None:
        tr = n.no('ShaderNodeBsdfTransparent'); mx = n.no('ShaderNodeMixShader', ins={0: alfa})
        t.links.new(tr.outputs[0], mx.inputs[1]); t.links.new(sh, mx.inputs[2]); sh = mx.outputs[0]
    o = n.no('ShaderNodeOutputMaterial')
    if nevoa:
        g = n.no('ShaderNodeGroup'); g.node_tree = grupo_nevoa()
        t.links.new(sh, g.inputs[0]); sh = g.outputs[0]
    t.links.new(sh, o.inputs[0])
    return m


def emissor(nome, c, forca, nevoa=True, variar=0.0):
    m = bpy.data.materials.get(nome)
    if m:
        return m
    m = bpy.data.materials.new(nome); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); n = Nos(t)
    c = cor(c) if isinstance(c, str) else c
    m.diffuse_color = tuple(c[:3]) + (1,)
    f = forca
    if variar:
        oi = n.no('ShaderNodeObjectInfo'); f = n.mat('MULTIPLY', forca, n.mat('ADD', 1 - variar, n.mat('MULTIPLY', oi.outputs['Random'], 2 * variar)))
    e = n.no('ShaderNodeEmission', ins={'Color': c, 'Strength': f}); o = n.no('ShaderNodeOutputMaterial'); sh = e.outputs[0]
    if nevoa:
        g = n.no('ShaderNodeGroup'); g.node_tree = grupo_nevoa(); t.links.new(sh, g.inputs[0]); sh = g.outputs[0]
    t.links.new(sh, o.inputs[0])
    return m


def janela_acesa(nome, quente, forca):
    """vidro com interior: cortina, claridade da lâmpada e vulto de móveis, sem modelar o interior"""
    m = bpy.data.materials.get(nome)
    if m:
        return m
    m = bpy.data.materials.new(nome); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); n = Nos(t)
    tc = n.no('ShaderNodeTexCoord'); oi = n.no('ShaderNodeObjectInfo')
    s = n.no('ShaderNodeSeparateXYZ', ins={0: tc.outputs['Object']})
    ond = n.mat('SINE', n.mat('ADD', n.mat('MULTIPLY', s.outputs[0], 17.0), n.mat('MULTIPLY', oi.outputs['Random'], 40.0)))
    borda = n.rampa(n.mat('ABSOLUTE', s.outputs[0]), .25, .6)
    fundo = n.mix(n.rampa(s.outputs[2], -1.4, .9), cor('#7a3a14'), cor(quente))
    c = n.mix(n.mat('MULTIPLY', borda, n.mat('ADD', .45, n.mat('MULTIPLY', ond, .25))), fundo, cor('#5a2c18'))
    f = n.mat('MULTIPLY', forca, n.mat('ADD', .45, n.mat('MULTIPLY', oi.outputs['Random'], .9)))
    e = n.no('ShaderNodeEmission', ins={'Color': c, 'Strength': f})
    gl = n.no('ShaderNodeBsdfGlossy', ins={'Color': (.9, .95, 1, 1), 'Roughness': .06})
    fr = n.no('ShaderNodeFresnel', ins={'IOR': 1.45})
    mx = n.no('ShaderNodeMixShader', ins={0: fr.outputs[0]}); t.links.new(e.outputs[0], mx.inputs[1]); t.links.new(gl.outputs[0], mx.inputs[2])
    g = n.no('ShaderNodeGroup'); g.node_tree = grupo_nevoa(); t.links.new(mx.outputs[0], g.inputs[0])
    o = n.no('ShaderNodeOutputMaterial'); t.links.new(g.outputs[0], o.inputs[0])
    return m


# ---------------------------------------------------------------- malhas em lote
def _molde_caixa():
    S = [(sx, sy, sz) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    idx = {}
    for i, s in enumerate(S):
        for a in range(3):
            idx[(s, a)] = i * 3 + a
    F = []
    for a in range(3):                          # faces grandes
        for sg in (-1, 1):
            o = [b for b in range(3) if b != a]
            q = []
            for p, r in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                s = [0, 0, 0]; s[a] = sg; s[o[0]] = p; s[o[1]] = r; q.append((tuple(s), a))
            F.append(q)
    for a in range(3):                          # chanfros
        o = [b for b in range(3) if b != a]
        for p in (-1, 1):
            for r in (-1, 1):
                s0 = [0, 0, 0]; s0[a] = -1; s0[o[0]] = p; s0[o[1]] = r; s1 = list(s0); s1[a] = 1
                F.append([(tuple(s0), o[0]), (tuple(s1), o[0]), (tuple(s1), o[1]), (tuple(s0), o[1])])
    for s in S:
        F.append([(s, 0), (s, 1), (s, 2)])
    P = np.zeros((24, 3));
    for (s, a), i in idx.items():
        for k in range(3):
            P[i, k] = s[k] * (1.0 if k == a else .8)
    out = []
    for q in F:
        ii = [idx[x] for x in q]
        c = P[ii].mean(0); nrm = np.cross(P[ii[1]] - P[ii[0]], P[ii[2]] - P[ii[0]])
        out.append(ii if nrm @ c > 0 else ii[::-1])
    SG = np.array([s for s in S for _ in range(3)], float); AX = np.array([a for _ in S for a in range(3)])
    return SG, AX, out


_SG, _AX, _FC = _molde_caixa()
_FQ = np.array([f for f in _FC if len(f) == 4]); _FT = np.array([f for f in _FC if len(f) == 3])


class Lote:
    """junta muitas peças numa malha só. M = referencial atual (Matrix 4x4)."""
    def __init__(s):
        s.v = []; s.q = []; s.t3 = []; s.mq = []; s.mt = []; s.n = 0; s.mats = []; s.M = Matrix(); s.uvq = []; s.uvt = []

    def _m(s, mat):
        if mat not in s.mats:
            s.mats.append(mat)
        return s.mats.index(mat)

    def add(s, P, Q, T, mat, M=None, uvq=None, uvt=None):
        """P (n,3) locais; Q quads; T triângulos"""
        P = np.asarray(P, float)
        MM = s.M @ M if M is not None else s.M
        A = np.array(MM)
        W = P @ A[:3, :3].T + A[:3, 3]
        i = s._m(mat)
        if len(Q):
            Q = np.asarray(Q, int); s.q.append(Q + s.n); s.mq.append(np.full(len(Q), i)); s.uvq.append(s._uv(P, Q) if uvq is None else np.asarray(uvq, float))
        if len(T):
            T = np.asarray(T, int); s.t3.append(T + s.n); s.mt.append(np.full(len(T), i)); s.uvt.append(s._uv(P, T) if uvt is None else np.asarray(uvt, float))
        s.v.append(W); s.n += len(P)

    @staticmethod
    def _uv(P, F):
        """projeção de caixa em unidades do mundo local"""
        A = P[F]
        n = np.abs(np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]))
        ax = n.argmax(1)
        uv = np.empty(A.shape[:2] + (2,))
        for a, (i, j) in ((0, (1, 2)), (1, (0, 2)), (2, (0, 1))):
            k = ax == a
            uv[k, :, 0] = A[k][:, :, i]; uv[k, :, 1] = A[k][:, :, j]
        return uv

    def caixa(s, c, tam, mat, rot=None, b=.05):
        h = np.array(tam, float) / 2
        b = min(b, h.min() * .8)
        P = _SG * (h - b)
        P[np.arange(24), _AX] = (_SG * h)[np.arange(24), _AX]
        R = Matrix()
        if rot is not None:
            R = (rot.to_matrix() if isinstance(rot, (Quaternion, Euler)) else Euler([rad(x) for x in rot]).to_matrix() if not isinstance(rot, Matrix) else rot).to_4x4()
        # UV na posição local antes de girar, para o padrão acompanhar a peça
        c0 = np.array(c, float)
        M = Matrix.Translation(c) @ R
        uq = s._uv(P + (c0 if rot is None else 0), _FQ); ut = s._uv(P + (c0 if rot is None else 0), _FT)
        s.add(P, _FQ, _FT, mat, M, uq, ut)

    def torno(s, perfil, mat, M=None, n=16, tampa=True, ang=360, sx=1, sy=1):
        """perfil [(raio, z)] girado em volta de z"""
        cheio = ang >= 360
        m = n if cheio else n + 1
        a = np.radians(np.linspace(0, ang, n + 1)[:m])
        P = np.concatenate([np.stack([r * np.cos(a) * sx, r * np.sin(a) * sy, np.full(m, z)], 1) for r, z in perfil])
        Q = []; UV = []
        k = len(perfil)
        d = [0]
        for i in range(1, k):
            d.append(d[-1] + math.hypot(perfil[i][0] - perfil[i - 1][0], perfil[i][1] - perfil[i - 1][1]))
        rm = max(r for r, _ in perfil)
        for i in range(k - 1):
            for j in range(n):
                j2 = (j + 1) % m if cheio else j + 1
                Q.append((i * m + j, i * m + j2, (i + 1) * m + j2, (i + 1) * m + j))
                u0, u1 = j / n * 2 * math.pi * rm, (j + 1) / n * 2 * math.pi * rm
                UV.append(((u0, d[i]), (u1, d[i]), (u1, d[i + 1]), (u0, d[i + 1])))
        T = []
        P = list(P)
        if tampa and cheio:
            for i, inv in ((0, True), (k - 1, False)):
                if perfil[i][0] > 1e-4:
                    P.append(np.array([0, 0, perfil[i][1]])); c = len(P) - 1
                    for j in range(n):
                        x, y = i * m + j, i * m + (j + 1) % m
                        T.append((c, y, x) if inv else (c, x, y))
        s.add(np.array(P), Q, T, mat, M, UV)

    def cil(s, a, b, r, mat, n=12, r2=None, ch=0.0):
        a, b = V(a), V(b); d = b - a; L = d.length
        M = Matrix.Translation(a) @ d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
        r2 = r if r2 is None else r2
        p = [(r - ch, 0), (r, ch), (r2, L - ch), (r2 - ch, L)] if ch else [(r, 0), (r2, L)]
        s.torno(p, mat, M, n)

    def tubo(s, pts, r, mat, n=8, fechado=False):
        pts = [V(p) for p in pts]
        k = len(pts); P = []; up = V((0, 0, 1)); ref = None
        for i, p in enumerate(pts):
            a = pts[(i - 1) % k] if (i or fechado) else p; b = pts[(i + 1) % k] if (i < k - 1 or fechado) else p
            d = (b - a).normalized()
            if ref is None:
                ref = d.cross(up if abs(d.z) < .95 else V((1, 0, 0))).normalized()
            ref = (ref - d * ref.dot(d)).normalized(); w = d.cross(ref)
            for j in range(n):
                t = 2 * math.pi * j / n; P.append(p + (ref * math.cos(t) + w * math.sin(t)) * r)
        Q = []
        for i in range(k if fechado else k - 1):
            i2 = (i + 1) % k
            for j in range(n):
                j2 = (j + 1) % n; Q.append((i * n + j, i * n + j2, i2 * n + j2, i2 * n + j))
        T = []
        if not fechado:
            for j in range(1, n - 1):
                T += [(0, j + 1, j), ((k - 1) * n, (k - 1) * n + j, (k - 1) * n + j + 1)]
        s.add(np.array([tuple(p) for p in P]), Q, T, mat)

    def cabo(s, a, b, r, mat, barriga=1.0, k=12, n=5):
        a, b = V(a), V(b)
        s.tubo([a.lerp(b, i / k) - V((0, 0, barriga * 4 * (i / k) * (1 - i / k))) for i in range(k + 1)], r, mat, n)

    def esfera(s, c, r, mat, n=14, m=9, esc=(1, 1, 1), M=None):
        p = [(r * math.sin(math.pi * i / m), -r * math.cos(math.pi * i / m)) for i in range(m + 1)]
        p[0] = (1e-5, p[0][1]); p[-1] = (1e-5, p[-1][1])
        MM = Matrix.Translation(c) @ (M or Matrix()) @ Matrix.Diagonal((*esc, 1))
        s.torno(p, mat, MM, n, tampa=False)

    def grade(s, nx, ny, f, mat, M=None, uvs=1.0):
        """superfície f(u,v)->(x,y,z), u e v de 0 a 1"""
        P = [f(i / nx, j / ny) for j in range(ny + 1) for i in range(nx + 1)]
        Q = []; UV = []
        for j in range(ny):
            for i in range(nx):
                a = j * (nx + 1) + i; Q.append((a, a + 1, a + nx + 2, a + nx + 1))
                UV.append(((i * uvs, j * uvs), ((i + 1) * uvs, j * uvs), ((i + 1) * uvs, (j + 1) * uvs), (i * uvs, (j + 1) * uvs)))
        s.add(np.array(P, float), Q, [], mat, M, UV)

    def malha(s, nome, ang=35):
        me = bpy.data.meshes.new(nome)
        v = np.concatenate(s.v)
        Q = np.concatenate(s.q) if s.q else np.zeros((0, 4), int); T = np.concatenate(s.t3) if s.t3 else np.zeros((0, 3), int)
        me.vertices.add(len(v)); me.vertices.foreach_set('co', v.astype(np.float32).ravel())
        loops = np.concatenate([Q.ravel(), T.ravel()]); me.loops.add(len(loops)); me.loops.foreach_set('vertex_index', loops.astype(np.int32))
        st = np.concatenate([np.arange(len(Q)) * 4, len(Q) * 4 + np.arange(len(T)) * 3]).astype(np.int32)
        me.polygons.add(len(st)); me.polygons.foreach_set('loop_start', st)
        mi = np.concatenate((s.mq or [np.zeros(0, int)]) + (s.mt or [np.zeros(0, int)])).astype(np.int32); me.polygons.foreach_set('material_index', mi)
        uv = np.concatenate([x.reshape(-1, 2) for x in s.uvq] + [x.reshape(-1, 2) for x in s.uvt]).astype(np.float32)
        l = me.uv_layers.new(name='UV'); l.uv.foreach_set('vector', uv.ravel())
        for m in s.mats:
            me.materials.append(m)
        me.update(calc_edges=True); me.validate()
        me.polygons.foreach_set('use_smooth', np.ones(len(me.polygons), bool))
        me.set_sharp_from_angle(angle=rad(ang))
        return me

    def objeto(s, nome, col, M=None, ang=35):
        o = bpy.data.objects.new(nome, s.malha(nome, ang)); col.objects.link(o)
        if M is not None:
            o.matrix_world = M
        return o


def inst(malha, col, M, nome=None):
    o = bpy.data.objects.new(nome or malha.name, malha); o.matrix_world = M; col.objects.link(o)
    return o


FONTES = {}


def texto(txt, tam, mat, col, M, fonte='ariblk.ttf', prof=.03, alinha='CENTER', nome=None, larg=None):
    """texto em relevo; origem no centro; plano local x (largura) e z (altura), olhando para -y"""
    if fonte not in FONTES:
        FONTES[fonte] = bpy.data.fonts.load('C:/Windows/Fonts/' + fonte)
    c = bpy.data.curves.new(nome or txt, 'FONT'); c.body = txt; c.font = FONTES[fonte]; c.size = tam; c.extrude = prof
    c.align_x = alinha; c.align_y = 'CENTER'; c.materials.append(mat); c.resolution_u = 3
    o = bpy.data.objects.new(nome or 'txt_' + txt[:12], c); col.objects.link(o)
    bpy.context.view_layer.update()
    esc = Matrix()
    if larg and o.dimensions.x > larg:
        esc = Matrix.Diagonal((larg / o.dimensions.x, 1, 1, 1))
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); nm = o.name
    bpy.data.objects.remove(o); bpy.data.curves.remove(c)
    o = bpy.data.objects.new(nm, me); col.objects.link(o)
    o.matrix_world = M @ Matrix.Rotation(rad(90), 4, 'X') @ esc
    return o


def Tr(x, y=None, z=None):
    return Matrix.Translation(x if y is None else (x, y, z))


def Rz(a):
    return Matrix.Rotation(rad(a), 4, 'Z')


def Rx(a):
    return Matrix.Rotation(rad(a), 4, 'X')


def Ry(a):
    return Matrix.Rotation(rad(a), 4, 'Y')
