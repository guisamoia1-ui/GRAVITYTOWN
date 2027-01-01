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
FAR_ROCK = "FarRock"  # the same without relief: what stands out by less than a stud only flickers from afar
WARM, MIDDLE, VIOLET, FOOT = (np.array(rgb(c)) for c in ("#b3a592", "#978c82", "#837b85", "#686174"))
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
    base = BASE if material in (ROCK, FAR_ROCK) else np.ones(3)
    flat = np.ones((len(me.loops), 4), np.float32)
    for f in me.polygons:
        k = noise.cell(Vector((f.center.x * 0.4, f.center.y * 0.4, f.center.z * 0.2)))
        own = colour(f.center, f.normal) * (1 + 0.13 * k)
        for i in f.loop_indices:
            c = colour(me.vertices[me.loops[i].vertex_index].co, f.normal) * 0.6 + own * 0.4
            flat[i, :3] = np.clip(c / base, 0, 1)
    ca.data.foreach_set("color_srgb", flat.reshape(-1))
    return m.add(material, o, smooth=smooth, **kw)


# --- beds ---------------------------------------------------------------------------------------------------------------------

class Slab:
    """A block of a bed of rock (board S061-V06 ROCK): a box with broken corners, tilted as its bed is."""

    def __init__(self, rnd, at, half, tilt=(0.0, 0.0, 0.0), rough=0.16, narrow=0.0, cap=-1.0):
        """narrow: how much smaller it is at its foot (1: it ends in an edge)."""
        self.at, self.half, self.top = Vector(at), half, at[2] + half[2]
        points = []
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    k = 1 - narrow if sz < 0 else 1
                    c = Vector((sx * half[0] * k, sy * half[1] * k, sz * half[2]))
                    if rnd.random() < 0.3:
                        points.append(Vector([v * (1 - rnd.uniform(0, rough * 0.7)) for v in c]))
                        continue
                    cut = min(half) * rnd.uniform(0.15, 0.7)
                    for axis in range(3):  # a corner broken off: three points instead of one
                        q = c.copy()
                        q[axis] -= (1, 1, 1)[axis] * (sx, sy, sz)[axis] * cut * rnd.uniform(0.5, 1.5)
                        points.append(Vector([v * (1 - rnd.uniform(0, rough * 0.4)) for v in q]))
        turn_ = Matrix.Rotation(math.radians(tilt[1]), 3, "Y") @ Matrix.Rotation(math.radians(tilt[0]), 3, "X") @ Matrix.Rotation(math.radians(tilt[2]), 3, "Z")
        self.points = [self.at + turn_ @ p for p in points]
        for p in self.points:
            p.z = min(p.z, cap - 0.02 * p.x)  # nothing comes up through the lawn

    def mesh(self):
        bm = bmesh.new()
        for p in self.points:
            bm.verts.new(p)
        out = bmesh.ops.convex_hull(bm, input=bm.verts)
        bmesh.ops.delete(bm, geom=list({v for v in out["geom_interior"] + out["geom_unused"] if isinstance(v, bmesh.types.BMVert)}), context="VERTS")
        bm.verts.index_update()
        verts, faces = [tuple(v.co) for v in bm.verts], [tuple(v.index for v in f.verts) for f in bm.faces]
        bm.free()
        return verts, faces


MOSS, MOSS2 = np.array(rgb("#8b9c4c")), np.array(rgb("#66803c"))


def mossy(c, p, n, seed, much):
    """Moss lies on what looks up and creeps along the joints."""
    from mathutils import noise
    q = noise.noise(Vector((p.x * 0.09 + seed, p.y * 0.09, p.z * 0.09))) + 0.5 * noise.noise(Vector((p.x * 0.33, p.y * 0.33 + seed, p.z * 0.33)))
    t = clamp(soft(0.3, 0.75, n.z + 0.35 * q) * much)
    return lerp(c, lerp(MOSS2, MOSS, clamp(0.5 + q)), t * 0.86)


# --- curtains -----------------------------------------------------------------------------------------------------------------

HALF, STEP = 42.0, 70.0
#        depth, peaks (x, share of the depth, half width), the fall of the beds (degrees), share of it that is bedded, seed
CLIFFS = {
    "CliffA": (150, [(-20, 0.74, 30), (14, 1.0, 27), (35, 0.5, 18)], 15.0, 0.6, 11),
    "CliffB": (96, [(-27, 0.7, 24), (4, 1.0, 34), (33, 0.62, 20)], -12.0, 0.74, 23),
    "CliffC": (225, [(-30, 0.36, 20), (-6, 1.0, 27), (25, 0.62, 23)], 18.0, 0.5, 37),
}


