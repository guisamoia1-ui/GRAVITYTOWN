"""The Gravity Institute, part 5: Institute, what the city sees: the outer faces of the shell with its buttresses, the dome of glass, the
portal, the great stair and the planted terraces. `far()` is its simple shape for a long distance."""
from institute_shape import *
import institute_hall as hall
from institute_decks import green

STONE, BLOCK = "WhiteStone", "IvoryStone"
OUT = -MID - FACE  # the outer face of the shell in flat space (the city sees it along +y)
STEPS = 16  # of the great stair
STAIR = dict(foot=-158.0, head=-112.0, half=22.0, low=-14.0, run=17.6)
OUTER = [(0, 0), (0, 1.0), (0.9, 2.0), (1.4, 2.0), (2.2, 3.2)]
PLAIN = [(0, 0), (0, 1.2), (1.1, 1.9), (2.2, 3.2)]  # on the far side, where nobody comes near
TERRACES = ((19.0, -1.0, PIERS[3] - 6.0), (33.0, -8.0, PIERS[2] + 12.0))  # (outer edge, height, how far along the wall)


def bay_face(m, i):
    s, wide = bay(i)
    half = hall.half_of(i)
    first = len(m.objects)
    blind = i in WALL
    if i in NORTH:
        orders(m, half, n=4, y=-MID, profile=PLAIN, **hall.LOWER)
        spandrel(m, half, hall.LOWER["spring"], hall.LOWER["rise"], (0.0,), wide, hall.SILL, n=4, y=OUT, material=BLOCK)
        legs = (hall.SILL, 52.0)
    else:
        legs = (0.0, 4.0)
    orders(m, half, SPRING, CROWN - SPRING, legs, n=4, y=-MID, profile=PLAIN if i in NORTH else OUTER)
    spandrel(m, half, SPRING, CROWN - SPRING, legs[:1], wide, TOP - 1, n=4, y=OUT, material=BLOCK)
    if i not in NORTH:
        thin_arch(m, BRASS, half, SPRING, CROWN - SPRING, (79.0,), 2.4, 0.4, OUT - 0.05, 4)
    if blind:
        # the back of the training wall: a deep blind arch with a string course, the lower half in blocks, green on the string
        line = arch_line(half, SPRING, CROWN - SPRING, 0, 4, (0.0,))
        facing(m, BLOCK, [(x, -MID, z) for x, z in line], [tuple(range(len(line)))], (0, -1, 0))
        m.box(STONE, (0, -MID - 0.7, 45.0), (half * 2, 1.4, 2.2), skip="blr")
        m.box(BRASS, (0, -MID - 1.45, 45.0), (half * 2, 0.12, 0.5), skip="blr", ao=False)
        for z0, spring, rise in ((6.0, 27.0, 11.0), (50.5, 72.0, 11.0)):
            orders(m, half * 0.56, spring, rise, (z0,), 4, [(0, 0), (0, 0.8), (1.2, 0.8), (1.6, 0)], -MID)
    bend(m, first, s, -1)


def buttress(m, s, lit=True):
    """The outer pier: broad below the entry, slim above, with bands of brass where the arches spring."""
    first = len(m.objects)
    plan = [(-2.7, OUT), (-2.7, OUT - 1.8), (-1.6, OUT - 2.9), (1.6, OUT - 2.9), (2.7, OUT - 1.8), (2.7, OUT)]
    contour(m, BLOCK, plan, [(1.7, LOW), (0.8, LOW + 8), (0.6, -2.6)], core=(0, OUT), smooth=12)
    contour(m, STONE, plan, [(0.5, 0.2), (0.5, 3.0), (0, 4.0), (0, 73.0), (0.8, 75.8), (0.8, 76.4)], core=(0, OUT), smooth=12)
    contour(m, BRASS, plan, [(1.0, 76.4), (1.0, 77.4), (0.0, 77.7)], core=(0, OUT), smooth=12)
    if lit:
        contour(m, BRASS, plan, [(0.3, 4.0), (0.3, 4.9)], core=(0, OUT), ao=False)
    if lit:
        contour(m, "LampLit", plan[1:-1], [(0.1, 77.8), (0.1, 78.5)], core=(0, OUT), ao=False)
    contour(m, STONE, plan, [(0, 77.5), (-0.9, TOP - 1)], core=(0, OUT), smooth=12)
    contour(m, STONE, [(-2.0, OUT), (-2.0, OUT - 1.2), (2.0, OUT - 1.2), (2.0, OUT)], [(0, TOP + 2), (0, 115.0)], core=(0, OUT), smooth=12)
    for q in (-1, 1):  # it is broader than the wall between two openings: its back
        facing(m, STONE, [(q * 1.0, OUT, LOW), (q * 2.8, OUT, LOW), (q * 2.8, OUT, 74.5), (q * 3.8, OUT, 76.0), (q * 3.8, OUT, 77.6), (q * 1.0, OUT, 77.6)], [(0, 1, 2, 3, 4, 5)], (0, 1, 0), ao=False)
    bend(m, first, s, -1)
    m.lamp(P(s, MID + FACE + 5, 78.0), 13, 0.55)
    m.lamp(P(s, MID + FACE + 5, 5.0), 10, 0.4)


