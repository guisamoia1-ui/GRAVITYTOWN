"""GT_B03_REEF_LEVIATHAN: a reef that breathes. It sleeps curled up as a crescent of coral with a waterfall inside; then
the water runs the other way, an eye opens behind it, and the whole reef unrolls and swims."""
import math

import numpy as np

from ..beast import gem
from ..forge import arr, basis, curve, euler, join, lerp, noise, rgb, smoothstep, unit
from ..motion import Clip, Rig, both, m_euler, merge, stand
from ..reef import coral, fan, looks as reef_looks, shell, sponge, strip, table
from ..wings import Flyer, along

SEED = 303
REACH = 9.0
LEGS = {
    "F_L": dict(hip="FLeg1_L", knee="FLeg2_L", ankle="FFoot_L", pole=(0.9, -0.5, 0.5)), "F_R": dict(hip="FLeg1_R", knee="FLeg2_R", ankle="FFoot_R", pole=(-0.9, -0.5, 0.5)),
    "B_L": dict(hip="BLeg1_L", knee="BLeg2_L", ankle="BFoot_L", pole=(0.9, -0.5, 0.5)), "B_R": dict(hip="BLeg1_R", knee="BLeg2_R", ankle="BFoot_R", pole=(-0.9, -0.5, 0.5)),
}
# along the body: y, half width, half height, height of the middle
BODY = arr([(-68, 9, 8, 61), (-60, 16, 15, 60), (-50, 23.5, 21, 58.5), (-34, 29, 25, 58), (-10, 30, 25.5, 59), (14, 27, 23, 57), (34, 21.5, 19, 52.5), (50, 16.5, 15, 46), (66, 13, 12, 39), (82, 10.5, 10, 35.5), (96, 8.3, 8, 38.5), (107, 6.4, 6.2, 47), (116, 4.6, 4.5, 57), (122, 3.2, 3.2, 64)])
SPINE = [("Head", -999), ("Neck", -66), ("Chest", -54), ("Torso", -30), ("Pelvis", -4), ("Tail1", 44), ("Tail2", 60), ("Tail3", 76), ("Tail4", 92), ("Tail5", 106), ("Fluke", 117)]


def looks():
    return reef_looks(15.0, 0.05)


def section(y):
    c = [np.interp(y, _LINE[:, 0], _LINE[:, i]) for i in (1, 2, 3)]
    return c


_LINE = curve(BODY[:, [0, 1, 2]], 5)
_LINE = np.concatenate([_LINE, curve(BODY[:, [0, 3, 3]], 5)[:, 1:2]], axis=1)


def surf(y, a, lift=0.0):
    """A point of the hide: `y` along the body, `a` in degrees (0 is the left side, 90 the back), and how far above it."""
    w, h, z = section(y)
    dz = (section(y + 1)[2] - section(y - 1)[2]) / 2
    n = unit((0, 1, dz))
    q = math.radians(a)
    up = arr((0, -n[2], n[1]))
    p = arr((0, y, z)) + arr((1, 0, 0)) * math.cos(q) * w + up * math.sin(q) * h
    o = unit(arr((1, 0, 0)) * math.cos(q) / w + up * math.sin(q) / h)
    return p + o * lift


def out(y, a):
    return unit(surf(y, a, 1.0) - surf(y, a, 0.0))


def owner(y):
    return [n for n, b in SPINE if y >= b][-1]


