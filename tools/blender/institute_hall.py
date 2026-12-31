"""The Gravity Institute, part 2: InstituteHall, the shell as one sees it from inside: piers, great arches and their tracery, the
gallery storey, the ring beam with its small openings, the training wall B, the inner side of the portal, ribs and purlins of the roof
and the rods that carry the core."""
from institute_shape import *

STONE, BLOCK = "WhiteStone", "IvoryStone"
TALL = (0.0, 3.0, 16.0, 62.0)
LOWER = dict(spring=25.0, rise=15.0, legs=(0.0, 3.0, 14.0))  # the storey under the gallery
SILL = 47.3  # the top of the parapet behind the gallery
FOOT = dict(spring=-31.5, rise=15.0, legs=(LOW, -52.0))
FOOT_ORDERS = [(0, 0), (0, 1.3), (0.8, 2.2), (0.8, 2.7), (1.5, 3.2)]
FOOT_OUT = [(0, 0), (0.4, 1.6), (0.8, 2.7), (1.5, 3.2)]
GREAT = dict(half=24.5, spring=66.0, rise=30.0)  # the arch over the portal


def half_of(i):
    return bay(i)[1] / 2 - 3.4


def pier(m, s, foot=0.0, side=1, lamp=True):
    """A pier between two bays from its foot to the ring beam: chamfered shaft on a block, bands of brass, a flaring capital."""
    first = len(m.objects)
    front = [(-2.2, 0.8), (-2.05, 0.55), (-0.95, -0.5), (0.95, -0.5), (2.05, 0.55), (2.2, 0.8)]
    z = foot
    contour(m, STONE, front, [(0.55, z), (0.55, z + 3.0), (0, z + 3.8), (0, z + 16), (0, 62), (0, 75), (0.0, 85), (0, TOP)], smooth=12)
    contour(m, STONE, front, [(0, TOP + 2), (0, 115.0)], smooth=12)
    # the capital goes around the whole pier, where the arches spring
    contour(m, STONE, PIER, [(0.0, 73.6), (0.75, 75.6), (0.75, 76.2)], smooth=12)
    contour(m, BRASS, PIER, [(0.75, 76.2), (1.0, 76.3), (1.0, 77.2), (0.05, 77.5)], smooth=12)
    if lamp:
        contour(m, "LampLit", PIER[1:-1], [(0.12, 77.6), (0.12, 78.3)], ao=False)
    contour(m, BRASS, front, [(0.35, z + 3.8), (0.35, z + 4.5), (0.0, z + 4.6)], ao=False)
    bend(m, first, s, side)
    if lamp:
        for d in (-1, 1):
            m.lamp(P(s - d * 3.2, -1.6 if side > 0 else 8 + 1.6, 78.0), 13, 0.55)
        m.lamp(P(s, -2.0 if side > 0 else 10, 78.0), 11, 0.5)
        m.lamp(P(s, -2.0 if side > 0 else 10, z + 5.0), 10, 0.45)


def tracery(m, half, foot, spring, rise, cross=()):
    """Three slim lancets in a great opening; no glass."""
    w = half * 2 / 3
    for x in (-w / 2, w / 2):
        rod(m, STONE, [(x, MID, foot), (x, MID, spring - 1)], 0.5, 0.6, ao=False)
    for k in (-1, 0, 1):
        h = w / 2
        r = rise * 0.42
        line = [(x + k * w, z) for x, z in arch_line(h, spring - 1, r, 0, 2, ())]
        rod(m, STONE, [(x, MID, z) for x, z in line], 0.42, 0.5, ao=False)
    for z in cross:
        rod(m, STONE, [(-half, MID, z), (half, MID, z)], 0.42, 0.5, ao=False)


