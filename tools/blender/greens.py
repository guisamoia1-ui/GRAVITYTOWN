"""Trees of the first island (boards 01, 04, 05): round lively crowns with light on top and deep shade below, slim dark cypresses,
pink and violet blossom. `blend.sh greens [Tree TreeRose ...]`.

A crown is a set of LOBES (balls) on an egg. Each lobe has a dark core and carries cards of the leaf sheet on its outer side; the
light direction of a card is a mixture of its lobe and of the whole crown, and its colour comes from a ramp shade -> middle -> sun by
how high it sits on both, so the volume reads from any side without a single hard edge."""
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


class Crown:
    """Lobes on an egg. centre, radii: the egg; the whole crown is lit as this one volume."""

    def __init__(self, centre, radii, seed=1):
        self.c, self.r, self.rnd, self.lobes = Vector(centre), radii, random.Random(seed), []

    def lobe(self, at, r, squash=0.88):
        self.lobes.append((Vector(at), r, squash))
        return self

    def ring(self, n, high, share, r, turn_=0.0, wob=0.12):
        """n lobes around the egg at height -1..1, `share` of its radius out."""
        for i in range(n):
            a = turn_ + i / n * 2 * math.pi + self.rnd.uniform(-0.3, 0.3) * 2 / n
            k = share * self.rnd.uniform(1 - wob, 1 + wob)
            h = high + self.rnd.uniform(-0.1, 0.1)
            self.lobe(self.c + Vector((math.cos(a) * self.r[0] * k, math.sin(a) * self.r[1] * k, h * self.r[2])), r * self.rnd.uniform(0.88, 1.12))
        return self

    def light(self, p):
        """0 in the deepest shade .. 1 in the sun, by the place in the whole crown."""
        d = Vector(((p.x - self.c.x) / self.r[0], (p.y - self.c.y) / self.r[1], (p.z - self.c.z) / self.r[2]))
        return max(0.0, min(1.0, 0.46 + 0.42 * d.z + 0.14 * (d.length - 0.75)))

    def cores(self, m, name, dark=0.62, level=1, share=0.8):
        for at, r, squash in self.lobes:
            ico(m, at, (r * share, r * share, r * share * squash), lambda p: ramp(name, self.light(p) * 0.62) * dark, level)

    def leaves(self, m, name, count, size, bloom=None, bloom_share=0.0, bloom_size=None, spread=1.0, cell=0, both=False):
        """Cards over all lobes. bloom: a ramp for the cards that show blossom (cell 3), or a list of colours."""
        rnd, cards = self.rnd, []
        area = sum(r * r for _, r, _ in self.lobes)
        for at, r, squash in self.lobes:
            n = max(5, round(count * r * r / area))
            out = at - self.c
            out = out.normalized() if out.length > 0.3 * r else None
            for i in range(n):
                z = 1 - 2 * (i % n + 0.5) / n
                h, g = math.sqrt(max(0, 1 - z * z)), i * 2.39996 + rnd.uniform(-0.4, 0.4)
                d = Vector((math.cos(g) * h, math.sin(g) * h, z))
                if out and d.dot(out) < -0.25:  # inside the crown: turned to the outer side
                    d = (d - out * 2 * d.dot(out)).normalized()
                k = rnd.uniform(0.8, 1.06) * spread
                p = at + Vector((d.x * r * k, d.y * r * k, d.z * r * k * squash))
                face = (d + Vector((rnd.uniform(-0.5, 0.5), rnd.uniform(-0.5, 0.5), rnd.uniform(-0.2, 0.6)))).normalized()
                a = face.orthogonal().normalized()
                a.rotate(Matrix.Rotation(rnd.uniform(0, 6.283), 3, face))
                b = face.cross(a)
                whole = Vector(((p.x - self.c.x) / self.r[0], (p.y - self.c.y) / self.r[1], (p.z - self.c.z) / self.r[2]))
                lit = 0.12 + 0.88 * (0.6 * self.light(p) + 0.4 * (0.5 + 0.5 * d.z)) + rnd.uniform(-0.1, 0.1)
                flower = bloom is not None and rnd.random() < bloom_share * (0.75 + 0.5 * lit)
                s = (bloom_size or size) if flower else size
                s *= rnd.uniform(0.82, 1.2)
                if flower:
                    c = ramp(bloom, lit * 1.05 + 0.08) if isinstance(bloom, str) else np.array(rgb(bloom[rnd.randrange(len(bloom))])) * (0.72 + 0.28 * lit)
                else:
                    c = ramp(name, lit * 1.08)
                cards.append((3 if flower else cell, p, a, b, s, s, d * 0.5 + whole * 0.7 + Vector((0, 0, 0.3)), hx(np.clip(c * 1.06, 0, 1)), 0.93, 1.0))
        return m.cards(cards)