def root(rnd, x, y, top, tip, rx, ry, tilt):
    """What hangs under the beds: blocks again, each smaller than the one it hangs from and a little aside, the last one a point."""
    out, high = [], top - tip
    z, n = top, max(3, min(6, round(high / 15)))
    cx, cy = x, y
    for i in range(n):
        t = i / n
        long = high / n * (1.25 if i == n - 1 else 1) * rnd.uniform(0.9, 1.1)
        k = (1 - t) ** 0.75
        last = i == n - 1
        half = (max(1.4, rx * k) * rnd.uniform(0.86, 1.12), max(1.4, ry * k) * rnd.uniform(0.86, 1.12), (z - tip if last else long * 1.3) / 2)
        out.append(Slab(rnd, (cx, cy, z - half[2] + 0.2 * long), half, (rnd.uniform(-5, 5), tilt * 0.4 + rnd.uniform(-5, 5), rnd.uniform(-35, 35)), 0.2, 0.93 if last else rnd.uniform(0.12, 0.34)))
        cx, cy, z = cx + rnd.uniform(-0.2, 0.2) * rx * k, cy + rnd.uniform(-0.1, 0.2) * ry * k, z - long
    return out


def curtain(name):
    """The flank of the island: beds of great blocks, each bed a step behind the one above it, and under them roots that hang, no
    two of a length. Ledges carry moss, grass and ivy."""
    depth, peaks, fall, bedded, seed = CLIFFS[name]
    rnd = random.Random(seed)

    def ends(x):
        return max(0.0, abs(x) - 24) / 18

    def deep(x):  # how far down the rock goes here
        d = max(max(0.0, share * (1 - (abs(x - at) / wide) ** 1.3 * 0.62)) for at, share, wide in peaks)
        return depth * max(0.3, d) * (1 - 0.3 * clamp(ends(x)) ** 2)

    def front(x, z):  # the line of the face: upright above, then it goes in under the land
        s = clamp(-z / depth)
        return float(np.interp(s, [0, 0.1, 0.24, 0.42, 0.62, 1.0], [0.6, -0.8, -1.0, 2.2, 6.6, 12.5])) + 9.5 * clamp(ends(x), 0, 1.15) ** 1.5

    all_, ledges, levels = [], [], []
    dip, z, row = math.tan(math.radians(fall)), -0.6, 0
    last = None
    while z > -depth * 0.9:
        high = rnd.choice((6.5, 9.5, 13, 16)) * rnd.uniform(0.88, 1.12) * (1 + 0.07 * row) if row else 8.0
        step = rnd.uniform(-1.6, 1.6) + (2.4 if row % 3 == 2 else -0.8 if row % 3 == 0 else 0.4)  # every third bed stands back: a ledge above it
        x = -HALF - 2 + rnd.uniform(-5, 0)
        levels.append(z)
        while x < HALF + 1:
            wide = high * rnd.choice((0.9, 1.3, 1.7, 2.3, 3.0)) * rnd.uniform(0.88, 1.12)
            if x + wide > HALF - 4:
                wide = HALF + 2 - x
            cx = x + wide / 2
            cz = z - high / 2 - dip * cx * (0.35 if row == 0 else 1)
            x += wide
            if -cz > deep(cx) * (bedded + rnd.uniform(-0.09, 0.09)) and row > 1:
                continue
            tall = high * (1.95 if rnd.random() < 0.16 and row and wide < high * 2 else rnd.uniform(1.16, 1.36))
            f = front(cx, cz) + step + rnd.uniform(-1.7, 1.7)
            back = 17 + 9 * clamp(ends(cx), 0, 1.1) ** 1.5
            cz = min(cz, -0.4 - tall / 2)
            way = (rnd.uniform(-8, 1), fall * (0.35 if row == 0 else 1) + rnd.uniform(-3, 3), rnd.uniform(-9, 9))
            s = Slab(rnd, (cx, (f + back) / 2, cz), (wide / 2 * 1.06 + 0.9, (back - f) / 2, tall / 2 + 0.3), way, narrow=rnd.uniform(0, 0.08))
            if tall > 8 and rnd.random() < 0.6:  # a thinner leaf of the same bed stands out of its face
                q = rnd.uniform(0.2, 0.36)
                h = rnd.uniform(-0.3, 0.45)
                all_.append(Slab(rnd, (cx + rnd.uniform(-0.18, 0.18) * wide, (f + back) / 2 - rnd.uniform(0.7, 1.9), cz + h * tall), (wide / 2 * rnd.uniform(0.6, 0.95), (back - f) / 2, tall * q / 2), way, 0.2))
            s.front, s.wide, s.lean = f, wide, fall
            all_.append(s)
            if row and abs(cx) < 37 and rnd.random() < 0.62:
                ledges.append(s)
        z -= high
        row += 1

    def lean(x0, y0, slope, shift):
        def axis(z):
            return x0 + slope * z + shift * math.sin(z * 0.05 + x0), y0 + 3.0 * clamp(-z / depth) + 7 * clamp(ends(x0), 0, 1.1) ** 1.5
        return axis
    # the roots: a few great ones under the peaks, slim ones between them, some broken off short
    for at, share, wide in peaks:
        all_ += root(rnd, at + rnd.uniform(-2, 2), 12.5, -deep(at) * (bedded - 0.2), -deep(at), min(wide * rnd.uniform(0.42, 0.52), HALF + 2 - abs(at)), 9.5, fall)
    x = -36.0
    while x < 37:
        d, q = deep(x), rnd.choice((0.66, 0.74, 0.82, 0.92))
        all_ += root(rnd, x, rnd.uniform(9.5, 14), -d * (bedded - 0.22), -d * q, min(rnd.uniform(5.5, 9.5), HALF + 2.5 - abs(x)), rnd.uniform(5.5, 8), fall)
        x += rnd.uniform(8, 14)
    # a wall behind it all, so that no joint shows the sky
    x = -38.0
    while x < 38.5:
        all_.append(Shard(rnd, lean(x, 15, 0, 0), -1.6, -deep(x) * rnd.uniform(0.6, 0.8), rnd.uniform(6.5, 9.0), 7, -90, 6, levels, 0.0))
        x += 7.0

    o = union(all_)
    chisel(o, seed, 0.8, (0.13, 0.13, 0.15), 5.5)

    def hidden(c, n):
        if c.z > -3.0 and n.z > 0.6 and c.y > front(c.x, -3) + 3.5:
            return True
        return n.y > 0.12 and (c.y > 12 + 9 * ends(c.x) ** 2) and c.z > -0.5 * deep(c.x) or c.y > 17 + 9 * ends(c.x) ** 2 and n.y > 0.5 and c.z > -0.7 * deep(c.x)

    now, n = carve(o, hidden, 3600 if depth < 200 else 4200, 16.0)
    print("[rock] %s blocks %d, skin %d -> %d" % (name, len(all_), now, n))
    tree = BVHTree.FromPolygons([tuple(v.co) for v in o.data.vertices], [tuple(f.vertices) for f in o.data.polygons])

    def face(x, z, miss=None):
        hit = tree.ray_cast(Vector((x, -80, z)), Vector((0, 1, 0)))[0]
        return miss if hit is None else hit.y

    # how far each point lies behind the blocks around it: joints are deep and blue
    gx, gz = np.arange(-46, 46.1, 2.0), np.arange(-depth - 4, 0.1, 3.0)
    map_ = np.array([[face(x, z, 40.0) for x in gx] for z in gz])
    pad = np.pad(map_, ((2, 2), (2, 2)), mode="edge")
    near = np.min([pad[a:a + map_.shape[0], b:b + map_.shape[1]] for a in range(5) for b in range(5)], 0)

    def shade(p, n_):
        i, j = int(clamp(round((p.z + depth + 4) / 3.0), 0, len(gz) - 1)), int(clamp(round((p.x + 46) / 2.0), 0, len(gx) - 1))
        foot = clamp(-p.z / (0.35 * depth + 0.65 * deep(p.x)) * 0.92)
        return mossy(tone(p, n_, foot, (), seed, (p.y - near[i, j] - 2.5) / 9), p, n_, seed, 1.15 - 1.1 * foot)

    m = Model(name)
    paint(m, o, ROCK, shade)
    lip(m, rnd, face, seed)
    for s in ledges:
        ledge(m, rnd, tree, s)
    m.save(ao=0.7, reach=26, rays=36, ground=None)

    far_skin = bpy.data.objects.new("far", o.data.copy())
    bpy.context.scene.collection.objects.link(far_skin)
    carve(far_skin, lambda c, n_: False, 330, 400.0)
    pin(far_skin, o)
    f = Model(name)
    paint(f, far_skin, FAR_ROCK, lambda p, n_: shade(p, n_) * 0.95, smooth=5)
    lip(f, random.Random(seed), face, seed, far=True)
    f.save(ao=0.62, reach=34, rays=24, ground=None, far=True)
    look(name, depth)


