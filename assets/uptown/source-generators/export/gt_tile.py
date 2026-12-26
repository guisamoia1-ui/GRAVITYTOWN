# gt_tile.py: modo arquitetura. Malha separada por material, caixas sem chanfro, redes como plano com transparência; veste os azulejos de materials/.
from gt_core import *
import gt_core

# nome do gerador -> (nome público, studs por azulejo, resolução, Material base do Roblox)
MAT = dict(par_tijolo=('BrickRed', 7.14, 1024, 'Brick'), par_tijolo_creme=('BrickCream', 7.14, 1024, 'Brick'), metal_ond=('CorrugatedTeal', 4.08, 512, 'CorrodedMetal'), metal_ond_cobre=('CorrugatedCopper', 4.08, 512, 'CorrodedMetal'), reboco=('PlasterCream', 8.0, 512, 'Plaster'), reboco_verde=('PlasterTeal', 8.0, 512, 'Plaster'), reboco_ocre=('PlasterOchre', 8.0, 512, 'Plaster'),
    piso_pedra=('StonePaving', 9.0, 1024, 'Pavement'), piso_chapa=('CheckerPlate', 5.2632, 1024, 'DiamondPlate'), mad_escura=('WoodDark', 5.0, 512, 'Wood'), mad_clara=('WoodLight', 5.0, 512, 'Wood'), mad_caixote=('WoodCrate', 5.0, 512, 'Wood'), lona_listra=('CanvasStripeTeal', 6.8, 512, 'Fabric'), lona_cobre=('CanvasStripeCopper', 6.0, 512, 'Fabric'),
    rocha=('CliffRock', 24.0, 1024, 'Rock'), folhagem=('Foliage', 4.0, 512, 'LeafyGrass'), flor=('FlowerOrange', 2.0, 256, 'LeafyGrass'), telhado=('RoofMetal', 4.76, 512, 'Metal'), faixa_risco=('HazardStripe', 2.4, 512, 'Metal'), lousa=('Blackboard', 4.0, 256, 'SmoothPlastic'),
    cobre_novo=('CopperMetal', 4.0, 512, 'Metal'), aco_novo=('SteelMetal', 4.0, 512, 'Metal'), ferro=('IronDark', 4.0, 512, 'CorrodedMetal'), petroleo_metal=('EnamelTeal', 4.0, 512, 'Metal'), creme_metal=('EnamelCream', 4.0, 512, 'Metal'), latao=('BrassMetal', 4.0, 512, 'Metal'), vermelho_mun=('EnamelRed', 4.0, 512, 'Metal'),
    papelao=('Cardboard', 3.0, 512, 'Cardboard'), fita_seg=('WebbingOrange', 1.197, 512, 'Fabric'), pano_verm=('ClothRed', 1.197, 512, 'Fabric'), pano_creme=('ClothCream', 1.197, 512, 'Fabric'), pano_petro=('ClothTeal', 1.197, 512, 'Fabric'), corda=('Rope', 1.0, 256, 'Fabric'), vidro_escuro=('GlassDark', 6.0, 256, 'Glass'))
PADRAO_REDE = 'gt_rede'
_caixa0 = base.Lote.caixa
_C = np.array([(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)], float); _QF = np.array([(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])


def caixa_leve(s, c, tam, mat, rot=None, b=.05):
    P = _C * (np.array(tam, float) / 2); R = Matrix()
    if rot is not None: R = (rot.to_matrix() if isinstance(rot, (base.Quaternion, base.Euler)) else base.Euler([math.radians(x) for x in rot]).to_matrix() if not isinstance(rot, Matrix) else rot).to_4x4()
    s.add(P, _QF, [], mat, Matrix.Translation(c) @ R, s._uv(P + (np.array(c, float) if rot is None else 0), _QF))


def mat_rede(mat):
    m = bpy.data.materials.get(PADRAO_REDE)
    if not m: m = bpy.data.materials.new(PADRAO_REDE); m.use_nodes = True; m.diffuse_color = mat.diffuse_color; m['gt_tipo'] = 'opaco'
    return m


def rede_leve(L, f, nu, nv, mat, r=.022):
    q = mat_rede(mat); nx, ny = max(6, min(nu, 16)), max(4, min(nv, 12)); P = [f(i / nx, j / ny) for j in range(ny + 1) for i in range(nx + 1)]; Q, UV = [], []
    for j in range(ny):
        for i in range(nx): a = j * (nx + 1) + i; Q.append((a, a + 1, a + nx + 2, a + nx + 1)); UV.append([(x * nu / nx, y * nv / ny) for x, y in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))])
    L.add(np.array(P, float), Q, [], q, None, UV)
    for s in (0, 1): L.tubo([f(s, j / 8) for j in range(9)], r * 2.6, mat, 5); L.tubo([f(i / 8, s) for i in range(9)], r * 2.6, mat, 5)


