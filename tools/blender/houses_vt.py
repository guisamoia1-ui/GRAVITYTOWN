"""The houses on the open halls, VT1..VT4 (24 x 18): their base is the floor of the hall's roof at z = 0. No foundation, no shop."""
from houses_lib import *


def VT1():
    """The belvedere: a wide first storey, a second one set back behind a terrace that runs all round, a long hipped roof."""
    h = House("VT1", "Ivory", PINK, 31)
    a, t = 7.8, 8.3
    h.mass(-12, 12, 0, 18, 0, a, f=[*pair(-8.4, 1.7, 0.9, 3.2, n=3), french(-3.4, 0.2, 1.2, 4.5, bars=3), door(0, 1.5, 5.0, colour="#1f6a70", lamp=2), french(3.4, 0.2, 1.2, 4.5, bars=3), *pair(8.4, 1.7, 0.9, 3.2, n=3, lit=True)],
           l=[win(-5.6, 1.7, 1.0, 3.2, box=True), french(0, 0.2, 1.3, 4.4, bars=3, lit=True), win(5.6, 1.7, 1.0, 3.2)], r=[win(-5.6, 1.7, 1.0, 3.2), french(0, 0.2, 1.3, 4.4, bars=3), win(5.6, 1.7, 1.0, 3.2, box=True)],
           b=[*pair(-7.4, 1.7, 0.9, 3.2), door(0, 1.5, 5.0, colour="#8a5a34"), *pair(7.4, 1.7, 0.9, 3.2)])
    h.belt(-12, 12, 0, 18, 0, size=0.7, out=0.25)
    for u in (-11.4, -5.6, 5.6, 11.4):
        h.pilaster(u, 0, 0, a - 0.4, wide=0.9, out=0.35, mat="IvoryStone")
    h.crowning(-12, 12, 0, 18, a - 0.4, size=0.95)
    h.terrace(-12, 12, 0, 18, t, "rbl", 2.3)
    h.rail([(-11.6, 0.4, t), (11.6, 0.4, t)], 2.4, every=5.8, style="brass", step=1.9)
    h.solid(-12, 12, 0, 0.8, t, t + 2.4)
    x0, x1, y0, y1, b = -8.2, 8.2, 4.0, 14.4, t + 6.9
    h.mass(x0, x1, y0, y1, t, b, f=[french(-5.2, 0.2, 1.1, 4.2), win(-1.7, 1.5, 0.95, 3.0), win(1.7, 1.5, 0.95, 3.0, lit=True), french(5.2, 0.2, 1.1, 4.2)], l=[win(-2.4, 1.5, 0.95, 3.0), win(2.4, 1.5, 0.95, 3.0)], r=[win(-2.4, 1.5, 0.95, 3.0, lit=True), win(2.4, 1.5, 0.95, 3.0)], b=[win(-5, 1.5, 0.95, 3.0), french(0, 0.2, 1.1, 4.2), win(5, 1.5, 0.95, 3.0)])
    h.crowning(x0, x1, y0, y1, b - 0.4, size=0.85)
    h.hip(x0, x1, y0, y1, b + 0.45, 4.8, 1.4)
    h.balcony(-3.4, 0, 0.25, 4.0, 1.6, style="stone", flowers=False)
    h.balcony(3.4, 0, 0.25, 4.0, 1.6, style="stone", flowers=False)
    h.trough(-8.6, 1.7, t, 5.6, 1.2, 1.4, PINK, far=True)
    h.trough(8.6, 1.7, t, 5.6, 1.2, 1.4, WHITE, far=True)
    h.trough(0, 16.4, t, 7.0, 1.2, 1.4, VIOLET)
    h.cypress(-10.6, 15.4, t, 8.4, 1.15)
    h.cypress(10.6, 5.2, t, 8.4, 1.15)
    h.hang((-11.0, -0.2, t + 0.2), (-6.4, -0.2, t + 0.2), 3.2, PINK, far=True)
    h.hang((6.4, -0.2, t + 0.2), (11.0, -0.2, t + 0.2), 3.0, PINK, far=True)
    h.hang((12.2, 1.0, t + 2.2), (12.2, 7.0, t + 2.2), 2.2, PINK, yaw=90, far=True)
    h.climb(-12, 9, -90, [(8.2, 0.2), (7.8, 4), (8.1, 8.0)], 1.1, PINK)
    h.solid(-12, 12, 0, 18, 0, t)
    h.solid(x0, x1, y0, y1, t, b + 0.4)
    h.save()


