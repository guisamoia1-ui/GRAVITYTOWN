"""Trees of the first island (boards S061-V06 TREE, 01, 04, 05): limbs in sight and separate masses of real leaves (boughs.py), flat
clouds of needles in storeys, slim dark cypresses, pink and violet blossom. `blend.sh greens [Tree TreeRose ...]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from kit import *

for _name, _colour in (("WoodDark", "#5b3720"), ("WoodLight", "#a47748")):  # previews only: the family shows its grain, the game adds the colour
    CATALOG["materials"][_name].setdefault("color", _colour)

#            deep shade, shade, middle, sun
RAMPS = {
    "fresh": ("#4a7a35", "#76ab40", "#a9d455", "#e2f58a"),
    "deep": ("#366239", "#558f45", "#83ba57", "#bfe07c"),
    "olive": ("#66784f", "#92a86d", "#bfce92", "#e6edbe"),
    "gold": ("#b87a2c", "#e6ae3e", "#ffd862", "#fff3a8"),
    "cypress": ("#37612f", "#4f8239", "#72a344", "#a9cc5c"),
    "rose": ("#bd5fa2", "#e884c0", "#ffa6d6", "#ffd8ec"),
    "wisteria": ("#7d5fc0", "#a583e0", "#caaaf6", "#ecdcff"),
    "clip": ("#3f7038", "#639c43", "#96cc55", "#ccec7c"),
}
PINK, VIOLET_, WHITE_, SUNNY_ = ("#f09cc9", "#f7bcd9", "#e383b8"), ("#b48fe4", "#c9abef", "#9a74d2"), ("#fdf6ea", "#f4ecf6", "#fffdf2"), ("#ffe08a", "#ffd062", "#fff0b8")
BLUE_ = ("#a3b8fb", "#bccbff", "#8fa6f2")


def ramp(name, t):
    c = [np.array(rgb(v)) for v in (RAMPS[name] if isinstance(name, str) else name)]
    t = max(0.0, min(0.9999, t)) * 3
    i = int(t)
    return c[i] + (c[i + 1] - c[i]) * (t - i)


def hx(c):
    return "#%02x%02x%02x" % tuple(int(max(0, min(255, round(v * 255)))) for v in c)


def ico(m, at, radii, colour, level=1, seed=0, rough=0.0, material="Paint"):
    """A ball of few triangles (20, 80); colour(point) paints it."""
    rnd = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=level, radius=1)
    for v in bm.verts:
        v.co *= 1 + rnd.uniform(-rough, rough)
    o = m._bm(material, bm, Matrix.Translation(at) @ Matrix.Diagonal((*radii, 1)), smooth=180, ao=False)
    return m.tint(o, colour)


# --- trees of the city --------------------------------------------------------------------------------------------------------
# Board S061-V06 TREE: a short thick trunk whose foot runs out into roots, four to six limbs that wind and stay in sight, and on
# them SEPARATE masses of leaves with sky between them; the crown is wider than high, light yellow green above, deep shade below.
# The leaves are two meshes, Boughs and BoughsB, so that the wind can move neighbouring masses apart (Breeze.luau).

BROAD, HANG, OLIVE, PLUME, CHERRY, RACEME, BLADES, TURF, DAISY, SPIKE, FERN, IVY, MASS, MASS2, CLOUD, DAPPLE = range(16)
UP = Vector((0, 0, 1))


def bole(m, line, radii, sides=8, bark="#8a6a50", roots=0.0, seed=1, moss=0.0, material="WoodLight"):
    """Bark along a line of points, with a radius at each. roots: how far the foot runs out into ridges; moss: how high it is green."""
    rnd = random.Random(seed)
    line = [Vector(p) for p in line]
    n, ridge_ = len(line), max(3, sides // 2)
    verts, faces, uvs, turn_ = [], [], [], rnd.uniform(0, 6.28)
    a, far_ = None, 0.0
    for j, (p, r) in enumerate(zip(line, radii)):
        d = (line[min(n - 1, j + 1)] - line[max(0, j - 1)]).normalized()
        a = (d.orthogonal() if a is None else a - d * a.dot(d)).normalized()
        b = d.cross(a)
        far_ += (p - line[max(0, j - 1)]).length / 5
        for i in range(sides + 1):  # the seam has its own corners: the grain runs along the wood
            g = i / sides * 2 * math.pi
            uvs.append((far_, i / sides * max(1, round(2 * math.pi * radii[min(1, n - 1)] / 3.2))))
            k = 1 + 0.07 * math.sin(g * 3 + j * 0.9 + turn_)
            if roots and j < 3:
                k += roots * (1, 0.34, 0.08)[j] * max(0, math.cos(g * ridge_ + turn_)) ** 1.5
            verts.append(p + (a * math.cos(g) + b * math.sin(g)) * r * k)
    for j in range(n - 1):
        for i in range(sides):
            q = j * (sides + 1) + i
            faces.append((q, q + 1, q + sides + 2, q + sides + 1))
    o = m.mesh(material, verts, faces, uv="own")
    me = o.data
    layer = me.uv_layers.new(name="UVMap")
    layer.uv.foreach_set("vector", np.array([uvs[me.loops[i].vertex_index] for i in range(len(me.loops))], np.float32).reshape(-1))
    for f in me.polygons:
        f.use_smooth = True
    normals = [[0, 0, 0] for _ in verts]
    for f in me.polygons:
        for v in f.vertices:
            normals[v] = [normals[v][k] + f.normal[k] * f.area for k in range(3)]
    for j in range(n):  # one normal on both sides of the seam
        q, w = j * (sides + 1), j * (sides + 1) + sides
        normals[q] = normals[w] = [normals[q][k] + normals[w][k] for k in range(3)]
    me.normals_split_custom_set_from_vertices([tuple(Vector(v).normalized()) for v in normals])
    base, own, green = np.array(rgb("#a47748")), np.array(rgb(bark)), np.array(rgb("#6f8a3e"))

    def look(p):
        t = max(0.0, 1 - (p.z - line[0].z) / moss) if moss else 0
        c = own + (green - own) * min(0.8, t * (0.55 + 0.45 * math.sin(p.x * 3 + p.y * 2)))
        return tuple(np.clip(c / base * 0.94, 0, 1))
    return m.tint(o, look)


def toes(m, foot, r, n, bark, seed, moss):
    """Roots that leave the foot of a trunk and go into the ground."""
    rnd, foot = random.Random(seed + 5), Vector(foot)
    for i in range(n):
        g = (i + rnd.uniform(-0.25, 0.25)) / n * 2 * math.pi
        d, s, k = Vector((math.cos(g), math.sin(g), 0)), Vector((-math.sin(g), math.cos(g), 0)), rnd.uniform(0.85, 1.25)
        bole(m, [foot + d * r * 0.5 + UP * r * 1.5, foot + d * r * 1.55 * k + UP * r * 0.42 + s * r * 0.2, foot + d * r * 2.7 * k - UP * r * 0.2 + s * r * rnd.uniform(-0.5, 0.5)], [r * 0.5, r * 0.36, r * 0.14], 5, bark, seed=seed + i, moss=moss * 1.6)


class Wood:
    """What holds the leaves: a trunk, limbs that wind, and the places of the masses at their ends."""

    def __init__(self, m, high, across, seed, fork=0.34, r=0.75, limbs=5, rise=(0.64, 0.78), reach=(0.56, 0.7), inner=3, bark="#8a6a50", lean=0.06, far=None, sides=9, wind=0.1, foot=(0, 0, 0)):
        self.rnd = rnd = random.Random(seed)
        self.high, self.across, self.pads, self.r = high, across, [], r
        foot = Vector(foot)
        self.fork = f = foot + Vector((rnd.uniform(-1, 1) * lean * high, rnd.uniform(-1, 1) * lean * high, high * fork))
        sway = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0)).normalized() * across * 0.035
        line = [foot + Vector((0, 0, -0.25)), foot + Vector((0, 0, 0.5)) + sway * 0.1, foot.lerp(f, 0.3) + sway * 0.7, foot.lerp(f, 0.66) + sway, f + UP * 0.2]
        if m:
            bole(m, line, [r * 1.5, r * 1.3, r * 1.04, r * 0.92, r * 0.9], sides, bark, 0.6, seed, high * 0.16)
            toes(m, foot, r, 5 if sides > 7 else 3, bark, seed, high * 0.16)
        turn_ = rnd.uniform(0, 6.28)
        for i in range(limbs):
            a = turn_ + (i + rnd.uniform(-0.18, 0.18)) * 2 * math.pi / limbs
            out, side = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
            k, z = across / 2 * rnd.uniform(*reach), high * rnd.uniform(*rise) - f.z + foot.z
            bow = rnd.choice((-1, 1)) * across * wind * rnd.uniform(0.6, 1.1)
            path = [f - UP * 0.35, f + out * k * 0.3 + UP * z * 0.34 + side * bow * 0.6, f + out * k * 0.64 + UP * z * 0.62 + side * bow, f + out * k + UP * z * 0.97 + side * bow * 0.2]
            if m:
                bole(m, path, [r * 0.62, r * 0.44, r * 0.3, r * 0.13], 6 if sides > 7 else 5, bark, seed=seed + i)
            self.pads.append((path[3] + UP * 0.1, "outer", a))
            if i < inner:  # a second arm that climbs to the middle of the crown
                b = a + rnd.uniform(0.5, 0.9)
                end = f + Vector((math.cos(b), math.sin(b), 0)) * across / 2 * rnd.uniform(0.2, 0.34) + UP * (high * rnd.uniform(0.84, 0.9) - f.z + foot.z)
                if m:
                    bole(m, [path[1], path[1].lerp(end, 0.5) + side * bow * 0.5, end], [r * 0.36, r * 0.26, r * 0.11], 5, bark, seed=seed + 20 + i)
                self.pads.append((end, "inner", b))


def mass(cards, rnd, at, r, flat, colours, n, size, high, low=0.0, top=(BROAD,), rim=(HANG,), skirts=6, under=2, bloom=None, bloom_cells=(CHERRY,), share=0.0, droop=0.0, lift=0.55):
    """One mass of leaves. n cards lie on it like shingles, `skirts` hang over its rim, `under` close it below in deep shade."""
    at = Vector(at)
    for i in range(n):
        z = 1 - 1.25 * (i + 0.5) / n
        h, g, k = math.sqrt(max(0, 1 - z * z)), i * 2.39996 + rnd.uniform(-0.35, 0.35), rnd.uniform(0.68, 0.98)
        d = Vector((math.cos(g) * h, math.sin(g) * h, z))
        p = at + Vector((d.x * r * k, d.y * r * k, d.z * r * flat * k))
        face = (Vector((d.x, d.y, max(0.1, d.z))) + UP * lift + Vector([rnd.uniform(-0.42, 0.42) for _ in range(3)])).normalized()
        a = face.orthogonal().normalized()
        a.rotate(Matrix.Rotation(rnd.uniform(0, 6.283), 3, face))
        lit = 0.2 + 0.42 * (0.5 + 0.5 * z) + 0.32 * max(0, min(1, (p.z - low) / max(1, high - low))) + rnd.uniform(-0.09, 0.09)
        flower = bloom is not None and rnd.random() < share
        c = ramp(bloom if flower else colours, lit)
        s = size * rnd.uniform(0.85, 1.18)
        cards.append((rnd.choice(bloom_cells if flower else top), p, a, face.cross(a), s, s, UP * 0.8 + d * 0.5, hx(np.clip(c * 1.05, 0, 1)), 0.92, 1.0))
    for i in range(skirts):
        g = (i + rnd.uniform(-0.3, 0.3)) / skirts * 2 * math.pi
        d, t = Vector((math.cos(g), math.sin(g), 0)), Vector((-math.sin(g), math.cos(g), 0))
        s = size * rnd.uniform(0.85, 1.1)
        up = (UP - d * rnd.uniform(0.1, 0.4)).normalized()
        p = at + d * r * rnd.uniform(0.72, 0.9) + UP * (-r * flat * rnd.uniform(0.1, 0.35) - s * (0.25 + droop))
        flower = bloom is not None and rnd.random() < share
        c = ramp(bloom if flower else colours, 0.34 + 0.24 * max(0, min(1, (p.z - low) / max(1, high - low))) + rnd.uniform(-0.06, 0.1))
        cards.append((rnd.choice(bloom_cells if flower else rim), p, (t + d * rnd.uniform(-0.35, 0.35)).normalized(), up, s, s * (1.05 + droop), UP * 0.7 + d * 0.6, hx(np.clip(c, 0, 1)), 0.72, 1.0))
    for i in range(under):
        g = rnd.uniform(0, 6.28)
        a = Vector((math.cos(g), math.sin(g), rnd.uniform(-0.15, 0.15))).normalized()
        face = (UP + Vector((rnd.uniform(-0.3, 0.3), rnd.uniform(-0.3, 0.3), 0))).normalized()
        b = face.cross(a).normalized()
        cards.append((MASS + i % 2, at - UP * r * flat * (0.22 + 0.2 * i), a, b, r * 0.92, r * 0.92, (0, 0, 1), hx(ramp(bloom if bloom and share > 0.5 else colours, 0.05 + 0.08 * i) * 0.86), 1.0, 1.0))


def far_masses(f, pads, colours, high, low, seed=1, cell=(MASS, MASS2), look=0.98):
    """The same masses for a distance: a lying card and two standing ones each, cut out as the leaves are. No ball anywhere."""
    rnd, cards = random.Random(seed), []
    for at, r, flat in pads:
        at = Vector(at)
        q = max(0, min(1, (at.z - low) / max(1, high - low)))
        g = rnd.uniform(0, 3.14)
        for k in range(2):
            a = Vector((math.cos(g + k * 1.5708), math.sin(g + k * 1.5708), rnd.uniform(-0.12, 0.12))).normalized()
            hv = r * max(0.62, flat * 1.25)
            cards.append((rnd.choice(cell), at - UP * r * 0.08, a, UP, r * 1.2, hv * 1.08, UP, hx(np.clip(ramp(colours, 0.5 + 0.24 * q) * look, 0, 1)), 0.55, 1.08))
        face = (UP + Vector((rnd.uniform(-0.25, 0.25), rnd.uniform(-0.25, 0.25), 0))).normalized()
        a = face.orthogonal().normalized()
        cards.append((rnd.choice(cell), at + UP * r * flat * 0.3, a, face.cross(a), r * 1.15, r * 1.15, UP, hx(np.clip(ramp(colours, 0.62 + 0.3 * q) * look, 0, 1)), 0.96, 1.0))
    return f.cards(cards, "FarBoughs", 4)


def far_wood(f, wood, pads, bark="#6b5240", most=4):
    f.tint(f.cylinder("Paint", (0, 0, -0.3), wood.fork, wood.r * 1.25, wood.r * 0.8, 4, False, ao=False), lambda p: rgb(bark))
    for at, kind, _ in [p for p in wood.pads if p[1] == "outer"][:most]:
        f.tint(f.cylinder("Paint", wood.fork, at, wood.r * 0.5, wood.r * 0.2, 3, False, ao=False), lambda p: rgb(bark))


def put_leaves(m, groups):
    for material, cards in zip(("Boughs", "BoughsB"), groups):
        if cards:
            m.cards(cards, material, 4)


def leafy(name, high, across, colours, seed, n=16, size=1.3, limbs=5, inner=3, fork=0.34, r=0.72, pad=0.2, flat=0.78, bark="#8a6a50", wild=False, rise=(0.56, 0.78), reach=(0.64, 0.8),
          top=(BROAD, BROAD, MASS), rim=(HANG,), skirts=6, bloom=None, bloom_cells=(CHERRY, CLOUD), share=0.0, crown=True, lift=0.2, droop=0.0, far_cell=(MASS, MASS2), wind=0.1):
    """A tree with limbs in sight and separate masses on them."""
    m = Model(name)
    w = Wood(m, high, across, seed, fork, r, limbs, rise, reach, inner, bark, sides=7 if wild else 9, wind=wind)
    rnd, groups, pads = w.rnd, ([], []), []
    for at, kind, a in w.pads:
        pads.append((at, across * pad * rnd.uniform(0.88, 1.12) * (0.92 if kind == "inner" else 1), flat * rnd.uniform(0.9, 1.12)))
    if crown:
        pads.append((w.fork + Vector((rnd.uniform(-0.5, 0.5), rnd.uniform(-0.5, 0.5), high * 0.9 - w.fork.z)), across * pad * 1.05, flat))
    low = min(p[0].z - p[1] * p[2] for p in pads)
    for i, (at, q, k) in enumerate(pads):
        mass(groups[i % 2], rnd, at, q, k, colours, n, size, high, low, top, rim, skirts, 1 if wild else 2, bloom, bloom_cells, share, droop, lift)
    put_leaves(m, groups)
    t = 1.7 if wild else r * 2.3
    m.solid(0, 4 if wild else w.fork.z * 0.5, 0, t, 8 if wild else w.fork.z, t)
    m.save(ao=0.5, reach=6, rays=24)
    f = Model(name)
    far_masses(f, pads, bloom if bloom and share > 0.5 else colours, high, low, seed, far_cell)
    far_wood(f, w, pads)
    f.save(ao=0, ground=None, far=True)
    return m


def tiers(name, high, across, colours, seed, rows=4, n=11, size=1.5, r=0.7, wild=False, bark="#7c6450"):
    """A tree in storeys: one trunk that winds to the top and flat clouds of needles on level arms, the widest below."""
    m, rnd = Model(name), random.Random(seed)
    sway = [Vector((math.sin(t * 5.2 + seed) * across * 0.05 * t, math.cos(t * 4.1 + seed) * across * 0.05 * t, 0)) for t in [i / 6 for i in range(7)]]
    line = [Vector((0, 0, -0.25)), Vector((0, 0, 0.5))] + [sway[i] + UP * high * 0.93 * i / 6 for i in range(1, 7)]
    bole(m, line, [r * 1.5, r * 1.25, r * 1.0, r * 0.86, r * 0.72, r * 0.56, r * 0.4, r * 0.16], 7 if wild else 9, bark, 0.8, seed, high * 0.14)
    groups, pads, turn_ = ([], []), [], rnd.uniform(0, 6.28)
    for j in range(rows):
        t = 0.4 + 0.44 * j / (rows - 1)
        q = across / 2 * (1 - 0.58 * (j / (rows - 1)) ** 1.15)
        arms = (4 if wild else 5) if j == 0 else 3 if j < rows - 1 else 2
        k = min(5, int(t * 6))
        root = sway[k].lerp(sway[k + 1], t * 6 - k) + UP * high * 0.93 * t
        for i in range(arms):
            a = turn_ + j * 1.1 + (i + rnd.uniform(-0.2, 0.2)) * 2 * math.pi / arms
            d = Vector((math.cos(a), math.sin(a), 0))
            e = root + d * q * rnd.uniform(0.56, 0.7) + UP * rnd.uniform(0.3, 1.1)
            bole(m, [root, root.lerp(e, 0.5) - UP * 0.35, e], [r * 0.34, r * 0.24, r * 0.1], 5, bark, seed=seed + j * 7 + i)
            pads.append((e, q * rnd.uniform(0.42, 0.52), 0.34))
    pads.append((sway[6] + UP * high * 0.95, across * 0.17, 0.62))
    low = min(p[0].z for p in pads) - 1
    for i, (at, q, k) in enumerate(pads):
        mass(groups[i % 2], rnd, at, q, k, colours, n, size, high, low, (MASS, MASS2, MASS), (MASS2,), 3 if wild else 4, 1, lift=1.1)
    put_leaves(m, groups)
    t = 1.7 if wild else r * 2.3
    m.solid(0, high * 0.2, 0, t, high * 0.4, t)
    m.save(ao=0.5, reach=6, rays=24)
    f = Model(name)
    far_masses(f, [(at, q * 1.08, max(0.45, k)) for at, q, k in pads], colours, high, low, seed)
    f.tint(f.cylinder("Paint", (0, 0, -0.3), sway[5] + UP * high * 0.8, r * 1.2, r * 0.3, 4, False, ao=False), lambda p: rgb("#5f4a3a"))
    f.save(ao=0, ground=None, far=True)


def wisteria(name="TreeWisteria"):
    """An umbrella on a twisted trunk from which violet racemes hang on all sides (board 04 HIDDEN ROUTE, 05 LIFE)."""
    m = Model(name)
    w = Wood(m, 12.6, 14, 77, 0.42, 0.72, 6, (0.72, 0.8), (0.52, 0.66), 2, "#85705e", wind=0.14)
    rnd, groups, pads = w.rnd, ([], []), [(at, 3.0 if kind == "outer" else 2.6, 0.42) for at, kind, _ in w.pads] + [(w.fork + UP * 6.0, 2.8, 0.45)]
    for i, (at, q, k) in enumerate(pads):
        mass(groups[i % 2], rnd, at, q, k, "fresh", 9, 1.5, 12.6, 7.5, (BROAD, MASS), (MASS2,), 2, 1, "wisteria", (CLOUD,), 0.35)
        for j in range(8 if i < 6 else 4):  # the racemes: long at the rim, short inside
            g = j * 2.39996 + i
            e = at + Vector((math.cos(g), math.sin(g), 0)) * q * math.sqrt((j + 0.6) / 8) * 1.0
            s = rnd.uniform(1.15, 1.6)
            t = g + 1.57 + rnd.uniform(-0.7, 0.7)
            lit = 0.45 + 0.05 * j + rnd.uniform(-0.1, 0.1)
            groups[i % 2].append((RACEME, e - UP * (s * 1.1 + 0.2), (math.cos(t), math.sin(t), 0), UP, s, s * 1.32, UP * 0.7 + Vector((math.cos(g), math.sin(g), 0)) * 0.5, hx(np.clip(ramp("wisteria", lit), 0, 1)), 0.9, 1.0))
    put_leaves(m, groups)
    m.solid(0, 3.2, 0, 1.6, 6.4, 1.6)
    m.save(ao=0.5, reach=6, rays=24)
    f = Model(name)
    far_masses(f, [(at - UP * 0.9, q * 1.05, 0.78) for at, q, k in pads], "wisteria", 12.6, 5.5, 7, (CLOUD,))
    far_wood(f, w, pads)
    f.save(ao=0, ground=None, far=True)


def flame(m, at, high, wide, count, seed, size=0.85, sides=8):
    """A dark flame: upright sprays on a slim spindle, close together, lighter on top."""
    rnd = random.Random(seed)
    at = Vector(at)

    def girth(t):
        return wide * float(np.interp(t, [0, 0.06, 0.2, 0.4, 0.62, 0.82, 0.94, 1], [0.5, 0.8, 1.0, 0.98, 0.78, 0.46, 0.2, 0.0]))
    foot = high * 0.055
    m.cylinder("WoodDark", at + Vector((0, 0, -0.2)), at + Vector((0, 0, foot + 0.8)), 0.36, 0.3, 5, False)
    o = m.lathe("Paint", [(0.1, foot + 0.1)] + [(girth(t) * 0.7, foot + (high - foot) * t) for t in (0.04, 0.22, 0.45, 0.68, 0.86)] + [(0, high * 0.95)], at, sides, smooth=80, ao=False)
    m.tint(o, lambda p: tuple(ramp("cypress", 0.06 + 0.26 * (p.z - at.z) / high) * 0.74))
    cards = []
    count = round(count * 0.5)
    for i in range(count):
        t = ((i + 0.5) / count) ** 0.94 * 0.97
        g = i * 2.39996 + rnd.uniform(-0.3, 0.3)
        d = Vector((math.cos(g), math.sin(g), 0))
        r = girth(t) * rnd.uniform(0.78, 0.98)
        s = size * 1.35 * rnd.uniform(0.88, 1.15) * (0.5 + 0.55 * girth(t) / wide)
        side = (Vector((-d.y, d.x, 0)) + d * rnd.uniform(-0.35, 0.35)).normalized()
        up = (Vector((0, 0, 1)) + d * rnd.uniform(-0.1, 0.16) + side * rnd.uniform(-0.12, 0.12)).normalized()
        lit = 0.2 + 0.36 * t + 0.34 * rnd.random() ** 1.5
        cards.append((PLUME, at + d * r + Vector((0, 0, foot + (high - foot) * t)), side, up, s, s * 1.45, d * 0.8 + Vector((0, 0, 0.6)), hx(ramp("cypress", lit)), 0.74, 1.06))
    for q in ((1, 0, 0), (0, 1, 0)):
        cards.append((PLUME, at + Vector((0, 0, high - 0.9)), q, (0, 0, 1), 0.55, 1.5, (0, -0.3, 1), hx(ramp("cypress", 0.8)), 0.9, 1))
    m.cards(cards, "Boughs", 4)


def cypress_(name, high, wide, count, seed, size=0.85, solid=True):
    m = Model(name)
    flame(m, (0, 0, 0), high, wide, count, seed, size)
    m.solid(*((0, high * 0.3, 0, wide * 1.1, high * 0.6, wide * 1.1) if solid else (0, 4, 0, 1.7, 8, 1.7)))
    m.save(ao=0.5, reach=6, rays=24)
    f = Model(name)
    o = f.lathe("Paint", [(0.3, high * 0.03), (wide * 0.7, high * 0.12), (wide * 0.82, high * 0.32), (wide * 0.66, high * 0.56), (wide * 0.34, high * 0.8), (0, high * 0.97)], (0, 0, 0), 5, smooth=80, ao=False)
    f.tint(o, lambda p: tuple(ramp("cypress", 0.1 + 0.4 * p.z / high) * 0.74))
    rows = []
    for j in range(5):
        t = 0.06 + 0.19 * j
        for k in range(2):
            a = j * 0.9 + k * 1.5708
            rows.append((PLUME, (0, 0, high * (t + 0.12)), (math.cos(a), math.sin(a), 0), (0, 0, 1), wide * (1.24 - 0.17 * j), high * 0.15, UP, hx(ramp("cypress", 0.42 + 0.08 * j)), 0.72, 1.05))
    f.cards(rows, "FarBoughs", 4)
    f.save(ao=0, ground=None, far=True)


def clipped(name="TreeClipped"):
    """A ball on a stem, cut by a gardener."""
    m, rnd = Model(name), random.Random(31)
    bole(m, [(0, 0, -0.2), (0.05, 0, 0.5), (0.12, 0.05, 2.4), (0.05, 0, 5)], [0.5, 0.4, 0.28, 0.26], 7, "#7c6450", 0.6, 4, 1.4)
    ico(m, (0, 0, 6.2), (2.25, 2.25, 2.25), lambda p: ramp("clip", 0.24 + 0.1 * (p.z - 6.2) / 2.3) * 0.66, 2)
    cards = []
    for i in range(96):
        z = 1 - 2 * (i + 0.5) / 96
        h, g = math.sqrt(1 - z * z), i * 2.39996
        d = Vector((math.cos(g) * h, math.sin(g) * h, z))
        face = (d + Vector([rnd.uniform(-0.25, 0.25) for _ in range(3)])).normalized()
        a = face.orthogonal().normalized()
        a.rotate(Matrix.Rotation(rnd.uniform(0, 6.283), 3, face))
        cards.append((MASS + i % 2, Vector((0, 0, 6.2)) + d * 2.5, a, face.cross(a), 1.0, 1.0, d * 0.7 + UP * 0.5, hx(ramp("clip", 0.44 + 0.34 * z + rnd.uniform(-0.1, 0.1))), 0.92, 1.0))
    m.cards(cards, "Boughs", 4)
    m.solid(0, 2.2, 0, 0.9, 4.4, 0.9)
    m.save(ao=0.5, reach=6, rays=24)
    f = Model(name)
    ico(f, (0, 0, 6.2), (2.4, 2.4, 2.4), lambda p: tuple(ramp("clip", 0.42 + 0.3 * (p.z - 6.2) / 2.4) * 0.74), 1)
    far_masses(f, [((0, 0, 6.2), 2.55, 0.9)], "clip", 9, 3.5, 3)
    f.tint(f.cylinder("Paint", (0, 0, -0.2), (0, 0, 4.2), 0.4, 0.3, 3, False, ao=False), lambda p: rgb("#6b5240"))
    f.save(ao=0, ground=None, far=True)


def tree_ring(name="TreeRing"):
    """The old tree of a square: a broad umbrella of leaves on seven limbs over a round ivory bench."""
    m = Model(name)
    w = Wood(m, 25, 29, 90, 0.32, 1.75, 7, (0.6, 0.76), (0.56, 0.72), 5, "#8a6a50", 0.03, sides=14, foot=(0, 0, 1.7), wind=0.09)
    rnd, groups = w.rnd, ([], [])
    pads = [(at, (5.5 if kind == "outer" else 4.9) * rnd.uniform(0.92, 1.1), 0.56) for at, kind, _ in w.pads] + [(w.fork + UP * 15.5, 5.0, 0.56)]
    low = min(p[0].z for p in pads) - 2
    for i, (at, q, k) in enumerate(pads):
        mass(groups[i % 2], rnd, at, q, k, "fresh", 24, 2.3, 27, low, (BROAD, BROAD, MASS), (HANG,), 9, 3)
    # the ring: a bench outside, earth, grass and flowers inside
    m.lathe("WhiteStone", [(6.15, 0), (6.15, 0.35), (5.75, 0.5), (5.75, 1.5), (6.3, 1.62), (6.3, 2.0), (6.2, 2.1), (4.7, 2.1), (4.6, 2.0), (4.6, 1.6)], segments=24, smooth=25)
    m.lathe("BrassMetal", [(5.75, 1.02), (5.83, 1.05), (5.83, 1.22), (5.75, 1.25)], segments=24, ao=False)
    m.lathe("Lawn", [(4.62, 1.72), (2.4, 2.05), (0, 2.2)], segments=16, smooth=60)
    for i in range(30):
        a, k = i * 2.39996, rnd.uniform(2.9, 4.2)
        cell, tone_, s = ((BLADES, "fresh", 0.85), (DAISY, WHITE_, 0.8), (FERN, "clip", 0.95), (TURF, "fresh", 0.8), (SPIKE, VIOLET_, 0.95))[i % 5]
        t = a + 1.57 + rnd.uniform(-0.6, 0.6)
        c = hx(ramp(tone_, 0.66)) if isinstance(tone_, str) else tone_[i % 3]
        groups[i % 2].append((cell, (math.cos(a) * k, math.sin(a) * k, 1.95 + s * 0.85), (math.cos(t), math.sin(t), 0), UP, s, s, UP, c, 0.72, 1.0))
    put_leaves(m, groups)
    for i in range(8):
        a = math.radians(i * 45 + 22.5)
        m.solid(math.cos(a) * 5.45, 1.05, math.sin(a) * 5.45, 1.75, 2.1, 4.75, -(i * 45 + 22.5))
    m.solid(0, 1.0, 0, 8.6, 2.0, 8.6)
    m.solid(0, 6, 0, 3.4, 9, 3.4)
    m.save(ao=0.6, reach=8, rays=30)
    f = Model(name)
    far_masses(f, pads, "fresh", 27, low, 9)
    far_wood(f, w, pads, most=7)
    o = f.lathe("Paint", [(6.2, 0), (6.2, 2.1), (4.6, 2.1)], segments=8, ao=False)
    f.tint(o, lambda p: rgb("#d8cdb8"))
    f.save(ao=0, ground=None, far=True)


TREES = {
    "Tree": lambda: leafy("Tree", 15.5, 14.5, "fresh", 3),
    "TreeDeep": lambda: tiers("TreeDeep", 18.5, 13, "deep", 12),
    "TreeRose": lambda: leafy("TreeRose", 14, 14.5, "rose", 25, 15, 1.3, 6, 3, 0.3, 0.66, 0.195, 0.72, "#6f5148", top=(CHERRY, CLOUD), rim=(CHERRY, CLOUD), skirts=5, droop=0.1, far_cell=(CLOUD,), wind=0.15),
    "TreeWisteria": wisteria,
    "TreeOlive": lambda: leafy("TreeOlive", 12.5, 13, "olive", 38, 15, 1.3, 5, 3, 0.25, 0.95, 0.195, 0.76, "#94806a", top=(OLIVE,), rim=(OLIVE,), skirts=6, wind=0.16),
    "TreeCypress": lambda: cypress_("TreeCypress", 18, 2.05, 302, 5),
    "TreeGold": lambda: leafy("TreeGold", 16, 11.5, "gold", 47, 15, 1.25, 5, 3, 0.28, 0.66, 0.215, 0.95, "#94806a", rise=(0.52, 0.78), reach=(0.5, 0.68), top=(MASS, MASS2, BROAD), rim=(MASS2, HANG)),
    "TreeClipped": clipped,
    "TreeRing": tree_ring,
    "WildLeaf": lambda: leafy("WildLeaf", 15, 14, "fresh", 103, 9, 1.8, 4, 2, 0.34, 0.66, 0.225, 0.78, wild=True, skirts=3),
    "WildDeep": lambda: tiers("WildDeep", 17.5, 12.5, "deep", 112, 4, 6, 1.9, 0.66, True),
    "WildRose": lambda: leafy("WildRose", 13, 13.5, "rose", 125, 8, 1.8, 4, 2, 0.3, 0.6, 0.22, 0.74, "#6f5148", True, top=(CHERRY, CLOUD), rim=(CLOUD,), skirts=3, far_cell=(CLOUD,), wind=0.15),
    "WildOlive": lambda: leafy("WildOlive", 12, 12.5, "olive", 138, 9, 1.7, 4, 2, 0.26, 0.85, 0.22, 0.76, "#94806a", True, top=(OLIVE,), rim=(OLIVE,), skirts=3, wind=0.16),
    "WildCypress": lambda: cypress_("WildCypress", 16, 1.95, 110, 145, 1.3, False),
}


def garden(name, names, gap=16, cams=None, size=(1280, 720), far=False):
    rows = [(n + (".far" if far else ""), (i - (len(names) - 1) / 2) * gap, 0, 0, 25 * i) for i, n in enumerate(names)]
    w = gap * len(names)
    assemble(name, rows, cams or [((0, -w * 0.95, 9), (0, 0, 8), 34)], people=[(x + gap * 0.5, -5, 0) for _, x, _, _, _ in rows[:-1:2]], size=size, samples=48)


if __name__ == "__main__":
    for name, make in TREES.items():
        if wanted(name):
            reset()
            make()
    reset()
    if wanted("TreesA"):
        garden("TreesA", ["Tree", "TreeDeep", "TreeRose", "TreeWisteria", "TreeOlive"])
    if wanted("TreesB"):
        garden("TreesB", ["TreeCypress", "TreeGold", "TreeClipped", "TreeRing"], 20)
    if wanted("TreesWild"):
        garden("TreesWild", ["WildLeaf", "WildDeep", "WildRose", "WildOlive", "WildCypress"])
    if wanted("TreesFar"):
        garden("TreesFar", ["Tree", "TreeDeep", "TreeRose", "TreeWisteria", "TreeOlive", "TreeCypress", "TreeGold", "TreeClipped", "TreeRing"], 17, far=True)
    if wanted("TreesNear"):  # what a player sees at 20 studs
        assemble("TreesNear", [("TreeRose", -9, 6, 0, 40), ("TreeWisteria", 5, 3, 0, 10), ("Tree", 16, 14, 0, 80), ("TreeCypress", -1, 16, 0, 0), ("TreeCypress", -19, 14, 0, 50)], [((0, -20, 5.6), (0, 6, 7.4), 26)], people=[(-3, 0, 0)], samples=48)
