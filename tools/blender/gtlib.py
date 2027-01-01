"""gtlib: the modelling line of Gravity Town (GT-RESET-02). Original models are written as Blender scripts, run without a window:

    blender -b --factory-startup -P tools/blender/<file>.py -- [ModelName ...]

A script builds each model from objects whose material is one of the materials of the game (src/gt002/art/catalog.json). `Model.save`
turns it into triangles with the texture at its real scale and the contact shadows baked into the vertices, writes
assets/gravity-town/models/<Name>.gtb (read by tools/art/Blend.cs) and, when asked, a preview render of exactly that data.

Axes: Blender's own (x right, y back, z up), one unit is one stud. In the game x = x, y (up) = z, z (south) = -y: the FRONT of a
building looks along -y here, which is +z in the game. The origin of a model stands on the ground, in the middle.
"""
import bpy, bmesh, json, math, os, struct, sys, zlib
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "gravity-town", "models")
MATERIALS = os.path.join(ROOT, "assets", "uptown", "materials")
PREVIEW = os.environ.get("GT_PREVIEW", "")  # a folder: previews are rendered into it
AVATAR = 5.0  # studs: how tall a player is

with open(os.path.join(ROOT, "src", "gt002", "art", "catalog.json"), encoding="utf-8") as f:
    CATALOG = json.load(f)["kit"]
FAMILY = {m: (n, v) for n, v in CATALOG["families"].items() for m in v["of"]}
GREENS = {"Leaves", "Boughs", "BoughsB", "FarBoughs"}  # cards of leaves; the second of a tree sways apart, the third is for a distance
OLD_CELLS = {0: (0, 12, 13), 1: (11, 11, 11), 2: (6, 7, 6), 3: (14, 4, 14)}  # the drawn sheet of four cells -> the sheet of real leaves
SEE_THROUGH = GREENS | {"Glass", "DomeGlass", "GlassBelow", "HallGlass", "Water", "Fall", "Mist", "Shade", "Halo", "Banner"}
FADED = {"Fall", "Mist"}
NO_AO = {"Glass", "CoreGlass", "DomeGlass", "GlassBelow", "HallGlass", "LampLit", "HeartLit", "GlowTeal", "Glow", "GlowOwn", "SkyGlow", "CloudLit", "Water", "Fall", "Mist", "Halo"}


def rgb(hex_):
    return tuple(int(hex_[i:i + 2], 16) / 255 for i in (1, 3, 5))


def linear(c):
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c)


def _tile(material):
    entry = CATALOG["materials"].get(material, {})
    if "tile" in entry:
        return float(entry["tile"])
    if "texture" in entry:
        path = os.path.join(MATERIALS, entry["texture"], entry["texture"] + ".json")
        if os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                return float(json.load(f).get("studsPerTile", 4))
    return 4.0


TILE = {m: _tile(m) for m in CATALOG["materials"]}


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def wanted(name):
    """Whether this model was asked for on the command line (all of them when none was)."""
    names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    return not names or name in names


