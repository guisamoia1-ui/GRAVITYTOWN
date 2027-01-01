"""orbital: what the two activities of GT-M03-S06.1 are made of (board GT-S061-V07, ORBITAL RAY and RECOVERY).

The Orbital Ray is an animal of pale skin that one almost looks through, with the orbit of the city grown on its back, and the pieces
of a broken ring going around it. The client moves every piece (RayLook); like the guardian they all look along -y here.
    RayBody                     origin: its middle
    RayWingP, RayWingN          the inner half of a wing, towards +x and -x; origin: where it grows out of the body
    RayTipP, RayTipN            the outer half; origin: the joint
    RayTail                     one piece of the tail, from the origin back to +y, 1.7 long
    RayPlate                    a piece of the broken ring, 44 degrees of a ring of 9 studs; origin: the middle of the ring

OrbitCrown hangs over the refuge of the north: a round ceiling of ivory and glass that is a floor while gravity pulls UP. Its origin is
the one of SkyRefuge. CargoYard is the dock of the floating cargo on the quay of the Bonded Stores, CargoFloat a plate that hangs in the
chasm on an engine of its own, FloatCrate what drifted away.
`blend.sh orbital [models ...] [RaySheet CrownSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *
from lowerloop import up_sign, inlay, lantern

PALE, PEARL, DUSK, DEEP = "#f9f4e9", "#cfe2f0", "#86aeda", "#6a7fc0"
ROOT, JOINT, TIP = 1.5, 4.9, 10.2     # studs from the middle: where a wing begins, its joint, its end


def lead(s):
    """The front edge of the wing at s (0 at the body, 1 at the tip)."""
    return -3.0 - 0.9 * math.sin(math.pi * min(1, s * 1.9)) + 5.6 * s ** 2.1


def rear(s):
    return 2.9 - 2.2 * math.sin(math.pi * 0.5 * min(1, s * 1.15)) ** 0.9 + 2.5 * s ** 2.6


def thick(s):
    return 0.78 * (1 - s) ** 1.3 + 0.05


def section(s, n=9):
    """The line around a wing at s: over the top from front to back, and under it back again."""
    y0, y1, t = lead(s), rear(s), thick(s)
    x, up, down = ROOT + (TIP - ROOT) * s, [], []
    for i in range(n + 1):
        u = i / n
        y = y0 + (y1 - y0) * (1 - math.cos(math.pi * u)) / 2
        h = t * (math.sin(math.pi * u ** 0.62) ** 0.8 if 0 < u < 1 else 0)
        up.append((x, y, h * 0.78))
        down.append((x, y, -h * 0.42))
    return up + down[-2:0:-1]


def skin_tone(p, reach=0.0):
    """Pearl over the back, dusk towards the tips and the rear edge, lighter below."""
    far = min(1, max(0, (abs(p[0] + reach) - 1.0) / 8.6))
    k = far ** 1.3
    base = mix(PALE, PEARL, min(1, k * 2)) if k < 0.5 else mix(PEARL, DUSK, min(1, k * 2 - 1))
    return mix(base, DEEP, 0.34 * max(0, min(1, (p[1] - 1.2) / 3))) if p[2] > -0.02 else mix(base, "#ffffff", 0.35)


def ribbon(m, points, w, lift=0.03, material="GlowOwn"):
    """A streak of light on the skin: points with the side it lies to (up or down)."""
    v, f = [], []
    for i, p in enumerate(points):
        a, b = points[max(0, i - 1)], points[min(len(points) - 1, i + 1)]
        q = (Vector(b) - Vector(a)).normalized()
        side = Vector((-q.y, q.x, 0)).normalized() * w * (0.35 + 0.65 * math.sin(math.pi * (i + 0.4) / len(points)))
        v += [Vector(p) - side + Vector((0, 0, lift)), Vector(p) + side + Vector((0, 0, lift))]
        if i:
            k = i * 2
            f.append((k - 2, k, k + 1, k - 1) if lift < 0 else (k - 2, k - 1, k + 1, k))
    return m.mesh(material, v, f, ao=False, smooth=30)


def on_wing(s, u, top=True):
    """A point of the skin: s out along the wing, u from the front edge to the rear one."""
    y0, y1, t = lead(s), rear(s), thick(s)
    w = math.acos(1 - 2 * u) / math.pi
    h = t * math.sin(math.pi * w ** 0.62) ** 0.8
    return Vector((ROOT + (TIP - ROOT) * s, y0 + (y1 - y0) * u, h * 0.78 if top else -h * 0.42))


def wing(name, side, s0, s1, rows, origin):
    m = Model(name)
    first = len(m.objects)
    cuts = [s0 + (s1 - s0) * i / rows for i in range(rows + 1)]
    lines = [section(s) for s in cuts]
    k, v, f = len(lines[0]), [p for line in lines for p in line], []
    for i in range(rows):
        for j in range(k):
            a, b = i * k + j, i * k + (j + 1) % k
            f.append((a, b, b + k, a + k))
    f.append(tuple(range(k))[::-1])
    f.append(tuple((rows * k + j) for j in range(k)))
    o = m.mesh("Paint", v, f, smooth=55)
    m.tint(o, lambda p: skin_tone(p))
    # two lines of light that run out along the wing, over and under it, and a hem of them at the rear edge
    for u0, u1, w in ((0.24, 0.42, 0.13), (0.55, 0.72, 0.09)):
        for top in (True, False):
            run = [s0 + (s1 - s0) * i / 9 for i in range(10)]
            run = [s for s in run if s < 0.93]
            ribbon(m, [on_wing(s, u0 + (u1 - u0) * s, top) for s in run], w * (1.15 - s0), 0.035 if top else -0.035)
    if s0 > 0.1:  # gold dust towards the tip
        for i in range(7):
            s = 0.5 + 0.06 * i
            p = on_wing(s, 0.5 + 0.1 * math.sin(i * 2.1))
            m.ball(BRASS, p + Vector((0, 0, 0.02)), 0.1 - 0.008 * i, 6, 4, (1, 1, 0.5), ao=False)
    else:  # the shoulder: a band of brass where the wing grows out of the body
        for top in (True, False):
            ribbon(m, [on_wing(0.07, u, top) for u in (0.16, 0.3, 0.45, 0.6, 0.75, 0.86)], 0.14, 0.05 if top else -0.05, BRASS)
    turn = Matrix.Diagonal((side, 1, 1, 1))
    for o in m.objects[first:]:
        o.data.transform(Matrix.Translation((-origin, 0, 0)))
        o.data.transform(turn)
        if side < 0:
            o.data.flip_normals()
    m.save(ao=0.18, reach=2, ground=None, preview=[((5 * side, -9, 7), (2.5 * side, 0, 0), 36)])


def body():
    m = Model("RayBody")
    rows = []
    n = 16
    for i in range(n + 1):
        q = i / n
        y = -5.0 + 9.4 * q
        w = 2.5 * (math.sin(math.pi * min(1, (q + 0.02) * 1.02)) ** 0.62 if 0 < q < 1 else 0) + 0.12
        h = 1.15 * (math.sin(math.pi * q ** 0.8) ** 0.8 if 0 < q < 1 else 0) + 0.08
        rows.append([(math.cos(a) * w, y, (math.sin(a) * h if math.sin(a) > 0 else math.sin(a) * h * 0.62)) for a in (TAU * j / 18 for j in range(18))])
    o = skin(m, rows, lambda i, j: PALE, closed=True, smooth=60)[0]
    m.tint(o, lambda p: mix(PALE, "#ffffff", 0.3) if p.z < 0 else mix(PALE, PEARL, min(1, max(0, 0.2 + p.y / 5))))
    for s in (-1, 1):  # the two horns of its head, which lead the wind under it
        pts = [(s * 1.25, -4.1, 0.05), (s * 1.5, -5.1, 0.0), (s * 1.45, -5.95, -0.15), (s * 1.1, -6.6, -0.35)]
        pts, out = [(s * 1.05, -3.3, 0.1)] + pts, []
        for i in range(13):  # one skin from the head to the point
            u = i / 12 * (len(pts) - 1)
            k = min(int(u), len(pts) - 2)
            a, b, c, d = (Vector(pts[max(0, min(len(pts) - 1, k + e))]) for e in (-1, 0, 1, 2))
            t = u - k
            p = ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) / 2
            r = 0.52 * (1 - i / 12) ** 0.75 + 0.03
            out.append([(p.x + math.cos(g) * r * 0.8, p.y, p.z + math.sin(g) * r) for g in (TAU * j / 9 for j in range(9))])
        o = skin(m, out, lambda i, j: PALE, closed=True, smooth=70, flip=True)[0]
        m.tint(o, lambda p: mix(PALE, DUSK, min(1, max(0, (-p.y - 4.2) / 2.2))))
        # an eye on the side of the head, in a rim of brass
        m.ball(BRASS, (s * 1.62, -3.75, 0.36), 0.36, 10, 7, (0.7, 1, 1), ao=False)
        m.ball("GlowOwn", (s * 1.8, -3.82, 0.38), 0.24, 9, 6, (0.7, 1, 1), ao=False)
    # the orbit on its back, and on its belly a ring of light around the heart one has to hit
    def back(y):
        q = (y + 5.0) / 9.4
        return 1.15 * math.sin(math.pi * q ** 0.8) ** 0.8 + 0.1
    flat = Matrix.Translation((0, -0.5, back(-0.5) + 0.05)) @ Matrix.Rotation(-math.pi / 2, 4, "X")
    sign(m, (0, 0, 0), 1.35, thick=0.1, n=24, matrix=flat)
    for i in range(7):  # studs of brass down the spine
        y = 1.5 + i * 0.44
        m.ball(BRASS, (0, y, back(y) - 0.03), 0.17 - 0.014 * i, 7, 5, (1, 1, 0.7), ao=False)
    under = Matrix.Translation((0, -0.6, -0.74)) @ Matrix.Rotation(math.pi, 4, "X")
    band(m, 1.25, [("GlowOwn", [(0.16, 0.02), (-0.16, 0.06)])], circle(26), matrix=under, ao=False)
    band(m, 1.62, [(BRASS, [(0.1, -0.05), (0.1, 0.1), (-0.1, 0.1), (-0.1, -0.05)])], circle(26), matrix=under, ao=False)
    o = m.lathe("GlowOwn", [(0.72, 0.0), (0.6, 0.22), (0.3, 0.34), (0, 0.38)], (0, 0, 0), 16, smooth=70, ao=False)
    o.data.transform(under)
    for s in (-1, 1):
        for i in range(4):  # gills, a breath of light each
            y = -2.6 + i * 0.42
            m.mesh("GlowOwn", [(s * 0.95, y, -0.68), (s * 1.6, y + 0.14, -0.56), (s * 1.6, y + 0.26, -0.56), (s * 0.95, y + 0.14, -0.68)], [(0, 1, 2, 3)[::1 if s < 0 else -1]], ao=False)
    m.save(ao=0.2, reach=2, ground=None, preview=[((7, -11, 7), (0, -0.5, 0), 36), ((5, -9, -7), (0, -0.5, 0), 36)])


def tail():
    m = Model("RayTail")
    o = m.cylinder("Paint", (0, -0.1, 0), (0, 1.8, 0), 0.3, 0.24, 8, caps=True, smooth=60)
    m.tint(o, lambda p: mix(PALE, DUSK, min(1, max(0, p.y / 2))))
    for y, r in ((0.15, 0.34), (1.6, 0.3)):
        m.lathe(BRASS, [(r, -0.09), (r + 0.06, 0), (r, 0.09)], (0, y, 0), 10, axis=(0, 1, 0), smooth=40, ao=False)
    for s in (-1, 1):
        ribbon(m, [(s * 0.02, 0.35, 0.3 * s), (s * 0.02, 0.9, 0.28 * s), (s * 0.02, 1.45, 0.26 * s)], 0.07, 0.01 * s)
    m.save(ao=0.15, reach=1, ground=None, preview=[((3, -3, 2), (0, 0.8, 0), 34)])


def plate():
    m = Model("RayPlate")
    r, half = 9.0, 22
    arc = [-half + 2 * half * i / 9 for i in range(10)]
    w, h = 0.78, 0.3
    band(m, r, [(IVORY, [(h, -w + 0.3), (h + 0.12, 0), (h, w - 0.3)]), (BRASS, [(h, w - 0.3), (h * 0.8, w), (-h * 0.8, w), (-h, w - 0.3)]), (IVORY, [(-h, w - 0.3), (-h, -w + 0.3)]), (BRASS, [(-h, -w + 0.3), (-h * 0.8, -w), (h * 0.8, -w), (h, -w + 0.3)])], arc, smooth=40)
    band(m, r, [("GlowOwn", [(h + 0.1, -0.2), (h + 0.17, 0), (h + 0.1, 0.2)])], arc[1:-1], ao=False)
    for a, s in ((-half, -1), (half, 1)):  # where it broke: dark stone with a jag
        d, t = polar(1, a), polar(1, a + 90 * s)
        v = [d * (r + u) + Vector((0, 0, z)) for u, z in ((h, -w + 0.3), (h + 0.12, 0), (h, w - 0.3), (h * 0.8, w), (-h * 0.8, w), (-h, w - 0.3), (-h, -w + 0.3), (-h * 0.8, -w), (h * 0.8, -w))]
        v.append(d * r + t * 0.55 + Vector((0, 0, 0.18 * s)))  # a splinter stands out of the break
        m.mesh("Paint", v, [((i + 1) % 9, i, 9)[::-1 if s > 0 else 1] for i in range(9)], colour="#a08a63", ao=False)
    for a in (-12, 0, 12):
        p = polar(r + h + 0.06, a)
        m.ball(BRASS, p, 0.16, 7, 5, ao=False)
    m.save(ao=0.25, reach=2, ground=None, preview=[((16, -7, 5), (8.6, 0, 0), 34)])


def ray_sheet():
    def parts(flap, plates=True):
        out = [("RayBody", Matrix())]
        for s, a, b in ((1, "RayWingP", "RayTipP"), (-1, "RayWingN", "RayTipN")):
            q = Matrix.Translation((s * ROOT, 0, 0)) @ Matrix.Rotation(-s * math.radians(flap), 4, "Y")
            out += [(a, q), (b, q @ Matrix.Translation((s * (JOINT - ROOT), 0, 0)) @ Matrix.Rotation(-s * math.radians(flap * 0.8), 4, "Y"))]
        at, size = Matrix.Translation((0, 4.1, 0.05)), 1.0
        for i in range(7):
            out.append(("RayTail", at @ Matrix.Scale(size, 4)))
            at = at @ Matrix.Translation((0, 1.65 * size, 0)) @ Matrix.Rotation(math.radians(5), 4, "X")
            size *= 0.86
        if plates:
            for i in range(6):
                lean = 24 if i % 2 else -30
                out.append(("RayPlate", Matrix.Rotation(math.radians(lean), 4, "Y" if i % 2 else "X") @ Matrix.Rotation(math.radians(i * 60 + 10 * (i % 3)), 4, "Z") @ Matrix.Scale(1.28, 4)))
        return out
    show("RayTop", parts(16), [((15, -24, 15), (0, 1, 0), 40)])
    show("RayUnder", parts(-12), [((-12, -20, -13), (0, 1, 0), 40)])


# --- the arena -----------------------------------------------------------------------------------------------------------------------------

CEIL, RIM = 52.0, 24.6      # the underside over the floor of the refuge, and how far it goes


def crown():
    m, t = Model("OrbitCrown"), circle(48)
    low, top = CEIL, CEIL + 1.5
    # the floor of who falls up: paving around the edge and in the middle, glass between, spokes that carry it
    for r0, r1 in ((18.6, RIM), (0.0, 7.4)):
        band(m, 0, [("MarblePaving", [(r0, low), (r1, low)])], t if r1 > 10 else circle(28), ao=False)
        band(m, 0, [(IVORY, [(r1, top), (r0, top)])], t if r1 > 10 else circle(28), ao=False)
    band(m, 0, [("Glass", [(7.4, low + 0.5), (18.6, low + 0.5)])], circle(32), ao=False)
    band(m, 0, [("Glass", [(18.6, low + 0.7), (7.4, low + 0.7)])], circle(32), ao=False)
    for r, w in ((7.4, 0.6), (13.0, 0.35), (18.6, 0.6)):
        band(m, 0, [(BRASS, [(r - w, low + 0.02), (r + w, low + 0.02)]), (BRASS, [(r + w, top), (r - w, top)])], circle(36), ao=False)
    for r0, r1 in ((23.3, 23.0), (20.6, 20.4)):
        band(m, 0, [("Paint", [(r1, low - 0.05), (r0, low - 0.05)])], t, ao=False)[0]["gt_hex"] = "#c4964c"
    band(m, 0, [("GlowTeal", [(21.9, low - 0.06), (22.3, low - 0.06)])], t, ao=False)
    for i in range(8):
        a = 45 * i + 22.5
        f = Matrix.Rotation(math.radians(a), 4, "Z")
        cube(m, IVORY, f @ Matrix.Translation((13.0, 0, (low + top) / 2)), (11.4, 1.5, 1.5))
        cube(m, BRASS, f @ Matrix.Translation((13.0, 0, low - 0.02)), (11.4, 0.34, 0.1), skip="t", ao=False)
    inlay(m, (0, 0, low), 6.4, True)
    solid_drum(m, RIM, low, low + 1.7, boxes=6)
    # its edge, outwards: a cornice; down from it the rail that keeps one on it
    band(m, RIM, [(TRIM, [(0, low), (0.5, low + 0.2), (0.7, low + 0.9)]), (BRASS, [(0.7, low + 0.9), (1.0, low + 1.0), (1.0, low + 1.4), (0.7, low + 1.5)]), (TRIM, [(0.7, low + 1.5), (0.2, low + 2.1), (-0.8, low + 2.1), (-1.0, top)])], t)
    first = len(m.objects)
    rail(m, [polar(RIM - 0.8, 360 * i / 16, 0) for i in range(16)], True, 3.3, 12, lamps=True)
    grouped(m, Matrix.Translation((0, 0, low)) @ Matrix.Rotation(math.pi, 4, "X"), first)
    solid_wall(m, RIM - 0.8, 0.9, low - 3.6, low, n=16)
    for i in range(8):
        p = polar(20.4, 45 * i, low)
        lantern(m, tuple(p), True)
    # four ribs take it to the terrace below: out around the orbits, and in again
    side = lambda z: 27.2 + 6.4 * math.sin(math.pi * min(1, max(0, (z + 2) / 56))) ** 0.8
    for a in (45, 135, 225, 315):
        pts = [(side(z), z) for z in (-2.2, 1, 4, 7.5, 11, 15, 19, 23.5, 28, 32.5, 37, 41, 45, 48)] + [(RIM + 1.4, 50.6), (RIM + 0.2, low + 0.9)]
        q = Matrix.Rotation(math.radians(a), 4, "Z")
        first = len(m.objects)
        m.sweep(IVORY, [(x, 0, z) for x, z in pts], [(-0.9, -0.8), (0.9, -0.8), (0.9, 0.8), (-0.9, 0.8)], up=(0, 1, 0), smooth=30)
        for w in (-0.95, 0.95):
            m.sweep(BRASS, [(x, w, z) for x, z in pts], [(-0.14, -0.14), (0.14, -0.14), (0.14, 0.14), (-0.14, 0.14)], up=(0, 1, 0), caps=False, ao=False)
        for z in (4, 28, 45):  # bands of brass, and a lamp on the inside
            cube(m, BRASS, Matrix.Translation((side(z), 0, z)), (2.1, 2.1, 0.5), ao=False)
        m.lathe("LampLit", [(0.42, 0), (0.42, 1.3), (0, 1.6)], (side(7) - 1.2, 0, 7), 8, smooth=30, ao=False)
        m.box(TRIM, (27.0, 0, -1.6), (4.0, 4.6, 2.2), bevel=0.25)
        for z0, z1 in ((-2, 11), (11, 28), (28, 45), (45, 52)):
            x0, x1 = side(z0), side(z1) if z1 < 50 else RIM + 0.5
            m.solid_frame(q @ Matrix.Translation(((x0 + x1) / 2, 0, (z0 + z1) / 2)) @ Matrix.Rotation(math.atan2(x1 - x0, z1 - z0), 4, "Y"), (2.0, 2.0, math.hypot(x1 - x0, z1 - z0) + 1))
        grouped(m, q, first)
    # over it blades of ivory, like the castle's, lean in to a small orbit: from far away it is a crown
    for i in range(8):
        q = Matrix.Rotation(math.radians(45 * i), 4, "Z")
        v, f, n = [], [], 7
        for k in range(n + 1):
            u = k / n
            x, z = 23.6 - 8.5 * u ** 1.6, low + 1.9 + 13.5 * u
            w, d = 1.5 * math.sin(math.pi * (0.18 + 0.82 * u)) + 0.06, 0.28 * (1 - u) + 0.05
            v += [(x + d, -w, z), (x + d * 2.2, 0, z), (x + d, w, z), (x - d, 0, z)]
            if k:
                b = k * 4
                f += [(b - 4 + e, b - 4 + (e + 1) % 4, b + (e + 1) % 4, b + e) for e in range(4)]
        o = m.mesh(IVORY, v, f, smooth=45)
        o.data.transform(q)
        o = m.mesh(BRASS, [(23.6 - 8.5 * (k / n) ** 1.6 + 0.62 * (1 - k / n) + 0.16, s * 0.16, low + 1.9 + 13.5 * k / n) for k in range(n + 1) for s in (-1, 1)], [(k * 2, k * 2 + 1, k * 2 + 3, k * 2 + 2) for k in range(n)], ao=False)
        o.data.transform(q)
    orbit(m, (0, 0, low + 15.6), 15.2, 0.9, 0.8, 0, 0, 40)
    # --- on the terrace: a ring of light and arrows that point out of its middle. From inside it one rises (V07 RECOVERY)
    for r0, r1, mat in ((14.3, 14.0, "GlowTeal"), (10.1, 9.9, "Paint")):
        o = band(m, 0, [(mat, [(r0, 0.07), (r1, 0.07)])], t, ao=False)[0]
        if mat == "Paint":
            o["gt_hex"] = "#c4964c"
    for i in range(16):
        a = 22.5 * i
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        pts = [(11.0, -1.5), (13.4, 0), (11.0, 1.5), (11.0, 0.72), (12.2, 0), (11.0, -0.72)]
        m.mesh("Paint", [(c * x - s * y, s * x + c * y, 0.075) for x, y in pts], [(0, 1, 4, 5), (1, 2, 3, 4)], colour="#f4fffb", ao=False)
    for a in (0, 180, 33, -33, 147, 213):  # the sign of the way up, over the edge of both roofs
        p = polar(14.35, a, 13.9)
        up_sign(m, tuple(p), a + 90 + 180, 1.15)
    m.fold()
    m.save(ao=0.42, reach=10, ground=None, preview=[((-70, -74, 30), (0, 0, 28), 48), ((6, -22, 6), (0, 4, 46), 62)])

    def simple(f):
        f.lathe(IVORY, [(0, low), (RIM, low), (RIM + 0.9, top), (RIM - 0.6, low + 2), (0, top)], (0, 0, 0), 20, smooth=30)
        for a in (45, 135, 225, 315):
            pts = [(side(z), z) for z in (-2.2, 11, 28, 45)] + [(RIM, low + 0.9)]
            d = polar(1, a)
            for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
                f.cylinder(IVORY, d * x0 + Vector((0, 0, z0)), d * x1 + Vector((0, 0, z1)), 1.0, sides=4, caps=False)
        for i in range(8):
            d, e = polar(1, 45 * i), polar(1, 45 * i + 90)
            f.mesh(IVORY, [d * 23.6 - e * 1.4 + Vector((0, 0, low + 2)), d * 23.6 + e * 1.4 + Vector((0, 0, low + 2)), d * 21 + e * 1.6 + Vector((0, 0, low + 8)), d * 15.1 + Vector((0, 0, low + 15.5)), d * 21 - e * 1.6 + Vector((0, 0, low + 8))], [(0, 1, 2, 3, 4), (4, 3, 2, 1, 0)])
        band(f, 15.2, [(IVORY, [(0.45, -0.4), (0.45, 0.4), (-0.45, 0.4), (-0.45, -0.4), (0.45, -0.4)])], circle(20), matrix=Matrix.Translation((0, 0, low + 15.6)))
    far("OrbitCrown", simple, ground=None)


def crown_sheet():
    show("CrownWhole", [("SkyRefuge", Matrix()), ("OrbitCrown", Matrix())], [((-120, -128, 52), (0, 0, 22), 46)])
    show("CrownUp", [("SkyRefuge", Matrix()), ("OrbitCrown", Matrix())], [((3, -10.5, 5), (0, 2, 40), 70)], people=[(4, -6, 0)])


# --- the floating cargo --------------------------------------------------------------------------------------------------------------------

def crate_body(m, at=(0, 0, 0), size=2.6):
    """A crate of the quay with an engine for a heart: that is why it floats when nobody holds it."""
    x, y, z = at
    h = size / 2
    m.box("WoodLight", (x, y, z), (size * 0.92, size * 0.92, size * 0.92))
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.box(BRASS, (x + sx * (h - 0.14), y + sy * (h - 0.14), z), (0.3, 0.3, size), ao=False)
        for sz in (-1, 1):
            m.box(BRASS, (x + sx * (h - 0.14), y, z + sz * (h - 0.14)), (0.3, size - 0.3, 0.3), ao=False)
            m.box(BRASS, (x, y + sx * (h - 0.14), z + sz * (h - 0.14)), (size - 0.3, 0.3, 0.3), ao=False)
    for yaw in (0, 90, 180, 270):
        q = Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Translation((0, -h * 0.94, 0)) @ Matrix.Rotation(math.pi / 2, 4, "X")
        first = len(m.objects)
        m.lathe(BRASS, [(0.78, -0.05), (0.78, 0.16), (0.56, 0.16), (0.56, 0.04)], (0, 0, 0), 16, smooth=30, ao=False)
        m.lathe("GlowTeal", [(0.56, 0.06), (0, 0.1)], (0, 0, 0), 14, ao=False)
        grouped(m, q, first)


def crate_model():
    m = Model("FloatCrate")
    crate_body(m)
    first = len(m.objects)
    band(m, 2.15, [(BRASS, [(0.1, -0.14), (0.1, 0.14), (-0.1, 0.14), (-0.1, -0.14), (0.1, -0.14)])], circle(28), ao=False)
    band(m, 2.15, [("GlowTeal", [(0.115, -0.05), (0.115, 0.05)])], circle(28), ao=False)
    grouped(m, tilt((0, 0, 0), 22, 35), first)
    m.save(ao=0.35, reach=2, ground=None, preview=[((4, -7, 3.5), (0, 0, 0), 34)])


def float_plate():
    """Ten studs across; the crate lies on it. An engine pulls it up, a long keel holds it upright."""
    m, r = Model("CargoFloat"), 5.6
    t = circle(28)
    band(m, 0, [("MarblePaving", [(r, 0), (0, 0)])], t, ao=False)
    band(m, 0, [("Paint", [(4.7, 0.05), (4.4, 0.05)])], t, ao=False)[0]["gt_hex"] = "#c4964c"
    band(m, r, [(STONE, [(-1.4, -2.0), (0.0, -1.5)]), (BRASS, [(0.0, -1.5), (0.3, -1.35), (0.3, -0.95), (0.0, -0.8)]), (TRIM, [(0.0, -0.8), (0.35, -0.4), (0.35, 0), (0, 0)])], t)
    for i in range(4):  # low cleats, no rail: one comes by the hook and leaves with a leap
        p = polar(r - 0.55, 45 + 90 * i)
        m.lathe(BRASS, [(0.34, 0), (0.26, 0.7), (0.42, 0.9), (0, 1.1)], (p.x, p.y, 0), 8, smooth=40, ao=False)
    m.lathe(STONE, [(1.5, -6.2), (2.2, -5.2), (4.2, -2.0)], (0, 0, 0), 16, smooth=50)
    m.lathe(BRASS, [(1.9, -7.4), (2.5, -7.0), (2.5, -6.4), (1.5, -6.1)], (0, 0, 0), 16, smooth=30, ao=False)
    m.lathe("GlowTeal", [(0, -8.1), (1.3, -7.8), (1.9, -7.4)], (0, 0, 0), 16, smooth=50, ao=False)
    for a, lean in ((20, 26), (200, 26)):
        orbit(m, (0, 0, -6.6), 4.6, 0.5, 0.4, lean, a, 28)
    rod(m, (0, 0, -7.8), (0, 0, -19.0), 0.2, 6)
    m.lathe(BRASS, [(0, -22.6), (0.9, -21.2), (1.15, -20.0), (0.7, -18.9), (0, -18.6)], (0, 0, 0), 12, smooth=50, ao=False)
    solid_drum(m, r, -2.0, 0, boxes=4)
    solid(m, (0, 0, -4.6), (4.2, 4.2, 5.2))
    m.save(ao=0.45, reach=5, ground=None, preview=[((13, -22, 9), (0, 0, -6), 40)])

    def simple(f):
        f.lathe(STONE, [(1.5, -6.2), (4.2, -2.0), (r, -1.5), (r + 0.3, 0), (0, 0)], (0, 0, 0), 12, smooth=40)
        f.ball("GlowTeal", (0, 0, -7.2), 1.6, 6, 4, ao=False)
        f.cylinder(BRASS, (0, 0, -7.8), (0, 0, -21), 0.4, sides=4, caps=False)
    far("CargoFloat", simple, ground=None)


def yard():
    """The dock on the quay, 12 studs around, its board towards -y. Three sockets wait for three crates; over it, on two curved arms, a
    round ceiling where one of them has come to lie while gravity pulled UP."""
    m, r, c = Model("CargoYard"), 12.0, 20.0
    t = circle(40)
    band(m, 0, [("MarblePaving", [(r, 0), (0, 0)])], t, ao=False)
    band(m, r, [(STONE, [(0.9, -3.5), (0.9, -0.55)]), (TRIM, [(0.9, -0.55), (1.15, -0.35), (1.15, -0.05), (0, 0)])], t)
    for r0, r1, mat in ((11.2, 10.9, "Paint"), (7.5, 7.1, "GlowTeal"), (6.7, 6.5, "Paint")):
        o = band(m, 0, [(mat, [(r0, 0.06), (r1, 0.06)])], t, ao=False)[0]
        if mat == "Paint":
            o["gt_hex"] = "#c4964c"
    for i in range(12):
        a = 30 * i + 15
        k, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        pts = [(8.3, -1.1), (10.1, 0), (8.3, 1.1), (8.3, 0.5), (9.2, 0), (8.3, -0.5)]
        m.mesh("Paint", [(k * x - s * y, s * x + k * y, 0.065) for x, y in pts], [(0, 1, 4, 5), (1, 2, 3, 4)], colour="#f4fffb", ao=False)
    for a in (90, 210, 330):  # the sockets
        p = polar(4.0, a)
        m.lathe(BRASS, [(1.9, 0), (1.9, 0.3), (1.55, 0.42), (1.45, 0.12)], (p.x, p.y, 0), 18, smooth=30, ao=False)
        m.lathe("GlowTeal", [(1.45, 0.14), (0, 0.14)], (p.x, p.y, 0), 16, ao=False)
    solid_drum(m, r, -3.5, 0, boxes=5)
    # the arms, left and right, and the ceiling they carry
    for s in (-1, 1):
        pts = [(13.0, -1.5), (13.6, 4), (13.4, 10), (11.8, 16), (9.4, c + 0.9)]
        m.sweep(IVORY, [(s * x, 0, z) for x, z in pts], [(-1.0, -0.8), (1.0, -0.8), (1.0, 0.8), (-1.0, 0.8)], up=(0, 1, 0), smooth=35)
        for w in (-1.05, 1.05):
            m.sweep(BRASS, [(s * x, w, z) for x, z in pts], [(-0.13, -0.13), (0.13, -0.13), (0.13, 0.13), (-0.13, 0.13)], up=(0, 1, 0), caps=False, ao=False)
        m.box(STONE, (s * 13.1, 0, -0.6), (3.6, 4.2, 4.6), bevel=0.2)
        m.lathe("LampLit", [(0.42, 0), (0.42, 1.2), (0, 1.5)], (s * 12.1, 0, 5.4), 8, smooth=30, ao=False)
        for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
            m.solid_frame(Matrix.Translation((s * (x0 + x1) / 2, 0, (z0 + z1) / 2)) @ Matrix.Rotation(s * math.atan2(x1 - x0, z1 - z0), 4, "Y"), (2.0, 2.2, math.hypot(x1 - x0, z1 - z0) + 0.6))
        up_sign(m, (s * 12.45, 0, 8.6), 90 * s, 0.9)
    band(m, 0, [("MarblePaving", [(0, c), (9.6, c)])], circle(32), ao=False)
    band(m, 9.6, [(TRIM, [(0, c), (0.4, c + 0.3), (0.4, c + 0.8)]), (BRASS, [(0.4, c + 0.8), (0.65, c + 0.9), (0.65, c + 1.2), (0.4, c + 1.3)]), (TRIM, [(0.4, c + 1.3), (-0.6, c + 1.8)]), ("RoofTeal", [(-0.6, c + 1.8), (-6.2, c + 3.0), (-9.6, c + 3.2)])], circle(32))
    inlay(m, (0, 0, c), 6.0, True)
    band(m, 0, [("GlowTeal", [(8.3, c - 0.06), (8.6, c - 0.06)])], circle(32), ao=False)
    first = len(m.objects)
    rail(m, [polar(9.1, 360 * i / 10, 0) for i in range(10)], True, 2.6, 12, lamps=False)
    grouped(m, Matrix.Translation((0, 0, c)) @ Matrix.Rotation(math.pi, 4, "X"), first)
    solid_wall(m, 9.1, 0.8, c - 2.9, c, n=10)
    solid_drum(m, 9.6, c, c + 2.0, boxes=4)
    sign(m, (0, 0, c + 5.6), 1.7, n=18)
    rod(m, (0, 0, c + 3.1), (0, 0, c + 4.0), 0.22, 6)
    # the board with what there is to do: its words are laid on it by the game
    for s in (-1, 1):
        m.box(TRIM, (s * 3.4, -12.6, 2.4), (0.6, 0.6, 5.8))
        m.ball(BRASS, (s * 3.4, -12.6, 5.6), 0.42, 8, 6, ao=False)
    m.box(IVORY, (0, -12.6, 3.3), (7.0, 0.4, 3.2), bevel=0.06)
    m.box("Paint", (0, -12.82, 3.3), (6.5, 0.06, 2.7), colour="#173f4d", ao=False)
    solid(m, (0, -12.6, 2.4), (7.4, 0.8, 5.0))
    m.save(ao=0.5, reach=7, ground=0.0, preview=[((-24, -34, 15), (0, 0, 9), 42)])

    def simple(f):
        f.lathe(STONE, [(r + 0.9, -3.5), (r + 1, 0), (0, 0)], (0, 0, 0), 14, smooth=20)
        for s in (-1, 1):
            f.sweep(IVORY, [(s * x, 0, z) for x, z in ((13.0, -1.5), (13.6, 5), (11.8, 16), (9.4, c + 0.9))], [(-1.0, -0.8), (1.0, -0.8), (1.0, 0.8), (-1.0, 0.8)], up=(0, 1, 0), smooth=35)
        f.lathe("RoofTeal", [(10, c + 1.3), (3.4, c + 3.0), (0, c + 3.2)], (0, 0, 0), 14, smooth=30)
        f.lathe(IVORY, [(0, c), (9.8, c), (10, c + 1.3)], (0, 0, 0), 14, smooth=30)
    far("CargoYard", simple)


def yard_sheet():
    show("YardWhole", [("CargoYard", Matrix()), ("FloatCrate", Matrix.Translation((4 * math.cos(math.radians(210)), 4 * math.sin(math.radians(210)), 1.7))), ("FloatCrate", Matrix.Translation((2, 2, 18.2))), ("CargoFloat", Matrix.Translation((-30, 10, 9))), ("FloatCrate", Matrix.Translation((-30, 10, 11)))], [((-34, -64, 22), (-8, 0, 10), 46)], people=[(3, -7, 0)])


if __name__ == "__main__":
    main({
        "RayBody": body,
        "RayWingP": lambda: wing("RayWingP", 1, 0.0, (JOINT - ROOT) / (TIP - ROOT), 5, ROOT),
        "RayWingN": lambda: wing("RayWingN", -1, 0.0, (JOINT - ROOT) / (TIP - ROOT), 5, ROOT),
        "RayTipP": lambda: wing("RayTipP", 1, (JOINT - ROOT) / (TIP - ROOT) - 0.03, 1.0, 7, JOINT),
        "RayTipN": lambda: wing("RayTipN", -1, (JOINT - ROOT) / (TIP - ROOT) - 0.03, 1.0, 7, JOINT),
        "RayTail": tail, "RayPlate": plate, "OrbitCrown": crown,
        "FloatCrate": crate_model, "CargoFloat": float_plate, "CargoYard": yard,
    }, {"RaySheet": ray_sheet, "CrownSheet": crown_sheet, "YardSheet": yard_sheet})
