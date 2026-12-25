# gt_core.py: motor de exportação da biblioteca UPTOWN (roda dentro do Blender 5.3, sem interface).
# Gerador do filme -> componentes -> atlas PBR assado -> GLB + manifesto JSON. Nunca lê nem grava os .blend dos filmes.
import json, math, os, sys, time
sys.dont_write_bytecode = True
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.normpath(os.path.join(AQUI, '..', '..')); sys.path[:0] = [os.path.join(AQUI, '..', 'film'), AQUI]
import bpy, bmesh
import numpy as np
from mathutils import Matrix, Vector
import base

V = Vector
MAX_TRI = 20000                         # limite por malha (create.roblox.com/docs/art/modeling/specifications, 18/12/2026)
_m0, _e0, _j0, _t0 = base.material, base.emissor, base.janela_acesa, base.texto


def _tag(m, tipo, **k):
    m['gt_tipo'] = tipo
    for a, b in k.items(): m[a] = b
    return m


def material(nome, cor_, *a, **k):
    k['nevoa'] = False; m = _m0(nome, cor_, *a, **k)
    return m if 'gt_tipo' in m else _tag(m, 'vidro' if k.get('alfa') is not None or k.get('trans') else 'opaco', gt_alfa=float(k.get('alfa') or (.35 if k.get('trans') else 1)), gt_emis=float(k.get('emis', 0)), gt_padrao=k.get('padrao') or '')


def emissor(nome, c, forca, *a, **k):
    k['nevoa'] = False; a = a[1:]; m = _e0(nome, c, forca, nevoa=False, variar=k.get('variar', 0)); return m if 'gt_tipo' in m else _tag(m, 'luz', gt_emis=float(forca))


def janela_acesa(nome, quente, forca):
    m = _j0(nome, quente, forca); m.diffuse_color = tuple(base.cor(quente)); return m if 'gt_tipo' in m else _tag(m, 'janela', gt_emis=float(forca))


def texto(txt, tam, mat, col, M, fonte='ariblk.ttf', *a, **k):
    o = _t0(txt, tam, mat, col, M, fonte, *a, **k); o['gt_texto'] = txt; o['gt_fonte'] = fonte; o['gt_tam'] = tam; return o


base.material, base.emissor, base.janela_acesa, base.texto = material, emissor, janela_acesa, texto      # antes de importar os cenários


def limpa():
    bpy.ops.wm.read_factory_settings(use_empty=True); base.FONTES.clear()
    for m in list(sys.modules.values()):
        for n in ('LUZ', 'VIRA', 'LUZ_LOJA'):
            q = getattr(m, n, None) if getattr(m, '__file__', None) and 'film' in str(getattr(m, '__file__', '')) else None
            if isinstance(q, list): q.clear()
    s = bpy.context.scene; s.render.engine = 'CYCLES'; pr = bpy.context.preferences.addons['cycles'].preferences
    try:
        pr.compute_device_type = 'OPTIX'; pr.get_devices(); ok = False
        for d in pr.devices: d.use = d.type == 'OPTIX'; ok |= d.use
        s.cycles.device = 'GPU' if ok else 'CPU'
    except Exception: s.cycles.device = 'CPU'
    w = bpy.data.worlds.new('W'); s.world = w; w.light_settings.distance = .8
    c = bpy.data.collections.new('ATIVO'); s.collection.children.link(c); return c


def ativa(o, *mais):
    bpy.context.view_layer.update()
    for q in bpy.context.view_layer.objects:
        if q: q.select_set(False)
    for q in (o, *mais): q.select_set(True)
    bpy.context.view_layer.objects.active = o


def tris(me): return sum(len(p.vertices) - 2 for p in me.polygons)


# ---------------------------------------------------------------- reunir peças
def familia(o, fora): r = [o]; [r.extend(familia(c, fora)) for c in o.children if c not in fora]; return r


def malha_final(o, A, dg):
    """malha avaliada (chaves de forma incluídas), já no referencial do ativo"""
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg); M = A @ o.matrix_world; me.transform(M)
    if M.determinant() < 0: me.flip_normals()
    return me


def solta_partes(o, teste, nomes, col):
    """separa ilhas soltas de uma malha: teste(centro, tamanho) -> índice em nomes ou None (fica). Devolve {nome: objeto}"""
    me = o.data; n = len(me.vertices); co = np.empty(n * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3); pai = np.arange(n)
    def raiz(i):
        while pai[i] != i: pai[i] = pai[pai[i]]; i = pai[i]
        return i
    for e in me.edges: a, b = raiz(e.vertices[0]), raiz(e.vertices[1]); pai[a] = b
    r = np.array([raiz(i) for i in range(n)]); alvo = {}
    for k in np.unique(r):
        P = co[r == k]; q = teste(V((P.min(0) + P.max(0)) / 2), V(P.max(0) - P.min(0))); alvo[k] = -1 if q is None else q
    dono = np.array([alvo[k] for k in r]); out = {}
    for i, nm in enumerate(nomes):
        if not (dono == i).any(): raise RuntimeError(f'parte sem geometria: {nm}')
        c = o.copy(); c.data = me.copy(); c.name = nm; col.objects.link(c); c.parent = None; c.matrix_world = o.matrix_world; b = bmesh.new(); b.from_mesh(c.data); b.verts.ensure_lookup_table(); bmesh.ops.delete(b, geom=[b.verts[j] for j in np.nonzero(dono != i)[0]], context='VERTS'); b.to_mesh(c.data); b.free(); out[nm] = c
    b = bmesh.new(); b.from_mesh(me); b.verts.ensure_lookup_table(); bmesh.ops.delete(b, geom=[b.verts[j] for j in np.nonzero(dono >= 0)[0]], context='VERTS'); b.to_mesh(me); b.free(); return out