def build(c):
    k = c.k
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", (0, 26, 55))
    J("Torso", "Pelvis", (0, -4, 58))
    J("Chest", "Torso", (0, -30, 58))
    J("Neck", "Chest", (0, -54, 59))
    J("Head", "Neck", (0, -66, 60))
    J("Jaw", "Head", (0, -69, 55))
    last = "Pelvis"
    for n, y in SPINE[5:]:
        J(n, last, (0, y, section(y)[2]))
        last = n
    for s, x in ((1, "_L"), (-1, "_R")):
        J("Fluke1" + x, "Fluke", (s * 3, 121, 63))
        J("Fluke2" + x, "Fluke1" + x, (s * 15, 131, 74))
        J("Fin1" + x, "Chest", (s * 24, -46, 62))
        J("Fin2" + x, "Fin1" + x, (s * 38, -54, 57))
        J("Fin3" + x, "Fin2" + x, (s * 45, -62, 46))
        J("Fin4" + x, "Fin3" + x, (s * 53, -72, 26))
        J("FLeg1" + x, "Chest", (s * 24, -20, 50))
        J("FLeg2" + x, "FLeg1" + x, (s * 42, -25, 38))
        J("FFoot" + x, "FLeg2" + x, (s * 41, -20, 15))
        J("BLeg1" + x, "Pelvis", (s * 19, 28, 46))
        J("BLeg2" + x, "BLeg1" + x, (s * 36, 23, 36))
        J("BFoot" + x, "BLeg2" + x, (s * 35, 30, 14))

    # ---- the hide: one skin from the neck to the fluke, with the folds of a worm
    rows, sides = k.n(74, 20), k.n(22, 8)
    ys = np.linspace(-67, 121.5, rows + 1)
    v, f = [], []
    for i, y in enumerate(ys):
        for j in range(sides):
            a = 360 * j / sides
            fold = 0.0 if k.lod == 2 else -1.0 * (i % 3 == 0) * (1 if math.sin(math.radians(a)) < 0.5 else 0.3) * section(y)[0] / 26
            v.append(surf(y, a, fold * 1.5))
    for i in range(rows):
        for j in range(sides):
            a, b = i * sides + j, i * sides + (j + 1) % sides
            f.append((a, b, b + sides, a + sides))
    f += [tuple(range(sides)), tuple(reversed(range(rows * sides, (rows + 1) * sides)))]
    from ..forge import Chunk
    skin = Chunk(v, f, angle=50).outward()
    c.add("Pelvis", "Hide", along(skin, lambda p: p[1], SPINE, 9))

    # ---- the breast: folded plates that meet in a keel, light between them
    for i in range(7):
        y0 = -63 + 8.6 * i
        for s in (1, -1):
            fit = lambda t, y0=y0, s=s: (y0 + 15 * t ** 1.3, -90 + s * (4 + (76 if i < 5 else 62) * t))
            look = "Coral" if i in (0, 1, 4) else "Reef"
            j = owner(y0 + 4)
            c.add(j, look, strip(k, surf, fit, 4.3 if i else 3.6, 1.7, 1.5, 10, 2, 1.5))
            if i < 6:
                glow = lambda t, y0=y0, s=s: (y0 + 4.3 + 15 * lerp(0.2, 0.92, t) ** 1.3, -90 + s * (4 + 74 * lerp(0.2, 0.92, t)))
                c.add(j, "Glow", strip(k, surf, glow, 1.9, 1.5, 1.2, 9, 1), part="core")
    keel = [surf(y, -90, 2.6) for y in np.linspace(-66, -6, 8)]
    c.add("Chest", "Coral", k.tube(keel, [1.2, 2.6, 3.2, 3.2, 3.0, 2.6, 2.0, 0.6], 6, squash=0.9))
    # veins of light along the flanks and the tail
    for s in (1, -1):
        for y0, y1, a0, a1 in ((-22, 16, -28, 4), (-2, 40, -44, -16), (28, 62, -24, 8), (50, 80, -50, -18), (68, 97, -14, 14), (88, 114, -40, -8)):
            n = 3 if y0 < 30 else 2
            path = lambda t, y0=y0, y1=y1, a0=a0, a1=a1, n=n: (lerp(y0, y1, t), (lambda a: a if s > 0 else 180 - a)(lerp(a0, a1, t) + 9 * math.sin(t * math.pi * n)))
            line = [surf(*path(t), 0.1) for t in np.linspace(0, 1, k.n(16, 5))]
            r = 0.75 * section((y0 + y1) / 2)[0] / 22 + 0.28
            vein = k.tube(line, np.linspace(0.5, 1, len(line)) * r * np.sin(np.linspace(0.35, 2.9, len(line))), 4, smooth=False)
            c.add("Pelvis", "Glow", along(vein, lambda p: p[1], SPINE, 9), part="seam", until=1)

    # ---- the reef on its back: shells that overlap like tiles, ivory at the border, blue and green above
    def tiles(y, angles, length, half, lift, look, drop=0.0, thick=0.13, dome=0.3, lobes=5, until=2):
        for i, a in enumerate(angles):
            p = surf(y + k.u(-1.4, 1.4) + abs(a - 90) * 0.03, a, 1.6 + k.u(0, 1.2))
            o = out(y, a)
            d = unit(surf(y + 4, a) - surf(y - 4, a) + arr((0, 0, drop)))
            g = math.radians(lift + k.u(-4, 4))
            up = o * math.cos(g) - d * math.sin(g)
            fwd = d * math.cos(g) + o * math.sin(g)
            l = look(i, a) if callable(look) else look
            z = k.u(0.88, 1.15)
            c.add(owner(y), l, shell(k, length * z, half * z, dome, thick, 24, 0.075, lobes).turn(basis(fwd, up)).move(p), until=until)

    mix = ["Lapis", "Reef", "Coral", "Lapis", "Coral", "Reef", "Lapis"]
    for i, y in enumerate((-47, -34, -21, -8, 5, 18, 31)):
        half = 9.2 * section(y)[0] / 29 + 1.4
        shift = 7 if i % 2 else 0
        tiles(y, [90 - 62 + shift, 90 - 42 + shift, 90 - 21 + shift, 90 + shift * 0.3, 90 + 21 - shift, 90 + 42 - shift, 90 + 62 - shift], 21, half, 15, lambda q, a, i=i: mix[(q * 2 + i * 3) % 7])
        for a in (6, 174):
            tiles(y + 2, [a], 23, half * 1.18, 12, "Coral", -0.12, 0.16)
    for i, y in enumerate((42, 51, 60, 69, 78, 87, 96, 104, 111)):
        w = section(y)[0]
        tiles(y, [90 - 48, 90 + 48, 90 - 16, 90 + 16] if i < 5 else [90 - 30, 90 + 30], 12 + w * 0.5, w * 0.62, 20, lambda q, a, i=i: ("Coral", "Coral", "Lapis", "Reef")[(q + i) % 4] if i < 5 else ("Coral", "Lapis")[(q + i) % 2])
    for i, y in enumerate((-26, -12, 2, 16, 30, 43, 55, 67, 79, 90, 100, 109)):  # the crest
        w = section(y)[0]
        tiles(y, [90], 11 + w * 0.42, 2.2 + w * 0.2, 46, "Lapis" if i % 3 else "Coral", 0, 0.18, 0.5, 3, until=1)

    def grow(j, kind, y, a, size, r=None, look="Coral", lean=0.0, levels=3, until=2, **kw):
        p, o = surf(y, a, 2.0), out(y, a)
        d = unit(o + arr((0, lean, 0.25)))
        if kind == "coral":
            c.add(j, look, coral(k, p, d, size, (r or size * 0.062) * 1.3, levels, unit((0.25 * (1 if a < 90 else -1), -1, 0.1)), **kw), until=until)
        elif kind == "table":
            c.add(j, look, table(k, p + o * size * 0.45, d, size), until=until)
        else:
            c.add(j, look, sponge(k, p, d, size), until=until)

    # antlers of ivory on the shoulders, blue and green between them
    for s in (1, -1):
        q = lambda a: a if s > 0 else 180 - a
        grow("Chest", "coral", -36, q(50), 30, 2.1, lean=-0.35, spread=38, sides=7)
        grow("Chest", "coral", -44, q(28), 20, 1.5, "Lapis", -0.3)
        grow("Torso", "coral", -14, q(42), 27, 1.8, "Coral", 0.1)
        grow("Chest", "table", -46, q(64), 8.5, None, "Reef")
        grow("Torso", "table", -24, q(66), 9.5, None, "Reef")
        grow("Torso", "table", -26, q(24), 7.5, None, "Rose")
        grow("Pelvis", "coral", 10, q(56), 18, 1.35, "Reef", 0.2)
        grow("Pelvis", "table", 6, q(30), 7.5, None, "Lapis")
        grow("Pelvis", "coral", 28, q(44), 14, 1.1, "Rose", 0.3)
        grow("Tail1", "coral", 50, q(60), 11, 0.95, "Coral", 0.4, 2)
        grow("Tail2", "table", 62, q(62), 5.0, None, "Reef", until=1)
        grow("Tail2", "coral", 70, q(50), 9.5, 0.8, "Reef", 0.4, 2, until=1)
        grow("Tail4", "coral", 94, q(60), 7.5, 0.65, "Coral", 0.4, 2, until=1)
        grow("Chest", "sponge", -32, q(74), 7, None, "Rose", until=1)
        grow("Pelvis", "sponge", 20, q(72), 6, None, "Rose", until=1)
    grow("Chest", "coral", -30, 90, 24, 1.7, "Lapis", -0.1)
    grow("Torso", "coral", -4, 96, 21, 1.5, "Reef", 0.1)
    grow("Pelvis", "coral", 20, 86, 16, 1.2, "Lapis", 0.2)
    grow("Tail1", "coral", 56, 90, 10, 0.9, "Lapis", 0.4, 2, until=1)
    grow("Tail3", "coral", 82, 92, 8, 0.7, "Lapis", 0.4, 2, until=1)

    # ---- the head: small, far back under a hood of shell
    o = arr((0, -66, 60))
    c.add("Neck", "Deep", k.ring(17.5, [(-4, -4), (2.5, -2), (3.5, 2), (-4, 4)], sides=24).move((0, -59, 60)))
    skull = gem(k, [(o + (0, 6, 0), 11.5, 10.5), (o + (0, -5, 2), 12.5, 10), (o + (0, -15, 0.5), 10, 7.6), (o + (0, -25, -3), 6.2, 4.6), (o + (0, -30, -5.5), 2.8, 2.4)], 10, 0.5)
    c.add("Head", "Hide", skull)
    jaw = gem(k, [(o + (0, 1, -7), 9.5, 4.2), (o + (0, -12, -8.5), 8.4, 3.6), (o + (0, -23, -9.5), 5, 2.6), (o + (0, -27.5, -9.6), 2, 1.5)], 8, 0.4)
    c.add("Jaw", "Deep", jaw)
    for s in (1, -1):
        c.add("Jaw", "Coral", k.blade([o + (s * 9.5, 1, -8), o + (s * 8.4, -12, -9.5), o + (s * 4.6, -24, -10.5), o + (s * 1.0, -29.5, -10)], [2.6, 2.8, 2.2, 0.5], 0.55, 6, up=(s, 0, 0.3)))
        brow = shell(k, 23, 6.4, 0.45, 0.24, 30, 0.05, 3, 6, 6, 50)
        c.add("Head", "Coral", brow.turn(basis((s * 0.12, -1, -0.14), (s * 0.55, 0.05, 0.8))).move(o + (s * 6.4, 4.0, 12.0)))
        cheek = shell(k, 19, 5.0, 0.3, 0.18, 20, 0.08, 4, 5, 6, 55)
        c.add("Head", "Reef", cheek.turn(basis((s * 0.42, 1, 0.12), (s, -0.4, 0.1))).move(o + (s * 9.4, -8, -3.4)))
        ridge = shell(k, 15, 4.2, 0.35, 0.2, 18, 0.05, 3, 5, 5, 50)
        c.add("Head", "Lapis", ridge.turn(basis((s * 0.5, 1, 0.5), (s * 0.5, -0.6, 0.8))).move(o + (s * 6.2, -4, 9.5)))
        # the eye: an almond, three quarters forward, with a dark rim
        e = o + arr((s * 10.4, -12.5, 2.2))
        m = basis(unit((s * 0.82, -0.66, 0.10)), (0, 0, 1))
        rim = [(-6.2, 0.6), (-2.6, 3.0), (2.4, 2.6), (6.6, -0.9), (2.4, -3.3), (-3.0, -2.5)]
        flip = -s
        c.add("Head", "Deep", k.stone([e + m @ arr((x * flip * 1.25, t, z * 1.35)) for x, z in rim for t in (-2.5, 0.35)], 0.15))
        c.add("Head", "Glow", k.stone([e + m @ arr((x * flip, t, z)) for x, z in rim for t in (-1, 0.95)], 0.12), part="eye")
        c.add("Head", "Deep", k.stone([e + m @ arr((x * flip, t, z)) for x, z in ((0.3, 2.9), (1.5, 0.0), (0.5, -3.0), (-0.7, 0.0)) for t in (0, 1.25)], 0), until=1)
        c.add("Head", "Coral", k.blade([o + (s * 11.6, -3, -4.6), o + (s * 9.6, -14, -5.0), o + (s * 5.6, -24, -6.6), o + (s * 1.6, -31, -8.0)], [1.4, 2.4, 2.2, 0.8], 0.5, 6, up=(s, 0, 0.3)))
        for h, (b, e, w) in enumerate((((7.5, -9, 11), (17, 14, 21), 3.0), ((11.0, -5, 7.5), (21, 12, 9), 2.4))):  # crests that sweep back
            b, e = o + arr(b) * (s, 1, 1), o + arr(e) * (s, 1, 1)
            c.add("Head", "Coral" if h == 0 else "Lapis", k.blade([b, lerp(b, e, 0.5) + (s * 1.8, 0, 1.4), e], [w, w * 0.8, 0.15], 0.5, 6, up=(s * 0.4, 0, 1)))
        for i in range(3):  # whiskers of coral behind the jaw
            b = o + arr((s * (9.5 - i), -1 + 4 * i, -8.5 - i))
            c.add("Head", "Rose", coral(k, b, (s * 0.8, 0.9, -0.25), 9 - i, 0.75, 2, (0, 0, 1)), until=1)
    helm = shell(k, 37, 9.6, 0.42, 0.18, 14, 0.05, 3, 8, 8, 44)
    c.add("Head", "Coral", helm.turn(basis((0, -1, -0.40), (0, -0.4, 1))).move(o + (0, 4, 13.6)))
    c.add("Head", "Coral", gem(k, [(o + (0, -24, -1.8), 4.6, 2.8), (o + (0, -30, -4.6), 3.4, 2.8), (o + (0, -33.5, -9.5), 1.0, 1.2)], 7, 0.3))
    c.add("Head", "Coral", coral(k, o + (0, 1, 10), (0, 0.5, 1), 13, 0.95, 2, (0, -1, 0)), until=1)
    # the hood: a fan of great shells that close over the eyes like the lid of a clam, and a dark lining
    lining = []
    m_, n_ = k.n(4, 2), k.n(16, 8)
    for i in range(m_ + 1):
        t, row = i / m_, []
        for j in range(n_ + 1):
            q = 2 * j / n_ - 1
            a = math.radians(90 + 108 * q)
            row.append((math.cos(a) * lerp(29, 26.5, t), lerp(-44, -72 + 13 * q * q, t), 59 + math.sin(a) * lerp(25.5, 21, t)))
        lining.append(row)
    ln = k.sheet(arr(lining), 1.2, 60)
    ln.uv = None
    c.add("Neck", "Deep", ln)
    for a, l, h, look, lift in ((-4, 25, 11, "Coral", 0), (184, 25, 11, "Coral", 0), (30, 30, 12.5, "Coral", 0.6), (150, 30, 12.5, "Coral", 0.6), (62, 34, 13.5, "Coral", 1.4), (118, 34, 13.5, "Coral", 1.4), (90, 38, 13.5, "Coral", 2.6)):
        r = math.radians(a)
        n = arr((math.cos(r), 0, math.sin(r)))
        p = arr((math.cos(r) * 29, -47, 59 + math.sin(r) * 26)) + n * (2.2 + lift)
        d = unit(arr((-n[0] * 0.10, -1, -n[2] * 0.12 - 0.04)))
        c.add("Neck", look, shell(k, l, h, 0.32, 0.20, 16, 0.10, 5, 6, 9, 66).turn(basis(d, n + arr((0, -0.05, 0)))).move(p))
    for a, l, h, look in ((90, 22, 9, "Coral"), (58, 20, 8.5, "Reef"), (122, 20, 8.5, "Reef"), (30, 19, 8, "Coral"), (150, 19, 8, "Coral")):
        r = math.radians(a)
        p = arr((math.cos(r) * 31, -66, 59 + math.sin(r) * 30))
        c.add("Neck", look, shell(k, l, h, 0.3, 0.15, 20, 0.08).turn(basis((math.cos(r) * 0.35, 1, math.sin(r) * 0.35), (math.cos(r), -0.3, math.sin(r)))).move(p))
    for s in (1, -1):
        c.add("Neck", "Coral", coral(k, (s * 20, -58, 84), (s * 0.55, -0.35, 1), 22, 1.6, 3, (0, -1, 0)))
        c.add("Neck", "Lapis", table(k, (s * 9, -62, 92), (s * 0.3, -0.3, 1), 6.5), until=1)

    # ---- four legs of a crab, in armour full of holes
    def leg(s, x, a, b, d, scale):
        A, B, D = c.at(a + x), c.at(b + x), c.at(d + x)
        c.add(a + x, "Deep", k.ball(9.5 * scale, 12, A))
        c.add(a + x, "Hide", gem(k, [(A, 8.5 * scale, 9 * scale), (lerp(A, B, 0.5), 9 * scale, 9 * scale), (B, 7 * scale, 7 * scale)], 9, 0.5))
        c.add(b + x, "Deep", k.ball(7.6 * scale, 12, B), k.ring(7.9 * scale, [(-1, -1.6), (1, -1.2), (1, 1.2), (-1, 1.6)], sides=18).turn(basis(unit(D - B), (s, 0, 0))).move(B))
        c.add(b + x, "Hide", gem(k, [(B, 7 * scale, 7 * scale), (lerp(B, D, 0.5), 8 * scale, 8 * scale), (D, 8.4 * scale, 8.4 * scale)], 9, 0.5))
        outer = unit((s, -0.25, 0.55))
        for q, (t, l, h) in enumerate(((0.0, 23, 11), (0.5, 20, 10))):  # shoulder plates
            p = lerp(A, B, t) + outer * 8 * scale
            c.add(a + x, "Coral", shell(k, l * scale, h * scale, 0.5, 0.18, 46, 0.09, 4).turn(basis(unit(B - A + arr((0, 0, -3))), outer)).move(p - unit(B - A) * 5))
        for q, (an, l, h) in enumerate(((-90 + s * 34, 24, 9.5), (-90 + s * 104, 25, 9), (-90 - s * 40, 21, 8), (90, 20, 8))):  # greaves
            r = math.radians(an)
            n = arr((math.cos(r), math.sin(r), 0.12))
            c.add(b + x, "Coral", shell(k, l * scale, h * scale, 0.45, 0.2, 10, 0.1, 4).turn(basis((n[0] * 0.24, n[1] * 0.24, -1), n)).move(B + n * 6.0 * scale + (0, 0, 3.5)))
        c.add(b + x, "Coral", k.rock((13 * scale, 13 * scale, 8 * scale), 0.6, 16, B + outer * 5))
        # foot: a wreath of blunt dark hooves under a skirt
        top = D[2]
        c.add(d + x, "Deep", gem(k, [(D + (0, 0, 3), 8.6 * scale, 8.6 * scale), (D + (0, 0, -6), 10.4 * scale, 10.4 * scale), (D + (0, 0, -top + 1), 9 * scale, 9 * scale)], 10, 0.5, up=(0, 1, 0)))
        for i in range(6):
            g = math.radians(-90 + (i - 2.5) * 44)
            n = arr((math.cos(g), math.sin(g), 0))
            hoof = gem(k, [(D + n * 6 * scale + (0, 0, -3), 3.6, 3.2), (D + n * 11.5 * scale + (0, 0, -top + 5.5), 4.3, 4.3), (D + n * 14.5 * scale + (0, 0, -top + 1.6), 3.2, 1.6)], 7, 0.4)
            hoof.v[:, 2] = np.maximum(hoof.v[:, 2], 0)
            c.add(d + x, "Deep", hoof)
        for i in range(5):
            g = math.radians(-90 + (i - 2) * 66 + 14)
            n = arr((math.cos(g), math.sin(g), 0.3))
            c.add(d + x, "Coral", shell(k, 12 * scale, 7 * scale, 0.4, 0.2, 16, 0.12, 4, 4, 6).turn(basis((n[0] * 0.5, n[1] * 0.5, -1), n)).move(D + n * 6.5 * scale + (0, 0, 3)))
        c.add(a + x, "Reef", table(k, lerp(A, B, 0.45) + (s * 2, -3, 12 * scale), (s * 0.5, -0.3, 1), 5.5), until=1)
        c.add(b + x, "Rose", coral(k, lerp(B, D, 0.3) + (s * 7.5, 4, 0), (s, 0.5, 0.7), 8, 0.7, 2, (0, -1, 0)), until=1)

    for s, x in ((1, "_L"), (-1, "_R")):
        leg(s, x, "FLeg1", "FLeg2", "FFoot", 1.0)
        leg(s, x, "BLeg1", "BLeg2", "BFoot", 0.94)
        # ---- the great fins: an arm in armour and a web between ten rays
        A, B, W = c.at("Fin1" + x), c.at("Fin2" + x), c.at("Fin3" + x)
        c.add("Fin1" + x, "Deep", k.ball(9.5, 12, A), k.ball(7.6, 12, B))
        c.add("Fin1" + x, "Hide", gem(k, [(A, 9, 9), (lerp(A, B, 0.5), 8.6, 8.6), (B, 7, 7)], 9, 0.5))
        c.add("Fin2" + x, "Hide", gem(k, [(B, 7, 7), (lerp(B, W, 0.5), 7.2, 7.2), (W, 6.2, 6.2)], 9, 0.5))
        for t, l, h in ((0.1, 20, 9.5), (0.65, 18, 9)):
            c.add("Fin1" + x, "Coral", shell(k, l, h, 0.5, 0.18, 30, 0.09, 4).turn(basis(unit(B - A), (s * 0.45, -0.1, 1))).move(lerp(A, B, t) + (s * 3, 0, 8) - unit(B - A) * 5))
        root = [W + (-s * 2.5, -7, 0), W + (s * 2.5, -5, 1), W + (s * 4.5, 1, 1), W + (s * 2.0, 6, -1)]
        ends = [W + (-s * 5, -37, -44), W + (s * 5, -40, -44.5), W + (s * 14, -33, -44.5), W + (s * 20, -20, -44), W + (s * 21, -5, -42), W + (s * 14, 8, -35)]
        web, ribs = fan(k, root, ends, 1.5, 10, 9, 3, 0.06, (s * 0.55, -0.5, 0.7), 0.16)
        chain = [("Fin3" + x, 0), ("Fin4" + x, 22)]
        depth = lambda p, W=W: float(np.linalg.norm(arr(p) - W))
        for w_ in [web] + ribs:
            c.add("Fin3" + x, "Fin", along(w_, depth, chain, 12))
        for i, (q, l, h) in enumerate(((-62, 23, 7.5), (-30, 25, 8.5), (2, 24, 8), (34, 19, 6.5))):  # shells over the wrist
            g = math.radians(q)
            d = unit((s * 0.55 * math.cos(g), 0.62 * math.sin(g) - 0.25, -0.8))
            c.add("Fin3" + x, "Coral", shell(k, l, h, 0.4, 0.16, 16, 0.08, 4).turn(basis(d, (s * 0.6 * math.cos(g), -0.5 + 0.5 * math.sin(g), 0.6))).move(W + (s * 4.0 * math.cos(g), -3 + 4 * math.sin(g), 6)))
        c.add("Fin2" + x, "Coral", shell(k, 19, 9, 0.5, 0.18, 34, 0.09, 4).turn(basis(unit(W - B), (s * 0.8, -0.1, 0.75))).move(B + (s * 4, 0, 6)))
        c.add("Fin2" + x, "Lapis", coral(k, lerp(B, W, 0.3) + (s * 4, 2, 7), (s * 0.5, 0.5, 0.9), 11, 0.9, 2, (0, -1, 0)), until=1)
        # ---- fluke
        T, U = c.at("Fluke1" + x), c.at("Fluke2" + x)
        root = [T + (s * 0.5, -3, -2.5), T + (s * 1.0, 0, 0), T + (0, 2, 2.5)]
        ends = [T + (s * 33, 2, 5), T + (s * 36, 14, 17), T + (s * 29, 24, 30), T + (s * 15, 27, 37), T + (s * 2, 21, 34)]
        web, ribs = fan(k, root, ends, 1.1, 8, 8, 3, 0.05, (0, -0.75, 0.65), 0.16)
        chain = [("Fluke1" + x, 0), ("Fluke2" + x, 20)]
        for w_ in [web] + ribs:
            c.add("Fluke1" + x, "Fin", along(w_, lambda p, T=T: float(np.linalg.norm(arr(p) - T)), chain, 10))
        c.add("Fluke", "Coral", shell(k, 15, 4.6, 0.4, 0.18, 12, 0.07, 4).turn(basis((s * 0.75, 0.6, 0.55), (0, -0.7, 0.7))).move(T + (-s * 1, -3, 1)))
        c.add("Fluke", "Lapis", shell(k, 13, 3.8, 0.4, 0.18, 12, 0.07, 4).turn(basis((s * 0.35, 0.6, 0.85), (0, -0.8, 0.5))).move(T + (-s * 1.5, -3, 2)))

    dormant(c, k)
    # ---- places
    c.socket("Head", "Head", o + (0, -14, 3))
    c.socket("CoreExpose", "Chest", surf(-38, -90, 4))
    c.socket("ChestCore", "Chest", surf(-40, -90, 2))
    c.socket("Pool", "Root", POOL + (0, 0, 4))
    c.socket("FallTop", "Root", (POOL[0], 8, 132), (0, 0, -1))
    c.socket("CoralCrown", "Torso", (0, -14, 104))
    c.socket("TailEnd", "Fluke", (0, 130, 72), (0, 1, 0))
    c.socket("Recovery", "Root", (0, -120, 0))
    for s, x in ((1, "_L"), (-1, "_R")):
        c.socket("GillVent" + x, "Chest", surf(-36, -30 if s > 0 else 210, 2), (s, 0, 0))
        c.socket("Paddle" + x, "Fin4" + x, c.at("Fin4" + x))
        c.socket("Foot" + x, "FFoot" + x, c.at("FFoot" + x) * arr((1, 1, 0)))
        c.socket("HindFoot" + x, "BFoot" + x, c.at("BFoot" + x) * arr((1, 1, 0)))
        W = c.at("Fin3" + x)
        c.proxy("FrontLeg" + x, "FLeg2" + x, (s * 41, -22, 22), (28, 28, 44))
        c.proxy("HindLeg" + x, "BLeg2" + x, (s * 35, 27, 21), (26, 26, 42))
        c.proxy("Fin" + x, "Fin3" + x, W + (s * 5, -14, -21), (14, 46, 44))
    c.proxy("Body", "Torso", (0, -12, 62), (64, 66, 62))
    c.proxy("Hind", "Pelvis", (0, 32, 56), (44, 36, 46))
    c.proxy("HeadHood", "Head", o + (0, -8, 2), (30, 40, 28))
    for j, y, l in (("Tail1", 52, 24), ("Tail3", 82, 34), ("Tail5", 110, 26)):
        w, h, z = section(y)
        c.proxy(j, j, (0, y, z), (w * 2.1, l, h * 2.3))