def dome(m):
    ts = hall.TS
    verts, faces = [], []
    for k in range(25):
        for t in ts:
            verts.append(roofp(k, t))
    n = len(ts)
    for k in range(25):
        j = (k + 1) % 25
        for q in range(n - 1):
            faces.append((k * n + q, j * n + q, j * n + q + 1, k * n + q + 1))
    up = lambda c: Vector((c.x - EYE[0], c.y - EYE[1], 60))
    # teal to the city; the engine culls these panes from inside, where only the pale glass is seen and the sky through it
    facing(m, "DomeGlass", verts, faces, up, smooth=60, ao=False)
    facing(m, "Glass", verts, faces, lambda c: -up(c), smooth=60, ao=False)
    for k in range(25):
        rows, core = hall.rib_rows(k, ts, [(-1.15, 0.0), (-0.9, -1.1), (0.9, -1.1), (1.15, 0.0)])
        core = [Vector(sum(r, Vector()) / 4) - (sum(r[1:3], Vector()) / 2 - (r[0] + r[3]) / 2) for r in rows]
        loft(m, STONE, rows, core, smooth=15)
        rows, _ = hall.rib_rows(k, ts, [(-0.28, -1.2), (0.28, -1.2)])
        loft(m, BRASS, rows, core, smooth=30, ao=False)
    for t in hall.PURLINS:
        hall.purlin(m, t, [(-0.7, 0.1), (-0.5, -0.75), (0.5, -0.75), (0.7, 0.1)], BRASS, ao=False)
    crown_ring(m)


def roofp(k, t):
    return hall.roof(k, t)


def crown_ring(m):
    """The ring of the oculus, eight curved arms and the finial over the core."""
    x, y = EYE
    at = (x, y, 0)
    r = EYE_R
    m.lathe(STONE, [(r + 1.2, 170.4), (r - 0.6, 169.2), (r - 2.2, 170.4), (r - 2.2, 173.4), (r + 1.2, 173.4), (r + 1.2, 170.4)][::-1], at, 20, smooth=25)
    m.lathe(BRASS, [(r + 1.3, 171.4), (r + 1.3, 172.4)], at, 20, smooth=60, ao=False)
    m.lathe(BRASS, [(r - 2.3, 172.6), (r - 2.3, 171.4)], at, 20, smooth=60, ao=False)
    for i in range(8):
        a = i * math.pi / 4 + math.pi / 8
        c, s = math.cos(a), math.sin(a)
        line = [Vector((x + c * q, y + s * q, z)) for q, z in ((r - 1.0, 172.4), (14.5, 178.0), (8.5, 181.4), (2.4, 182.4))]
        bar(m, STONE, line, 1.3, 1.6)
    m.lathe(BRASS, [(0, 178.6), (1.6, 178.8), (3.2, 180.2), (3.6, 181.4), (3.6, 183.4), (2.2, 184.6), (1.1, 187.0), (1.6, 188.0), (0.7, 189.4), (0, 195.0)], at, 8, smooth=40)


def cupola(m, s, simple=False):
    """A small turret with a teal cap on the head of a pier beside the portal (board 01, landmark B)."""
    p, n = P(s, 5.4), N(s)
    x, y, yaw = p.x, p.y, math.degrees(math.atan2(n.y, n.x)) + 90
    k = 6 if simple else 9
    m.box(STONE, (x, y, 121.2), (10.4, 9.6, 5.6), yaw, bevel=0 if simple else 0.35, skip="d")
    m.lathe(STONE, [(4.5, 123.6), (4.2, 131.0), (5.3, 132.2), (5.3, 133.0)], (x, y, 0), k, smooth=20)
    m.lathe(BRASS, [(5.4, 132.2), (5.4, 133.0), (4.9, 133.3)], (x, y, 0), k, smooth=20, ao=False)
    cap = [(4.9, 133.2), (4.7, 136.0), (3.4, 138.8), (0.7, 140.6)]
    if simple:
        o = m.lathe("Paint", cap, (x, y, 0), k, smooth=60, ao=False)
        m.tint(o, lambda p: rgb("#2f9096"))
    else:
        m.lathe("DomeGlass", cap, (x, y, 0), k, smooth=60, ao=False)
        for i in range(3):  # lit slits towards the city
            a = math.radians(yaw - 90 + (i - 1) * 72)
            f = Vector((math.cos(a), math.sin(a), 0))
            t = Vector((-f.y, f.x, 0))
            patch(m, "LampLit", [Vector((x, y, h)) + f * 4.5 + t * e for e, h in ((-0.75, 125), (0.75, 125), (0.75, 129), (0, 130.2), (-0.75, 129))], f)
    m.lathe(BRASS, [(0.9, 140.2), (1.3, 141.2), (0.4, 142.4), (0, 146.5)], (x, y, 0), 4 if simple else 6, smooth=60, ao=False)