def recorta(me, manter):
    """apaga as faces que não estão em 'manter' (booleanos)"""
    b = bmesh.new(); b.from_mesh(me); b.faces.ensure_lookup_table(); bmesh.ops.delete(b, geom=[f for f, k in zip(b.faces, manter) if not k], context='FACES'); b.to_mesh(me); b.free()


def bordas_abertas(me):
    n = len(me.vertices); co = np.empty(n * 3); me.vertices.foreach_get('co', co); _, inv = np.unique(np.round(co.reshape(-1, 3), 4), axis=0, return_inverse=True); inv = inv.ravel(); c = {}
    for p in me.polygons:
        q = [inv[i] for i in p.vertices]
        for a, b in zip(q, q[1:] + q[:1]):
            if a != b: k = (min(a, b), max(a, b)); c[k] = c.get(k, 0) + 1
    return sum(1 for v in c.values() if v % 2)


# ---------------------------------------------------------------- atlas
def ilhas(me, uvn):
    """ilhas do UV: lista de índices de face"""
    l = me.uv_layers[uvn]; uv = np.empty(len(me.loops) * 2); l.uv.foreach_get('vector', uv); uv = np.round(uv.reshape(-1, 2), 5); viz = {}; pai = list(range(len(me.polygons)))
    def raiz(i):
        while pai[i] != i: pai[i] = pai[pai[i]]; i = pai[i]
        return i
    for p in me.polygons:
        li = list(p.loop_indices)
        for a, b in zip(li, li[1:] + li[:1]):
            k = frozenset(((me.loops[a].vertex_index, *uv[a]), (me.loops[b].vertex_index, *uv[b])))
            if k in viz: pai[raiz(p.index)] = raiz(viz[k])
            else: viz[k] = p.index
    g = {}; [g.setdefault(raiz(i), []).append(i) for i in range(len(pai))]; return list(g.values())


def plano_letreiro(me, t, cid):
    """distância do plano que recebe a tinta: o mais à frente, até a face do próprio letreiro, que cubra metade da área do texto"""
    alvo = (t['x1'] - t['x0']) * (t['y1'] - t['y0']); C = []
    for p in me.polygons:
        if cid[p.index].value != t['comp'] or V(p.normal).dot(t['n']) < .8: continue
        P = [t['inv'] @ me.vertices[i].co for i in p.vertices]; d = sum(q.z for q in P) / len(P) * t['esc']
        if d > .02 or d < -.13: continue
        xa, xb, ya, yb = min(q.x for q in P), max(q.x for q in P), min(q.y for q in P), max(q.y for q in P); bb = max(1e-9, (xb - xa) * (yb - ya)); e = max(0, min(xb, t['x1']) - max(xa, t['x0'])) * max(0, min(yb, t['y1']) - max(ya, t['y0']))
        ar = abs(sum(P[i].x * P[(i + 1) % len(P)].y - P[(i + 1) % len(P)].x * P[i].y for i in range(len(P)))) / 2
        if e > 0: C.append((d, e * min(1, ar / bb)))
    if not C: return None
    soma = lambda d0: sum(a for d, a in C if abs(d - d0) < .010); melhor = max(C, key=lambda c: soma(c[0]))[0]
    for d, _ in sorted(C, reverse=True):
        if soma(d) > .5 * alvo: return d
    return melhor


def soltas(me):
    """rótulo da peça solta de cada face"""
    n = len(me.vertices); e = np.empty(len(me.edges) * 2, np.int32); me.edges.foreach_get('vertices', e); a, b = e.reshape(-1, 2).T; lab = np.arange(n)
    while True:
        m = np.minimum(lab[a], lab[b]); novo = lab.copy(); np.minimum.at(novo, a, m); np.minimum.at(novo, b, m); novo = novo[novo]
        if (novo == lab).all(): break
        lab = novo
    ls = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get('loop_start', ls); lv = np.empty(len(me.loops), np.int32); me.loops.foreach_get('vertex_index', lv); return lab, lab[lv[ls]]