POOL = arr((16, -14, 0))  # where the waterfall comes down, in the site


def dormant(c, k):
    """The reef it sleeps in: a shelf of rock with a pool, shells that hide its body, and the water."""
    def rock(at, size, look="Reef", j="Root", part="reef", until=2):
        c.add(j, look, k.rock(size, min(size) * 0.05, 18, at).roughen(min(size) * 0.05, 3.0 / max(size), 3), dormant=True, part=part, until=until)

    grey = rgb("#5B7F8C")
    ring = [(-76, 20, 50, 50, 30), (-50, -8, 46, 40, 9), (-64, 50, 56, 46, 34), (-12, 60, 60, 40, 28), (34, 62, 52, 38, 22), (72, 44, 40, 40, 17), (-92, 0, 30, 30, 15), (-18, -18, 34, 24, 8), (78, 10, 26, 30, 9), (-34, 24, 44, 36, 9), (40, 30, 34, 30, 8)]
    for x, y, a, b, h in ring:
        r = k.rock((a, b, h * 1.9), 1.6, 20, (x, y, h * 0.35)).roughen(1.6, 0.06, int(a))
        c.add("Root", "Reef", r, dormant=True, part="reef", col=grey)
    for i in range(20 if k.lod == 0 else 10):
        a = i * 2.39996
        d = 74 + 20 * math.sin(i * 1.7)
        x, y = -4 + math.cos(a) * d * 1.08, 20 + math.sin(a) * d * 0.62
        if y < -6 and 0 < x < 70:
            continue
        kind, look = ("coral", "table", "sponge", "coral")[i % 4], ("Rose", "Coral", "Lapis", "Coral", "Reef")[i % 5]
        z = k.u(9, 17)
        if kind == "coral":
            c.add("Root", look, coral(k, (x, y, -1), (k.u(-0.3, 0.3), k.u(-0.3, 0.3), 1), z * 1.5, z * 0.11, 2), dormant=True, part="reef")
        elif kind == "table":
            c.add("Root", look, table(k, (x, y, z * 0.5), (k.u(-0.2, 0.2), -0.2, 1), z * 0.8), dormant=True, part="reef")
        else:
            c.add("Root", look, sponge(k, (x, y, 0), (k.u(-0.15, 0.15), 0, 1), z), dormant=True, part="reef", until=1)
    pool = k.lathe([(0, 3.4), (20, 3.4), (31, 3.2), (33, 2.2)], 28).scale((1.15, 0.72, 1)).move(POOL)
    c.add("Root", "Water", pool, dormant=True, part="water")
    for i in range(13):  # the brim of the pool
        a = 2 * math.pi * i / 13
        rock(POOL + (math.cos(a) * 38, math.sin(a) * 24, 1.5), (k.u(12, 18), k.u(10, 15), k.u(6, 11)), "Coral" if i % 3 else "Reef", until=1)
    # shells that lie on the crescent and let go: (joint, angle around the crescent, turn towards the viewer, size)
    places = shelves(Rig(c, LEGS))
    for i, (_, _, size) in enumerate(SHELLS):
        n = f"Shelf{i + 1}"
        m, at = places[i]
        c.joint(n, "Root", at)
        look = ("Coral", "Coral", "Reef", "Coral", "Lapis")[i % 5]
        g = shell(k, size, size * 0.66, 0.30, 0.13, 22, 0.09, 6, 6, 10, 70)
        c.add(n, look, g.turn(m).move(at), dormant=True, part="shelf")
        c.add(n, "Rose" if i % 2 else "Lapis", coral(k, at + m @ arr((size * 0.1, size * 0.45, size * 0.14)), m @ arr((0.2, 0.2, 1)), size * 0.55, size * 0.04, 2, m @ arr((0, -1, 0))), dormant=True, part="shelf", until=1)
    # five ribbons of water, each with four joints, from the lip of the reef into the pool
    for i in range(FALLS):
        x = POOL[0] + 8.5 * (i - 2)
        zs = np.linspace(136 - 1.5 * abs(i - 2), 3, 5)
        far = lambda z, top=zs[0]: lerp(10.0, POOL[1] + 2.5 * math.sin(i * 2.2), float(smoothstep(top, top - 46, z)))
        last = "Root"
        for j in range(4):
            last = c.joint(f"Fall{i + 1}{j + 1}", last, (x, far(zs[j]), zs[j])) is not None and f"Fall{i + 1}{j + 1}"
        m_, n_ = k.n(26, 9), k.n(6, 3)
        g = np.zeros((m_ + 1, n_ + 1, 3))
        for a in range(m_ + 1):
            t = a / m_
            for b in range(n_ + 1):
                q = 2 * b / n_ - 1
                z = lerp(zs[0], zs[-1], t)
                g[a, b] = (x + q * (4.0 + 1.6 * t) + 1.0 * math.sin(t * 8 + i), far(z) - 2.4 * (1 - q * q) + 1.0 * math.sin(t * 13 + q * 2 + i), z + 2.5 * math.sin(b * 2.3 + i) * (t > 0.99 or t < 0.01))
        w = k.sheet(g, 0.5, 80)
        foam = arr([0.80 + 0.34 * ((b * 7 + i * 3) % 5) / 4 + 0.10 * math.sin(a * 1.9 + b * 4) for a in range(m_ + 1) for b in range(n_ + 1)])
        w.tint = np.tile(np.concatenate([foam, foam]), (3, 1)).T
        c.add("Root", "Water", along(w, lambda p, z0=zs[0]: z0 - p[2], [(f"Fall{i + 1}{j + 1}", zs[0] - zs[j]) for j in range(4)], 4), dormant=True, part="fall")
    # the crown of drops: three rings of five
    for i, (r, n) in enumerate(((46, 5), (62, 5), (54, 5))):
        name = f"Drops{i + 1}"
        c.joint(name, "Pelvis", (0, -24, 64))
        for j in range(n):
            a = 2 * math.pi * j / n + i
            p = arr((math.cos(a) * r, math.sin(a) * r, 0)) + c.at(name)
            z = (3.0, 2.2, 2.6)[i]
            c.add(name, "Water", k.ball((z * 1.5, z, z), 8).turn(euler(0, 0, math.degrees(a) + 90)).move(p), part="drop")