def ledge(m, rnd, tree, s):
    """What grows where a block stands out from under the next: grass and fern on it, ivy down its face."""
    from greens import BLADES, FERN, HANG, IVY, TURF
    cards = []
    for i in range(3):
        x = s.at.x + rnd.uniform(-0.42, 0.42) * s.wide
        up = tree.ray_cast(Vector((x, s.front + 1.1, s.top + 2.4)), Vector((0, 0, -1)), 6)
        if up[0] is None or up[1].z < 0.45:
            continue
        p = up[0]
        q = rnd.uniform(1.0, 1.7)
        cards.append((rnd.choice((BLADES, TURF, FERN)), p + Vector((0, 0, q * 0.75)), (1, rnd.uniform(-0.6, 0.6), 0), (0, -0.3, 1), q, q, (0, -0.5, 1), LAWN[rnd.randrange(4)], 0.62, 1.05))
        if rnd.random() < 0.55:
            l = rnd.uniform(3.5, 8)
            hit = tree.ray_cast(Vector((x, -60, p.z - l * 0.5)), Vector((0, 1, 0)))[0]
            if hit is not None and abs(hit.y - s.front) < 4:
                cards.append((rnd.choice((IVY, HANG)), (x, hit.y - 0.5, p.z - l * 0.46), (1, rnd.uniform(-0.15, 0.15), 0), (0, -0.05, 1), rnd.uniform(1.6, 2.4), l / 2, (0, -1, 0.6), (DEEP + FRESH)[rnd.randrange(8)], 0.66, 1.0))
    if cards:
        m.boughs(cards)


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
    # long blades all along the edge, where the lawn of the model meets the grass of the terrain
    from greens import BLADES, TURF
    blades = []
    for y, far_ in ((0.4, 1.9), (3.4, 2.3), (6.9, 2.0)):
        x = -HALF + rnd.uniform(0, 2)
        while x < HALF:
            if noise.noise(Vector((x * 0.11, seed * 2.1, y))) > -0.28:
                i = min(n - 1, int((x + HALF) / step))
                s = rnd.uniform(1.0, 1.55) * (1.15 if y < 1 else 1)
                blades.append((BLADES if rnd.random() < 0.8 else TURF, (x, line[i] + y + rnd.uniform(-0.6, 0.6), -0.25 + s * 0.8), (1, rnd.uniform(-0.8, 0.8), 0), (rnd.uniform(-0.2, 0.2), -0.25, 1), s * 1.15, s, (0, -0.4, 1), ("#93aa4b", "#86a046", "#a3b457", "#7c9742")[rnd.randrange(4)], 0.6, 1.06))
            x += rnd.uniform(0.75, 1.25) * far_
    m.boughs(blades)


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
    "SpikeA": (118, 27, 21, [(-3, 0, 1.0), (13, -5, 0.62), (-15, 5, 0.5)], 5),
    "SpikeB": (78, 36, 24, [(-12, -2, 1.0), (17, 4, 0.7)], 9),
    "SpikeC": (64, 19, 18, [(2, 0, 1.0), (-8, -4, 0.66)], 14),
}