def open_bay(m, i):
    s, wide = bay(i)
    half = half_of(i)
    first = len(m.objects)
    facing(m, STONE, [(-half, MID - FACE, 0), (half, MID - FACE, 0), (half, MID + FACE, 0), (-half, MID + FACE, 0)], [(0, 1, 2, 3)], (0, 0, 1))
    if i in NORTH:
        orders(m, half, n=5, **LOWER)
        spandrel(m, half, LOWER["spring"], LOWER["rise"], LOWER["legs"], wide, SILL, n=5, material=BLOCK)
        legs = (SILL, 52.0, 64.0)
        # the parapet behind the gallery and its coping
        m.box(STONE, (0, MID, SILL + 0.35), (half * 2, FACE * 2 + 0.7, 0.7), skip="dlr")
        thin_arch(m, BRASS, half, LOWER["spring"], LOWER["rise"], (4.5,), 2.35, 0.3, MID - FACE - 0.04, 5)
        z = SILL
    else:
        legs, z = TALL, 0.0
    orders(m, half, SPRING, CROWN - SPRING, legs, n=5)
    spandrel(m, half, SPRING, CROWN - SPRING, legs, wide, TOP, n=5, material=BLOCK)
    thin_arch(m, BRASS, half, SPRING, CROWN - SPRING, (79.0,), 2.35, 0.34, MID - FACE - 0.04, 5)
    tracery(m, half, z + (0.7 if i in NORTH else 0), SPRING, CROWN - SPRING, (62.0,) if i in NORTH else (26.0, 52.0))
    bend(m, first, s)


BLIND = (0, 1, 2, 20, 21, 22)  # here the terraces stand behind the lower arcade: its arches are niches


def blind_foot(m, half, n, both=False):
    line = arch_line(half, FOOT["spring"], FOOT["rise"], 1.2, n, (LOW,))  # a little behind the frame: the frame is bent, the panel is flat
    for way in (-1, 1) if both else (-1,):
        o = facing(m, BLOCK, [(x, MID + way * 1.75, z) for x, z in line], [tuple(range(len(line)))], (0, way, 0), ao=False)
        m.tint(o, lambda p: (1, 0.97, 0.92))
        # three lancets with a warm light behind them, in frames of brass
        for x, w, low_, high in ((0, 1.5, -47.0, -24.5), (-half * 0.5, 1.15, -47.0, -29.0), (half * 0.5, 1.15, -47.0, -29.0)):
            for material, more, out in ((BRASS, 0.4, 2.3), ("LampLit", 0.0, 2.4)):
                y, a = MID + way * out, w + more
                pane = patch(m, material, [(-a + x, y, low_ - more), (a + x, y, low_ - more), (a + x, y, high - 2.2), (a * 0.6 + x, y, high - 0.8 + more * 0.5), (x, y, high + more), (-a * 0.6 + x, y, high - 0.8 + more * 0.5), (-a + x, y, high - 2.2)], (0, way, 0))
                if material == "LampLit":
                    m.tint(pane, lambda p: (1, 1, 1) if p.z > -36 else (0.97, 0.94, 0.88))


def foot_bay(m, i, side=1, n=4):
    """The arcade under the floor of the entry, down to the rock."""
    s, wide = bay(i)
    first = len(m.objects)
    half = wide / 2 - 4.6
    y = MID if side > 0 else -MID
    orders(m, half, n=n, profile=FOOT_ORDERS if side > 0 else FOOT_OUT, y=y, material=BLOCK, **FOOT)
    top = -14.0 if i in WALL and side > 0 else 0.0
    if side > 0 and i in BLIND:
        blind_foot(m, half, n, i in (2, 20))
    spandrel(m, half, FOOT["spring"], FOOT["rise"], FOOT["legs"], wide, top, n=n, u=1.5, y=y - FACE, material=BLOCK)
    bend(m, first, s, side)