def stem(m, base, tall, r, lean=(0, 0), branches=(), sides=7, material="WoodDark", twist=0.0, seed=1, flare=1.9):
    """A trunk that bends a little, with a foot that spreads, and branches to given points."""
    rnd = random.Random(seed)
    base = Vector(base)
    line = []
    for t, k in ((-0.03, flare), (0.05, 1.28), (0.18, 1.0), (0.5, 0.84), (1.0, 0.6)):
        bend = Vector((lean[0] * t * t + twist * math.sin(t * 5), lean[1] * t * t + twist * math.cos(t * 4) - twist, tall * t))
        line.append((base + bend, r * k))
    verts, faces = [], []
    ph = [rnd.uniform(0.86, 1.16) for _ in range(sides)]
    for j, (p, q) in enumerate(line):
        for i in range(sides):
            a = i / sides * 2 * math.pi
            w = 1 + (ph[i] - 1) * (2.2 if j == 0 else 1)
            verts.append(p + Vector((math.cos(a) * q * w, math.sin(a) * q * w, 0)))
    for j in range(len(line) - 1):
        for i in range(sides):
            a, b = j * sides + i, j * sides + (i + 1) % sides
            faces.append((a, b, b + sides, a + sides))
    m.mesh(material, verts, faces, smooth=70)
    top = line[-1][0]
    for e, share in branches:
        p = line[2][0].lerp(line[4][0], share)
        mid = p.lerp(Vector(e), 0.5) + Vector((0, 0, -0.06 * (Vector(e) - p).length))
        m.cylinder(material, p, mid, r * 0.5, r * 0.34, 5, False, smooth=70)
        m.cylinder(material, mid, e, r * 0.34, r * 0.16, 5, False, smooth=70)
    return top


def far_tree(name, balls, colours, trunk_=None, look=0.74):
    """The shape for a distance: a few balls of 20 triangles, light above and dark below, and a stick."""
    f = Model(name)
    low, high = min(at[2] - radii[2] for at, radii in balls), max(at[2] + radii[2] for at, radii in balls)
    for i, (at, radii) in enumerate(balls):
        ico(f, at, radii, lambda p: tuple(np.clip(ramp(colours, 0.02 + 0.98 * (p.z - low) / (high - low)) * look * (0.94 + 0.12 * ((i * 0.618) % 1)), 0, 1)), 1, seed=3 + i, rough=0.08)
    if trunk_:
        x, y, high, r = trunk_
        o = f.cylinder("Paint", (x, y, -0.2), (x, y, high), r, r * 0.8, 3, False, ao=False)
        f.tint(o, lambda p: rgb("#5b4433"))
    f.save(ao=0, ground=None, far=True)


# --- trees of the city --------------------------------------------------------------------------------------------------------