def portal(m):
    """The block of the entry with its deep arch, a terrace with a balustrade on top, and the greatest arch of the hall over it."""
    w = 27.0
    hall.portal_face(m, -112.0, 0, w)
    line = arch_line(hall.PORTAL["half"], hall.PORTAL["spring"], hall.PORTAL["rise"], 0, 8, hall.PORTAL_LEGS)
    ys = (-98.0, -101.5, -108.5, -112.0)
    loft(m, BLOCK, [[Vector((x, y, z)) for y in ys] for x, z in line], [Vector((0, -105, 20))] * len(line), smooth=30).data.flip_normals()
    inner = arch_line(hall.PORTAL["half"], hall.PORTAL["spring"], hall.PORTAL["rise"], -0.7, 8, hall.PORTAL_LEGS)
    for a in (-105.0,):
        rows = [[Vector((p[0], a - 1.3, p[1])), Vector((q[0], a - 1.0, q[1])), Vector((q[0], a + 1.0, q[1])), Vector((p[0], a + 1.3, p[1]))] for p, q in zip(line, inner)]
        loft(m, STONE, rows, [Vector((0, a, 20))] * len(rows), smooth=20).data.flip_normals()
    top = hall.BLOCK_TOP
    for q in (-1, 1):
        x = q * w
        facing(m, BLOCK, [(x, -112, -20), (x, -98, -20), (x, -98, 0), (x, -112, 0), (x, -98, top), (x, -112, top)], [(0, 1, 2, 3), (3, 2, 4, 5)], (q, 0, 0))
    # its cornice and the terrace on it
    edge = [(-w, -97.5), (-w, -112.0), (w, -112.0), (w, -97.5)]
    cornice(m, [(x, y, top - 1.6) for x, y in edge], False, 2.2)
    facing(m, STONE, [(-w, -112, top + 0.6), (w, -112, top + 0.6), (w, -97, top + 0.6), (-w, -97, top + 0.6)], [(0, 1, 2, 3)], (0, 0, 1))
    rail(m, [Vector((x, y, top + 0.6)) for x, y in ((-w + 0.4, -100), (-w + 0.4, -111.6), (w - 0.4, -111.6), (w - 0.4, -100))], every=14.8, step=30)
    for q in (-1, 1):
        green(m, [Vector((q * 19 - 5, -112.8, top + 1.4)), Vector((q * 19, -112.8, top + 1.4)), Vector((q * 19 + 5, -112.8, top + 1.4))], 11, seed=300 + q, size=3.0, one=True)
    # the great arch over it
    first = len(m.objects)
    g = hall.GREAT
    orders(m, g["half"], g["spring"], g["rise"], (top, 62.0), 8, OUTER, -MID)
    spandrel(m, g["half"], g["spring"], g["rise"], (top,), PIERS[0] * 2, TOP - 1, 8, y=OUT, material=BLOCK)
    thin_arch(m, BRASS, g["half"], g["spring"], g["rise"], (62.0,), 2.4, 0.5, OUT - 0.05, 8)
    m.box(STONE, (0, OUT - 0.6, 97.6), (4.2, 2.6, 7.0), bevel=0.4)
    bend(m, first, 0, -1)
    orbit(m, (0, -98 - MID - FACE - 3.4, 108.5), 5.6)


def orbit(m, at, r, yaw=0.0):
    """The sign of the Institute on a wall, of few faces."""
    first = len(m.objects)
    t = r * 0.05
    sec = [(-t, -t), (t, -t), (t, t), (-t, t)]
    m.ring(BRASS, (0, 0, 0), r, sec[1:], (0, -1, 0), 16, smooth=20, ao=False)
    o = m.ring(BRASS, (0, 0, 0), r * 1.35, sec[1:], (0, -1, 0), 18, smooth=20, ao=False)
    o.data.transform(Matrix.Translation((0, -t * 2, 0)) @ Matrix.Rotation(math.radians(-24), 4, "Y") @ Matrix.Diagonal((1, 1, 0.3, 1)))
    m.ball(BRASS, (0, -t, 0), r * 0.3, 8, 5, (1, 0.6, 1), ao=False)
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))


def stair_line(y):
    """Height of the great stair's slope at y."""
    f, h, run = STAIR["foot"], STAIR["head"], STAIR["run"]
    if y <= f + run:
        return STAIR["low"] + 7.0 * max(0, y - f) / run
    if y <= h - run:
        return -7.0
    return -7.0 + 7.0 * min(1, (y - (h - run)) / run)


