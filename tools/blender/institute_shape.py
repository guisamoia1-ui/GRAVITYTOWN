"""The Gravity Institute, part 1: where everything is, and the tools that its other parts draw with (institute_hall, _decks, _outside,
_small, _solids). Axes are Blender's: x east, y NORTH, z up, origin in the middle of the chamber at the level of the entry (the game's
south z is -y). The chamber is an ellipse; `P(s, off, h)` is the point at the arc length s (0 south, counter-clockwise: east, north,
west), `off` studs outside its line."""
from kit import *

# --- the plan --------------------------------------------------------------------------------------------------------------------
EA, EB = 124.0, 98.0  # half axes of the clear inner ellipse
LOW, TOP, BEAM, APEX = -58.0, 100.0, 118.0, 172.0  # foot of the lower arcade, top of the great arches, springing of the roof, oculus
SPRING, CROWN = 78.0, 95.0  # of the great arches
GALLERY, UPPER, LANDING = 44.0, 74.0, 26.0  # floors of C, of the crescent above it, of E
EYE, EYE_R = (0.0, 8.0), 20.0  # the oculus is over the core
MID, FACE = 4.0, 3.2  # the shell: its middle line is 4 outside the ellipse, its faces 3.2 to either side
WALK = 11.0  # width of the perimeter walk
ENTRY, ENTRY_R = Vector((0, -74, 0)), 27.0  # A
PAD, PAD_R = Vector((-72, -60, 0)), 12.0  # launch pad
DECK_E, DECK_R = Vector((84, 12, LANDING)), 31.0  # E
DECK_D, DECK_DR, UNDER = Vector((80, 6, 108)), 30.0, 102.0  # D: its top, its radius, its underside (the inverted floor)
HOOK = Vector((53, 6, 101))
CORE = Vector((0, 8, 112))
RINGS = [Vector((-50, -42, 16)), Vector((-29, -20, 27)), Vector((-4, 0, 38)), Vector((24, 16, 47)), Vector((52, 24, 50))]

_T = np.linspace(-math.pi / 2, 1.5 * math.pi, 40001)
_X, _Y = EA * np.cos(_T), EB * np.sin(_T)
_S = np.concatenate([[0], np.cumsum(np.hypot(np.diff(_X), np.diff(_Y)))])
ROUND = float(_S[-1])


def angle(s):
    return float(np.interp(s % ROUND, _S, _T))


def N(s):
    """The way out of the chamber at s."""
    t = angle(s)
    return Vector((EB * math.cos(t), EA * math.sin(t), 0)).normalized()


def T(s):
    """The way along the wall, counter-clockwise."""
    n = N(s)
    return Vector((-n.y, n.x, 0))


def P(s, off=0.0, h=0.0):
    t = angle(s)
    n = Vector((EB * math.cos(t), EA * math.sin(t), 0)).normalized()
    return Vector((EA * math.cos(t) + n.x * off, EB * math.sin(t) + n.y * off, h))


def s_of(t):
    while t < -math.pi / 2:
        t += 2 * math.pi
    return float(np.interp(t, _T, _S))


def s_x(x, north=False):
    return s_of(math.acos(x / EA) * (1 if north else -1))


def s_y(y, west=False):
    a = math.asin(y / EB)
    return s_of(math.pi - a if west else a)


def solve(f, lo, hi):
    """Where f changes its sign."""
    a = f(lo)
    for _ in range(50):
        m = (lo + hi) / 2
        if (f(m) > 0) == (a > 0):
            lo = m
        else:
            hi = m
    return (lo + hi) / 2


_e0, _e3, _e7 = s_x(30.5), s_y(-52), s_y(52)
PIERS = [_e0 + (_e3 - _e0) * i / 3 for i in range(3)] + [_e3 + (_e7 - _e3) * i / 4 for i in range(4)] + [_e7 + (ROUND - 2 * _e7) * i / 9 for i in range(10)]
PIERS += [ROUND - PIERS[7 - i] for i in range(1, 8)]
assert len(PIERS) == 24
BAYS = range(23)  # bay i lies between the piers i and i + 1; between the piers 23 and 0 stands the portal
WALL = range(16, 20)  # the bays of the training wall
NORTH = range(7, 16)  # the bays in two storeys behind the gallery
WALL_S = (PIERS[16], PIERS[20])  # north end, south end
C_S = (s_x(80, True), s_x(-80, True))
C2_S = (s_x(60, True), s_x(-45, True))
RIBS = PIERS + [0.0]
# the winding stair at the north end of the wall: middle, inner and outer radius of its way
HELIX_S = 436.0  # north of the training wing, which it leaves free
HELIX, H_IN, H_OUT = P(HELIX_S, -16.2), 7.2, 14.0
# the two training wings at the ends of the wall: (y of the finished face, the way it looks), from the wall out to x = WING_X
WINGS, WING_X, WING_Z = ((46.0, -1), (-46.0, 1)), -86.0, (13.0, 46.0)


