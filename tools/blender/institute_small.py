"""The Gravity Institute, part 4: the core that hangs in the middle (InstituteCore), its hoops (InstituteHoops, turned by the client) and
one training ring (InstituteRing, its axis along the game's z). The origin of each is its middle."""
from institute_shape import *

STONE = "WhiteStone"


def mix(stops, t):
    """A colour between stops [(where, '#rrggbb'), ...]."""
    t = max(stops[0][0], min(stops[-1][0], t))
    for (a, c), (b, d) in zip(stops, stops[1:]):
        if t <= b:
            k = (t - a) / (b - a)
            return tuple(p + (q - p) * k for p, q in zip(rgb(c), rgb(d)))
    return rgb(stops[-1][1])


def ribbon(m, material, r, z_of, w, segments=40, arc=(0, 360), **kw):
    """A thin flat band on a ball: z_of(angle) is the direction (a unit vector) of its middle; the band looks outwards."""
    a0, a1 = (math.radians(v) for v in arc)
    full = arc[1] - arc[0] >= 359.9
    n = segments if full else segments + 1
    pts = [z_of(a0 + (a1 - a0) * i / segments) for i in range(n)]
    verts, faces = [], []
    for i, p in enumerate(pts):
        t = (pts[(i + 1) % n] - pts[i - 1]) if full else (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)])
        s = p.cross(t).normalized()
        verts += [p * r + s * w / 2, p * r - s * w / 2]
    for i in range(segments):
        j = (i + 1) % n
        faces.append((i * 2, i * 2 + 1, j * 2 + 1, j * 2))
    return facing(m, material, verts, faces, lambda c: c, smooth=60, ao=False, **kw)


def core():
    m = Big("InstituteCore")
    r = 21.0
    # a globe of thin glass: one sees its far side, the light that turns inside and the warm lamp at its foot
    stops = [(-1, "#ffffff"), (-0.86, "#ffffff"), (-0.55, "#d6f4ea"), (-0.1, "#a9dcd8"), (0.4, "#8cc9c9"), (1, "#e6ffff")]
    for side in (1, -1):
        shell = m.ball("CoreGlass", (0, 0, 0), r if side > 0 else r * 0.985, 28, 16, ao=False)
        m.tint(shell, lambda p: mix(stops, p.z / r + 0.05 * math.sin(3 * math.atan2(p.y, p.x) + p.z * 0.25)))
        if side < 0:
            shell.data.flip_normals()
    lamp = m.ball("LampLit", (0, 0, -r * 0.66), 6.4, 16, 8, ao=False)
    m.tint(lamp, lambda p: (1, 0.98, 0.9))

    def swirl(turns, z0, z1, share, w, start, material="GlowTeal"):
        n = round(26 * turns)
        pts = []
        for i in range(n + 1):
            t = i / n
            z = z0 + (z1 - z0) * t
            a = start + turns * 2 * math.pi * t
            c = math.sqrt(max(0.02, 1 - z * z)) * share
            pts.append(Vector((math.cos(a) * c, math.sin(a) * c, z * 0.97)) * r)
        for out in (1, -1):
            verts, faces = [], []
            for i, p in enumerate(pts):
                thin = w * (0.25 + 0.75 * math.sin(math.pi * min(1, max(0, i / n))))
                verts += [p + Vector((0, 0, thin / 2)), p - Vector((0, 0, thin / 2))]
            for i in range(n):
                faces.append((i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2))
            facing(m, material, verts, faces, (lambda c: c) if out > 0 else (lambda c: -c), smooth=60, ao=False)
    swirl(1.6, -0.35, 0.55, 0.78, 1.5, 0.4)
    swirl(1.1, -0.1, 0.72, 0.5, 0.9, 2.9)
    # orbits around the globe, one with a long tail
    def orbit(tilt, turn_, rise=0.0):
        q = Matrix.Rotation(turn_, 3, "Z") @ Matrix.Rotation(tilt, 3, "X")
        return lambda a: (q @ Vector((math.cos(a), math.sin(a), rise * math.sin(a * 0.5)))).normalized()
    ribbon(m, "GlowTeal", r * 0.965, orbit(0.42, 0.5), 0.95, 44)
    ribbon(m, "GlowTeal", r * 0.968, orbit(0.2, 2.3, 0.3), 0.55, 30, (20, 300))
    ribbon(m, "GlowTeal", r * 0.962, orbit(-0.34, 1.2, -0.25), 0.35, 26, (60, 280))
    for i in range(8):
        a = i * math.pi / 8 * 2
        ribbon(m, BRASS, r * 1.004, lambda t, a=a: Vector((math.cos(a) * math.cos(t), math.sin(a) * math.cos(t), math.sin(t))), 0.32, 11, (-62, 66))
    for g in (-34, 0, 34):
        z, c = math.sin(math.radians(g)), math.cos(math.radians(g))
        ribbon(m, BRASS, r * 1.004, lambda t: Vector((math.cos(t) * c, math.sin(t) * c, z)), 0.3 if g else 0.42, 32)
    # what holds it above
    m.lathe(STONE, [(9.6, 18.4), (10.2, 18.9), (10.0, 20.2), (7.4, 21.6), (6.6, 22.4), (6.4, 24.4), (3.2, 25.6), (0, 25.8)], (0, 0, 0), 20, smooth=30)
    m.lathe(BRASS, [(9.7, 17.9), (10.6, 18.3), (10.6, 19.0), (10.1, 19.2)], (0, 0, 0), 20, smooth=30, ao=False)
    m.lathe(BRASS, [(6.5, 22.6), (7.0, 22.8), (7.0, 23.6), (6.4, 23.8)], (0, 0, 0), 20, smooth=30, ao=False)
    m.lathe(BRASS, [(2.4, 25.0), (2.4, 26.2), (1.2, 27.2), (1.2, 27.4), (0, 27.4)], (0, 0, 0), 12, smooth=30, ao=False)
    # the cup below with a warm light and the pointed pendant
    m.lathe(BRASS, [(11.4, -17.0), (11.6, -17.8), (10.8, -18.6), (8.6, -20.2)][::-1], (0, 0, 0), 24, smooth=30, ao=False)
    m.lathe("LampLit", [(10.4, -16.9), (11.4, -17.0)][::-1], (0, 0, 0), 24, smooth=30, ao=False)
    m.lathe(STONE, [(8.6, -20.2), (7.6, -21.6), (5.2, -23.2), (4.4, -24.0)][::-1], (0, 0, 0), 20, smooth=30)
    m.lathe(BRASS, [(4.4, -24.0), (5.1, -24.3), (5.1, -25.0), (4.0, -25.4)][::-1], (0, 0, 0), 16, smooth=30, ao=False)
    m.lathe("LampLit", [(4.0, -25.4), (3.7, -27.0)][::-1], (0, 0, 0), 16, smooth=30, ao=False)
    m.lathe(BRASS, [(4.1, -27.0), (4.3, -27.6), (2.6, -28.6), (1.9, -29.8), (0.9, -31.2), (0.35, -33.4), (0, -36.0)][::-1], (0, 0, 0), 14, smooth=40, ao=False)
    return m