def beam(m, s, wide, side=1, reveal=True):
    """One bay of the ring beam: two small pointed openings under the roof."""
    first = len(m.objects)
    w = wide / 2
    y = (MID if side > 0 else -MID) - FACE
    for k in (-0.5, 0.5):
        one = len(m.objects)
        spandrel(m, 3.2, 107.5, 5.2, (104.0,), w, 115.0, n=3, u=0.0, y=y)
        facing(m, STONE, [(-w / 2, y, TOP + 1.5), (w / 2, y, TOP + 1.5), (w / 2, y, 104), (-w / 2, y, 104)], [(0, 1, 2, 3)], (0, -1, 0))
        if reveal:
            line = arch_line(3.2, 107.5, 5.2, 0, 3, (104.0,))
            rows = [[(x, MID - FACE, z), (x, MID + FACE, z)] for x, z in line]
            o = loft(m, STONE, rows, [(0, MID, 108)] * len(rows), smooth=25)
            o.data.flip_normals()
            facing(m, STONE, [(-3.2, MID - FACE, 104), (3.2, MID - FACE, 104), (3.2, MID + FACE, 104), (-3.2, MID + FACE, 104)], [(0, 1, 2, 3)], (0, 0, 1))
        for o in m.objects[one:]:
            o.data.transform(Matrix.Translation((k * w, 0, 0)))
    bend(m, first, s, side)


def around(m, material, section, a=0.0, b=None, step=13.0, smooth=30, **kw):
    """A moulding along the wall: section = [(off, height), ...] from its foot over its nose to its top."""
    b = ROUND if b is None else b
    n = max(1, round((b - a) / step))
    closed = abs(b - a - ROUND) < 0.01
    ss = [a + (b - a) * i / n for i in range(n if closed else n + 1)]
    flat = len({p[0] for p in section}) == 1  # a strip on the outside of the wall
    mid = (sum(p[0] for p in (section[0], section[-1])) / 2 - flat, sum(p[1] for p in section) / len(section))
    return loft(m, material, [[P(s, o, h) for o, h in section] for s in ss], [P(s, *mid) for s in ss], closed=closed, smooth=smooth, **kw)


# --- the roof ---------------------------------------------------------------------------------------------------------------------------

def rib_foot(k):
    return P(RIBS[k % 25], 2.0, BEAM)


def roof(k, t):
    """A point of the glass over rib k (a fraction lies between two ribs); t in degrees: 0 at the ring beam, 90 at the oculus."""
    def one(j):
        p = rib_foot(j)
        d = Vector((p.x - EYE[0], p.y - EYE[1], 0)).normalized()
        q = Vector((EYE[0], EYE[1], 0)) + d * EYE_R
        c = math.cos(math.radians(t))
        return Vector((q.x + (p.x - q.x) * c, q.y + (p.y - q.y) * c, BEAM + (APEX - BEAM) * math.sin(math.radians(t))))
    j = math.floor(k)
    order = lambda j: (j - 1) % 25  # RIBS ends with the one over the portal, which stands between the piers 23 and 0
    a = one(order(j))
    return a if k == j else a.lerp(one(order(j + 1)), k - j)


def rib_rows(k, ts, section, wide=1.0):
    """Stations of a rib: section = [(across, into the chamber), ...]."""
    rows, core = [], []
    for t in ts:
        p, q = roof(k, max(0, t - 2)), roof(k, min(90, t + 2))
        d = (q - p).normalized()
        at = roof(k, t)
        side = d.cross(Vector((0, 0, 1)))
        out = Vector((at.x - EYE[0], at.y - EYE[1], 0)).normalized()
        side = Vector((-out.y, out.x, 0))
        into = d.cross(side).normalized()
        if into.z > 0 or (abs(into.z) < 1e-3 and into.dot(out) > 0):
            into = -into
        rows.append([at + side * a * wide + into * b for a, b in section])
        core.append(at + into * 0.2)
    return rows, core


TS = [0, 13, 28, 46, 66, 90]  # the panes of the roof; its collision boxes lie on the same facets
PURLINS = (28, 46, 66)
RIB_IN = [(-1.15, 0.0), (-1.15, 1.6), (-0.6, 2.5), (0.6, 2.5), (1.15, 1.6), (1.15, 0.0)]


def purlin(m, t, section, material=STONE, **kw):
    rows, core = [], []
    for k in range(25):
        p, q = roof(k, t - 2), roof(k, t + 2)
        d = (q - p).normalized()
        at = roof(k, t)
        out = Vector((at.x - EYE[0], at.y - EYE[1], 0)).normalized()
        into = d.cross(Vector((-out.y, out.x, 0))).normalized()
        if into.z > 0:
            into = -into
        rows.append([at + d * a + into * b for a, b in section])
        core.append(at + into * 0.2)
    return loft(m, material, rows, core, closed=True, smooth=20, **kw)