def leve(liga=True):
    base.Lote.caixa = caixa_leve if liga else _caixa0
    for m in list(sys.modules.values()):
        if 'film' in str(getattr(m, '__file__', '') or '') and hasattr(m, 'rede'):
            if not hasattr(m, '_rede0'): m._rede0 = m.rede
            m.rede = rede_leve if liga else m._rede0


def slug(n): return ''.join(p.capitalize() for p in n.replace('.', '_').split('_'))


def separa(me, lim=MAX_TRI - 200):
    """divide no eixo maior até caber no limite por malha"""
    if tris(me) <= lim: return [me]
    c = np.array([p.center for p in me.polygons]); ax = int(np.argmax(np.ptp(c, axis=0))); md = np.median(c[:, ax]); a, b = me.copy(), me.copy(); recorta(a, c[:, ax] <= md); recorta(b, c[:, ax] > md); return separa(a, lim) + separa(b, lim)


# malhas repetidas dos cenários -> ativo próprio (e componente dele). O cenário guarda só a lista de posições.
KIT = [(r'jan_([a-g])$', 'WindowKit', lambda g: 'Window' + g.upper()), (r'Casa(\d\d)$', 'HouseKit', lambda g: 'House' + g), (r'Gente(\d)$', 'TownsfolkSimple', lambda g: 'Person' + g), (r'Banco$', 'StreetBench', None), (r'Lixeira$', 'TrashBin', None), (r'Jardim$', 'Planter', None), (r'Mesa$', 'CafeTable', None), (r'Cadeira$', 'CafeChair', None), (r'Poste(?:_praca)?\d$', 'StreetLamp', None),
    (r'Caixote$', 'WoodCrateKit', lambda g: 'CrateLarge'), (r'Caixote_pilha$', 'WoodCrateKit', lambda g: 'CrateLarge'), (r'Caixote_rua$', 'WoodCrateKit', lambda g: 'CrateMedium'), (r'Caixa_fruta$', 'WoodCrateKit', lambda g: 'CrateOpen'), (r'Trole$', 'MonorailBasket', lambda g: 'Trolley'), (r'Cesto_trilho$', 'MonorailBasket', lambda g: 'Basket'), (r'Gaiola$', 'GuidedCage', None), (r'Cesto_guia$', 'ChainBasket', None)]
FRENTE_KIT = dict(TownsfolkSimple='+y')         # os demais itens de kit olham para -y no gerador
FORA = ('Baforada', 'Acende')                   # fumaça e brilho de janela: efeito de câmera, não ativo


def kit(nome):
    import re
    n = re.sub(r'\.\d+$', '', nome)
    for pt, at, f in KIT:
        q = re.match(pt, n)
        if q: return at, (f(q.group(1) if q.groups() else None) if f else None)


def encaixe(M):
    """matriz do Blender -> [x, y, z, qx, qy, qz, qw, sx, sy, sz] nos eixos do Roblox"""
    C = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1))); p, q, e = (C @ M @ C.inverted()).decompose(); return [round(float(x), 4) for x in (*p, q.x, q.y, q.z, q.w, *e)]