def leafy(name, high, across, colours, seed, lobes=6, cards=300, size=1.25, stem_high=0.36, trunk_r=0.6, bloom=None, bloom_share=0.0, bloom_size=None, squash=1.0, far_look=0.74, wild=False, core_level=1):
    """A round tree: a big middle, a ring of lobes around it and a few on top."""
    rnd = random.Random(seed)
    low = high * stem_high
    rz = (high - low) / 2 * squash
    c = Crown((rnd.uniform(-0.3, 0.3), rnd.uniform(-0.3, 0.3), high - rz), (across / 2, across / 2, rz), seed)
    k = across / 11
    if wild:
        c.lobe(c.c + Vector((0, 0, 0.12 * rz)), across * 0.31, rz / (across / 2) * 0.95)
        c.ring(lobes, -0.22, 0.56, across * 0.225)
    else:
        c.lobe(c.c + Vector((0, 0, -0.02 * rz)), across * 0.32, rz / (across / 2) * 0.9)
        c.ring(lobes, -0.3, 0.6, across * 0.205)
        c.ring(max(3, lobes - 2), 0.3, 0.42, across * 0.2, 0.5)
        c.lobe(c.c + Vector((rnd.uniform(-0.4, 0.4) * k, rnd.uniform(-0.4, 0.4) * k, rz * 0.62)), across * 0.185)
    m = Model(name)
    ends = [(at + (c.c - at) * 0.25, 0.25 + 0.6 * i / 5) for i, (at, r, s) in enumerate(c.lobes[1:(4 if wild else 6)])]
    stem(m, (0, 0, 0), low + rz * 0.7, trunk_r, (c.c.x, c.c.y), ends if not wild else ends[:2], 7 if not wild else 5, seed=seed)
    if wild:
        c.lobes, kept = c.lobes[:4], c.lobes
    c.cores(m, colours if not (bloom and bloom_share > 0.5) else bloom, level=core_level)
    if wild:
        c.lobes = kept
    c.leaves(m, colours, cards, size, bloom, bloom_share, bloom_size)
    w = 1.7 if wild else trunk_r * 2.4
    m.solid(0, 4 if wild else low * 0.6, 0, w, 8 if wild else low * 1.2, w)
    m.save(ao=0.5, reach=6, rays=24)
    main = bloom if isinstance(bloom, str) and bloom_share > 0.5 else colours
    round_ = [((c.c.x + math.cos(a) * across * 0.27, c.c.y + math.sin(a) * across * 0.27, c.c.z - rz * (0.34 if i % 2 else 0.14)), (across * 0.25, across * 0.25, rz * (0.5 if i % 2 else 0.58))) for i, a in enumerate(seed + j * 2 * math.pi / 5 for j in range(5))]
    far_tree(name, round_ + [((c.c.x, c.c.y, c.c.z + rz * 0.36), (across * 0.33, across * 0.32, rz * 0.62))], main, (0, 0, low + rz * 0.4, trunk_r * 1.1), far_look)
    return m