CENTRE = arr((-6, 18, 92))  # of the crescent
SHELLS = [(-42, 52, 36), (-24, 30, 38), (-6, 58, 42), (8, 26, 36), (24, 54, 38), (40, 28, 30), (56, 58, 27), (72, 36, 21), (-32, 92, 36), (16, 96, 36)]  # y and angle on the body, size
FALLS = 5


def shelves(rig):
    """Turn and place of the loose shells: they grow like brackets from the body as it lies curled up."""
    R, T = stand(rig, SLEEP)
    o = []
    for y, a, size in SHELLS:
        j = rig.index[owner(y)]
        at = R[j] @ (surf(y, a, 2.5) - rig.pivot[j]) + T[j]
        n = R[j] @ out(y, a)
        o.append((basis(unit(n * arr((1, 1, 0.45)) + arr((0, -0.35, -0.10))), (0.1 * n[0], -0.28, 1)), at - unit(n) * size * 0.16))
    return o


VIEWS = {"come": ((14, -250, 10), (0, 0, 76), 34, None), "crescent": ((40, -235, 44), (0, 0, 78), 30, None), "eye": ((34, -120, 60), (10, 0, 70), 34, None), "hover": ((120, -290, 16), (0, 0, 88), 30, None), "face": ((46, -190, 78), (0, -84, 88), 50, None), "swim": ((290, -130, 50), (0, 10, 84), 30, None)}
AVATAR = (26, -150, 0)# awake it hangs in the column of air over its reef, the legs laid back like paddles
READY = merge({"Pelvis": (-4, 0, 0, 0, -4, 30), "Torso": (2, 0, 0), "Chest": (2, 0, 0), "Neck": (4, 0, 0), "Head": (6, 0, 0), "Tail1": (6, 0, 0), "Tail2": (4, 0, 0), "Tail3": (-2, 0, 0), "Tail4": (-6, 0, 0), "Tail5": (-8, 0, 0), "Fluke": (-10, 0, 0)},
              both("Fin1", (0, -12, 4)), both("Fin2", (0, -14, 0)), both("Fin3", (6, -44, 0)), both("Fin4", (0, -6, 0)),
              both("FLeg1", (8, 6, 18)), both("FLeg2", (52, 0, 0)), both("FFoot", (26, 0, 0)), both("BLeg1", (10, 8, 20)), both("BLeg2", (58, 0, 0)), both("BFoot", (28, 0, 0)), both("Fluke1", (0, 6, 0)))
