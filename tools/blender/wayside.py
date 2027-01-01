"""wayside: what makes a walk over the island worth it (board GT-P03-POI-01): the stones that project an orbit, what they stand on, the
mast of the riggers, the spyglass, the closed gate of the sky routes, and the signposts of the squares.
`blend.sh wayside [OrbitStone ...]`. Words are written by the game on the plates that are left free here (UptownSigns); the light over a
stone is drawn by the client (StoneLook)."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

NAVY, NAVY_DARK, NAVY_LIGHT = "#2c4a7c", "#223c68", "#41669e"
TOP = 3.7  # of a stone: where the light leaves it


def over(matrix, m, first):
    """Turns everything made since `first`, its collision boxes too."""
    grouped(m, matrix, first)


def star(m, matrix, r, lift=0.03, points=8, material=BRASS, slim=0.16):
    """A compass star, flat, long and short points in turn."""
    v, f = [(0, 0, lift)], []
    for i in range(points * 2):
        a = TAU * i / (points * 2)
        k = (r if i % 4 == 0 else r * 0.58) if i % 2 == 0 else r * slim
        v.append((math.cos(a) * k, math.sin(a) * k, lift * 0.4))
    n = points * 2
    f = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)]
    o = m.mesh(material, v, f, ao=False)
    o.data.transform(matrix)


def pedestal(m):
    """Eight sides of ivory on a plinth, a field of navy with the golden star on four of them, a dish of light on top."""
    m.lathe(TRIM, [(1.95, 0), (1.95, 0.32), (1.75, 0.5)], (0, 0, 0), 8, smooth=20)
    m.lathe(BRASS, [(1.62, 0.46), (1.66, 0.62), (1.5, 0.74)], (0, 0, 0), 8, smooth=20, ao=False)
    m.lathe(STONE, [(1.5, 0.7), (1.18, 2.5), (1.16, 2.7)], (0, 0, 0), 8, smooth=20)
    m.lathe(TRIM, [(1.16, 2.66), (1.5, 2.86), (1.86, 3.16), (1.9, 3.4)], (0, 0, 0), 8, smooth=20)
    m.lathe("Paint", [(1.88, 3.4), (1.5, 3.52)], (0, 0, 0), 8, smooth=20, colour=NAVY, ao=False)
    m.lathe(BRASS, [(1.96, 3.34), (1.98, 3.5), (1.84, 3.54)], (0, 0, 0), 8, smooth=20, ao=False)
    m.lathe(BRASS, [(1.52, 3.5), (1.44, 3.66), (1.26, 3.66), (1.22, 3.5)], (0, 0, 0), 20, smooth=30, ao=False)
    m.lathe("GlowTeal", [(1.24, 3.52), (0.8, 3.6), (0, 3.64)], (0, 0, 0), 20, smooth=60, ao=False)
    for i in range(4):  # on the flats: 22.5 from the first corner
        q = around(90 * i - 90 + 22.5, 1.28, 1.62) @ Matrix.Rotation(math.radians(-10), 4, "X")
        o = m.mesh("Paint", [q @ Vector(p) for p in ((-0.46, -0.05, -0.68), (0.46, -0.05, -0.68), (0.4, -0.05, 0.62), (-0.4, -0.05, 0.62))], [(0, 1, 2, 3)], colour=NAVY, ao=False)
        star(m, q @ Matrix.Translation((0, -0.07, 0)) @ Matrix.Rotation(math.radians(90), 4, "X") @ Matrix.Rotation(math.radians(90), 4, "Z"), 0.44)


def stone():
    m = Model("OrbitStone")
    pedestal(m)
    o = m.lathe(STONE, [(1.7, -3.5), (1.9, 0.05)], (0, 0, 0), 8, smooth=20)  # its foot, where the ground falls away
    m.solid(0, 1.8, 0, 3.0, 3.6, 3.0)
    m.save(ground=0.0, reach=5, preview=[((5, -11, 6), (0, 0, 2), 30)])


def stone_under():
    """The one on the ceiling of the gallery: it stands upright for whoever falls UP. Its foot is at 0, it hangs to -3.6."""
    m = Model("OrbitStoneUnder")
    pedestal(m)
    band(m, 3.0, [("Paint", [(0.55, 0.0), (0.55, 0.06), (-1.2, 0.06)]), (BRASS, [(0.55, 0.04), (0.55, 0.12), (0.3, 0.12), (0.3, 0.05)])], circle(32), ao=False)
    over(Matrix.Rotation(math.pi, 4, "Y"), m, 0)
    m.solid(0, -1.8, 0, 3.0, 3.6, 3.0)
    m.save(ground=None, ao=0.3, reach=5, preview=[((5, -11, -6), (0, 0, -2), 30)])


def echo():
    """The orbit a stone projects: three hoops with a world on each, around a small star. Origin in its middle, 1.9 to its edge."""
    m = Model("OrbitEcho")
    for r, lean, towards, moon in ((1.9, 20, 30, 40), (1.42, 62, 150, 200), (0.98, 38, 265, 310)):
        q = tilt((0, 0, 0), lean, towards)
        band(m, r, [("GlowOwn", [(0.035, -0.035), (0.035, 0.035), (-0.035, 0.035), (-0.035, -0.035), (0.035, -0.035)])], circle(40), ao=False, matrix=q)
        m.ball("GlowOwn", tuple(q @ polar(r, moon)), 0.17, 8, 6, ao=False)
    s, l = 0.2, 0.52
    v = [(l, 0, 0), (0, l, 0), (-l, 0, 0), (0, -l, 0), (0, 0, l * 1.2), (0, 0, -l * 1.2)]
    m.mesh("GlowOwn", v, [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (1, 0, 5), (2, 1, 5), (3, 2, 5), (0, 3, 5)], ao=False)
    m.save(ground=None, ao=0.0, reach=1, preview=[((3, -8, 3), (0, 0, 0), 32)])


def hoop():
    """An orbit that was read, around the old star map: one thin hoop of radius 1 with its world. The client stretches it."""
    m = Model("OrbitHoop")
    band(m, 1.0, [("GlowOwn", [(0.016, -0.016), (0.016, 0.016), (-0.016, 0.016), (-0.016, -0.016), (0.016, -0.016)])], circle(44), ao=False)
    m.ball("GlowOwn", (1, 0, 0), 0.075, 8, 6, ao=False)
    m.save(ground=None, ao=0.0, reach=1, preview=[((2, -4, 2), (0, 0, 0), 32)])


def page(m):
    """An open book on a slender foot (GT-M03-S06.1, six of them): who has found one of them reads the page of that quarter."""
    m.lathe(STONE, [(0.95, 0.0), (0.95, 0.22), (0.8, 0.3)], (0, 0, 0), 10, smooth=20)
    m.lathe(TRIM, [(0.8, 0.3), (0.52, 0.42), (0.3, 0.7), (0.24, 1.5), (0.26, 2.2), (0.44, 2.5)], (0, 0, 0), 10, smooth=50)
    for z, r in ((0.34, 0.66), (1.5, 0.3), (2.44, 0.46)):
        m.lathe(BRASS, [(r - 0.06, z - 0.06), (r + 0.05, z), (r - 0.06, z + 0.06)], (0, 0, 0), 10, smooth=40, ao=False)
    lie = Matrix.Translation((0, 0, 2.82)) @ Matrix.Rotation(math.radians(24), 4, "X")  # towards whoever stands at its front (-y)
    cube(m, BRASS, lie, (2.5, 1.62, 0.1), "")
    cube(m, "WoodDark", lie @ Matrix.Translation((0, 0, 0.09)), (2.36, 1.5, 0.1), "d")
    for s in (-1, 1):  # two leaves that swell towards the fold
        n, v, f = 6, [], []
        for i in range(n + 1):
            t = i / n
            x, z = s * (0.03 + 1.08 * t), 0.15 + 0.17 * math.sin(math.pi * (0.16 + 0.84 * t)) * (1 - 0.35 * t)
            v += [tuple(lie @ Vector((x, -0.68, z))), tuple(lie @ Vector((x, 0.68, z)))]
        for i in range(n):
            q = (i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1)
            f.append(q if s > 0 else q[::-1])
        m.mesh("Ivory", v, f, ao=False)
        for k in range(5):  # its lines
            y = 0.44 - k * 0.2
            a, b = lie @ Vector((s * 0.2, y, 0.335)), lie @ Vector((s * (0.92 if k < 4 else 0.6), y, 0.285))
            rod(m, tuple(a), tuple(b), 0.018, 3, "IronDark")
    band(m, 0.36, [("GlowTeal", [(0.035, -0.035), (0.035, 0.035), (-0.035, 0.035), (-0.035, -0.035), (0.035, -0.035)])], circle(24), ao=False, matrix=lie @ Matrix.Translation((0, 1.14, 0.5)) @ Matrix.Rotation(math.radians(58), 4, "X"))
    m.ball("GlowTeal", tuple(lie @ Vector((0, 1.14, 0.5))), 0.13, 8, 6, ao=False)
    rod(m, tuple(lie @ Vector((0, 0.78, 0.0))), tuple(lie @ Vector((0, 1.1, 0.16))), 0.05, 5)


def find_stand():
    m = Model("FindStand")
    page(m)
    m.solid(0, 1.5, 0, 1.7, 3.0, 1.5)
    m.save(ground=0.0, reach=4, preview=[((3.2, -6.5, 5), (0, 0, 2), 30)])


def find_stand_under():
    m = Model("FindStandUnder")
    page(m)
    over(Matrix.Rotation(math.pi, 4, "Y"), m, 0)
    m.solid(0, -1.5, 0, 1.7, 3.0, 1.5)
    m.save(ground=None, ao=0.3, reach=4, preview=[((3.2, -6.5, -5), (0, 0, -2), 30)])


def paved(m, r, top):
    m.lathe("MarblePaving", [(r, top), (r * 0.72, top)], (0, 0, 0), 32)
    m.lathe("Paint", [(r * 0.72, top), (r * 0.6, top)], (0, 0, 0), 32, ao=False, colour=NAVY)
    m.lathe("MarblePaving", [(r * 0.6, top), (0, top)], (0, 0, 0), 32)
    for k in (0.72, 0.6):
        band(m, r * k, [(BRASS, [(0.06, 0.01), (0.06, 0.04), (-0.06, 0.04), (-0.06, 0.01)])], circle(32), at=(0, 0, top), ao=False)
    star(m, Matrix.Translation((0, 0, top)) @ Matrix.Rotation(math.radians(90), 4, "Z"), r * 0.56, 0.05)


def round_():
    """A small terrace for a lookout on a meadow: one step up, and deep enough for a slope."""
    m = Model("StoneRound")
    r, top = 6.0, 0.3
    m.lathe(STONE, [(5.0, -5.5), (5.6, -1.4), (5.7, -0.5)], (0, 0, 0), 28, smooth=40)
    m.lathe(TRIM, [(5.7, -0.55), (6.15, -0.4), (6.15, 0.1), (6.0, top)], (0, 0, 0), 28, smooth=30)
    m.lathe(BRASS, [(5.72, -0.95), (5.86, -0.85), (5.72, -0.72)], (0, 0, 0), 28, smooth=40, ao=False)
    paved(m, r, top)
    solid_drum(m, r, -5.0, top, boxes=4)
    m.save(ground=0.0, reach=6, preview=[((8, -18, 11), (0, 0, 0), 34)])


def nest(m, z):
    """A round look-out that sits on something: a cup of ivory with ribs of brass, a floor 5.8 across its half, a slender rail."""
    first = len(m.objects)
    m.lathe(STONE, [(0.8, -6.4), (1.2, -5.8), (2.0, -3.9), (3.9, -1.9), (5.3, -1.0)], (0, 0, 0), 24, smooth=40)
    m.lathe(TRIM, [(5.3, -1.05), (5.9, -0.85), (5.95, -0.2), (5.75, 0)], (0, 0, 0), 28, smooth=30)
    m.lathe(BRASS, [(5.36, -1.25), (5.56, -1.15), (5.4, -0.98)], (0, 0, 0), 28, smooth=40, ao=False)
    for i in range(10):
        p = [polar(q[0] + 0.05, 36 * i, q[1]) for q in ((1.2, -5.8), (2.0, -3.9), (3.9, -1.9), (5.3, -1.0))]
        for a, b in zip(p, p[1:]):
            m.cylinder(BRASS, a, b, 0.11, sides=5, caps=False, ao=False)
    m.ball(BRASS, (0, 0, -6.5), 0.9, 10, 6, ao=False)
    paved(m, 5.75, 0)
    for i in range(12):
        m.cylinder(BRASS, polar(5.5, 30 * i + 15, 0), polar(5.5, 30 * i + 15, 2.3), 0.08, 0.06, 5, caps=False, ao=False)
    for h, t in ((2.3, 0.1), (1.2, 0.05)):
        band(m, 5.5, [(BRASS, [(t, -t), (t, t), (-t, t), (-t, -t), (t, -t)])], circle(36), at=(0, 0, h), ao=False)
    over(Matrix.Translation((0, 0, z)), m, first)
    solid_drum(m, 5.8, z - 1.4, z, boxes=4)
    solid_drum(m, 3.0, z - 4.4, z - 1.4, boxes=2)


def perch():
    """The look-out on a roof: the same cup, its origin on the floor of it."""
    m = Model("StonePerch")
    nest(m, 0)
    m.save(ground=None, reach=6, preview=[((12, -22, 9), (0, 0, -1), 32), ((5, -14, -12), (0, 0, -3), 32)])


def mast():
    """Riggers' Rest has a mast of its own, 32 to the floor of its look-out: a deck half way, one yard with its canvas rolled up, stays."""
    m = Model("RiggerMast")
    half, top = 17.0, 32.0
    m.lathe(STONE, [(3.4, -6), (3.4, 0.9), (3.0, 1.3), (2.4, 1.5)], (0, 0, 0), 12, smooth=30)
    m.lathe(BRASS, [(3.44, 0.86), (3.5, 1.06), (3.1, 1.3)], (0, 0, 0), 12, smooth=30, ao=False)
    m.cylinder("WoodDark", (0, 0, 1.2), (0, 0, half), 1.15, 0.95, 12)
    m.cylinder("WoodDark", (0, 0, half), (0, 0, top - 5.6), 0.9, 0.72, 12)
    for z, r in ((2.0, 1.3), (6.5, 1.22), (11, 1.15), (15, 1.1), (20, 0.98), (25, 0.9)):
        m.lathe(BRASS, [(r - 0.12, z - 0.35), (r, z - 0.2), (r, z + 0.2), (r - 0.12, z + 0.35)], (0, 0, 0), 12, smooth=30, ao=False)
    # the deck half way
    for i in range(8):
        a, b = polar(1.0, 45 * i, half - 5.0), polar(6.2, 45 * i, half - 0.9)
        m.cylinder("WoodDark", a, b, 0.2, 0.16, 6, ao=False)
    m.lathe("WoodDark", [(1.0, half - 0.9), (6.9, half - 0.9)], (0, 0, 0), 24)
    m.lathe(TRIM, [(6.9, half - 0.95), (7.25, half - 0.8), (7.25, half - 0.1), (7.1, half)], (0, 0, 0), 28, smooth=30)
    m.lathe(BRASS, [(7.24, half - 0.62), (7.36, half - 0.5), (7.24, half - 0.38)], (0, 0, 0), 28, smooth=30, ao=False)
    m.lathe("MarblePaving", [(7.1, half), (4.2, half)], (0, 0, 0), 28)
    m.lathe("Paint", [(4.2, half), (3.3, half)], (0, 0, 0), 28, ao=False, colour=NAVY)
    m.lathe("MarblePaving", [(3.3, half), (0.9, half)], (0, 0, 0), 28)
    for i in range(4):  # two arrows of brass in the floor of it: on, upwards
        for s in (-1, 1):
            cube(m, BRASS, around(90 * i + 45, 5.6, half + 0.02) @ Matrix.Rotation(math.radians(45 * s), 4, "Z") @ Matrix.Translation((0.32 * s, 0, 0)), (0.95, 0.18, 0.04), skip="d", ao=False)
    # two rounds of wood between the deck and the look-out, each a jump above the last
    for a, r, z in ((90, 6.0, half + 5), (140, 8.6, half + 10)):
        x, y, _ = polar(r, a)
        m.lathe("WoodDark", [(0.3, z - 0.95), (1.5, z - 0.75), (2.15, z - 0.35)], (x, y, 0), 16, smooth=30)
        m.lathe(BRASS, [(2.14, z - 0.36), (2.26, z - 0.2), (2.2, z)], (x, y, 0), 16, smooth=30, ao=False)
        m.lathe("WoodLight", [(2.2, z), (0, z)], (x, y, 0), 16)
        m.cylinder("WoodDark", polar(0.7, a, z - 4.6), polar(r - 0.3, a, z - 0.8), 0.26, 0.2, 7, ao=False)
        m.cylinder("WoodDark", polar(0.6, a, z - 0.8), polar(r - 1.4, a, z - 0.6), 0.16, 0.16, 6, ao=False)
        solid_drum(m, 2.2, z - 0.8, z, at=(x, y), boxes=2)
    # the yard and its canvas
    z = 22.5
    m.cylinder("WoodDark", (-9.5, -1.15, z), (9.5, -1.15, z), 0.34, 0.34, 8, ao=False)
    for s in (-1, 1):
        m.ball(BRASS, (s * 9.6, -1.15, z), 0.45, 8, 6, ao=False)
        for i in range(5):
            x0, x1 = s * (1.3 + i * 1.6), s * (1.3 + (i + 1) * 1.6)
            o = m.cylinder("Paint", (min(x0, x1), -1.35, z - 0.62), (max(x0, x1), -1.35, z - 0.62), 0.62, 0.62, 9, caps=False, ao=False)
            m.tint(o, lambda p, i=i: "#2a7f8a" if i % 2 else "#efe6d0")
            m.lathe(BRASS, [(0.66, -0.09), (0.7, 0), (0.66, 0.09)], (0, 0, 0), 9, ao=False).data.transform(Matrix.Translation((x1, -1.35, z - 0.62)) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
    # stays down to four feet of stone
    for i in range(4):
        a = 45 + 90 * i
        rod(m, polar(1.0, a, top - 6.5), polar(7.1, a, half + 0.1), 0.05)
        rod(m, polar(7.1, a, half - 0.6), polar(12.5, a, 0.9), 0.06)
        m.lathe(STONE, [(0.95, -5), (0.95, 0.5), (0.6, 0.9), (0, 1.0)], tuple(polar(12.5, a)), 8, smooth=20)
    for s in (-1, 1):
        rod(m, (s * 9.3, -1.15, z), (s * 1.0, -0.4, top - 5.0), 0.05)
    pennant(m, (0, -1.02, 14.6), 2.1, 5.0, 0, off=0.35, both=False)
    nest(m, top)
    solid_drum(m, 3.3, -6, 1.2, boxes=2)
    solid_drum(m, 7.2, half - 1.0, half, boxes=4)
    m.solid(0, 9, 0, 2.0, 16, 2.0)
    m.solid(0, 22.5, 0, 1.7, 10, 1.7)
    m.save(ground=0.0, reach=9, preview=[((26, -46, 24), (0, 0, 18), 34), ((9, -20, 42), (0, 0, 29), 34)])


def spyglass():
    """A glass on three legs for whoever looks out. It looks along -y and a little up."""
    m = Model("SkyScope")
    for a in (90, 210, 330):
        m.cylinder("WoodDark", polar(1.35, a, -0.3), (0, 0, 3.3), 0.13, 0.1, 6, ao=False)
        m.lathe(BRASS, [(0.17, -0.3), (0.17, 0.25)], tuple(polar(1.35, a)), 6, ao=False)
    m.lathe(BRASS, [(0.34, 3.0), (0.4, 3.3), (0.22, 3.7), (0.2, 4.1)], (0, 0, 0), 10, smooth=40, ao=False)
    first = len(m.objects)
    m.lathe("Paint", [(0.42, -1.6), (0.42, 1.0)], (0, 0, 0), 14, smooth=40, colour=NAVY)
    m.lathe(BRASS, [(0.44, 0.9), (0.52, 1.0), (0.52, 1.25), (0.4, 1.3), (0.38, 2.4), (0.5, 2.5), (0.5, 2.75), (0.4, 2.78)], (0, 0, 0), 14, smooth=30, ao=False)
    m.lathe("GlassBelow", [(0.42, 2.62), (0, 2.68)], (0, 0, 0), 14, ao=False)
    m.lathe(BRASS, [(0, -2.5), (0.22, -2.5), (0.24, -2.1), (0.16, -2.0), (0.16, -1.7), (0.48, -1.62), (0.48, -1.4), (0.43, -1.36)], (0, 0, 0), 14, smooth=30, ao=False)
    grouped(m, Matrix.Translation((0, 0, 4.3)) @ Matrix.Rotation(math.radians(78), 4, "X"), first)
    m.solid(0, 2.0, 0, 1.4, 4.4, 1.4)
    m.save(ground=0.0, reach=4, preview=[((6, -7, 5), (0, 0, 3), 32)])


def gate():
    """Two posts, two chains and a lock: no ship sails from here yet. 15 across; the plate for the words looks to +y, back to the deck."""
    m = Model("ShipGate")
    for s in (-1, 1):
        x = s * 6.9
        m.box(STONE, (x, 0, 2.3), (1.3, 1.3, 4.6), bevel=0.1)
        m.box(TRIM, (x, 0, 4.75), (1.7, 1.7, 0.4), bevel=0.08)
        m.box(BRASS, (x, 0, 4.48), (1.45, 1.45, 0.16), ao=False)
        m.lathe(BRASS, [(0.5, 4.9), (0.3, 5.1), (0.24, 5.3)], (x, 0, 0), 10, smooth=40, ao=False)
        m.ball("LampLit", (x, 0, 5.75), 0.5, 10, 7, ao=False)
        star(m, place((x, 0.67, 2.6), 180) @ Matrix.Rotation(math.radians(90), 4, "X") @ Matrix.Rotation(math.radians(90), 4, "Z"), 0.5)
        m.solid(x, 2.5, 0, 1.3, 5.0, 1.3)
    for z, dip in ((3.9, 0.55), (1.6, 0.5)):  # links, by turns upright and flat
        n = 24
        for i in range(n):
            t = (i + 0.5) / n
            x = -6.2 + 12.4 * t
            o = m.lathe(BRASS, [(0.3, -0.07), (0.3, 0.07), (0.17, 0.07), (0.17, -0.07)], (0, 0, 0), 6, smooth=40, ao=False)
            o.data.transform(Matrix.Translation((x, 0, z - dip * (1 - (2 * t - 1) ** 2))) @ Matrix.Rotation(math.radians(90 if i % 2 else 0), 4, "X") @ Matrix.Diagonal((1.35, 0.8, 1, 1)))
    m.box("Paint", (0, 0.05, 2.35), (4.6, 0.24, 2.1), bevel=0.05, colour=NAVY)
    for at, size in (((0, 0.05, 3.42), (4.9, 0.34, 0.16)), ((0, 0.05, 1.28), (4.9, 0.34, 0.16)), ((-2.37, 0.05, 2.35), (0.16, 0.34, 2.3)), ((2.37, 0.05, 2.35), (0.16, 0.34, 2.3))):
        m.box(BRASS, at, size, ao=False)
    # the lock hangs under it
    m.box(BRASS, (0, 0.05, 0.62), (0.95, 0.4, 0.8), bevel=0.08, ao=False)
    o = m.ring(BRASS, (0, 0.05, 1.02), 0.32, [(-0.07, -0.07), (0.07, -0.07), (0.07, 0.07), (-0.07, 0.07)], (0, -1, 0), 14, ao=False)
    m.solid(0, 2.0, 0, 12.6, 4.0, 0.5)
    m.save(ground=0.0, reach=6, preview=[((6, 18, 7), (0, 0, 2.5), 34)])


def post():
    """The signpost of a square: a pole of navy and brass, the orbit on top. Its arms are pieces of their own."""
    m = Model("WayPost")
    m.lathe(TRIM, [(1.15, -0.6), (1.15, 0.35), (0.95, 0.5)], (0, 0, 0), 8, smooth=20)
    m.lathe(BRASS, [(0.8, 0.46), (0.84, 0.62), (0.5, 0.8), (0.3, 1.3)], (0, 0, 0), 10, smooth=40, ao=False)
    m.cylinder("Paint", (0, 0, 1.0), (0, 0, 10.4), 0.22, 0.17, 8, ao=False, colour=NAVY)
    for z in (4.4, 10.3):
        m.lathe(BRASS, [(0.2, z - 0.2), (0.32, z - 0.05), (0.32, z + 0.05), (0.2, z + 0.2)], (0, 0, 0), 8, smooth=40, ao=False)
    orbit(m, (0, 0, 11.5), 0.95, 0.1, 0.2, 68, 30, 20)
    orbit(m, (0, 0, 11.5), 0.7, 0.08, 0.16, 40, 200, 16)
    m.ball("LampLit", (0, 0, 11.5), 0.4, 8, 6, ao=False)
    m.solid(0, 2.0, 0, 1.2, 5.0, 1.2)
    m.save(ground=0.0, reach=4, preview=[((6, -16, 8), (0, 0, 6), 34)])


def arm():
    """One arm of it: it points along +x, 6.3 from the pole to its tip, 1.1 high, the same from both sides."""
    m = Model("WayArm")
    x0, x1, x2, h, t = 0.25, 5.45, 6.3, 0.55, 0.13

    def leaf(grow, y, material, **kw):
        p = [(x0 - grow, -h - grow), (x1 + grow * 0.4, -h - grow), (x2 + grow * 1.5, 0), (x1 + grow * 0.4, h + grow), (x0 - grow, h + grow)]
        for s in (1, -1):
            v = [(x, -s * y, z) for x, z in p]
            m.mesh(material, v, [(0, 1, 2, 3, 4)] if s > 0 else [(4, 3, 2, 1, 0)], ao=False, **kw)
        return p
    p = leaf(0.09, t, BRASS)
    n = len(p)
    v = [(x, y, z) for x, z in p for y in (-t, t)]
    m.mesh(BRASS, v, [(i * 2, i * 2 + 1, (i + 1) % n * 2 + 1, (i + 1) % n * 2) for i in range(n)], ao=False)
    leaf(0.0, t + 0.02, "Paint", colour=NAVY)
    m.lathe(BRASS, [(0.3, -0.5), (0.36, -0.4), (0.36, 0.4), (0.3, 0.5)], (0, 0, 0), 8, smooth=40, ao=False)
    for s in (1, -1):  # a small star before the tip
        star(m, Matrix.Translation((5.45, -s * (t + 0.03), 0)) @ Matrix.Rotation(math.radians(90 * s), 4, "X"), 0.34, 0.02)
    m.save(ground=None, ao=0.0, reach=2, preview=[((4, -11, 1.5), (3, 0, 0), 32)])


if __name__ == "__main__":
    main({"OrbitStone": stone, "OrbitStoneUnder": stone_under, "OrbitEcho": echo, "OrbitHoop": hoop, "StoneRound": round_, "StonePerch": perch, "FindStand": find_stand, "FindStandUnder": find_stand_under, "RiggerMast": mast, "SkyScope": spyglass, "ShipGate": gate, "WayPost": post, "WayArm": arm})