def beds(rnd, half_x, half_y, depth, points, share=0.42, rows=3, fall=9.0, slim=(1.0, 0.95, 0.8, 0.62), stout=1.0):
    """A body that hangs free: beds of blocks around an oval, each a step inside the one above, and roots of their own lengths."""
    out, z = [], -0.6
    lean_ = rnd.uniform(0, 360)
    for r in range(rows):
        high = depth * share / rows * rnd.uniform(0.75, 1.3)
        k = slim[r] * rnd.uniform(0.94, 1.04)
        n = max(5, round(2 * math.pi * k * (half_x + half_y) / 2 / (high * 1.9 + half_x * 0.16)))
        turn_ = rnd.uniform(0, 360)
        for i in range(n):
            a = turn_ + (i + rnd.uniform(-0.2, 0.2)) * 360 / n
            g = math.radians(a)
            q = k * rnd.uniform(0.86, 1.05)
            long = math.pi * k * (half_x + half_y) / 2 / n * rnd.uniform(1.15, 1.6)
            tall = high * rnd.choice((1.2, 1.2, 1.35, 1.8))
            inner = 0.56
            dip = fall * math.sin(g - math.radians(lean_))
            out.append(Slab(rnd, (math.cos(g) * half_x * q * inner, math.sin(g) * half_y * q * inner, z - tall / 2 - dip * 0.1), (long, (half_x * abs(math.cos(g)) + half_y * abs(math.sin(g))) * q * (1 - inner), tall / 2),
                            (rnd.uniform(-6, 6), rnd.uniform(-4, 4) + dip * 0.6, a + 90 + rnd.uniform(-8, 8)), 0.16, rnd.uniform(0.02, 0.14)))
        z -= high
    for px, py, part in points:
        out += root(rnd, px, py, z + depth * 0.16, -depth * part, half_x * stout * rnd.uniform(0.34, 0.44) * (0.6 + 0.4 * part), half_y * stout * rnd.uniform(0.34, 0.46) * (0.6 + 0.4 * part), fall)
    for i in range(5):  # small ones at the rim of the last bed
        g, part = rnd.uniform(0, 6.28), rnd.uniform(0.45, 0.72)
        g, part = (g, part) if stout == 1 else (i * 1.2566 + g * 0.1, rnd.uniform(0.42, 0.8))
        out += root(rnd, math.cos(g) * half_x * 0.5, math.sin(g) * half_y * 0.5, z + depth * 0.12, -depth * part, half_x * rnd.uniform(0.13, 0.22), half_y * rnd.uniform(0.14, 0.24), fall)
    return out