def roof_inside(m):
    for k in range(25):
        rows, core = rib_rows(k, TS, RIB_IN)
        loft(m, STONE, rows, core, smooth=25)
        rows, core = rib_rows(k, TS[1:], [(-0.22, 2.6), (0.22, 2.6)])
        loft(m, BRASS, rows, core, smooth=25, ao=False)
        # a slim bar in the middle of every field
        rows, core = rib_rows(k + 0.5, TS, [(-0.3, -0.1), (-0.3, 0.55), (0.3, 0.55), (0.3, -0.1)])
        loft(m, STONE, rows, core, smooth=25, ao=False)
    for t in PURLINS:
        purlin(m, t, [(-0.7, 0.0), (-0.7, 1.1), (0.7, 1.1), (0.7, 0.0)])
        purlin(m, t, [(-0.25, 1.2), (0.25, 1.2)], BRASS, ao=False)
    for t in (13,):
        purlin(m, t, [(-0.22, -0.1), (-0.22, 0.4), (0.22, 0.4), (0.22, -0.1)], ao=False)


def suspension(m):
    """What hangs from the oculus (its ring belongs to the outside)."""
    x, y = EYE
    at = (x, y, 0)
    # the rod with its collars, three thin rods beside it
    m.lathe(BRASS, [(1.15, 138.5), (1.15, 147), (1.9, 147.4), (2.2, 148.2), (1.9, 149.0), (1.25, 149.4), (1.25, 163), (2.0, 163.4), (2.3, 164.2), (2.0, 165), (1.25, 165.4), (1.25, 180)], at, 10, smooth=40, ao=False)
    m.lathe(STONE, [(0, 165.4), (5.6, 165.6), (5.9, 166.3), (5.6, 167.0), (0, 167.4)], at, 16, smooth=30)
    m.lathe(BRASS, [(5.6, 165.4), (6.05, 165.5), (6.05, 165.9), (5.6, 165.9)], at, 16, smooth=30, ao=False)
    for i in range(3):
        a = math.radians(30 + i * 120)
        p = (x + math.cos(a) * 4.3, y + math.sin(a) * 4.3)
        m.cylinder(STONE, (*p, 137.0), (*p, 166.0), 0.5, sides=7, caps=False, ao=False)
        for z in (139.0, 151.5, 164.0):
            m.lathe(BRASS, [(0.5, z - 0.5), (0.75, z - 0.35), (0.75, z + 0.35), (0.5, z + 0.5)], (*p, 0), 7, smooth=40, ao=False)


# --- B, the training wall ------------------------------------------------------------------------------------------------------------------