def wisteria(name="TreeWisteria"):
    """An umbrella of leaves from which violet racemes hang on all sides (board 04 HIDDEN ROUTE, 05 LIFE)."""
    rnd = random.Random(77)
    m = Model(name)
    c = Crown((0, 0, 9.9), (5.6, 5.6, 2.9), 77)
    c.lobe((0, 0, 10.4), 3.2, 0.72)
    c.ring(6, -0.05, 0.62, 2.15, 0.2)
    c.ring(3, 0.4, 0.3, 1.9, 0.9)
    stem(m, (0, 0, 0), 9.4, 0.6, (0.7, -0.4), [(at + (c.c - at) * 0.2 + Vector((0, 0, -0.4)), 0.35 + 0.1 * i) for i, (at, r, s) in enumerate(c.lobes[1:6])], 7, twist=0.45, seed=7)
    c.cores(m, "wisteria", 0.6, 1, 0.74)
    c.leaves(m, "fresh", 190, 1.2, "wisteria", 0.55, 1.25)
    cards = []
    for i in range(64):  # the racemes: long at the rim, short inside
        a, k = i * 2.39996 + rnd.uniform(-0.2, 0.2), math.sqrt((i + 0.6) / 64)
        x, y = math.cos(a) * 5.3 * k, math.sin(a) * 5.3 * k
        long = rnd.uniform(2.6, 4.9) * (0.62 + 0.45 * k)
        top = 9.7 + 1.0 * (1 - k * k) - 0.5 * k
        t = a + math.pi / 2 + rnd.uniform(-0.8, 0.8)
        lit = 0.42 + 0.36 * k + rnd.uniform(-0.1, 0.16)
        d = Vector((math.cos(a), math.sin(a), 0.35))
        half, z = rnd.uniform(1.05, 1.45), top
        for j, (share, w) in enumerate(((0.42, 1.0), (0.36, 0.78), (0.3, 0.5))):  # heads of blossom that get smaller downwards
            h = long * share
            cards.append((3, (x + rnd.uniform(-0.1, 0.1), y + rnd.uniform(-0.1, 0.1), z - h / 2), (math.cos(t + j * 0.9), math.sin(t + j * 0.9), 0), (0, 0, 1), half * w, h * 0.62, d, hx(np.clip(ramp("wisteria", lit + 0.1 - 0.12 * j), 0, 1)), 0.9, 1.02))
            z -= h * 0.84
        if i % 6 == 0:
            cards.append((1, (x, y, top - long * 0.4), (math.cos(t), math.sin(t), 0), (0, 0, 1), 1.0, long * 0.42, d, hx(ramp("fresh", lit)), 0.8, 1.0, 0.1, 0.9))
    m.cards(cards)
    m.solid(0.2, 3.2, 0.1, 1.5, 6.4, 1.5)
    m.save(ao=0.5, reach=6, rays=24)
    far_tree(name, [((0, 0, 8.6), (5.5, 5.5, 2.6)), ((0, 0, 10.9), (4.4, 4.4, 1.9))], ("#8a68c8", "#b08ce6", "#c0a8e6", "#b4d47c"), (0, 0, 7.5, 0.6))


def flame(m, at, high, wide, count, seed, size=0.85, sides=8):
    """A dark flame: cards stand upright on a slim spindle, close together, lighter on top."""
    rnd = random.Random(seed)
    at = Vector(at)

    def girth(t):
        return wide * float(np.interp(t, [0, 0.06, 0.2, 0.4, 0.62, 0.82, 0.94, 1], [0.5, 0.8, 1.0, 0.98, 0.78, 0.46, 0.2, 0.0]))
    foot = high * 0.055
    m.cylinder("WoodDark", at + Vector((0, 0, -0.2)), at + Vector((0, 0, foot + 0.8)), 0.36, 0.3, 5, False)
    o = m.lathe("Paint", [(0.1, foot + 0.1)] + [(girth(t) * 0.8, foot + (high - foot) * t) for t in (0.04, 0.22, 0.45, 0.68, 0.86)] + [(0, high * 0.97)], at, sides, smooth=80, ao=False)
    m.tint(o, lambda p: tuple(ramp("cypress", 0.12 + 0.3 * (p.z - at.z) / high) * 0.8))
    cards = []
    for i in range(count):
        t = ((i + 0.5) / count) ** 0.92
        g = i * 2.39996 + rnd.uniform(-0.3, 0.3)
        d = Vector((math.cos(g), math.sin(g), 0))
        r = girth(t) * rnd.uniform(0.84, 1.04)
        s = size * rnd.uniform(0.85, 1.15) * (0.55 + 0.5 * girth(t) / wide)
        side = (Vector((-d.y, d.x, 0)) + d * rnd.uniform(-0.4, 0.4)).normalized()
        up = (Vector((0, 0, 1)) + d * rnd.uniform(-0.28, 0.1) + side * rnd.uniform(-0.2, 0.2)).normalized()
        lit = 0.26 + 0.34 * t + 0.34 * rnd.random() ** 1.5
        cards.append((0, at + d * r + Vector((0, 0, foot + (high - foot) * t)), side, up, s, s * 1.55, d + Vector((0, 0, 0.35)), hx(ramp("cypress", lit)), 0.82, 1.06))
    for q in ((1, 0, 0), (0, 1, 0)):
        cards.append((0, at + Vector((0, 0, high - 0.7)), q, (0, 0, 1), 0.34, 1.0, (0, -0.3, 1), hx(ramp("cypress", 0.8)), 0.9, 1))
    m.cards(cards)


