"""Rock of the first island (boards 01 MASTER, 02 VIEWS flank and lower face): curtains of cliff for the rim, free stalactites for
the underside, small floating rocks, garden boulders. `blend.sh rock [CliffA ... SpikeA ... RockIsletA ... BoulderA]`.

A rock is a union of SHARDS: long faceted blades with a sharp ridge in front that taper to a point, in rows one before the other
like feathers (short ones in front, the longest at the back), cut by the same strata. The union is exact, so every ridge and every
flute stays a crisp edge; then hidden faces go, and the planes get their colours: warm grey-beige where the light falls, violet
towards the foot and in the flutes."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from kit import *

ROCK = "CliffLight"  # the lightest of the family; the vertices bring it down to every other tone
BASE = np.array(rgb("#bfae92"))
WARM, MIDDLE, VIOLET, FOOT = (np.array(rgb(c)) for c in ("#b09b83", "#8c7b75", "#7b7086", "#5c5470"))
SUNNY, DEEP_BLUE = np.array(rgb("#cdbda2")), np.array(rgb("#48456a"))


def lerp(a, b, t):
    return a + (b - a) * t


def clamp(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def soft(a, b, v):
    t = clamp((v - a) / (b - a))
    return t * t * (3 - 2 * t)


# --- shards -------------------------------------------------------------------------------------------------------------------

class Shard:
    """A blade that hangs from `top` to `tip`. axis(z): where its middle is; rx, ry: half its width and depth; face: the way its
    main ridge looks (degrees)."""

    def __init__(self, rnd, axis, top, tip, rx, ry, face=-90.0, sides=6, strata=(), steps=0.5, slant=0.0, blunt=0.0, full=False, hang=0.0):
        self.hang = hang
        self.out = (math.cos(math.radians(face)) * hang * rx, math.sin(math.radians(face)) * hang * ry)  # where the point swings to
        self.axis, self.top, self.tip, self.rx, self.ry, self.slant = axis, top, tip, rx, ry, slant
        a = face + rnd.uniform(-20, 20)
        if full:
            angles = [a + i * 360 / sides + rnd.uniform(-0.28, 0.28) * 360 / sides for i in range(sides)]
        else:
            l, r = rnd.uniform(44, 74), rnd.uniform(44, 74)
            angles = [a, a + r, a + rnd.uniform(112, 140), a + 180, a - rnd.uniform(112, 140), a - l]
            if sides >= 8:  # a big one: a flute beside the ridge
                k = 1 if rnd.random() < 0.5 else -1
                angles += [a + k * 17, a + k * 33]
                angles = [v for v in angles]
        order = sorted(set(angles))
        self.angles = order
        self.reach = []
        for v in order:
            q = rnd.uniform(0.88, 1.1)
            if sides >= 8 and not full and abs(v - (a + 17)) < 0.01 or sides >= 8 and not full and abs(v - (a - 17)) < 0.01:
                q = 0.8
            if abs(v - a) < 0.01 and not full:
                q = rnd.uniform(1.08, 1.24)
            self.reach.append(q)
        h = top - tip
        line = [(0.0, 0.8), (0.14, 0.97), (0.34, 1.0), (0.58, 0.8 + blunt * 0.05), (0.78, 0.5 + blunt * 0.1), (0.92, 0.22 + blunt * 0.12)]
        levels = []
        for t, r in line:
            levels.append((top - h * clamp(t + (rnd.uniform(-0.045, 0.045) if t else 0)), r * rnd.uniform(0.95, 1.05), 0.028 * h))
        less = 1.0
        for z in strata:
            t = (top - z) / h
            if 0.06 < t < 0.74 and rnd.random() < steps:
                r = np.interp(t, [q[0] for q in line], [q[1] for q in line])
                cut = clamp(0.7 / max(rx, 1) * rnd.uniform(0.6, 1.6), 0.03, 0.12)
                levels += [(z + 0.35, r * (1 + cut * 0.3), 0.35), (z - 0.75, r * (1 - cut), 0.35)]
        levels.sort(key=lambda q: -q[0])
        out = [levels[0]]
        for q in levels[1:]:
            if out[-1][0] - q[0] > 0.7:
                out.append(q)
        self.levels = [(z, r * less, j) for z, r, j in out if z > tip + h * 0.04]
        self.rnd = rnd

    def mesh(self):
        rnd, n = self.rnd, len(self.angles)
        verts, faces = [], []
        for i, (z, r, jitter) in enumerate(self.levels):
            for a, q in zip(self.angles, self.reach):
                g = math.radians(a)
                k = r * q * rnd.uniform(0.94, 1.06)
                x, y = math.cos(g) * self.rx * k, math.sin(g) * self.ry * k
                h = z + (rnd.uniform(-1, 1) * min(jitter, 3.0) if i else self.slant * y / max(1, self.ry))
                ax, ay = self.axis(h)
                s = 1 - r if i else 0
                verts.append((ax + x + self.out[0] * s, ay + y + self.out[1] * s, h))
        for i in range(len(self.levels) - 1):
            for k in range(n):
                a, b = i * n + k, i * n + (k + 1) % n
                c, d = a + n, b + n
                if (i + k) % 2:
                    faces += [(a, c, b), (b, c, d)]
                else:
                    faces += [(a, c, d), (a, d, b)]
        ax, ay = self.axis(self.tip)
        tip, last = len(verts), (len(self.levels) - 1) * n
        verts.append((ax + self.out[0], ay + self.out[1], self.tip))
        ax, ay = self.axis(self.top)
        verts.append((ax, ay, self.levels[0][0] + 0.02))
        for k in range(n):
            faces.append((last + k, tip, last + (k + 1) % n))
            faces.append((k, (k + 1) % n, tip + 1))
        return verts, faces

    def simple(self, front=True, levels=(0.0, 0.3, 0.68)):
        """The same blade with a handful of faces, for the view from afar."""
        order = [i for i, a in enumerate(self.angles)]
        if front:
            seen = [i for i in order if math.sin(math.radians(self.angles[i])) < 0.35]
            ridge = max(seen, key=lambda i: self.reach[i] - 0.3 * abs(((self.angles[i] + 90 + 180) % 360) - 180) / 90)
            order = [seen[0], ridge, seen[-1]] if ridge not in (seen[0], seen[-1]) else [seen[0], seen[-1]]
        elif len(order) > 4:
            order = order[::2] if len(order) % 2 == 0 else order[:-1:2] + [order[-1]]
        h, verts, faces, n = self.top - self.tip, [], [], len(order)
        shape = {0.0: 0.86, 0.3: 1.0, 0.68: 0.58}
        for t in levels:
            z = self.top - h * t
            ax, ay = self.axis(z)
            for i in order:
                g = math.radians(self.angles[i])
                verts.append((ax + math.cos(g) * self.rx * self.reach[i] * shape[t], ay + math.sin(g) * self.ry * self.reach[i] * shape[t], z))
        ax, ay = self.axis(self.tip)
        verts.append((ax, ay, self.tip))
        last = len(verts) - 1
        wrap = n if not front else n - 1
        for i in range(len(levels)):
            for k in range(wrap):
                a, b = i * n + k, i * n + (k + 1) % n
                if i == len(levels) - 1:
                    faces.append((a, last, b))
                else:
                    faces += [(a, a + n, b + n), (a, b + n, b)]
        return verts, faces


def raw(verts, faces, name="shard"):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], [tuple(f) for f in faces])
    me.validate()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def union(shards):
    """One closed skin around all shards."""
    parts = [raw(*s.mesh()) for s in shards]
    group_ = bpy.data.collections.new("shards")
    for o in parts[1:]:
        group_.objects.link(o)
    b = parts[0].modifiers.new("u", "BOOLEAN")
    b.operation, b.operand_type, b.collection, b.solver = "UNION", "COLLECTION", group_, "MANIFOLD"
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(parts[0].evaluated_get(dg), depsgraph=dg)
    if len(me.polygons) < 50:
        raise RuntimeError("the union failed")
    for o in parts:
        bpy.data.objects.remove(o)
    bpy.data.collections.remove(group_)
    o = bpy.data.objects.new("rock", me)
    bpy.context.scene.collection.objects.link(o)
    return o


def chisel(o, seed, deep=1.4, cell=(0.15, 0.15, 0.075), longest=5.5):
    """Breaks the clean planes: chips with crisp borders, long in the way the rock hangs. Points stay sharp."""
    from mathutils import noise
    me = o.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    for _ in range(5):
        long = [e for e in bm.edges if e.calc_length() > longest]
        if not long:
            break
        bmesh.ops.subdivide_edges(bm, edges=long, cuts=1)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
    bm.normal_update()
    low = min(v.co.z for v in bm.verts)
    moves = []
    for v in bm.verts:
        p = v.co
        q = Vector((p.x * cell[0] + seed, p.y * cell[1] - seed, p.z * cell[2] + p.x * 0.02))
        d = noise.voronoi(q)[0]
        chip = min(1.0, (d[1] - d[0]) * 1.5) - 0.45
        big = noise.noise(q * 0.45) * 0.9
        moves.append(v.normal * deep * (chip + big) * soft(0, 9, p.z - low))
    for v, d in zip(bm.verts, moves):
        v.co += d
    bm.to_mesh(me)
    bm.free()


def carve(o, drop, triangles, longest=15.0):
    """Takes away the faces that `drop(middle, normal)` names and the crumbs, and brings the skin to about `triangles`."""
    me = o.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.normal_update()
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if drop(f.calc_center_median(), f.normal)], context="FACES")
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.05)
    # loose crumbs
    seen, small = set(), []
    for f in bm.faces:
        if f in seen:
            continue
        heap, part = [f], []
        seen.add(f)
        while heap:
            g = heap.pop()
            part.append(g)
            for e in g.edges:
                for q in e.link_faces:
                    if q not in seen:
                        seen.add(q)
                        heap.append(q)
        if sum(g.calc_area() for g in part) < 40:
            small += part
    bmesh.ops.delete(bm, geom=small, context="FACES")
    bmesh.ops.triangulate(bm, faces=bm.faces)
    now = len(bm.faces)
    bm.to_mesh(me)
    bm.free()
    want = triangles
    for _ in range(3):
        copy = me.copy()
        t = bpy.data.objects.new("t", copy)
        bpy.context.scene.collection.objects.link(t)
        if want < now:
            d = t.modifiers.new("d", "DECIMATE")
            d.ratio = want / now
        dg = bpy.context.evaluated_depsgraph_get()
        out = bpy.data.meshes.new_from_object(t.evaluated_get(dg), depsgraph=dg)
        bpy.data.objects.remove(t)
        bm = bmesh.new()
        bm.from_mesh(out)
        for _k in range(5):
            long = [e for e in bm.edges if e.calc_length() > longest]
            if not long:
                break
            bmesh.ops.subdivide_edges(bm, edges=long, cuts=1)
            bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
        n = len(bm.faces)
        bm.to_mesh(out)
        bm.free()
        if n < triangles * 1.06:
            break
        want = int(want * triangles / n)
    o.data = out
    return now, n


def pin(far, near, reach=16.0, most=9):
    """Few faces lose the points that make the outline: puts the nearest corner of the far skin back on every deep tip."""
    vs = sorted((v.co.copy() for v in near.data.vertices), key=lambda c: c.z)
    low, tips = vs[0].z, []
    for c in vs:
        if len(tips) >= most or c.z > low * 0.42:
            break
        if all(math.hypot(c.x - t.x, c.y - t.y) > reach * 0.62 for t in tips):
            tips.append(c)
    used = set()
    for t in tips:
        rest = [v for v in far.data.vertices if v.index not in used and v.co.z < t.z * 0.45]
        if not rest:
            continue
        v = min(rest, key=lambda v: math.hypot(v.co.x - t.x, v.co.y - t.y) + 0.45 * abs(v.co.z - t.z))
        if math.hypot(v.co.x - t.x, v.co.y - t.y) < reach * 0.7 and (v.co - t).length < reach * 1.8 and v.co.z > t.z:
            v.co = t
            used.add(v.index)
    far.data.update()


def tone(p, n, foot, strata, seed, recess=0.0):
    """The colour of a plane of rock. foot: 0 at the lip .. 1 at the deepest point; recess: how far it lies behind the front."""
    from mathutils import noise
    q = noise.noise(Vector((p.x * 0.021, p.y * 0.021 + seed, p.z * 0.013)))
    t = clamp(foot + q * 0.16)
    c = lerp(WARM, MIDDLE, soft(0.0, 0.34, t)) if t < 0.34 else lerp(MIDDLE, VIOLET, soft(0.34, 0.66, t)) if t < 0.66 else lerp(VIOLET, FOOT, soft(0.66, 1.0, t))
    # planes: what looks up is light and warm, what looks down is dark and cool; the sides differ a little
    c = lerp(c, SUNNY, 0.62 * soft(0.15, 0.75, n.z))
    c = c * (1 - 0.16 * soft(0.05, 0.6, -n.z))
    side = 0.055 * n.x
    c = c * np.array([1 - side, 1 - side * 0.8, 1 - side * 0.35])
    # strata: thin beds, lighter and darker, a little out of level
    bed = p.z + 2.2 * noise.noise(Vector((p.x * 0.03, p.y * 0.03, seed * 3.1))) + p.x * 0.035
    c = c * (1 + 0.07 * math.sin(bed * 0.36 + seed) * (0.5 + 0.5 * math.sin(bed * 0.093 + seed * 1.7)))
    for z in strata:
        if -3.4 < bed - z < 0.4:
            c = lerp(c, SUNNY, 0.2 * (1 - foot * 0.6))
    c = lerp(c, DEEP_BLUE, clamp(recess) * 0.62)
    grain = noise.noise(Vector((p.x * 0.31 + seed, p.y * 0.31, p.z * 0.17)))
    return c * (1 + 0.09 * grain)


def paint(m, o, material, colour, smooth=16.0, **kw):
    """Gives every corner of the skin its colour (planes keep a tone of their own) and hands it to the model."""
    from mathutils import noise
    me = o.data
    me.update()
    ca = me.color_attributes.get("gt") or me.color_attributes.new("gt", "BYTE_COLOR", "CORNER")
    base = BASE if material == ROCK else np.ones(3)
    flat = np.ones((len(me.loops), 4), np.float32)
    for f in me.polygons:
        k = noise.cell(Vector((f.center.x * 0.4, f.center.y * 0.4, f.center.z * 0.2)))
        own = colour(f.center, f.normal) * (1 + 0.13 * k)
        for i in f.loop_indices:
            c = colour(me.vertices[me.loops[i].vertex_index].co, f.normal) * 0.6 + own * 0.4
            flat[i, :3] = np.clip(c / base, 0, 1)
    ca.data.foreach_set("color_srgb", flat.reshape(-1))
    return m.add(material, o, smooth=smooth, **kw)


# --- curtains -----------------------------------------------------------------------------------------------------------------

HALF, STEP = 42.0, 70.0
#        depth, peaks (x, share of the depth, half width), bulge, seed
CLIFFS = {
    "CliffA": (150, [(-22, 0.82, 26), (9, 1.0, 26), (31, 0.66, 20)], 5.6, 11),
    "CliffB": (190, [(-27, 0.6, 22), (-6, 1.0, 27), (24, 0.8, 24)], 6.6, 23),
    "CliffC": (230, [(-24, 0.72, 24), (5, 0.66, 20), (20, 1.0, 26)], 7.4, 37),
    "CliffD": (120, [(-26, 0.86, 24), (-2, 0.74, 20), (21, 1.0, 26)], 5.0, 41),
    "CliffE": (260, [(-20, 0.7, 22), (2, 1.0, 28), (28, 0.6, 22)], 8.0, 59),
    "CliffF": (170, [(-25, 1.0, 25), (3, 0.62, 20), (24, 0.86, 24)], 6.2, 67),
}


def curtain(name):
    depth, peaks, bulge, seed = CLIFFS[name]
    rnd = random.Random(seed)

    def ends(x):
        return max(0.0, abs(x) - 24) / 18

    def deep(x):  # how far down the rock goes here
        d = max(max(0.0, share * (1 - (abs(x - at) / wide) ** 1.15 * 0.72)) for at, share, wide in peaks)
        return depth * max(0.3, d) * (1 - 0.34 * clamp(ends(x)) ** 2)

    def lean(x0, y0, slope, shift):
        def axis(z):
            s = clamp(-z / depth)
            e = np.interp(s, [0, 0.07, 0.2, 0.36, 0.6, 1.0], [0.1, -0.35, -1.0, -0.72, 0.25, 1.15]) * bulge
            return x0 + slope * z + shift * math.sin(z * 0.05 + x0), y0 + float(e) + 9.5 * clamp(ends(x0), 0, 1.15) ** 1.5
        return axis

    levels = [-(9 + 0.0 * i) - i * (depth * 0.085 + 5) + rnd.uniform(-3, 3) for i in range(9)]
    levels = [z for z in levels if z > -depth * 0.86]
    all_, ledges = [], []
    grow = 1 + max(0, depth - 130) * 0.0034

    def add(x, y, top, tip, rx, ry, sides=6, steps=0.5, slant=0.0, blunt=0.0, slope=None, hang=0.0):
        rx = min(rx, HALF + 1.5 - abs(x)) if abs(x) > 30 else rx
        s = Shard(rnd, lean(x, y, rnd.uniform(-0.03, 0.03) if slope is None else slope, rnd.uniform(0, 0.7)), top, tip, max(2.2, rx), ry, -90 + x * 0.5, sides, levels, steps, slant, blunt, hang=hang)
        all_.append(s)
        return s

    # the big stalactites
    for at, share, wide in peaks:
        add(at, 8.5, -1.6, -deep(at), wide * 0.5, 11.5, 8, 0.4)
    # the back row closes the wall
    x = -38.0
    while x < 38.5:
        add(x + rnd.uniform(-1.5, 1.5), 9.5 + rnd.uniform(-1.5, 1.5), -1.6, -deep(x) * rnd.uniform(0.66, 0.97), rnd.uniform(6.5, 9.0), rnd.uniform(8, 10), 6, 0.3)
        x += rnd.uniform(6.0, 8.0)
    # the feathers: points at every height, the lower ones farther back, each covered above by those before it
    rows = max(5, round(depth / (20 * grow)))
    for r in range(rows):
        share = (r + 0.7) / rows
        x = -37.5 + (r % 2) * 4 + rnd.uniform(-1, 1)
        while x < 38:
            d = deep(x)
            q = clamp(share + rnd.uniform(-0.07, 0.07), 0.08, 0.96)
            tip = -d * q
            long = rnd.uniform(26, 44) * grow + 0.14 * d + (12 if rnd.random() < 0.25 else 0)
            top = tip + long
            y = lerp(-0.6, 9.6, q ** 0.8) + rnd.uniform(-2.0, 1.6)
            wide = rnd.uniform(4.2, 8.4) * grow
            ledge = top < -10 and q < 0.62 and rnd.random() < 0.36
            if ledge:
                y -= 2.0
            s = add(x + rnd.uniform(-1.6, 1.6), y, min(-1.9, top), tip, wide, rnd.uniform(4.4, 6.6), 7 if rnd.random() < 0.3 else 6, 0.3, slant=rnd.uniform(0.5, 2.2) if ledge else 0, hang=0.72)
            if ledge:
                ledges.append(s)
            x += rnd.uniform(6.4, 10.5) * grow

    o = union(all_)
    chisel(o, seed, 0.85)

    def hidden(c, n):
        if c.z > -3.6 and n.z > 0.6:
            return True
        return n.y > 0.12 and (c.y > 4 + 9 * ends(c.x) ** 2) and c.z > -0.5 * deep(c.x) or c.y > 14 + 9 * ends(c.x) ** 2 and n.y > 0.5 and c.z > -0.7 * deep(c.x)

    now, n = carve(o, hidden, 5200 if depth < 200 else 5700, 13.0 if depth < 200 else 15.0)
    print("[rock] %s shards %d, skin %d -> %d" % (name, len(all_), now, n))
    tree = BVHTree.FromPolygons([tuple(v.co) for v in o.data.vertices], [tuple(f.vertices) for f in o.data.polygons])

    def face(x, z, miss=None):
        hit = tree.ray_cast(Vector((x, -80, z)), Vector((0, 1, 0)))[0]
        return miss if hit is None else hit.y

    # how far each point lies behind the blades around it: flutes are deep and blue
    gx, gz = np.arange(-46, 46.1, 2.0), np.arange(-depth - 4, 0.1, 3.0)
    map_ = np.array([[face(x, z, 40.0) for x in gx] for z in gz])
    pad = np.pad(map_, ((3, 3), (3, 3)), mode="edge")
    near = np.min([pad[a:a + map_.shape[0], b:b + map_.shape[1]] for a in range(7) for b in range(7)], 0)

    def shade(p, n_):
        i, j = int(clamp(round((p.z + depth + 4) / 3.0), 0, len(gz) - 1)), int(clamp(round((p.x + 46) / 2.0), 0, len(gx) - 1))
        return tone(p, n_, clamp(-p.z / (0.35 * depth + 0.65 * deep(p.x)) * 0.92), levels, seed, (p.y - near[i, j] - 2.5) / 9)

    m = Model(name)
    paint(m, o, ROCK, shade)
    lip(m, rnd, face, seed)
    for s in ledges:
        tufts(m, rnd, s)
    m.save(ao=0.66, reach=34, rays=36, ground=None)

    far_skin = bpy.data.objects.new("far", o.data.copy())
    bpy.context.scene.collection.objects.link(far_skin)
    carve(far_skin, lambda c, n_: False, 330, 400.0)
    pin(far_skin, o)
    f = Model(name)
    paint(f, far_skin, "Paint", lambda p, n_: shade(p, n_) * 0.95, smooth=5)
    lip(f, random.Random(seed), face, seed, far=True)
    f.save(ao=0.62, reach=34, rays=24, ground=None, far=True)
    look(name, depth)


def look(name, depth):
    eye = [((-50, -210 - depth * 0.35, 6), (0, 0, -depth * 0.47), 46), ((26, -58, 12), (-4, 0, -16), 30), ((-24, -46, -depth * 0.55), (2, 0, -depth * 0.4), 26)]
    assemble(name, [(name, 0, 0, 0, 0)], eye, people=[(6, 1.5, 0.1), (-14, 2.5, 0.1)], floor=False, size=(960, 600), samples=40)
    assemble(name + ".far", [(name + ".far", 0, 0, 0, 0)], eye[:1], people=[(6, 1.5, 0.1)], floor=False, size=(960, 600), samples=32)


def raw_open(verts, faces):
    me = bpy.data.meshes.new("far")
    me.from_pydata([tuple(v) for v in verts], [], [tuple(f) for f in faces])
    me.update()
    o = bpy.data.objects.new("far", me)
    bpy.context.scene.collection.objects.link(o)
    return o


LAWN = ("#8fbf57", "#7db04b", "#9ccb62", "#6fa343")


def lip(m, rnd, face, seed, far=False):
    """The lawn that rolls over the edge, with a ragged hem, and what hangs from it."""
    from mathutils import noise
    step = 4.0 if far else 2.8
    n = round(2 * HALF / step)
    xs = [-HALF + 2 * HALF * i / n for i in range(n + 1)]
    line = [min(face(x + d, z, 9.0) for d in (-1.2, 0, 1.2) for z in (-3.2, -5.0)) for x in xs]
    line = [min(line[max(0, i - 1)], line[i], line[min(n, i + 1)]) * 0.55 + sum(line[max(0, i - 1):i + 2]) / len(line[max(0, i - 1):i + 2]) * 0.45 for i in range(n + 1)]
    verts, faces = [], []
    if far:
        rows = [(9.0, -1.0), (1.8, 0.1), (-1.4, -1.6), (-0.9, -4.6)]
    else:
        rows = [(9.0, -1.2), (6.0, 0.05), (1.8, 0.12), (0.2, -0.35), (-1.05, -1.5), (-1.35, -2.9), (-0.55, -4.0), (1.0, -3.6)]
    k = len(rows)
    for i, x in enumerate(xs):
        hem = rnd.uniform(-1.4, 2.6) + 2.4 * noise.noise(Vector((x * 0.12, seed, 0))) if far else (1.5 if i % 2 else -0.7) * rnd.uniform(0.5, 1.2) + 1.6 * noise.noise(Vector((x * 0.12, seed, 0)))
        swell = 0.6 * noise.noise(Vector((x * 0.21, seed + 5, 0)))
        for j, (y, z) in enumerate(rows):
            yy = line[i] + y - (swell if 1 < j < 6 else 0) if j > 1 or far else max(line[i] + y, 6.0 + j * -2)
            verts.append((x, yy, z - (hem if j >= k - (1 if far else 3) else hem * 0.4 if j == k - (2 if far else 4) else 0)))
    for i in range(n):
        for j in range(k - 1):
            a, b = i * k + j, (i + 1) * k + j
            faces.append((a, a + 1, b + 1, b))
    if far:
        o = m.mesh("Paint", verts, faces, smooth=40)
        m.tint(o, lambda p: tuple(v * (1.0 if p.z > -1 else 0.8 if p.z > -3 else 0.56) * (0.92 + 0.16 * noise.noise(Vector((p.x * 0.3, seed + 9, p.z * 0.3)))) for v in rgb("#688741")))
        return
    o = m.mesh("Lawn", verts, faces, smooth=70)
    m.tint(o, lambda p: tuple(v * (1.0 if p.z > -1 else 0.96 - 0.09 * (-p.z - 1)) for v in (0.98, 1.0, 0.9)))
    # hanging green in clumps with bare rock between them, and a brush of grass along the edge
    cards = []
    x = -HALF + 1.0
    while x < HALF - 0.5:
        i = min(n - 1, int((x + HALF) / step))
        y0 = line[i]
        thick = noise.noise(Vector((x * 0.085, seed * 1.3, 2.0))) + 0.35 * noise.noise(Vector((x * 0.3, seed, 7.0)))
        if thick > -0.02:
            long = (4 + 30 * min(0.62, thick) * rnd.uniform(0.35, 1.25))
            half = rnd.uniform(1.2, 2.0)
            back = min(y0 - 1.3, (face(x, -4 - long * 0.7, y0) or y0) - 0.6) if long > 7 else y0 - 1.4
            cards.append((1, (x, (y0 - 1.5 + back) / 2, -1.6 - long / 2), (1, rnd.uniform(-0.45, 0.45), 0), (0, (y0 - 1.5 - back) / long, 1), half, long / 2, (0, -1, 0.5), DEEP[rnd.randrange(4)], 0.6, 0.98, 0.0, clamp(0.5 + long / 22, 0, 1)))
            if rnd.random() < 0.5:
                l = long * rnd.uniform(0.35, 0.6)
                cards.append((1, (x + rnd.uniform(-1, 1), y0 - 2.1, -1.0 - l / 2), (1, rnd.uniform(-0.4, 0.4), 0), (0, 0, 1), half * 1.1, l / 2, (0, -1, 0.6), FRESH[rnd.randrange(4)], 0.8, 1.0, 0.0, clamp(0.4 + l / 16, 0, 1)))
            for _ in range(4):
                s = rnd.uniform(0.9, 1.7)
                z = rnd.uniform(-3.6, 0.5)
                cards.append((0, (x + rnd.uniform(-1.6, 1.6), y0 - 1.5 - (0.5 if z < -0.6 else -0.9) + rnd.uniform(-0.5, 0.3), z), (1, rnd.uniform(-0.6, 0.6), rnd.uniform(-0.4, 0.4)), (rnd.uniform(-0.4, 0.4), -0.55, 0.8), s, s, (0, -0.8, 0.8), (FRESH if rnd.random() < 0.8 else DEEP)[rnd.randrange(4)], 0.84 + 0.04 * z, 1.0))
        elif rnd.random() < 0.7:
            s = rnd.uniform(0.9, 1.5)
            cards.append((2, (x, y0 + rnd.uniform(-0.9, 0.8), s * 0.6), (1, rnd.uniform(-0.6, 0.6), 0), (0, -0.2, 1), s * 1.1, s, (0, -0.5, 1), LAWN[rnd.randrange(4)], 0.7, 1.0))
        x += rnd.uniform(1.5, 2.7)
    m.cards(cards)


def tufts(m, rnd, s):
    """Green on a ledge."""
    ax, ay = s.axis(s.top)
    cards = []
    for i in range(rnd.choice((3, 4, 5))):
        w = rnd.uniform(1.5, 2.6)
        x, y = ax + rnd.uniform(-0.5, 0.5) * s.rx, ay - rnd.uniform(0.15, 0.6) * s.ry
        cards.append((0, (x, y, s.top + w * 0.35), (1, rnd.uniform(-0.6, 0.6), 0), (0, -0.4, 0.9), w, w, (0, -0.6, 0.9), (FRESH + LAWN)[rnd.randrange(8)], 0.72, 1.0))
    l = rnd.uniform(5, 11)
    cards.append((1, (ax + rnd.uniform(-0.3, 0.3) * s.rx, ay - s.ry * 1.0, s.top - l / 2 + 0.6), (1, 0, 0), (0, -0.1, 1), 1.9, l / 2, (0, -1, 0.5), DEEP[rnd.randrange(4)], 0.7, 1.0, 0, 1))
    m.cards(cards)


# --- free stalactites ----------------------------------------------------------------------------------------------------------

#          length, half across x and y, points (x, y, share), seed
SPIKES = {
    "SpikeA": (110, 27, 21, [(0, 0, 1.0), (-15, 4, 0.66), (13, -5, 0.74), (3, 11, 0.5)], 5),
    "SpikeB": (84, 33, 22, [(-10, -2, 1.0), (15, 3, 0.82), (2, 8, 0.6), (-24, 5, 0.5)], 9),
    "SpikeC": (62, 20, 20, [(2, 0, 1.0), (-10, -5, 0.62), (8, 9, 0.55)], 14),
}


def cluster(rnd, length, half_x, half_y, points, top=0.0, rows=3, broad=6.0, first=None, levels=()):
    """Blades around several points: a body that hangs free. first(x, y): how high its upper end is there."""
    all_ = []

    def deep(x, y):
        best = 0.0
        for px, py, share in points:
            d = math.hypot((x - px) / half_x, (y - py) / half_y)
            best = max(best, share * (1 - min(1, d) ** 0.85 * 0.8))
        edge = math.hypot(x / half_x, y / half_y)
        return length * max(0.2, best) * (1 - 0.25 * clamp(edge - 0.6))

    def still(x, y, inward=0.0):
        return lambda z: (x * (1 - inward * clamp((top - z) / length)), y * (1 - inward * clamp((top - z) / length)))

    for px, py, share in points:
        all_.append(Shard(rnd, still(px, py), top, top - length * share, half_x * 0.42, half_y * 0.46, rnd.uniform(0, 360), 8, levels, 0.4, full=True))
        for i in range(5):  # blades that lie on it, at different heights
            a = i / 5 * 2 * math.pi + rnd.uniform(-0.4, 0.4)
            k = rnd.uniform(0.16, 0.26)
            x, y = px + math.cos(a) * half_x * k, py + math.sin(a) * half_y * k
            w = broad * rnd.uniform(0.55, 0.85)
            low = top - length * share * rnd.uniform(0.5, 0.9)
            all_.append(Shard(rnd, still(x, y, 0.2), min(top, low + length * 0.42), low, w, w * 0.8, math.degrees(a), 6, levels, 0.2, hang=0.4))
    for r in range(rows):
        q = 1 - (r + 0.5) / rows  # from the rim inwards
        n = max(4, round(2 * math.pi * (0.32 + 0.55 * q) * (half_x + half_y) / 2 / (broad * 1.55)))
        for i in range(n):
            a = (i + 0.5 * (r % 2)) / n * 2 * math.pi + rnd.uniform(-0.16, 0.16)
            k = 0.3 + 0.55 * q + rnd.uniform(-0.05, 0.05)
            x, y = math.cos(a) * half_x * k, math.sin(a) * half_y * k
            d = deep(x, y)
            w = broad * rnd.uniform(0.75, 1.3)
            all_.append(Shard(rnd, still(x, y, 0.12), top, top - d * rnd.uniform(0.42, 1.0), w, w * rnd.uniform(0.75, 1.0), math.degrees(a), 6, levels, 0.4, hang=0.65))
            if r == 0 or rnd.random() < 0.4:  # a short one before it
                b = a + rnd.uniform(-0.2, 0.2)
                x, y = math.cos(b) * half_x * (k + 0.07), math.sin(b) * half_y * (k + 0.07)
                w *= rnd.uniform(0.6, 0.85)
                all_.append(Shard(rnd, still(x, y, 0.1), top, top - d * rnd.uniform(0.25, 0.5), w, w * 0.8, math.degrees(b), 6, levels, 0.3, hang=0.8))
    return all_, deep


def spike(name):
    length, hx, hy, points, seed = SPIKES[name]
    rnd = random.Random(seed)
    levels = [-length * q + rnd.uniform(-3, 3) for q in (0.12, 0.27, 0.43, 0.6)]
    shards, deep = cluster(rnd, length, hx, hy, points, levels=levels, rows=3, broad=5.4 + length * 0.018)
    o = union(shards)
    chisel(o, seed, 0.7)
    now, n = carve(o, lambda c, n_: c.z > -1.2 and n_.z > 0.7, 1980, 16.0)
    print("[rock] %s shards %d, skin %d -> %d" % (name, len(shards), now, n))

    def shade(p, n_):
        k = clamp((math.hypot(p.x / hx, p.y / hy) - 0.3) / 0.6)
        return tone(p, n_, clamp(0.3 + 0.62 * -p.z / length), levels, seed, 0.55 * (1 - k) * clamp(1 + p.z / length * 1.4))

    m = Model(name)
    paint(m, o, ROCK, shade)
    m.save(ao=0.66, reach=26, rays=36, ground=None)
    f = Model(name)
    far_skin = bpy.data.objects.new("far", o.data.copy())
    bpy.context.scene.collection.objects.link(far_skin)
    carve(far_skin, lambda c, n_: False, 158, 400.0)
    pin(far_skin, o, 11.0, 6)
    paint(f, far_skin, "Paint", lambda p, n_: shade(p, n_) * 0.95, smooth=5)
    f.save(ao=0.6, reach=26, rays=24, ground=None, far=True)
    assemble(name, [(name, -40, 0, 0, 0), (name + ".far", 40, 0, 0, 0)], [((0, -190, -length * 0.75), (0, 0, -length * 0.45), 38)], people=[(0, -10, -3)], floor=False, size=(960, 600), samples=40)


# --- garden rocks -------------------------------------------------------------------------------------------------------------

def stone(m, rnd, at, size, seed, triangles, moss=0.0, dark=0.0):
    """A boulder: a few blunt crystals grown together, chipped, half in the ground."""
    x, y, h = size
    shards = []
    for i in range(6):
        a = i * 2.4 + rnd.uniform(-0.3, 0.3)
        k = 0 if i == 0 else rnd.uniform(0.2, 0.32)
        w = (0.62 if i == 0 else rnd.uniform(0.3, 0.46))
        top = h * (1 if i == 0 else rnd.uniform(0.45, 0.85))
        cx, cy = math.cos(a) * x * k, math.sin(a) * y * k
        lx, ly = rnd.uniform(-0.12, 0.12), rnd.uniform(-0.12, 0.12)
        shards.append(Shard(rnd, (lambda cx, cy, lx, ly: lambda z: (cx + lx * z, cy + ly * z))(cx, cy, lx, ly), top, -h * 1.5, x * w, y * w, rnd.uniform(0, 360), 6, (), 0, slant=rnd.uniform(-0.12, 0.12) * h, full=True))
    o = union(shards)
    chisel(o, seed, 0.05 * min(x, y), (1.6 / x, 1.6 / x, 1.2 / x), max(x, y) * 0.13)
    carve(o, lambda c, n: c.z < -0.12 * h, triangles, 40.0)
    low = min(v.co.z for v in o.data.vertices)

    def shade(p, n):
        c = tone(Vector((p.x * 3, p.y * 3, p.z * 3)), n, 0.42 - 0.3 * p.z / h + dark, [], seed)
        green = soft(0.55, 0.9, n.z) * moss * soft(0.3, 0.8, p.z / h)
        return lerp(c, np.array(rgb("#8a9a5a")), green)
    paint(m, o, ROCK, shade, smooth=22)
    o.data.transform(Matrix.Translation(at))
    return low


def grass_round(m, rnd, r, n, x=0.0, y=0.0, ry=None):
    cards = []
    for i in range(n):
        a = i * 2 * math.pi / n + rnd.uniform(-0.3, 0.3)
        s = rnd.uniform(0.5, 0.85)
        p = (x + math.cos(a) * r, y + math.sin(a) * (ry or r), s * 0.75)
        cards.append((2, p, (math.sin(a), -math.cos(a), 0), (0, 0, 1), s, s * 1.05, (-math.cos(a) * 0.5, -math.sin(a) * 0.5, 0.8), LAWN[rnd.randrange(4)], 0.72, 1.0))
    m.cards(cards)


STONES = {
    #            size, seed, triangles, moss, grass, solid (x, up, south, sizes)
    "BoulderA": ((5.0, 4.2, 3.2), 211, 230, 0.5, 8, (0, 1.4, 0, 3.9, 2.8, 3.3)),
    "BoulderB": ((9.0, 7.0, 5.6), 224, 230, 0.6, 10, (0, 2.5, 0, 7.0, 5.0, 5.4)),
    "WildRock": ((6.6, 5.4, 3.4), 233, 150, 0.8, 8, (0, 1, 0, 5.2, 2.6, 4.4)),
    "WildRock2": ((5.0, 4.4, 5.6), 246, 150, 0.7, 7, (0, 2.0, 0, 3.8, 4.2, 3.4)),
}


def stones(name):
    size, seed, triangles, moss, grass, solid = STONES[name]
    rnd = random.Random(seed)
    m = Model(name)
    stone(m, rnd, (0, 0, 0), size, seed, triangles, moss)
    grass_round(m, rnd, size[0] * 0.6, grass, ry=size[1] * 0.6)
    m.solid(*solid)
    m.save(ao=0.6, reach=5, rays=30, ground=0.0)


# --- small floating rocks -----------------------------------------------------------------------------------------------------

#              across x, y, depth, seed
ISLETS = {"RockIsletA": (26, 22, 27, 301), "RockIsletB": (40, 33, 40, 318), "RockIsletC": (60, 46, 56, 333)}


def islet(name):
    """A crumb of the island: lawn, a tree or two, flowers, a body of blades that comes to a point below."""
    import greens, greens_beds
    ax, ay, depth, seed = ISLETS[name]
    rnd = random.Random(seed)
    hx, hy = ax / 2, ay / 2
    levels = [-depth * q for q in (0.2, 0.42, 0.62)]
    points = [(-0.06 * ax, 0, 1.0), (0.2 * ax, 0.06 * ay, 0.72), (-0.26 * ax, -0.05 * ay, 0.62), (0.05 * ax, -0.2 * ay, 0.55)][:3 if ax < 30 else 4]
    shards, deep = cluster(rnd, depth, hx * 1.04, hy * 1.04, points, top=-1.0, rows=3, broad=1.7 + ax * 0.05, levels=levels)
    o = union(shards)
    chisel(o, seed, 0.3 + ax * 0.006, (0.3, 0.3, 0.15), 2.0 + ax * 0.05)
    tree = BVHTree.FromPolygons([tuple(v.co) for v in o.data.vertices], [tuple(f.vertices) for f in o.data.polygons])
    now, n = carve(o, lambda c, n_: c.z > -1.8 and n_.z > 0.6, {26: 1900, 40: 1750, 60: 1520}[ax], 14.0)

    def shade(p, n_):
        k = clamp((math.hypot(p.x / hx, p.y / hy) - 0.25) / 0.6)
        return tone(p, n_, clamp(0.12 + 0.8 * -p.z / depth), levels, seed, 0.6 * (1 - k) * clamp(1 + p.z / depth * 1.4))
    m = Model(name)
    paint(m, o, ROCK, shade)
    # the lawn: follows the rim of the rock and rolls over it
    count = 26 if ax < 30 else 32 if ax < 50 else 38
    rim_ = []
    for i in range(count):
        a = 2 * math.pi * i / count
        d = Vector((math.cos(a), math.sin(a), 0))
        best = 0.0
        for z in (-1.6, -2.6, -3.6):
            hit = tree.ray_cast(Vector((d.x * ax * 1.5, d.y * ax * 1.5, z)), -d)[0]
            if hit:
                best = max(best, math.hypot(hit.x, hit.y))
        rim_.append(best or hx * 0.8)
    rim_ = [max(rim_[i], (rim_[i - 1] + rim_[(i + 1) % count]) / 2) for i in range(count)]
    knoll = 0.009 * ax

    def ground(x, y):
        a = math.atan2(y, x)
        r_ = rim_[int(round(a / (2 * math.pi) * count)) % count]
        k = math.hypot(x, y) / r_
        return knoll * (1 - soft(0.0, 0.9, k)) * 0.6 * (1 + 0.5 * math.sin(x * 0.3 + 1))

    def lawn(steps, hem):
        verts, faces = [(0, 0, ground(0, 0))], []
        for j, (k, out, z) in enumerate(steps):
            for i in range(count):
                a = 2 * math.pi * i / count
                q = rim_[i] * k + out
                x, y = math.cos(a) * q, math.sin(a) * q
                drop = (hem * (1.3 if i % 2 else -0.5) * rnd.uniform(0.5, 1.2)) if j == len(steps) - 1 else 0
                verts.append((x, y, (ground(x, y) if out <= 0 else 0) + z - drop))
        faces += [(0, 1 + i, 1 + (i + 1) % count) for i in range(count)]
        for j in range(len(steps) - 1):
            for i in range(count):
                a, b = 1 + j * count + i, 1 + j * count + (i + 1) % count
                faces.append((a, a + count, b + count, b))
        return verts, faces
    lv, lf = lawn([(0.55, 0, 0), (0.94, 0, -0.1), (1.0, 0.75, -1.2), (1.0, 0.45, -2.5)], 0.9)
    g = m.mesh("Lawn", lv, lf, smooth=70)
    m.tint(g, lambda p: tuple(v * (1.0 if p.z > -0.6 else 0.82) for v in (0.98, 1.0, 0.9)))
    # green over the rim
    cards = []
    for i in range(count):
        a = 2 * math.pi * (i + rnd.uniform(-0.3, 0.3)) / count
        d, t = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
        r_ = rim_[int(round(a / (2 * math.pi) * count)) % count] + 0.9
        if noise_at(a * 2.1 + seed) > -0.05:
            l = rnd.uniform(2.5, 7.0) * (0.7 + ax * 0.008)
            cards.append((1, d * r_ + Vector((0, 0, -0.9 - l / 2)), t, (0, 0, 1), rnd.uniform(1.0, 1.6), l / 2, d + Vector((0, 0, 0.5)), (DEEP + FRESH)[rnd.randrange(8)], 0.75, 1.0, 0, 1))
            for _ in range(2):
                s = rnd.uniform(0.9, 1.4)
                cards.append((0, d * (r_ + 0.1) + t * rnd.uniform(-1, 1) + Vector((0, 0, rnd.uniform(-2.3, -0.7))), t, (d * -0.5 + Vector((0, 0, 0.85))), s, s, d + Vector((0, 0, 0.8)), FRESH[rnd.randrange(4)], 0.8, 1.0))
    P, V, W = greens.PINK, greens.VIOLET_, greens.WHITE_

    def drift(x, y, wide, n_, tones):
        for i in range(n_):
            a, k = i * 2.39996, math.sqrt((i + 0.5) / n_) * wide
            q = Vector((x + math.cos(a) * k, y + math.sin(a) * k * 0.8, 0))
            q.z = ground(q.x, q.y) + (0.3 if i % 3 == 0 else rnd.uniform(0.5, 0.9))
            greens_beds.spray(cards, rnd, q, (math.cos(a) * 0.5, math.sin(a) * 0.5, 1), rnd.uniform(0.5, 0.75), "fresh" if i % 3 == 0 else tones, rnd.uniform(0.6, 1), 0 if i % 3 == 0 else 3)

    def small_tree(x, y, high, across, colours, seed_, bloom=None, share=0.0, cards_=95):
        z = ground(x, y)
        c = greens.Crown((x, y, z + high * 0.66), (across / 2, across / 2, high * 0.34), seed_)
        c.lobe(c.c + Vector((0, 0, high * 0.05)), across * 0.31)
        c.ring(4, -0.2, 0.56, across * 0.23)
        greens.stem(m, (x, y, z), high * 0.62, high * 0.042, (0.3, 0.2), [(at + (c.c - at) * 0.3, 0.4) for at, _, _ in c.lobes[1:3]], 5, seed=seed_)
        kept, c.lobes = c.lobes, c.lobes[:3]
        c.cores(m, bloom or colours)
        c.lobes = kept
        c.leaves(m, colours, cards_, across * 0.17, bloom, share, across * 0.175)
    far_trees = []
    if name == "RockIsletA":
        small_tree(-2.5, 1.5, 12, 10, "rose", 5, "rose", 0.75, 110)
        drift(5, -3, 2.6, 18, V)
        drift(-6.5, -4, 1.8, 12, W)
        far_trees = [((-2.5, 1.5, 8), (4.4, 4.4, 3.8), "rose")]
        m.solid(-2.5, 4, -1.5, 1.3, 8, 1.3)
    elif name == "RockIsletB":
        small_tree(-8, 3, 14.5, 12, "fresh", 6, cards_=115)
        greens.flame(m, (9.5, 6, ground(9.5, 6)), 14, 1.7, 75, 7, 1.25, 6)
        greens.flame(m, (12.6, 2, ground(12.6, 2)), 10.5, 1.4, 55, 8, 1.15, 6)
        drift(2, -7, 3.2, 26, P)
        drift(-11, -4.5, 2.2, 14, V)
        far_trees = [((-8, 3, 9.6), (5.4, 5.4, 4.8), "fresh"), ((9.5, 6, 7), (1.8, 1.8, 7), "cypress"), ((12.6, 2, 5.4), (1.5, 1.5, 5.4), "cypress")]
        m.solid(-8, 4, -3, 1.5, 8, 1.5)
    else:
        z = ground(6, 4)
        half = 3.6
        # a ruin: one arch of ivory still stands, its neighbour is broken off
        first = len(m.objects)
        arch(m, (0, 0, 0), 11, 12.2, half, 6.2, 2.0, n=8, mould=0.6, brass=False)
        m.box("WhiteStone", (0.4, 0, 12.55), (10.4, 2.7, 0.8), bevel=0.15)
        for x, high, tilt in ((9.6, 7.2, 3), (-9.0, 3.4, -4)):
            q = len(m.objects)
            m.box("WhiteAshlar", (0, 0, high / 2), (2.4, 2.0, high), bevel=0.12, skip="d")
            m.box("WhiteAshlar", (0.35, 0.1, high + 0.55), (1.5, 1.7, 1.2), 14, bevel=0.15, skip="d")
            for w in m.objects[q:]:
                w.data.transform(Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(math.radians(tilt), 4, "Y"))
        m.box("WhiteAshlar", (4.4, -4.6, 0.6), (2.6, 1.6, 1.5), 32, bevel=0.15, skip="d")
        for w in m.objects[first:]:
            w.data.transform(Matrix.Translation((5, 5, z - 0.3)) @ Matrix.Rotation(math.radians(-14), 4, "Z"))
        small_tree(-15, 2, 16, 14, "rose", 9, "rose", 0.75, 105)
        greens.flame(m, (-6, 11.5, ground(-6, 11.5)), 15, 1.8, 60, 11, 1.4, 6)
        drift(-3, -9, 3.4, 22, V)
        drift(15, -7, 3.0, 18, P)
        far_trees = [((-15, 2, 10.6), (6.2, 6.2, 5.2), "rose"), ((-6, 11.5, 7.5), (1.9, 1.9, 7.5), "cypress")]
        q = math.radians(-14)
        for lx, wide, high in ((-4.55, 1.9, 12), (4.55, 1.9, 12), (9.6, 2.4, 8), (-9.0, 2.4, 4)):
            m.solid(5 + lx * math.cos(q), z + high / 2, -(5 + lx * math.sin(q)), wide, high, 2.2, -14)
        m.solid(-15, 4, -2, 1.7, 8, 1.7)
    m.cards(cards)
    for x, y, w, d in ((0, 0, 0.98, 1.12), (0, 0, 1.44, 0.62), (0, 0, 0.5, 1.5), (0, 0, 1.26, 0.9)):
        r_ = sum(rim_) / len(rim_) * 1.17
        m.solid(0, -1.5, 0, r_ * w * ax / math.sqrt(ax * ay), 3.0, r_ * d * ay / math.sqrt(ax * ay))
    m.save(ao=0.62, reach=16, rays=32, ground=None)

    f = Model(name)
    far_skin = bpy.data.objects.new("far", o.data.copy())
    bpy.context.scene.collection.objects.link(far_skin)
    carve(far_skin, lambda c, n_: False, 118, 400.0)
    pin(far_skin, o, 0.24 * ax, 5)
    paint(f, far_skin, "Paint", lambda p, n_: shade(p, n_) * 0.95, smooth=5)
    keep = rim_
    n_ = 14
    verts = [(0, 0, knoll * 0.6)] + [(math.cos(2 * math.pi * i / n_) * (keep[round(i * count / n_) % count] + 0.6), math.sin(2 * math.pi * i / n_) * (keep[round(i * count / n_) % count] + 0.6), z) for z in (-0.4, -2.6) for i in range(n_)]
    g = f.mesh("Paint", verts, [(0, 1 + i, 1 + (i + 1) % n_) for i in range(n_)] + [(1 + i, 1 + n_ + i, 1 + n_ + (i + 1) % n_, 1 + (i + 1) % n_) for i in range(n_)], smooth=50, ao=False)
    f.tint(g, lambda p: tuple(v * (1 if p.z > -1 else 0.72) for v in rgb("#708a43")))
    for at, radii, colours in far_trees:
        if colours != "cypress":
            w = f.cylinder("Paint", (at[0], at[1], 0), (at[0], at[1], at[2]), 0.7, 0.55, 3, False, ao=False)
            f.tint(w, lambda p: rgb("#5b4433"))
        greens.ico(f, at, radii, (lambda at, radii, colours: lambda p: tuple(np.clip(greens.ramp(colours, 0.5 + 0.5 * (p.z - at[2]) / radii[2]) * 0.76, 0, 1)))(at, radii, colours), 1, 3, 0.05)
    if name == "RockIsletC":
        q = Matrix.Translation((5, 5, z)) @ Matrix.Rotation(math.radians(-14), 4, "Z")
        for bx in ((-4.5, 0, 5.5, 2, 2, 11), (4.5, 0, 5.5, 2, 2, 11), (0, 0, 11.6, 11, 2.2, 2.6), (9.6, 0, 4, 2.4, 2, 8)):
            w = f.box("Paint", bx[:3], bx[3:], colour="#d9cfba", skip="d")
            w.data.transform(q)
    f.save(ao=0.5, reach=14, rays=20, ground=None, far=True)
    assemble(name, [(name, 0, 0, 0, 0), (name + ".far", ax * 1.25, 0, 0, 0)], [((ax * 0.55, -ax * 2.7, ax * 0.42), (ax * 0.62, 0, -depth * 0.22), 34)], people=[(1.5, -hy * 0.45, 0.2)], floor=False, size=(1280, 720), samples=48)


def noise_at(v):
    from mathutils import noise
    return noise.noise(Vector((v, 1.7, 4.1)))


if __name__ == "__main__":
    for table, make in ((CLIFFS, curtain), (SPIKES, spike), (STONES, stones), (ISLETS, islet)):
        for name in table:
            if wanted(name):
                reset()
                make(name)
    if wanted("StoneScene"):
        reset()
        assemble("StoneScene", [("BoulderA", -9, 0, 0, 20), ("BoulderB", 0, 0, 0, 0), ("WildRock", 10, 0, 0, 0), ("WildRock2", 18, 0, 0, 30)], [((4, -36, 10), (4, 0, 2), 32)], people=[(-5, -3, 0)], size=(960, 540), samples=40)