def great_stair(m):
    f, h, run, half = STAIR["foot"], STAIR["head"], STAIR["run"], STAIR["half"]
    n = STEPS // 2
    rise = 14.0 / STEPS
    verts, faces, brass = [], [], []
    for y0, z0 in ((f, -14.0), (h - run, -7.0)):
        for k in range(n):
            a, b, u, v = y0 + run * k / n, y0 + run * (k + 1) / n, z0 + rise * k, z0 + rise * (k + 1)
            q = len(verts)
            verts += [(-half, a, u), (half, a, u), (half, a, v), (-half, a, v), (half, b, v), (-half, b, v)]
            faces += [(q, q + 1, q + 2, q + 3), (q + 3, q + 2, q + 4, q + 5)]
    o = m.mesh(STONE, verts, faces, ao=False)
    m.tint(o, lambda p: (0.97, 0.95, 0.91))
    us = even(-half, half, 7.4)
    d = us[1] - us[0]
    slabs(m, "MarblePaving", lambda u, v: Vector((u, v, -7.0)), [(f + run, (f + h) / 2, us), ((f + h) / 2, h - run, [us[0]] + [u + d / 2 for u in us[:-1]] + [us[-1]])], (0, 0, 1), seed=200)
    # broad cheeks with a cap, a rail and pedestals that carry plants
    ys = [f, f + run, h - run, h]
    under = lambda y: -15.2 - 30.0 * ((y - f) / (h - f)) ** 2  # a flying arch from the plaza to the rock
    spans = [f, f + run, (f + h) / 2, h - run, h]
    for q in (-1, 1):
        rows, core = [], []
        for y in spans:
            z = stair_line(y)
            low = under(y)
            rows.append([Vector((q * x, y, zz)) for x, zz in ((half, z - 1.2), (half, z + 1.3), (half - 0.25, z + 1.4), (half - 0.25, z + 2.0), (half + 5.6, z + 2.0), (half + 5.6, z + 1.4), (half + 5.3, z + 1.3), (half + 5.3, low))])
            core.append(Vector((q * (half + 2.6), y, z - 3)))
        loft(m, STONE, rows, core, smooth=12)
        facing(m, STONE, [(q * half, f, -14), (q * (half + 5.3), f, -14), (q * (half + 5.3), f, -12), (q * half, f, -12)], [(0, 1, 2, 3)], (0, -1, 0))
        line = [Vector((q * (half + 1.0), y, stair_line(y) + 2.0)) for y in ys]
        rail(m, [line[1], line[2]], every=30, high=2.8, kerb=False)
        rail(m, [line[2], line[3]], every=40, high=2.8, kerb=False, ends=(False, True))
        rail(m, [line[0] + Vector((0, 5.0, 2.0)), line[1]], every=40, high=2.8, kerb=False, ends=(True, False))
        # the pedestal at the foot
        x = q * (half + 2.8)
        m.box(STONE, (x, f + 1.6, -11.4), (7.4, 7.0, 7.4), bevel=0.35, skip="d")
        m.box(STONE, (x, f + 1.6, -7.5), (8.2, 7.8, 0.9), bevel=0.25)
        m.box(BRASS, (x, f + 1.6, -8.3), (7.6, 7.2, 0.4), skip="td", ao=False)
        trough(m, (x, f + 1.6, -7.05), 6.4, 6.0, 2.6, 0, seed=210 + q, flowers="#f3ead6", hang=6)
        trough(m, (q * (half + 3.4), f + run + 5.4, -5.0), 3.2, 7.0, 2.4, 0, seed=214 + q, flowers="#f3b3bd")
    facing(m, BLOCK, [(-27.4, h + 6, LOW), (27.4, h + 6, LOW), (27.4, h + 6, -5), (-27.4, h + 6, -5)], [(0, 1, 2, 3)], (0, -1, 0))
    # the underside
    ys, low = spans, under
    loft(m, BLOCK, [[Vector((-half - 5.3, y, low(y))), Vector((half + 5.3, y, low(y)))] for y in ys], [Vector((0, y, 0)) for y in ys], smooth=40)
    facing(m, STONE, [(-half, f, -14), (half, f, -14), (half, f, low(f)), (-half, f, low(f))], [(0, 1, 2, 3)], (0, -1, 0))


def terraces(m):
    """Planted steps on both sides of the stair, around the foot of the hall."""
    for q in (1, -1):
        way = lambda s: s if q > 0 else ROUND - s
        inner = 7.0
        for j, (off, z, end) in enumerate(TERRACES):
            start = solve(lambda s: P(s, off).x - 27.3, 2, 60)
            ss = even(start, end, 15)
            # floor
            f = lambda u, v: P(way(u), v, z)
            back = lambda s, o: P(way(max(s, solve(lambda k: P(k, o).x - 27.3, 2, 60))), o, z)
            rows = [[back(s, inner), back(s, (inner + off) / 2), back(s, off)] for s in ss]
            loft(m, BLOCK, rows, [r[1] - Z3 * 4 for r in rows], smooth=20)
            # its face: a nosing, a line of brass, a tall wall with blind arches
            ways = [(P(way(s), off + 1) - P(way(s), off)) for s in ss]
            sec = [(-1.2, 1.2), (0.5, 1.2), (0.5, 0.2), (0.0, -0.3), (0.0, -2.2)]
            loft(m, STONE, [[P(way(s), off + a, z + b) for a, b in [(-1.2, 0.0)] + sec] for s in ss], [P(way(s), off - 2, z - 1) for s in ss], smooth=15)
            loft(m, BRASS, [[P(way(s), off + 0.55, z + 0.45), P(way(s), off + 0.55, z + 0.95)] for s in ss], [P(way(s), off - 2, z) for s in ss], smooth=15, ao=False)
            low = LOW if j else -8.0
            n = max(2, round((end - start) / 15.5))
            for i in range(n):
                a, b = start + (end - start) * i / n, start + (end - start) * (i + 1) / n
                first = len(m.objects)
                wide = b - a
                if j:
                    half, spring, rise = wide / 2 - 2.6, z - 17.0, 10.5
                    spandrel(m, half, spring, rise, (LOW,), wide, z - 2.2, 4, u=0.0, y=0, material=BLOCK)
                    line = arch_line(half, spring, rise, 0, 4, (LOW,))
                    loft(m, STONE, [[Vector((x, 0, h)), Vector((x, 1.8, h))] for x, h in line], [Vector((0, 1, spring))] * len(line), smooth=25).data.flip_normals()
                    facing(m, BLOCK, [(x, 1.8, h) for x, h in line], [tuple(range(len(line)))], (0, -1, 0))
                    thin_arch(m, BRASS, half, spring, rise, (spring - 4,), 0.5, 0.3, -0.05, 4)
                else:
                    facing(m, BLOCK, [(-wide / 2, 0, low), (wide / 2, 0, low), (wide / 2, 0, z - 2.2), (-wide / 2, 0, z - 2.2)], [(0, 1, 2, 3)], (0, -1, 0))
                for o in m.objects[first:]:
                    o.data.transform(Matrix.Translation((0, -off, 0)))
                bend(m, first, way((a + b) / 2), -1)
            # the far end
            e = way(end)
            for way_ in (T(e), -T(e)):
                facing(m, BLOCK, [P(e, inner, low), P(e, off, low), P(e, off, z + 1.2), P(e, inner, z + 1.2)], [(0, 1, 2, 3)], way_)
            if not j:  # the underside of the upper step, where it goes on beyond the lower one
                us = even(TERRACES[1][2] - 1, end, 15)
                loft(m, BLOCK, [[P(way(s), inner, low), P(way(s), off, low)] for s in us], [P(way(s), (inner + off) / 2, 0) for s in us], smooth=20)
            else:  # the side beside the stair
                a, b = Vector((q * 27.2, -100, 0)), P(way(start), off)
                facing(m, BLOCK, [(a.x, a.y, LOW), (a.x, b.y, LOW), (a.x, b.y, z), (a.x, a.y, z)], [(0, 1, 2, 3)], (-q, 0, 0))
            line = [P(way(s), off - 0.4, z + 1.2) for s in ss]
            rail(m, line, every=40, high=2.6, step=20, kerb=False, mid=False, lamps=(0,) if q < 0 else (0,))
            # green
            for i, s in enumerate(even(start + 7, end - 6, 19)):
                a = way(s)
                n_ = N(a)
                yaw = math.degrees(math.atan2(n_.y, n_.x)) + 90
                p = [P(a - d, off + 0.8, z + 1.5) for d in (5.0, 0, -5.0)]
                green(m, p, 8 + 5 * ((i + j) % 3), 1, 230 + i * 3 + 40 * j + (20 if q > 0 else 0), 3.4, "#f3ead6" if (i + j) % 3 == 0 else None, one=True, thin=1.4)
                if i == j:
                    trough(m, P(a, off - 6.4, z), 9.0, 4.2, 2.6, yaw, seed=260 + i + j * 9, flowers="#f3b3bd" if j else None)
                else:
                    bush(m, P(a, off - 5.0, z + 1.5), 3.8, 280 + i, DEEP)