def cypress_(name, high, wide, count, seed, size=0.85, solid=True):
    m = Model(name)
    flame(m, (0, 0, 0), high, wide, count, seed, size)
    m.solid(*((0, high * 0.3, 0, wide * 1.1, high * 0.6, wide * 1.1) if solid else (0, 4, 0, 1.7, 8, 1.7)))
    m.save(ao=0.5, reach=6, rays=24)
    f = Model(name)
    o = f.lathe("Paint", [(0.3, high * 0.03), (wide * 0.86, high * 0.12), (wide * 1.0, high * 0.32), (wide * 0.84, high * 0.56), (wide * 0.46, high * 0.8), (0, high)], (0, 0, 0), 7, smooth=80, ao=False)
    f.tint(o, lambda p: tuple(ramp("cypress", 0.1 + 0.5 * p.z / high + 0.14 * math.sin(math.atan2(p.y, p.x) * 3 + p.z)) * 0.78))
    f.save(ao=0, ground=None, far=True)


def clipped(name="TreeClipped"):
    """A ball on a stem, cut by a gardener."""
    m = Model(name)
    stem(m, (0, 0, 0), 5.0, 0.3, (0.1, 0), (), 7, seed=4, flare=1.6)
    c = Crown((0, 0, 6.2), (2.75, 2.75, 2.75), 31)
    c.lobe((0, 0, 6.2), 2.65, 1.0)
    c.cores(m, "clip", 0.7, 2, 0.88)
    c.leaves(m, "clip", 290, 0.66, spread=0.98)
    m.solid(0, 2.2, 0, 0.9, 4.4, 0.9)
    m.save(ao=0.5, reach=6, rays=24)
    far_tree(name, [((0, 0, 6.2), (2.85, 2.85, 2.85))], "clip", (0, 0, 4.2, 0.4))