def arruma(me, cid):
    """1) vira para fora as peças com faces invertidas (o Roblox não desenha o verso); 2) afasta de leve peças soltas que dividem o mesmo plano. Devolve os componentes que têm folha visível dos dois lados"""
    from mathutils.bvhtree import BVHTree
    lv, lf = soltas(me); nc = np.empty(len(me.loops), np.int32); me.loops.foreach_get('edge_index', nc); usos = np.bincount(nc, minlength=len(me.edges)); ev = np.empty(len(me.edges) * 2, np.int32); me.edges.foreach_get('vertices', ev); aberta = np.unique(lv[ev.reshape(-1, 2)[usos != 2, 0]]); me.calc_loop_triangles(); T = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get('vertices', T); T = T.reshape(-1, 3); co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
    ab = set(aberta.tolist()); ids, inv = np.unique(lv, return_inverse=True); vol = np.zeros(len(ids)); lo = np.full((len(ids), 3), 1e9); hi = -lo; np.minimum.at(lo, inv, co); np.maximum.at(hi, inv, co); meio = (lo + hi) / 2; q = co - meio[inv]; v = np.einsum('ij,ij->i', q[T[:, 0]], np.cross(q[T[:, 1]], q[T[:, 2]])) / 6; np.add.at(vol, inv[T[:, 0]], v); pos = {k: i for i, k in enumerate(ids.tolist())}
    vs = [V(c) for c in co]; bv = BVHTree.FromPolygons(vs, [tuple(p.vertices) for p in me.polygons]); g = np.random.default_rng(5); D_ = g.normal(size=(14, 3)); D_ = [V(d).normalized() for d in D_]; FV = {}; vira, duplo = set(), {}
    for p in me.polygons:
        k = int(lf[p.index])
        if k not in ab: continue
        n, c = V(p.normal), V(p.center); r = [0, 0]
        for lado, m in ((0, n), (1, -n)):
            for d in D_: r[lado] += bv.ray_cast(c + m * 2e-3, (d + m * 1.02).normalized())[0] is None
        F = FV.setdefault(k, [0, 0, 0, cid[p.index].value]); F[0] += r[0] * p.area; F[1] += r[1] * p.area; F[2] += p.area * (n.y + .6 * n.z)
    for k in ids.tolist():
        if k not in ab: vol[pos[k]] < 0 and vira.add(k)
        elif k in FV:
            f, b, h, c = FV[k]; f, b = max(f, 1e-9), max(b, 1e-9)
            if b > 1.6 * f or (b > f / 1.6 and h < 0): vira.add(k); f, b = b, f
            if b > .08 * f: duplo[c] = True
    if vira: bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); [bm.faces[i].normal_flip() for i in np.nonzero(np.isin(lf, list(vira)))[0]]; bm.to_mesh(me); bm.free()
    ordem = np.arange(len(ids)) % 7; tam = np.maximum(hi - lo, 1e-4); d = (ordem * .0007)[:, None] / tam; co2 = co + q * np.minimum(d, .02)[inv]; me.vertices.foreach_set('co', co2.ravel()); me.update(); return set(duplo), len(vira)


def escondidas(me):
    """faces enterradas dentro de outras peças: continuam na malha (que segue fechada), mas quase não gastam textura"""
    from mathutils.bvhtree import BVHTree
    vs = [v.co.copy() for v in me.vertices]; bv = BVHTree.FromPolygons(vs, [tuple(p.vertices) for p in me.polygons]); random_ = np.random.default_rng(3); D_ = random_.normal(size=(18, 3)); D_ /= np.linalg.norm(D_, axis=1)[:, None]; D_ = [V(d) for d in D_]; h = np.zeros(len(me.polygons), bool)
    for p in me.polygons:
        n, c = V(p.normal), V(p.center); pts = [c] + [c.lerp(vs[i], .8) for i in p.vertices]; vis = False
        for q in pts:
            o = q + n * 2e-3
            for d in D_:
                d2 = (d + n * 1.02).normalized()
                if bv.ray_cast(o, d2, 1.5)[0] is None: vis = True; break
            if vis: break
        h[p.index] = not vis
    return h


def abre_uv(o, tex, rot, peso):
    me = o.data; velho = me.uv_layers[0].name; novo = me.uv_layers.new(name='Atlas'); me.uv_layers[velho].active_render = True; me.uv_layers.active = novo; ativa(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.context.tool_settings.use_uv_select_sync = False
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0, area_weight=0, correct_aspect=True, scale_to_bounds=False); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    marc = np.zeros(len(me.polygons)); cid = me.attributes['gt_comp'].data; esc = escondidas(me)
    for t in rot:                        # as faces com letreiro ganham mais textura
        if t.get('curvo'): t['d'], t['tol'] = -t['curvo'] / 2, t['curvo'] / 2 + .012          # letra em lata ou copo: projeta na profundidade toda da curva
        else: t['d'] = plano_letreiro(me, t, cid)
        if t['d'] is None: continue
        for p in me.polygons:
            if cid[p.index].value != t['comp'] or V(p.normal).dot(t['n']) < .8: continue
            P = [t['inv'] @ me.vertices[i].co for i in p.vertices]
            if abs(sum(q.z for q in P) / len(P) * t['esc'] - t['d']) > t.get('tol', .012): continue
            if max(q.x for q in P) < t['x0'] or min(q.x for q in P) > t['x1'] or max(q.y for q in P) < t['y0'] or min(q.y for q in P) > t['y1']: continue
            marc[p.index] = max(marc[p.index], t['peso'])
    l = me.uv_layers['Atlas']; uv = np.empty(len(me.loops) * 2); l.uv.foreach_get('vector', uv); uv = uv.reshape(-1, 2)
    for g in ilhas(me, 'Atlas'):
        k = max(marc[i] for i in g) or 1.0
        if esc[g].all(): k = .12
        if peso: k *= peso(cid[g[0]].value)
        if k != 1: li = [j for i in g for j in me.polygons[i].loop_indices]; c = uv[li].mean(0); uv[li] = c + (uv[li] - c) * k
    l.uv.foreach_set('vector', uv.ravel()); fino = len(me.polygons) < 5000
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
    if fino: bpy.ops.uv.pack_islands(rotate=True, rotate_method='AXIS_ALIGNED', scale=True, margin_method='ADD', margin=1.5 / tex, shape_method='CONCAVE')
    else: bpy.ops.uv.pack_islands(rotate=True, rotate_method='AXIS_ALIGNED', scale=True, margin_method='FRACTION', margin=3.0 / tex, shape_method='AABB')
    bpy.ops.object.mode_set(mode='OBJECT'); me.uv_layers.active = me.uv_layers['Atlas']; me.uv_layers[velho].active_render = True; return esc