def spike(name):
    length, hx, hy, points, seed = SPIKES[name]
    rnd = random.Random(seed)
    shards = beds(rnd, hx, hy, length, points, 0.36 if length > 100 else 0.42, slim=(1.0, 0.8, 0.58), stout=1.5)
    o = union(shards)
    chisel(o, seed, 0.7, (0.14, 0.14, 0.16), 6.0)
    now, n = carve(o, lambda c, n_: c.z > -2.2 and n_.z > 0.7, 1700, 18.0)
    print("[rock] %s blocks %d, skin %d -> %d" % (name, len(shards), now, n))

    def shade(p, n_):
        k = clamp((math.hypot(p.x / hx, p.y / hy) - 0.3) / 0.6)
        return tone(p, n_, clamp(0.3 + 0.62 * -p.z / length), (), seed, 0.4 * (1 - k) * clamp(1 + p.z / length * 1.4))

    m = Model(name)
    paint(m, o, ROCK, shade)
    m.save(ao=0.66, reach=22, rays=36, ground=None)
    f = Model(name)
    far_skin = bpy.data.objects.new("far", o.data.copy())
    bpy.context.scene.collection.objects.link(far_skin)
    carve(far_skin, lambda c, n_: False, 158, 400.0)
    pin(far_skin, o, 11.0, 6)
    paint(f, far_skin, FAR_ROCK, lambda p, n_: shade(p, n_) * 0.95, smooth=5)
    f.save(ao=0.6, reach=26, rays=24, ground=None, far=True)
    assemble(name, [(name, -40, 0, 0, 0), (name + ".far", 40, 0, 0, 0)], [((0, -190, -length * 0.75), (0, 0, -length * 0.45), 38)], people=[(0, -10, -3)], floor=False, size=(960, 600), samples=40)


# --- garden rocks -------------------------------------------------------------------------------------------------------------

