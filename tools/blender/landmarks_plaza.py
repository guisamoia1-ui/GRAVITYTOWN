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
    # a low drum with its bowl. All of it stays under the eyes of who arrives: the palace, the Heart and the tower of the globe
    # are seen over it (board GT-S061-V02, ARRIVAL; camera C01)
    tier(m, 8.6, 1.0, 3.6, 34)
    disc(m, "Water", 1.4, 8.1, 3.35, 32)
    curtain(m, 9.15, 3.6, 1.5, [(a + 4, a + 38) for a in range(0, 360, 45)])
    for i in range(8):  # ribs of brass on the drum show between the sheets
        cube(m, BRASS, around(i * 45 - 1, 8.65, 2.25), (0.9, 0.35, 1.6), skip="btd", ao=False)
    o = disc(m, "Fall", 9.4, 10.4, 1.56, 28)  # foam where the water lands
    # the pedestal: a chalice of ivory and brass with four claws
    m.lathe(TRIM, [(2.9, 3.2), (2.9, 3.6), (2.2, 3.8), (1.6, 4.1), (1.5, 4.4), (2.2, 4.9)], (0, 0, 0), 20, smooth=50)
    m.lathe(BRASS, [(2.2, 4.9), (2.45, 5.0), (2.3, 5.25), (0, 5.0)], (0, 0, 0), 20, smooth=50, ao=False)
    c = (0, 0, 6.9)
    # the sphere: clear glass, a star of light inside
    m.ball("Glass", c, 2.5, 18, 10)
    v = [(math.cos(math.radians(a)) * b, math.sin(math.radians(a)) * b) for a, b in ((0, 2.2), (45, 0.75), (90, 2.2), (135, 0.75), (180, 2.2), (225, 0.75), (270, 2.2), (315, 0.75))]
    for turn_ in (0, 90):
        pts = [Vector((x, 0, z)) for x, z in v] + [Vector((0, 0.5, 0)), Vector((0, -0.5, 0))]
        q = Matrix.Translation(c) @ Matrix.Rotation(math.radians(turn_), 4, "Z")
        m.mesh("GlowTeal", [q @ p for p in pts], [(i, (i + 1) % 8, 9) for i in range(8)] + [((i + 1) % 8, i, 8) for i in range(8)], ao=False)
    m.ball("GlowTeal", c, 1.15, 12, 8, ao=False)
    for i in range(4):
        q = around(45 + i * 90)
        m.sweep(BRASS, [q @ Vector((0, -r, z)) for r, z in ((1.9, 5.1), (2.35, 5.5), (2.55, 6.2), (2.6, 7.0))], [(-0.2, -0.1), (0.2, -0.1), (0.2, 0.12), (-0.2, 0.12)], up=q.to_3x3() @ Vector((0, 1, 0.4)), ao=False)
    # one broad orbit with its two small worlds, and a slender one
    for r, w, h, lean, towards, moons in ((7.0, 1.15, 1.25, 11, 100, (40, 205)), (5.1, 0.5, 0.6, 15, 290, (330,))):
        orbit(m, c, r, w, h, lean, towards, 40, stone=IVORY)
        for moon in moons:
            m.ball(BRASS, tilt(c, lean, towards) @ polar(r, moon), 0.9 if r > 6 else 0.5, 10, 7, ao=False)
    solid_wall(m, 17.75, 2.6, 0, 2.05, n=16)
    solid_drum(m, 9.2, 0, 3.5)
    solid(m, (0, 0, 5.6), (5.0, 5.0, 6.4))
    for i in range(8):
        solid(m, polar(17.7, i * 45, 1.6), (3.4, 3.0, 3.2), i * 45)
    m.save(reach=9, ao=0.6, preview=[((-16, -44, 13), (0, 0, 10), 32), ((10, -27, 7), (0, -4, 9), 28)])

    def simple(f):
        f.lathe(STONE, [(19, 0), (19, 2.05), (16.6, 2.05), (16.6, 1.5)], (0, 0, 0), 24, smooth=30)
        f.lathe("Water", [(16.6, 1.5), (9, 1.5)], (0, 0, 0), 24)
        f.lathe("Fall", [(9.7, 1.5), (9.3, 3.6)], (0, 0, 0), 16, smooth=60)
        f.lathe("Water", [(9.3, 3.6), (2, 3.4)], (0, 0, 0), 16)
        f.lathe(STONE, [(2.9, 3.4), (1.5, 4.2), (2.4, 5.1), (0, 5.1)], (0, 0, 0), 10, smooth=40)
        f.tint(f.ball("Paint", c, 2.4, 10, 7), lambda p: "#9fdfe6")
        band(f, 7.0, [(BRASS, [(0.55, -0.6), (0.55, 0.6)]), (STONE, [(0.55, 0.6), (-0.55, 0.6), (-0.55, -0.6), (0.55, -0.6)])], circle(20), matrix=tilt(c, 11, 100))
    far("OrbitFountain", simple, preview=[((-16, -60, 18), (0, 0, 10), 32)])


if __name__ == "__main__":
    main({"OrbitFountain": orbit_fountain})