def pennant(m, at, width, high, yaw=0.0, off=0.5, orbit=True, bar_=True):
    """A teal banner in a golden frame with the orbit, ending in a point (GI-00). at: the middle of its bar on the wall."""
    first = len(m.objects)
    w = width / 2
    dark, light = rgb("#174f56"), rgb("#2b7f85")
    tall = high - w * 1.1
    zs = [0, -tall * 0.33, -tall * 0.66, -tall]
    d = lambda z: -off + 0.35 * math.sin(z / high * 5.0) * (-z / high)
    for material, inset, y in ((BRASS, 0.0, 0.0), ("Paint", width * 0.075, -0.05)):
        verts = [(q * (w - inset), d(z) + y, z - (inset if z == 0 else 0)) for z in zs for q in (-1, 1)] + [(0, d(-high) + y, -high + inset * 1.7)]
        faces = [(i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1) for i in range(3)] + [(6, 8, 7)]
        o = facing(m, material, verts, faces, (0, -1, 0), smooth=60, ao=False)
        if material == "Paint":
            m.tint(o, lambda p: tuple(dark[i] + (light[i] - dark[i]) * max(0, min(1, 1 + p.z / high * 0.9)) for i in range(3)))
    o = facing(m, BRASS, [(q * w, d(z) + 0.12, z) for z in zs for q in (-1, 1)] + [(0, d(-high) + 0.12, -high)], [(i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1) for i in range(3)] + [(6, 8, 7)], (0, 1, 0), ao=False)
    m.box(BRASS, (0, d(-high * 0.4) - 0.1, -high * 0.45), (width * 0.018, 0.06, high * 0.78), skip="b", ao=False)
    if orbit:
        z, r, t = -high * 0.42, width * 0.25, width * 0.03
        y = d(z) - 0.16
        for q, squash, lean in ((r, 1.0, 0), (r * 1.45, 0.3, 14)):
            c, s = math.cos(math.radians(lean)), math.sin(math.radians(lean))
            verts = []
            for i in range(20):
                g = i * math.pi / 10
                for e in (q - t, q):
                    u, v = math.cos(g) * e, math.sin(g) * (q * squash - (q - e))
                    verts.append((u * c - v * s, y - (0.04 if lean else 0), z + u * s + v * c))
            facing(m, BRASS, verts, [(i * 2, i * 2 + 1, (i * 2 + 3) % 40, (i * 2 + 2) % 40) for i in range(20)], (0, -1, 0), ao=False)
    if bar_:
        m.box(BRASS, (0, -off, 0.35), (width + 1.4, 0.9, 0.9), bevel=0.15, ao=False)
        for q in (-1, 1):
            m.ball(BRASS, (q * (w + 1.0), -off, 0.35), 0.75, 7, 5, ao=False)
            m.box(BRASS, (q * w * 0.8, -off / 2, 0.35), (0.5, off + 0.2, 0.5), skip="fb", ao=False)
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))


def great_emblem(m, at, r):
    """The orbit on the training wall (GI-00): a tall broken ring, an orbit across it, the ball in the middle and three moons."""
    x, y, z = at
    first = len(m.objects)
    t = r * 0.034
    sec = [(-t, -t), (t, -t), (t, t), (-t, t)]
    spin = lambda a: Matrix.Rotation(math.radians(a), 4, "Y")
    for arc in ((100, 262), (292, 428)):
        o = m.ring(BRASS, (0, 0, 0), r, sec[1:], (0, -1, 0), 40, arc, smooth=20, ao=False)
        o.data.transform(Matrix.Diagonal((0.74, 1, 1, 1)))
    o = m.ring(BRASS, (0, 0, 0), r * 0.92, sec[1:], (0, -1, 0), 36, smooth=20, ao=False)
    o.data.transform(spin(-32) @ Matrix.Diagonal((1, 1, 0.3, 1)))
    o.data.transform(Matrix.Translation((0, -t * 2.2, 0)))
    m.ball(BRASS, (0, -t, 0), r * 0.2, 14, 9, (1, 0.55, 1), ao=False)
    for a in (100, 262, 292):
        q = math.radians(a)
        m.ball(BRASS, (math.cos(q) * r * 0.74, 0, math.sin(q) * r), r * 0.075, 9, 6, (1, 0.8, 1), ao=False)
    for o in m.objects[first:]:
        o.data.transform(Matrix.Translation(at))


