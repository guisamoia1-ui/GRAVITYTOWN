"""hillwalls: the masonry that holds the terraces of the western hill (GT-M03-S06.1; boards GT-S061-V01, V03 and V04: pale ashlar
with blind arches, a balustrade along every edge, flowers that spill over it, a fountain here and there, garden stairs).
A bay runs 14 studs along x; its face is at y 0 and looks along -y, its foot is at z 0, its walk at z 10. Isle.cs strings the bays
along the contours of the hill (IsleTerrace.cs). `blend.sh hillwalls [HillArch ...] [HillSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

HIGH, HALF, DEEP_, DOWN = 10.0, 7.0, 6.6, -6.0


def walk(m, x0, x1, y0=0.9, high=HIGH):
    """The top of the wall is a way one can go along; its back goes into the ground of the terrace."""
    slab(m, ASHLAR, x0 - 0.9, x1 + 0.9, y0, DEEP_, high - 1.5, high, skip="df")
    slab(m, TRIM, x0 - 0.9, x1 + 0.9, DEEP_ - 0.5, DEEP_ + 0.1, high - 1.0, high + 0.35, skip="df")


def pilaster(m, x, top=HIGH + 3.9, w=2.1, lamp=False):
    m.box(TRIM, (x, -0.1, (DOWN + 1.5) / 2), (w + 0.7, 1.9, 1.5 - DOWN), skip="db")
    m.box(ASHLAR, (x, 0.0, (1.5 + HIGH - 0.6) / 2), (w, 1.5, HIGH - 2.1), skip="tdb")
    m.box(TRIM, (x, -0.05, HIGH - 0.2), (w + 0.5, 1.9, 0.9), skip="b", bevel=0.1)
    m.box(STONE if lamp else TRIM, (x, 0.35, (HIGH + 0.2 + top) / 2), (1.3, 1.3, top - HIGH - 0.2), skip="d")
    m.box(TRIM, (x, 0.35, top + 0.15), (1.85, 1.85, 0.4))
    m.lathe(TRIM, [(0.35, 0.3), (0.3, 0.5), (0.62, 0.9), (0.62, 1.3), (0.3, 1.7), (0, 1.8)], (x, 0.35, top), 7, smooth=60, ao=False)


def foot_line(m, x0, x1):
    slab(m, TRIM, x0, x1, -0.45, 0.4, DOWN, 1.1, skip="dlrb")
    strip(m, TRIM, [(x0, 0, HIGH), (x1, 0, HIGH)], [(0.0, -1.15), (0.3, -1.0), (0.3, -0.7), (0.62, -0.45), (0.62, 0.1), (0, 0.1)])


def balusters(m, x0, x1, high=3.4):
    """Stone balusters under a rail, cheap: four sides, three rings."""
    slab(m, TRIM, x0, x1, -0.1, 0.8, HIGH, HIGH + 0.45, skip="dlr")
    slab(m, TRIM, x0, x1, -0.15, 0.85, HIGH + high - 0.5, HIGH + high, skip="lr")
    n = max(3, round((x1 - x0) / 1.25))
    for i in range(n):
        x = x0 + (x1 - x0) * (i + 0.5) / n
        m.lathe(TRIM, [(0.2, HIGH + 0.4), (0.36, HIGH + 1.15), (0.15, HIGH + 2.1), (0.27, HIGH + high - 0.45)], (x, 0.35, 0), 5, smooth=70, ao=False)


def troughs(m, x0, x1, seed):
    """Instead of a balustrade: a trough full of blossom."""
    slab(m, TRIM, x0, x1, -0.25, 1.35, HIGH, HIGH + 1.7, skip="d")
    n = round((x1 - x0) / 2.3)
    for i in range(n):
        bloom(m, (x0 + (x1 - x0) * (i + 0.5) / n, 0.5, HIGH + 1.5), (1.5, 1.25, 1.7), 8, 6, 1.05, 1.0, (HYDRANGEA, BLUES, WHITES)[(seed + i // 2) % 3], seed=seed + i * 3)


def beds(m, xs, seed):
    """Bushes at the foot of the wall: they hide where the stone goes into the grass."""
    for i, x in enumerate(xs):
        bloom(m, (x, -1.5, -0.3), (2.0, 1.3, 2.3), 9, 5, 1.2, 0.95, (HYDRANGEA, WHITES, BLUES)[(seed + i) % 3], seed=seed * 7 + i)


def climb(m, x0, x1, drop, seed, flowers=None):
    vines(m, (x0, -0.72, HIGH + 0.2), (x1, -0.72, HIGH + 0.2), drop, 2.3, 1.9, seed=seed, flowers=flowers)


def simple(top="rail", arches=0, green=True, x0=-HALF, x1=HALF):
    def build(f):
        slab(f, ASHLAR, x0, x1, 0, DEEP_, DOWN, HIGH, skip="d")
        slab(f, TRIM, x0, x1, -0.5, 0.9, HIGH - 0.7, HIGH + (0.3 if top == "rail" else 1.6), skip="dlr")
        f.box(TRIM, (x0, -0.1, (DOWN + HIGH + 3.9) / 2), (1.9, 1.7, HIGH + 3.9 - DOWN), skip="db")
        if top == "rail":
            slab(f, TRIM, x0, x1, 0, 0.7, HIGH + 2.7, HIGH + 3.4, skip="lr")
        for i in range(arches):
            w = (x1 - x0) / arches
            c = x0 + w * (i + 0.5)
            r = w * 0.34
            f.tint(f.mesh("Paint", [(c - r, -0.06, 0.8), (c + r, -0.06, 0.8), (c + r, -0.06, 5), (c + r * 0.6, -0.06, 7), (c, -0.06, 7.8), (c - r * 0.6, -0.06, 7), (c - r, -0.06, 5)], [(0, 1, 2, 3, 4, 5, 6)], ao=False), lambda p: "#a99d86")
        if green:
            for i, x in enumerate((x0 + 3.4, x1 - 3.6)):
                f.tint(f.ball("Paint", (x, -0.4, HIGH + 1 if top != "rail" else 0.6), 1, 5, 4, (2.6, 1.3, 1.5), ao=False), lambda p: "#7f9f58" if i else "#b98fc4" if top != "rail" else "#86a35c")
    return build


def arch_bay():
    """Two blind arches between the pilasters."""
    m = Model("HillArch")
    foot_line(m, -HALF, HALF)
    pilaster(m, -HALF)
    for c in (-2.75, 3.25):
        m.arch_wall(ASHLAR, (c, 0.55, 1.0), 6.05 if c < 0 else 7.0, HIGH - 1.9, 2.1, 3.9, 0.9, "round", 0, 8)
        m.sweep_arch(TRIM, (c, 0.1, 1.0), 2.1, 3.9, [(0, 0), (0, 0.28), (0.5, 0.28), (0.62, 0)], "round", 0, 8, caps=False)
    o = slab(m, ASHLAR, -HALF, HALF, 1.0, 1.2, 1.0, 8.4, skip="tdlrb")
    m.tint(o, lambda p: mix("#8e8271", "#d8cfbe", min(1, max(0, (7.2 - p.z) / 6))))
    balusters(m, -HALF + 0.7, HALF - 0.7)
    walk(m, -HALF, HALF)
    climb(m, -5.6, -1.5, 3.4, 4)
    climb(m, 2.5, 6.4, 5.2, 9, ROSE[0])
    beds(m, (-5.2, 0.3, 5.6), 3)
    m.save(reach=9)
    far("HillArch", simple("rail", 2))


def plain_bay():
    """A leaning face under ivy, a balustrade above."""
    m = Model("HillPlain")
    foot_line(m, -HALF, HALF)
    pilaster(m, -HALF)
    m.mesh(ASHLAR, [(-HALF, -0.25, 1.0), (HALF, -0.25, 1.0), (HALF, 0.1, HIGH - 1.0), (-HALF, 0.1, HIGH - 1.0)], [(0, 1, 2, 3)])
    for x in (-2.4, 2.4):  # the spouts that let the water out of the ground
        m.box(TRIM, (x, -0.45, 3.0), (0.7, 0.9, 0.55), skip="b")
    slab(m, TRIM, -HALF, HALF, -0.3, 0.3, 5.6, 6.1, skip="blr")
    balusters(m, -HALF + 0.7, HALF - 0.7)
    walk(m, -HALF, HALF)
    climb(m, -6, 0.5, 7.5, 21)
    climb(m, 1.5, 6.6, 3.2, 12, LILAC[0])
    beds(m, (-3.4, 3.1, 6.2), 5)
    m.save(reach=9)
    far("HillPlain", simple("rail", 0))


def green_bay():
    """Troughs of blossom on the edge and wisteria down the face."""
    m = Model("HillGreen")
    foot_line(m, -HALF, HALF)
    pilaster(m, -HALF, HIGH + 2.4)
    m.mesh(ASHLAR, [(-HALF, -0.25, 1.0), (HALF, -0.25, 1.0), (HALF, 0.1, HIGH - 1.0), (-HALF, 0.1, HIGH - 1.0)], [(0, 1, 2, 3)])
    slab(m, TRIM, -HALF, HALF, -0.3, 0.3, 4.4, 4.9, skip="blr")
    troughs(m, -HALF + 0.7, HALF - 0.7, 2)
    walk(m, -HALF, HALF, 1.2)
    wisteria(m, (-5.8, -0.8, HIGH + 1.4), (-0.4, -0.8, HIGH + 1.4), 6.4, 1.3, 1.5, seed=3, green=0.35)
    wisteria(m, (0.4, -0.8, HIGH + 1.4), (6.4, -0.8, HIGH + 1.4), 4.2, 1.3, 1.4, seed=8, tones=ROSE, green=0.5)
    beds(m, (-4.6, 1.0), 8)
    m.save(reach=9)
    far("HillGreen", simple("trough", 0))


def niche_bay():
    """One great arch with the light of the gravity wells in a ring of brass, and a spring that falls into a basin."""
    m = Model("HillNiche")
    foot_line(m, -HALF, HALF)
    pilaster(m, -HALF)
    m.arch_wall(ASHLAR, (0.25, 0.9, 1.0), 12.3, HIGH - 1.9, 4.0, 3.2, 1.6, "round", 0, 12, 3.9)
    m.sweep_arch(TRIM, (0.25, 0.1, 1.0), 4.0, 3.2, [(0, 0), (0, 0.4), (0.7, 0.4), (0.85, 0)], "round", 0, 12, 3.9, caps=False)
    o = slab(m, ASHLAR, -4.2, 4.7, 1.7, 1.9, 1.0, 8.4, skip="tdlrb")
    m.tint(o, lambda p: mix("#8e8271", "#d8cfbe", min(1, max(0, (7.6 - p.z) / 6))))
    at = (0.25, 1.55, 5.7)
    m.lathe(BRASS, [(1.75, -0.1), (1.75, 0.45), (1.3, 0.45), (1.3, 0.1)], at, 20, axis=(0, -1, 0), smooth=30, ao=False)
    m.lathe("GlowTeal", [(1.3, 0.14), (0, 0.14)], at, 20, axis=(0, -1, 0), ao=False)
    for a in (0, 45, 90, 135):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        rod(m, (at[0] - c * 1.35, at[1] - 0.25, at[2] - s * 1.35), (at[0] + c * 1.35, at[1] - 0.25, at[2] + s * 1.35), 0.09)
    # the basin: half round, before the wall
    m.lathe(TRIM, [(4.3, DOWN), (4.3, 1.7), (4.6, 1.7), (4.6, 2.2), (3.8, 2.2), (3.8, 1.5)], (0.25, 0.4, 0), 20, arc=(180, 360), smooth=30)
    m.mesh("Water", [(0.25 + 3.9 * math.cos(math.radians(a)), 0.4 + 3.9 * math.sin(math.radians(a)), 1.85) for a in range(180, 361, 15)] + [(4.1, 1.7, 1.85), (-3.6, 1.7, 1.85)], [tuple(range(15))], ao=False)
    m.box(TRIM, (0.25, 1.0, 3.7), (2.2, 1.6, 0.5), bevel=0.12)
    m.mesh("Fall", [(-0.6, 0.15, 3.85), (1.1, 0.15, 3.85), (1.3, -0.25, 1.9), (-0.8, -0.25, 1.9)], [(3, 2, 1, 0), (0, 1, 2, 3)], ao=False)
    balusters(m, -HALF + 0.7, HALF - 0.7)
    walk(m, -HALF, HALF)
    climb(m, -6, -3.2, 5.5, 4)
    climb(m, 4.4, 6.6, 6.5, 17, LILAC[0])
    bloom(m, (-5.6, -1.4, -0.3), (1.5, 1.2, 2.2), 8, 5, 1.1, 0.9, HYDRANGEA, seed=5)
    bloom(m, (6.1, -1.4, -0.3), (1.5, 1.2, 2.2), 8, 5, 1.1, 0.9, BLUES, seed=6)
    m.save(reach=9)
    far("HillNiche", simple("rail", 1))


def stair_bay():
    """28 studs: a garden stair before the wall, up to its walk."""
    m = Model("HillStair")
    a, b, y0, steps = -13.0, 8.4, -5.4, 16
    foot_line(m, -14, 14)
    pilaster(m, -14)
    slab(m, ASHLAR, -14, 14, 0.1, 0.4, 1.0, HIGH, skip="tdlrb")
    for i in range(steps):
        x, z = a + (b - a) * i / steps, HIGH * (i + 1) / steps
        slab(m, TRIM, x, x + (b - a) / steps + 0.06, y0 + 1.1, 0.1, z - HIGH / steps, z, skip="dbf" if i else "db")
    slab(m, TRIM, b, 14.4, y0, 1.0, HIGH - 0.9, HIGH, skip="")
    slab(m, ASHLAR, b - 0.4, 14, y0 + 0.5, 0.2, DOWN, HIGH - 0.9, skip="tdb")
    # the outer cheek climbs with the steps, its rail over it
    v = []
    for y in (y0, y0 + 1.15):
        v += [(a - 1.2, y, DOWN), (b, y, DOWN), (b, y, HIGH + 2.6), (a + 0.6, y, 3.4), (a - 1.2, y, 3.0)]
    m.mesh(ASHLAR, v, [(0, 1, 2, 3, 4), (9, 8, 7, 6, 5), (0, 4, 9, 5)])
    lean = [(a - 1.4, y0 + 0.57, 3.0), (a + 0.6, y0 + 0.57, 3.4), (b + 0.2, y0 + 0.57, HIGH + 2.65)]
    m.sweep(TRIM, lean, [(-0.85, 0), (0.85, 0), (0.85, 0.45), (-0.85, 0.45)])
    for x, y in ((b, y0 + 0.57), (14, y0 + 0.57)):
        m.box(TRIM, (x, y, (HIGH - 0.9 + HIGH + 3.9) / 2), (1.5, 1.5, 4.8), skip="d")
        m.box(TRIM, (x, y, HIGH + 4.05), (2.0, 2.0, 0.4))
        m.lathe("LampLit", [(0.35, 0.2), (0.55, 1.3)], (x, y, HIGH + 4.1), 6, smooth=20, ao=False)
        m.lathe(BRASS, [(0.75, 1.3), (0.3, 1.8), (0, 2.2)], (x, y, HIGH + 4.1), 6, smooth=20, ao=False)
    for s0, s1, along in ((b + 0.7, 13.3, True),):
        slab(m, TRIM, s0, s1, y0 + 0.1, y0 + 1.0, HIGH + 2.9, HIGH + 3.4, skip="lr")
        for i in range(4):
            m.lathe(TRIM, [(0.2, HIGH), (0.36, HIGH + 1.0), (0.15, HIGH + 2.1), (0.27, HIGH + 2.95)], (s0 + (s1 - s0) * (i + 0.5) / 4, y0 + 0.57, 0), 5, smooth=70, ao=False)
    slab(m, TRIM, 13.55, 14.45, y0 + 1.2, 0.4, HIGH + 2.9, HIGH + 3.4, skip="fb")
    for i in range(3):
        m.lathe(TRIM, [(0.2, HIGH), (0.36, HIGH + 1.0), (0.15, HIGH + 2.1), (0.27, HIGH + 2.95)], (14, y0 + 2 + i * 1.3, 0), 5, smooth=70, ao=False)
    balusters(m, -13.3, b - 0.6)
    m.box(TRIM, (b - 0.1, 0.35, HIGH + 1.9), (1.3, 1.3, 3.8), skip="d")
    walk(m, -14, 14)
    climb(m, -12, -6, 3.0, 5)
    bloom(m, (-9, y0 - 0.9, -0.3), (2.6, 1.2, 2.4), 10, 6, 1.2, 1.0, HYDRANGEA, seed=3)
    bloom(m, (-3, y0 - 0.9, -0.3), (2.6, 1.2, 3.0), 10, 6, 1.2, 1.0, WHITES, seed=4)
    bloom(m, (4, y0 - 0.9, -0.3), (2.6, 1.2, 2.2), 10, 6, 1.2, 1.0, BLUES, seed=5)
    wisteria(m, (9, y0 - 0.15, HIGH + 0.2), (13.6, y0 - 0.15, HIGH + 0.2), 6, 1.3, 1.5, seed=4, green=0.4)
    # solids: the ramp of the steps, its cheek, the landing with its rails
    run = b - a
    tilt_ = math.atan2(HIGH, run)
    m.solid_frame(Matrix.Translation(((a + b) / 2, (y0 + 1.1) / 2, HIGH / 2 + 0.25)) @ Matrix.Rotation(-tilt_, 4, "Y") @ Matrix.Translation((0, 0, -1.0)), (math.hypot(HIGH, run), -y0 - 1.0, 2.0))
    m.solid_frame(Matrix.Translation(((a + b) / 2, y0 + 0.57, HIGH / 2 + 2.9)) @ Matrix.Rotation(-tilt_, 4, "Y") @ Matrix.Translation((0, 0, -2.6)), (math.hypot(HIGH, run), 1.1, 5.2))
    solid(m, ((b + 14.3) / 2, (y0 + 1) / 2, (DOWN + HIGH) / 2), (14.3 - b, 1 - y0, HIGH - DOWN))
    solid(m, ((b + 14.3) / 2, y0 + 0.57, HIGH + 1.7), (14.3 - b, 1.1, 3.4))
    solid(m, (14, (y0 + 1) / 2, HIGH + 1.7), (1.1, 1 - y0, 3.4))
    solid(m, (0, (0.2 + DEEP_) / 2, (DOWN + HIGH) / 2), (28.6, DEEP_ - 0.2, HIGH - DOWN))
    solid(m, ((-14 + b) / 2, 0.35, HIGH + 1.7), (b + 14, 1.1, 3.4))
    m.save(reach=9)

    def plan(f):
        simple("rail", 0, False, -14, 14)(f)
        f.mesh(ASHLAR, [(a, y0, DOWN), (14, y0, DOWN), (14, y0, HIGH + 3), (b, y0, HIGH + 3), (a, y0, 3), (a, 0, DOWN), (14, 0, DOWN), (14, 0, HIGH + 3), (b, 0, HIGH), (a, 0, 0.6)], [(0, 1, 2, 3, 4), (1, 6, 7, 2), (4, 3, 8, 9), (3, 2, 7, 8)])
        f.tint(f.ball("Paint", (-5, y0 - 0.5, 0.8), 1, 5, 4, (4, 1.2, 1.8), ao=False), lambda p: "#b98fc4")
    far("HillStair", plan)


def end_pier():
    """Closes a wall: a pier across its whole depth, with a lamp."""
    m = Model("HillEnd")
    slab(m, TRIM, -1.9, 1.9, -1.2, DEEP_ + 0.6, DOWN, 1.4, skip="d")
    slab(m, ASHLAR, -1.5, 1.5, -0.8, DEEP_ + 0.3, 1.4, HIGH + 2.2, skip="td")
    slab(m, TRIM, -1.95, 1.95, -1.25, DEEP_ + 0.7, HIGH + 2.2, HIGH + 2.9, skip="", bevel=0.15)
    m.box(TRIM, (0, 0.5, HIGH + 3.6), (2.0, 2.0, 1.5), skip="d", bevel=0.12)
    m.lathe("LampLit", [(0.5, 0.2), (0.85, 1.9)], (0, 0.5, HIGH + 4.3), 6, smooth=20, ao=False)
    m.lathe(TRIM, [(1.1, 1.9), (0.9, 2.2), (0.35, 2.8), (0.2, 3.1), (0.28, 3.4), (0, 3.7)], (0, 0.5, HIGH + 4.3), 6, smooth=20, ao=False)
    bloom(m, (0, DEEP_ - 1.6, HIGH + 2.7), (1.7, 1.9, 1.9), 10, 7, 1.1, 1.0, HYDRANGEA, seed=3)
    climb(m, -1.2, 1.2, 4.5, 3)
    bloom(m, (-1.0, -1.9, -0.3), (2.2, 1.2, 2.0), 9, 5, 1.2, 0.95, WHITES, seed=9)
    m.save(reach=9)

    def plan(f):
        slab(f, ASHLAR, -1.7, 1.7, -1, DEEP_ + 0.5, DOWN, HIGH + 2.9, skip="d")
        slab(f, TRIM, -1, 1, -0.5, 1.5, HIGH + 2.9, HIGH + 7, skip="d")
    far("HillEnd", plan)


def sheet():
    def stand(x, y=0.0, z=0.0, yaw=0.0):
        return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z")
    row = [("HillEnd", stand(-7)), ("HillArch", stand(0)), ("HillPlain", stand(14)), ("HillNiche", stand(28)), ("HillGreen", stand(42)), ("HillStair", stand(63)), ("HillArch", stand(84)), ("HillEnd", stand(91))]
    show("HillSheet", row, [((8, -34, 9), (18, 0, 6), 26), ((52, -30, 10), (58, 0, 6), 26), ((34, -22, 17), (48, 4, 11), 26)], [(10, -5, 0), (60, 4, 10), (36, 3, 10)], floor=True)
    show("HillFar", [(n + ".far", f) for n, f in row], [((8, -34, 9), (30, 0, 6), 24)], [(10, -5, 0)], floor=True)


if __name__ == "__main__":
    main({"HillArch": arch_bay, "HillPlain": plain_bay, "HillGreen": green_bay, "HillNiche": niche_bay, "HillStair": stair_bay, "HillEnd": end_pier}, {"HillSheet": sheet})