def bay(i):
    """Middle and length of a bay along the wall."""
    return (PIERS[i] + PIERS[i + 1]) / 2, PIERS[i + 1] - PIERS[i]


# --- the shell of a big model ----------------------------------------------------------------------------------------------------

class Big(Model):
    """A model whose shadows also see its neighbours, and whose stone is warmed by its lamps (baked, in few steps)."""

    def __init__(self, name):
        super().__init__(name)
        self.neighbours, self.lamps = [], []

    def lamp(self, at, reach=9.0, power=0.5):
        self.lamps.append((Vector(at), reach, power))

    def _occlude(self, tris, reach, rays, ground, strength):
        parts = [tris[m][0] for m in tris if m not in SEE_THROUGH and m not in NO_AO]
        for other in self.neighbours:
            more = other._tris if getattr(other, "_tris", None) else other._triangles(0)
            other._tris = more
            parts += [more[m][0] for m in more if m not in SEE_THROUGH and m not in NO_AO]
        verts = np.concatenate(parts)
        tree = BVHTree.FromPolygons(verts.tolist(), np.arange(len(verts)).reshape(-1, 3).tolist(), all_triangles=True)
        i = np.arange(rays) + 0.5
        phi, r = i * math.pi * (3 - math.sqrt(5)), np.sqrt(i / rays)
        local = np.stack([r * np.cos(phi), r * np.sin(phi), np.sqrt(1 - r * r)], 1)
        lamps = self.lamps + [q for o in self.neighbours for q in getattr(o, "lamps", [])]
        lp = np.array([tuple(q[0]) for q in lamps], np.float32).reshape(-1, 3)
        lr, lw = np.array([q[1] for q in lamps], np.float32), np.array([q[2] for q in lamps], np.float32)
        result = {}
        for m, (co, nor, uv, colour, use) in tris.items():
            if not use.any():
                result[m] = np.ones(len(co), np.float32)
                continue
            key = np.concatenate([np.round(co, 2), np.round(nor, 1)], 1)
            uniq, back = np.unique(key, axis=0, return_inverse=True)
            back = back.reshape(-1)
            first = np.zeros(len(uniq), np.int64)
            first[back] = np.arange(len(back))
            shade, warm = np.ones(len(uniq), np.float32), np.zeros(len(uniq), np.float32)
            p, n = co[first], nor[first]
            s = np.cross(n, np.where(np.abs(n[:, 2:3]) > 0.9, [[1.0, 0, 0]], [[0, 0, 1.0]]))
            s /= np.maximum(1e-6, np.linalg.norm(s, axis=1))[:, None]
            t = np.cross(n, s)
            start = p + n * np.where(use[first] > 1.5, 1.7, 0.08)[:, None]
            for q in range(len(uniq)):
                if not use[first[q]]:
                    continue
                d = local[:, :1] * s[q] + local[:, 1:2] * t[q] + local[:, 2:] * n[q]
                hidden, at = 0.0, start[q].tolist()
                for v in d.tolist():
                    hit = tree.ray_cast(at, v, reach)[3]
                    if hit is not None:
                        hidden += 1 - 0.55 * hit / reach
                shade[q] = 1 - strength * hidden / rays
                if len(lp):
                    away = lp - p[q]
                    far = np.linalg.norm(away, axis=1) + 1e-6
                    k = np.clip(1 - far / lr, 0, 1) ** 1.5 * np.clip((away @ n[q]) / far * 0.75 + 0.35, 0, 1) * lw
                    warm[q] = min(1.0, k.sum())
            warm = np.round(warm * 4) / 4
            shade = np.minimum(1, shade + warm * 0.45)
            deep = 1 - np.round(shade * 15) / 15
            colour *= (1 - warm[back, None] * np.array([[0.0, 0.055, 0.2]], np.float32)) * (1 - deep[back, None] * np.array([[0.0, 0.075, 0.23]], np.float32))
            result[m] = shade[back]
        return result