def training_wall(m):
    a = (WALL_S[1] - WALL_S[0]) / 2
    mid = (WALL_S[0] + WALL_S[1]) / 2
    first = len(m.objects)
    f = lambda u, v: Vector((u, 0, v))

    def rows(vs, wide, lo=-a, hi=a):
        out = []
        for j, (v0, v1) in enumerate(zip(vs, vs[1:])):
            us = even(lo, hi, wide)
            if j % 2:
                d = us[1] - us[0]
                us = [lo] + [u - d / 2 for u in us[1:]] + [hi]
            out.append((v0, v1, us))
        return out

    # the track: big smooth stones between two edges of brass
    slabs(m, STONE, f, rows([-14, -4], 10.4) + rows([0, 6.2], 10.4), (0, -1, 0), gap=0.13, joint=0.62, tone=(0.92, 0.99), seed=3)
    slabs(m, STONE, f, rows([8, 17.5, 27, 36.5, 46], 9.5), (0, -1, 0), gap=0.13, joint=0.62, tone=(0.94, 1.0), seed=4)
    n = 14
    us = even(-a, a, 8.1)
    strip = lambda mat, sec, **kw: loft(m, mat, [[Vector((u, y, z)) for y, z in sec] for u in us], [Vector((u, 1.0, sum(q[1] for q in sec) / len(sec))) for u in us], smooth=20, **kw)
    # the mortar behind the stones: the wall is bent, so the courses, whose joints are staggered, leave slits up to a tenth of a stud
    for y, z0, z1 in ((0.3, -14, 6.4), (0.3, 7.8, 46.3), (3.3, 47.8, TOP)):
        m.tint(strip(STONE, [(y, z0), (y, z1)], ao=False), lambda p: (0.62, 0.6, 0.57))
    strip(BRASS, [(0, 6.2), (-0.28, 6.3), (-0.28, 6.75), (-0.05, 6.75)], ao=False)
    strip("LampLit", [(-0.05, 6.75), (-0.05, 7.35)], ao=False)
    strip(BRASS, [(-0.05, 7.35), (-0.28, 7.35), (-0.28, 7.9), (0, 8.0)], ao=False)
    strip(BRASS, [(0, 46.0), (-0.25, 46.05), (-0.25, 46.5), (0, 46.6)], ao=False)
    strip(STONE, [(0, 46.6), (-0.2, 46.9), (-0.9, 47.3), (-0.9, 48.0), (3.0, 48.0)])
    # marks: a line of light that rises along the track, three groups of arrows to the north
    line = [(u, 11.0 + 6.0 * (1 - math.cos(math.pi * min(1, (u + a) / (a * 1.2)))) / 2) for u in even(-a + 1, a - 1, 4)]
    facing(m, "GlowTeal", [(u, -0.24, v) for u, v in line] + [(u, -0.24, v + 0.4) for u, v in line], [(i, i + 1, len(line) + i + 1, len(line) + i) for i in range(len(line) - 1)], (0, -1, 0), ao=False)
    for u in (-32, 0, 32):
        chevrons(m, lambda p, q, u=u: Vector((u + p, -0.32, 27.5 + q)), (0, -1, 0), 3, 10.5, 4.6, 1.9)  # clear of the stones, which are flat while the wall is bent
    # above it: large stones, two broad pilasters that carry the banners, blind arches
    g = lambda u, v: Vector((u, 3.0, v))
    slabs(m, STONE, g, rows([48, 58.4, 68.8, 79.2, 89.6, 100], 12.6), (0, -1, 0), gap=0.14, joint=0.62, tone=(0.92, 0.99), seed=6)
    for q in (-1, 1):
        x = q * 28.4
        rowsz = [48, 50.5, 51.2, 60, 75, 93.0, 94.0, 97.5, 100]
        outs = [0.5, 0.5, 0, 0, 0, 0, 0.35, 0.7, 0.7]
        loft(m, STONE, [[Vector((x - 5.4 - e, 3.0, z)), Vector((x - 5.4 - e, 2.0 - e, z)), Vector((x - 4.6 - e, 1.4 - e, z)), Vector((x + 4.6 + e, 1.4 - e, z)), Vector((x + 5.4 + e, 2.0 - e, z)), Vector((x + 5.4 + e, 3.0, z))] for z, e in zip(rowsz, outs)], [Vector((x, 3.0, z)) for z in rowsz], smooth=12)
    for q in (-1, 1):  # where the wall steps back beside the last piers, and under the ring beam
        x = q * (a - 2.2)
        facing(m, STONE, [(x, 0.8, 48), (x, 3, 48), (x, 3, TOP), (x, 0.8, TOP)], [(0, 1, 2, 3)], (-q, 0, 0))
    strip(STONE, [(3.0, TOP), (0.8, TOP)])
    y = 3.0
    blind = [(0, 0), (0, 0.8), (0.5, 1.1), (1.1, 1.1), (1.5, 0.5), (2.1, 0.5), (2.3, 0)]
    orders(m, 19.4, 68.0, 27.0, (48.0, 58.0), 7, blind, y)
    thin_arch(m, BRASS, 19.4, 68.0, 27.0, (52.0,), 2.6, 0.4, y - 0.06, 7)
    for q in (-1, 1):
        one = len(m.objects)
        orders(m, 6.3, 80.0, 12.5, (50.5, 60.0), 5, blind, y)
        thin_arch(m, BRASS, 6.3, 80.0, 12.5, (52.0,), 2.6, 0.3, y - 0.06, 5)
        for o in m.objects[one:]:
            o.data.transform(Matrix.Translation((q * 44.2, 0, 0)))
    great_emblem(m, (0, 1.5, 72), 17)
    bend(m, first, mid)
    # what hangs there
    for q in (-1, 1):
        s = mid - q * 28.4
        n_ = N(s)
        pennant(m, P(s, 1.4, 93.5), 8.6, 37, math.degrees(math.atan2(n_.y, n_.x)) - 90, 0.7)
    for u in (-49, -34, -12, 12, 34, 49):
        s = mid - u
        n_ = N(s)
        yaw = math.degrees(math.atan2(n_.y, n_.x)) - 90
        trough(m, P(s, 1.35, 48), 5.4, 2.5, 1.9, yaw, seed=int(u + 60), green=True, hang=8.5)
        m.lamp(P(s, -1, 51), 8, 0.25)
    for u in even(-a, a, 7.5):
        m.lamp(P(mid - u, -1.2, 7.0), 9.5, 0.55)