Z3 = Vector((0, 0, 1))


def masts(m):
    """Two tall banners on the plaza, at the foot of the stair."""
    for q in (-1, 1):
        x, y, z = q * 34.0, -161.0, -14.0
        m.box(STONE, (x, y, z + 1.6), (5.6, 5.6, 3.2), bevel=0.3, skip="d")
        m.box(STONE, (x, y, z + 3.7), (6.4, 6.4, 1.0), bevel=0.25)
        m.box(BRASS, (x, y, z + 2.9), (5.8, 5.8, 0.4), skip="td", ao=False)
        m.lathe(STONE, [(1.5, z + 4.2), (0.95, z + 5.6), (0.75, z + 20), (0.6, z + 37.5)], (x, y, 0), 7, smooth=40)
        m.lathe(BRASS, [(0.6, z + 37.0), (1.1, z + 37.6), (1.0, z + 38.4), (0.4, z + 38.8), (1.3, z + 40.0), (1.0, z + 41.4), (0, z + 43.6)], (x, y, 0), 7, smooth=40, ao=False)
        m.box(BRASS, (x, y, z + 35.6), (11.0, 0.7, 0.7), ao=False)
        for yaw in (0, 180):
            hall.pennant(m, (x, y, z + 35.0), 8.6, 23.0, yaw, 0.95, bar_=False, orbit=yaw == 0)


def build():
    m = Big("Institute")
    for i in BAYS:
        bay_face(m, i)
        if i not in (0, 1, 21, 22):  # the terraces stand before these
            hall.foot_bay(m, i, -1, 3)
        hall.beam(m, *bay(i), -1, False)
    for i, s in enumerate(PIERS):
        buttress(m, s, not 7 < i < 16)
    for q in (-1, 1):
        hall.beam(m, q * PIERS[0] / 2, PIERS[0], -1, False)
    d = MID + FACE
    a, b = PIERS[0] + 2, PIERS[23] - 2
    first = len(m.objects)
    for q in (-1, 1):  # behind the edges of the portal's block
        facing(m, BLOCK, [(q * 26.6, OUT, -20), (q * 31, OUT, -20), (q * 31, OUT, hall.BLOCK_TOP + 1), (q * 26.6, OUT, hall.BLOCK_TOP + 1)], [(0, 1, 2, 3)], (0, -1, 0))
    bend(m, first, 0, -1)
    hall.around(m, STONE, [(d, -3.6), (d + 1.6, -2.2), (d + 1.6, -0.6), (d, 0.2)], a, b, step=17.6)
    hall.around(m, STONE, [(d, TOP - 2.4), (d + 2.4, TOP - 0.4), (d + 2.4, TOP + 1.0), (d, TOP + 2.0)], step=17.6)
    hall.around(m, BRASS, [(d + 2.45, TOP), (d + 2.45, TOP + 0.6)], ao=False, step=17.6)
    hall.around(m, STONE, [(d, 114.4), (d + 2.8, 117.0), (d + 2.8, 118.6), (d + 1.4, 119.0), (d + 1.4, 121.4), (d - 1.2, 121.4), (d - 1.2, 119.2), (2.0, 118.3)], step=17.6)
    hall.around(m, BRASS, [(d + 2.85, 117.5), (d + 2.85, 118.1)], ao=False, step=17.6)
    dome(m)
    for s in (PIERS[0], PIERS[23]):
        cupola(m, s)
    portal(m)
    great_stair(m)
    terraces(m)
    masts(m)
    # green over the great arches
    for i in range(18):
        s = ROUND * (i + 0.5 + 0.22 * math.sin(i * 2.4)) / 18
        w = 5.0 + 2.0 * (i % 3)
        green(m, [P(s + k, d + 2.2, 121.6) for k in (-w, 0, w)], 13 + 5 * (i * 7 % 4), 1, 400 + i, 4.0, one=True, thin=1.5)
    for i in WALL:
        s, wide = bay(i)
        green(m, [P(s + e, MID + 1.6, 46.4) for e in (-5, 0, 5)], 9, 1, 430 + i, 2.6, one=True)
    n = N(PIERS[18])
    orbit(m, P(PIERS[18], MID + FACE + 3.4, 60.0), 7.0, math.degrees(math.atan2(n.y, n.x)) + 90)
    return m


