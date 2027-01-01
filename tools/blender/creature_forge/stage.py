"""CREATURE FORGE: shows baked parts in Blender, with materials that answer like the ones in the engine."""
import math
import os

import bpy
import numpy as np
from mathutils import Matrix, Vector

from . import motion, pictures, textures

CACHE = os.path.join(os.path.dirname(__file__), "_cache")


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def texture_folder(names):
    """Draws the missing textures into a folder that git ignores."""
    stamp = str(int(os.path.getmtime(textures.__file__)))
    os.makedirs(CACHE, exist_ok=True)
    for n in names:
        mark = os.path.join(CACHE, n + ".stamp")
        if not os.path.exists(mark) or open(mark).read() != stamp:
            textures.images(n, CACHE)
            open(mark, "w").write(stamp)
    return CACHE


def material(look, folder=None):
    name = "GTCF_" + look.name
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    try:
        m.use_nodes = True
    except Exception:
        pass
    t = m.node_tree
    t.nodes.clear()
    out = t.nodes.new("ShaderNodeOutputMaterial")
    b = t.nodes.new("ShaderNodeBsdfPrincipled")
    t.links.new(b.outputs[0], out.inputs[0])
    col = t.nodes.new("ShaderNodeVertexColor")
    col.layer_name = "Col"
    b.inputs["Roughness"].default_value = look.rough
    b.inputs["Metallic"].default_value = look.metal
    if look.alpha < 1:
        b.inputs["Alpha"].default_value = look.alpha
        m.surface_render_method = "BLENDED"
    if look.glow > 0:
        t.links.new(col.outputs[0], b.inputs["Base Color"])
        t.links.new(col.outputs[0], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = look.glow
        return m
    if look.texture is None:
        t.links.new(col.outputs[0], b.inputs["Base Color"])
        return m
    folder = folder or texture_folder([look.texture])

    def picture(kind, data):
        n = t.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(os.path.join(folder, f"{look.texture}_{kind}.png"), check_existing=True)
        if data:
            n.image.colorspace_settings.name = "Non-Color"
        return n

    c = picture("color", False)
    mix = t.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    t.links.new(c.outputs["Alpha"], mix.inputs[0])
    t.links.new(col.outputs[0], mix.inputs[6])
    t.links.new(c.outputs["Color"], mix.inputs[7])
    t.links.new(mix.outputs[2], b.inputs["Base Color"])
    nt, nm = picture("normal", True), t.nodes.new("ShaderNodeNormalMap")
    nm.inputs["Strength"].default_value = look.bump
    t.links.new(nt.outputs["Color"], nm.inputs["Color"])
    t.links.new(nm.outputs[0], b.inputs["Normal"])
    t.links.new(picture("rough", True).outputs["Color"], b.inputs["Roughness"])
    t.links.new(picture("metal", True).outputs["Color"], b.inputs["Metallic"])
    return m


def mesh_of(name, m, v=None, n=None):
    me = bpy.data.meshes.new(name)
    v = m["v"] if v is None else v
    n = m["n"] if n is None else n
    tri = m["tri"]
    me.vertices.add(len(v))
    me.vertices.foreach_set("co", np.asarray(v, np.float32).ravel())
    me.loops.add(len(tri) * 3)
    me.loops.foreach_set("vertex_index", tri.astype(np.int32).ravel())
    me.polygons.add(len(tri))
    me.polygons.foreach_set("loop_start", np.arange(0, len(tri) * 3, 3, dtype=np.int32))
    me.update(calc_edges=True)
    uv = me.uv_layers.new(name="UVMap")
    uv.data.foreach_set("uv", np.asarray(m["uv"][tri.ravel()], np.float32).ravel())
    ca = me.color_attributes.new(name="Col", type="BYTE_COLOR", domain="POINT")
    ca.data.foreach_set("color_srgb", np.concatenate([m["c"], np.ones((len(v), 1))], axis=1).astype(np.float32).ravel())
    me.normals_split_custom_set_from_vertices([tuple(x) for x in n])
    return me


def avatar(height=5.0, at=(0, 0, 0)):
    """A plain figure with the size of the avatar, for scale."""
    s = height / 5.0
    me = bpy.data.meshes.new("avatar")
    v, f = [], []
    for cx, cz, x, y, z in ((0, 3, 2, 1, 2), (-1.5, 3, 1, 1, 2), (1.5, 3, 1, 1, 2), (-0.5, 1, 1, 1, 2), (0.5, 1, 1, 1, 2), (0, 4.5, 1.1, 1.1, 1.0)):
        k = len(v)
        x, y, z = x * 0.47, y * 0.47, z * 0.49
        v += [((cx + a * x) * s, b * y * s, (cz + c * z) * s) for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)]
        f += [tuple(k + i for i in q) for q in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3))]
    me.from_pydata(v, [], f)
    o = bpy.data.objects.new("avatar", me)
    o.location = at
    mat = bpy.data.materials.get("avatar") or bpy.data.materials.new("avatar")
    try:
        mat.use_nodes = True
    except Exception:
        pass
    b = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (0.8, 0.12, 0.08, 1)
    me.materials.append(mat)
    bpy.context.scene.collection.objects.link(o)
    return o


