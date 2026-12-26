# uso: blender -b --factory-startup -P gt_scene.py -- --base <assets/uptown> --saida arquivo.jpg --cena rua|alto|praca
# Remonta trechos da cidade só com os GLBs da biblioteca, usando filmPosition e as listas de encaixe. Prova de montagem, não cena de jogo.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gt_preview import *
CENAS = dict(
    rua=dict(cam=((1.2, -25.5, 6.2), (2.6, 12, 6.4), 24), mundo='MainStreet MarasCafe CafeCounter ArrivalShops UptownGate ClockGatehouse DispatchHall SouthStreetBuildings ArrivalNets StreetAwnings MonorailTrack StationNetFrame StationNet CliffFace ValleyHorizon HighBridges',
             pecas=[('StationTowerClock', (1.0, 29.2, 14.6), 180), ('GravityFlipBoard', (1.0, 29.1, 10.2), 180), ('StreetPostClock', (-3.0, -2.6, 0), 180), ('Mara', (6.6, 0.2, 0), 90), ('Greengrocer', (6.4, -11.2, 0), 100), ('DockWorker', (-1.6, 1.0, 0), 200), ('TownspersonScarf', (2.6, -5.5, 0), 20), ('CorgiCourier', (3.8, -7.2, 0), 150), ('HangingCafeClock', (5.06, -.55, 6.0), 90)]),
    alto=dict(cam=((1.6, 31.6, 65.6), (-2.0, 42.0, 63.7), 21), mundo='Roof7Dock Roof7Shop LookoutBalcony NorthWalkway LiftTower TerraceCity IndustrialBlocks HullPlaza',
              pecas=[('CargoLift2', (8.6, 36.2, 60), 0), ('Nico', (-2.0, 43.2, 60.44), 180), ('DockWatch', (-4.6, 38.4, 60), 225), ('Child', (-.2, 38.8, 60), 20), ('CargoBoxRoof7', (-1.2, 41.5, 63.35), 180)]),
    praca=dict(cam=((-23.5, -4.0, 5.2), (-11.5, 9.5, 1.8), 25), mundo='LowerPlaza PlazaShops PlazaNet GuidedLifts MarasCafe MainStreet WestCity ValleyHorizon CliffFace DispatchHall ClockGatehouse MonorailTrack ArrivalNets CafeCounter ArrivalShops',
               pecas=[('June', (-16.0, 1.6, -1.2), 165), ('Mara', (-12.6, 2.2, -1.2), 130), ('RoofResident', (-17.4, 8.4, -1.2), 200), ('Neighbor', (-11.4, 7.2, -1.2), 150), ('MarketBasket', (-14.3, .2, -1.2), 180)]))


def poe(s, nome, M):
    j = ONDE[nome]; J = json.load(open(j, encoding='utf8')); antes = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(os.path.dirname(j), J['glb'])); bpy.context.view_layer.update(); fora = J['previewStates'][0].get('hide', []) if J.get('previewStates') else []
    for o in [o for o in set(bpy.data.objects) - antes if o.type == 'MESH']:
        c = next(c for c in J['components'] if c['name'] == o.name.split('.')[0]) if o.name not in {c['name'] for c in J['components']} else next(c for c in J['components'] if c['name'] == o.name)
        pinta(o, c, op['base']); w = o.matrix_world.copy(); o.parent = None; o.matrix_world = M @ w; o.name = 'x' + o.name; o.hide_render = c['component'] in fora
    _, falta = povoa(s, J, os.path.dirname(j), op['base'], M); print('@@', nome, 'falta' if falta else 'ok', sorted(falta), flush=True)


C = CENAS[op['cena']]; s = cena(); s.render.resolution_x, s.render.resolution_y = 1600, 900; s.cycles.samples = 128; l = s.objects['Sol']; l.data.energy = 6.0; l.data.color = (1, .67, .38); l.rotation_euler = V((.80, .47, -.36)).to_track_quat('-Z', 'Y').to_euler()
t = s.world.node_tree; bg = next(n for n in t.nodes if n.type == 'BACKGROUND'); tc = t.nodes.new('ShaderNodeTexCoord'); se = t.nodes.new('ShaderNodeSeparateXYZ'); rp = t.nodes.new('ShaderNodeValToRGB'); t.links.new(tc.outputs['Generated'], se.inputs[0]); t.links.new(se.outputs[2], rp.inputs[0]); t.links.new(rp.outputs[0], bg.inputs[0]); e = rp.color_ramp.elements; e[0].position, e[0].color = 0, (.95, .55, .28, 1); e[1].position, e[1].color = .55, (.28, .27, .36, 1); k = e.new(.18); k.color = (.75, .50, .36, 1); bg.inputs[1].default_value = .9
for n in C['mundo'].split(): J = json.load(open(ONDE[n], encoding='utf8')); f = J['filmPosition']; poe(s, n, Matrix.Translation((f[0], -f[2], f[1])))
for n, p, g in C['pecas']: poe(s, n, Matrix.Translation(p) @ Matrix.Rotation(math.radians(g), 4, 'Z'))
p, a_, lente = C['cam']; cam = bpy.data.cameras.new('C'); cam.lens = lente; cam.clip_end = 5000; co = bpy.data.objects.new('C', cam); s.collection.objects.link(co); s.camera = co; co.location = p; co.rotation_euler = (V(a_) - V(p)).to_track_quat('-Z', 'Y').to_euler()
s.view_settings.exposure = .1; s.render.image_settings.file_format = 'JPEG'; s.render.image_settings.quality = 90; s.render.filepath = op['saida']; bpy.ops.render.render(write_still=True); print('@@ FIM cena', op['cena'], len(s.objects), 'objetos')