def VT2():
    """The cross house: four gabled arms around a middle dome, gardens in the four corners."""
    h = House("VT2", "IvorySand", VIOLET, 32)
    a = 8.4
    po = dict(kind="round")
    gl = dict(hood=None)
    # the long arms, ridge along x, and the short ones, ridge along y
    h.mass(-12, -4.6, 5, 13, 0, a, f=[win(0, 1.6, 1.0, 3.3, box=True)], b=[win(0, 1.6, 1.0, 3.3, lit=True)], l=pair(0, 1.6, 0.9, 3.4, n=3), r=None)
    h.mass(4.6, 12, 5, 13, 0, a, f=[win(0, 1.6, 1.0, 3.3, box=True, lit=True)], b=[win(0, 1.6, 1.0, 3.3)], r=pair(0, 1.6, 0.9, 3.4, n=3), l=None)
    h.mass(-4.6, 4.6, 0, 5, 0, a, f=[french(-2.9, 0.2, 0.75, 4.4, bars=1), door(0, 1.4, 5.0, colour="#1f6a70", lamp=0), french(2.9, 0.2, 0.75, 4.4, bars=1)], l=[win(0, 1.6, 0.9, 3.3)], r=[win(0, 1.6, 0.9, 3.3)], b=None)
    h.mass(-4.6, 4.6, 13, 18, 0, a, f=None, l=[win(0, 1.6, 0.9, 3.3)], r=[win(0, 1.6, 0.9, 3.3)], b=[win(-2.4, 1.6, 1.0, 3.3), win(2.4, 1.6, 1.0, 3.3)])
    for x0, x1, y0, y1, s in ((-12, -4.6, 5, 13, "blf"), (4.6, 12, 5, 13, "frb"), (-4.6, 4.6, 0, 5, "lfr"), (-4.6, 4.6, 13, 18, "rbl")):
        h.belt(x0, x1, y0, y1, a - 0.5, s, size=0.5)
        h.belt(x0, x1, y0, y1, 0, s, size=0.7, out=0.25)
    o = lambda lit=False: [win(0, 0.6, 1.0, 0, "oculus", sill=False, lit=lit)]
    h.gable(-4.6, 4.6, 0, 18, a, 4.4, "y", 0.7, front=o(True), back=o())
    h.gable(-12, 12, 5, 13, a, 3.9, "x", 0.7, front=o(), back=o())
    # the middle: an eight sided drum and its dome
    z = a + 2.6
    h.tower(0, 9, 4.9, a, z + 4.4, {i: [win(0, 3.6, 0.95, 1.9, bars=2, cross=1, hood=None, lit=i in (0, 6))] for i in range(8)}, mat="Ivory", solid=False)
    h.cornice(ngon(0, 9, 4.9, z=z + 4.0), 0.9)
    h.dome(0, 9, z + 4.7, 4.7, 4.4, rings=6)
    # the corner gardens
    for i, (sx, sy) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1))):
        x0, x1 = (-12, -4.6) if sx < 0 else (4.6, 12)
        y0, y1 = (0, 5) if sy < 0 else (13, 18)
        side = ("l" if sx < 0 else "r")
        path = {(-1, -1): "lf", (1, -1): "fr", (1, 1): "rb", (-1, 1): "bl"}[(sx, sy)]
        p, _ = h.path(x0 + 0.4, x1 - 0.4, y0 + 0.4, y1 - 0.4, 0, path)
        p = [(q[0] if abs(q[0]) > 5.4 else (q[0] - sx * 0.4), q[1] if not 4.4 < q[1] < 13.6 else q[1] - sy * 0.4, 0) for q in p]
        h.rail(p, 2.4, every=6.5, style="brass", step=2.2)
        fl = (VIOLET, PINK, WHITE, YELLOW)[i]
        h.trough(sx * 8.2, y0 + 1.5 if sy < 0 else y1 - 1.5, 0, 5.0, 1.3, 1.4, fl, far=True)
        h.cypress(sx * 10.8, y0 + 3.6 if sy < 0 else y1 - 3.6, 0, 9.4 if i % 2 else 8.2, 1.15, far=sy < 0)
    h.climb(-4.6, 0, 0, [(0.7, 0.2), (0.6, 4), (1.0, 8.2), (2.6, 10.4)], 0.9, VIOLET, 3.4)
    h.climb(12, 9, 90, [(-3.4, 0.3), (-3.1, 5), (-1.6, 9.2)], 0.9, VIOLET)
    h.solid(-12, 12, 5, 13, 0, a)
    h.solid(-4.6, 4.6, 0, 18, 0, a)
    h.solid(-4.1, 4.1, 4.9, 13.1, a, z + 4.9)
    h.save(("front", "back"))