def bend(m, first, s0, side=1):
    """Lays what was drawn on a flat wall since object `first` around the ellipse. side 1: seen from inside (x to the right, -y into the
    chamber, y = 0 on the ellipse); -1: seen from outside (-y away from it)."""
    for o in m.objects[first:]:
        me = o.data
        co = np.empty(len(me.vertices) * 3, np.float32)
        me.vertices.foreach_get("co", co)
        co = co.reshape(-1, 3)
        t = np.interp((s0 - side * co[:, 0]) % ROUND, _S, _T)
        n = np.stack([EB * np.cos(t), EA * np.sin(t)], 1)
        n /= np.linalg.norm(n, axis=1)[:, None]
        off = co[:, 1] * side
        out = np.stack([EA * np.cos(t) + n[:, 0] * off, EB * np.sin(t) + n[:, 1] * off, co[:, 2]], 1).astype(np.float32)
        me.vertices.foreach_set("co", out.reshape(-1))
        me.update()


def loft(m, material, rows, core, closed=False, ring=False, smooth=30, **kw):
    """Skin over sections: rows[i] is the open line of points of station i, core[i] a point inside there (faces look away from it).
    closed: the last station meets the first; ring: every section is a closed line."""
    n, k = len(rows), len(rows[0])
    verts = [v for row in rows for v in row]
    faces, turn_ = [], 0.0
    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        for q in range(k if ring else k - 1):
            w = (q + 1) % k
            f = (i * k + q, j * k + q, j * k + w, i * k + w)
            a, b, c, d = (Vector(verts[v]) for v in f)
            nn = (c - a).cross(d - b)
            turn_ += nn.dot((a + b + c + d) / 4 - (Vector(core[i]) + Vector(core[j])) / 2)
            if (a - d).length < 1e-4:
                f = (f[0], f[1], f[2])
            elif (b - c).length < 1e-4:
                f = (f[0], f[1], f[3])
            elif (a - b).length < 1e-4:
                f = (f[0], f[2], f[3])
            elif (c - d).length < 1e-4:
                f = (f[0], f[1], f[2])
            faces.append(f)
    if turn_ < 0:
        faces = [f[::-1] for f in faces]
    return m.mesh(material, verts, faces, smooth=smooth, **kw)


def facing(m, material, verts, faces, way, **kw):
    """Flat faces that look along `way` (a vector, or a function of the middle of the face)."""
    out = []
    for f in faces:
        v = [Vector(verts[i]) for i in f]
        nn = Vector((0, 0, 0))
        for i in range(len(v)):
            nn += v[i].cross(v[(i + 1) % len(v)])
        w = way(sum(v, Vector()) / len(v)) if callable(way) else Vector(way)
        out.append(tuple(f) if nn.dot(w) >= 0 else tuple(f)[::-1])
    return m.mesh(material, verts, out, **kw)


# --- slabs: floors and faces of big polished stones with their joints ------------------------------------------------------------------

_CELLS = [(0, 0), (0, 2), (1, 1), (1, 3), (2, 0), (2, 2), (3, 1), (3, 3), (0, 1), (2, 3)]  # of the drawn marble: mostly the pale ones


