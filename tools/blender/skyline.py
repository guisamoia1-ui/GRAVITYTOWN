"""skyline: the SkyLines (boards GT-R03-TR-01 01 to 05): the dock with its tower, the fork and the post that carry the cable, the trolley with
its handle, and the ring that a hook takes. `blend.sh skyline [SkyDock ...] [SkySheet]`.
The places of the cable are the same numbers as in tools/art/SkyPlan.cs: a dock has it 14.6 up and 1 ahead of its middle, a post 8 ahead."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

NAVY, NAVY_DARK = "#22406a", "#14294a"
CABLE, FORK_HIGH, POST_HIGH, REACH = 14.6, 36.0, 46.0, 8.0
DARK = "#4a382a"


def wheel(m, at, r, w=0.5, spokes=6, axis="Z", segments=20):
    """A bullwheel of bronze with a groove for the cable."""
    first = len(m.objects)
    band(m, r, [(BRASS, [(0.34, -w / 2), (0.34, -w * 0.28), (0.08, 0), (0.34, w * 0.28), (0.34, w / 2), (-0.3, w / 2), (-0.3, -w / 2), (0.34, -w / 2)])], circle(segments), ao=False)
    for i in range(spokes):
        cube(m, BRASS, Matrix.Rotation(TAU * i / spokes, 4, "Z") @ Matrix.Translation((r * 0.5, 0, 0)), (r - 0.2, 0.3, 0.24), skip="lr", ao=False)
    m.lathe("EnamelTeal", [(0.62, -w * 0.5), (0.7, 0), (0.62, w * 0.5), (0, w * 0.7)], (0, 0, 0), 10, smooth=50, ao=False)
    grouped(m, Matrix.Translation(at) @ (Matrix.Identity(4) if axis == "Z" else Matrix.Rotation(math.radians(90), 4, axis)), first)


def navy(m, at, width, high, yaw=0, off=0.4):
    """The banner of the lines: navy, with the sign of the city in gold."""
    first = len(m.objects)
    pennant(m, at, width, high, yaw, off=off, both=True)
    for o in m.objects[first:]:
        if o["gt_mat"] == "Paint" and len(o.data.polygons) < 8:  # the cloth, not its crest
            z1 = max(v.co.z for v in o.data.vertices)
            m.tint(o, lambda p: mix(NAVY_DARK, NAVY, min(1, max(0, 1 + (p.z - z1) / high * 0.8))))


def finial(m, z, r):
    """The orbit on top of everything."""
    m.lathe(BRASS, [(r * 0.34, z), (r * 0.2, z + r * 0.5), (r * 0.5, z + r * 0.8), (r * 0.16, z + r * 1.1), (r * 0.12, z + r * 1.6)], (0, 0, 0), 8, smooth=50, ao=False)
    c = (0, 0, z + r * 2.5)
    m.ball(BRASS, c, r * 0.42, 10, 7, ao=False)
    for lean, to, k in ((18, 30, 1.0), (72, 120, 0.86)):
        band(m, r * k, [(BRASS, [(0.13, -0.16), (0.13, 0.16), (-0.13, 0.16), (-0.13, -0.16), (0.13, -0.16)])], circle(18), matrix=tilt(c, lean, to), ao=False)
    m.ball("EnamelTeal", (r * 0.82, r * 0.5, z + r * 2.72), r * 0.17, 7, 5, ao=False)
    m.lathe(BRASS, [(r * 0.12, z + r * 2.9), (0, z + r * 4.3)], (0, 0, 0), 6, ao=False)


def dock():
    m = Model("SkyDock")
    w, d, top, px, py = 7.6, 7.6, 6.0, 5.3, 5.2
    # the terrace: a block of ashlar with a moulding, blind arches with lamps, and the flight behind it
    for at, size, skip in (((0, -d + 0.5, top / 2), (2 * w, 1.0, top), "bd"), ((-w + 0.5, 0, top / 2), (1.0, 2 * d, top), "rd"), ((w - 0.5, 0, top / 2), (1.0, 2 * d, top), "ld"), ((0, d - 0.5, top / 2), (2 * w, 1.0, top), "fd")):
        m.box(ASHLAR, at, size, skip=skip)
    m.box("MarblePaving", (0, 0, top - 0.1), (2 * w - 0.2, 2 * d - 0.2, 0.2), skip="dlrfb")
    edge = [(-w, -d, top - 1.0), (w, -d, top - 1.0), (w, d, top - 1.0), (-w, d, top - 1.0)]
    crownline(m, edge, 1.0)
    foot(m, [(x, y, 0) for x, y, _ in edge], 1.5, 0.5)
    for s in (-1, 1):  # two blind arches on each side and on the front
        for k in (-3.6, 3.6):
            arch_strip(m, TRIM, (s * w, k, 0.4), 1.9, 1.9, [(0, 0.02), (0, 0.3), (0.5, 0.36), (0.66, 0)], 90 * s, n=6)
        arch_strip(m, TRIM, (s * 4.6, -d, 0.4), 1.7, 1.7, [(0, 0.02), (0, 0.3), (0.5, 0.36), (0.66, 0)], 0, n=6)
    sign(m, (0, -d - 0.06, 2.9), 1.5)
    # a compass of brass where one stands
    band(m, 2.5, [(BRASS, [(0.16, 0), (0.16, 0.05), (-0.16, 0.05), (-0.16, 0)])], circle(28), at=(0, 0, top), ao=False)
    band(m, 1.7, [("EnamelTeal", [(0.34, 0), (0.34, 0.035), (-0.34, 0.035), (-0.34, 0)])], circle(28), at=(0, 0, top), ao=False)
    run, steps = 10.0, 9
    flight(m, -4.2, 4.2, d + run, 0, top, run, steps, back=True)
    for s in (-1, 1):
        x = s * 5.0
        v = [(x - 0.75, d, 0), (x + 0.75, d, 0), (x + 0.75, d + run + 0.6, 0), (x - 0.75, d + run + 0.6, 0), (x - 0.75, d, top + 1.5), (x + 0.75, d, top + 1.5), (x + 0.75, d + run + 0.6, 1.5), (x - 0.75, d + run + 0.6, 1.5)]
        m.mesh("IvoryStone", v, [(4, 5, 6, 7), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
        m.box(TRIM, (x, d + run + 0.9, 1.2), (2.3, 2.3, 2.4), bevel=0.12, skip="d")
        m.ball(BRASS, (x, d + run + 0.9, 3.1), 0.8, 10, 7, ao=False)
        solid(m, (x, d + run / 2, 2.6), (1.5, run, 5.2))
    # railings at the sides, open to the front and to the flight
    for s in (-1, 1):
        rail(m, [(s * 3.6, -d + 0.6, top), (s * (w - 0.6), -d + 0.6, top), (s * (w - 0.6), d - 0.6, top), (s * 5.0, d - 0.6, top)], False, 3.2, 6.5, lamps=True, w=1.0)
        solid(m, (s * (w - 0.6), 0, top + 1.6), (1.0, 2 * d - 0.8, 3.2))
        solid(m, (s * 5.6, -d + 0.6, top + 1.6), (4.4, 1.0, 3.2))
        solid(m, (s * 6.0, d - 0.6, top + 1.6), (2.4, 1.0, 3.2))
    # the tower: four piers, an arch on every side, and the cable through the one in front
    head, spring, half = 19.6, 7.0, 3.9
    for x in (-px, px):
        for y in (-py, py):
            pier(m, x, y, top, head - 1.0, 1.9, bands=True, lamps=True, foot=1.6, cap=1.2)
            solid(m, (x, y, (top + head) / 2), (2.1, 2.1, head - top))
    for yaw, off, half_ in ((0, py, half), (180, py, half), (90, px, 3.8), (270, px, 3.8)):
        a = math.radians(yaw)
        at = (math.sin(a) * off, -math.cos(a) * off, top)
        arch_strip(m, STONE, at, half_, spring, [(0, -0.6), (0, 0.6), (0.55, 0.72), (1.0, 0.55)], yaw, n=10, feet=False)
        arch_strip(m, BRASS, at, half_ + 1.0, spring, [(0, 0.5), (0, 0.72), (0.18, 0.72), (0.18, 0.5)], yaw, n=10, feet=False, ao=False)
        f = place(at, yaw)
        # the wall over the arch
        pts = [p for p in m.arch_points(half_ + 1.0, spring, "round", 10) if p[1] >= spring - 1e-4]
        z1 = head - top
        v, q = [], []
        for x, z in pts:
            v += [(x, -0.5, z), (x, -0.5, z1)]
        for i in range(1, len(pts)):
            q.append((i * 2 - 2, i * 2 - 1, i * 2 + 1, i * 2))
        for o in (m.mesh(IVORY, v, q), m.mesh(IVORY, [(x, 0.5, z) for x, _, z in v], [c[::-1] for c in q])):
            o.data.transform(f)
        k = place((0, 0, 0), yaw)
        cube(m, TRIM, f @ Matrix.Translation((0, -0.7, spring + half_ + 0.9)), (1.1, 0.6, 1.9), bevel=0.08)
    square = lambda r, z: [(-r, -r, z), (r, -r, z), (r, r, z), (-r, r, z)]
    crownline(m, square(px + 0.9, head - 0.9), 1.3)
    m.box("Paint", (0, 0, head - 0.4), (2 * px, 2 * py, 0.2), skip="tlrfb", colour="#2c4f63", ao=False)  # the ceiling, a night blue
    solid(m, (0, 0, head), (2 * px + 2.4, 2 * py + 2.4, 1.6))
    # the wheel that turns the cable round, hung from the ceiling
    m.cylinder(BRASS, (0, 2.9, CABLE + 0.3), (0, 2.9, head - 0.5), 0.34, 0.5, 8, False, ao=False)
    wheel(m, (0, 2.9, CABLE), 2.1, 0.6, 6)
    for s in (-1, 1):
        m.cylinder(BRASS, (s * 2.1, 2.9, CABLE), (s * 2.1, 5.0, CABLE), 0.2, sides=6, ao=False)
        m.box("CopperMetal", (s * 2.1, 5.1, CABLE), (0.9, 0.6, 0.9), ao=False)
        m.cylinder("Paint", (s * 2.1, 2.9, CABLE), (0, -1.0, CABLE), 0.17, sides=6, caps=False, colour=DARK, ao=False)
    # upstairs: an open lantern of eight columns under the teal roof
    m.lathe(TRIM, [(5.9, head + 0.3), (5.2, head + 0.7), (5.2, head + 1.4), (0, head + 1.4)], (0, 0, 0), 8, smooth=15)
    for i in range(8):
        p = polar(4.1, 22.5 + 45 * i)
        column_lite(m, p.x, p.y, head + 1.4, head + 7.4, 0.42, 6, bands=False)
    for i in range(4):
        p = polar(5.3, 45 + 90 * i)
        m.box(TRIM, (p.x * 1.18, p.y * 1.18, head + 1.3), (1.5, 1.5, 1.2), ao=False)
        m.ball(BRASS, (p.x * 1.18, p.y * 1.18, head + 2.6), 0.75, 9, 6, ao=False)
    m.ball("LampLit", (0, 0, head + 3.9), 1.25, 12, 8, ao=False)
    for lean, to in ((16, 20), (70, 140)):
        band(m, 2.1, [(BRASS, [(0.11, -0.14), (0.11, 0.14), (-0.11, 0.14), (-0.11, -0.14), (0.11, -0.14)])], circle(20), matrix=tilt((0, 0, head + 3.9), lean, to), ao=False)
    m.lathe(TRIM, [(3.6, head + 7.3), (4.7, head + 7.3), (4.9, head + 7.8), (5.5, head + 8.2), (5.5, head + 8.6), (4.6, head + 8.6)], (0, 0, 0), 8, smooth=15)
    dome_lite(m, (0, 0, head + 8.5), 4.9, 4.4, 8, 6, 16, finial=0.0)
    finial(m, head + 12.9, 1.5)
    solid(m, (0, 0, head + 5), (8, 8, 9))
    for s in (-1, 1):
        navy(m, (s * px, -py - 1.0, 15.9), 2.0, 6.2, off=0.3)
        navy(m, (s * (px + 1.0), 0, 18.4), 2.4, 5.0, 90 * s, off=0.35)
    # what one stands on, and the way up
    solid(m, (0, 0, top / 2), (2 * w, 2 * d, top))
    a = math.atan2(top, run)
    long_ = math.hypot(top, run)
    m.solid_frame(Matrix.Translation((0, d + run / 2, top / 2)) @ Matrix.Rotation(-a, 4, "X") @ Matrix.Translation((0, 0, -0.5)), (8.6, long_, 1.0))
    m.fold({"CopperMetal": BRASS})
    m.save(ao=0.5, reach=8, tess=4.5, preview=[((-24, -34, 15), (0, 0, 15), 30), ((-15, 30, 12), (0, 0, 11), 30), ((2, -14, 9), (0, 2, 13), 20)])

    def simple(f):
        f.box(ASHLAR, (0, 0, top / 2), (2 * w, 2 * d, top), skip="d")
        for x in (-px, px):
            for y in (-py, py):
                f.box(STONE, (x, y, (top + head) / 2), (1.9, 1.9, head - top), skip="td")
        f.box(IVORY, (0, 0, head - 1.6), (2 * px + 1.6, 2 * py + 1.6, 3.6))
        f.lathe(STONE, [(3.6, head), (3.6, head + 7.6), (5.4, head + 8.4)], (0, 0, 0), 8)
        f.lathe("RoofTeal", [(5.2, head + 8.4), (4.6, head + 10.6), (2.8, head + 12.4), (0, head + 13.2)], (0, 0, 0), 8)
        f.ball(BRASS, (0, 0, head + 16.6), 1.3, 6, 4)
    far("SkyDock", simple)


def post(name, high, fork):
    """A pillar beside the line; its arm holds the cable 8 studs ahead of it."""
    m = Model(name)
    r = 1.5 + high * 0.008
    m.lathe(TRIM, [(3.9, 0), (3.9, 0.9), (3.3, 1.2), (3.3, 2.2), (2.7, 2.6), (2.7, 3.4), (1.9, 4.2)], (0, 0, 0), 8, smooth=15)
    m.lathe(BRASS, [(1.95, 4.1), (2.1, 4.4), (1.95, 4.9), (1.7, 5.0)], (0, 0, 0), 12, smooth=40, ao=False)
    o = m.lathe(STONE, [(r * 1.12, 4.8), (r, 7), (r * 0.9, high * 0.55), (r * 0.8, high - 3.2)], (0, 0, 0), 12, smooth=50, ao=False)
    m.tint(o, lambda p: mix("#d8d2c8", "#f6f2ea", min(1, p.z / 12)))
    for z, k in ((high * 0.34, 0.98), (high * 0.62, 0.9), (high - 4.4, 0.84)):
        ridge(m, r * k, z, 0.34, (0, 0, 0), 12, 0.2)
    m.lathe("EnamelTeal", [(r * 0.93, high * 0.48 - 1.1), (r * 1.02, high * 0.48 - 0.9), (r * 1.0, high * 0.48 + 0.9), (r * 0.91, high * 0.48 + 1.1)], (0, 0, 0), 12, smooth=40, ao=False)
    # the capital: a little gallery with a lamp, a roof and the orbit
    m.lathe(TRIM, [(1.3, high - 3.3), (1.7, high - 2.7), (2.5, high - 2.0), (2.7, high - 1.4), (2.7, high - 0.9), (0, high - 0.9)], (0, 0, 0), 12, smooth=30)
    top = high + (6.4 if fork else 4.6)
    for i in range(6):
        p = polar(1.75, 60 * i)
        m.cylinder(STONE, (p.x, p.y, high - 0.9), (p.x, p.y, top - 0.9), 0.26, 0.22, 6, False)
    m.lathe("LampLit", [(0.5, high + 0.6), (0.95, high + 1.2), (1.05, high + 2.0), (0.9, high + 2.8), (0.3, high + 3.3)], (0, 0, 0), 9, smooth=70, ao=False)
    m.lathe(TRIM, [(1.5, top - 0.9), (2.2, top - 0.8), (2.5, top - 0.3), (2.5, top)], (0, 0, 0), 12, smooth=25)
    m.lathe("RoofTeal", [(2.5, top), (2.0, top + 1.0), (1.1, top + 2.3), (0.45, top + 3.6), (0.2, top + 4.2)], (0, 0, 0), 12, smooth=60)
    finial(m, top + 4.0, 1.5 if fork else 1.05)
    # the arm: two curved ribs of bronze, tied together, and a stay from above
    line = [(-1.2, high + 0.2), (-3.4, high + 1.9), (-5.9, high + 2.5), (-REACH, high + 2.2)]
    for s in (-1, 1):
        for a, b in zip(line, line[1:]):
            m.cylinder(BRASS, (s * 0.42, a[0], a[1]), (s * 0.34, b[0], b[1]), 0.24, sides=6, ao=False)
        m.cylinder(BRASS, (s * 0.4, -1.3, high - 2.4), (s * 0.36, -4.9, high + 2.2), 0.16, sides=5, caps=False, ao=False)
    m.cylinder(BRASS, (0, -1.9, top - 0.5), (0, -REACH + 0.2, high + 2.4), 0.11, sides=5, caps=False, ao=False)
    m.ball(BRASS, (0, -REACH, high + 2.3), 0.62, 9, 6, ao=False)
    m.cylinder(BRASS, (0, -REACH, high + 0.5), (0, -REACH, high + 2.3), 0.28, sides=8, caps=False, ao=False)
    if fork:
        wheel(m, (0, -REACH, high + 0.62), 1.9, 0.5, 6)
        m.lathe("EnamelTeal", [(0.55, high + 0.35), (0.7, high + 0.2), (0.3, high + 0.06), (0, high + 0.02)], (0, -REACH, 0), 10, smooth=60, ao=False)
        for s in (-1, 1):  # the two boards: an arrow to either side
            z = high - 6.6
            first = len(m.objects)
            m.box(BRASS, (s * 2.9, 0, 0), (3.7, 0.24, 1.9), bevel=0.05, ao=False)
            for y, k in ((-0.16, 1), (0.16, -1)):
                m.box("Paint", (s * 2.9, y, 0), (3.36, 0.06, 1.56), colour=NAVY_DARK, ao=False)
                p = [(s * 2.2, 0.12), (s * 3.2, 0.12), (s * 3.2, 0.48), (s * 3.95, 0), (s * 3.2, -0.48), (s * 3.2, -0.12), (s * 2.2, -0.12)]
                f = tuple(range(7)) if (s > 0) != (k > 0) else tuple(range(7))[::-1]
                m.mesh("Paint", [(x, y * 1.25, q) for x, q in p], [f], colour=GOLD, ao=False)
            m.cylinder(BRASS, (s * 1.2, 0, 1.1), (s * 4.6, 0, 1.1), 0.13, sides=5, ao=False)
            grouped(m, Matrix.Translation((0, -0.2, z)), first)
    else:
        for s in (-1, 1):  # the shoe that the cable lies in
            m.cylinder(BRASS, (0, -REACH + s * 0.02, high + 0.55), (s * 1.5, -REACH, high + 0.16), 0.2, sides=6, ao=False)
        m.cylinder(BRASS, (-1.9, -REACH, high + 0.12), (1.9, -REACH, high + 0.12), 0.26, sides=8, ao=False)
    navy(m, (0, 1.9, high - 3.6), 2.2, 7.0, 180, off=0.2)
    solid(m, (0, 0, 1.7), (6.2, 6.2, 3.4))
    solid(m, (0, 0, high / 2 + 1), (2.9, 2.9, high - 1))
    m.save(ao=0.45, reach=5, preview=[((-26, -44, 20), (0, -2, 21), 34), ((-9, -22, high + 3), (0, -4, high), 26)])

    def simple(f):
        f.lathe(TRIM, [(3.6, 0), (3.2, 2.2), (1.8, 4.2)], (0, 0, 0), 6)
        f.lathe(STONE, [(r, 4), (r * 0.8, high - 2.6), (2.6, high - 1.2), (2.0, top - 0.4), (2.5, top)], (0, 0, 0), 6)
        f.lathe("RoofTeal", [(2.5, top), (1.1, top + 2.3), (0, top + 4.4)], (0, 0, 0), 6)
        f.ball(BRASS, (0, 0, top + 7.2), 1.1, 6, 4)
        f.box(BRASS, (0, -REACH / 2, high + 2.1), (0.9, REACH, 0.6))
    far(name, simple)


def trolley():
    """Runs along its own y; its origin lies on the cable, and the hands hold the bar 1.9 below it."""
    m = Model("SkyTrolley")
    for s in (-1, 1):
        first = len(m.objects)
        band(m, 0.34, [(BRASS, [(0.1, -0.13), (0.0, 0), (0.1, 0.13), (-0.12, 0.13), (-0.12, -0.13), (0.1, -0.13)])], circle(14), ao=False)
        m.cylinder("EnamelTeal", (0, 0, -0.15), (0, 0, 0.15), 0.16, sides=8, ao=False)
        for i in range(4):
            cube(m, BRASS, Matrix.Rotation(TAU * i / 4, 4, "Z") @ Matrix.Translation((0.2, 0, 0)), (0.28, 0.08, 0.1), skip="lr", ao=False)
        grouped(m, Matrix.Translation((0, s * 0.56, 0.46)) @ Matrix.Rotation(math.radians(90), 4, "Y"), first)
        v = [(s * 0.24, -0.86, 0.5), (s * 0.24, -0.5, 0.82), (s * 0.24, 0.5, 0.82), (s * 0.24, 0.86, 0.5), (s * 0.24, 0.34, -0.42), (s * 0.24, -0.34, -0.42)]
        u = [(x + s * 0.07, y, z) for x, y, z in v]
        n = len(v)
        side = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
        m.mesh(BRASS, v + u, side if s < 0 else [f[::-1] for f in side], smooth=30, ao=False)
    m.cylinder(BRASS, (-0.3, 0, -0.3), (0.3, 0, -0.3), 0.13, sides=8, ao=False)
    m.box("Paint", (0, 0, -0.78), (0.26, 0.1, 0.95), colour="#2c2724", skip="td", ao=False)
    band(m, 0.3, [(BRASS, [(0.06, -0.07), (0.06, 0.07), (-0.06, 0.07), (-0.06, -0.07), (0.06, -0.07)])], circle(14), matrix=Matrix.Translation((0, 0, -1.42)) @ Matrix.Rotation(math.radians(90), 4, "X"), ao=False)
    m.ball("GlowTeal", (0, 0, -1.42), 0.17, 8, 6, ao=False)
    for s in (-1, 1):
        m.cylinder(BRASS, (s * 0.24, 0, -1.6), (s * 0.5, 0, -1.9), 0.07, sides=6, ao=False)
        m.cylinder("Paint", (s * 0.34, 0, -1.9), (s * 1.0, 0, -1.9), 0.12, sides=8, colour="#3a2a20", ao=False)
        m.ball(BRASS, (s * 1.06, 0, -1.9), 0.17, 8, 6, ao=False)
    m.cylinder(BRASS, (-0.34, 0, -1.9), (0.34, 0, -1.9), 0.09, sides=6, caps=False, ao=False)
    m.save(ao=0, preview=[((-3.2, -4.6, 0.6), (0, 0, -0.55), 24)])


def ring():
    """Hangs under the cable (its origin); it is seen from the sides of the line, which is where a hook comes from."""
    m = Model("SkyRing")
    m.box(BRASS, (0, 0, -0.1), (0.5, 0.7, 0.62), bevel=0.1, ao=False)
    m.cylinder(BRASS, (0, 0, -0.62), (0, 0, -0.3), 0.14, sides=7, caps=False, ao=False)
    at = Matrix.Translation((0, 0, -1.55)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    band(m, 0.92, [(BRASS, [(0.15, -0.15), (0.15, 0.15), (-0.13, 0.15), (-0.13, -0.15), (0.15, -0.15)])], circle(22), matrix=at, ao=False)
    band(m, 0.92, [("GlowTeal", [(0.17, -0.05), (0.17, 0.05)])], circle(22), matrix=at, ao=False)
    for a in (90, 210, 330):
        p = at @ polar(0.92, a)
        m.ball("EnamelTeal", p, 0.24, 8, 6, ao=False)
    m.save(ao=0, preview=[((-5, -1.6, -1), (0, 0, -1.2), 24)])


def sheet():
    show("SkySheet", [("SkyDock", place((-16, 0, 0))), ("SkyFork", place((8, 4, 0))), ("SkyPylon", place((22, 8, 0)))], [((-30, -62, 20), (2, 0, 19), 40)], [(-16, -1, 6), (-12, -14, 0), (9, -9, 0)], floor=True, size=(1200, 800))


if __name__ == "__main__":
    main({"SkyDock": dock, "SkyFork": lambda: post("SkyFork", FORK_HIGH, True), "SkyPylon": lambda: post("SkyPylon", POST_HIGH, False), "SkyTrolley": trolley, "SkyRing": ring}, {"SkySheet": sheet})