class Model:
    """Collects geometry. Every maker takes the game material first and returns the object, so that it can still be bent, cut or
    copied with the usual tools of Blender before `save`."""

    def __init__(self, name):
        self.name = name
        self.objects = []
        self.solids = []  # collision boxes: [x, y up, z, sizeX, sizeY, sizeZ, yaw degrees] in the axes of the GAME

    # --- making -------------------------------------------------------------------------------------------------------

    def add(self, material, obj, colour=None, ao=True, uv="box", smooth=None):
        """Takes any object. colour: '#rrggbb' for the material Paint. uv 'own' keeps its UV map. smooth: angle in degrees under
        which edges are smooth (None keeps the shading of the object)."""
        if material not in CATALOG["materials"] and material not in ("Halo", "Banner"):
            raise KeyError("no material '%s' in catalog.json" % material)
        obj["gt_mat"], obj["gt_ao"], obj["gt_uv"] = material, 1 if ao and material not in NO_AO else 0, uv
        if colour:
            obj["gt_hex"] = colour
        if smooth is not None:
            obj["gt_smooth"] = float(smooth)
        if obj.name not in bpy.context.scene.collection.objects and not obj.users_collection:
            bpy.context.scene.collection.objects.link(obj)
        self.objects.append(obj)
        return obj

    def mesh(self, material, verts, faces, **kw):
        me = bpy.data.meshes.new(self.name)
        me.from_pydata([tuple(v) for v in verts], [], [tuple(f) for f in faces])
        me.update()
        return self.add(material, bpy.data.objects.new(self.name, me), **kw)

    def _bm(self, material, bm, matrix=None, **kw):
        if matrix is not None:
            bm.transform(matrix)
        me = bpy.data.meshes.new(self.name)
        bm.to_mesh(me)
        bm.free()
        return self.add(material, bpy.data.objects.new(self.name, me), **kw)

    def box(self, material, at, size, yaw=0, bevel=0.0, segments=1, skip="", **kw):
        """at: the middle. skip: faces nobody sees, letters of l r f b t d (left, right, front, back, top, down)."""
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        gone = {"l": (-1, 0, 0), "r": (1, 0, 0), "f": (0, -1, 0), "b": (0, 1, 0), "t": (0, 0, 1), "d": (0, 0, -1)}
        dead = [f for f in bm.faces for s in skip if (f.normal - Vector(gone[s])).length < 0.01]
        bmesh.ops.scale(bm, vec=size, verts=bm.verts)
        if dead:
            bmesh.ops.delete(bm, geom=dead, context="FACES")
        if bevel:
            edges = [e for e in bm.edges if not e.is_boundary]
            bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=segments, affect="EDGES", profile=0.6)
        return self._bm(material, bm, Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Z"), **kw)

    def lathe(self, material, profile, at=(0, 0, 0), segments=32, arc=(0, 360), axis=None, smooth=35, scale=(1, 1), **kw):
        """Turns [(radius, height), ...] around the upright axis (or `axis`). Go up on the outside, over the top, down inside."""
        a0, a1 = (math.radians(v) for v in arc)
        closed = abs(arc[1] - arc[0]) >= 359.9
        n = max(3, int(segments * abs(arc[1] - arc[0]) / 360)) if not closed else segments
        verts, faces = [], []
        for i in range(n if closed else n + 1):
            a = a0 + (a1 - a0) * i / n
            for r, h in profile:
                verts.append((math.cos(a) * r * scale[0], math.sin(a) * r * scale[1], h))
        k, count = len(profile), n if closed else n + 1
        for i in range(n):
            j = (i + 1) % count
            for q in range(k - 1):
                a, b, c, d = i * k + q, j * k + q, j * k + q + 1, i * k + q + 1
                if profile[q][0] < 1e-6:
                    faces.append((a, c, d))
                elif profile[q + 1][0] < 1e-6:
                    faces.append((a, b, c))
                else:
                    faces.append((a, b, c, d))
        o = self.mesh(material, verts, faces, smooth=smooth, **kw)
        m = Matrix.Translation(at)
        if axis is not None:
            m = m @ Vector((0, 0, 1)).rotation_difference(Vector(axis).normalized()).to_matrix().to_4x4()
        o.data.transform(m)
        return o

    def cylinder(self, material, a, b, r0, r1=None, sides=12, caps=True, smooth=40, **kw):
        a, b = Vector(a), Vector(b)
        r1 = r0 if r1 is None else r1
        h = (b - a).length
        profile = ([(0, 0)] if caps else []) + [(r0, 0), (r1, h)] + ([(0, h)] if caps else [])
        return self.lathe(material, profile, a, sides, axis=b - a, smooth=smooth, **kw)

    def ball(self, material, at, r, segments=20, rings=12, scale=(1, 1, 1), smooth=180, **kw):
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=r)
        return self._bm(material, bm, Matrix.Translation(at) @ Matrix.Diagonal((*scale, 1)), smooth=smooth, **kw)

    def sweep(self, material, points, section, closed=False, up=(0, 0, 1), caps=True, smooth=30, twist=None, **kw):
        """Runs a section [(across, up), ...] (counter-clockwise seen against the way) along points. Mitred at the bends."""
        p = [Vector(v) for v in points]
        n, k, up = len(p), len(section), Vector(up)
        area = sum(section[q][0] * section[(q + 1) % k][1] - section[(q + 1) % k][0] * section[q][1] for q in range(k))
        if area < 0:
            section = list(section)[::-1]
        verts, faces = [], []
        for i in range(n):
            a = p[(i - 1) % n] if closed or i > 0 else p[0]
            b = p[(i + 1) % n] if closed or i < n - 1 else p[-1]
            t = (b - a).normalized()
            side = t.cross(up)
            side = side.normalized() if side.length > 1e-6 else Vector((1, 0, 0))
            over = side.cross(t).normalized()
            d0 = (p[i] - a).normalized() if (p[i] - a).length > 1e-6 else t
            mitre = 1 / max(0.35, abs(d0.dot(t)))
            for u, v in section:
                if twist:
                    c, s = math.cos(twist * i / n), math.sin(twist * i / n)
                    u, v = u * c - v * s, u * s + v * c
                verts.append(p[i] + side * u * mitre + over * v)
        for i in range(n if closed else n - 1):
            j = (i + 1) % n
            for q in range(k):
                w = (q + 1) % k
                faces.append((j * k + q, j * k + w, i * k + w, i * k + q))
        if caps and not closed:
            faces += [tuple(range(k)), tuple((n - 1) * k + q for q in range(k))[::-1]]
        return self.mesh(material, verts, faces, smooth=smooth, **kw)

    def ring(self, material, at, radius, section, axis=(0, 0, 1), segments=64, arc=(0, 360), scale=(1, 1), **kw):
        """A hoop: the section [(outwards, along the axis), ...] around a circle."""
        profile = [(radius + u, v) for u, v in section]
        if (profile[0][0], profile[0][1]) != (profile[-1][0], profile[-1][1]):
            profile.append(profile[0])
        area = sum(profile[i][0] * profile[i + 1][1] - profile[i + 1][0] * profile[i][1] for i in range(len(profile) - 1))
        if area < 0:
            profile.reverse()
        return self.lathe(material, profile, at, segments, arc, axis, scale=scale, **kw)

    def arch_points(self, half, spring, kind="round", n=12, rise=None):
        """The inner line of an arch in the plane x, z from the left foot over the top to the right foot. pointed: two circles."""
        pts = [(-half, 0.0)]
        if kind == "round":
            rise = half if rise is None else rise
            pts += [(-half * math.cos(math.pi * i / n), spring + rise * math.sin(math.pi * i / n)) for i in range(n + 1)]
        else:
            rise = half * 1.55 if rise is None else rise
            r = (rise * rise + half * half) / (2 * half)  # circles through the springing and the point
            top = math.asin(min(1, rise / r))
            m = n // 2
            left = [(-half + r - r * math.cos(top * i / m), spring + r * math.sin(top * i / m)) for i in range(m + 1)]
            pts += left + [(-x, z) for x, z in reversed(left[:-1])]
        return pts + [(half, 0.0)]

    def arch_wall(self, material, at, width, height, half, spring, depth, kind="round", yaw=0, n=12, rise=None, sill=0.0, reveal=None, **kw):
        """A wall with one arched opening: front, back, reveal, top and ends. `at` is the middle of its foot."""
        pts = self.arch_points(half, spring, kind, n, rise)
        pts = [(x, max(z, sill)) for x, z in pts]
        verts, faces, inner = [], [], []
        for y, flip in ((-depth / 2, False), (depth / 2, True)):
            base = len(verts)
            for x, z in pts:
                verts += [(x, y, z), (math.copysign(width / 2, x) if abs(x) > 1e-6 else 0, y, z)]
            top = [len(verts), len(verts) + 1, len(verts) + 2]
            verts += [(-width / 2, y, height), (0, y, height), (width / 2, y, height)]
            mid = len(pts) // 2
            fs = []
            for i in range(mid):
                a, b = base + i * 2, base + i * 2 + 2
                fs.append((a + 1, a, b, b + 1) if i < mid - 1 else (a + 1, a, b))
            fs.append((base + (mid - 1) * 2 + 1, base + mid * 2, top[1], top[0]))
            for i in range(mid, len(pts) - 1):
                a, b = base + i * 2, base + i * 2 + 2
                fs.append((a, b, b + 1, a + 1) if i > mid else (a, b, b + 1))
            fs.append((base + mid * 2, base + (mid + 1) * 2 + 1, top[2], top[1]))
            if sill > 0:
                q = len(verts)
                verts += [(-width / 2, y, 0), (width / 2, y, 0)]
                fs.append((q, q + 1, base + (len(pts) - 1) * 2 + 1, base + (len(pts) - 1) * 2, base, base + 1))
            faces += [f[::-1] if flip else f for f in fs]
        w, d = width / 2, depth / 2
        q = len(verts)
        verts += [(-w, -d, 0), (-w, d, 0), (-w, d, height), (-w, -d, height), (w, -d, 0), (w, d, 0), (w, d, height), (w, -d, height)]
        faces += [(q + 1, q, q + 3, q + 2), (q + 4, q + 5, q + 6, q + 7), (q + 3, q + 7, q + 6, q + 2)]
        rv, rf = [], []
        for i, (x, z) in enumerate(pts):
            rv += [(x, -d, z), (x, d, z)]
            if i:
                rf.append((i * 2 - 2, i * 2 - 1, i * 2 + 1, i * 2))
        m = Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Z")
        o = self.mesh(material, verts, faces, **kw)
        o.data.transform(m)
        r = self.mesh(reveal or material, rv, rf, smooth=30, **kw)
        r.data.transform(m)
        return o

    def sweep_arch(self, material, at, half, spring, section, kind="round", yaw=0, n=12, rise=None, y=0.0, **kw):
        """A moulding along the line of an arch (section: [(outwards from the opening, forwards), ...])."""
        pts = self.arch_points(half, spring, kind, n, rise)
        o = self.sweep(material, [(x, y, z) for x, z in pts], [(-u, v) for u, v in section], up=(0, -1, 0), **kw)
        o.data.transform(Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Z"))
        return o

    def bake(self, obj):
        """Applies the modifiers of an object."""
        dg = bpy.context.evaluated_depsgraph_get()
        me = bpy.data.meshes.new_from_object(obj.evaluated_get(dg), depsgraph=dg)
        obj.modifiers.clear()
        obj.data = me
        return obj

    def move(self, obj, matrix):
        obj.data.transform(matrix)
        return obj

    def boughs(self, cards):
        """Cards of the sheet of real leaves (boughs.py), as Model.cards: sixteen cells, BROAD .. DAPPLE."""
        return self.cards(cards, "Boughs", 4)

    def cards(self, cards, material="Leaves", across=2):
        """Leaves: flat cards that show one cell of the sheet of leaves with cut-out edges (boughs.py). Each is
        (cell, at, right, up, half wide, half high, light direction, "#rrggbb", shade below, shade above[, t0, t1]); t0..t1: part
        of it from the top. Four short names stand for groups of cells: 0 a spray of leaves, 1 hanging ivy, 2 a tuft of grass,
        3 a head of blossom; Model.boughs names one of the sixteen."""
        if material == "Leaves":
            cards = [(OLD_CELLS[c[0]][i % 3], *c[1:]) for i, c in enumerate(cards)]
            material, across = "Boughs", 4
        verts, faces, uvs, colours, normals = [], [], [], [], []
        for c in cards:
            cell, at, right, up, hu, hv, light, hex_, low, high = c[:10]
            t0, t1 = c[10:12] if len(c) > 10 else (0, 1)
            at, right, up, light = Vector(at), Vector(right), Vector(up), Vector(light).normalized()
            q, col = len(verts), rgb(hex_)
            for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                verts.append(at + right * a * hu + up * b * hv)
                s = (cell % across + 0.008 + (a + 1) / 2 * 0.984) / across
                t = (cell // across + 0.008 + (t1 if b < 0 else t0) * 0.984) / across
                uvs.append((s, 1 - t))
                k = low if b < 0 else high
                colours.append((min(1, col[0] * k), min(1, col[1] * k), min(1, col[2] * k), 1))
                normals.append(light)
            faces.append((q, q + 1, q + 2, q + 3))
        o = self.mesh(material, verts, faces, ao=False, uv="own")
        me = o.data
        layer = me.uv_layers.new(name="UVMap")
        layer.uv.foreach_set("vector", np.array(uvs, np.float32).reshape(-1))  # every corner is a vertex of its own, in this order
        ca = me.color_attributes.new("gt", "BYTE_COLOR", "POINT")
        ca.data.foreach_set("color_srgb", np.array(colours, np.float32).reshape(-1))
        me.normals_split_custom_set_from_vertices([tuple(n) for n in normals])
        o["gt_raw"] = 1
        return o

    def tint(self, obj, function):
        """Colours the vertices of an object: function(point) gives "#rrggbb" or (r, g, b) in 0..1 as one sees it. For Paint, or to
        shade any other material (it multiplies)."""
        me = obj.data
        ca = me.color_attributes.get("gt") or me.color_attributes.new("gt", "BYTE_COLOR", "POINT")
        flat = []
        for v in me.vertices:
            c = function(v.co)
            flat += [*(rgb(c) if isinstance(c, str) else c), 1]
        ca.data.foreach_set("color_srgb", flat)
        return obj

    def copy(self, obj, matrix):
        """Another one of an object of this model, moved by a matrix."""
        o = obj.copy()
        o.data = obj.data.copy()
        o.data.transform(matrix)
        if matrix.determinant() < 0:
            o.data.flip_normals()
        bpy.context.scene.collection.objects.link(o)
        self.objects.append(o)
        return o

    def include(self, other, matrix=None):
        """All objects of another model (and its solids are NOT taken)."""
        for o in list(other.objects):
            self.copy(o, matrix or Matrix())

    def solid(self, x, up, south, sx, sy, sz, yaw=0):
        """A collision box, in the axes of the GAME: x east, up, south; sizes in the same order; yaw in degrees around up."""
        self.solids.append([round(float(v), 3) for v in (x, up, south, sx, sy, sz)] + ([round(float(yaw), 3)] if yaw else []))

    def solid_frame(self, matrix, size):
        """A collision box that leans: matrix (4 x 4, in BLENDER axes) puts the middle of a box of `size` (its own x, y, z)."""
        m = matrix.to_4x4()
        r, t = m.to_3x3().normalized(), m.to_translation()
        # the box of the game has x along the x of the box, y along its z, z against its y
        c = [r.col[0], r.col[2], -r.col[1]]
        g = [Vector((v.x, v.z, -v.y)) for v in c]
        row = [t.x, t.z, -t.y, size[0], size[2], size[1]] + [g[k][i] for i in range(3) for k in range(3)]
        self.solids.append([round(float(v), 4) for v in row])

    # --- saving -------------------------------------------------------------------------------------------------------

    def _triangles(self, tess):
        """material -> corner arrays, in Blender axes."""
        out, seen = {}, {}
        dg = bpy.context.evaluated_depsgraph_get()
        for o in self.objects:
            ev = o.evaluated_get(dg)
            me = bpy.data.meshes.new_from_object(ev, preserve_all_data_layers=True, depsgraph=dg)
            me.transform(o.matrix_world)
            if o.matrix_world.determinant() < 0:
                me.flip_normals()
            material = o["gt_mat"]
            bm = bmesh.new()
            if o.get("gt_raw"):
                bm.free()
                bm = None
            else:
                bm.from_mesh(me)
            if bm and tess and o["gt_ao"]:
                for _ in range(6):
                    long = [e for e in bm.edges if e.calc_length() > tess]
                    if not long:
                        break
                    bmesh.ops.subdivide_edges(bm, edges=long, cuts=1, use_grid_fill=False)
                    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
            if bm:
                bmesh.ops.triangulate(bm, faces=bm.faces)
            if bm and "gt_smooth" in o:
                limit = math.radians(o["gt_smooth"])
                for f in bm.faces:
                    f.smooth = True
                for e in bm.edges:
                    e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(4) <= limit
            if bm:
                bm.to_mesh(me)
                bm.free()
            me.calc_loop_triangles()
            n = len(me.loop_triangles)
            if n == 0:
                continue
            loops = np.empty(n * 3, np.int32)
            me.loop_triangles.foreach_get("loops", loops)
            lv = np.empty(len(me.loops), np.int32)
            me.loops.foreach_get("vertex_index", lv)
            co = np.empty(len(me.vertices) * 3, np.float32)
            me.vertices.foreach_get("co", co)
            co = co.reshape(-1, 3)[lv[loops]]
            nor = np.empty(len(me.loops) * 3, np.float32)
            me.corner_normals.foreach_get("vector", nor)
            nor = nor.reshape(-1, 3)[loops]
            if o["gt_uv"] == "own" and me.uv_layers:
                uv = np.empty(len(me.loops) * 2, np.float32)
                me.uv_layers.active.uv.foreach_get("vector", uv)
                uv = uv.reshape(-1, 2)[loops].copy()
                uv[:, 1] = 1 - uv[:, 1]
            else:
                tile = TILE.get(material, 4.0)
                t = co.reshape(-1, 3, 3)
                fn = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                kind = np.repeat(np.argmax(np.abs(fn) * np.array([1.0, 1.0, 1.02]), axis=1), 3)
                u = np.where(kind == 0, co[:, 1], co[:, 0])
                v = np.where(kind == 2, -co[:, 1], -co[:, 2])
                uv = np.stack([u, v], 1) / tile
            c = np.array(rgb(o["gt_hex"]) if "gt_hex" in o else (1, 1, 1), np.float32)
            colour = np.repeat(c[None], n * 3, 0)
            layer = me.color_attributes.get("gt") if me.color_attributes else None
            alpha = np.ones(n * 3, np.float32)
            if layer is not None:
                raw = np.empty(len(layer.data) * 4, np.float32)
                layer.data.foreach_get("color_srgb", raw)
                raw = raw.reshape(-1, 4)
                raw = raw[loops] if layer.domain == "CORNER" else raw[lv[loops]]
                colour, alpha = colour * raw[:, :3], raw[:, 3]
            seen.setdefault(material, []).append(alpha)
            out.setdefault(material, []).append((co, nor, uv.astype(np.float32), colour, np.full(n * 3, o["gt_ao"], np.float32)))
            bpy.data.meshes.remove(me)
        self._seen = {m: np.concatenate(parts) for m, parts in seen.items()}
        return {m: tuple(np.concatenate([p[i] for p in parts]) for i in range(5)) for m, parts in out.items()}

    def _occlude(self, tris, reach, rays, ground, strength):
        solid = [m for m in tris if m not in SEE_THROUGH]
        if not solid or strength <= 0:
            return {m: np.ones(len(t[0]), np.float32) for m, t in tris.items()}
        verts = np.concatenate([tris[m][0] for m in solid])
        polys = np.arange(len(verts)).reshape(-1, 3)
        tree = BVHTree.FromPolygons(verts.tolist(), polys.tolist(), all_triangles=True)
        # the same directions for every point: no noise from one to the next
        i = np.arange(rays) + 0.5
        phi, r = i * math.pi * (3 - math.sqrt(5)), np.sqrt(i / rays)
        local = np.stack([r * np.cos(phi), r * np.sin(phi), np.sqrt(1 - r * r)], 1)
        result = {}
        for m, (co, nor, uv, colour, use) in tris.items():
            light = np.ones(len(co), np.float32)
            key = np.concatenate([np.round(co, 2), np.round(nor, 1)], 1)
            uniq, back = np.unique(key, axis=0, return_inverse=True)
            back = back.reshape(-1)
            first = np.zeros(len(uniq), np.int64)
            first[back] = np.arange(len(back))
            shade = np.ones(len(uniq), np.float32)
            for q in range(len(uniq)):
                at = first[q]
                if not use[at]:
                    continue
                n = Vector(nor[at])
                p = Vector(co[at]) + n * 0.06
                s = n.orthogonal().normalized()
                t = n.cross(s)
                hidden = 0.0
                for a, b, c in local:
                    d = s * a + t * b + n * c
                    hit = tree.ray_cast(p, d, reach)
                    if hit[0] is not None:
                        hidden += 1 - 0.55 * hit[3] / reach
                    elif ground is not None and d.z < -1e-3 and 0 <= (p.z - ground) / -d.z < reach:
                        hidden += (1 - 0.55 * (p.z - ground) / -d.z / reach) * 0.7
                shade[q] = 1 - strength * hidden / rays
            light = shade[back]
            result[m] = light
        return result

    def save(self, ao=0.62, reach=14.0, rays=40, ground=0.0, tess=0, far=False, preview=None):
        """Writes the model. ao: how dark a closed corner gets (0 none). tess: longest edge in studs, so that the shadows find
        corners to live in. far: the simple shape for a long distance, saved as <Name>.far. preview: camera list, see render()."""
        name = self.name + (".far" if far else "")
        tris = self._triangles(tess)
        light = self._occlude(tris, reach, rays, ground, ao)
        os.makedirs(OUT, exist_ok=True)
        blob, count, corners = b"", 0, {}
        for m in sorted(tris):
            co, nor, uv, colour, use = tris[m]
            s = np.round(np.clip(light[m], 0, 1) * 15)[:, None] / 15  # sixteen steps: a palette can hold them
            cool = np.array([1.0, 1.0, 1.0]) * s + np.array([0.0, 0.012, 0.045]) * (1 - s)  # shadows lean to the sky
            c8 = np.clip(np.round(colour * cool * 255), 0, 255).astype(np.uint8)
            game = np.stack([co[:, 0], co[:, 2], -co[:, 1]], 1).astype("<f4")
            gn = np.stack([nor[:, 0], nor[:, 2], -nor[:, 1]], 1)
            n8 = np.clip(np.round(gn * 127), -127, 127).astype(np.int8)
            rec = np.zeros(len(co), dtype=[("p", "<f4", 3), ("n", "i1", 4), ("t", "<f4", 2), ("c", "u1", 4)])
            rec["p"], rec["n"][:, :3], rec["t"], rec["c"][:, :3], rec["c"][:, 3] = np.round(game, 3), n8, np.round(uv, 4), c8, 255
            if m in FADED:  # how much one sees of a corner: water that comes apart in the air
                rec["c"][:, 3] = np.round(np.clip(self._seen[m], 0, 1) * 12) * 255 // 12
            uniq, index = np.unique(rec, return_inverse=True)
            index = index.reshape(-1, 3).astype("<i4")
            index = index[(index[:, 0] != index[:, 1]) & (index[:, 1] != index[:, 2]) & (index[:, 0] != index[:, 2])]
            tag = m.encode("ascii")
            blob += struct.pack("<B", len(tag)) + tag + struct.pack("<ii", len(uniq), len(index)) + uniq.tobytes() + index.tobytes()
            count += len(index)
            corners[m] = (uniq, index)
        raw = struct.pack("<4si", b"GTB1", len(tris)) + blob
        packer = zlib.compressobj(9, zlib.DEFLATED, -15)
        with open(os.path.join(OUT, name + ".gtb"), "wb") as f:
            f.write(packer.compress(raw) + packer.flush())
        if self.solids and not far:
            with open(os.path.join(OUT, name + ".solids.json"), "w", encoding="utf-8", newline="\n") as f:
                f.write(json.dumps(self.solids))
        lo = np.min([c[0]["p"].min(0) for c in corners.values()], 0)
        hi = np.max([c[0]["p"].max(0) for c in corners.values()], 0)
        print("[gt] %-24s %6d triangles  %s  game box %s .. %s" % (name, count, {m: len(c[1]) for m, c in corners.items()}, np.round(lo, 1).tolist(), np.round(hi, 1).tolist()))
        if PREVIEW and preview:
            render(name, corners, preview, self.solids if not far else [])
        return count


# --- previews ---------------------------------------------------------------------------------------------------------------

_images = {}


def _look(material):
    """A preview material that reads the baked colours and the grain of the family, as the game does."""
    mat = bpy.data.materials.get("pv_" + material)
    if mat:
        return mat
    mat = bpy.data.materials.new("pv_" + material)
    mat.use_nodes = True
    t = mat.node_tree
    p = t.nodes["Principled BSDF"]
    entry = CATALOG["materials"].get(material, {"color": "#ffffff"})
    fam = FAMILY.get(material)
    colour = rgb(entry.get("tint", entry.get("color", "#ffffff")))
    vc = t.nodes.new("ShaderNodeVertexColor")
    vc.layer_name = "gt"
    mul = t.nodes.new("ShaderNodeMix")
    mul.data_type, mul.blend_type = "RGBA", "MULTIPLY"
    mul.inputs["Factor"].default_value = 1
    t.links.new(vc.outputs["Color"], mul.inputs[6])
    grain = fam[1].get("grain") if fam else entry.get("texture")
    path = os.path.join(MATERIALS, grain, grain + "_Color.jpg") if grain else None
    if material in GREENS:
        path = os.path.join(ROOT, "assets", "gravity-town", "sheets", "boughs.png")
    if path and os.path.exists(path):
        img = t.nodes.new("ShaderNodeTexImage")
        img.image = bpy.data.images.load(path, check_existing=True)
        last = img.outputs["Color"]
        if fam:  # only its grain, around the colour of the canon
            small = img.image.copy()
            small.scale(64, 64)
            mean = np.array(small.pixels[:]).reshape(-1, 4)[:, :3].mean()
            bw = t.nodes.new("ShaderNodeRGBToBW")
            t.links.new(last, bw.inputs[0])
            m = t.nodes.new("ShaderNodeMath")
            m.operation = "DIVIDE"
            m.inputs[1].default_value = max(0.02, linear((mean,) * 3)[0])
            t.links.new(bw.outputs[0], m.inputs[0])
            tint = t.nodes.new("ShaderNodeMix")
            tint.data_type, tint.blend_type = "RGBA", "MULTIPLY"
            tint.inputs["Factor"].default_value = 1
            tint.inputs[7].default_value = (*linear(colour), 1)
            t.links.new(m.outputs[0], tint.inputs[6])
            last = tint.outputs[2]
        t.links.new(last, mul.inputs[7])
    else:
        mul.inputs[7].default_value = (*linear(colour), 1)
    if material in GREENS and path and os.path.exists(path):
        cut = t.nodes.new("ShaderNodeMath")
        cut.operation = "GREATER_THAN"
        cut.inputs[1].default_value = 0.5
        t.links.new(img.outputs["Alpha"], cut.inputs[0])
        t.links.new(cut.outputs[0], p.inputs["Alpha"])
    t.links.new(mul.outputs[2], p.inputs["Base Color"])
    p.inputs["Roughness"].default_value = 0.75
    if material in ("BrassMetal", "CopperMetal", "HallBrass", "SteelRail"):
        p.inputs["Metallic"].default_value, p.inputs["Roughness"].default_value = 0.85, 0.38
    if material in ("RoofTeal", "RoofBlue", "EnamelTeal", "MarblePaving"):
        p.inputs["Roughness"].default_value = 0.4
    if material in ("LampLit", "HeartLit", "GlowTeal", "GlowOwn", "Glow", "SkyGlow", "Halo"):
        p.inputs["Emission Color"].default_value = (*linear(colour), 1)
        p.inputs["Emission Strength"].default_value = 3.0
    if material == "CloudLit":  # it carries its own light
        t.links.new(mul.outputs[2], p.inputs["Emission Color"])
        p.inputs["Emission Strength"].default_value, p.inputs["Base Color"].default_value = 1.7, (0, 0, 0, 1)
        for link in list(p.inputs["Base Color"].links):
            t.links.remove(link)
    see = entry.get("transparency", 0)
    if material in ("Glass", "GlassBelow", "HallGlass"):
        p.inputs["Alpha"].default_value, p.inputs["Roughness"].default_value = 0.35, 0.08
    elif see > 0.1:
        p.inputs["Alpha"].default_value = 1 - see
    return mat


def _part(name, corners, frame=None):
    for m, (v, index) in corners.items():
        me = bpy.data.meshes.new("pv")
        g = v["p"]
        me.from_pydata(np.stack([g[:, 0], -g[:, 2], g[:, 1]], 1).tolist(), [], index.tolist())
        layer = me.color_attributes.new("gt", "BYTE_COLOR", "POINT")
        layer.data.foreach_set("color_srgb", (v["c"].astype(np.float32) / 255).reshape(-1))
        uv = me.uv_layers.new(name="UVMap")
        lv = np.empty(len(me.loops), np.int32)
        me.loops.foreach_get("vertex_index", lv)
        t = v["t"][lv].copy()
        t[:, 1] = 1 - t[:, 1]
        uv.uv.foreach_set("vector", t.reshape(-1))
        n = v["n"][:, :3].astype(np.float32) / 127
        me.normals_split_custom_set_from_vertices(np.stack([n[:, 0], -n[:, 2], n[:, 1]], 1).tolist())
        me.materials.append(_look(m))
        o = bpy.data.objects.new("pv", me)
        if frame is not None:
            o.matrix_world = frame
        bpy.context.scene.collection.objects.link(o)


def load(name):
    """The corners of a saved model, for previews that put several together: _part-ready."""
    with open(os.path.join(OUT, name + ".gtb"), "rb") as f:
        raw = zlib.decompress(f.read(), -15)
    at, corners = 8, {}
    for _ in range(struct.unpack_from("<i", raw, 4)[0]):
        k = raw[at]
        m = raw[at + 1:at + 1 + k].decode()
        at += 1 + k
        nv, nt = struct.unpack_from("<ii", raw, at)
        at += 8
        dt = np.dtype([("p", "<f4", 3), ("n", "i1", 4), ("t", "<f4", 2), ("c", "u1", 4)])
        v = np.frombuffer(raw, dt, nv, at)
        at += nv * dt.itemsize
        i = np.frombuffer(raw, "<i4", nt * 3, at).reshape(-1, 3)
        at += nt * 12
        corners[m] = (v, i)
    return corners


def render(name, corners, cameras, solids=(), people=((0, 0, 0),), floor=True):
    """Previews of one model. An entry of `cameras` may be 'auto': a view from the front corner that fits the model."""
    kept = [o for o in bpy.data.objects]
    keep = [(o, o.hide_render) for o in kept]
    scene = bpy.data.scenes.new("preview")
    old = bpy.context.window.scene if bpy.context.window else None
    if bpy.context.window:
        bpy.context.window.scene = scene
    lo = np.min([c[0]["p"].min(0) for c in corners.values()], 0)
    hi = np.max([c[0]["p"].max(0) for c in corners.values()], 0)
    middle, span = (lo + hi) / 2, float(np.linalg.norm(hi - lo))
    views = []
    for c in ([cameras] if isinstance(cameras, str) else cameras):
        if c == "auto":
            m = Vector((middle[0], -middle[2], middle[1]))
            views.append((m + Vector((0.62, -1.0, 0.42)).normalized() * span * 1.25, m, 42))
        else:
            views.append(c)
    # everything of the model stays where it is: the preview has a scene of its own
    w = bpy.data.worlds.new("day")
    scene.world = w
    with bpy.context.temp_override(scene=scene, view_layer=scene.view_layers[0]):
        _stage_into(scene, floor and lo[1] > -3)
        for m, part in corners.items():
            before = set(bpy.data.objects)
            _part_into(scene, {m: part})
        for i, p in enumerate(people):
            _person_into(scene, (p[0], p[1], p[2]) if p != (0, 0, 0) else (hi[0] + 3, -float(hi[2]) - 3, max(0, float(lo[1]))))
        _shoot_into(scene, name, views)
    if old:
        bpy.context.window.scene = old
    for o in list(scene.collection.objects):
        bpy.data.objects.remove(o)
    bpy.data.scenes.remove(scene)


def _stage_into(scene, floor):
    w = scene.world
    w.use_nodes = True
    if not w.node_tree.nodes.get("Background"):
        b = w.node_tree.nodes.new("ShaderNodeBackground")
        out = w.node_tree.nodes.new("ShaderNodeOutputWorld")
        w.node_tree.links.new(b.outputs[0], out.inputs[0])
    b = w.node_tree.nodes["Background"]
    b.inputs[0].default_value, b.inputs[1].default_value = (0.25, 0.48, 0.95, 1), 0.85
    sun = bpy.data.lights.new("sun", "SUN")
    sun.energy, sun.color, sun.angle = 3.6, (1.0, 0.93, 0.8), 0.01
    o = bpy.data.objects.new("sun", sun)
    o.rotation_euler = (math.radians(48), math.radians(8), math.radians(-38))
    scene.collection.objects.link(o)
    if floor:
        me = bpy.data.meshes.new("floor")
        me.from_pydata([(-3000, -3000, -0.03), (3000, -3000, -0.03), (3000, 3000, -0.03), (-3000, 3000, -0.03)], [], [(0, 1, 2, 3)])
        m = bpy.data.materials.new("floor")
        m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.42, 0.39, 0.34, 1)
        me.materials.append(m)
        scene.collection.objects.link(bpy.data.objects.new("floor", me))


def _part_into(scene, corners, frame=None):
    before = set(bpy.data.objects)
    _part("pv", corners, frame)
    for o in set(bpy.data.objects) - before:
        for c in list(o.users_collection):
            c.objects.unlink(o)
        scene.collection.objects.link(o)


def _person_into(scene, at, yaw=0):
    for (dx, dz, sx, sz, c) in ((0, 1.0, 2, 2, "#2b3038"), (0, 3.0, 2, 2, "#8c2f34"), (1.5, 3.0, 1, 2, "#e0b08a"), (-1.5, 3.0, 1, 2, "#e0b08a"), (0, 4.6, 1.2, 1.2, "#e0b08a")):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.scale(bm, vec=(sx, 1, sz), verts=bm.verts)
        me = bpy.data.meshes.new("person")
        bm.to_mesh(me)
        bm.free()
        m = bpy.data.materials.new("p")
        m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*linear(rgb(c)), 1)
        me.materials.append(m)
        o = bpy.data.objects.new("person", me)
        o.location, o.rotation_euler = (at[0] + dx * math.cos(yaw), at[1] + dx * math.sin(yaw), at[2] + dz), (0, 0, yaw)
        scene.collection.objects.link(o)