def tree_ring(name="TreeRing"):
    """The old tree of a square: a broad crown over a round ivory bench."""
    rnd = random.Random(90)
    m = Model(name)
    c = Crown((0, 0, 17.4), (12, 12, 8.4), 90)
    c.lobe((0, 0, 17.4), 6.6, 0.82)
    c.ring(8, -0.36, 0.68, 4.1, 0.1)
    c.ring(6, 0.16, 0.56, 4.0, 0.5)
    c.ring(4, 0.56, 0.3, 3.5, 0.2)
    c.lobe((0.4, -0.3, 22.6), 3.2)
    ends = [(at + (c.c - at) * 0.18 + Vector((0, 0, -0.6)), 0.1 + 0.1 * i) for i, (at, r, s) in enumerate(c.lobes[1:9])]
    stem(m, (0, 0, 1.6), 13.5, 1.75, (0.6, 0.4), ends, 10, twist=0.35, seed=9, flare=1.75)
    c.cores(m, "fresh", 0.62, 1)
    c.leaves(m, "fresh", 650, 2.1)
    # the ring: a bench outside, earth, grass and flowers inside
    m.lathe("WhiteStone", [(6.15, 0), (6.15, 0.35), (5.75, 0.5), (5.75, 1.5), (6.3, 1.62), (6.3, 2.0), (6.2, 2.1), (4.7, 2.1), (4.6, 2.0), (4.6, 1.6)], segments=24, smooth=25)
    m.lathe("BrassMetal", [(5.75, 1.02), (5.83, 1.05), (5.83, 1.22), (5.75, 1.25)], segments=24, ao=False)
    o = m.lathe("Lawn", [(4.62, 1.72), (2.4, 2.05), (0, 2.2)], segments=16, smooth=60)
    cards = []
    for i in range(34):
        a, k = i * 2.39996, rnd.uniform(2.6, 4.1)
        p = Vector((math.cos(a) * k, math.sin(a) * k, 2.2))
        s = rnd.uniform(0.6, 0.9)
        t = Vector((-math.sin(a), math.cos(a), 0))
        if i % 3 == 0:
            cards.append((2, p + Vector((0, 0, s * 0.6)), t, (0, 0, 1), s, s, (0, 0, 1), "#8dbb5c", 0.7, 1.0))
        elif i % 3 == 1:
            cards.append((0, p + Vector((0, 0, 0.25)), t, (-math.cos(a) * 0.5, -math.sin(a) * 0.5, 0.8), s, s, (math.cos(a), math.sin(a), 1), "#7cae52", 0.7, 1.0))
        else:
            cards.append((3, p + Vector((0, 0, 0.5)), t, (-math.cos(a) * 0.5, -math.sin(a) * 0.5, 0.8), s, s, (math.cos(a), math.sin(a), 1), (PINK + WHITE_)[rnd.randrange(6)], 0.85, 1.0))
    m.cards(cards)
    for i in range(8):
        a = math.radians(i * 45 + 22.5)
        m.solid(math.cos(a) * 5.45, 1.05, math.sin(a) * 5.45, 1.75, 2.1, 4.75, -(i * 45 + 22.5))
    m.solid(0, 1.0, 0, 8.6, 2.0, 8.6)
    m.solid(0.1, 8.5, -0.1, 2.9, 13.5, 2.9)
    m.save(ao=0.6, reach=8, rays=30)
    f = Model(name)
    for at, radii in (((0, 0, 15.8), (11.6, 11.4, 6.0)), ((0.4, 0, 20.4), (8.0, 8.0, 5.3))):
        ico(f, at, radii, lambda p: tuple(np.clip(ramp("fresh", 0.5 + 0.55 * (p.z - 17.4) / 8.4) * 0.74, 0, 1)), 1, 3, 0.06)
    o = f.cylinder("Paint", (0, 0, 0), (0, 0, 13), 1.7, 1.5, 3, False, ao=False)
    f.tint(o, lambda p: rgb("#5b4433"))
    o = f.lathe("Paint", [(6.2, 0), (6.2, 2.1)], segments=6, ao=False)
    f.tint(o, lambda p: rgb("#d8cdb8"))
    f.save(ao=0, ground=None, far=True)


TREES = {
    "Tree": lambda: leafy("Tree", 15, 11, "fresh", 3, 6, 300, 1.3),
    "TreeDeep": lambda: leafy("TreeDeep", 17, 11.5, "deep", 12, 7, 320, 1.35, 0.27, 0.68),
    "TreeRose": lambda: leafy("TreeRose", 14, 12, "rose", 25, 7, 330, 1.25, 0.33, 0.6, "rose", 0.72, 1.35),
    "TreeWisteria": wisteria,
    "TreeOlive": lambda: leafy("TreeOlive", 12.5, 11, "olive", 38, 5, 300, 1.15, 0.36, 0.72, squash=0.86),
    "TreeCypress": lambda: cypress_("TreeCypress", 18, 2.05, 302, 5),
    "TreeGold": lambda: leafy("TreeGold", 14.5, 10.5, "gold", 47, 6, 290, 1.25),
    "TreeClipped": clipped,
    "TreeRing": tree_ring,
    "WildLeaf": lambda: leafy("WildLeaf", 14.5, 11, "fresh", 103, 5, 105, 2.0, 0.3, 0.6, wild=True),
    "WildDeep": lambda: leafy("WildDeep", 16, 10.5, "deep", 112, 5, 105, 2.0, 0.26, 0.62, wild=True),
    "WildRose": lambda: leafy("WildRose", 13, 11.5, "rose", 125, 5, 105, 1.95, 0.3, 0.55, "rose", 0.75, 2.05, wild=True),
    "WildOlive": lambda: leafy("WildOlive", 12, 11, "olive", 138, 5, 100, 1.9, 0.32, 0.62, squash=0.9, wild=True),
    "WildCypress": lambda: cypress_("WildCypress", 16, 1.95, 96, 145, 1.3, False),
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