FINS = [("Fin1", 0.55, 0.0), ("Fin2", 0.6, 0.06), ("Fin3", 1.15, 0.13), ("Fin4", 1.0, 0.24)]
LAIR = (-50, 18, 104)  # the hips, asleep
# the spine curls into a crescent that opens to the right of the visitor; fins and legs lie along the flanks
SLEEP = merge({"Pelvis": (90, 0, -90, LAIR[0], LAIR[1] - 26, LAIR[2] - 55), "Torso": (36, 0, 0), "Chest": (42, 0, 0), "Neck": (42, 0, 0), "Head": (12, 0, 0), "Tail1": (-28, 0, 0), "Tail2": (-28, 0, 0), "Tail3": (-27, 0, 0), "Tail4": (-28, 0, 0), "Tail5": (-26, 0, 0), "Fluke": (-22, 0, 0)},
              both("Fin1", (0, 24, 62)), both("Fin2", (0, 10, 24)), both("Fin3", (66, 0, 0)), both("Fin4", (14, 0, 0)),
              both("FLeg1", (0, 14, 46)), both("FLeg2", (84, 0, 0)), both("FFoot", (30, 0, 0)), both("BLeg1", (0, 16, 46)), both("BLeg2", (88, 0, 0)), both("BFoot", (30, 0, 0)), both("Fluke1", (0, -40, 0)), both("Fluke2", (0, -24, 0)))