def stone(m, rnd, at, size, seed, triangles, moss=0.0, dark=0.0):
    """A boulder: a few blunt crystals grown together, chipped, half in the ground."""
    x, y, h = size
    shards, dip = [], rnd.uniform(9, 16) * rnd.choice((-1, 1))
    for i in range(6):  # leaves of one bed, leaning on each other
        a = i * 2.4 + rnd.uniform(-0.3, 0.3)
        k = 0 if i == 0 else rnd.uniform(0.2, 0.3)
        w = (0.5 if i == 0 else rnd.uniform(0.24, 0.38))
        top = h * (1 if i == 0 else rnd.uniform(0.35, 0.8))
        shards.append(Slab(rnd, (math.cos(a) * x * k, math.sin(a) * y * k, top * 0.2), (x * w, y * w, top * 0.72), (rnd.uniform(-8, 8), dip + rnd.uniform(-5, 5), rnd.uniform(-24, 24)), 0.2, -0.12, cap=99))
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
    from greens import BLADES, DAISY, FERN, IVY, SPIKE, TURF
    ax, ay, depth, seed = ISLETS[name]
    rnd = random.Random(seed)
    hx, hy = ax / 2, ay / 2
    levels = [-depth * q for q in (0.2, 0.42, 0.62)]
    points = [(-0.06 * ax, 0, 1.0), (0.2 * ax, 0.06 * ay, 0.72), (-0.26 * ax, -0.05 * ay, 0.58)][:2 if ax < 30 else 3]
    o = union(beds(rnd, hx * 0.98, hy * 0.98, depth, points, 0.4))
    chisel(o, seed, 0.2 + ax * 0.006, (0.3, 0.3, 0.3), 2.0 + ax * 0.05)
    tree = BVHTree.FromPolygons([tuple(v.co) for v in o.data.vertices], [tuple(f.vertices) for f in o.data.polygons])
    now, n = carve(o, lambda c, n_: c.z > -1.8 and n_.z > 0.6 and math.hypot(c.x / hx, c.y / hy) < 0.72, {26: 1100, 40: 1300, 60: 1500}[ax], 14.0)

    def shade(p, n_):
        k = clamp((math.hypot(p.x / hx, p.y / hy) - 0.25) / 0.6)
        return mossy(tone(p, n_, clamp(0.06 + 0.8 * -p.z / depth), (), seed, 0.45 * (1 - k) * clamp(1 + p.z / depth * 1.4)), p, n_, seed, 1.2 + 1.4 * p.z / depth)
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
    wild, leaves = [], ([], [])
    P, V, W = ("#f7bcd9", "#f09cc9"), ("#b48fe4", "#a07be0"), ("#fffdf2", "#f6f0ff")

    def drift(x, y, wide, n_, tones):
        for i in range(n_):
            a, k = i * 2.39996, math.sqrt((i + 0.5) / n_) * wide
            q = Vector((x + math.cos(a) * k, y + math.sin(a) * k * 0.8, 0))
            q.z = ground(q.x, q.y) - 0.2
            if i % 3:
                greens_beds.stand(wild, rnd, SPIKE if tones is V else DAISY, q, rnd.uniform(0.8, 1.15), tones[i % 2])
            else:
                greens_beds.stand(wild, rnd, BLADES, q, rnd.uniform(1.0, 1.5), LAWN[i % 4])
    for i in range(round(ax * 0.7)):  # the lawn is not mown here
        a, k = i * 2.39996 + 1, math.sqrt((i + 0.5) / (ax * 0.7)) * 0.9
        x, y = math.cos(a) * hx * k, math.sin(a) * hy * k
        if k * rim_[int(round(math.atan2(y, x) / (2 * math.pi) * count)) % count] / max(1, math.hypot(x, y)) > 0.9:
            greens_beds.stand(wild, rnd, (BLADES, TURF, TURF, FERN)[i % 4], (x, y, ground(x, y) - 0.25), rnd.uniform(1.0, 1.6), LAWN[i % 4], 0.95)
    far_pads = []

    def small_tree(x, y, high, across, colours, seed_, bloom=None, share=0.0):
        w = greens.Wood(m, high, across, seed_, 0.36, high * 0.042, 4, (0.58, 0.76), (0.62, 0.78), 2, sides=7, foot=(x, y, ground(x, y)))
        pads = [(at, across * 0.21 * (0.92 if kind == "inner" else 1), 0.78) for at, kind, _ in w.pads]
        for i, (at, q, k) in enumerate(pads):
            greens.mass(leaves[i % 2], w.rnd, at, q, k, colours, 12, across * 0.1, high, high * 0.4, (greens.BROAD, greens.MASS), (greens.HANG,), 5, 1, bloom, (greens.CHERRY, greens.CLOUD), share, lift=0.2)
        far_pads.append((w, pads, bloom or colours, high))
    far_trees = []
    if name == "RockIsletA":
        small_tree(-2.5, 1.5, 12, 10, "rose", 5, "rose", 0.75)
        drift(5, -3, 2.6, 18, V)
        drift(-6.5, -4, 1.8, 12, W)
        far_trees = []
        m.solid(-2.5, 4, -1.5, 1.3, 8, 1.3)
    elif name == "RockIsletB":
        small_tree(-8, 3, 14.5, 12, "fresh", 6)
        greens.flame(m, (9.5, 6, ground(9.5, 6)), 14, 1.7, 75, 7, 1.25, 6)
        greens.flame(m, (12.6, 2, ground(12.6, 2)), 10.5, 1.4, 55, 8, 1.15, 6)
        drift(2, -7, 3.2, 26, P)
        drift(-11, -4.5, 2.2, 14, V)
        far_trees = [((9.5, 6, 7), (1.8, 1.8, 7), "cypress"), ((12.6, 2, 5.4), (1.5, 1.5, 5.4), "cypress")]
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
        small_tree(-15, 2, 16, 14, "rose", 9, "rose", 0.75)
        greens.flame(m, (-6, 11.5, ground(-6, 11.5)), 15, 1.8, 60, 11, 1.4, 6)
        drift(-3, -9, 3.4, 22, V)
        drift(15, -7, 3.0, 18, P)
        far_trees = [((-6, 11.5, 7.5), (1.9, 1.9, 7.5), "cypress")]
        q = math.radians(-14)
        for lx, wide, high in ((-4.55, 1.9, 12), (4.55, 1.9, 12), (9.6, 2.4, 8), (-9.0, 2.4, 4)):
            m.solid(5 + lx * math.cos(q), z + high / 2, -(5 + lx * math.sin(q)), wide, high, 2.2, -14)
        m.solid(-15, 4, -2, 1.7, 8, 1.7)
    m.cards(cards)
    m.boughs(wild)
    greens.put_leaves(m, leaves)
    for x, y, w, d in ((0, 0, 0.98, 1.12), (0, 0, 1.44, 0.62), (0, 0, 0.5, 1.5), (0, 0, 1.26, 0.9)):
        r_ = sum(rim_) / len(rim_) * 1.17
        m.solid(0, -1.5, 0, r_ * w * ax / math.sqrt(ax * ay), 3.0, r_ * d * ay / math.sqrt(ax * ay))
    m.save(ao=0.62, reach=16, rays=32, ground=None)

    f = Model(name)
    far_skin = bpy.data.objects.new("far", o.data.copy())
    bpy.context.scene.collection.objects.link(far_skin)
    carve(far_skin, lambda c, n_: False, 118, 400.0)
    pin(far_skin, o, 0.24 * ax, 5)
    paint(f, far_skin, FAR_ROCK, lambda p, n_: shade(p, n_) * 0.95, smooth=5)
    keep = rim_
    n_ = 14
    verts = [(0, 0, knoll * 0.6)] + [(math.cos(2 * math.pi * i / n_) * (keep[round(i * count / n_) % count] + 0.6), math.sin(2 * math.pi * i / n_) * (keep[round(i * count / n_) % count] + 0.6), z) for z in (-0.4, -2.6) for i in range(n_)]
    g = f.mesh("Paint", verts, [(0, 1 + i, 1 + (i + 1) % n_) for i in range(n_)] + [(1 + i, 1 + n_ + i, 1 + n_ + (i + 1) % n_, 1 + (i + 1) % n_) for i in range(n_)], smooth=50, ao=False)
    f.tint(g, lambda p: tuple(v * (1 if p.z > -1 else 0.72) for v in rgb("#708a43")))
    for at, radii, colours in far_trees:
        greens.ico(f, at, radii, (lambda at, radii, colours: lambda p: tuple(np.clip(greens.ramp(colours, 0.5 + 0.5 * (p.z - at[2]) / radii[2]) * 0.76, 0, 1)))(at, radii, colours), 1, 3, 0.05)
    for w, pads, colours, high in far_pads:
        greens.far_masses(f, pads, colours, high, high * 0.4, seed)
        f.tint(f.cylinder("Paint", (w.fork.x, w.fork.y, 0), w.fork + Vector((0, 0, high * 0.2)), w.r * 1.2, w.r * 0.7, 4, False, ao=False), lambda p: rgb("#5b4433"))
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
