# uso: blender -b --factory-startup -P gt_preview.py -- --base <assets/uptown> --saida <previews> [--parte i/n] [--only NOME,...]
# Reimporta cada GLB exportado (nunca a cena do filme), confere com o manifesto e renderiza três vistas: dois ângulos (ou dois estados) e escala ao lado de um manequim de 5 studs; piso quadriculado de 1 stud.
import bpy, glob, json, math, os, sys
import numpy as np
from mathutils import Matrix, Vector
a = sys.argv[sys.argv.index('--') + 1:]; op = {a[i][2:]: a[i + 1] for i in range(0, len(a) - 1, 2)}; V = Vector
js = sorted(glob.glob(op['base'] + '/*/*/*.json')); js = [j for j in js if not j.endswith('.placements.json') and json.load(open(j, encoding='utf8')).get('glb')]; ONDE = {os.path.basename(j)[:-5]: j for j in js}
if 'only' in op: js = [j for j in js if os.path.basename(j)[:-5] in op['only'].split(',')]
if 'parte' in op: i, n = map(int, op['parte'].split('/')); js = js[i::n]
__name__ == '__main__' and os.makedirs(op['saida'], exist_ok=True); TAM = int(op.get('tam', 560)); AM = int(op.get('am', 48)); ruins = []


def mat(nome, c, r=.7):
    m = bpy.data.materials.new(nome); m.use_nodes = True; p = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value = (*c, 1); p.inputs['Roughness'].default_value = r; return m


def cena():
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; pr = bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type = 'OPTIX'; pr.get_devices()
    for d in pr.devices: d.use = d.type == 'OPTIX'
    s.cycles.device = 'GPU'; s.cycles.samples = AM; s.cycles.use_denoising = True; s.cycles.denoiser = 'OPTIX'; s.cycles.max_bounces = 5; s.render.resolution_x = s.render.resolution_y = TAM; s.render.use_persistent_data = True; s.view_settings.view_transform = 'AgX'; s.view_settings.look = 'AgX - Medium High Contrast'; s.view_settings.exposure = .25
    w = bpy.data.worlds.new('W'); s.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.62, .66, .74, 1); bg.inputs[1].default_value = .75
    l = bpy.data.lights.new('Sol', 'SUN'); l.energy = 4.2; l.color = (1, .87, .70); l.angle = .05; o = bpy.data.objects.new('Sol', l); s.collection.objects.link(o); o.rotation_euler = V((-.55, -.75, -.80)).to_track_quat('-Z', 'Y').to_euler(); return s


def piso(s, z, r):
    m = mat('Piso', (.30, .30, .31), .9); t = m.node_tree; p = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); g = t.nodes.new('ShaderNodeNewGeometry'); mp = t.nodes.new('ShaderNodeVectorMath'); mp.operation = 'FRACTION'; t.links.new(g.outputs['Position'], mp.inputs[0]); se = t.nodes.new('ShaderNodeSeparateXYZ'); t.links.new(mp.outputs[0], se.inputs[0]); L = []
    for k in (0, 1): c = t.nodes.new('ShaderNodeMath'); c.operation = 'LESS_THAN'; c.inputs[1].default_value = .022 if r < 12 else .05 if r < 45 else .0; t.links.new(se.outputs[k], c.inputs[0]); L.append(c)
    mx = t.nodes.new('ShaderNodeMath'); mx.operation = 'MAXIMUM'; [t.links.new(c.outputs[0], mx.inputs[i]) for i, c in enumerate(L)]; x = t.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.inputs[6].default_value = (.30, .30, .31, 1); x.inputs[7].default_value = (.16, .16, .17, 1); t.links.new(mx.outputs[0], x.inputs[0]); t.links.new(x.outputs[2], p.inputs['Base Color'])
    me = bpy.data.meshes.new('Piso'); q = 400; me.from_pydata([(-q, -q, z), (q, -q, z), (q, q, z), (-q, q, z)], [], [(0, 1, 2, 3)]); me.materials.append(m); o = bpy.data.objects.new('Piso', me); s.collection.objects.link(o)


def manequim(s, p):
    m = mat('Maneq', (.55, .52, .48), .8)
    for c, t in (((0, 0, 3.0), (1.66, .9, 1.9)), ((-.42, 0, 1.03), (.78, .8, 2.05)), ((.42, 0, 1.03), (.78, .8, 2.05)), ((-1.22, 0, 3.0), (.72, .75, 1.9)), ((1.22, 0, 3.0), (.72, .75, 1.9)), ((0, 0, 4.5), (1.1, 1.0, 1.05))):
        me = bpy.data.meshes.new('M'); x, y, z = (k / 2 for k in t); me.from_pydata([(a * x, b * y, d * z) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]); me.materials.append(m); o = bpy.data.objects.new('M', me); o.location = V(p) + V(c); s.collection.objects.link(o); b = o.modifiers.new('b', 'BEVEL'); b.width = .08; b.segments = 2