# --- the inner side of the portal ---------------------------------------------------------------------------------------------------------------

def lit_panel(m, at, yaw, wide=2.4, high=6.4):
    """A tall warm lamp in a brass frame, let into a wall."""
    first = len(m.objects)
    m.box(BRASS, (0, -0.2, high / 2), (wide, 0.5, high), bevel=0.14, skip="b", ao=False)
    patch(m, "LampLit", [(-wide * 0.3, -0.5, 0.7), (wide * 0.3, -0.5, 0.7), (wide * 0.3, -0.5, high - 0.7), (-wide * 0.3, -0.5, high - 0.7)], (0, -1, 0))
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))
    x, y = turn(0, -1.6, yaw)
    m.lamp((at[0] + x, at[1] + y, at[2] + high * 0.5), 11, 0.55)


PORTAL = dict(half=15.0, spring=34.0, rise=18.0)
PORTAL_LEGS = (0.0, 3.0, 14.0)
BLOCK_TOP = 60.0


def portal_face(m, y, yaw, w=30.5):
    """The face of the portal block: blocks around the arch, deep mouldings, banners and lamps. Looks along -y before yaw."""
    first = len(m.objects)
    prof = [(0, 0), (0, 0.5), (1.0, 1.4), (1.8, 1.4), (2.4, 0.8), (3.2, 0.8), (3.8, 0)]
    orders(m, profile=prof, legs=PORTAL_LEGS, n=8, y=0, **PORTAL)
    thin_arch(m, BRASS, PORTAL["half"], PORTAL["spring"], PORTAL["rise"], (4.0,), 4.1, 0.45, -0.07, 8)
    spandrel(m, PORTAL["half"], PORTAL["spring"], PORTAL["rise"], PORTAL_LEGS, w * 2, BLOCK_TOP, n=8, u=3.8, y=0, material=BLOCK)
    m.box(STONE, (0, -0.6, PORTAL["spring"] + PORTAL["rise"] + 2.6), (3.2, 1.8, 6.0), bevel=0.3, skip="b")
    for q in (-1, 1):
        m.box(STONE, (q * (w + 18.8) / 2, -0.5, 1.7), (w - 18.8, 1.0, 3.4), bevel=0.25, skip="bd")
        pennant(m, (q * 23.2, 0, 45.0), 6.6, 25, 0, 0.8)
        lit_panel(m, (q * 23.2, 0, 7.5), 0)
    for o in m.objects[first:]:
        o.data.transform(place((0, y, 0), yaw))