# --- the simple shape ---------------------------------------------------------------------------------------------------------------------

def far():
    """The whole Institute for a long distance, in ivory, gold and teal. It is as open as the real one: through the great arches one
    sees the other side of the wall, the galleries, the core and the sky."""
    m = Big("Institute")
    IVORY, DEEPER = rgb("#eadfc8"), rgb("#d6c7a9")
    TEAL, LIGHT, BANNER = rgb("#2a8a90"), rgb("#4fadb0"), rgb("#1f7b82")
    flat = lambda colour: (lambda p: colour)

    def panel(points, colour, way=(0, -1, 0)):
        o = facing(m, "Paint", points, [tuple(range(len(points)))], way, ao=False)
        m.tint(o, flat(colour))

    def arcade(s, wide, foot, half, spring, rise, top, back=None, bars=False, gold=True):
        """One bay: the wall around its arch, the depth of the arch, what stands in it."""
        first = len(m.objects)
        spandrel(m, half, spring, rise, (foot,), wide, top, 2, u=0.0, y=-7.0)
        line = arch_line(half, spring, rise, 0, 2, (foot,))
        loft(m, STONE, [[Vector((x, -7, z)), Vector((x, -3.4, z))] for x, z in line], [Vector((0, -5, spring))] * len(line), smooth=30).data.flip_normals()
        if back:
            panel([(x, -3.4, z) for x, z in line], back)
        if bars:
            for q in (-1, 1):
                panel([(q * half / 3 - 0.4, -3.9, foot), (q * half / 3 + 0.4, -3.9, foot), (q * half / 3 + 0.4, -3.9, spring + rise * 0.72), (q * half / 3 - 0.4, -3.9, spring + rise * 0.72)], IVORY)
        if gold:
            thin_arch(m, BRASS, half, spring, rise, (spring - 0.5,), 0.5, 0.9, -7.1, 2)
        bend(m, first, s, -1)

    for i in BAYS:
        s, wide = bay(i)
        half = hall.half_of(i)
        if i not in (0, 1, 21, 22):
            arcade(s, wide, LOW, half - 1.2, -31.5, 15.0, 0.0, gold=False)
        arcade(s, wide, 0.0, half, SPRING, CROWN - SPRING, TOP + 1, DEEPER if i in WALL else None, i not in WALL)
        first = len(m.objects)  # the same wall from inside
        if i in WALL:
            panel([(-wide / 2, -3.4, LOW), (wide / 2, -3.4, LOW), (wide / 2, -3.4, TOP + 1), (-wide / 2, -3.4, TOP + 1)], IVORY, (0, 1, 0))
        else:
            spandrel(m, half, SPRING, CROWN - SPRING, (0.0,), wide, TOP + 1, 2, u=0.0, y=0)
            m.objects[-1].data.transform(place((0, -3.4, 0), 180))
            panel([(-wide / 2, -3.4, LOW), (wide / 2, -3.4, LOW), (wide / 2, -3.4, 0), (-wide / 2, -3.4, 0)], DEEPER, (0, 1, 0))
        bend(m, first, s, -1)
        first = len(m.objects)
        if i in WALL:  # two blind arches in the back of the training wall
            for z0, z1, r in ((6.0, 27.0, 11.0), (50.5, 72.0, 11.0)):
                panel([(x, -3.6, z) for x, z in arch_line(half * 0.56, z1, r, 0, 2, (z0,))], IVORY)
            panel([(-half, -4.4, 43.5), (half, -4.4, 43.5), (half, -4.4, 46.5), (-half, -4.4, 46.5)], IVORY)
        elif i in NORTH:  # the parapet of the gallery
            panel([(-half, -5.5, 40.5), (half, -5.5, 40.5), (half, -5.5, 47.5), (-half, -5.5, 47.5)], IVORY)
        bend(m, first, s, -1)
    # the small openings of the ring beam
    for i in range(25):
        s, wide = bay(i) if i < 23 else ((i * 2 - 47) * PIERS[0] / 2, PIERS[0])
        first = len(m.objects)
        for k in (-0.25, 0.25):
            panel([(k * wide + a, -9.4 + 1.6 * (z - 101) / 14, z) for a, z in ((-3.2, 104), (3.2, 104), (3.2, 108.5), (0, 112.6), (-3.2, 108.5))], rgb("#8fa9b4"))
        bend(m, first, s, -1)
    g = hall.GREAT
    arcade(0.0, PIERS[0] * 2, hall.BLOCK_TOP, g["half"], g["spring"], g["rise"], TOP + 1, None, True)
    for s in PIERS:
        first = len(m.objects)
        contour(m, STONE, [(-2.7, -7.0), (-2.2, -10.0), (2.2, -10.0), (2.7, -7.0)], [(0, LOW), (0, TOP + 1)], core=(0, -7), smooth=12)
        contour(m, BRASS, [(-2.9, -7.0), (-2.4, -10.2), (2.4, -10.2), (2.9, -7.0)], [(0, 75.0), (0, 78.0)], core=(0, -7), ao=False)
        bend(m, first, s, -1)
    for low, high, deep, a, b in ((-3.5, 0.0, 11, 0.0, None), (GALLERY - 3.5, GALLERY, 12, PIERS[7], PIERS[16]), (UPPER - 3.0, UPPER, 10, PIERS[9], PIERS[16])):
        hall.around(m, STONE, [(-1, low), (-deep, low), (-deep, high), (-1, high)], a, b, step=28)
    core = m.ball("Paint", (EYE[0], EYE[1], 112), 20.5, 14, 9, ao=False)
    m.tint(core, lambda p: tuple(a + (b - a) * max(0, min(1, (p.z - 92) / 41)) for a, b in zip(rgb("#1f7079"), rgb("#8fd0cc"))))
    m.lathe(BRASS, [(30.0, 111), (32.2, 111), (32.2, 113), (30.0, 113), (30.0, 111)], (EYE[0], EYE[1], 0), 22, smooth=40, ao=False)
    d = 7.0
    hall.around(m, STONE, [(d, TOP), (d + 2.2, TOP + 1.0), (d + 0.6, 115.0), (d + 2.8, 117), (d + 1.4, 121.4), (1.0, 118.4)], step=28)
    hall.around(m, BRASS, [(d + 2.95, 116.8), (d + 2.95, 118.6), (d + 1.5, 121.6)], ao=False, step=28)  # gold at the foot of the dome
    hall.around(m, STONE, [(d, -3.6), (d + 1.8, -1.6), (d, 0.4)], PIERS[2], PIERS[21], step=28)
    # the dome
    ts = [0, 20, 42, 66, 90]
    n = len(ts)
    verts = [roofp(k, t) for k in range(25) for t in ts]
    faces = [(k * n + q, (k + 1) % 25 * n + q, (k + 1) % 25 * n + q + 1, k * n + q + 1) for k in range(25) for q in range(n - 1)]
    o = facing(m, "Paint", verts, faces, lambda c: Vector((c.x, c.y - 8, 60)), smooth=60, ao=False)
    m.tint(o, lambda p: tuple(a + (b - a) * max(0, min(1, (p.z - BEAM) / (APEX - BEAM))) ** 1.5 for a, b in zip(TEAL, LIGHT)))
    for k in range(25):
        rows, core = hall.rib_rows(k, ts, [(-1.3, 0.3), (0, -1.5), (1.3, 0.3)])
        loft(m, STONE, rows, [sum(r, Vector()) / 3 for r in rows], smooth=15, ao=False)
    for t in (20, 42, 66):
        hall.purlin(m, t, [(-0.8, 0.0), (0, -0.9), (0.8, 0.0)], BRASS, ao=False)
    x, y = EYE
    m.lathe(STONE, [(18.0, 170), (18.0, 173.6), (21.5, 173.6), (21.5, 170)][::-1], (x, y, 0), 14, smooth=20)
    m.lathe(BRASS, [(21.8, 170.4), (21.8, 173.0)], (x, y, 0), 14, smooth=60, ao=False)
    for i in range(4):
        m.box(STONE, (x, y, 176.5), (37, 1.5, 2.0), i * 45, skip="lr")
    m.lathe(BRASS, [(0, 176), (3.6, 180), (3.4, 184), (1.4, 187), (0, 195)], (x, y, 0), 7, smooth=60, ao=False)
    for s in (PIERS[0], PIERS[23]):
        cupola(m, s, True)
    # the portal: open; its banners in golden frames
    w, top, p = 27.0, hall.BLOCK_TOP, hall.PORTAL

    def banner(x, y, z, half, high, way):
        for mat, a, b, e in ((BRASS, half, high, 0.3), ("Paint", half * 0.82, high * 0.95, 0.6)):
            o = patch(m, mat, [(x + u, y + way * e, z + v) for u, v in ((-a, b), (-a, -b * 0.75), (0, -b), (a, -b * 0.75), (a, b))], (0, way, 0))
            if mat == "Paint":
                m.tint(o, flat(BANNER))

    for yy, yaw in ((-112.0, 0), (-98.0, 180)):
        spandrel(m, p["half"], p["spring"], p["rise"], (0.0,), w * 2, top, 3, u=0.0, y=0)
        m.objects[-1].data.transform(place((0, yy, 0), yaw))
        for q in (-1, 1):
            banner(q * 21, yy, 32, 3.9, 13, -1 if yaw == 0 else 1)
    thin_arch(m, BRASS, p["half"], p["spring"], p["rise"], (2.0,), 0.6, 1.1, -112.1, 3)
    line = arch_line(p["half"], p["spring"], p["rise"], 0, 3, (0.0,))
    loft(m, STONE, [[Vector((x, -112, z)), Vector((x, -98, z))] for x, z in line], [Vector((0, -105, 20))] * len(line), smooth=30).data.flip_normals()
    for q in (-1, 1):
        facing(m, STONE, [(q * w, -112, -20), (q * w, -98, -20), (q * w, -98, top + 1), (q * w, -112, top + 1)], [(0, 1, 2, 3)], (q, 0, 0))
    m.box(STONE, (0, -105, top + 1), (w * 2 + 3, 17, 3), skip="b")
    m.box(BRASS, (0, -113.4, top - 0.9), (w * 2 + 3, 0.6, 0.9), skip="b", ao=False)
    panel([(-15, -98, 0), (15, -98, 0), (15, -47, 0), (-15, -47, 0)], IVORY, (0, 0, 1))  # the balcony behind it
    panel([(-15, -112, 0), (15, -112, 0), (15, -98, 0), (-15, -98, 0)], IVORY, (0, 0, 1))
    # the stair, the terraces, the masts
    ys = [STAIR["foot"], STAIR["foot"] + STAIR["run"], STAIR["head"] - STAIR["run"], STAIR["head"]]
    under = lambda y: -15.2 - 30.0 * ((y - ys[0]) / (ys[3] - ys[0])) ** 2
    for y0, y1 in zip(ys, ys[1:]):
        facing(m, STONE, [(-22, y0, stair_line(y0)), (22, y0, stair_line(y0)), (22, y1, stair_line(y1)), (-22, y1, stair_line(y1))], [(0, 1, 2, 3)], (0, 0, 1))
        facing(m, STONE, [(-27.5, y0, under(y0)), (27.5, y0, under(y0)), (27.5, y1, under(y1)), (-27.5, y1, under(y1))], [(0, 1, 2, 3)], (0, 0, -1))
    facing(m, STONE, [(-27.5, ys[0], -15.2), (27.5, ys[0], -15.2), (27.5, ys[0], -14), (-27.5, ys[0], -14)], [(0, 1, 2, 3)], (0, -1, 0))
    for q in (-1, 1):
        loft(m, STONE, [[Vector((q * 22, y, stair_line(y) - 1)), Vector((q * 22, y, stair_line(y) + 2)), Vector((q * 27.5, y, stair_line(y) + 2)), Vector((q * 27.5, y, under(y)))] for y in ys], [Vector((q * 24.8, y, stair_line(y) - 1)) for y in ys], smooth=12)
        m.box(STONE, (q * 24.8, ys[0] + 1.6, -11.0), (8, 8, 8), skip="d")
        way = lambda s: s if q > 0 else ROUND - s
        for j, (off, z, end) in enumerate(TERRACES):
            start = solve(lambda s: P(s, off).x - 27.3, 2, 60)
            ss = even(start, end, 17)
            loft(m, STONE, [[P(way(s), 7, z), P(way(s), off, z), P(way(s), off, LOW if j else -9)] for s in ss], [P(way(s), 10, z - 9) for s in ss], smooth=20)
            loft(m, BRASS, [[P(way(s), off + 0.2, z - 1.4), P(way(s), off + 0.2, z - 0.5)] for s in ss], [P(way(s), 10, z - 1) for s in ss], smooth=20, ao=False)
            facing(m, STONE, [P(way(end), 7, LOW), P(way(end), off, LOW), P(way(end), off, z), P(way(end), 7, z)], [(0, 1, 2, 3)], T(way(end)) * q)
            if j:  # the blind arches of the great wall
                for a, b in zip(ss, ss[1:]):
                    first = len(m.objects)
                    panel([(u, -off - 0.75, v) for u, v in arch_line((b - a) / 2 - 2.4, z - 17, 10.5, 0, 2, (LOW,))], DEEPER)
                    bend(m, first, way((a + b) / 2), -1)
            for i, s in enumerate(even(start + 7, end - 6, 19)):
                n_, t_ = N(way(s)), T(way(s))
                m.cards([(1, P(way(s), off + 1.4, z - 2.5), t_, (0, 0, 1), 5.5, 5.0, n_ + Z3 * 0.5, DEEP[i % 4], 0.75, 0.95), (0, P(way(s), off, z + 2.4), t_, (0, 0, 1), 5.2, 3.2, n_ + Z3 * 0.6, FRESH[i % 4], 0.8, 1.0)])
        m.box(STONE, (q * 34, -161, -11.5), (6, 6, 5), skip="d")
        m.cylinder(STONE, (q * 34, -161, -10), (q * 34, -161, 26), 0.9, sides=5, caps=False)
        for s in (-1, 1):
            banner(q * 34, -161 + s * 0.6, 11, 4.4, 11, s)
    for i in range(18):
        s = ROUND * (i + 0.5 + 0.22 * math.sin(i * 2.4)) / 18
        n_, t_ = N(s), T(s)
        m.cards([(1, P(s, 10.2, 114.5), t_, (0, 0, 1), 5.5, 7.5, n_ + Vector((0, 0, 0.5)), DEEP[i % 4], 0.75, 0.95), (0, P(s, 9.4, 122), t_, (0, 0, 1), 5.0, 3.4, n_ + Vector((0, 0, 0.6)), FRESH[i % 4], 0.8, 1.0)])
    # the stone is painted: warm ivory, a little deeper at the foot
    for o in m.objects:
        if o["gt_mat"] == STONE:
            o["gt_mat"] = "Paint"
            m.tint(o, lambda p: tuple(v * (0.9 + 0.1 * max(0, min(1, (p.z - LOW) / 58))) for v in IVORY))
    return m