def VT3():
    """The twin pavilions: two storey houses with swelling blue roofs, a loggia between them with a garden on top."""
    h = House("VT3", "Ivory", WHITE, 33)
    a, b = 7.6, 14.4
    for s in (-1, 1):
        x0, x1 = (-12, -5) if s < 0 else (5, 12)
        lit = s > 0
        up_in = [door(-1.4 * s, 1.2, 4.6, z=0.85, step=False, lamp=0, colour="#1f6a70"), win(5.4 * s, 1.5, 0.95, 3.0)]
        outer = [win(u, 1.6, 1.2, 3.1, bars=3, box=u < 0) for u in (-4.2, 4.2)]
        up_out = [win(-5.2, 1.5, 0.95, 3.0, lit=lit), french(0, 0.3, 1.15, 4.1), win(5.2, 1.5, 0.95, 3.0)]
        h.mass(x0, x1, 0.6, 17.4, 0, a, f=pair(0, 1.6, 0.9, 3.3, n=3), b=[win(0, 1.6, 1.3, 3.1, bars=3)], l=outer if s < 0 else (), r=() if s < 0 else outer)
        h.mass(x0, x1, 0.6, 17.4, a, b, f=[french(0, 0.4, 1.4, 4.2, bars=3, lit=not lit)], b=[win(-1.8, 1.5, 0.95, 3.0), win(1.8, 1.5, 0.95, 3.0)], l=up_out if s < 0 else up_in, r=up_in if s < 0 else up_out)
        h.belt(x0, x1, 0.6, 17.4, a - 0.2, size=0.5, far=True)
        h.belt(x0, x1, 0.6, 17.4, 0, size=0.7, out=0.25)
        h.crowning(x0, x1, 0.6, 17.4, b - 0.5, size=1.0)
        h.hip(x0, x1, 0.6, 17.4, b + 0.5, 4.6, 0.9, "convex", BLUE)
        h.balcony((x0 + x1) / 2, 0.6, a + 0.35, 4.8, 1.8, style="stone", flowers=WHITE if s < 0 else PINK)
    # the loggia between them, three arches, and the terrace on it
    ops = [hole(u, 0, 1.25, 4.4, deep=0.8, mould=0.4, brass=True, dark="#7d705c") for u in (-3.25, 0, 3.25)]
    h.loggia(-5, 5, 5.4, 3.8, 0, a, ops, [door(0, 1.5, 4.9, colour="#8a5a34", step=False), win(-3.4, 1.6, 0.8, 3.1), win(3.4, 1.6, 0.8, 3.1, lit=True)], 0.8, ends=(None, None))
    h.wall((5, 14), (-5, 14), 0, a, [win(-2.2, 1.6, 1.1, 3.1, hood=None), win(2.2, 1.6, 1.1, 3.1, hood=None)])
    h.cornice([(-5, 5.4, a - 0.2), (5, 5.4, a - 0.2)], 0.8, False)
    h.cornice([(5, 14, a - 0.2), (-5, 14, a - 0.2)], 0.8, False)
    t = a + 0.6
    h.deck(-5, 5, 5.4, 14, t)
    h.rail([(-4.8, 5.8, t), (4.8, 5.8, t)], 2.4, every=4.8, style="brass")
    h.rail([(4.8, 13.6, t), (-4.8, 13.6, t)], 2.4, every=4.8, style="brass", far=False)
    h.solid(-5, 5, 5.4, 6.2, t, t + 2.4)
    h.pergola(-4.0, 4.0, 8.6, 13.0, t, 5.6, 2, 6, flowers=WHITE)
    h.trough(0, 7.0, t, 5.4, 1.1, 1.3, PINK)
    # the forecourt
    h.rail([(-4.8, 1.0, 0), (4.8, 1.0, 0)], 2.4, every=4.8, style="brass")
    h.trough(-3.4, 2.4, 0, 2.4, 1.4, 1.4, VIOLET, far=True)
    h.trough(3.4, 2.4, 0, 2.4, 1.4, 1.4, VIOLET, far=True)
    h.hang((-4.8, 5.2, t + 0.1), (4.8, 5.2, t + 0.1), 2.2, WHITE, far=True)
    h.climb(12, 9, 90, [(-7.4, 0.3), (-7.0, 5), (-7.4, 11), (-6.2, 14)], 1.1, PINK)
    h.climb(-12, 9, -90, [(-7.4, 0.3), (-7.2, 5), (-7.4, 9)], 1.0, WHITE)
    h.solid(-12, -5, 0.6, 17.4, 0, b + 0.5)
    h.solid(5, 12, 0.6, 17.4, 0, b + 0.5)
    h.solid(-5, 5, 9.2, 14, 0, t)
    h.solid(-5, 5, 5.4, 9.2, a - 0.6, t)
    h.save()