TAIL = ("Tail1", "Tail2", "Tail3", "Tail4", "Tail5", "Fluke")
LEDGE = {"F_L": ((3, -3, 11), (0, 0, 6)), "F_R": ((-3, -3, 11), (0, 0, -6)), "B_L": ((3, 2, 11), (0, 0, 6)), "B_R": ((-3, 2, 11), (0, 0, -6))}


def crown(clip, seconds, share=lambda t: 1.0):
    """The rings of drops turn by whole fifths, so that loops close."""
    n = max(1, round(seconds * 13 / 72))
    clip.add(lambda t: {"Drops1": (14, 0, 72 * n * t / seconds * share(t)), "Drops2": (-10, 8, -72 * n * t / seconds * share(t)), "Drops3": (4, -20, 72 * n * t / seconds * share(t))})
    return clip


def clips(rig):
    f = Flyer(rig, 110, READY, SLEEP, FINS, beat=17, spine=("Pelvis", "Torso", "Chest", "Head"), tail=TAIL, jaw="Jaw", dim=0.10, lag=(16, 5, 0.9))

    def water(clip, seconds, amp=1.0):
        w = 2 * math.pi / seconds
        clip.add(lambda t: {f"Fall{i + 1}{j + 1}": (amp * 1.6 * math.sin(w * 2 * t + i - j), amp * 1.2 * math.sin(w * t + 2 * i - j), 0) for i in range(FALLS) for j in range(4)})
        return clip

    def sunk(clip):  # the drops wait in the pool
        for i in range(3):
            clip.pin(f"Drops{i + 1}", lambda t, i=i: (euler(0, 0, 30 * i), POOL + (0, 0, 1), 1.0))
        clip.show(0, "drop", False)
        return clip

    breath = lambda t, w, a: {"Torso": (a * math.sin(w * t), 0, 0), "Chest": (-0.8 * a * math.sin(w * t - 0.4), 0, 0), "Tail2": (0.8 * a * math.sin(w * t - 0.8), 0, 0), "Tail4": (1.2 * a * math.sin(w * t - 1.4), 0, 0)}
    d = sunk(water(f.asleep("Dormant", 8, True), 8))
    d.add(lambda t: breath(t, math.pi / 4, 0.8))
    d.light(4, "seam", 0.22).light(8, "seam", 0.10)
    f.out.append(d)

    # ---- 13 s
    T = 13.0
    c = water(f.asleep("Reveal", T), 8)
    # the fall bends inwards and climbs, then lets go and becomes the crown
    for i in range(FALLS):
        t0 = 0.35 + 0.16 * abs(i - 2)
        side = (i - 2) * 7
        for j, (a, b) in enumerate(((26, -34), (44, -62), (62, -58), (70, -46))):
            n = f"Fall{i + 1}{j + 1}"
            s = t0 + 0.28 * (3 - j)
            c.key(s, n, r=(0, 0, 0)).key(s + 1.7, n, r=(a, side, 0), ease="io").key(s + 3.4, n, r=(a * 1.15, side * 1.6, 0), ease="sine").key(6.6, n, r=(a * 1.5, side * 2.5, 0), ease="in")
        c.key(4.6, f"Fall{i + 1}1", p=(0, 0, 0)).key(6.6, f"Fall{i + 1}1", p=(side * 1.2, 16, 46), ease="in")
    c.show(0, "fall", True).show(6.5, "fall", False)
    c.show(0, "drop", False).show(1.1, "drop", True)
    for i in range(3):
        def ring(t, i=i):
            up = float(smoothstep(1.0 + 0.5 * i, 5.2 + 0.5 * i, t))
            return euler(10 * up, 0, 30 * i + (34, -28, 24)[i] * max(0, t - 1)), POOL + arr((-18 * up, 0, 1 + (72 + 20 * i) * up)), 1 - float(smoothstep(6.0 + 0.4 * i, 9.6 + 0.3 * i, t))
        c.pin(f"Drops{i + 1}", ring)
    crown(c, T)
    c.light(2.1, "eye", 0).light(2.5, "eye", 1.5).light(3.4, "eye", 1.1).light(3.5, "eye", 0.0).light(3.7, "eye", 1.2).light(T, "eye", 1.0)
    for t, v in ((1.0, 0.1), (2.2, 0.5), (3.0, 0.15), (3.8, 0.9), (4.5, 0.3), (5.3, 1.3), (T, 0.85)):
        c.light(t, "seam", v)
    for t, v in ((2.0, 0), (3.0, 0.5), (3.6, 0.1), (4.4, 0.8), (5.0, 0.2), (6.2, 1.2), (11.2, 1.0), (11.9, 1.7), (T, 1.0)):
        c.light(t, "core", v)
    c.add(lambda t: {k: tuple(np.array(v) * float(smoothstep(1.6, 2.6, t) * smoothstep(5.6, 4.9, t))) for k, v in breath(t, 2 * math.pi / 1.35, 3.0).items()})
    # the head turns towards who is there, then the whole reef rolls: first the back, then level
    c.key(2.0, "Head", r=SLEEP["Head"]).key(2.9, "Head", r=(18, 0, -16), ease="heavy").key(4.8, "Head", r=(20, 0, -12)).key(6.6, "Head", r=(34, 0, 0)).key(9.2, "Head", r=(-14, 0, 0), ease="heavy").key(11.0, "Head", r=(12, 0, 10)).key(12.4, "Head", r=READY["Head"], ease="heavy")
    L, R = arr(SLEEP["Pelvis"][3:]), arr(READY["Pelvis"][3:])
    c.key(4.7, "Pelvis", r=(90, 0, -90), p=L).key(5.5, "Pelvis", r=(94, 0, -96), p=L + (-3, 4, 3), ease="sine").key(7.3, "Pelvis", r=(84, 0, -8), p=(-10, 2, 58), ease="io").key(9.4, "Pelvis", r=(-14, 0, 4), p=(0, 6, 46), ease="io").key(11.0, "Pelvis", r=(4, 0, -2), p=(0, -6, 24), ease="sine").key(12.6, "Pelvis", r=READY["Pelvis"][:3], p=R, ease="sine")
    for i, n in enumerate(("Torso", "Chest", "Neck")):
        v = SLEEP[n]
        c.key(5.0 + 0.1 * i, n, r=v).key(6.9 + 0.2 * i, n, r=(v[0] * 0.5, 0, 6), ease="io").key(8.7 + 0.2 * i, n, r=(-9, 0, -4), ease="io").key(10.6 + 0.15 * i, n, r=(6, 0, 0), ease="sine").key(12.3, n, r=READY[n], ease="sine")
    for i, n in enumerate(TAIL):
        v = SLEEP[n]
        s = 5.1 + 0.34 * i
        c.key(s, n, r=v).key(s + 2.6, n, r=(10, 0, (8, 12, 10, -6, -12, -10)[i]), ease="io").key(s + 4.4, n, r=(-6, 0, (-4, -7, -8, -4, 6, 8)[i]), ease="sine").key(min(12.9, s + 6.6), n, r=READY[n], ease="sine")
    for n, t0, t1, wide in (("Fin1", 6.3, 8.6, (0, -24, -4)), ("Fin2", 6.5, 8.8, (0, -18, 0)), ("Fin3", 6.9, 9.2, (4, -54, 0)), ("Fin4", 7.2, 9.5, (0, -20, 0)), ("Fluke1", 8.2, 10.2, (0, 16, 0)), ("Fluke2", 8.4, 10.5, (0, 8, 0)),
                            ("FLeg1", 5.7, 7.4, (0, -14, -6)), ("FLeg2", 6.0, 7.9, (-14, 0, 0)), ("FFoot", 6.3, 8.2, (-10, 0, 0)), ("BLeg1", 6.2, 8.0, (0, -14, -4)), ("BLeg2", 6.5, 8.4, (-12, 0, 0)), ("BFoot", 6.8, 8.7, (-10, 0, 0))):
        for x, m in (("_L", 1), ("_R", -1)):
            late = 0.0 if m > 0 else 0.22
            g = lambda v: (v[0], m * v[1], m * v[2])
            c.key(t0 + late, n + x, r=SLEEP[n + x][:3]).key(t1 + late, n + x, r=g(wide), ease="heavy").key(11.9 + late, n + x, r=READY.get(n + x, (0, 0, 0))[:3], ease="sine")
    c.add(lambda t: {k: tuple(np.array((tuple(v) + (0,) * 6)[:6]) * float(smoothstep(9.2, 10.4, t) * smoothstep(13.0, 12.0, t))) for k, v in f.flap((t - 9.2) / 3.2, 0.9).items()})
    c.key(9.6, "Jaw", r=(0, 0, 0)).key(10.3, "Jaw", r=(20, 0, 0), ease="out").key(11.4, "Jaw", r=(16, 0, 0)).key(12.2, "Jaw", r=(0, 0, 0))
    # the shells let go, hang in the air and come to rest on the reef around it
    for i, (m, at) in enumerate(shelves(rig)):
        n = f"Shelf{i + 1}"
        o = unit((at - CENTRE) * arr((1, 0.4, 1)) + arr((0, -14, 0)))
        g = math.radians((200, 218, 236, 160, 178, 146, 196, 226, 132, 322)[i])
        r = (92, 84, 74, 96, 104, 88, 116, 100, 84, 92)[i]
        goal = arr((-4 + math.cos(g) * r, 34 + math.sin(g) * r * 0.72, 9 + 3 * (i % 3)))
        lie = basis(unit((math.cos(g + 1.0), math.sin(g + 1.0), 0.16)), unit((0.16 * math.cos(g), 0.16 * math.sin(g) - 0.1, 1))) @ m.T
        t0 = (3.0, 3.35, 3.1, 3.6, 3.9, 3.45, 2.85, 3.75, 4.0, 4.1)[i]
        flat = m_euler(lie)
        c.key(t0, n, r=(0, 0, 0), p=(0, 0, 0)).key(t0 + 1.7, n, r=tuple(0.16 * q for q in flat), p=o * 17 + (0, -4, 5), ease="out").key(t0 + 3.0, n, r=tuple(0.4 * q for q in flat), p=o * 23 + (0, -5, 8), ease="sine").key(t0 + 5.6 + 0.12 * i, n, r=flat, p=goal - at, ease="in")
        c.mark(t0 + 5.6 + 0.12 * i, f"SHELF_LAND_{i + 1}")
    for t, m in ((0.0, "DISCOVERED"), (0.35, "OMEN_START"), (2.3, "EYE_REVEAL"), (2.85, "PART_RELEASE"), (5.5, "ROLL_START"), (8.7, "FINS_OPEN"), (10.2, "ASSEMBLED"), (12.7, "AWAKE_READY")):
        c.mark(t, m)
    f.out.append(c)

    paddle = lambda u, a=1.0: merge(both("FLeg1", (5 * a * math.sin(u), 0, 7 * a * math.sin(u))), both("FLeg2", (11 * a * math.sin(u - 0.5), 0, 0)), both("FFoot", (13 * a * math.sin(u - 1.0), 0, 0)), both("BLeg1", (5 * a * math.sin(u + math.pi), 0, 7 * a * math.sin(u + math.pi))), both("BLeg2", (11 * a * math.sin(u + math.pi - 0.5), 0, 0)), both("BFoot", (13 * a * math.sin(u + math.pi - 1.0), 0, 0)))
    w8 = 2 * math.pi / 8
    crown(f.hover(8, 2, 0.62, 0.8, 0.022, extra=lambda t: merge(paddle(2 * w8 * t, 0.7), {"Neck": (1.2 * math.sin(2 * w8 * t - 0.8), 0, 2 * math.sin(w8 * t - 1.0)), "Jaw": (1.6 + 1.6 * math.sin(2 * w8 * t - 1.0), 0, 0)})), 8)
    crown(f.look(8, (5, 9, 11, 24)), 8).add(lambda t: f.flap(2 * t / 8, 0.5))
    global STEP
    wl = 2 * math.pi / 4.4
    STEP = f.glide(4.4, 78, 1, 1.12, 3.2, 0.045, lean={"Pelvis": (1, 0, 0, 0, -4, 32), "Neck": (0, 0, 0), "Head": (2, 0, 0)}, extra=lambda t: merge(paddle(wl * t, 1.35), {"Torso": (0, 0, 4 * math.sin(wl * t)), "Tail1": (0, 0, -6 * math.sin(wl * t - 0.7)), "Tail2": (0, 0, -8 * math.sin(wl * t - 1.2)), "Tail3": (0, 0, -9 * math.sin(wl * t - 1.7)), "Tail4": (0, 0, -10 * math.sin(wl * t - 2.2)), "Tail5": (0, 0, -11 * math.sin(wl * t - 2.7)), "Fluke": (0, 0, -12 * math.sin(wl * t - 3.2))}))
    crown(f.out[-1], 4.4)
    # the blow: it rears with open fins, comes down on the ledge with all four feet and claps the water away
    rear = {"Pelvis": (-26, 0, 0, 0, 4, 46), "Torso": (-9, 0, 0), "Chest": (-10, 0, 0), "Neck": (8, 0, 0), "Head": (22, 0, 0), "Jaw": (16, 0, 0), **both("Fin1", (0, -40, -10)), **both("Fin2", (0, -30, 0)), **both("Fin3", (-8, -62, 0)), **both("Fin4", (0, -18, 0)), "Tail1": (16, 0, 0), "Tail2": (12, 0, 0), "Tail3": (8, 0, 0)}
    slam = {"Pelvis": (3, 0, 0, 0, -6, 8), "Torso": (5, 0, 0), "Chest": (6, 0, 0), "Neck": (-4, 0, 0), "Head": (-8, 0, 0), "Jaw": (26, 0, 0), **both("Fin1", (0, 6, -8)), **both("Fin2", (0, 2, 0)), **both("Fin3", (-16, -6, 0)), **both("Fin4", (0, 10, 0)), "Tail1": (-6, 0, 0), "Tail2": (-8, 0, 0), "Tail3": (-6, 0, 0)}
    x, y, z = f.strike(rear, slam, t=(1.6, 0.6, 2.4), hold=0.5)
    for q in (x, y, z):
        crown(q, q.seconds)
    for leg, (p, r) in LEDGE.items():
        y.foot(0, leg, p=p, r=r, w=0).foot(0.15, leg, w=0).foot(0.58, leg, w=1, ease="in")
        z.foot(0, leg, p=p, r=r, w=1).foot(0.5, leg, w=1).foot(1.7, leg, w=0)
    crown(f.stagger({"Pelvis": (-12, 12, 10, 4, 12, 22), "Torso": (-8, 4, 8), "Chest": (-10, 4, 10), "Neck": (-8, 0, 8), "Head": (-16, 8, 12), "Jaw": (18, 0, 0), **both("Fin1", (0, -26, 10)), **both("Fin3", (10, -60, 0))}, 2.2), 2.2)
    f.core({"Chest": (-16, 0, 0), "Neck": (-10, 0, 0), "Head": (14, 0, 0), "Jaw": (12, 0, 0), "Pelvis": (-12, 0, 0, 0, -2, 34), **both("Fin1", (0, -24, 10))}, 1.5)
    for q in f.out[-2:]:
        crown(q, q.seconds)
    # what has fallen and run dry stays so
    for q in f.out:
        if q.name not in ("Dormant", "Reveal"):
            q.show(0, "fall", False).show(0, "drop", True)
    return f.out