def caixas_auto(L, lim=72):
    """volumes simples de colisão tirados das próprias caixas do modelo: junta tábuas vizinhas e descarta o que está dentro de outro volume"""
    al, gi = [], []
    for me in L:
        lv, lf = soltas(me); co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3); nv, nf = np.bincount(lv, minlength=len(lv)), np.bincount(lf, minlength=len(lv)); so = np.nonzero(((nv == 8) & (nf == 6)) | ((nv == 24) & (nf == 26)))[0]; F = {int(k): [] for k in so}
        for p in sorted(me.polygons, key=lambda p: -p.area):
            k = int(lf[p.index])
            if k in F: F[k].append(np.array(p.normal))
        od = np.argsort(lv, kind='stable'); ini = np.searchsorted(lv[od], so)
        for k, i0 in zip(so, ini):
            P = co[od[i0:i0 + nv[k]]]; ax = []
            for n in F[int(k)]:
                if all(abs(n @ a) < .1 for a in ax): ax.append(n / np.linalg.norm(n))
            if len(ax) != 3: continue
            X = np.array(ax); q = P @ X.T; d = np.ptp(q, axis=0); sd = np.sort(d)
            if sd[1] < .45 or sd[2] < 1.2 or sd[0] < .04 or d.prod() < .12: continue
            c = (q.min(0) + q.max(0)) / 2 @ X
            if np.abs(X).max(1).min() > .9995: t = np.zeros(3); [t.__setitem__(int(np.argmax(np.abs(X[i]))), d[i]) for i in range(3)]; al.append([c - t / 2, c + t / 2])
            else:
                o = [int(np.argmax(np.abs(X @ e))) for e in np.eye(3)]
                if len(set(o)) == 3: Y = X[o] * np.sign(np.array([X[o[i]][i] for i in range(3)]))[:, None]; gi.append((c, d[o], Matrix(Y.T.tolist()).to_quaternion()))
    mudou = True
    while mudou and len(al) > 1:
        mudou = False; al.sort(key=lambda b: tuple(np.round(b[0], 2))); i = 0
        while i < len(al):
            a = al[i]; j = i + 1
            while j < len(al):
                b = al[j]; ig = (np.abs(a[0] - b[0]) < .06) & (np.abs(a[1] - b[1]) < .06)
                if ig.sum() >= 2 and (ig.all() or (lambda k: b[0][k] - a[1][k] < .35 and a[0][k] - b[1][k] < .35)(int(np.argmin(ig)))): a[0], a[1] = np.minimum(a[0], b[0]), np.maximum(a[1], b[1]); al.pop(j); mudou = True
                else: j += 1
            i += 1
    al.sort(key=lambda b: -np.prod(b[1] - b[0])); fica = []
    for b in al:
        if not any((b[0] > f[0] - .15).all() and (b[1] < f[1] + .15).all() for f in fica): fica.append(b)
    R = [(float(np.prod(b[1] - b[0])), dict(center=rbx((b[0] + b[1]) / 2), size=[round(float((b[1] - b[0])[k]), 3) for k in (0, 2, 1)])) for b in fica]
    for c, d, q in gi:
        if any((c > f[0]).all() and (c < f[1]).all() for f in fica): continue
        R.append((float(np.prod(d)), dict(center=rbx(c), size=[round(float(d[k]), 3) for k in (0, 2, 1)], quaternion=[round(float(x), 5) for x in (q.x, q.z, -q.y, q.w)])))
    R.sort(key=lambda x: -x[0]); return [x[1] for x in R[:lim]], len(R)


def uv_vidraca(me):
    """cada vidraça recebe a imagem inteira da janela"""
    lv, lf = soltas(me); u = me.uv_layers[0].uv; g = {}
    for p in me.polygons: g.setdefault((int(lf[p.index]), tuple(np.round(p.normal, 1) + 0.0)), []).append(p)
    for (k, n), ps in g.items():
        h = V((0, 0, 1)).cross(V(n)); h = h.normalized() if h.length > .1 else V((1, 0, 0)); v = V(n).cross(h).normalized(); li = [(j, me.vertices[me.loops[j].vertex_index].co) for p in ps for j in p.loop_indices]; a, b = [c.dot(h) for _, c in li], [c.dot(v) for _, c in li]; a0, b0, da, db = min(a), min(b), max(1e-6, max(a) - min(a)), max(1e-6, max(b) - min(b))
        for (j, _), x, y in zip(li, a, b): u[j].vector = ((x - a0) / da, (y - b0) / db)


