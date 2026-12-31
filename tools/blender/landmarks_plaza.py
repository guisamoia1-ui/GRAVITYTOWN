"""landmarks_plaza: what stands on the squares: the Orbit Fountain of the arrival (boards 03-KIT E, 04-LANDMARKS) and the statue of
a pioneer of gravity. `blend.sh landmarks_plaza [OrbitFountain Statue]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *


def blocks(n, joint=0.35):
    """Angles and shades of a kerb of n cut stones: a thin dark joint between them."""
    step, turns = 360 / n, []
    for i in range(n):
        turns += [i * step, i * step + joint, (i + 1) * step - joint]
    turns.append(360)

    def tone(a):
        k = a % step
        if k < 0.01 or step - k < 0.01:
            return 0.55
        return (1.0, 0.93, 0.97, 0.9)[int(a / step + 0.001) * 7 % 4]
    return turns, tone


def disc(m, material, r0, r1, z, n=40, **kw):
    """A flat ring that is seen from above."""
    if r0 <= 0:
        return m.lathe(material, [(r1, z), (0, z)], (0, 0, 0), n, **kw)
    return m.lathe(material, [(r1, z), (r0, z)], (0, 0, 0), n, **kw)


def tier(m, r, z0, z1, n=36, gold=True):
    """A drum of the fountain: foot moulding, wall, a lip that throws the water, and the inside of the bowl."""
    h = z1 - z0
    m.lathe(TRIM, [(r + 0.55, z0), (r + 0.55, z0 + 0.35), (r + 0.1, z0 + 0.65)], (0, 0, 0), n, smooth=30)
    m.lathe(STONE, [(r + 0.1, z0 + 0.65), (r, z0 + 0.7), (r, z1 - 0.95)], (0, 0, 0), n, smooth=30)
    m.lathe(TRIM, [(r, z1 - 0.95), (r + 0.35, z1 - 0.8), (r + 0.7, z1 - 0.35)], (0, 0, 0), n, smooth=40)
    m.lathe(BRASS if gold else TRIM, [(r + 0.7, z1 - 0.35), (r + 0.82, z1 - 0.2), (r + 0.7, z1), (r + 0.25, z1)], (0, 0, 0), n, smooth=50, ao=False)
    m.lathe(TRIM, [(r + 0.25, z1), (r - 0.45, z1 - 0.02), (r - 0.55, z1 - 0.5)], (0, 0, 0), n, smooth=30)


def curtain(m, r, top, bottom, spans, out=0.55):
    """Thin sheets of water that fall over a lip."""
    for a0, a1 in spans:
        n = max(3, round((a1 - a0) / 5.5))
        o = m.lathe("Fall", [(r + 0.2, top + 0.05), (r + out, top - 0.12), (r + out + 0.35, bottom)][::-1], (0, 0, 0), 360 / ((a1 - a0) / n), (a0, a1), smooth=60)
        m.tint(o, lambda p: ("#ffffff", "#8ed0e6", "#dff4fa", "#6fbfdc")[round(math.degrees(math.atan2(p.y, p.x)) * n / (a1 - a0)) % 4])


def orbit_fountain():
    m = Model("OrbitFountain")
    turns, tone = blocks(18)
    # the kerb: a broad ring of cut stone with a line of brass let into it
    band(m, 19, [(TRIM, [(0.0, 0), (0.0, 0.45), (-0.3, 0.6)]), (STONE, [(-0.3, 0.6), (-0.3, 1.45)]), (TRIM, [(-0.3, 1.45), (-0.02, 1.6), (-0.02, 1.95), (-0.25, 2.05), (-0.95, 2.05)])], turns, tone=tone, smooth=25)
    band(m, 18.05, [(BRASS, [(0, 2.1), (-0.3, 2.1)])], circle(48), ao=False)
    band(m, 17.75, [(TRIM, [(0, 2.05), (-1.25, 2.05)]), (STONE, [(-1.25, 2.05), (-1.25, 1.0)])], turns, tone=tone, smooth=25)
    disc(m, "Water", 13.9, 16.6, 1.5, 48)
    # the inner kerb of brass, a second water, and the four stones that clasp both (board E)
    band(m, 13.4, [(TRIM, [(0.55, 1.2), (0.55, 1.75)]), (BRASS, [(0.55, 1.75), (0.45, 2.0), (-0.45, 2.0), (-0.55, 1.75)]), (TRIM, [(-0.55, 1.75), (-0.55, 1.2)])], circle(48), smooth=40)
    disc(m, "Water", 11.0, 12.9, 1.5, 48)
    for i in range(4):
        f = around(45 + i * 90, 14.9)
        cube(m, TRIM, f @ Matrix.Translation((0, 0, 1.75)), (3.0, 4.4, 1.1), skip="d", bevel=0.16)
        cube(m, BRASS, f @ Matrix.Translation((0, 0, 2.33)), (2.0, 3.6, 0.1), skip="d", ao=False)
        cube(m, TRIM, f @ Matrix.Translation((0, 0, 2.4)), (1.4, 3.0, 0.1), skip="d", ao=False)
    # eight piers with warm lamps stand in the kerb; between them, in turn, beds of flowers
    for i in range(8):
        f = around(i * 45, 17.7)
        cube(m, STONE, f @ Matrix.Translation((0, 0, 1.35)), (2.5, 3.0, 2.7), skip="dt")
        cube(m, TRIM, f @ Matrix.Translation((0, 0, 0.3)), (2.9, 3.4, 0.6), skip="d")
        cube(m, TRIM, f @ Matrix.Translation((0, 0, 2.95)), (3.0, 3.5, 0.5), bevel=0.14)
        cube(m, BRASS, f @ Matrix.Translation((0, 0, 2.6)), (2.66, 3.16, 0.2), skip="td", ao=False)
        lamp_box(m, f @ Matrix.Translation((0, -1.5, 1.55)), 0.95, 1.15)
    for i in range(4):
        a = i * 90 + 22.5
        arc = [a - 15 + 30 * k / 5 for k in range(6)]
        band(m, 17.75, [(TRIM, [(0.75, 2.0), (0.8, 2.75), (0.5, 2.85), (0.45, 2.6)]), (TRIM, [(-0.75, 2.6), (-0.8, 2.85), (-1.05, 2.75), (-1.05, 1.5)])], arc)
        o = band(m, 17.75, [("Paint", [(0.5, 2.62), (-0.8, 2.62)])], arc, ao=False)[0]
        m.tint(o, lambda p: "#4a3a2c")
        flowers_ring(m, 17.6, 2.85, a - 15, a + 15, 6, HYDRANGEA if i % 2 else (BLUES + WHITES[:1]), seed=i * 7, wide=1.05, leaves=7, heads=5, head=0.78)
    # two drums, each with its bowl; the water falls from one to the next
    tier(m, 10.4, 1.0, 4.9, 34)
    disc(m, "Water", 6.4, 9.9, 4.62, 36)
    tier(m, 6.0, 4.4, 8.6, 26)
    disc(m, "Water", 1.4, 5.5, 8.3, 28)
    curtain(m, 10.95, 4.9, 1.5, [(a + 4, a + 38) for a in range(0, 360, 45)])
    curtain(m, 6.55, 8.6, 4.62, [(a + 5, a + 53) for a in range(0, 360, 60)])
    for i in range(8):  # ribs of brass on the lower drum show between the sheets
        cube(m, BRASS, around(i * 45 - 1, 10.45, 2.85), (0.9, 0.35, 2.5), skip="btd", ao=False)
    # foam where the water lands
    for r, z in ((11.55, 1.56), (7.15, 4.68)):
        o = disc(m, "Fall", r - 0.35, r + 0.55, z, 28)
    # the pedestal: a chalice of ivory and brass with four claws
    m.lathe(TRIM, [(2.7, 8.2), (2.7, 8.7), (2.1, 9.0), (1.45, 9.5), (1.2, 10.4)], (0, 0, 0), 20, smooth=50)
    m.lathe(BRASS, [(1.2, 10.4), (1.6, 10.55), (1.6, 10.9), (1.2, 11.05)], (0, 0, 0), 20, smooth=50, ao=False)
    m.lathe(TRIM, [(1.2, 11.05), (1.3, 12.2), (2.1, 13.2), (3.0, 13.7), (3.2, 14.05)], (0, 0, 0), 20, smooth=60)
    m.lathe(BRASS, [(3.2, 14.05), (3.35, 14.2), (3.2, 14.45), (2.7, 14.45), (0, 14.0)], (0, 0, 0), 20, smooth=50, ao=False)
    c = (0, 0, 18.6)
    # the sphere: clear glass, a star of light inside, thin lines of light on its shell
    m.ball("Glass", c, 4.5, 20, 12)
    v, f = [], []
    for i, (a, b) in enumerate(((0, 3.9), (45, 1.25), (90, 3.9), (135, 1.25), (180, 3.9), (225, 1.25), (270, 3.9), (315, 1.25))):
        v.append((math.cos(math.radians(a)) * b, math.sin(math.radians(a)) * b))
    for turn_ in (0, 90):
        pts = [Vector((x, 0, z)) for x, z in v] + [Vector((0, 0.8, 0)), Vector((0, -0.8, 0))]
        q = Matrix.Translation(c) @ Matrix.Rotation(math.radians(turn_), 4, "Z")
        m.mesh("GlowTeal", [q @ p for p in pts], [(i, (i + 1) % 8, 9) for i in range(8)] + [((i + 1) % 8, i, 8) for i in range(8)], ao=False)
    m.ball("GlowTeal", c, 1.7, 12, 8, ao=False)
    t = 0.09
    for lean, towards in ((90, 0), (90, 90), (0, 0)):
        band(m, 4.42, [("GlowTeal", [(t, -t), (t, t), (-t, 0), (t, -t)])], circle(28), matrix=tilt(c, lean, towards), ao=False)
    for i in range(4):
        q = around(45 + i * 90)
        pts = [q @ Vector((0, -r, z)) for r, z in ((2.7, 14.3), (3.6, 14.9), (4.0, 15.9), (4.35, 16.9))]
        m.sweep(BRASS, pts, [(-0.28, -0.12), (0.28, -0.12), (0.28, 0.16), (-0.28, 0.16)], up=q.to_3x3() @ Vector((0, 1, 0.4)), ao=False)
    # the three orbits, each with its small world
    for r, w, h, lean, towards, moon in ((8.05, 1.35, 1.7, 21, 205, 70), (7.7, 1.15, 1.6, 57, 340, 200), (7.25, 1.05, 1.5, 68, 95, 320)):
        orbit(m, c, r, w, h, lean, towards, 40, stone=IVORY)
        q = tilt(c, lean, towards) @ Matrix.Translation(polar(r, moon))
        m.ball(BRASS, tuple(q.to_translation()), 1.05, 10, 7, ao=False)
    solid_wall(m, 17.75, 2.6, 0, 2.05, n=16)
    solid_drum(m, 11.0, 0, 4.7)
    solid_drum(m, 6.6, 4.7, 8.5)
    solid(m, (0, 0, 11.2), (4.4, 4.4, 5.6), 45)
    solid(m, c, (7.6, 7.6, 7.8))
    for i in range(8):
        solid(m, polar(17.7, i * 45, 1.6), (3.4, 3.0, 3.2), i * 45)
    m.save(reach=9, ao=0.6, preview=[((-16, -44, 13), (0, 0, 10), 32), ((10, -27, 7), (0, -4, 9), 28)])

    def simple(f):
        f.lathe(STONE, [(19, 0), (19, 2.05), (16.6, 2.05), (16.6, 1.5)], (0, 0, 0), 24, smooth=30)
        f.lathe("Water", [(16.6, 1.5), (10.6, 1.5)], (0, 0, 0), 24)
        f.lathe("Fall", [(11.4, 1.5), (11.1, 4.9)], (0, 0, 0), 16, smooth=60)
        f.lathe("Water", [(11.1, 4.9), (6.8, 4.7)], (0, 0, 0), 16)
        f.lathe("Fall", [(6.9, 4.7), (6.7, 8.6)], (0, 0, 0), 12, smooth=60)
        f.lathe(STONE, [(6.7, 8.6), (2, 8.6), (1.3, 10.5), (3.2, 13.5), (0, 13.5)], (0, 0, 0), 12, smooth=40)
        f.tint(f.ball("Paint", c, 4.4, 12, 8), lambda p: "#9fdfe6")
        for r, lean, towards in ((8.05, 21, 205), (7.7, 57, 340), (7.25, 68, 95)):
            band(f, r, [(BRASS, [(0.6, -0.75), (0.6, 0.75)]), (STONE, [(0.6, 0.75), (-0.6, 0.75), (-0.6, -0.75), (0.6, -0.75)])], circle(20), matrix=tilt(c, lean, towards))
    far("OrbitFountain", simple, preview=[((-16, -60, 18), (0, 0, 10), 32)])


if __name__ == "__main__":
    main({"OrbitFountain": orbit_fountain})