STEP = dict(stride=78, seconds=4.4)
RESET_SECONDS = 7.0
LOOK = {"Chest": (0.2, 12, 6), "Neck": (0.4, 16, 10), "Head": (1.0, 30, 20)}
MAPPING = {"REEF_CRESCENT": ["Pelvis", "Torso", "Chest", "Neck", "Tail1", "Tail2", "Tail3", "Tail4", "Tail5", "Fluke"], "EYE_BEHIND_THE_FALL": ["Head", "Jaw"], "REEF_BUTTRESSES": ["FLeg1_L", "FLeg2_L", "FFoot_L", "BLeg1_L", "BLeg2_L", "BFoot_L", "FLeg1_R", "FLeg2_R", "FFoot_R", "BLeg1_R", "BLeg2_R", "BFoot_R"], "CORAL_LEAVES": ["Fin1_L", "Fin2_L", "Fin3_L", "Fin4_L", "Fin1_R", "Fin2_R", "Fin3_R", "Fin4_R"], "LOOSE_SHELLS": [f"Shelf{i + 1}" for i in range(len(SHELLS))], "WATERFALL": [f"Fall{i + 1}1" for i in range(FALLS)], "CROWN_OF_DROPS": ["Drops1", "Drops2", "Drops3"], "REEF_SHELF_AND_POOL": ["Root"]}
LAMPS = [dict(socket="ChestCore", channel="core", color="#7BE8D6", range=44, power=5), dict(socket="Head", channel="eye", color="#7BE8D6", range=24, power=2.5)]
NOTES = {"pose": "Measured standing on its four legs. Awake it floats 30 studs above the reef; the fins then span about 200 studs.", "site": "The reef shelf, the pool and the fallen shells are props of the site. Nothing of a public reef is moved, no Terrain water is needed."}
FX = {"Dormant": [dict(t=0, kind="mist", socket="Pool", size=9, seconds=8, wide=46, rate=0.7), dict(t=0, kind="fall", socket="FallTop", size=9, seconds=8, wide=30, rate=1.0)],
      "Reveal": [dict(t=0, kind="fall", socket="FallTop", size=9, seconds=0.9, wide=30, rate=1.0), dict(t=0.8, kind="drop", socket="Pool", size=8, seconds=6.2, wide=60, rate=1.2), dict(t=2.9, kind="dust", socket="CoralCrown", size=8, seconds=2.6, wide=60, rate=0.5, color="#DCEFEA"), dict(t=5.6, kind="drop", socket="CoralCrown", size=9, seconds=3.6, wide=90, rate=1.4), dict(t=10.1, kind="mist", socket="ChestCore", size=8, seconds=1.4, wide=24, rate=2.0)],
      "ActionPreview": [dict(t=0.5, kind="mist", socket="Pool", size=15, seconds=0.6, wide=120, rate=4), dict(t=0.5, kind="drop", socket="Pool", size=10, seconds=0.6, wide=130, rate=3)]}