def exporta_tile(r, saida, tmp):
    t0 = time.time(); col = limpa(); leve(r.get('leve', True)); S = r['build'](col); leve(False); bpy.context.view_layer.update(); acerta_origem(S); dg = bpy.context.evaluated_depsgraph_get(); partes = S['parts']; org = V(S.get('origin', (0, 0, 0))); A = Matrix.Rotation(math.radians(FRENTE[r.get('front', '-y')]), 4, 'Z') @ Matrix.Translation(-org); RM = A.to_3x3()
    fora = {o for l in partes.values() for o in l}; G = {}; nomes = list(partes); src = 0; textos = []; POS = {}; ignora = set()
    for nm in nomes:
        for raiz in partes[nm]:
            for o in familia(raiz, fora):
                if o.type != 'MESH' or not len(o.data.polygons): continue
                if o.name.startswith(FORA): ignora.add(o.name.split('.')[0]); continue
                kt = None if r.get('solto') else kit(o.data.name)
                if kt: POS.setdefault(kt, []).append(encaixe(A @ o.matrix_world @ Matrix.Rotation(math.radians(FRENTE[FRENTE_KIT.get(kt[0], '-y')]), 4, 'Z').inverted())); continue
                me = malha_final(o, A, dg); src += tris(me)
                if 'gt_texto' in o:          # letra chapada: só a face da frente
                    n = np.array([p.normal for p in me.polygons]); d = (A.to_3x3() @ o.matrix_world.to_3x3() @ V((0, 0, 1))).normalized(); recorta(me, n @ np.array(d) > .9); textos.append(o['gt_texto']); m = me.materials[0]; k = (nm, 'Text' + ('Lit' if m.get('gt_tipo') == 'luz' or m.get('gt_emis', 0) > 0 else ''), m.name); G.setdefault(k, []).append(me); continue
                mi = np.array([p.material_index for p in me.polygons])
                for q in np.unique(mi): m = me.materials[int(q)]; m2 = me.copy() if len(np.unique(mi)) > 1 else me; len(np.unique(mi)) > 1 and recorta(m2, mi == q); G.setdefault((nm, m.get('gt_tipo', 'opaco'), m.name), []).append(m2)
    for o in list(col.objects): bpy.data.objects.remove(o)
    piv = {k: A @ V(p) for k, p in S.get('pivots', {}).items()}; final, info, mats_ = [], [], {}; viradas = 0; cont = {}
    for (nm, tp, mn), L in G.items():
        obs = []
        for me in L: [setattr(l, 'name', 'UV') for l in me.uv_layers[:1]]; obs.append(novo_obj('x', me, col))
        ativa(*obs); len(obs) > 1 and bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; me = o.data; src_m = bpy.data.materials[mn]; pub, passo = (MAT[mn][0], MAT[mn][1]) if mn in MAT else ('CargoNet', 1.0) if mn == PADRAO_REDE else (slug(mn), 0)
        a = me.attributes.new('gt_comp', 'INT', 'FACE'); duplo, nv = arruma(me, a.data) if not tp.startswith('Text') and mn != PADRAO_REDE else ({0} if mn == PADRAO_REDE else set(), 0); viradas += nv; me.attributes.remove(me.attributes['gt_comp'])
        kind = {'luz': 'neon', 'vidro': 'glass', 'janela': 'window', 'Text': 'text', 'TextLit': 'textLit'}.get(tp, 'net' if mn == PADRAO_REDE else 'tile' if passo else 'plain')
        if passo and passo != 1.0 and len(me.uv_layers): u = me.uv_layers[0].uv; v = np.empty(len(me.loops) * 2); u.foreach_get('vector', v); u.foreach_set('vector', v / passo)
        rot = {'neon': 'Glow', 'glass': 'Glass', 'window': 'WindowLit', 'text': 'Text', 'textLit': 'TextLit', 'net': 'Net'}.get(kind, pub); mk = {'net': 'UPT_CargoNet', 'window': 'UPT_WindowLit_' + {'jan_quente': 'A', 'jan_ambar': 'B', 'jan_noite': 'C', 'jan_l1': 'A', 'jan_l2': 'B', 'jan_l3': 'C'}.get(mn, slug(mn))}.get(kind, 'UPT_' + pub)
        if mk not in mats_: mats_[mk] = material_liso(mk, src_m)
        if kind == 'window': uv_vidraca(me)
        for me2 in separa(me.copy()):
            k = f'{nm}__{rot}'; cont[k] = cont.get(k, 0) + 1; nome = k + (f'_{cont[k]}' if cont[k] > 1 else ''); pv = piv.get(nm, V((0, 0, 0))); me2.transform(Matrix.Translation(-pv)); me2.materials.clear(); me2.materials.append(mats_[mk]); me2.polygons.foreach_set('material_index', np.zeros(len(me2.polygons), np.int32)); me2.name = nome; q = novo_obj(nome, me2, col); q.location = pv; final.append(q); [me2.uv_layers.remove(me2.uv_layers[l]) for l in [l.name for l in me2.uv_layers][1:]]
            v = np.empty(len(me2.vertices) * 3); me2.vertices.foreach_get('co', v); v = v.reshape(-1, 3); a_, b_ = v.min(0), v.max(0); ce = (a_ + b_) / 2 + np.array(pv); d = b_ - a_; c = np.array(src_m.diffuse_color[:3])
            info.append(dict(name=nome, component=nm, kind=kind, material=mk, triangles=tris(me2), sizeStuds=[round(float(d[0]), 4), round(float(d[2]), 4), round(float(d[1]), 4)], centerFromAssetOrigin=rbx(ce), pivotFromAssetOrigin=rbx(pv), pivotFromMeshCenter=rbx(np.array(pv) - ce), openEdges=-1, doubleSided=bool(duplo) or kind == 'net', colorSrgb='#%02x%02x%02x' % tuple(int(round(float(x) * 255)) for x in srgb(c)), transparency=round(1 - max(.15, src_m['gt_alfa']), 2) if kind == 'glass' else 0))
        bpy.data.objects.remove(o)
    pas = f'{saida}/{r["cat"]}/{r["name"]}'; os.makedirs(pas, exist_ok=True); glb = f'{pas}/{r["name"]}.glb'; ativa(*final)
    for m in mats_.values(): m.use_backface_culling = True
    bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB', use_selection=True, export_yup=True, export_apply=False, export_animations=False, export_skins=False, export_morph=False, export_cameras=False, export_lights=False, export_extras=False, export_attributes=False, export_vertex_color='NONE', export_tangents=False)
    todos = np.array([[i['centerFromAssetOrigin'][k] + s * i['sizeStuds'][k] / 2 for k in range(3)] for i in info for s in (-1, 1)]); a, b = todos.min(0), todos.max(0); tot = sum(i['triangles'] for i in info); cx = [dict(center=rbx(A @ V(c)), size=[round(abs(float(x)), 4) for x in ((RM @ V(t))[0], t[2], (RM @ V(t))[1])]) for c, t in S.get('coll', [])]; auto = not cx and r.get('collmode') != 'none'; ntot = 0
    if auto: LC = [o.data.copy() for o in final if '__Text' not in o.name and '__Glow' not in o.name and '__Net' not in o.name]; [m.transform(o.matrix_world) for m, o in zip(LC, [o for o in final if '__Text' not in o.name and '__Glow' not in o.name and '__Net' not in o.name])]; cx, ntot = caixas_auto(LC)
    np_ = sum(len(v) for v in POS.values()); POS and open(f'{pas}/{r["name"]}.placements.json', 'w', encoding='utf8', newline='\n').write('{"format": ["x", "y", "z", "qx", "qy", "qz", "qw", "sx", "sy", "sz"],\n "items": [\n' + ',\n'.join(json.dumps(dict(asset=a, component=c, at=v)) for (a, c), v in sorted(POS.items(), key=lambda k: str(k[0]))) + '\n]}\n')
    mv = {k: dict(type=tp, axis=rbx((RM @ V(ax)).normalized()), min=lo, max=hi, unit='graus' if tp == 'rotate' else 'studs') for k, (tp, ax, lo, hi) in S.get('motion', {}).items()}
    J = dict(id=r['id'], name=r['name'], title=r['title'], category=r['cat'], version='1.0.0', status=r.get('status', 'ADAPT'), gt002=r.get('gt', False), scale='1 unidade = 1 stud; avatar R15 padrão ~5 studs', frontAxis='eixos do mapa do filme: norte = -Z, leste = +X' if r.get('mundo') else '-Z (LookVector do pivô do ativo)', assetOrigin=r.get('orig', 'centro da base'), boundsStuds=dict(min=[round(float(x), 4) for x in a], max=[round(float(x), 4) for x in b], size=[round(float(x), 4) for x in b - a]), triangles=tot, filmTriangles=src, texture=dict(size=0, maps=[], mode='tile', materials=sorted({i['material'] for i in info})), components=info, motion=mv, attachments={k: rbx(A @ V(p)) for k, p in S.get('attach', {}).items()}, filmPosition=rbx(org) if r.get('mundo') else None, lights=[dict(at=rbx(A @ V(p)), colorSrgb='#%02x%02x%02x' % tuple(int(round(min(1, float(x)) * 255)) for x in srgb(np.array(c))), filmWatts=round(float(e), 1), name=n) for p, c, e, n in S.get('lights', [])], previewSpot=dict(at=rbx(A @ V(r['homem'][0])), dir=r['homem'][1], radius=r['homem'][2]) if r.get('homem') else None, placements=dict(file=f'{r["name"]}.placements.json', total=np_, byAsset={f'{a}/{c}' if c else a: len(v) for (a, c), v in POS.items()}) if POS else None, collision=dict(mode=r.get('collmode', ('auto-boxes' if auto else 'boxes') if cx else 'manual'), boxes=cx, found=ntot or len(cx)), tags=r.get('tags', []), labels=[dict(texto=t) for t in textos], notes=S.get('notes', []) + r.get('notes', []) + ([f'Fumaça e brilho de janela do filme ({", ".join(sorted(ignora))}) não foram exportados: refazer com ParticleEmitter e luz.'] if ignora else []), source=r['src'], refs=r.get('refs', []), use=r.get('use', ''), previewFront=S.get('prevf', False), previewDirs=r.get('vista'), previewBox=S.get('caixa_vista'), previewStates=S.get('show') or [dict(pose={k: v['min'] for k, v in mv.items()}), dict(pose={k: v['max'] for k, v in mv.items()})], glb=f'{r["name"]}.glb', glbBytes=os.path.getsize(glb))
    json.dump(J, open(f'{pas}/{r["name"]}.json', 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=1); gr = [i['name'] for i in info if i['triangles'] > MAX_TRI]
    print(f'@@ {r["id"]} {r["name"]:26s} malhas {len(info):2d} tri {tot:6d} (gerado {src:6d}) mats {len(mats_)} dim {"x".join(f"{x:.1f}" for x in b - a)} glb {J["glbBytes"] / 1024:.0f} KB {time.time() - t0:.1f}s viradas {viradas} colisao {len(cx)}/{ntot} encaixes {np_}' + (f' ACIMA {gr}' if gr else ''), flush=True); return J


# ---------------------------------------------------------------- azulejos
def toro(m, T):
    """troca cada ruído 3D por 4D sobre um toro: o padrão fica idêntico em x e x+T"""
    t = m.node_tree
    for n in [n for n in t.nodes if n.type == 'TEX_NOISE']:
        l = n.inputs['Vector'].links; esc = (1.0, 1.0)
        if l and l[0].from_node.type == 'MAPPING': esc = tuple(l[0].from_node.inputs['Scale'].default_value)[:2]
        n.noise_dimensions = '4D'; tc = t.nodes.new('ShaderNodeTexCoord'); s = t.nodes.new('ShaderNodeSeparateXYZ'); t.links.new(tc.outputs['UV'], s.inputs[0]); sai = []
        for k in (0, 1):
            R = esc[k] * T / (2 * math.pi)
            for f in ('COSINE', 'SINE'):
                a = t.nodes.new('ShaderNodeMath'); a.operation = 'MULTIPLY'; a.inputs[1].default_value = 2 * math.pi / T; t.links.new(s.outputs[k], a.inputs[0]); b = t.nodes.new('ShaderNodeMath'); b.operation = f; t.links.new(a.outputs[0], b.inputs[0]); c = t.nodes.new('ShaderNodeMath'); c.operation = 'MULTIPLY_ADD'; c.inputs[1].default_value = R; c.inputs[2].default_value = 7.3 * (k + 1); t.links.new(b.outputs[0], c.inputs[0]); sai.append(c.outputs[0])
        x = t.nodes.new('ShaderNodeCombineXYZ'); [t.links.new(sai[i], x.inputs[i]) for i in range(3)]; t.links.new(x.outputs[0], n.inputs['Vector']); t.links.new(sai[3], n.inputs['W'])


def azulejo(gen, saida, faz):
    pub, T, N, rb = MAT[gen]; col = limpa(); m = faz()[gen]; toro(m, T); ov = .20; NB = int(round(N * (1 + ov))); L = T * (1 + ov); vy = 1.0
    if gen.startswith('par_tijolo'): vy = 24 * .306 / T        # 12 pares de fiadas fecham exatos em um azulejo quadrado
    if gen == 'piso_pedra': vy = 8 * .72 * 1.4 / T
    me = bpy.data.meshes.new('p'); me.from_pydata([(0, 0, 0), (L, 0, 0), (L, L * vy, 0), (0, L * vy, 0)], [], [(0, 1, 2, 3)]); u = me.uv_layers.new(name='UV'); w = me.uv_layers.new(name='Atlas'); q = [(0, 0), (1, 0), (1, 1), (0, 1)]
    for i in range(4): u.uv[i].vector = (q[i][0] * L, q[i][1] * L * vy); w.uv[i].vector = q[i]
    me.materials.append(m); o = novo_obj('p', me, col); me.uv_layers.active = me.uv_layers['Atlas']; me.uv_layers['UV'].active_render = True; R = assa(o, NB, [prepara_mat(m)], False); k = NB - N; rp = np.linspace(0, 1, k, dtype=np.float32); rp = rp * rp * (3 - 2 * rp)
    listra = gen in ('lona_listra', 'lona_cobre', 'faixa_risco', 'metal_ond', 'metal_ond_cobre', 'telhado')
    def fecha(a):
        for ax in (1, 0):
            a = np.moveaxis(a, ax, 0); md = a.mean(0, keepdims=True); W = rp[:, None, None]; n = 1.0 if listra else np.sqrt(W * W + (1 - W) ** 2); j = (a[:k] - md) * W + (a[N:N + k] - md) * (1 - W); j = j / n + md; a = np.concatenate([j, a[k:N]], 0); a = np.moveaxis(a, 0, ax)
        return a
    c, rg, mt, nr = (fecha(R[x][..., :3].copy()) for x in ('cor', 'rug', 'met', 'nrm')); nr = nr * 2 - 1; nr /= np.maximum(1e-6, np.linalg.norm(nr, axis=2, keepdims=True)); pas = f'{saida}/materials/{pub}'; os.makedirs(pas, exist_ok=True); grava(srgb(c), f'{pas}/{pub}_Color.jpg', q=93); grava(nr * .5 + .5, f'{pas}/{pub}_Normal.jpg', q=94, dados=True); grava(np.repeat(np.clip(rg[..., :1], .04, 1), 3, 2), f'{pas}/{pub}_Roughness.jpg', q=90, dados=True); met = float(mt[..., 0].mean())
    if met > .01: grava(np.repeat(np.clip(mt[..., :1], 0, 1), 3, 2), f'{pas}/{pub}_Metalness.jpg', q=88, dados=True)
    e = max(np.abs(c[0] - c[-1]).mean(), np.abs(c[:, 0] - c[:, -1]).mean()); i = np.abs(np.diff(c, axis=0)).mean(); md = srgb(c.mean((0, 1))); J = dict(name='UPT_' + pub, kind='tile', generatorMaterial=gen, studsPerTile=T, resolution=N, baseMaterial=rb, averageColorSrgb='#%02x%02x%02x' % tuple(int(round(float(x) * 255)) for x in md), metalnessMean=round(met, 3), roughnessMean=round(float(rg[..., 0].mean()), 3), seamError=round(float(e), 5), innerStep=round(float(i), 5), maps=sorted(os.listdir(pas)))
    json.dump(J, open(f'{pas}/{pub}.json', 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=1); print(f'@@ {pub:20s} T {T} {N}px emenda {e:.4f} passo interno {i:.4f} metal {met:.2f}', flush=True)


def rede_textura(saida):
    """malha de carga: uma célula por azulejo, corda em relevo, fundo transparente"""
    N = 256; y, x = np.mgrid[0:N, 0:N] / N; d = lambda t: np.minimum(t, 1 - t); r = .055; dx, dy = d(x), d(y); no_ = np.hypot(dx, dy); a = ((dx < r) | (dy < r) | (no_ < r * 2.1)).astype(np.float32); hx, hy = np.sqrt(np.clip(1 - (dx / r) ** 2, 0, 1)), np.sqrt(np.clip(1 - (dy / r) ** 2, 0, 1)); h = np.maximum(np.maximum(hx, hy), 1.25 * np.sqrt(np.clip(1 - (no_ / (r * 2.1)) ** 2, 0, 1))); tr = .5 + .5 * np.sin((x + y) * 2 * np.pi * 22); h = h * (1 - .18 * tr)
    gy, gx = np.gradient(np.pad(h, 1, mode='wrap') * r * N * .5); n = np.dstack([-gx[1:-1, 1:-1], -gy[1:-1, 1:-1], np.ones((N, N))]); n /= np.linalg.norm(n, axis=2, keepdims=True); c = np.array(base.cor('#cdb68a')[:3]) * (.62 + .45 * h[..., None] * (1 - .25 * tr[..., None])); pas = f'{saida}/materials/CargoNet'; os.makedirs(pas, exist_ok=True); i = bpy.data.images.new('n', N, N, alpha=True); b = np.ones((N, N, 4), np.float32); b[..., :3] = srgb(c); b[..., 3] = a; i.pixels.foreach_set(b.ravel()); i.file_format = 'PNG'; i.save(filepath=f'{pas}/CargoNet_Color.png'); grava(n * .5 + .5, f'{pas}/CargoNet_Normal.jpg', q=94, dados=True)
    json.dump(dict(name='UPT_CargoNet', kind='net', generatorMaterial='corda (cenario.rede)', studsPerTile=1, resolution=N, baseMaterial='Fabric', alphaMode='Transparency', averageColorSrgb='#cdb68a', maps=sorted(os.listdir(pas))), open(f'{pas}/CargoNet.json', 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=1)


def janela_textura(saida):
    """janela acesa: a mesma pintura de cortina, claridade e móveis do filme, em Color + Emissive"""
    for suf, q in (('A', '#ffb765'), ('B', '#ff9e45'), ('C', '#ffc987')):
        N = 256; z, x = np.mgrid[0:N, 0:N]; x = (x + .5) / N * 1.5 - .75; z = (z + .5) / N * 2.4 - 1.2; rp = lambda v, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1)); on = np.sin(x * 17 + 9); bo = rp(np.abs(x), .25, .6); c1, c2, c3 = (np.array(base.cor(k)[:3]) for k in ('#7a3a14', q, '#5a2c18')); f = rp(z, -1.4, .9)[..., None]; c = c1 * (1 - f) + c2 * f; k = np.clip(bo * (.45 + .25 * on), 0, 1)[..., None]; c = c * (1 - k) + c3 * k; pas = f'{saida}/materials/WindowLit_{suf}'; os.makedirs(pas, exist_ok=True); grava(srgb(c), f'{pas}/WindowLit_{suf}_Color.jpg', q=92); json.dump(dict(name=f'UPT_WindowLit_{suf}', kind='window', generatorMaterial={'A': 'jan_quente', 'B': 'jan_ambar', 'C': 'jan_noite'}[suf], resolution=N, baseMaterial='Glass', averageColorSrgb=q, maps=[f'WindowLit_{suf}_Color.jpg'], note='Usar a mesma imagem como cor e como mapa Emissive (SurfaceAppearance). UV da vidraça precisa ir de 0 a 1.'), open(f'{pas}/WindowLit_{suf}.json', 'w', encoding='utf8', newline='\n'), ensure_ascii=False, indent=1)