def _shoot_into(scene, name, cameras, size=(960, 600), samples=48):
    scene.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "OPTIX"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = d.type == "OPTIX"
    scene.cycles.device = "GPU"
    scene.cycles.samples, scene.cycles.use_denoising = samples, True
    scene.cycles.max_bounces, scene.cycles.transparent_max_bounces = 4, 12
    scene.render.resolution_x, scene.render.resolution_y = size
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.quality = 88
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.clip_end = 20000
    scene.collection.objects.link(cam)
    scene.camera = cam
    os.makedirs(PREVIEW, exist_ok=True)
    for i, (eye, target, lens) in enumerate(cameras):
        cam.location = eye
        cam.rotation_euler = (Vector(target) - Vector(eye)).to_track_quat("-Z", "Y").to_euler()
        cam.data.lens = lens
        scene.render.filepath = os.path.join(PREVIEW, "%s-%d.jpg" % (name, i + 1))
        bpy.ops.render.render(write_still=True, scene=scene.name)


def assemble(name, parts, cameras, people=((0, 0, 0),), floor=True, size=(1280, 720), samples=64):
    """A preview of several saved models together. parts: [(model name, x, y, z, yaw degrees), ...] in Blender axes."""
    if not PREVIEW:
        return
    scene = bpy.data.scenes.new("assembly")
    if bpy.context.window:
        bpy.context.window.scene = scene
    scene.world = bpy.data.worlds.new("day")
    _stage_into(scene, floor)
    for (model, x, y, z, yaw) in parts:
        _part_into(scene, load(model), Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z"))
    for p in people:
        _person_into(scene, p)
    _shoot_into(scene, name, cameras, size, samples)
    for o in list(scene.collection.objects):
        bpy.data.objects.remove(o)
