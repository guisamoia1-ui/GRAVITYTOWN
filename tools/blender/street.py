"""street: the kit of the streets (boards 03-KIT A, B, C, H, 04-LANDMARKS, 05-LIFE): the covered walk, the viaduct, the gate, market
stalls, tables, lamps, masts, planters and the pergola. `blend.sh street [LaneBay ...] [LaneSheet MarketSheet ViaductSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *


def stand(x, y=0.0, z=0.0, yaw=0.0):
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z")


# --- the covered walk: bays of 12 studs along x, from the street (y 0) to its back (y 10) -----------------------------------------
CLEAR, TOP, SPRING, FRONT, BACK = 11.0, 12.6, 5.9, 1.2, 9.0


def lane_piers(m, x):
    pier(m, x, FRONT, 0, SPRING, 1.9, 1.9, lamps=True, foot=1.25, cap=1.1, bevel=0)
    pier(m, x, BACK, 0, SPRING, 1.5, 1.5, foot=1.1, cap=1.0, bevel=0)


def lane_rib(m, x):
    """The arch across the walk."""
    half, y0 = (BACK - FRONT) / 2 - 0.85, (FRONT + BACK) / 2 + 0.1
    pts = m.arch_points(half, 0, "round", 8, 3.7)[1:-1]
    v, f = [], []
    for y, z in pts:
        for s in (-0.55, 0.55):
            v += [(x + s, y0 + y, SPRING + z), (x + s, y0 + y, CLEAR)]
    for i in range(len(pts) - 1):
        a, b = i * 4, i * 4 + 4
        f += [(a, a + 1, b + 1, b), (a + 2, b + 2, b + 3, a + 3), (a, b, b + 2, a + 2)]
    m.mesh(STONE, v, f, smooth=30)


def lane_roof(m, x0, x1):
    m.box(STONE, ((x0 + x1) / 2, 5, (CLEAR + TOP) / 2), (x1 - x0, 9.7, TOP - CLEAR), skip="rfb")
    for y, s in ((0.15, -1), (9.85, 1)):  # the open start of a row
        line = [(0, 0.72), (0.42, 0.92), (0.62, 0.95), (0.62, 1.45), (0.5, 1.6), (0, 1.6)]
        m.mesh(TRIM, [(x0, y + s * u, CLEAR + v) for u, v in line], [tuple(range(6))[::1 if s < 0 else -1]][::1], ao=False)
    for y, a, b in ((0.15, x0, x1), (9.85, x1, x0)):
        way = [(a, y, CLEAR), (b, y, CLEAR)]
        strip(m, STONE, way, [(0, 0), (0, 0.72)])
        strip(m, BRASS, way, [(0, 0.12), (0.14, 0.12), (0.14, 0.36), (0, 0.36)], ao=False)
        strip(m, TRIM, way, [(0, 0.72), (0.42, 0.92), (0.62, 0.95), (0.62, 1.45), (0.5, 1.6), (0, 1.6)])


def lane_bay(name, green=False, gala=False):
    m = Model(name)
    lane_piers(m, -6)
    lane_rib(m, -6)
    # the arch on the street, the lighter one behind: each from pier to pier, so that the bays join
    for y, depth, half in ((FRONT, 1.7, 4.55), (BACK, 1.1, 4.75)):
        m.arch_wall(STONE, (0, y, SPRING), 12, CLEAR - SPRING, half, 0, depth, "round", 0, 10, rise=4.25)
    m.sweep_arch(TRIM, (0, FRONT, SPRING), 4.55, 0.02, [(-0.02, 0.8), (-0.02, 1.07), (0.62, 1.11), (0.72, 0.8)], "round", 0, 10, 4.25, caps=False)
    m.box(TRIM, (0, FRONT - 1.05, SPRING + 4.62), (0.8, 0.5, 1.35), skip="b")
    lane_roof(m, -7.25, 4.75)
    # a lantern hangs in the bay
    x, y, z = 0, 5.1, CLEAR
    m.cylinder(BRASS, (x, y, z - 1.7), (x, y, z), 0.06, sides=3, caps=False, ao=False)
    m.lathe("LampLit", [(0.3, z - 3.0), (0.46, z - 2.1)], (x, y, 0), 6, smooth=20, ao=False)
    m.lathe(BRASS, [(0, z - 3.35), (0.36, z - 3.05), (0.36, z - 2.95)], (x, y, 0), 6, smooth=20, ao=False)
    m.lathe(BRASS, [(0.62, z - 2.15), (0.5, z - 1.9), (0.08, z - 1.6)], (x, y, 0), 6, smooth=20, ao=False)
    if gala:  # the banner of the town on its pier, over the heads (board 02 VIEWS, arrival)
        m.box(BRASS, (-6, FRONT - 1.35, 10.35), (2.7, 0.16, 0.16), ao=False)
        pennant(m, (-6, FRONT - 1.05, 10.3), 2.3, 5.9, 0, off=0.3, wave=0.12, bar=False)
        for i in range(2):  # a little blossom at the foot of the cornice
            wisteria(m, (1.2 - i * 4.6, -0.55, TOP + 0.05), (4.4 - i * 4.6, -0.55, TOP + 0.05), 2.4, 1.0, 1.0, seed=11 + i, green=0.45)
    if green:
        # a trough on the parapet, full of blossom that spills over the arch
        m.box(TRIM, (0, 0.75, TOP + 0.45), (9.4, 1.7, 0.9), skip="d")
        m.box(BRASS, (0, 0.75, TOP + 0.62), (9.5, 1.8, 0.14), skip="tdb", ao=False)
        for i in range(4):
            bloom(m, (-3.5 + i * 2.35, 0.45, TOP + 0.8), (1.5, 1.2, 1.5), 8, 7, 1.0, 0.95, HYDRANGEA, seed=3 + i * 5, lift=-0.15)
        wisteria(m, (-4.7, -0.5, TOP + 0.7), (0.4, -0.5, TOP + 0.7), 4.6, 1.3, 1.25, seed=8, green=1)
        wisteria(m, (0.6, -0.55, TOP + 0.7), (4.6, -0.55, TOP + 0.7), 3.6, 1.2, 1.2, seed=4, green=0.3)
    solid(m, (-6, FRONT, SPRING / 2), (2.3, 2.3, SPRING))
    solid(m, (-6, BACK, SPRING / 2), (1.9, 1.9, SPRING))
    solid(m, (-1.25, 5, (CLEAR + TOP) / 2), (12, 10.6, TOP - CLEAR))
    for y, d in ((FRONT, 1.7), (BACK, 1.1)):  # the haunches of the arches
        solid(m, (-6, y, (SPRING + CLEAR) / 2 + 0.6), (4.4, d, CLEAR - SPRING - 1.2))
    m.save(reach=9)

    def simple(f):  # the arches on the street; of the row behind only the piers, which one sees through them
        for y, w in ((FRONT, 1.9), (BACK, 1.5)):
            f.box(STONE, (-6, y, SPRING / 2), (w, w, SPRING), skip="td" if y == FRONT else "tdb")
        y, w = FRONT, 1.9
        v = [(-6, SPRING), (-4.6, SPRING), (-3.4, 9.2), (0, 10.1), (3.4, 9.2), (4.6, SPRING), (6, SPRING), (6, CLEAR), (-6, CLEAR)]
        f.mesh(STONE, [(x, y - w * 0.4, z) for x, z in v], [(0, 1, 2, 8), (2, 3, 7, 8), (3, 4, 7), (4, 5, 6, 7)])
        f.box(TRIM, (-1.25, 5, (CLEAR + TOP) / 2), (12, 10.9, TOP - CLEAR), skip="lr")
        if green:
            for i, c in enumerate(("#7fae58", "#d79ad0", "#86b45e", "#c08fdd")):
                f.tint(f.ball("Paint", (-3.6 + i * 2.4, 0, TOP + 0.6), 1, 5, 4, (1.6, 1.1, 1.3)), lambda p: c)
            f.tint(f.mesh("Paint", [(-4.6, -0.6, TOP), (4.6, -0.6, TOP), (3, -0.7, 10.2), (0, -0.7, 11.0), (-3.4, -0.7, 9.6)], [(0, 4, 3, 2, 1)], ao=False), lambda p: "#6d9c54")
    far(name, simple)


def lane_end():
    """Closes a row: stands where the next pier would be (x = the middle of the last bay + 6)."""
    m = Model("LaneEnd")
    lane_piers(m, 0)
    lane_rib(m, 0)
    for y, d in ((FRONT, 1.7), (BACK, 1.1)):
        m.box(STONE, (0.35, y, (SPRING + CLEAR) / 2), (0.75, d, CLEAR - SPRING), skip="ltd")
    m.box(STONE, (0, 5, (CLEAR + TOP) / 2), (2.5, 9.7, TOP - CLEAR), skip="lrfb")
    way = [(-1.25, 0.15, CLEAR), (0.9, 0.15, CLEAR), (0.9, 9.85, CLEAR), (-1.25, 9.85, CLEAR)]
    strip(m, STONE, way, [(0, 0), (0, 0.72)])
    strip(m, BRASS, way, [(0, 0.12), (0.14, 0.12), (0.14, 0.36), (0, 0.36)], ao=False)
    strip(m, TRIM, way, [(0, 0.72), (0.42, 0.92), (0.62, 0.95), (0.62, 1.45), (0.5, 1.6), (0, 1.6)])
    solid(m, (0, FRONT, SPRING / 2), (2.3, 2.3, SPRING))
    solid(m, (0, BACK, SPRING / 2), (1.9, 1.9, SPRING))
    solid(m, (0.1, 5, (CLEAR + TOP) / 2), (2.7, 10.6, TOP - CLEAR))
    m.save(reach=9)

    def simple(f):
        for y, w in ((FRONT, 1.9), (BACK, 1.5)):
            f.box(STONE, (0, y, CLEAR / 2), (w, w * 0.9, CLEAR), skip="td")
        f.box(TRIM, (0.1, 5, (CLEAR + TOP) / 2), (2.8, 10.9, TOP - CLEAR), skip="l")
    far("LaneEnd", simple)


def lane_sheet():
    row = [("LaneBayGreen" if i in (1, 4) else "LaneBayBanner" if i == 2 else "LaneBay", stand(i * 12)) for i in range(5)] + [("LaneEnd", stand(54))]
    show("LaneSheet", row, [((-22, -30, 9), (16, 4, 6), 28), ((-12, 5.2, 5), (30, 5.2, 5.5), 22)], [(10, -5, 0), (20, 5, 0), (32, -7, 0)], floor=True)
    show("LaneFar", [(n + ".far", f) for n, f in row], [((-22, -30, 9), (16, 4, 6), 28)], [(10, -5, 0)], floor=True)


# --- the viaduct ------------------------------------------------------------------------------------------------------------------

def viaduct():
    """One arch, 24 long and 34 wide, with half a pier at each end; the pier stands on two legs with an arch between them."""
    m = Model("ViaductBay")
    clear, spring, foot, y1 = 9.5, -14.0, -70.0, 16.2
    m.arch_wall(STONE, (0, 0, spring), 24, -1.6 - spring, clear, 0, y1 * 2, "round", 0, 12, rise=9.8)
    for yaw in (0, 180):
        m.sweep_arch(TRIM, (0, 0, spring), clear, 0.05, [(-0.05, y1 - 0.1), (-0.05, y1 + 0.45), (1.5, y1 + 0.45), (1.7, y1 - 0.1)], "round", yaw, 12, 9.8, caps=False)
        f = Matrix.Rotation(math.radians(yaw), 4, "Z")
        cube(m, TRIM, f @ Matrix.Translation((0, -y1 - 0.4, -3.6)), (1.7, 1.2, 3.4), skip="bt")
        # the edge of the deck: corbels, a line of brass, a bold cornice
        for i in range(8):
            cube(m, TRIM, f @ Matrix.Translation((-10.5 + i * 3, -y1 - 0.5, -2.1)), (0.9, 1.1, 1.0), skip="bt")
        way = [f @ Vector((-12, -y1, 0)), f @ Vector((12, -y1, 0))]
        strip(m, BRASS, way, [(0, -1.6), (1.15, -1.6), (1.15, -1.25)], ao=False)
        strip(m, TRIM, way, [(1.15, -1.25), (1.3, -1.25), (1.8, -0.7), (1.8, 0), (0, 0)])
    m.box(STONE, (0, 0, -0.3), (24, y1 * 2, 0.6), skip="dlrfb")
    for s in (-1, 1):  # half piers, two legs each
        for t in (-1, 1):
            w, d = 2.5, 9.0
            cy = t * (y1 - d / 2)
            m.box(TRIM, (s * (12 - (w + 0.8) / 2), cy, spring - 0.5), (w + 0.8, d + 1.2, 1.5))
            m.box(BRASS, (s * (12 - (w + 0.3) / 2), cy, spring - 1.6), (w + 0.3, d + 0.6, 0.7), skip="td", ao=False)
            v = []
            for z, k, e in ((spring - 1.2, w, d), (-52.0, w + 0.4, d + 0.6), (-54.0, w + 1.5, d + 2.2), (-56.0, w + 1.5, d + 2.2), (foot, w + 2.4, d + 4.0)):
                v += [(s * 12, cy - e / 2, z), (s * (12 - k), cy - e / 2, z), (s * (12 - k), cy + e / 2, z), (s * 12, cy + e / 2, z)]
            faces = []
            for i in range(4):
                a, b = i * 4, i * 4 + 4
                faces += [(a + q, a + (q + 1) % 4, b + (q + 1) % 4, b + q) for q in range(4)]
            m.mesh(STONE, v, faces if s > 0 else [q[::-1] for q in faces])
        # the arch between the legs
        pts = [(y, z) for y, z in m.arch_points(y1 - 9.0, 0, "round", 8, 6.6)][1:-1]
        x0, n = s * 9.7, len(pts)
        v = [(x0, y, spring - 9 + z) for y, z in pts] + [(x0, y, spring) for y, z in pts] + [(s * 12, y, spring - 9 + z) for y, z in pts]
        faces = []
        for i in range(n - 1):
            faces += [(i, i + 1, n + i + 1, n + i), (i, 2 * n + i, 2 * n + i + 1, i + 1)]
        m.mesh(STONE, v, faces if s < 0 else [q[::-1] for q in faces], smooth=30)
    wisteria(m, (-10.5, -y1 - 1.8, 0), (-4, -y1 - 1.8, 0), 8, 2.1, 1.9, seed=5, green=1)
    wisteria(m, (7, -y1 - 1.8, 0), (11, -y1 - 1.8, 0), 5.5, 1.9, 1.9, seed=9, green=0.6)
    wisteria(m, (-2, y1 + 1.8, 0), (-9, y1 + 1.8, 0), 7, 2.2, 1.9, yaw=180, seed=2, green=1)
    solid(m, (0, 0, -1.6), (24, 34.6, 3.2))
    for s in (-1, 1):
        for t in (-1, 1):
            solid(m, (s * 10.6, t * (y1 - 4.5), -38), (3.0, 10, 48))
            solid(m, (s * 9.9, t * (y1 - 4.5), -62), (4.4, 12, 16))
        solid(m, (s * 10.4, 0, -11), (3.4, 32.4, 12))
        solid(m, (s * 6.6, 0, -6.0), (5.0, 32.4, 4))
    m.save(reach=16, ground=None)

    def simple(f):
        v = [(-12, spring), (-9.5, spring), (-7, -7), (0, -4.2), (7, -7), (9.5, spring), (12, spring), (12, 0), (-12, 0)]
        for y, flip in ((-17, 0), (17, 1)):
            q = [(8, 0, 1), (8, 1, 2), (8, 2, 3), (8, 3, 7), (3, 4, 7), (4, 5, 7), (5, 6, 7)]
            f.mesh(STONE, [(x, y, z) for x, z in v], [c[::-1] for c in q] if flip else q)
        f.mesh(STONE, [(x, y, z) for x, z in v[1:6] for y in (-17, 17)], [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(4)])
        for s in (-1, 1):
            for t in (-1, 1):
                x0, x1, c = s * 12, s * 9.3, t * 12
                q = [(i, i + 1, i + 5, i + 4) for i in range(3)]
                f.mesh(STONE, [(x0, c - 5, spring), (x1, c - 5, spring), (x1, c + 5, spring), (x0, c + 5, spring), (x0, c - 6.5, -70), (x1 - s * 1.6, c - 6.5, -70), (x1 - s * 1.6, c + 6.5, -70), (x0, c + 6.5, -70)],
                       [k[::-1] for k in q] if s > 0 else q)
        f.box(TRIM, (0, 0, -0.8), (24, 35.6, 1.6), skip="lrd")
    far("ViaductBay", simple, ground=None)


def viaduct_sheet():
    row = [("ViaductBay", stand(i * 24, 0, 70)) for i in range(4)]
    show("ViaductSheet", row, [((-50, -90, 40), (28, 0, 42), 26), ((14, -44, 62), (22, 0, 60), 24)], [(20, -10, 70)], floor=True)
    show("ViaductFar", [("ViaductBay.far", f) for _, f in row], [((-50, -90, 40), (28, 0, 42), 26)], [(20, -10, 70)], floor=True)


if __name__ == "__main__":
    main({"LaneBay": lambda: lane_bay("LaneBay"), "LaneBayGreen": lambda: lane_bay("LaneBayGreen", True), "LaneBayBanner": lambda: lane_bay("LaneBayBanner", gala=True), "LaneEnd": lane_end, "ViaductBay": viaduct},
         {"LaneSheet": lane_sheet, "ViaductSheet": viaduct_sheet})