def slabs(m, material, f, rows, way, gap=0.09, scale=None, tone=(0.93, 1.0), joint=0.6, bend_=0, seed=1, hue=(1.0, 0.972, 0.915), ao=True):
    """Stones in rows: rows = [(v0, v1, [u0, u1, ...]), ...]; f(u, v) gives the point; way: where they look to; scale(v): studs of one
    unit of u. Every stone has a tone of its own; the joints are dark strips in the same plane. bend_: cuts per stone along u."""
    rnd = random.Random(seed)
    marble = material == "MarblePaving"
    verts, faces, tint, uvs = [], [], [], []
    scale = scale or (lambda v: 1.0)

    def quad(u0, u1, v0, v1, shade, cell, cuts):
        k = cuts + 1
        for i in range(k):
            a, b = u0 + (u1 - u0) * i / k, u0 + (u1 - u0) * (i + 1) / k
            q = len(verts)
            for u, v, x, y in ((a, v0, i / k, 0), (b, v0, (i + 1) / k, 0), (b, v1, (i + 1) / k, 1), (a, v1, i / k, 1)):
                verts.append(f(u, v))
                tint.append(shade)
                r, c = cell
                uvs.append(((c + 0.2 + 0.6 * x) / 4, 1 - (r + 0.2 + 0.6 * y) / 4))
            faces.append((q, q + 1, q + 2, q + 3))

    for v0, v1, us in rows:
        g = gap / 2
        for i in range(len(us) - 1):
            a, b = us[i], us[i + 1]
            ga = g / max(0.2, scale((v0 + v1) / 2))
            t = rnd.uniform(*tone)
            quad(a + ga, b - ga, v0 + g, v1 - g, t, _CELLS[rnd.randrange(len(_CELLS))], bend_)
            quad(b - ga, b + ga if i < len(us) - 2 else b, v0 + g, v1 - g, joint, (0, 0), 0)
            if i == 0:
                quad(a, a + ga, v0 + g, v1 - g, joint, (0, 0), 0)
        quad(us[0], us[-1], v0, v0 + g, joint, (0, 0), (len(us) - 1) * (bend_ + 1) - 1)
        quad(us[0], us[-1], v1 - g, v1, joint, (0, 0), (len(us) - 1) * (bend_ + 1) - 1)
    o = facing(m, material, verts, faces, way, uv="own" if marble else "box", ao=ao)
    if ao:
        o["gt_ao"] = 2  # its shadow is taken a little before the face: corners may lie behind a moulding
    if marble:
        # the corners of a turned face keep their own coordinates: they are written by vertex
        layer = o.data.uv_layers.new(name="UVMap")
        for loop in o.data.loops:
            layer.data[loop.index].uv = uvs[loop.vertex_index]
    ca = o.data.color_attributes.new("gt", "BYTE_COLOR", "POINT")
    flat = []
    for t in tint:
        flat += [hue[0] * t, hue[1] * t, hue[2] * t, 1]
    ca.data.foreach_set("color_srgb", flat)
    return o


def even(a, b, size, least=1):
    n = max(least, round(abs(b - a) / size))
    return [a + (b - a) * i / n for i in range(n + 1)]


def disc_floor(m, at, radii, counts, up=True, seed=1, material="MarblePaving", centre=True, arc=(0, 360), spin=0.0):
    """A round floor of rings of stones."""
    x, y, z = at
    a0, a1 = (math.radians(v) for v in arc)
    f = lambda u, v: Vector((x + math.cos(u) * v, y + math.sin(u) * v, z))
    way = (0, 0, 1) if up else (0, 0, -1)
    # a ground under the stones: rings of different counts do not meet exactly
    r = radii[-1] * 0.985
    o = facing(m, "WhiteStone", [(x + math.cos(i * math.pi / 14) * r, y + math.sin(i * math.pi / 14) * r, z - 0.07 * way[2]) for i in range(28)], [tuple(range(28))], way, ao=False)
    m.tint(o, lambda p: (0.84, 0.81, 0.75))
    for i, n in enumerate(counts):
        r0, r1 = radii[i], radii[i + 1]
        full = arc[1] - arc[0] >= 359
        shift = math.radians(spin) + (math.pi / n * (i % 2) if full else 0)
        us = [a0 + shift + (a1 - a0) * q / n for q in range(n + 1)]
        if r0 < 0.01:
            pts = [Vector((x, y, z))] + [f(u, r1) for u in us[:-1]]
            o = facing(m, material, pts, [(0, q, q % n + 1) for q in range(1, n + 1)], way, uv="own")
            layer = o.data.uv_layers.new(name="UVMap")
            for loop in o.data.loops:
                p = o.data.vertices[loop.vertex_index].co
                layer.data[loop.index].uv = (0.125 + (p.x - x) / r1 * 0.075, 0.875 + (p.y - y) / r1 * 0.075)
            m.tint(o, lambda p: (0.98, 0.965, 0.93))
        else:
            slabs(m, material, f, [(r0, r1, us)], way, scale=lambda v: v, bend_=max(0, math.ceil((us[1] - us[0]) / math.radians(11 if r1 > 9 else 18)) - 1), seed=seed * 31 + i)