def VT4():
    """The great roof house: one storey under a steep blue mansard with dormers all round, a pointed tower at its corner."""
    h = House("VT4", "IvoryBlush", YELLOW, 34)
    a = 8.0
    x0, x1, y0, y1 = -12, 12, 1.6, 17.4
    sg = dict(kind="segment", hood=None)
    h.mass(x0, x1, y0, y1, 0, a, f=[win(-3.6, 1.5, 1.1, 3.6, bars=3, shut="#4a6f8c", **sg), door(1.2, 1.6, 5.2, "segment", colour="#2f5f7f", lamp=2), win(6.0, 1.5, 1.1, 3.6, bars=3, shut="#4a6f8c", box=True, **sg), win(10.0, 1.5, 0.8, 3.6, **sg)],
           l=[win(u, 1.5, 1.0, 3.6, shut="#4a6f8c", **sg) for u in (-4.6, 1.0)], r=[win(u, 1.5, 1.0, 3.6, shut="#4a6f8c", lit=u == 0, **sg) for u in (-5.2, 0, 5.2)], b=[win(u, 1.5, 1.0, 3.6, shut="#4a6f8c", **sg) for u in (-8, -3, 3, 8)])
    h.belt(x0, x1, y0, y1, 0, size=0.7, out=0.25)
    h.crowning(x0, x1, y0, y1, a - 0.5, size=1.0)
    # the mansard: steep, then a flat top with a rail to stand on
    z, rise, over = a + 0.5, 7.4, 0.6
    s = (y1 - y0) / 2 + over
    prof = [(0, 0.3), (0.35, 2.6), (0.95, 5.0), (2.0, 7.0), (2.5, 7.4)]
    rr = [rect(x0 - over + i, x1 + over - i, y0 - over + i, y1 + over - i, z + u) for i, u in prof]
    v, f = [], []
    for side in range(4):
        q = len(v)
        for ring in [rect(x0 - over, x1 + over, y0 - over, y1 + over, z)] + rr:
            n = 6 if side % 2 == 0 else 4
            v += [tuple(Vector(ring[side]).lerp(Vector(ring[(side + 1) % 4]), k / n)) for k in range(n + 1)]
        f += [(q + (n + 1) * i + k, q + (n + 1) * i + k + 1, q + (n + 1) * (i + 1) + k + 1, q + (n + 1) * (i + 1) + k) for i in range(len(rr)) for k in range(n)]
    h.m.mesh(BLUE, v, f, smooth=45)
    fr = [rr[0], rr[2], rr[4]]
    h.far([p for r in fr for p in r], [(i * 4 + c, i * 4 + (c + 1) % 4, i * 4 + 4 + (c + 1) % 4, i * 4 + 4 + c) for i in range(2) for c in range(4)], BLUE)
    for c in range(4):
        d = Vector((-1 if c in (0, 3) else 1, -1 if c < 2 else 1, 0)).normalized()
        h.m.sweep(BRASS, [Vector(r[c]) + d * 0.02 for r in rr], [(-0.17, -0.03), (0.17, -0.03), (0, 0.2)], up=d + Vector((0, 0, 0.6)), caps=False, ao=False)
    h.run(TRIM, rect(x0 - over, x1 + over, y0 - over, y1 + over, z), [(-over, -0.02), (0.02, -0.02), (0.02, 0.14)])
    i = 2.5 - over
    t = z + 7.4
    h.terrace(x0 + i, x1 - i, y0 + i, y1 - i, t, "", floor="WhiteAshlar")
    h.course(rect(x0 + i, x1 - i, y0 + i, y1 - i, t - 0.15), 0.4, 0.25, far=False)
    h.rail(rect(x0 + i + 0.5, x1 - i - 0.5, y0 + i + 0.5, y1 - i - 0.5, t), 2.3, True, 8, True, "cross", step=2.6)
    # dormers
    def dormer(u, side, lit=False):
        yaw = {"f": 0, "r": 90, "b": 180, "l": -90}[side]
        base = {"f": (u, y0), "b": (u, y1), "r": (x1, u), "l": (x0, u)}[side]
        A, B = len(h.m.objects), len(h.f.objects)
        w, top = 1.35, z + 4.9
        h.wall((-w, -0.5), (w, -0.5), z + 0.4, top, [win(0, 0.7, 0.72, 2.3, "segment", hood=None, lit=lit, bars=2, cross=1)], "Ivory", grid=0)
        h.wall((-w, 1.7), (-w, -0.5), z + 0.4, top, (), "Ivory", grid=0, far=False)
        h.wall((w, -0.5), (w, 1.7), z + 0.4, top, (), "Ivory", grid=0, far=False)
        for r in (-1, 1):
            g = [(r * (w + 0.35), -0.9, top - 0.1), (0, -0.9, top + 1.4), (0, 3.2, top + 1.4), (r * (w + 0.35), 1.9, top - 0.1)]
            h.m.mesh(BLUE, g + [(p[0], p[1], p[2] - 0.06) for p in g], [(0, 1, 2, 3), (7, 6, 5, 4)] if r < 0 else [(3, 2, 1, 0), (4, 5, 6, 7)])
            h.far(g, [(0, 1, 2, 3) if r < 0 else (3, 2, 1, 0)], BLUE)
        h.m.mesh(TRIM, [(-w - 0.35, -0.72, top - 0.1), (w + 0.35, -0.72, top - 0.1), (0, -0.72, top + 1.4)], [(0, 1, 2)])
        h.far([(-w - 0.35, -0.72, top - 0.1), (w + 0.35, -0.72, top - 0.1), (0, -0.72, top + 1.4)], [(0, 1, 2)], TRIM)
        for o in h.m.objects[A:] + h.f.objects[B:]:
            o.data.transform(place((*base, 0), yaw))
    for n, u in enumerate((-3.4, 1.2, 5.8, 10.0)):
        dormer(u, "f", n == 1)
    for n, u in enumerate((5.0, 9.5, 14.0)):
        dormer(u, "r", n == 2)
    for n, u in enumerate((-7.5, -2.5, 2.5, 7.5)):
        dormer(u, "b", n == 3)
    for n, u in enumerate((9.0, 14.0)):
        dormer(u, "l", n == 0)
    # the corner tower
    cx, cy, r = -8.8, 3.3, 3.45
    h.p = "Ivory"
    up = [win(0, 1.6, 0.75, 3.1, bars=1), win(0, 9.0, 0.75, 3.0, bars=1)]
    h.tower(cx, cy, r, 0, 17.0, {0: [win(0, 1.6, 0.75, 3.1, bars=1, box=True), win(0, 9.0, 0.75, 3.0, bars=1, lit=True)], 7: up, 1: up, 6: up, 2: [up[1]], 5: [up[1]]}, solid=False)
    h.course(ngon(cx, cy, r, z=a - 0.3), 0.6, 0.35, far=False)
    h.cornice(ngon(cx, cy, r, z=16.6), 0.9)
    h.spire(cx, cy, 17.5, r + 0.8, 10.0, mat=BLUE)
    h.trough(9.0, 0.5, 0, 4.6, 1.2, 1.3, YELLOW, far=True)
    h.trough(-2.6, 0.5, 0, 3.6, 1.2, 1.3, PINK, far=True)
    h.trough(3.0, y0 + 3.6, t, 6.0, 1.3, 1.4, YELLOW, far=True)
    h.trough(9.0, y1 - 3.8, t, 1.6, 1.6, 1.4, WHITE)
    h.climb(12, 9.5, 90, [(7.2, 0.2), (6.8, 4), (7.1, 7.6)], 1.0, YELLOW)
    h.climb(12, 1.6, 0, [(-0.4, 0.2), (-0.6, 4), (-0.4, 7.6), (-2.2, 8.2)], 0.8, YELLOW, 3.4, far=False)
    h.solid(x0, x1, y0, y1, 0, z)
    h.solid(x0 + 0.4, x1 - 0.4, y0 + 0.4, y1 - 0.4, z, z + 5.0)
    h.solid(x0 + i, x1 - i, y0 + i, y1 - i, z + 5.0, t)
    h.edge_solids(x0 + i, x1 - i, y0 + i, y1 - i, t, 2.3)
    q = r * 0.86
    h.solid(cx - q, cx + q, cy - q, cy + q, 0, 18)
    h.solid(cx - 2, cx + 2, cy - 2, cy + 2, 18, 22)
    h.save()


ALL = [VT1, VT2, VT3, VT4]