def setup(size, ground=True, sky=(0.42, 0.55, 0.78), floor=(0.30, 0.31, 0.33), width=960, height=540, sun=(50, 0, -35), samples=24):
    s = bpy.context.scene
    s.render.engine = "BLENDER_EEVEE"
    s.render.resolution_x, s.render.resolution_y = width, height
    s.render.image_settings.file_format = "PNG"
    try:
        s.eevee.taa_render_samples = samples
        s.eevee.use_raytracing = False
        s.eevee.use_shadows = True
    except Exception:
        pass
    s.view_settings.view_transform = "AgX"
    try:
        s.view_settings.look = "AgX - Medium High Contrast"
    except Exception:
        pass
    w = bpy.data.worlds.new("w")
    s.world = w
    try:
        w.use_nodes = True
    except Exception:
        pass
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (*sky, 1)
    bg.inputs[1].default_value = 0.62
    l = bpy.data.lights.new("sun", "SUN")
    l.energy = 3.1
    l.angle = 0.03
    l.color = (1, 0.95, 0.86)
    o = bpy.data.objects.new("sun", l)
    o.rotation_euler = [math.radians(a) for a in sun]
    s.collection.objects.link(o)
    r = bpy.data.lights.new("rim", "SUN")
    r.energy = 1.3
    r.color = (0.65, 0.8, 1)
    o = bpy.data.objects.new("rim", r)
    o.rotation_euler = [math.radians(a) for a in (62, 0, 150)]
    s.collection.objects.link(o)
    if ground:
        me = bpy.data.meshes.new("floor")
        k = size * 12
        me.from_pydata([(-k, -k, 0), (k, -k, 0), (k, k, 0), (-k, k, 0)], [], [(0, 1, 2, 3)])
        f = bpy.data.objects.new("floor", me)
        m = bpy.data.materials.new("floor")
        try:
            m.use_nodes = True
        except Exception:
            pass
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = (*floor, 1)
        b.inputs["Roughness"].default_value = 0.9
        me.materials.append(m)
        s.collection.objects.link(f)
    cam = bpy.data.cameras.new("cam")
    cam.clip_end = size * 60
    cam.clip_start = 0.1
    o = bpy.data.objects.new("cam", cam)
    s.collection.objects.link(o)
    s.camera = o
    return s


def aim(position, target, lens=50, ortho=None):
    o = bpy.context.scene.camera
    d = Vector(target) - Vector(position)
    o.matrix_world = Matrix.Translation(position) @ d.to_track_quat("-Z", "Y").to_matrix().to_4x4()
    o.data.lens = lens
    o.data.type = "ORTHO" if ortho else "PERSP"
    if ortho:
        o.data.ortho_scale = ortho


class Actor:
    """The parts of a creature as objects that can take the pose of any baked frame."""

    def __init__(self, parts, looks, rig, offset=(0, 0, 0)):
        self.rig, self.items, self.offset = rig, [], np.array(offset, float)
        for m in parts:
            name = f"{m['joint']}.{m['look']}" + (f".{m['part']}" if m["part"] else "")
            me = mesh_of(name, m)
            me.materials.append(material(looks[m["look"]]))
            o = bpy.data.objects.new(name, me)
            o.location = self.offset
            bpy.context.scene.collection.objects.link(o)
            self.items.append((m, o))

    def pose(self, baked, seconds):
        f = int(round(min(max(seconds, 0), baked["seconds"]) * motion.FPS))
        f = min(f, len(baked["q"]) - 1)
        R, T = baked["R"][f], baked["T"][f]
        for m, o in self.items:
            if m.get("w") is not None:
                v, n = motion.place(m, baked, f, self.rig)
                o.data.vertices.foreach_set("co", v.astype(np.float32).ravel())
                o.data.normals_split_custom_set_from_vertices([tuple(x) for x in n])
                o.data.update()
            else:
                j = self.rig.index[m["joint"]]
                w = np.eye(4)
                w[:3, :3] = R[j]
                w[:3, 3] = T[j] - R[j] @ self.rig.pivot[j] + self.offset
                o.matrix_world = Matrix(w.tolist())
            seen = True
            for part, keys in baked["hide"].items():
                if part == m["part"]:
                    for t, on in keys:
                        if seconds >= t:
                            seen = on
            o.hide_render = not seen

    def rest(self):
        for m, o in self.items:
            o.matrix_world = Matrix.Translation(self.offset)


def shoot(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def sheet(paths, columns, out, delete=True):
    """Puts pictures of one size on a sheet."""
    a = [pictures.load(p)[..., :3] for p in paths]
    h, w = a[0].shape[:2]
    while len(a) % columns:
        a.append(np.zeros((h, w, 3), np.uint8))
    rows = [np.concatenate(a[i:i + columns], axis=1) for i in range(0, len(a), columns)]
    pictures.save(out, np.concatenate(rows, axis=0))
    if delete:
        for p in paths:
            os.remove(p)