def inlay(m, material, at, r, w, up=1, segments=48, arc=(0, 360), lift=0.07, squash=1.0, yaw=0.0, **kw):
    """A flat ring let into a floor (its outer radius r, its width w). squash: an ellipse."""
    a0, a1 = (math.radians(v) for v in arc)
    full = arc[1] - arc[0] >= 359.9
    n = max(3, round(segments * (arc[1] - arc[0]) / 360))
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    verts, faces = [], []
    for i in range(n if full else n + 1):
        a = a0 + (a1 - a0) * i / n
        for q in (r - w, r):
            x, y = math.cos(a) * q, math.sin(a) * (r * squash - (r - q))
            verts.append((at[0] + x * c - y * s, at[1] + x * s + y * c, at[2] + lift * up))
    k = len(verts) // 2
    for i in range(n):
        j = (i + 1) % k
        faces.append((i * 2, i * 2 + 1, j * 2 + 1, j * 2))
    return facing(m, material, verts, faces, (0, 0, up), ao=False, **kw)


def patch(m, material, points, way, **kw):
    return facing(m, material, points, [tuple(range(len(points)))], way, ao=False, **kw)


def spot(m, material, at, r, up=1, sides=16, lift=0.09):
    """A flat round plate."""
    return patch(m, material, [(at[0] + math.cos(i * 2 * math.pi / sides) * r, at[1] + math.sin(i * 2 * math.pi / sides) * r, at[2] + lift * up) for i in range(sides)], (0, 0, up))


def medallion(m, at, r, yaw=30.0, up=1, segments=48):
    """The gold orbit of the Institute let into a floor: two rings, an orbit across them with its two moons (GI-00)."""
    inlay(m, BRASS, at, r, r * 0.035, up, segments)
    inlay(m, BRASS, at, r * 0.52, r * 0.03, up, 32, lift=0.09)
    inlay(m, BRASS, at, r * 0.76, r * 0.03, up, 40, squash=0.44, yaw=yaw, lift=0.11)
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    k = r * 0.012
    e = r * 0.74
    patch(m, BRASS, [(at[0] + a * c - b * s, at[1] + a * s + b * c, at[2] + 0.13 * up) for a, b in ((-e, -k), (e, -k), (e, k), (-e, k))], (0, 0, up))
    for q in (-1, 1):
        spot(m, BRASS, (at[0] + q * e * c, at[1] + q * e * s, at[2]), r * 0.075, up, 14, 0.15)
    spot(m, BRASS, at, r * 0.1, up, 14, 0.15)


def chevrons(m, f, way, count=3, size=6.0, step=4.2, thick=1.5, material="GlowTeal"):
    """Arrows that point along +u on a face: f(u, v) is the point, already lifted off the stone; around (0, 0)."""
    h = size / 2
    for i in range(count):
        u = (i - (count - 1) / 2) * step - h / 2
        pts = [(u, -h), (u + thick, -h), (u + thick + h * 0.8, 0), (u + h * 0.8, 0), (u, h), (u + thick, h)]
        facing(m, material, [f(a, b) for a, b in pts], [(0, 1, 2, 3), (3, 2, 5, 4)], way, ao=False)


# --- edges ---------------------------------------------------------------------------------------------------------------------------

def dense(points, step):
    """The same line with points no farther apart than `step`."""
    out = [Vector(points[0])]
    for a, b in zip(points, points[1:]):
        a, b = Vector(a), Vector(b)
        n = max(1, math.ceil((b - a).length / step - 1e-6))
        out += [a.lerp(b, i / n) for i in range(1, n + 1)]
    return out


def along(line):
    """For every point of a line: the way along it and the level way to its right."""
    out = []
    for i, p in enumerate(line):
        d = line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]
        d = d.normalized()
        out.append((d, Vector((d.y, -d.x, 0)).normalized()))
    return out


def cut(line, a, b):
    """The part of a line between two lengths."""
    out, done = [], 0.0
    for p, q in zip(line, line[1:]):
        l = (q - p).length
        if done + l > a + 1e-6 and done < b - 1e-6:
            t0, t1 = max(0, (a - done) / l), min(1, (b - done) / l)
            if not out:
                out.append(p.lerp(q, t0))
            out.append(p.lerp(q, t1))
        done += l
    return out


def length(line):
    return sum((b - a).length for a, b in zip(line, line[1:]))