def build():
    m = Big("InstituteHall")
    for i in BAYS:
        if i not in WALL:
            open_bay(m, i)
        foot_bay(m, i)
        beam(m, *bay(i))
    for i, s in enumerate(PIERS):
        inside = i in range(17, 20)
        if not inside:
            pier(m, s)
        first = len(m.objects)
        contour(m, BLOCK, [(-2.4, 0.8), (-2.0, 0.2), (2.0, 0.2), (2.4, 0.8)], [(0.5, LOW), (0.5, LOW + 5), (0, LOW + 6), (0, -30), (0, -14 if inside else 0)], smooth=12)
        bend(m, first, s)
    # under the balcony: two arches of the lower storey and the pier between them
    for q in (-1, 1):
        one = len(m.objects)
        half = PIERS[0] / 2 - 4.6
        orders(m, half, n=3, profile=FOOT_OUT, y=MID, material=BLOCK, **FOOT)
        blind_foot(m, half, 3)
        spandrel(m, half, FOOT["spring"], FOOT["rise"], FOOT["legs"][:1], PIERS[0], 0.0, n=3, u=1.5, material=BLOCK)
        bend(m, one, q * PIERS[0] / 2)
    # over the portal: the greatest of the arches, and the ring beam above it
    first = len(m.objects)
    wide = PIERS[0] * 2
    orders(m, GREAT["half"], GREAT["spring"], GREAT["rise"], (BLOCK_TOP, 62.0), 9)
    spandrel(m, GREAT["half"], GREAT["spring"], GREAT["rise"], (BLOCK_TOP,), wide, TOP, 9)
    thin_arch(m, BRASS, GREAT["half"], GREAT["spring"], GREAT["rise"], (62.0,), 2.4, 0.45, MID - FACE - 0.05, 9)
    m.box(STONE, (0, MID, 97.0), (3.0, FACE * 2 + 1.6, 6.0), bevel=0.3)
    w = GREAT["half"] * 2
    for x in (-w / 3, -w / 9, w / 9, w / 3):
        top = GREAT["spring"] + GREAT["rise"] * (0.98 - (abs(x) / GREAT["half"]) ** 1.6 * 0.92) - 1.2
        rod(m, STONE, [(x, MID, BLOCK_TOP), (x, MID, top)], 0.5, 0.6, ao=False)
    bend(m, first, 0)
    for q in (-1, 1):
        beam(m, q * wide / 4, wide / 2)
    portal_face(m, -98.0, 180)
    m.box(STONE, (0, -97.7, BLOCK_TOP), (PIERS[0] * 2 - 4, 1.4, 1.3))
    for q in (-1, 1):  # the flanks of the piers beside the portal
        one = len(m.objects)
        x = q * (wide / 2 - 2.2)
        facing(m, BLOCK, [(x, 0.8, 0), (x, 5, 0), (x, 5, BLOCK_TOP), (x, 0.8, BLOCK_TOP)], [(0, 1, 2, 3)], (-q, 0, 0))
        bend(m, one, 0)
    # mouldings of the ring beam: under it, and where the roof springs
    around(m, STONE, [(0.8, TOP - 0.6), (0.4, TOP - 0.4), (-0.2, TOP + 0.4), (-0.6, TOP + 0.6), (-0.6, TOP + 1.3), (0.8, TOP + 1.7)])
    around(m, BRASS, [(0.3, TOP - 0.85), (-0.02, TOP - 0.8), (-0.02, TOP - 0.45), (0.3, TOP - 0.4)], ao=False)
    around(m, STONE, [(0.8, 114.8), (0.2, 115.2), (-0.8, 116.2), (-0.8, 117.4), (2.2, 118.0), (2.2, 118.6)])
    around(m, BRASS, [(-0.8, 116.4), (-0.98, 116.4), (-0.98, 117.0), (-0.8, 117.0)], ao=False)
    training_wall(m)
    roof_inside(m)
    suspension(m)
    return m
