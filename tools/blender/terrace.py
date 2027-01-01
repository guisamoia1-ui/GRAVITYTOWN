"""terrace: what stands on the terrace of the training guardian (board GT-P03-BOSS-01): the easel that says who waits there, the strip in
the floor behind which nothing can touch anybody, the tower one rests on, and the two signs of the turning field that the client moves.
`blend.sh terrace [GuardianEasel ...]`. Words are written by the game on the plates that are left free here (UptownSigns)."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

NAVY, NAVY_DARK, NAVY_LIGHT = "#2c4a7c", "#223c68", "#41669e"  # lighter than on the board: it hangs in the shade of the covered walk


def easel():
    m = Model("GuardianEasel")
    for s in (-1, 1):
        m.cylinder("WoodDark", (s * 2.76, -0.12, -0.5), (s * 1.5, 0.22, 9.3), 0.2, 0.15, 7, ao=False)
        m.lathe(BRASS, [(0.3, 0), (0.3, 0.3), (0.2, 0.42)], (s * 2.7, -0.1, 0), 8, smooth=40, ao=False)
        m.ball(BRASS, (s * 1.48, 0.22, 9.4), 0.24, 7, 5, ao=False)
    m.cylinder("WoodDark", (0, 2.62, -0.5), (0, 0.4, 8.7), 0.18, 0.14, 6, ao=False)
    m.cylinder("WoodDark", (-1.75, 0.2, 8.3), (1.75, 0.2, 8.3), 0.14, sides=6, ao=False)
    m.box(BRASS, (0, -0.28, 2.02), (5.5, 0.56, 0.2))  # the ledge the board stands on
    w, z0, z1 = 2.55, 2.12, 8.1
    m.box("Paint", (0, -0.16, (z0 + z1) / 2), (2 * w, 0.22, z1 - z0), colour=NAVY_DARK)
    o = m.box("Paint", (0, -0.28, (z0 + z1) / 2), (2 * w - 0.5, 0.06, z1 - z0 - 0.5), skip="b", colour=NAVY, ao=False)
    m.tint(o, lambda p: mix(NAVY_DARK, NAVY_LIGHT, min(1, max(0, (p.z - z0) / (z1 - z0)))))
    for inset, t, y in ((0.0, 0.13, -0.3), (0.34, 0.05, -0.32)):  # two frames of brass
        a, b, c = w - inset - t, z0 + inset + t, z1 - inset - t
        for at, size in (((0, y, b), (2 * a + 2 * t, 0.1, 2 * t)), ((0, y, c), (2 * a + 2 * t, 0.1, 2 * t)), ((-a, y, (b + c) / 2), (2 * t, 0.1, c - b)), ((a, y, (b + c) / 2), (2 * t, 0.1, c - b))):
            m.box(BRASS, at, size, skip="b", ao=False)
    # the guardian itself in relief: four shells of ivory around its eye
    c = Vector((0, -0.34, 6.35))
    turn = Matrix.Translation(c) @ Matrix.Rotation(math.radians(90), 4, "X")
    for i in range(4):
        q = turn @ Matrix.Rotation(math.radians(45 + 90 * i), 4, "Z")
        o = m.lathe("Paint", [(1.28, 0), (1.18, 0.24), (0.96, 0.4), (0.68, 0.46), (0.62, 0.3)], (0, 0, 0), 7, arc=(-39, 39), smooth=60, colour="#efe7d3", ao=False)
        o.data.transform(q)
    o = m.lathe(BRASS, [(1.36, 0), (1.36, 0.1), (0.5, 0.2), (0.5, 0.42), (0.36, 0.46), (0.33, 0.34)], (0, 0, 0), 20, smooth=40, ao=False)
    o.data.transform(turn)
    o = m.lathe("GlowTeal", [(0.34, 0.36), (0.2, 0.46), (0, 0.48)], (0, 0, 0), 12, smooth=60, ao=False)
    o.data.transform(turn)
    # three arrows at the foot of it point the way in: it stands to the right of whoever comes
    for k in (-1, 0, 1):
        for s in (-1, 1):
            cube(m, BRASS, Matrix.Translation((k * 0.7, -0.33, 2.86)) @ Matrix.Rotation(math.radians(45 * s), 4, "Y") @ Matrix.Translation((0.16, 0, 0)), (0.42, 0.06, 0.1), skip="b", ao=False)
    m.solid(0, 4.6, 0.1, 5.2, 9.2, 0.7)
    m.save(ground=0.0, reach=6, preview=[((5, -13, 6), (0, 0, 4.6), 34), ((-6, 9, 7), (0, 0, 4.6), 34)])


def strip():
    """10 across, 1.8 deep, a hair above the floor. Its lines run along the way out of reach."""
    m = Model("SafeStrip")
    x, y, z = 5.0, 0.9, 0.07
    slab(m, "Paint", -x, x, -y, y, 0, z, skip="d", colour=NAVY)
    for s in (-1, 1):
        slab(m, BRASS, -x, x, s * (y - 0.1) - 0.1, s * (y - 0.1) + 0.1, z, z + 0.03, skip="d", ao=False)
        slab(m, BRASS, s * (x - 0.1) - 0.1, s * (x - 0.1) + 0.1, -y, y, z, z + 0.03, skip="d", ao=False)
        for k in range(3):  # arrows from both ends towards the words
            for t in (-1, 1):
                cube(m, BRASS, Matrix.Translation((s * (4.35 - k * 0.5), t * 0.24, z + 0.015)) @ Matrix.Rotation(math.radians(45 * s * t), 4, "Z"), (0.72, 0.15, 0.03), skip="d", ao=False)
    m.save(ground=None, ao=0.1, reach=2, preview=[((0, -14, 9), (0, 0, 0), 34)])


def tower():
    """A round platform on a slender tower, 15 up: what hunts on the terrace cannot reach it, and nobody strikes from it either."""
    m = Model("RestTower")
    top = 15.0
    line = [(3.2, -6), (3.2, 0.7), (2.9, 1.1), (2.55, 1.3), (2.3, 2.0)]
    m.lathe(STONE, line, (0, 0, 0), 16, smooth=30)
    m.lathe(BRASS, [(2.36, 2.0), (2.44, 2.2), (2.3, 2.4)], (0, 0, 0), 16, smooth=40, ao=False)
    m.lathe(STONE, [(2.2, 2.3), (1.95, 9.6)], (0, 0, 0), 16, smooth=40)
    for i in range(8):  # slender ribs with round arches between them
        a = 45 * i + 22.5
        m.cylinder(TRIM, polar(2.2, a, 2.3), polar(1.98, a, 9.7), 0.2, 0.17, 6, caps=False, ao=False)
    m.lathe(BRASS, [(2.1, 9.5), (2.3, 9.75), (2.14, 10.0)], (0, 0, 0), 16, smooth=40, ao=False)
    m.lathe(STONE, [(2.0, 9.9), (2.3, 11.0), (3.2, 12.3), (4.7, 13.4), (4.9, 13.6)], (0, 0, 0), 20, smooth=40)  # the cup that carries it
    for i in range(10):
        a = 36 * i
        p = [polar(2.05, a, 9.9), polar(2.45, a, 11.1), polar(3.35, a, 12.35), polar(4.85, a, 13.45)]
        for q, r in zip(p, p[1:]):
            m.cylinder(BRASS, q, r, 0.12, sides=5, caps=False, ao=False)
    m.lathe(TRIM, [(4.9, 13.5), (5.5, 13.7), (5.55, 14.35), (5.3, 14.6), (5.3, 14.85)], (0, 0, 0), 28, smooth=30)
    m.lathe(BRASS, [(5.3, 14.8), (5.42, 14.95), (5.3, 15.1), (5.02, 15.1), (4.98, top)], (0, 0, 0), 28, smooth=40, ao=False)
    m.lathe("MarblePaving", [(5.0, top), (3.1, top)], (0, 0, 0), 28)
    m.lathe("EnamelTeal", [(3.1, top), (2.5, top)], (0, 0, 0), 24, ao=False)
    m.lathe("MarblePaving", [(2.5, top), (0, top)], (0, 0, 0), 24)
    for i in range(8):  # eight small lights around the rim
        cube(m, "LampLit", around(45 * i, 5.56, 14.05), (0.7, 0.1, 0.3), skip="b", ao=False)
    for i in range(4):  # arrows of brass in the floor: down here one comes to rest
        for s in (-1, 1):
            cube(m, BRASS, around(90 * i + 45, 1.5, top + 0.02) @ Matrix.Rotation(math.radians(45 * s), 4, "Z") @ Matrix.Translation((0.28 * s, 0, 0)), (0.8, 0.16, 0.04), skip="d", ao=False)
    for a in (0, 180):
        pennant(m, polar(2.05, a - 90, 9.3), 1.9, 4.7, a, off=0.5, both=False)
    solid_drum(m, 2.3, -6, 13.0, boxes=2)
    solid_drum(m, 5.35, 13.6, top, boxes=4)
    m.save(ground=0.0, reach=8, preview=[((16, -24, 12), (0, 0, 8), 34), ((8, -12, 27), (0, 0, 14), 34)])


def field():
    """The circle on the floor when the field is about to turn: 12 from the middle to the line, flat."""
    m = Model("FieldRing")
    r = 12.0
    band(m, r, [(BRASS, [(0.62, 0), (0.62, 0.07), (0.42, 0.07)]), ("GlowOwn", [(0.42, 0.05), (-0.42, 0.05)]), (BRASS, [(-0.42, 0.07), (-0.62, 0.07), (-0.62, 0)])], circle(48), ao=False)
    band(m, r - 2.0, [("GlowOwn", [(0.09, 0.04), (-0.09, 0.04)])], circle(40), ao=False)
    for i in range(24):
        cube(m, "GlowOwn" if i % 3 else BRASS, around(15 * i, r - 1.35, 0.04), (0.2, 0.9 if i % 3 else 1.3, 0.04), skip="d", ao=False)
    m.save(ground=None, ao=0.0, reach=1, preview=[((0, -30, 24), (0, 0, 0), 34)])


def arrow():
    """One arrow of light that climbs: 2.4 wide, its tip up."""
    m = Model("FieldArrow")
    for z, w in ((0.0, 1.2), (-0.95, 0.85)):
        for s in (-1, 1):
            a, b = Vector((0, 0, z)), Vector((s * w, 0, z - w * 0.9))
            d = (b - a).normalized()
            cube(m, "GlowOwn", Matrix.Translation((a + b) / 2) @ Matrix.Rotation(-math.atan2(d.z, d.x), 4, "Y"), ((b - a).length + 0.12, 0.16, 0.3), ao=False)
    m.save(ground=None, ao=0.0, reach=1, preview=[((1.5, -7, 1), (0, 0, -0.7), 34)])


if __name__ == "__main__":
    main({"GuardianEasel": easel, "SafeStrip": strip, "RestTower": tower, "FieldRing": field, "FieldArrow": arrow})