def veste(m, c, base):
    """material de preview: azulejo de materials/ pelo UV da malha (1 = um azulejo), como no Studio"""
    t = m.node_tree; p = next((n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'), None); pub = c['material'][4:]; pas = f'{base}/materials/{pub}'
    if not p or not os.path.isdir(pas): return p
    def im(suf, dados):
        f = next((f'{pas}/{pub}_{suf}.{e}' for e in ('jpg', 'png') if os.path.exists(f'{pas}/{pub}_{suf}.{e}')), None)
        if not f: return None
        n = t.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.load(f, check_existing=True); n.image.colorspace_settings.name = 'Non-Color' if dados else 'sRGB'; return n
    q = im('Color', False); t.links.new(q.outputs[0], p.inputs['Base Color'])
    if c['kind'] == 'net': t.links.new(q.outputs[1], p.inputs['Alpha'])
    if c['kind'] == 'window': t.links.new(q.outputs[0], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = .9; p.inputs['Base Color'].default_value = (0, 0, 0, 1)
    for suf, ent in (('Roughness', 'Roughness'), ('Metalness', 'Metallic')):
        n = im(suf, True)
        if n: t.links.new(n.outputs[0], p.inputs[ent])
    n = im('Normal', True)
    if n: g = t.nodes.new('ShaderNodeNormalMap'); t.links.new(n.outputs[0], g.inputs['Color']); t.links.new(g.outputs[0], p.inputs['Normal'])
    return p


def pinta(o, c, base):          # como no Roblox: verso invisível, a não ser que a peça peça DoubleSided; luz sem estourar
    m = o.data.materials[0].copy(); o.data.materials[0] = m; t = m.node_tree; p = veste(m, c, base) if c.get('material') else next((n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'), None); out = next(n for n in t.nodes if n.type == 'OUTPUT_MATERIAL'); sh = out.inputs[0].links[0].from_socket
    if p and c['kind'] == 'neon': p.inputs['Base Color'].default_value = (0, 0, 0, 1); p.inputs['Emission Strength'].default_value = .85
    if not c['doubleSided'] and c['kind'] != 'glass': g = t.nodes.new('ShaderNodeNewGeometry'); mx = t.nodes.new('ShaderNodeMixShader'); tp = t.nodes.new('ShaderNodeBsdfTransparent'); t.links.new(g.outputs['Backfacing'], mx.inputs[0]); t.links.new(sh, mx.inputs[1]); t.links.new(tp.outputs[0], mx.inputs[2]); t.links.new(mx.outputs[0], out.inputs[0])


C_ = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1))); CI = C_.inverted()


def povoa(s, J, pasta, base, M0=Matrix()):
    """monta os encaixes (.placements.json) com os GLBs dos outros ativos da biblioteca"""
    novos = []; falta = set()
    if not J.get('placements'): return novos, falta
    P = json.load(open(f'{pasta}/{J["placements"]["file"]}', encoding='utf8'))['items']; cache = {}
    for it in P:
        a = it['asset']
        if a not in cache:
            jj = ONDE.get(a) or next(iter(glob.glob(f'{base}/*/{a}/{a}.json')), None)
            if not jj: falta.add(a); cache[a] = None; continue
            K = json.load(open(jj, encoding='utf8')); antes = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(os.path.dirname(jj), K['glb'])); bpy.context.view_layer.update(); D = {}
            for o in set(bpy.data.objects) - antes:
                c = next((c for c in K['components'] if o.type == 'MESH' and c['name'] == o.name.split('.')[0]), None)
                if c: pinta(o, c, base); D.setdefault(c['component'], []).append((o.data, o.matrix_world.copy()))
            for o in set(bpy.data.objects) - antes: bpy.data.objects.remove(o)
            esc = K['previewStates'][0].get('hide', []) if K.get('previewStates') else []; cache[a] = {k: v for k, v in D.items() if k not in esc}
        if not cache[a]: continue
        cs = [it['component']] if it['component'] else list(cache[a])
        for x in it['at']:
            M = M0 @ CI @ (Matrix.LocRotScale(V(x[:3]), __import__('mathutils').Quaternion((x[6], x[3], x[4], x[5])), V(x[7:]))) @ C_
            for k in cs:
                if k not in cache[a]: falta.add(f'{a}/{k}'); continue
                for me, mw in cache[a][k]: o = bpy.data.objects.new('enc', me); s.collection.objects.link(o); o.matrix_world = M @ (mw if not it['component'] else Matrix()); novos.append(o)
    return novos, falta


if __name__ != '__main__': js = []          # importado por gt_scene.py
for j in js:
    J = json.load(open(j, encoding='utf8')); nome = J['name']; s = cena(); bpy.ops.import_scene.gltf(filepath=os.path.join(os.path.dirname(j), J['glb'])); obs = {o.name: o for o in s.objects if o.type == 'MESH'}; bpy.context.view_layer.update(); prob = []
    for c in J['components']:
        o = obs.get(c['name'])
        if not o: prob.append('falta ' + c['name']); continue
        t = sum(len(p.vertices) - 2 for p in o.data.polygons); P = np.array([o.matrix_world @ v.co for v in o.data.vertices]); d = P.max(0) - P.min(0); e = np.abs(np.array([d[0], d[2], d[1]]) - c['sizeStuds']).max(); pv = o.matrix_world.translation; ep = max(abs(pv.x - c['pivotFromAssetOrigin'][0]), abs(pv.z - c['pivotFromAssetOrigin'][1]), abs(-pv.y - c['pivotFromAssetOrigin'][2]))
        if t != c['triangles'] or e > .002 or ep > .002 or len(o.data.materials) != 1 or len(o.data.uv_layers) > 1: prob.append(f'{c["name"]}: tri {t}/{c["triangles"]} dim {e:.4f} pivo {ep:.4f} mats {len(o.data.materials)} uvs {len(o.data.uv_layers)}')
    if len(obs) != len(J['components']): prob.append(f'malhas {len(obs)}/{len(J["components"])}')
    [pinta(obs[c['name']], c, op['base']) for c in J['components'] if c['name'] in obs]; enc, falta = povoa(s, J, os.path.dirname(j), op['base']); falta and prob.append(f'encaixe sem ativo: {sorted(falta)}')
    b = J['boundsStuds']; mn, mx = V((b['min'][0], -b['max'][2], b['min'][1])), V((b['max'][0], -b['min'][2], b['max'][1]))
    if J.get('previewBox'): q = J['previewBox']; mn, mx = V((q[0][0], -q[1][2], q[0][1])), V((q[1][0], -q[0][2], q[1][1]))
    ce, sz = (mn + mx) / 2, mx - mn; r = max(sz.length / 2, .12); grande = sz.z > 1.6 or max(sz) > 3; piso(s, mn.z - .002, r); s.world.light_settings.distance = 1
    antes = set(s.objects); lado = -1 if J.get('manequimEsq') else 1; manequim(s, (mx.x + 1.9 + .02 * r, max(ce.y, mx.y - 1), mn.z)); homem = set(s.objects) - antes; mx2 = V((mx.x + 3.6, mx.y, max(mx.z, mn.z + 5))); vistas = [(ce, r, False), (ce, r, False), ((mn + mx2) / 2, (mx2 - mn).length / 2, True)]; sp = J.get('previewSpot'); pis = s.objects['Piso']
    if sp: q = V((sp['at'][0], -sp['at'][2], sp['at'][1])); [setattr(o, 'location', o.location + q - V((mx.x + 1.9 + .02 * r, max(ce.y, mx.y - 1), mn.z))) for o in homem]; vistas[2] = (q + V((0, 0, 3.2)), sp['radius'], True)
    cam = bpy.data.cameras.new('C'); cam.lens = 60; cam.clip_end = 5000; co = bpy.data.objects.new('C', cam); s.collection.objects.link(co); s.camera = co; pv = J.get('previewStates') or [{}, {}]; pv = pv + [pv[-1]] * (2 - len(pv)); im = []; base_ = {k: o.matrix_world.copy() for k, o in obs.items()}
    for k, (dx, dy, dz) in enumerate(tuple(J.get('previewDirs') or (((.62, 1, .42), (-.75, -1, .55)) if not J.get('previewFront') else ((.35, 1, .30), (-.55, 1, .40)))) + ((tuple(sp['dir']) if sp else tuple(J['previewDirs'][0]) if J.get('previewDirs') else (.38, 1, .28)),)):
        E = pv[k % 2]; cc, rr, com = vistas[k]; pis.hide_render = dz < 0; [setattr(o, 'hide_render', not com) for o in homem]
        for n, o in obs.items():
            cp = next((c['component'] for c in J['components'] if c['name'] == n), n); o.hide_render = cp in E.get('hide', []); o.matrix_world = base_[n]
            if cp in E.get('pose', {}):
                g, Mv = E['pose'][cp], J['motion'][cp]; ax = V((Mv['axis'][0], -Mv['axis'][2], Mv['axis'][1])); pp = base_[n].translation; o.matrix_world = (Matrix.Translation(pp) @ Matrix.Rotation(math.radians(g), 4, ax) @ Matrix.Translation(-pp) if Mv['type'] == 'rotate' else Matrix.Translation(ax * g)) @ base_[n]
        dr = V((dx, dy, dz)).normalized(); co.location = cc + dr * rr * 3.55; co.rotation_euler = (-dr).to_track_quat('-Z', 'Y').to_euler(); f = f'{op["saida"]}/_{nome}_{k}.png'; s.render.filepath = f; s.render.image_settings.file_format = 'PNG'; bpy.ops.render.render(write_still=True); i = bpy.data.images.load(f); q = np.empty(TAM * TAM * 4, np.float32); i.pixels.foreach_get(q); im.append(q.reshape(TAM, TAM, 4)); bpy.data.images.remove(i); os.remove(f)
    R = np.concatenate(im, 1); i = bpy.data.images.new('R', TAM * 3, TAM, alpha=False); i.pixels.foreach_set(R.ravel()); i.file_format = 'JPEG'; i.save(filepath=f'{op["saida"]}/{nome}.jpg', quality=88); print('@@', 'OK ' if not prob else 'RUIM', J['id'], nome, prob, flush=True); prob and ruins.append(nome)
__name__ == '__main__' and print('@@ FIM previews', len(js), 'com problema:', ruins, flush=True)