def prepara_mat(m):
    """guarda de onde sai cada canal e deixa um nó de emissão pronto para assar"""
    t = m.node_tree; p = next((n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'), None); e = t.nodes.new('ShaderNodeEmission'); im = t.nodes.new('ShaderNodeTexImage'); a = t.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'gt_pos'; a.attribute_type = 'GEOMETRY'; out = next(n for n in t.nodes if n.type == 'OUTPUT_MATERIAL'); t.nodes.active = im; im.select = True
    canal = lambda nm: (p.inputs[nm].links[0].from_socket if p.inputs[nm].links else (tuple(p.inputs[nm].default_value) if nm == 'Base Color' else p.inputs[nm].default_value)) if p else None
    if p: d = dict(cor=canal('Base Color'), rug=canal('Roughness'), met=canal('Metallic'))
    else: q = next(n for n in t.nodes if n.type == 'EMISSION' and n != e); d = dict(cor=q.inputs['Color'].links[0].from_socket if q.inputs['Color'].links else tuple(q.inputs['Color'].default_value), rug=.25, met=0.0)
    d.update(pos=a.outputs['Vector'], t=t, e=e, im=im, out=out, sh=(p.outputs[0] if p else e.outputs[0])); return d


def assa(o, tex, prep, com_pos):
    s = bpy.context.scene; s.cycles.use_denoising = False; s.render.bake.margin = 0; s.render.bake.use_clear = True; R = {}
    def alvo(nome): i = bpy.data.images.new(nome, tex, tex, alpha=True, float_buffer=True); i.colorspace_settings.name = 'Non-Color'; i.generated_color = (0, 0, 0, 0); [setattr(d['im'], 'image', i) for d in prep]; return i
    def le(i): a = np.empty(tex * tex * 4, np.float32); i.pixels.foreach_get(a); bpy.data.images.remove(i); return a.reshape(tex, tex, 4)
    ativa(o)
    for c in ['cor', 'rug', 'met'] + (['pos'] if com_pos else []):
        for d in prep:
            x = d[c]; inp = d['e'].inputs['Color']; [d['t'].links.remove(l) for l in list(inp.links)]
            if isinstance(x, bpy.types.NodeSocket): d['t'].links.new(x, inp)
            else: inp.default_value = tuple(x)[:3] + (1,) if hasattr(x, '__len__') else (x, x, x, 1)
            d['e'].inputs['Strength'].default_value = 1; d['t'].links.new(d['e'].outputs[0], d['out'].inputs[0])
        i = alvo(c); s.cycles.samples = 1 if c == 'pos' else 16; bpy.ops.object.bake(type='EMIT', margin=0, use_clear=True, uv_layer='Atlas'); R[c] = le(i)
    for d in prep: d['t'].links.new(d['sh'], d['out'].inputs[0])
    i = alvo('nrm'); s.cycles.samples = 16; bpy.ops.object.bake(type='NORMAL', normal_space='TANGENT', margin=0, use_clear=True, uv_layer='Atlas'); R['nrm'] = le(i)
    i = alvo('ao'); s.cycles.samples = 96; bpy.ops.object.bake(type='AO', margin=0, use_clear=True, uv_layer='Atlas'); R['ao'] = le(i); return R


def dilata(a, m, n=10):
    """estende as bordas das ilhas para o vizinho vazio"""
    a = a.copy(); m = m.copy()
    for _ in range(n):
        if m.all(): break
        s = np.zeros_like(a); c = np.zeros(m.shape, np.float32)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            mm = np.roll(m, (dy, dx), (0, 1)); s += np.roll(a, (dy, dx), (0, 1)) * mm[..., None]; c += mm
        q = ~m & (c > 0); a[q] = s[q] / c[q][:, None]; m |= q
    a[~m] = a[m].mean(0) if m.any() else 0; return a


def srgb(x): x = np.clip(x, 0, 1); return np.where(x <= .0031308, x * 12.92, 1.055 * np.maximum(x, 1e-9) ** (1 / 2.4) - .055)


def grava(a, cam, fmt='JPEG', q=92, dados=False):
    h, w = a.shape[:2]; i = bpy.data.images.new(os.path.basename(cam), w, h, alpha=False); i.colorspace_settings.name = 'Non-Color' if dados else 'sRGB'; b = np.ones((h, w, 4), np.float32); b[..., :3] = np.clip(a[..., :3], 0, 1); i.pixels.foreach_set(b.ravel()); i.file_format = fmt; i.filepath_raw = cam; i.save(filepath=cam, quality=q) if fmt == 'JPEG' else i.save(filepath=cam); bpy.data.images.remove(i); return cam


# ---------------------------------------------------------------- letreiros: o relevo 3D do filme vira tinta na textura
def letreiro(o, A, comp):
    me = o.data; M = A @ o.matrix_world; n = len(me.vertices); co = np.empty(n * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3); T = []
    for p in me.polygons:
        if p.normal.z > .9: v = list(p.vertices); T += [(v[0], v[i], v[i + 1]) for i in range(1, len(v) - 1)]
    P = co[:, :2]; x0, y0 = P.min(0); x1, y1 = P.max(0); pw, ph = max(x1 - x0, 1e-4), max(y1 - y0, 1e-4); S = min(1400 / pw, 500 / ph); W, H = int(pw * S) + 5, int(ph * S) + 5; mk = np.zeros((H, W), bool)
    for t in T:
        q = (P[list(t)] - (x0, y0)) * S + 2; a, b = np.floor(q.min(0)).astype(int), np.ceil(q.max(0)).astype(int) + 1; X, Y = np.meshgrid(np.arange(a[0], b[0]) + .5, np.arange(a[1], b[1]) + .5); d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
        if abs(d) < 1e-9: continue
        u = ((q[1, 1] - q[2, 1]) * (X - q[2, 0]) + (q[2, 0] - q[1, 0]) * (Y - q[2, 1])) / d; v = ((q[2, 1] - q[0, 1]) * (X - q[2, 0]) + (q[0, 0] - q[2, 0]) * (Y - q[2, 1])) / d; ok = (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6); mk[a[1]:b[1], a[0]:b[0]] |= ok[:max(0, H - a[1]), :max(0, W - a[0])]
    I = np.pad(mk.astype(np.float64), ((1, 0), (1, 0))).cumsum(0).cumsum(1); nz = (M.to_3x3() @ V((0, 0, 1))); mt = me.materials[0]; altura = (M.to_3x3() @ V((0, ph, 0))).length
    return dict(txt=o['gt_texto'], fonte=o['gt_fonte'], comp=comp, inv=M.inverted(), n=nz.normalized(), esc=nz.length, x0=x0, x1=x1, y0=y0, y1=y1, S=S, I=I, W=W, H=H, cor=tuple(mt.diffuse_color)[:3] if mt.get('gt_tipo') != 'luz' else tuple(mt.diffuse_color)[:3], emis=float(mt.get('gt_emis', 0)), alt=altura, peso=min(3.0, max(1.3, .55 / max(altura, .05))), obj=o)


def pinta(rot, R, m, cnorm, cid, com_px):
    """projeta cada letreiro nos texels da face logo atrás dele. Devolve a máscara de letra (0..1) e a cobertura de cada um"""
    tinta = np.zeros(m.shape, np.float32); ys, xs = np.nonzero(m); P = R['pos'][ys, xs, :3]; C = cid[ys, xs]; N = cnorm[ys, xs]; cob = []
    for t in rot:
        iv = np.array(t['inv']); q = P @ iv[:3, :3].T + iv[:3, 3]; ok = (C == t['comp']) & (N @ np.array(t['n']) > .7) & (np.abs(q[:, 2] * t['esc'] - (t['d'] if t['d'] is not None else 99)) < t.get('tol', .012)) & (q[:, 0] > t['x0']) & (q[:, 0] < t['x1']) & (q[:, 1] > t['y0']) & (q[:, 1] < t['y1'])
        if not ok.any(): cob.append(0.0); continue
        px = (q[ok, :2] - (t['x0'], t['y0'])) * t['S'] + 2; meio = max(.5, com_px * t['S'] / 2 / max(1e-6, math.sqrt(abs(Matrix(iv.tolist()).inverted().to_3x3().determinant()) / t['esc'])) if t['esc'] else .5)
        g = lambda v, k: np.clip(np.round(v).astype(int), 0, k); a, b, c, d = g(px[:, 0] - meio, t['W']), g(px[:, 0] + meio, t['W']), g(px[:, 1] - meio, t['H']), g(px[:, 1] + meio, t['H']); ar = np.maximum(1, (b - a) * (d - c)); f = (t['I'][d, b] - t['I'][c, b] - t['I'][d, a] + t['I'][c, a]) / ar; f = np.clip((f - .5) * 1.25 + .5, 0, 1)
        yy, xx = ys[ok], xs[ok]; R['cor'][yy, xx, :3] = R['cor'][yy, xx, :3] * (1 - f[:, None]) + np.array(t['cor']) * f[:, None]; R['rug'][yy, xx, :3] = R['rug'][yy, xx, :3] * (1 - f[:, None]) + .72 * f[:, None]; R['met'][yy, xx, :3] *= 1 - f[:, None]; tinta[yy, xx] = np.maximum(tinta[yy, xx], f * (t['emis'] > 0))
        gx, gy = 24, 8; H_, _, _ = np.histogram2d(px[:, 0], px[:, 1], (gx, gy), ((0, t['W']), (0, t['H']))); cob.append(float((H_ > 0).mean()))
    return tinta, cob


def raster_id(me, tex):
    """componente e normal da face em cada texel do atlas"""
    uv = np.empty(len(me.loops) * 2); me.uv_layers['Atlas'].uv.foreach_get('vector', uv); uv = uv.reshape(-1, 2) * tex; cid = np.full((tex, tex), -1, np.int32); nm = np.zeros((tex, tex, 3), np.float32); at = me.attributes['gt_comp'].data
    for p in me.polygons:
        li = list(p.loop_indices); k = at[p.index].value; n = tuple(p.normal)
        for i in range(1, len(li) - 1):
            q = uv[[li[0], li[i], li[i + 1]]]; a, b = np.floor(q.min(0) - .5).astype(int), np.ceil(q.max(0) + .5).astype(int); a = np.maximum(a, 0); b = np.minimum(b, tex); d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
            if abs(d) < 1e-9 or (b <= a).any(): continue
            X, Y = np.meshgrid(np.arange(a[0], b[0]) + .5, np.arange(a[1], b[1]) + .5); u = ((q[1, 1] - q[2, 1]) * (X - q[2, 0]) + (q[2, 0] - q[1, 0]) * (Y - q[2, 1])) / d; v = ((q[2, 1] - q[0, 1]) * (X - q[2, 0]) + (q[0, 0] - q[2, 0]) * (Y - q[2, 1])) / d; e = 1.2 / max(1.0, math.sqrt(abs(d))); ok = (u >= -e) & (v >= -e) & (u + v <= 1 + e); s = cid[a[1]:b[1], a[0]:b[0]]; s[ok] = k; nm[a[1]:b[1], a[0]:b[0]][ok] = n
    return cid, nm


# ---------------------------------------------------------------- montagem do ativo
rbx = lambda v: [round(float(v[0]), 4), round(float(v[2]), 4), round(float(-v[1]), 4)]       # Blender (x, y, z) -> Roblox (x, z, -y)
FRENTE = {'-y': 180, '+y': 0, '-x': -90, '+x': 90}


def material_atlas(nome, cams):
    m = bpy.data.materials.new(nome); m.use_nodes = True; t = m.node_tree; p = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); im = {}
    for k, c in cams.items():
        n = t.nodes.new('ShaderNodeTexImage'); i = bpy.data.images.load(c); i.colorspace_settings.name = 'sRGB' if k in ('cor', 'emi') else 'Non-Color'; n.image = i; im[k] = n
    t.links.new(im['cor'].outputs[0], p.inputs['Base Color']); s = t.nodes.new('ShaderNodeSeparateColor'); t.links.new(im['orm'].outputs[0], s.inputs[0]); t.links.new(s.outputs[1], p.inputs['Roughness']); t.links.new(s.outputs[2], p.inputs['Metallic']); q = t.nodes.new('ShaderNodeNormalMap'); t.links.new(im['nrm'].outputs[0], q.inputs['Color']); t.links.new(q.outputs[0], p.inputs['Normal'])
    if 'emi' in im: t.links.new(im['emi'].outputs[0], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = 1
    return m


def material_liso(nome, src):
    m = bpy.data.materials.new(nome); m.use_nodes = True; p = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); c = tuple(src.diffuse_color)[:3]; p.inputs['Base Color'].default_value = (*c, 1); p0 = next((n for n in src.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None); p.inputs['Roughness'].default_value = .3; p.inputs['Metallic'].default_value = 0
    if p0: p.inputs['Metallic'].default_value = p0.inputs['Metallic'].default_value; p.inputs['Roughness'].default_value = p0.inputs['Roughness'].default_value if not p0.inputs['Roughness'].links else .5
    if src.get('gt_tipo') == 'luz': p.inputs['Emission Color'].default_value = (*c, 1); p.inputs['Emission Strength'].default_value = 1
    if src.get('gt_tipo') == 'vidro': p.inputs['Alpha'].default_value = max(.15, src['gt_alfa']); m.surface_render_method = 'BLENDED'
    return m


def novo_obj(nome, me, col): o = bpy.data.objects.new(nome, me); col.objects.link(o); return o



def acerta_origem(S, base_=True):
    """origem 'auto': centro da base do conjunto (ou centro geométrico)"""
    if S.get('origin') not in ('auto', 'centro'): return
    P = [o.matrix_world @ V(c) for l in S['parts'].values() for r_ in l for o in familia(r_, set()) if o.type == 'MESH' and 'gt_texto' not in o for c in o.bound_box]; a, b = [min(p[i] for p in P) for i in range(3)], [max(p[i] for p in P) for i in range(3)]; S['origin'] = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, a[2] if S['origin'] == 'auto' else (a[2] + b[2]) / 2)


def exporta(r, saida, tmp, so_medir=False):
    ESP = r.get('esp', 60.0); t0 = time.time(); col = limpa(); S = r['build'](col); bpy.context.view_layer.update(); acerta_origem(S); dg = bpy.context.evaluated_depsgraph_get(); partes = S['parts']; tex = r.get('tex', 512)
    org = V(S.get('origin', (0, 0, 0))); A = Matrix.Rotation(math.radians(FRENTE[r.get('front', '-y')]), 4, 'Z') @ Matrix.Translation(-org); nomes = list(partes); fora = {o for l in partes.values() for o in l}; opac, extra, rot, src_tri = [], [], [], 0
    fundo = col.children.get('TMP') or bpy.data.collections.new('TMP'); fundo.name not in col.children and col.children.link(fundo)
    for ci, nm in enumerate(nomes):
        for raiz in partes[nm]:
            for o in familia(raiz, fora):
                if o.type != 'MESH': continue
                if 'gt_texto' in o: rot.append(dict(letreiro(o, A, ci), curvo=r.get('curvo', 0))); src_tri += tris(o.data); continue
                me = malha_final(o, A, dg); src_tri += tris(me); kd = np.array([(me.materials[p.material_index].get('gt_tipo', 'opaco') if me.materials else 'opaco') for p in me.polygons]); mi = np.array([p.material_index for p in me.polygons])
                for tp in ('luz', 'vidro'):
                    for q in np.unique(mi[kd == tp]) if (kd == tp).any() else (): m2 = me.copy(); recorta(m2, (kd == tp) & (mi == q)); extra.append((ci, tp, me.materials[int(q)], m2))
                if not (kd == 'opaco').any() and not (kd == 'janela').any(): continue
                if ((kd == 'luz') | (kd == 'vidro')).any(): recorta(me, (kd == 'opaco') | (kd == 'janela'))
                me.name = f'src_{ci}'; a = me.attributes.new('gt_comp', 'INT', 'FACE'); a.data.foreach_set('value', np.full(len(me.polygons), ci, np.int32)); v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', v); a = me.attributes.new('gt_pos', 'FLOAT_VECTOR', 'POINT'); a.data.foreach_set('vector', v); me.transform(Matrix.Translation((ESP * ci, 0, 0))); [setattr(l, 'name', 'UV') for l in me.uv_layers[:1]]; opac.append(novo_obj(f'src_{ci}', me, fundo))
    for o in list(col.objects): bpy.data.objects.remove(o)
    cen = col; duplo, nvir = set(), 0; os.makedirs(tmp, exist_ok=True); mat = None; faltou = []; infot = []
    if opac:
        ativa(*opac)
        if len(opac) > 1: bpy.ops.object.join()
        o = bpy.context.view_layer.objects.active; me = o.data
        for t in rot: t['inv'] = t['inv'] @ Matrix.Translation((-ESP * t['comp'], 0, 0))      # para o teste no referencial afastado
        duplo, nvir = arruma(me, me.attributes['gt_comp'].data); abre_uv(o, tex, rot, S.get('peso') and (lambda k: S['peso'].get(nomes[k], 1.0)))
        for t in rot: t['inv'] = t['inv'] @ Matrix.Translation((ESP * t['comp'], 0, 0))
        prep = [prepara_mat(m) for m in me.materials]; R = assa(o, tex, prep, bool(rot)); m = R['cor'][..., 3] > .5; uvA = np.empty(len(me.loops) * 2); me.uv_layers['Atlas'].uv.foreach_get('vector', uvA); ar3 = sum(p.area for p in me.polygons); ocup = float(m.mean()); com_px = math.sqrt(ar3 / max(1, m.sum()))
        tinta = np.zeros(m.shape, np.float32)
        if rot:
            cid, nmap = raster_id(me, tex); tinta, cob = pinta(rot, R, m, nmap, cid, com_px)
            for t, c in zip(rot, cob): infot.append(dict(texto=t['txt'], altura_studs=round(t['alt'], 3), fonte={'ariblk.ttf': 'Arial Black', 'georgiab.ttf': 'Georgia Bold', 'segoeprb.ttf': 'Segoe Print Bold'}.get(t['fonte'], t['fonte']), cor_srgb='#%02x%02x%02x' % tuple(int(round(float(x) * 255)) for x in srgb(np.array(t['cor']))), componente=nomes[t['comp']], aceso_no_filme=t['emis'] > 0, cobertura=round(c, 3))); c < .75 and faltou.append(t)
        ao = np.clip(R['ao'][..., :1], 0, 1); c = R['cor'][..., :3] * (1 - .38 * (1 - ao)); base_ = f'{tmp}/{r["name"]}'; cams = dict(cor=grava(srgb(dilata(c, m)), base_ + '_Color.jpg', q=93), orm=grava(dilata(np.concatenate([ao, np.clip(R['rug'][..., :1], .04, 1), np.clip(R['met'][..., :1], 0, 1)], 2), m), base_ + '_ORM.jpg', q=91, dados=True), nrm=grava(dilata(R['nrm'][..., :3], m), base_ + '_Normal.' + ('png' if tex <= 512 else 'jpg'), 'PNG' if tex <= 512 else 'JPEG', q=95, dados=True))
        if (tinta > 0).any() and r.get('emissivo', True): cams['emi'] = grava(dilata(srgb(c * tinta[..., None]), m), base_ + '_Emissive.jpg', q=90)
        mat = material_atlas('M_' + r['name'], cams); mat.use_backface_culling = not duplo
    # componentes finais
    piv = {k: A @ V(p) for k, p in S.get('pivots', {}).items()}; final = []; fl = novo_obj; info = []; dec = S.get('dec', {})
    def fecha(nome, m2, comp, mt, tipo):
        pv = piv.get(comp, V((0, 0, 0))); m2.transform(Matrix.Translation(-pv))
        if comp in dec and tipo == 'atlas':
            q = fl('dec', m2, cen); ativa(q); d = q.modifiers.new('d', 'DECIMATE'); d.ratio = dec[comp]; dg2 = bpy.context.evaluated_depsgraph_get(); m3 = bpy.data.meshes.new_from_object(q.evaluated_get(dg2)); bpy.data.objects.remove(q); m2 = m3
        m2.materials.clear(); m2.materials.append(mt); m2.polygons.foreach_set('material_index', np.zeros(len(m2.polygons), np.int32)); m2.name = nome; q = fl(nome, m2, cen); q.location = pv; final.append(q); v = np.empty(len(m2.vertices) * 3); m2.vertices.foreach_get('co', v); v = v.reshape(-1, 3); a, b = v.min(0), v.max(0); ce = (a + b) / 2 + np.array(pv); d = b - a
        info.append(dict(name=nome, component=comp, kind=tipo, triangles=tris(m2), sizeStuds=[round(float(d[0]), 4), round(float(d[2]), 4), round(float(d[1]), 4)], centerFromAssetOrigin=rbx(ce), pivotFromAssetOrigin=rbx(pv), pivotFromMeshCenter=rbx(np.array(pv) - ce), openEdges=bordas_abertas(m2), doubleSided=tipo == 'atlas' and nomes.index(comp) in duplo))
    if opac:
        at = np.empty(len(me.polygons), np.int32); me.attributes['gt_comp'].data.foreach_get('value', at)
        for ci, nm in enumerate(nomes):
            if not (at == ci).any(): continue
            m2 = me.copy(); recorta(m2, at == ci); m2.transform(Matrix.Translation((-ESP * ci, 0, 0)))
            for l in [l.name for l in m2.uv_layers if l.name != 'Atlas']: m2.uv_layers.remove(m2.uv_layers[l])
            m2.uv_layers[0].name = 'UVMap'; [m2.attributes.remove(m2.attributes[k]) for k in ('gt_comp', 'gt_pos') if k in m2.attributes]; fecha(nm, m2, nm, mat, 'atlas')
        bpy.data.objects.remove(o)
    jun = {}; [jun.setdefault((ci, tp, mt.name), []).append((mt, m2)) for ci, tp, mt, m2 in extra]; cont = {}
    for (ci, tp, mn), L in jun.items():
        obs = [fl('x', m2, cen) for _, m2 in L]; ativa(*obs); len(obs) > 1 and bpy.ops.object.join(); q = bpy.context.view_layer.objects.active; m2 = q.data.copy(); bpy.data.objects.remove(q); suf = 'Glow' if tp == 'luz' else 'Glass'; k = (ci, suf); cont[k] = cont.get(k, 0) + 1; nome = f'{nomes[ci]}_{suf}' + (str(cont[k]) if cont[k] > 1 else ''); [m2.uv_layers.remove(m2.uv_layers[l]) for l in [l.name for l in m2.uv_layers][1:]]; fecha(nome, m2, nomes[ci], material_liso(f'M_{r["name"]}_{suf}{cont[k]}', L[0][0]), 'neon' if tp == 'luz' else 'glass'); info[-1]['colorSrgb'] = '#%02x%02x%02x' % tuple(int(round(float(x) * 255)) for x in srgb(np.array(L[0][0].diffuse_color[:3]))); info[-1]['transparency'] = round(1 - max(.15, L[0][0]['gt_alfa']), 2) if tp == 'vidro' else 0
    # letreiro sem face atrás: fica como malha simples, sem perder a forma do filme
    for i, t in enumerate(faltou):
        o = None
    tot = sum(i['triangles'] for i in info); pas = f'{saida}/{r["cat"]}/{r["name"]}'; os.makedirs(pas, exist_ok=True); glb = f'{pas}/{r["name"]}.glb'; ativa(*final)
    bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB', use_selection=True, export_yup=True, export_apply=False, export_image_format='AUTO', export_animations=False, export_skins=False, export_morph=False, export_cameras=False, export_lights=False, export_extras=False, export_attributes=False, export_vertex_color='NONE', export_tangents=False)
    todos = np.array([[i['centerFromAssetOrigin'][k] + s * i['sizeStuds'][k] / 2 for k in range(3)] for i in info for s in (-1, 1)]); a, b = todos.min(0), todos.max(0); RM = A.to_3x3()
    cx = [dict(center=rbx(A @ V(c)), size=[round(abs(float(x)), 4) for x in ((RM @ V(t))[0], t[2], (RM @ V(t))[1])]) for c, t in S.get('coll', [])]
    mv = {}
    for k, (tp, ax, lo, hi) in S.get('motion', {}).items(): e = (RM @ V(ax)).normalized(); mv[k] = dict(type=tp, axis=rbx(e), min=lo, max=hi, unit='graus' if tp == 'rotate' else 'studs')
    J = dict(id=r['id'], name=r['name'], title=r['title'], category=r['cat'], version='1.0.0', status=r.get('status', 'READY'), gt002=r.get('gt', False), scale='1 unidade = 1 stud; avatar R15 padrão ~5 studs', frontAxis='-Z (LookVector do pivô do ativo)', assetOrigin=r.get('orig', 'centro da base'), boundsStuds=dict(min=[round(float(x), 4) for x in a], max=[round(float(x), 4) for x in b], size=[round(float(x), 4) for x in b - a]), triangles=tot, filmTriangles=src_tri, texture=dict(size=tex if opac else 0, maps=['Color', 'Normal', 'Roughness', 'Metalness'] + (['Emissive'] if opac and 'emi' in cams else []), atlasUse=round(ocup, 3) if opac else 0, texelsPerStud=round(1 / com_px, 1) if opac else 0), components=info, motion=mv, attachments={k: rbx(A @ V(p)) for k, p in S.get('attach', {}).items()}, collision=dict(mode=r.get('collmode', 'boxes' if cx else 'box'), boxes=cx or [dict(center=[round(float(x), 4) for x in (a + b) / 2], size=[round(float(x), 4) for x in b - a])]), tags=r.get('tags', []), labels=infot, notes=S.get('notes', []) + r.get('notes', []), source=r['src'], refs=r.get('refs', []), use=r.get('use', ''), previewFront=S.get('prevf', False), previewStates=S.get('show') or [dict(pose={k: v['min'] for k, v in mv.items()}), dict(pose={k: v['max'] for k, v in mv.items()})], glb=f'{r["name"]}.glb', glbBytes=os.path.getsize(glb))
    json.dump(J, open(f'{pas}/{r["name"]}.json', 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=1)
    grande = [i['name'] for i in info if i['triangles'] > MAX_TRI]; print(f'@@ {r["id"]} {r["name"]:26s} comp {len(info):2d} tri {tot:6d} (filme {src_tri:6d}) tex {tex} uso {J["texture"]["atlasUse"]:.2f} px/stud {J["texture"]["texelsPerStud"]:.0f} glb {J["glbBytes"] / 1024:.0f} KB {time.time() - t0:.1f}s' + (f' LETREIRO_SEM_FACE {[t["txt"] for t in faltou]}' if faltou else '') + (f' ACIMA_DO_LIMITE {grande}' if grande else '') + (f' viradas {nvir}' if nvir else '') + (f' dupla_face {[nomes[i] for i in duplo]}' if duplo else ''), flush=True); return J