def bar(m, material, line, w, h, up=0.0, **kw):
    """A square bar along a line (its middle `up` over it)."""
    way = along(line)
    z = Vector((0, 0, 1))
    rows = [[p + r * a * w / 2 + z * (up + b * h / 2) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for p, (d, r) in zip(line, way)]
    return loft(m, material, rows, [p + z * up for p in line], ring=True, smooth=20, **kw)


def post(m, at, yaw, high=4.3, wide=2.1, lamps=(0, 180), glow=True):
    """The stone post of the Institute with a lamp let into it (GI-G)."""
    x, y, z = at
    w = wide / 2
    c = lambda a, b, h: (*(Vector((x, y)) + Vector(turn(a, b, yaw))), z + h)
    sq = lambda r, h: [c(-r, -r, h), c(r, -r, h), c(r, r, h), c(-r, r, h)]
    rows = [sq(w * 1.14, 0), sq(w, 0.65), sq(w, high - 0.75), sq(w * 1.14, high - 0.5), sq(w * 0.7, high)]
    loft(m, "WhiteStone", rows, [(x, y, z + high / 2)] * 5, ring=True, smooth=10)
    facing(m, "WhiteStone", rows[-1], [(0, 1, 2, 3)], (0, 0, 1))
    for side in lamps:
        g = lambda a, h, d: (*(Vector((x, y)) + Vector(turn(a, -w - d, yaw + side))), z + h)
        way = Vector((*turn(0, -1, yaw + side), 0))
        patch(m, BRASS, [g(a * w * 0.5, h, 0.03) for a, h in ((-1, 0.95), (1, 0.95), (1, high - 1.0), (-1, high - 1.0))], way)
        patch(m, "LampLit", [g(a * w * 0.32, h, 0.06) for a, h in ((-1, 1.15), (1, 1.15), (1, high - 1.2), (-1, high - 1.2))], way)
        if glow:
            m.lamp(g(0, 1.6, 0.6), 6.5, 0.42)


def rail(m, line, every=14.0, high=3.3, ends=(True, True), posts=True, kerb=True, mid=True, step=6.5, lamps=(0, 180), closed=False):
    """Brass rail on a stone kerb between posts with lamps (GI-G), along a line on the floor (it may climb)."""
    total = length(line)
    n = max(1, round(total / every))
    at = [total * i / n for i in range(n + 1)]
    for i in range(n):
        a, b = at[i], at[i + 1]
        g = 0.9 if posts else 0.0
        part = dense(cut(line, a + (g if i or ends[0] or closed else 0), b - (g if i < n - 1 or ends[1] or closed else 0)), step)
        ways = along(part)
        up = Vector((0, 0, 1))
        loft(m, BRASS, [[p + r * u + up * (high + v) for u, v in ((-0.24, -0.2), (-0.2, 0.18), (0.2, 0.18), (0.24, -0.2))] for p, (d, r) in zip(part, ways)], [p + up * (high - 0.3) for p in part], smooth=20, ao=False)
        if mid:
            k = len(part)
            verts = [p + up * h for h in (high * 0.5, high * 0.56) for p in part]
            quads = [(j, j + 1, k + j + 1, k + j) for j in range(k - 1)]
            m.mesh(BRASS, verts, quads + [q[::-1] for q in quads], ao=False)
        if kerb:
            way = along(part)
            z = Vector((0, 0, 1))
            loft(m, "WhiteStone", [[p + r * u + z * v for u, v in ((-0.5, 0), (-0.42, 0.62), (0.42, 0.62), (0.5, 0))] for p, (d, r) in zip(part, way)], part, smooth=10)
        k = max(1, round((b - a) / 5.6))
        for j in range(1, k):
            q = cut(line, a + (b - a) * j / k, a + (b - a) * j / k + 0.01)[0]
            m.cylinder(BRASS, q + Vector((0, 0, 0.5 if kerb else 0)), q + Vector((0, 0, high)), 0.2, sides=3, caps=False, smooth=0, ao=False)
    if posts:
        for i, a in enumerate(at):
            if (i == 0 and not ends[0]) or (i == n and (not ends[1] or closed)):
                continue
            part = cut(line, max(0, a - 0.5), min(total, a + 0.5))
            d = part[-1] - part[0]
            post(m, cut(line, min(a, total - 0.02), total)[0], math.degrees(math.atan2(d.y, d.x)), high + 1.0, lamps=lamps)


def bush(m, at, r, seed=1, palette=FRESH, flowers=None, count=15, size=None, high=0.8):
    """A small green: a dark core of few faces under sprays of leaves."""
    c = tuple(v * 0.5 for v in rgb(palette[1]))
    o = m.lathe("Paint", [(r * 0.62, -r * 0.25), (r * 0.7, r * 0.2 * high), (0, r * 0.7 * high)], at, 6, smooth=80, ao=False)
    m.tint(o, lambda p: c)
    return crown(m, at, (r, r, r * high), count, size or r * 0.62, palette, 0, seed, flowers, r * 0.24)


def strands(m, at, yaw, wide, drop, seed=1, palette=DEEP, thin=1.0):
    """Hanging green that comes over an edge in one place: long in the middle, a few thin tails."""
    rnd = random.Random(seed)
    at = Vector(at)
    r, f = Vector((*turn(1, 0, yaw), 0)), Vector((*turn(0, -1, yaw), 0))
    n = max(4, round(wide / 0.95 / thin))
    cards = []
    for i in range(n):
        t = (i + 0.5) / n * 2 - 1
        long_ = drop * (1 - 0.75 * abs(t) ** 1.6) * rnd.uniform(0.45, 1.1) + 1.2
        half = rnd.uniform(1.0, 1.5) * thin
        p = at + r * (t * wide / 2 + rnd.uniform(-0.3, 0.3)) + f * rnd.uniform(0.15, 0.75)
        col, z = (palette if i % 3 else FRESH)[rnd.randrange(4)], 0.35
        light = f + Vector((0, 0, 0.5))
        if long_ > 5.5:
            part = long_ * 0.5
            cards.append((1, p + Vector((0, 0, z - part / 2)), r, (0, 0, 1), half, part / 2, light, col, 0.88, 1.0, 0.06, 0.5))
            z -= part * 0.96
            long_ -= part * 0.96
        cards.append((1, p + Vector((0, 0, z - long_ / 2)), r, (0, 0, 1), half, long_ / 2, light, col, 0.8, 0.96, 0.02, 1))
    return m.cards(cards)


def trough(m, at, wide=5.0, deep=2.6, high=2.2, yaw=0.0, seed=1, flowers=None, hang=0.0, green=True):
    """A planter of the terraces: a plain block with a rim and a line of brass; green in it and, if asked, hanging over its front."""
    x, y, z = at
    c = lambda a, b, h: (*(Vector((x, y)) + Vector(turn(a, b, yaw))), z + h)
    sq = lambda e, h: [c(-wide / 2 - e, -deep / 2 - e, h), c(wide / 2 + e, -deep / 2 - e, h), c(wide / 2 + e, deep / 2 + e, h), c(-wide / 2 - e, deep / 2 + e, h)]
    loft(m, "WhiteStone", [sq(0.12, 0), sq(0, 0.5), sq(0, high - 0.5), sq(0.2, high - 0.35), sq(0.2, high), sq(-0.25, high)], [(x, y, z + high / 2)] * 6, ring=True, smooth=10)
    o = facing(m, "Paint", sq(-0.25, high - 0.12), [(0, 1, 2, 3)], (0, 0, 1), colour="#4a3a2c", ao=False)
    if green:
        n = max(1, round(wide / 2.6))
        for i in range(n):
            a = ((i + 0.5) / n - 0.5) * wide
            bush(m, c(a, 0, high + 0.35), max(deep * 0.62, wide / n * 0.6), seed + i, FRESH if (seed + i) % 3 else DEEP, flowers)
    if hang:
        strands(m, c(0, -deep / 2 - 0.15, high + 0.3), yaw, wide * 0.9, hang, seed)


# --- arches -----------------------------------------------------------------------------------------------------------------------------

def arch_line(half, spring, rise, out=0.0, n=6, legs=(0.0,)):
    """The line of a pointed arch, `out` studs outside its opening: from the left foot over the point to the right foot. The heights of
    `legs` get a point on both sides; the count of points does not depend on `out`."""
    r = (rise * rise + half * half) / (2 * half)
    top = math.acos((r - half) / (r + out))
    left = [(-half - out, z) for z in legs] + [(-half + r - (r + out) * math.cos(top * i / n), spring + (r + out) * math.sin(top * i / n)) for i in range(n + 1)]
    return left + [(-x, z) for x, z in reversed(left[:-1])]


ORDERS = [(0, 0), (0, 1.0), (0.75, 1.75), (1.25, 1.75), (1.25, 2.5), (2.2, 3.2)]  # (outside the opening, towards the viewer)


def orders(m, half, spring, rise, legs, n=6, profile=ORDERS, y=MID, material="WhiteStone", skip=None):
    """The deep mouldings of an arch with its legs, on a flat wall whose middle line is at y (flat space, seen along +y)."""
    lines = [arch_line(half, spring, rise, u, n, legs) for u, v in profile]
    count = len(lines[0])
    verts = [(lines[j][i][0], y - profile[j][1], lines[j][i][1]) for i in range(count) for j in range(len(profile))]
    k, faces = len(profile), []
    for i in range(count - 1):
        for j in range(k - 1):
            faces.append((i * k + j, (i + 1) * k + j, (i + 1) * k + j + 1, i * k + j + 1))
    return m.mesh(material, verts, faces, smooth=25)


def spandrel(m, half, spring, rise, legs, width, top, n=6, u=2.2, y=MID - FACE, material="WhiteStone", foot=True):
    """The wall around an arch from its mouldings to the edges of its bay and up to `top` (flat space, looks along -y)."""
    line = arch_line(half, spring, rise, u, n, legs)
    w, k = width / 2, len(legs)
    verts, faces = [], []

    def quad(*p):
        q = len(verts)
        verts.extend((x, y, z) for x, z in p)
        faces.append((q, q + 1, q + 2, q + 3))

    zs = list(legs) + [spring, top]
    for a, b in zip(zs, zs[1:]):
        quad((-w, a), (-half - u, a), (-half - u, b), (-w, b))
        quad((half + u, a), (w, a), (w, b), (half + u, b))
    arc = line[k:len(line) - k]
    for p, q in zip(arc, arc[1:]):
        quad(p, q, (q[0], top), (p[0], top))
    return m.mesh(material, verts, faces)


def thin_arch(m, material, half, spring, rise, legs, out, wide, y, n=6, **kw):
    """A flat strip along an arch, facing -y: lines of brass."""
    a, b = arch_line(half, spring, rise, out, n, legs), arch_line(half, spring, rise, out + wide, n, legs)
    verts = [(p[0], y, p[1]) for p in a] + [(p[0], y, p[1]) for p in b]
    k = len(a)
    return facing(m, material, verts, [(i, i + 1, k + i + 1, k + i) for i in range(k - 1)], (0, -1, 0), ao=False, **kw)


def rod(m, material, points, w, d, **kw):
    """A square bar in a flat wall (x, y, z points in a plane y = const): width w in the plane, depth d."""
    p = [Vector(q) for q in points]
    rows = []
    for i, q in enumerate(p):
        t = (p[min(i + 1, len(p) - 1)] - p[max(i - 1, 0)]).normalized()
        n = Vector((-t.z, 0, t.x))
        rows.append([q + n * a * w / 2 + Vector((0, b * d / 2, 0)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return loft(m, material, rows, p, ring=True, smooth=20, **kw)


def contour(m, material, plan, levels, core=(0, MID), smooth=25, **kw):
    """A band around a pier: plan = [(x, y), ...] its line from one opening to the next, levels = [(out, z), ...] its section."""
    n = len(plan)
    ways = []
    for i in range(n):
        a, b = Vector(plan[max(0, i - 1)]), Vector(plan[min(n - 1, i + 1)])
        t = (b - a).normalized()
        ways.append(Vector((t.y, -t.x)))
    rows = [[(plan[i][0] + ways[i].x * o, plan[i][1] + ways[i].y * o, z) for o, z in levels] for i in range(n)]
    zm = (levels[0][1] + levels[-1][1]) / 2
    return loft(m, material, rows, [(core[0], core[1], zm)] * n, smooth=smooth, **kw)


# the line of a pier seen from inside, from the opening on its left to the one on its right (half width 3.4)
PIER = [(-3.4, MID), (-3.4, 2.6), (-2.1, 0.7), (-0.95, -0.45), (0.95, -0.45), (2.1, 0.7), (3.4, 2.6), (3.4, MID)]