def band_ring(m, r, w, d, n, matrix):
    """A pale hoop with a line of brass on its outside and its inside: w across (radius), d along the axis."""
    first = len(m.objects)
    sec = [(r - w / 2, -d / 2), (r + w * 0.3, -d / 2), (r + w / 2, 0), (r + w * 0.3, d / 2), (r - w / 2, d / 2), (r - w / 2, -d / 2)]
    o = m.lathe(STONE, sec, (0, 0, 0), n, smooth=40, ao=False)
    m.tint(o, lambda p: tuple(v * (0.9 if math.hypot(p.x, p.y) < r else 1.0) for v in (1, 0.98, 0.93)))
    m.lathe(BRASS, [(r + w * 0.42, -d * 0.2), (r + w / 2 + 0.12, 0), (r + w * 0.42, d * 0.2)], (0, 0, 0), n, smooth=60, ao=False)
    for o in m.objects[first:]:
        o.data.transform(matrix)


def hoops():
    m = Big("InstituteHoops")
    band_ring(m, 31, 1.7, 2.0, 38, Matrix.Rotation(0.1, 4, "X"))
    for g, k in ((38, 0.0), (-52, 0.0)):
        band_ring(m, 27, 1.5, 1.9, 29, Matrix.Rotation(math.radians(g), 4, "Z") @ Matrix.Rotation(math.pi / 2, 4, "X"))
    for g in (38, 128, 218, 308):
        a = math.radians(g)
        m.ball(BRASS, (math.cos(a) * 28.2, math.sin(a) * 28.2, 0), 1.0, 6, 4, ao=False)
    return m


def ring():
    """One ring of the course: 9.5 clear, the same on both sides."""
    m = Big("InstituteRing")
    n = 34
    m.lathe("GlowTeal", [(10.2, 1.25), (9.5, 0.8)], (0, 0, 0), n, smooth=30, ao=False)
    m.lathe("GlowTeal", [(9.5, -0.8), (10.2, -1.25)], (0, 0, 0), n, smooth=30, ao=False)
    o = m.lathe(STONE, [(9.5, 0.8), (9.5, -0.8)], (0, 0, 0), n, smooth=30, ao=False)
    m.tint(o, lambda p: (0.9, 0.9, 0.85))
    for q in (1, -1):
        p = [(10.2, 1.25), (10.55, 1.62), (10.95, 1.62), (11.05, 1.35)]
        m.lathe(BRASS, p[::-1] if q > 0 else [(a, -b) for a, b in p], (0, 0, 0), n, smooth=30, ao=False)
    o = m.lathe(STONE, [(11.05, -1.35), (12.3, -1.35), (12.8, -0.9), (12.8, 0.9), (12.3, 1.35), (11.05, 1.35)], (0, 0, 0), n, smooth=30, ao=False)
    m.tint(o, lambda p: (1, 0.98, 0.93) if abs(p.z) > 1 else (0.93, 0.9, 0.84))
    for i in range(8):
        a = i * math.pi / 4
        c, s = math.cos(a), math.sin(a)
        if i % 2 == 0:
            for q in (-1, 1):
                k = [(1.35, 1.3), (1.35, 1.75), (1.0, 1.95), (0.75, 1.95)]
                o = m.lathe(BRASS, [(u, v * q) for u, v in (k if q > 0 else k[::-1])], (c * 11.6, s * 11.6, 0), 8, smooth=30, ao=False)
                spot(m, "LampLit", (c * 11.6, s * 11.6, 1.85 * q), 0.78, q, 8, 0.12)
            m.box(BRASS, (c * 12.9, s * 12.9, 0), (0.7, 2.2, 2.0), math.degrees(a), bevel=0.0, skip="l", ao=False)
        else:
            m.box(BRASS, (c * 12.35, s * 12.35, 0), (1.2, 1.5, 2.9), math.degrees(a), skip="l", ao=False)
    for o in m.objects:
        o.data.transform(Matrix.Rotation(math.pi / 2, 4, "X"))
    return m
