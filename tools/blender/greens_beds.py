"""What grows between the houses of the first island: curtains of hanging green for terraces and cliffs (boards 02 LOWER FACE, 04
HIDDEN ROUTE), flower beds with a stone rim, hydrangeas, hedges, planted beds, patches of the meadow. `blend.sh greens_beds [names]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from greens import *
from mathutils import noise

SKY = Vector((0, 0, 1))


def spray(cards, rnd, p, d, s, colours, lit, cell=0, tilt=0.45):
    """One card of leaves or blossom at p that looks to d. colours: a ramp or a list."""
    d = Vector(d).normalized()
    face = (d + Vector((rnd.uniform(-tilt, tilt), rnd.uniform(-tilt, tilt), rnd.uniform(-tilt * 0.4, tilt)))).normalized()
    a = face.orthogonal().normalized()
    a.rotate(Matrix.Rotation(rnd.uniform(0, 6.283), 3, face))
    c = ramp(colours, lit) if isinstance(colours, str) else np.array(rgb(colours[rnd.randrange(len(colours))])) * (0.74 + 0.26 * lit)
    cards.append((cell, p, a, face.cross(a), s, s, d + SKY * 0.35, hx(np.clip(c * 1.04, 0, 1)), 0.92, 1.0))


def tuft(cards, rnd, p, s, lit=0.6, tall=1.0, turn_=None):
    a = rnd.uniform(0, 3.14) if turn_ is None else turn_
    lean_ = Vector((rnd.uniform(-0.25, 0.25), rnd.uniform(-0.25, 0.25), 1)).normalized()
    cards.append((2, Vector(p) + lean_ * s * tall * 0.94, (math.cos(a), math.sin(a), 0), lean_, s, s * tall, (math.sin(a) * 0.8, -math.cos(a) * 0.8, 0.6), hx(ramp("fresh", lit + 0.12)), 0.72, 1.06))


def bush(m, cards, at, radii, count, size, colours="fresh", seed=1, flowers=None, share=0.0, flower_size=None, core=True):
    """A round bush on the ground; its cards are added to `cards`."""
    rnd = random.Random(seed)
    at = Vector(at)
    if core:
        ico(m, at, tuple(r * 0.78 for r in radii), lambda p: ramp(colours, 0.3 + 0.3 * (p.z - at.z) / radii[2]) * 0.66, 1, seed)
    for i in range(count):
        z = 1 - 1.55 * (i + 0.5) / count
        h, g, k = math.sqrt(max(0, 1 - z * z)), i * 2.39996 + rnd.uniform(-0.4, 0.4), rnd.uniform(0.84, 1.05)
        d = Vector((math.cos(g) * h, math.sin(g) * h, z))
        p = at + Vector((d.x * radii[0] * k, d.y * radii[1] * k, d.z * radii[2] * k))
        lit = 0.42 + 0.4 * z + rnd.uniform(-0.08, 0.1)
        flower = flowers is not None and z > -0.3 and rnd.random() < share
        spray(cards, rnd, p + d * (0.12 if flower else 0), d, (flower_size or size) * rnd.uniform(0.85, 1.15) if flower else size * rnd.uniform(0.85, 1.2), flowers if flower else colours, lit, 3 if flower else 0)


# --- hanging green --------------------------------------------------------------------------------------------------------------

def hanging(name, drop, seed, flowers, share, colours=("deep", "fresh")):
    """A curtain 12 wide: a roll of leaves on the edge, tongues of leaves of uneven length, ivy that trails out of them, blossom."""
    rnd = random.Random(seed)
    m, cards = Model(name), []
    tongues = []
    x = -5.0
    while x < 5.3:
        wide = rnd.uniform(1.3, 2.3)
        tongues.append([x + rnd.uniform(-0.2, 0.2), wide, rnd.uniform(0.3, 0.75) * (0.8 if abs(x) > 4 else 1)])
        x += wide * 0.95
    tongues[1 + rnd.randrange(len(tongues) - 2)][2] = 1.0

    def reach(x):  # how far down it hangs here
        return drop * max(0.14, max(t * (1 - (abs(x - c) / (w * 0.95)) ** 2) for c, w, t in tongues))
    for c, wide, t in tongues:  # trailing ivy: starts inside the leaves, thin, each strand at a depth of its own
        for k in range(2 if t > 0.55 or drop < 10 else 1):
            x = c + rnd.uniform(-0.45, 0.45) * wide * (1 if k else 0.4)
            long = drop * t * (1 if k == 0 else rnd.uniform(0.5, 0.75))
            half, z, y, first = wide * rnd.uniform(0.36, 0.5), -rnd.uniform(0, 0.6), -0.45 - 0.5 * k - rnd.uniform(0, 0.3), True
            lean_ = rnd.uniform(-0.05, 0.05)
            while long + z > 0.4:
                h = min(half * 3.0, long + z)
                last = long + z - h < 0.6
                q = -z / drop
                lit = 0.4 + 0.12 * k + 0.24 * (1 - q) + rnd.uniform(-0.06, 0.08)
                cards.append((1, (x + lean_ * -z, y, z - h / 2), (1, rnd.uniform(-0.45, 0.45), 0), (lean_, 0, 1), half * (1 - 0.3 * q) * rnd.uniform(0.9, 1.1), h / 2, (0, -1, 0.5), hx(ramp(colours[k % 2], lit)), 0.86, 1.0, 0.04 if first else 0.1, 1.0 if last else 0.62))
                z -= h * 0.82
                first = False
        for i in range(round(3 + (0.34 if drop < 20 else 0.27) * drop * t)):  # the body of leaves, dense above, thin at the end
            q = ((i + rnd.random()) / round(3 + (0.34 if drop < 20 else 0.27) * drop * t)) ** 1.25 * 0.78
            w = wide * (1 - 0.7 * q)
            spray(cards, rnd, Vector((c + rnd.uniform(-0.55, 0.55) * w, rnd.uniform(-1.6, -0.6), -0.4 - drop * t * q)), (rnd.uniform(-0.5, 0.5), -1, 0.5), rnd.uniform(0.7, 1.15) * (1 - 0.35 * q), colours[1 if rnd.random() < 0.7 else 0], 0.72 - 0.3 * q + rnd.uniform(-0.12, 0.14), 0, 0.55)
    for i in range(24):  # the roll on the edge
        x = -5.5 + 11 * (i + 0.5) / 24
        spray(cards, rnd, Vector((x + rnd.uniform(-0.3, 0.3), rnd.uniform(-1.4, -0.1), rnd.uniform(-0.9, 0.4))), (rnd.uniform(-0.4, 0.4), -0.8, 0.8), rnd.uniform(0.75, 1.2), "fresh", rnd.uniform(0.5, 0.92))
    if flowers:
        clusters = [(rnd.uniform(-5, 5), rnd.uniform(0.0, 0.5)) for _ in range(6)]
        for i in range(share):
            cx, t = clusters[i % 6]
            x = max(-5.6, min(5.6, cx + rnd.uniform(-1.1, 1.1)))
            z = -reach(x) * max(0, t + rnd.uniform(-0.1, 0.14)) + rnd.uniform(-0.5, 0.4)
            tone_ = flowers[(i % 6) % len(flowers)]
            spray(cards, rnd, Vector((x, rnd.uniform(-1.85, -1.2), z)), (rnd.uniform(-0.3, 0.3), -1, 0.35), rnd.uniform(0.55, 0.95), tone_, rnd.uniform(0.6, 1.0), 3, 0.3)
    m.cards(cards)
    m.save(ao=0, ground=None)
    f = Model(name)
    verts, faces = [(-6, -0.75, 0.9), (-6, -0.75, -0.13 * drop), (6, -0.75, -0.13 * drop), (6, -0.75, 0.9)], [(0, 1, 2, 3)]
    for i, (c, wide, t) in enumerate(tongues):  # every tongue: a blade that narrows to its own depth
        q, y, w = len(verts), -0.8 - 0.12 * (i % 3), wide * 0.55
        verts += [(c - w, y, 0.2), (c - w * 0.8, y, -drop * t * 0.5), (c, y, -drop * t), (c + w * 0.8, y, -drop * t * 0.5), (c + w, y, 0.2)]
        faces.append((q, q + 1, q + 2, q + 3, q + 4))
    o = f.mesh("Paint", verts, faces, ao=False)
    f.tint(o, lambda p: tuple(ramp("fresh", 0.62 if p.z > 0 else max(0.1, 0.45 + 0.35 * p.z / drop)) * 0.74))
    f.save(ao=0, ground=None, far=True)


# --- beds -------------------------------------------------------------------------------------------------------------------------

def flower_bed():
    """A trough of ivory stone at the foot of a wall or on a square, full to the brim."""
    m, cards, rnd = Model("FlowerBed"), [], random.Random(61)
    m.box("WhiteStone", (0, 0, 0.18), (8.2, 3.0, 0.36), bevel=0.06, skip="d")
    m.box("IvoryStone", (0, 0, 0.62), (7.8, 2.6, 0.7), skip="td")
    for y in (-1.25, 1.25):
        m.box("WhiteStone", (0, y, 1.08), (8.2, 0.5, 0.34), bevel=0.08)
    for x in (-3.85, 3.85):
        m.box("WhiteStone", (x, 0, 1.08), (0.5, 2.05, 0.34), bevel=0.08, skip="fb")
    m.box("Paint", (0, 0, 1.0), (7.3, 2.1, 0.1), colour="#57402e", skip="dlrfb", ao=False)
    tones = [PINK, WHITE_, VIOLET_, PINK, VIOLET_]
    for i in range(5):
        x = -3.0 + i * 1.5
        bush(m, cards, (x, rnd.uniform(-0.15, 0.15), 1.45), (1.05, 1.1, rnd.uniform(0.8, 1.05)), 20, 0.62, "fresh" if i % 2 else "deep", 62 + i, tones[i], 0.48, 0.58)
    for i in range(11):  # over the rim
        x = -3.6 + i * 0.72 + rnd.uniform(-0.25, 0.25)
        if i % 4 == 1:
            l = rnd.uniform(0.9, 1.25)
            cards.append((1, (x, -1.6, 1.3 - l / 2), (1, 0, 0), (0, 0, 1), 0.42, l / 2, (0, -1, 0.5), hx(ramp("deep", 0.6)), 0.85, 1, 0.3, 1))
        else:
            spray(cards, rnd, Vector((x, rnd.uniform(-1.6, -1.3), rnd.uniform(1.2, 1.45))), (rnd.uniform(-0.3, 0.3), -1, 0.7), rnd.uniform(0.42, 0.6), "fresh", rnd.uniform(0.45, 0.8))
    m.cards(cards)
    m.solid(0, 0.65, 0, 8.2, 1.3, 3.0)
    m.save(ao=0.6, reach=5, rays=30)


def hydrangea():
    """Big heads of blue and lilac over broad leaves, in a low stone ring (board 04 KEY LANDMARK)."""
    m, cards = Model("Hydrangea"), []
    m.box("WhiteStone", (0, 0, 0.3), (5.4, 3.0, 0.6), bevel=0.12, skip="d")
    for i, (x, y, r, h, tone_) in enumerate(((-1.35, 0.05, 1.05, 1.15, BLUE_), (0.05, -0.1, 1.2, 1.45, VIOLET_), (1.4, 0.05, 1.05, 1.1, BLUE_))):
        bush(m, cards, (x, y, 0.75 + h * 0.55), (r, 1.15, h), 30, 0.66, "deep", 70 + i, tone_, 0.62, 0.68)
    m.cards(cards)
    m.solid(0, 1.0, 0, 5.4, 2.0, 3.0)
    m.save(ao=0.6, reach=5, rays=30)


def bush_():
    m, cards = Model("Bush"), []
    bush(m, cards, (0, 0, 1.0), (1.25, 1.25, 1.15), 46, 0.62, "fresh", 80, WHITE_, 0.14, 0.42)
    m.cards(cards)
    m.solid(0, 0.9, 0, 1.8, 1.8, 1.8)
    m.save(ao=0.5, reach=5, rays=24)


def palm_pot():
    """A palm in a pot of ivory stone with a band of brass."""
    m, cards, rnd = Model("PalmPot"), [], random.Random(88)
    m.lathe("IvoryStone", [(0.75, 0), (0.85, 0.12), (0.8, 0.3), (1.12, 1.2), (1.2, 1.55)], segments=12, smooth=50)
    m.lathe("WhiteStone", [(1.2, 1.5), (1.36, 1.56), (1.36, 1.82), (1.28, 1.9), (1.05, 1.9), (1.02, 1.7)], segments=12, smooth=30)
    m.lathe("BrassMetal", [(1.0, 0.86), (1.07, 0.88), (1.12, 1.04), (1.07, 1.06)], segments=12, ao=False)
    m.box("Paint", (0, 0, 1.72), (1.5, 1.5, 0.06), colour="#57402e", skip="dlrfb", ao=False)
    m.lathe("WoodDark", [(0.36, 1.7), (0.24, 2.3), (0.3, 3.1), (0.22, 4.4), (0.26, 5.0)], segments=7, smooth=60)
    for ring_, (n, low, size, tall) in enumerate(((7, -0.25, 1.15, 1.5), (7, 0.35, 1.1, 1.6), (5, 1.2, 0.95, 1.5))):
        for i in range(n):
            a = (i + 0.5 * ring_) / n * 2 * math.pi + rnd.uniform(-0.15, 0.15)
            d = Vector((math.cos(a), math.sin(a), low + rnd.uniform(-0.12, 0.12))).normalized()
            side = Vector((math.sin(a), -math.cos(a), 0))
            cards.append((2, Vector((0, 0, 4.9)) + d * size * tall * 0.95, side, d, size * 0.8, size * tall, d + SKY * 0.8, hx(ramp("clip", 0.35 + 0.2 * ring_ + rnd.uniform(0, 0.12))), 0.72, 1.0))
    for i in range(9):
        a = i * 0.7
        spray(cards, rnd, Vector((math.cos(a) * 0.85, math.sin(a) * 0.85, 2.1)), (math.cos(a), math.sin(a), 0.6), 0.5, PINK if i % 3 == 0 else "fresh", 0.7, 3 if i % 3 == 0 else 0)
    m.cards(cards)
    m.solid(0, 1.0, 0, 2.7, 2.0, 2.7)
    m.save(ao=0.6, reach=5, rays=30)


def hedge_long():
    """A clipped hedge: a soft box, dense, light on top. It joins its neighbour every 10 studs."""
    m, cards, rnd = Model("HedgeLong"), [], random.Random(95)
    o = m.box("Paint", (0, 0, 1.4), (9.7, 1.6, 2.8), bevel=0.3, skip="d")
    m.tint(o, lambda p: tuple(ramp("clip", 0.12 + 0.12 * p.z) * 0.74))
    for face, n in (("f", 50), ("b", 50), ("t", 36), ("l", 9), ("r", 9)):
        for i in range(n):
            u, v = ((i + rnd.random()) / n, (i * 0.618034 + rnd.uniform(-0.06, 0.06)) % 1)
            if face in "fb":
                k = -1 if face == "f" else 1
                p, d = Vector((-4.8 + 9.6 * u, k * 0.86, 0.35 + 2.4 * v)), (0, k, 0.25)
                lit = 0.24 + 0.4 * v
            elif face == "t":
                p, d = Vector((-4.8 + 9.6 * u, -0.8 + 1.6 * v, 2.86)), (0, (v - 0.5) * 0.6, 1)
                lit = 0.8
            else:
                k = -1 if face == "l" else 1
                p, d = Vector((k * 4.84, -0.7 + 1.4 * u, 0.4 + 2.3 * v)), (k, 0, 0.25)
                lit = 0.24 + 0.4 * v
            spray(cards, rnd, p, d, rnd.uniform(0.52, 0.72), "clip", lit + rnd.uniform(-0.07, 0.09), 0, 0.28)
    m.cards(cards)
    m.solid(0, 1.5, 0, 10, 3.0, 2.0)
    m.save(ao=0.5, reach=4, rays=24)


def garden_bed(name, seed, cypresses, bushes, flowers, tree=None):
    """A free-form bed 14 across: a low kerb of ivory stone, a mound of lawn, a cypress or two, bushes and drifts of flowers."""
    rnd = random.Random(seed)
    m, cards = Model(name), []
    n = 26

    def rim_(a):
        return 5.9 + 0.9 * math.sin(2 * a + seed) + 0.45 * math.sin(3 * a + seed * 1.7)

    def edge(a, k=1.0):
        return Vector((math.cos(a) * rim_(a) * k * 1.05, math.sin(a) * rim_(a) * k * 0.8, 0))
    line = [edge(2 * math.pi * i / n) for i in range(n)]
    m.sweep("WhiteStone", line, [(-0.3, 0), (0.3, 0), (0.3, 0.55), (0.2, 0.68), (-0.2, 0.68), (-0.3, 0.55)], closed=True, smooth=25)
    verts, faces = [], []
    for k, z in ((0.97, 0.5), (0.7, 0.95), (0.35, 1.25)):
        verts += [edge(2 * math.pi * i / n, k) + Vector((0, 0, z)) for i in range(n)]
    verts.append(Vector((0, 0, 1.35)))
    for r_ in range(2):
        for i in range(n):
            j = (i + 1) % n
            faces.append((r_ * n + i, r_ * n + j, (r_ + 1) * n + j, (r_ + 1) * n + i))
    faces += [(2 * n + i, 2 * n + (i + 1) % n, 3 * n) for i in range(n)]
    m.mesh("Lawn", verts, faces, smooth=80)

    def ground(x, y):
        a = math.atan2(y / 0.8, x / 1.05)
        k = math.hypot(x / 1.05, y / 0.8) / rim_(a)
        return float(np.interp(k, [0, 0.35, 0.7, 0.97, 1.1], [1.35, 1.25, 0.95, 0.5, 0.2]))
    for i, (x, y, high, wide, count) in enumerate(cypresses):
        flame(m, (x, y, ground(x, y) - 0.1), high, wide, count, seed + i, 1.0, 7)
        m.solid(x, high * 0.3 + 1, -y, wide * 1.1, high * 0.6, wide * 1.1)
    for i, (x, y, r, h, colours, tone_, share) in enumerate(bushes):
        bush(m, cards, (x, y, ground(x, y) + h * 0.5), (r, r * 0.95, h), round(20 * r), 0.42 + 0.22 * r, colours, seed + 20 + i, tone_, share, 0.4 + 0.18 * r)
    for (x, y, wide, count, tone_) in flowers:  # drifts: leaves close to the ground, blossom over them
        for i in range(count):
            a, k = i * 2.39996, math.sqrt((i + 0.5) / count) * wide
            px, py = x + math.cos(a) * k * 1.25, y + math.sin(a) * k * 0.75
            z = ground(px, py)
            if i % 3 == 0:
                spray(cards, rnd, Vector((px, py, z + 0.25)), (math.cos(a) * 0.4, math.sin(a) * 0.4, 1), 0.62, "fresh", 0.5)
            else:
                spray(cards, rnd, Vector((px, py, z + rnd.uniform(0.45, 0.75))), (math.cos(a) * 0.5, math.sin(a) * 0.5 - 0.3, 1), rnd.uniform(0.42, 0.62), tone_, rnd.uniform(0.7, 1), 3)
    for i in range(9):
        a = rnd.uniform(0, 6.28)
        p = edge(a, rnd.uniform(0.55, 0.88))
        tuft(cards, rnd, (p.x, p.y, ground(p.x, p.y) - 0.1), rnd.uniform(0.55, 0.8), 0.7, 1.1)
    m.cards(cards)
    m.solid(0, 0.35, 0, 11.5, 0.7, 8.2)
    m.save(ao=0.6, reach=7, rays=30)


MEADOW = ("#8fb64c", "#7fa845", "#a5c65c", "#6f9a40", "#b4c968")  # of the ground around it


def stand(cards, rnd, cell, at, s, tone_, tall=1.0, low=0.62, high=1.08, lean=0.2, turn_=None):
    """Something that grows upright from a point of the ground: a card on its foot."""
    a = rnd.uniform(0, math.pi) if turn_ is None else turn_
    up = (SKY + Vector((rnd.uniform(-lean, lean), rnd.uniform(-lean, lean), 0))).normalized()
    cards.append((cell, Vector(at) + up * s * tall * 0.96, (math.cos(a), math.sin(a), 0), up, s, s * tall, SKY, tone_, low, high))


def meadow(name, seed, count, across, flowers, ferns=0.1, size=1.0):
    """A patch of wild ground (board S061-V06 GRASS): long blades that arch, short thick turf between them, and where flowers stand
    they stand together, one kind beside the other. It lies on uneven ground and has no rim: it thins out."""
    m, rnd, groups = Model(name), random.Random(seed), ([], [])
    spots = [(cell, tone_, rnd.uniform(0, 6.28), rnd.uniform(0.25, 0.7) * across) for cell, tone_ in flowers]
    for i in range(count):
        a, k = i * 2.39996 + rnd.uniform(-0.25, 0.25), math.sqrt((i + 0.4) / count) * across
        x, y = math.cos(a) * k, math.sin(a) * k * 0.86
        fade = (1 - 0.4 * (k / across) ** 2) * size
        group = groups[i % 2]
        near = sorted((math.hypot(x - math.cos(g) * d, y - math.sin(g) * d), n) for n, (_, _, g, d) in enumerate(spots))
        if near and near[0][0] < across * 0.36 and i % 4:
            cell, tone_, _, _ = spots[near[0][1]]
            stand(group, rnd, cell, (x, y, -0.2), rnd.uniform(0.95, 1.3) * fade, tone_[rnd.randrange(len(tone_))], 1.05)
        elif rnd.random() < ferns:
            stand(group, rnd, FERN, (x, y, -0.25), rnd.uniform(1.1, 1.5) * fade, MEADOW[rnd.randrange(4)], 1.0, 0.55)
        elif i % 3 == 0:
            stand(group, rnd, TURF, (x, y, -0.3), rnd.uniform(1.1, 1.5) * fade, MEADOW[rnd.randrange(5)], 0.9)
        else:
            stand(group, rnd, BLADES, (x, y, -0.25), rnd.uniform(1.1, 1.75) * fade, MEADOW[rnd.randrange(5)], rnd.uniform(0.95, 1.25))
    put_leaves(m, groups)
    m.save(ao=0, ground=None)
    f = Model(name)  # from afar: the same colours on a fifth of the cards
    few = []
    for i in range(max(5, count // 6)):
        a, k = i * 2.39996, math.sqrt((i + 0.4) / max(5, count // 6)) * across * 0.8
        few.append((MASS, (math.cos(a) * k, math.sin(a) * k * 0.86, 0.35), (1, 0, 0.1), (0, 1, 0.3), 1.9, 1.7, SKY, (spots[i % len(spots)][1][0] if spots and i % 3 == 0 else MEADOW[i % 5]), 0.9, 1.0))
    f.cards(few, "FarBoughs", 4)
    f.save(ao=0, ground=None, far=True)


def wild_flowers():
    meadow("WildFlowers", 150, 46, 4.9, [(DAISY, ("#fffdf2", "#f6f0ff")), (SPIKE, ("#b48fe4", "#a07be0")), (DAISY, ("#f7bcd9", "#f09cc9")), (SPIKE, ("#8fa6f2", "#a3b8fb"))])


def wild_grass():
    meadow("WildGrass", 163, 34, 4.6, [], 0.12, 1.1)


THINGS = {
    "HangGreenA": lambda: hanging("HangGreenA", 8, 5, (PINK, PINK, VIOLET_), 34),
    "HangGreenB": lambda: hanging("HangGreenB", 14, 8, None, 0),
    "HangGreenC": lambda: hanging("HangGreenC", 22, 13, (VIOLET_, WHITE_, VIOLET_), 30),
    "FlowerBed": flower_bed,
    "Hydrangea": hydrangea,
    "Bush": bush_,
    "PalmPot": palm_pot,
    "HedgeLong": hedge_long,
    "GardenBedA": lambda: garden_bed("GardenBedA", 3, [(-2.6, 0.9, 12.5, 1.55, 120)], [(1.6, 1.3, 1.9, 1.7, "fresh", None, 0), (3.6, -0.3, 1.3, 1.1, "deep", PINK, 0.4), (-0.3, -0.2, 1.2, 1.0, "deep", WHITE_, 0.45)], [(-2.6, -2.1, 1.7, 22, PINK), (1.4, -2.3, 1.7, 22, VIOLET_), (-4.6, 0.2, 1.0, 10, WHITE_)]),
    "GardenBedB": lambda: garden_bed("GardenBedB", 8, [(2.9, 0.9, 13.5, 1.5, 110), (4.4, -0.3, 9.5, 1.3, 70)], [(-2.6, 0.8, 1.9, 1.9, "rose", "rose", 0.8), (0.2, 1.2, 1.4, 1.2, "fresh", None, 0), (-4.3, -0.6, 1.1, 0.9, "clip", None, 0)], [(-1.4, -2.0, 1.8, 24, BLUE_), (2.0, -1.9, 1.5, 18, WHITE_)]),
    "WildFlowers": wild_flowers,
    "WildGrass": wild_grass,
}


if __name__ == "__main__":
    for name, make in THINGS.items():
        if wanted(name):
            reset()
            make()
    reset()
    if wanted("HangScene"):
        m = Model("PvWall")
        m.box("IvoryStone", (0, 2, -11), (50, 4, 24), skip="b")
        m.box("WhiteStone", (0, 1.6, 1.2), (50, 5, 0.6))
        saved = OUT
        import gtlib
        gtlib.OUT = os.environ.get("GT_PREVIEW", OUT)  # a stand-in: not a model of the game
        m.save(ao=0, ground=None)
        import shutil
        for n in ("HangGreenA", "HangGreenB", "HangGreenC"):
            shutil.copy(os.path.join(saved, n + ".gtb"), gtlib.OUT)
        assemble("HangScene", [("PvWall", 0, 0, 0, 0), ("HangGreenA", -15, -0.6, 1.4, 0), ("HangGreenB", 0, -0.6, 1.4, 0), ("HangGreenC", 15, -0.6, 1.4, 0)], [((-8, -44, -4), (0, 0, -9), 34)], people=[(-7, -3, -23)], floor=False, size=(1280, 720), samples=48)
        gtlib.OUT = saved
    if wanted("BedScene"):
        assemble("BedScene", [("FlowerBed", -13, 0, 0, 0), ("Hydrangea", -5, 0, 0, 0), ("Bush", 0.5, 0, 0, 0), ("PalmPot", 4.5, 0, 0, 0), ("HedgeLong", 13, 0, 0, 0), ("GardenBedA", -10, 14, 0, 0), ("GardenBedB", 8, 14, 0, 0), ("WildFlowers", -5, -9, 0, 0), ("WildGrass", 6, -9, 0, 0)], [((0, -26, 13), (0, 3, 1.8), 27), ((2, -24, 4), (-1, -6, 1.5), 32)], people=[(-1.6, 4, 0)], size=(1280, 720), samples=48)
    if wanted("GardenScene"):
        rows = [("TreeRing", 0, 34, 0, 0), ("TreeRose", -22, 20, 0, 40), ("Tree", 22, 22, 0, 10), ("TreeWisteria", -36, 32, 0, 70), ("TreeGold", 38, 34, 0, 0), ("TreeDeep", -26, 46, 0, 120), ("TreeOlive", 24, 48, 0, 0),
                ("TreeClipped", -11, 10, 0, 0), ("TreeClipped", 11, 10, 0, 90), ("GardenBedA", -30, 4, 0, 0), ("GardenBedB", 30, 5, 0, 0), ("HedgeLong", -11, 52, 0, 0), ("HedgeLong", 0, 53, 0, 0), ("HedgeLong", 11, 52, 0, 0),
                ("FlowerBed", -11, 3, 0, 0), ("FlowerBed", 11, 3, 0, 0), ("Hydrangea", -20, -6, 0, 20), ("Hydrangea", 20, -6, 0, -20), ("PalmPot", -7, -4, 0, 0), ("PalmPot", 7, -4, 0, 60), ("Bush", -26, -9, 0, 0), ("WildFlowers", 32, -10, 0, 0),
                ("BoulderB", -44, 6, 0, 0), ("BoulderA", -38, 0, 0, 60), ("WildRose", 58, 60, 0, 0), ("WildLeaf", 46, 72, 0, 50), ("WildDeep", -52, 70, 0, 0), ("WildOlive", -64, 50, 0, 0), ("WildCypress", 68, 48, 0, 0)]
        rows += [("TreeCypress", x, y, 0, x * 7) for x, y in ((-17, 58), (17, 58), (-46, 44), (48, 46), (-33, 60), (34, 62))]
        assemble("GardenScene", rows, [((0, -44, 9), (0, 20, 10), 26), ((-60, -120, 46), (0, 30, 6), 40)], people=[(3, 6, 0), (-4, 14, 0), (14, 30, 0)], size=(1280, 720), samples=64)
