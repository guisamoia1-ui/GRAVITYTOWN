"""guardian: the training guardian of the Institute (board GT-P03-BOSS-01). Made by people: a dark ball in a cage of brass with one large
eye, held in four thick shells of engraved ivory that close to a ball before it leaps and stand wide open when it has missed. The client
moves every piece (CreatureLook); here each lies around the middle of the guardian and looks along -y.
`blend.sh guardian [GuardianCore ...] [GuardianSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

NAVY, NAVY_DARK, NAVY_LIGHT = "#1d3358", "#101d36", "#35568a"
INNER, OUTER = 2.5, 3.2  # radii of a shell
SHELL, GROOVE = "#efe7d3", "#b9a67e"


def ahead(theta, phi, r):
    """A point of a sphere: theta degrees away from the way it looks (-y), phi around that way from straight up."""
    a, b = math.radians(theta), math.radians(phi)
    return Vector((math.sin(a) * math.sin(b) * r, -math.cos(a) * r, math.sin(a) * math.cos(b) * r))


def facing(at, n, spin=0.0):
    """The frame of a small thing that lies on a surface: its z along `n`."""
    return Matrix.Translation(at) @ n.to_track_quat("Z", "Y").to_matrix().to_4x4() @ Matrix.Rotation(math.radians(spin), 4, "Z")


def core():
    m = Model("GuardianCore")
    r = 1.72
    o = m.ball("Paint", (0, 0, 0), r, 24, 14, colour=NAVY, ao=False)
    m.tint(o, lambda p: mix(NAVY_DARK, NAVY_LIGHT, min(1, max(0, 0.42 + p.z / r * 0.42))))
    turn = Matrix.Rotation(math.radians(90), 4, "X")  # a ring that lies flat then looks along -y
    flat = lambda w, h: [(BRASS, [(0, -w), (h, -w * 0.7), (h, w * 0.7), (0, w)])]
    for lean in (0, 90):  # the cage: two hoops from front to back, one around the waist
        band(m, r - 0.02, flat(0.16, 0.13), circle(28), matrix=Matrix.Rotation(math.radians(45 + lean), 4, "Y"), ao=False)
    band(m, r - 0.02, flat(0.13, 0.11), circle(28), matrix=turn, ao=False)
    # the eye: a deep socket of brass, the lens, and the sign of the institute over it
    front = Matrix.Translation((0, -1.18, 0)) @ turn
    line = [(1.34, 0.0), (1.4, 0.24), (1.28, 0.5), (1.08, 0.66), (0.92, 0.6), (0.86, 0.4)]
    o = m.lathe(BRASS, line, (0, 0, 0), 28, smooth=40, ao=False)
    o.data.transform(front)
    o = m.lathe("GlowOwn", [(0.88, 0.36), (0.78, 0.56), (0.5, 0.7), (0, 0.76)], (0, 0, 0), 24, smooth=80, ao=False)
    o.data.transform(front)
    o = m.lathe("Paint", [(0.3, 0.72), (0.24, 0.82), (0, 0.84)], (0, 0, 0), 16, smooth=50, colour=NAVY_DARK, ao=False)
    o.data.transform(front)
    for i in range(4):  # cross hairs
        cube(m, BRASS, front @ Matrix.Rotation(TAU * i / 4, 4, "Z") @ Matrix.Translation((0.62, 0, 0.72)) @ Matrix.Rotation(math.radians(24), 4, "Y"), (0.52, 0.07, 0.07), skip="d", ao=False)
    for i in range(12):  # studs on the socket
        p = Matrix.Rotation(TAU * (i + 0.5) / 12, 4, "Z") @ Matrix.Translation((1.24, 0, 0.53))
        o = m.ball(BRASS, (0, 0, 0), 0.085, 6, 4, ao=False)
        o.data.transform(front @ p)
    # the back: a bronze lock, and the seats of the four arms
    o = m.lathe("CopperMetal", [(0.8, 0), (0.7, 0.26), (0.42, 0.34), (0.34, 0.5), (0, 0.52)], (0, 0, 0), 16, smooth=40, ao=False)
    o.data.transform(Matrix.Translation((0, 1.5, 0)) @ Matrix.Rotation(math.radians(-90), 4, "X"))
    for i in range(4):
        n = ahead(90, 45 + 90 * i, 1)
        o = m.lathe(BRASS, [(0.52, 0), (0.46, 0.2), (0.3, 0.28), (0.26, 0.28)], (0, 0, 0), 12, smooth=40, ao=False)
        o.data.transform(facing(n * (r - 0.06), n))
    m.fold({"CopperMetal": BRASS})
    m.save(ao=0.3, reach=3, ground=None, preview=[((3.2, -7.5, 2.2), (0, 0, 0), 34), ((-4, 6, 3), (0, 0, 0), 34)])


def frame():
    """The wheel the core turns in, with teeth and eight small lights: what one sees of its works when it is open."""
    m = Model("GuardianRing")
    r = 2.12
    turn = Matrix.Rotation(math.radians(90), 4, "X")
    band(m, r, [(BRASS, [(0.14, -0.2), (0.14, 0.2), (-0.14, 0.2), (-0.14, -0.2), (0.14, -0.2)])], circle(36), matrix=turn, ao=False)
    band(m, r + 0.15, [("Paint", [(0, -0.1), (0.03, 0.1)])], circle(36), matrix=turn, ao=False)
    for i in range(24):
        cube(m, BRASS, turn @ around(i * 15, r + 0.22), (0.24, 0.26, 0.26), skip="b", ao=False)
    for i in range(8):
        cube(m, "GlowOwn", turn @ around(i * 45 + 22.5, r) @ Matrix.Translation((0, 0, 0.2)), (0.36, 0.14, 0.06), skip="d", ao=False)
    for i in range(4):  # spokes that take it to the cage
        cube(m, BRASS, turn @ around(i * 90 + 45, r - 0.34), (0.16, 0.5, 0.2), ao=False)
    m.save(ao=0.3, reach=2, ground=None, preview=[((3.2, -7.5, 2.2), (0, 0, 0), 34)])


def shell():
    """One of four: from the eye to the back, a quarter of the way round, with its arm. It stands for straight up; the client turns it."""
    m = Model("GuardianPlate")
    half, t0, t1, rows, cols = 43.0, 30.0, 150.0, 12, 8
    def wide(t):  # how far to the side it goes at this theta: cut at both ends
        k = (t - t0) / (t1 - t0)
        return half * min(1, 0.72 + 1.7 * k, 0.6 + 2.4 * (1 - k))
    def sheet(r, grow, lift, a=t0, b=t1):
        v = []
        for i in range(rows + 1):
            t = a + (b - a) * i / rows
            w = wide(min(t1, max(t0, t))) + grow
            for j in range(cols + 1):
                u = -1 + 2 * j / cols
                v.append(ahead(t, w * u, r + lift * (1 - u * u) * math.sin(math.pi * i / rows) ** 0.5))
        return v
    n = cols + 1
    quads = [(i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j) for i in range(rows) for j in range(cols)]
    inset = sheet(OUTER, -2.6, 0.08, t0 + 2.6, t1 - 2.6)
    o = m.mesh("Paint", inset, quads, smooth=60, colour=SHELL)
    m.tint(o, lambda p: mix("#cdbf9f", "#fbf5e6", min(1, max(0, 0.25 + (p.z - 1.2) / 2.0))))
    rim = [i for i in range(n)] + [i * n + cols for i in range(1, rows + 1)] + [rows * n + j for j in range(cols - 1, -1, -1)] + [i * n for i in range(rows - 1, 0, -1)]
    edge, low = sheet(OUTER - 0.1, 0, 0), sheet(INNER, 0.5, 0)
    k = len(rim)
    hem = [edge[i] * 1.012 for i in rim] + [inset[i] for i in rim]
    m.mesh(BRASS, hem, [(i, (i + 1) % k, k + (i + 1) % k, k + i) for i in range(k)], smooth=30, ao=False)
    side = [edge[i] * 1.012 for i in rim] + [low[i] for i in rim]
    m.mesh(BRASS, side, [(i, (i + 1) % k, k + (i + 1) % k, k + i)[::-1] for i in range(k)], smooth=30, ao=False)
    o = m.mesh("Paint", low, [q[::-1] for q in quads], smooth=60, colour=NAVY_DARK, ao=False)
    # inside: ribs of brass and two lights that tell how it feels
    for t in (58, 90, 122):
        a = [ahead(t, u * wide(t) * 0.92, INNER - 0.02) for u in (-1, -0.5, 0, 0.5, 1)]
        for p, q in zip(a, a[1:]):
            m.cylinder(BRASS, p, q, 0.1, sides=5, caps=False, ao=False)
    for s in (-1, 1):
        a = [ahead(t, s * wide(t) * 0.55, INNER - 0.1) for t in (66, 82)]
        m.cylinder("GlowOwn", a[0], a[1], 0.09, sides=6, ao=False)
    # outside: a seam and the sign, cut into the ivory and filled with bronze
    def cut(points, w):
        v, f = [], []
        for i, p in enumerate(points):
            q, n_ = (points[min(len(points) - 1, i + 1)] - points[max(0, i - 1)]).normalized(), p.normalized()
            side_ = q.cross(n_).normalized() * w
            v += [p - side_, p + side_]
            if i:
                a = i * 2
                f.append((a - 2, a - 1, a + 1, a))
        m.mesh("Paint", v, f, colour=GROOVE, ao=False, smooth=30)
        m.mesh("Paint", v, [q[::-1] for q in f], colour=GROOVE, ao=False, smooth=30)
    top = lambda t, u: ahead(t, wide(t) * u, OUTER + 0.095 * (1 - u * u) + 0.012)
    for s in (-1, 1):
        cut([top(t, s * 0.66) for t in range(46, 133, 8)], 0.028)
    cut([top(46, u) for u in (-0.66, -0.3, 0, 0.3, 0.66)], 0.028)
    cut([top(130, u) for u in (-0.66, -0.3, 0, 0.3, 0.66)], 0.028)
    cut([top(t, 0) for t in range(58, 120, 10)], 0.034)
    for a, b in (((70, 0.0), (86, 0.38)), ((70, 0.0), (86, -0.38)), ((106, 0.0), (88, 0.38)), ((106, 0.0), (88, -0.38))):  # an arrow up and an arrow down
        cut([top(a[0] + (b[0] - a[0]) * i / 3, a[1] + (b[1] - a[1]) * i / 3) for i in range(4)], 0.034)
    for t in (50, 126):
        for s in (-1, 1):
            p = top(t, s * 0.84)
            o = m.ball(BRASS, p, 0.09, 6, 4, ao=False)
    # the arm: closed it hides in the core, open it carries the shell
    up = Vector((0, 0, 1))
    m.cylinder("CopperMetal", up * 0.25, up * (INNER + 0.05), 0.2, sides=8, ao=False)
    m.cylinder(BRASS, up * (INNER - 0.5), up * (INNER + 0.02), 0.3, 0.42, 10, ao=False)
    for s in (-1, 1):
        m.cylinder(BRASS, up * 1.2 + Vector((0, s * 0.34, 0)), up * (INNER + 0.04) + Vector((0, s * 0.9, 0)), 0.08, sides=5, ao=False)
    m.fold({"CopperMetal": BRASS})
    m.save(ao=0.3, reach=2, ground=None, preview=[((3, -6, 7), (0, 0, 2), 34), ((2, -6, -2), (0, 0, 2), 34)])


def look(name, out, lean):
    """The whole guardian as the client puts it together."""
    parts = [("GuardianCore", Matrix.Identity(4)), ("GuardianRing", Matrix.Translation((0, 0.1, 0)))]
    for i in range(4):
        q = Matrix.Rotation(math.radians(45 + 90 * i), 4, "Y")
        parts.append(("GuardianPlate", q @ Matrix.Translation((0, 0, out)) @ Matrix.Rotation(math.radians(lean), 4, "X")))
    return show(name, parts, [((3.5, -11, 2.5), (0, 0, 0), 36)])


def sheet():
    look("GuardianClosed", 0.0, 0)
    look("GuardianOpen", 1.7, -24)


if __name__ == "__main__":
    main({"GuardianCore": core, "GuardianRing": frame, "GuardianPlate": shell}, {"GuardianSheet": sheet})
