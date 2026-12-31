"""isles_clay: the workshop of the distant islands (isles.py). Rock is modelled as a volume (a signed field on a grid, numpy), turned
into a surface, cut down to a budget with crisp facets, and painted face by face; buildings, crystals and water are small meshes.
All light that the engine does not give at this distance (contact shadows with a long reach, cast shadows, air, glow of nearby
lights) is baked into the vertex colours of `Paint`. Axes of Blender: x right, y back, z up; the front looks along -y."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from gtlib import *

SUN = np.array([-0.42, -0.62, 0.66]) / np.linalg.norm([-0.42, -0.62, 0.66])  # towards the sun: game (-0.42, 0.66, 0.62)
CLOUD, AIR, VIOLET = "#c9dcf0", "#aed2f4", "#6c74b4"


def hx(c):
    return np.array(rgb(c) if isinstance(c, str) else c, np.float64)


def mix(a, b, t):
    a, b = hx(a) if isinstance(a, (str, tuple)) else a, hx(b) if isinstance(b, (str, tuple)) else b
    t = np.asarray(t, np.float64)
    return a + (b - a) * (t[..., None] if t.ndim else t)


def ramp(t, *stops):
    """stops: (place, colour), ...: a colour for every value of t."""
    t = np.asarray(t, np.float64)
    cs = np.array([hx(c) for _, c in stops])
    return np.stack([np.interp(t, [p for p, _ in stops], cs[:, i]) for i in range(3)], -1)


def smooth(a, b, x):
    t = np.clip((np.asarray(x, np.float64) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# --- noise --------------------------------------------------------------------------------------------------------------------

_T = np.random.default_rng(7).random((64, 64, 64), np.float32)


def noise(x, y, z=0.0, seed=0):
    """Smooth noise from -1 to 1; the arrays may be broadcast against each other."""
    out = 0
    p = []
    for v, k in ((x, 13.7), (y, 7.31), (z, 3.77)):
        v = np.asarray(v, np.float32) + seed * k
        i = np.floor(v).astype(np.int32)
        f = v - i
        p.append((i, f * f * (3 - 2 * f)))
    (i, a), (j, b), (k, c) = p
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = (a if dx else 1 - a) * (b if dy else 1 - b) * (c if dz else 1 - c)
                out = out + w * _T[(i + dx) & 63, (j + dy) & 63, (k + dz) & 63]
    return out * 2 - 1


# --- volumes ------------------------------------------------------------------------------------------------------------------

class Clay:
    """A volume: negative inside. Makers add to it; `mesh` gives its surface."""

    def __init__(self, lo, hi, step):
        self.lo, self.step = np.array(lo, float), float(step)
        self.n = [int(math.ceil((hi[a] - lo[a]) / step)) + 1 for a in range(3)]
        self.ax = [(lo[a] + np.arange(self.n[a]) * step).astype(np.float32) for a in range(3)]
        self.f = np.full(self.n, 1000.0, np.float32)

    def put(self, fn, lo=None, hi=None, how="add", k=0.0):
        s = []
        for a in range(3):
            i = 0 if lo is None else max(0, int((lo[a] - self.lo[a]) / self.step))
            j = self.n[a] if hi is None else min(self.n[a], int((hi[a] - self.lo[a]) / self.step) + 2)
            if j <= i:
                return self
            s.append(slice(i, j))
        s = tuple(s)
        g = fn(self.ax[0][s[0]][:, None, None], self.ax[1][s[1]][None, :, None], self.ax[2][s[2]][None, None, :])
        old = self.f[s]
        if how == "add":
            if k > 0:
                h = np.clip(0.5 + 0.5 * (old - g) / k, 0, 1)
                self.f[s] = old + (g - old) * h - k * h * (1 - h)
            else:
                self.f[s] = np.minimum(old, g)
        elif how == "cut":
            self.f[s] = np.maximum(old, -g)
        return self

    def at(self, p):
        """The field at points (n x 3)."""
        q = (np.asarray(p) - self.lo) / self.step
        i = np.floor(q).astype(int)
        t = q - i
        out = np.zeros(len(q))
        inside = np.all((i >= 0) & (i < np.array(self.n) - 1), 1)
        i = np.clip(i, 0, np.array(self.n) - 2)
        for d in range(8):
            o = np.array([d & 1, d >> 1 & 1, d >> 2 & 1])
            out += np.prod(np.where(o, t, 1 - t), 1) * self.f[i[:, 0] + o[0], i[:, 1] + o[1], i[:, 2] + o[2]]
        return np.where(inside, out, 1000.0)

    def strata(self, step, amount, seed=0):
        """Level ledges all around, as in a canyon."""
        w = (self.ax[2][None, None, :] + 8 * noise(self.ax[0][:, None, None] / 70, self.ax[1][None, :, None] / 70, 0.2, seed)) / step
        self.f += amount * (np.abs(w - np.floor(w) - 0.5) * 4 - 1)
        return self

    def top(self, x, y, below=1e9):
        """The height of the ground at a place (None where there is none)."""
        i, j = int(round((x - self.lo[0]) / self.step)), int(round((y - self.lo[1]) / self.step))
        if not (0 <= i < self.n[0] and 0 <= j < self.n[1]):
            return None
        k = np.nonzero((self.f[i, j] < 0) & (self.ax[2] < below))[0]
        if len(k) == 0:
            return None
        k = k[-1]
        a, b = float(self.f[i, j, k]), float(self.f[i, j, min(k + 1, self.n[2] - 1)])
        return float(self.ax[2][k]) + (self.step * a / (a - b) if b > 0 else 0)

    def brink(self, x, y, way=(0, -1), fall=26.0):
        """Walks from a place over its ground until the ground ends: (x, y, z) of that edge."""
        z = self.top(x, y)
        if z is None:
            raise ValueError("no ground at %.0f, %.0f" % (x, y))
        for _ in range(400):
            q = self.top(x + way[0] * 3, y + way[1] * 3)
            if q is None or q < z - fall:
                break
            x, y, z = x + way[0] * 3, y + way[1] * 3, q
        return x, y, z

    def mesh(self):
        """Surface nets: one point in every cell that the surface crosses, one quad for every edge."""
        f = self.f
        f[0], f[-1], f[:, 0], f[:, -1], f[:, :, 0], f[:, :, -1] = (9.0,) * 6
        inside = f < 0
        c = sum(inside[i:self.n[0] - 1 + i, j:self.n[1] - 1 + j, k:self.n[2] - 1 + k].astype(np.int8) for i in (0, 1) for j in (0, 1) for k in (0, 1))
        cell = np.nonzero((c > 0) & (c < 8))
        ids = np.full(c.shape, -1, np.int32)
        ids[cell] = np.arange(len(cell[0]))
        pos, count = np.zeros((len(cell[0]), 3)), np.zeros(len(cell[0]))
        base = np.stack(cell, 1)
        for axis in range(3):
            o1, o2 = [a for a in range(3) if a != axis]
            for u in (0, 1):
                for v in (0, 1):
                    a = np.zeros(3, int)
                    a[o1], a[o2] = u, v
                    b = a.copy()
                    b[axis] = 1
                    fa, fb = f[tuple((base + a).T)], f[tuple((base + b).T)]
                    hit = (fa < 0) != (fb < 0)
                    t = fa[hit] / (fa[hit] - fb[hit])
                    p = np.repeat(a[None].astype(float), hit.sum(), 0)
                    p[:, axis] = t
                    pos[hit] += p
                    count[hit] += 1
        verts = (base + pos / count[:, None]) * self.step + self.lo
        quads = []
        for axis in range(3):
            o1, o2 = (axis + 1) % 3, (axis + 2) % 3
            s0, s1 = [slice(None)] * 3, [slice(None)] * 3
            s0[axis], s1[axis] = slice(0, -1), slice(1, None)
            e = np.stack(np.nonzero(inside[tuple(s0)] != inside[tuple(s1)]), 1)
            e = e[(e[:, o1] > 0) & (e[:, o2] > 0) & (e[:, o1] < self.n[o1] - 1) & (e[:, o2] < self.n[o2] - 1)]
            q = []
            for u, v in ((-1, -1), (0, -1), (0, 0), (-1, 0)):
                w = e.copy()
                w[:, o1] += u
                w[:, o2] += v
                q.append(ids[tuple(w.T)])
            q = np.stack(q, 1)
            out = inside[tuple(e.T)]
            quads.append(np.where(out[:, None], q, q[:, ::-1]))
        return verts, np.concatenate(quads)


def spline(pts, radii, n):
    """Points and radii of a smooth line through some points."""
    p = np.array([[*a, r] for a, r in zip(pts, radii)], float)
    q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for t in np.linspace(0, len(p) - 1 - 1e-6, n + 1):
        i, u = int(t) + 1, t - int(t)
        a, b, c, d = q[i - 1], q[i], q[i + 1], q[i + 2]
        out.append(0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    out = np.array(out)
    return out[:, :3], np.maximum(out[:, 3], 0.5)


def tusk(clay, pts, radii, n=18, wide=1.0, bump=0.14, grain=34.0, plates=0.0, step=46.0, seed=0, k=0.0):
    """A limb of rock or wood along a line, `wide` times deeper (y) than thick; plates: overlapping layers across it."""
    p, r = spline(pts, radii, n)
    run = 0.0
    for i in range(n):
        a, b, ra, rb = p[i], p[i + 1], r[i], r[i + 1]
        d = b - a
        length = float(np.linalg.norm(d))
        far = max(ra, rb) * 1.4 * max(1, wide) + clay.step * 2

        def one(X, Y, Z, a=a, d=d, ra=ra, rb=rb, length=length, run=run):
            x, y, z = X - a[0], Y - a[1], Z - a[2]
            t = np.clip((x * d[0] + y * d[1] + z * d[2]) / (length * length), 0, 1)
            rr = ra + (rb - ra) * t
            q = np.sqrt((x - t * d[0]) ** 2 + ((y - t * d[1]) / wide) ** 2 + (z - t * d[2]) ** 2) - rr
            if bump:
                q = q + rr * bump * noise(X / grain, Y / grain, Z / grain, seed)
            if plates:
                w = (run + t * length + 9 * noise(X / 30, Y / 30, Z / 30, seed + 3)) / step
                q = q + rr * plates * ((w - np.floor(w)) - 0.5)
            return q
        clay.put(one, np.minimum(a, b) - far, np.maximum(a, b) + far, k=k)
        run += length
    return p, r


def blob(clay, at, r, bump=0.2, grain=24.0, seed=0, k=0.0, how="add"):
    r = np.array([r] * 3 if np.isscalar(r) else r, float)
    small = float(r.min())

    def one(X, Y, Z):
        return (np.sqrt(((X - at[0]) / r[0]) ** 2 + ((Y - at[1]) / r[1]) ** 2 + ((Z - at[2]) / r[2]) ** 2) - 1) * small + (small * bump * noise(X / grain, Y / grain, Z / grain, seed) if bump else 0)
    clay.put(one, np.array(at) - r * 1.35 - clay.step * 2, np.array(at) + r * 1.35 + clay.step * 2, how=how, k=k)


def land(rock, turf, at, r, top, deep, seed, spikes=9, lobes=0.2, base=26, lip=13, over=8, turn=0, rise=None, strata=0.0, flute=7.0, slim=1.0):
    """A floating plate: a cap with a hanging lip, cliffs that lean in, and a cluster of deep pointed stalactites with flat sides.
    rise(x, y): how much higher its top is there."""
    rng = np.random.default_rng(seed)
    (cx, cy), (rx, ry) = at, r
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    pins = []
    for i in range(spikes):
        q = math.sqrt((i + 0.25) / spikes) * 0.86
        g = i * 2.39996 + seed
        px, py = q * math.cos(g) * rx, q * math.sin(g) * ry
        d = deep * (1 - 0.6 * q ** 1.4) * (1.0 if i == 0 else rng.uniform(0.62, 1.12))
        w = min(rx, ry) * rng.uniform(0.42, 0.62) * (1 - 0.3 * q) * slim * (1.25 if i == 0 else 1)
        sides = int(rng.integers(5, 7))
        turned = rng.uniform(0, 6.28)
        ns = [(math.cos(turned + (k + rng.uniform(-0.2, 0.2)) * 2 * math.pi / sides), math.sin(turned + (k + rng.uniform(-0.2, 0.2)) * 2 * math.pi / sides)) for k in range(sides)]
        pins.append((cx + px * c - py * s, cy + px * s + py * c, d, w, ns))

    def two(X, Y):
        u, v = (X - cx) * c + (Y - cy) * s, -(X - cx) * s + (Y - cy) * c
        a, b = u / rx, v / ry
        q = np.sqrt(a * a + b * b) + 1e-5
        big = 1 + lobes * noise(a / q * 1.4, b / q * 1.4, 0.3, seed) + lobes * 0.55 * noise(a / q * 4.2, b / q * 4.2, 0.7, seed + 9)
        edge = (q / big - 1) * np.sqrt(u * u + v * v) / q
        z = top + (rise(X, Y) if rise else 0)
        low = np.full(np.broadcast(X, Y).shape, 0.0, np.float32) - base
        for px, py, d, w, ns in pins:
            m = np.max(np.stack([(X - px) * nx + (Y - py) * ny for nx, ny in ns]), 0)
            low = np.minimum(low, -d + m * d / w)
        return edge, z, top + low

    def stone(X, Y, Z):
        edge, z, low = two(X, Y)
        e = edge + 7 + 0.07 * (z - Z)
        if flute:
            e = e + flute * noise(X / 26, Y / 26, Z / 130, seed + 2)
        if strata:
            w = (Z + 7 * noise(X / 60, Y / 60, 0.0, seed + 4)) / 34
            e = e + strata * (np.abs(w - np.floor(w) - 0.5) * 4 - 1)
        return np.maximum(np.maximum(e, Z - z + 4), (low - Z) * 0.45)

    def cap(X, Y, Z):
        edge, z, low = two(X, Y)
        hang = lip * (1 + 0.8 * noise(X / 21, Y / 21, 0.0, seed + 6))
        return np.maximum(np.maximum(edge - over + 4 * noise(X / 17, Y / 17, 0.0, seed + 7), Z - z), z - hang - Z)
    m = max(rx, ry) * (1 + 1.6 * lobes) + over + 12
    high = 260 if rise else 12
    rock.put(stone, (cx - m, cy - m, top - deep * 1.25 - 10), (cx + m, cy + m, top + high))
    if turf is not None:
        turf.put(cap, (cx - m, cy - m, top - lip * 2.5), (cx + m, cy + m, top + high))
    return two


# --- small meshes -------------------------------------------------------------------------------------------------------------

def _grid(rows):
    """Quads between rows of points (closed around): vertices and triangles."""
    n, k = len(rows), len(rows[0])
    v = np.array(rows, float).reshape(-1, 3)
    f = []
    for i in range(n - 1):
        for j in range(k):
            a, b, c, d = i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j
            f += [(a, b, c), (a, c, d)]
    return v, f


class Isle:
    """One island: collects painted meshes, bakes the light over all of them, saves."""

    def __init__(self, name, yaw=None, seed=1):
        self.name, self.parts, self.lights = name, [], []
        self.rng = np.random.default_rng(seed)
        a = math.radians(-(yaw or 0))  # the sun as this island sees it where it stands
        self.sun = None if yaw is None else np.array([SUN[0] * math.cos(a) - SUN[1] * math.sin(a), SUN[0] * math.sin(a) + SUN[1] * math.cos(a), SUN[2]])

    def part(self, v, f, c, mat="Paint", smooth=None, bake=1.0):
        """c: one colour, one for each vertex, or one for each corner of each triangle (m x 3 x 3)."""
        v, f = np.array(v, float).reshape(-1, 3), np.array(f, int).reshape(-1, 3)
        if isinstance(c, str) or np.ndim(c) == 1:
            c = np.tile(hx(c), (len(f), 3, 1))
        elif np.ndim(c) == 2:
            c = np.asarray(c)[f]
        self.parts.append(dict(v=v, f=f, c=np.array(c, float), mat=mat, smooth=smooth, bake=bake))

    def clay(self, clay, triangles, paint, hide=(), mat="Paint", bake=1.0, smooth=None):
        """The surface of a volume, without what lies inside other volumes, cut down to a number of triangles and painted by
        paint(P, N, R, C): corners, normals, a random number and the middle of each face, repeated for its three corners."""
        v, q = clay.mesh()
        mid = v[q].mean(1)
        keep = np.ones(len(q), bool)
        for other, margin in hide:
            keep &= other.at(mid) > -margin
        q = q[keep]
        used, q = np.unique(q, return_inverse=True)
        q = q.reshape(-1, 4)
        v = v[used]
        me = bpy.data.meshes.new("clay")
        me.vertices.add(len(v))
        me.vertices.foreach_set("co", v.astype(np.float32).reshape(-1))
        me.loops.add(len(q) * 4)
        me.loops.foreach_set("vertex_index", q.astype(np.int32).reshape(-1))
        me.polygons.add(len(q))
        me.polygons.foreach_set("loop_start", np.arange(len(q), dtype=np.int32) * 4)
        me.update(calc_edges=True)
        me.validate()
        o = bpy.data.objects.new("clay", me)
        bpy.context.scene.collection.objects.link(o)
        d = o.modifiers.new("less", "DECIMATE")
        d.ratio, d.use_collapse_triangulate = min(1.0, triangles / (2 * len(q))), True
        dg = bpy.context.evaluated_depsgraph_get()
        out = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
        out.calc_loop_triangles()
        co = np.empty(len(out.vertices) * 3, np.float32)
        out.vertices.foreach_get("co", co)
        tri = np.empty(len(out.loop_triangles) * 3, np.int32)
        out.loop_triangles.foreach_get("vertices", tri)
        bpy.data.objects.remove(o)
        bpy.data.meshes.remove(me)
        bpy.data.meshes.remove(out)
        self.skin(co.reshape(-1, 3).astype(float), tri.reshape(-1, 3), paint, mat, bake, smooth)
        return self

    def skin(self, v, f, paint, mat="Paint", bake=1.0, smooth=None):
        v, f = np.array(v, float), np.array(f, int)
        t = v[f]
        n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
        size = np.linalg.norm(n, axis=1)
        f, t, n = f[size > 1e-6], t[size > 1e-6], n[size > 1e-6] / size[size > 1e-6][:, None]
        c = paint(t.reshape(-1, 3), np.repeat(n, 3, 0), np.repeat(self.rng.random(len(f)), 3), np.repeat(t.mean(1), 3, 0))
        self.parts.append(dict(v=v, f=f, c=np.clip(c, 0, 1).reshape(-1, 3, 3), mat=mat, smooth=smooth, bake=bake))

    def puffs(self, clumps, paint, hide=(), jag=0.13, small=30.0, bake=1.0):
        """Foliage: clumps (x, y, z, (rx, ry, rz)) of a few faces each, round to the eye; what is inside another is left out."""
        g = (1 + math.sqrt(5)) / 2
        v0 = np.array([(-1, g, 0), (1, g, 0), (-1, -g, 0), (1, -g, 0), (0, -1, g), (0, 1, g), (0, -1, -g), (0, 1, -g), (g, 0, -1), (g, 0, 1), (-g, 0, -1), (-g, 0, 1)], float)
        f0 = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
        v0 /= np.linalg.norm(v0, axis=1)[:, None]
        v1, f1, mids = [tuple(p) for p in v0], [], {}

        def middle(a, b):
            key = (min(a, b), max(a, b))
            if key not in mids:
                p = (np.array(v1[a]) + np.array(v1[b])) / 2
                mids[key] = len(v1)
                v1.append(tuple(p / np.linalg.norm(p)))
            return mids[key]
        for a, b, c in f0:
            x, y, z = middle(a, b), middle(b, c), middle(c, a)
            f1 += [(a, x, z), (b, y, x), (c, z, y), (x, y, z)]
        v1 = np.array(v1)
        at, r = np.array([c[:3] for c in clumps], float), np.array([c[3] for c in clumps], float)
        for i in range(len(at)):
            v, f = (v1, f1) if r[i].max() > small else (v0, f0)
            turn = self.rng.uniform(0, 6.28)
            rot = np.array([[math.cos(turn), -math.sin(turn), 0], [math.sin(turn), math.cos(turn), 0], [0, 0, 1]])
            p = (v @ rot.T) * (1 + self.rng.uniform(-jag, jag, len(v)))[:, None] * r[i] + at[i]
            f = np.array(f)
            mid = p[f].mean(1)
            gone = np.zeros(len(f), bool)
            for j in range(len(at)):
                if j != i:
                    gone |= np.sum(((mid - at[j]) / r[j]) ** 2, 1) < (0.74 if r[i].max() > small else 0.58)
            for other, margin in hide:
                gone |= other.at(mid) < -margin
            f = f[~gone]
            if len(f):
                self.skin(p, f, paint, bake=bake, smooth=179)

    # --- pieces --------------------------------------------------------------------------------------------------------

    def prism(self, a, b, r0, r1, sides=6, low="#ffffff", high=None, cap=True, turn=0.0, mat="Paint", bake=1.0, smooth=None, wide=1.0):
        """A tapering column from a to b; colours from low (at a) to high (at b)."""
        a, b = np.array(a, float), np.array(b, float)
        d = (b - a) / np.linalg.norm(b - a)
        s = np.cross(d, (0, 1, 0) if abs(d[1]) < 0.9 else (1, 0, 0))
        s /= np.linalg.norm(s)
        t = np.cross(s, d)
        ang = turn + np.arange(sides) * 2 * math.pi / sides
        flip = -1 if np.dot(np.cross(s, t), d) < 0 else 1
        ring = np.cos(ang)[:, None] * s + flip * np.sin(ang)[:, None] * t * wide
        high = low if high is None else high
        if r1 < 0.05:
            v = np.vstack([a + ring * r0, b[None]])
            f = [(i, (i + 1) % sides, sides) for i in range(sides)]
            c = np.vstack([np.tile(hx(low), (sides, 1)), hx(high)[None]])
        else:
            v, f = _grid([a + ring * r0, b + ring * r1])
            c = np.vstack([np.tile(hx(low), (sides, 1)), np.tile(hx(high), (sides, 1))])
            if cap:
                f += [(sides, sides + i, sides + i + 1) for i in range(1, sides - 1)]
        self.part(v, f, c, mat, smooth, bake)

    def box(self, at, size, colour, yaw=0, top=None, taper=1.0, low=None, bake=0.6):
        """at: the middle of its foot. No floor."""
        w, d, h = size[0] / 2, size[1] / 2, size[2]
        c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
        p = [(-w, -d), (w, -d), (w, d), (-w, d)]
        v = [(at[0] + x * k * c - y * k * s, at[1] + x * k * s + y * k * c, at[2] + z) for z, k in ((0, 1), (h, taper)) for x, y in p]
        f, col = [], []
        for i in range(4):
            j = (i + 1) % 4
            f += [(i, j, 4 + j), (i, 4 + j, 4 + i)]
        f += [(4, 5, 6), (4, 6, 7)]
        lo, hi = hx(low or colour), hx(colour)
        for t in f[:8]:
            col.append([lo if q < 4 else hi for q in t])
        col += [[hx(top or colour)] * 3] * 2
        self.part(v, f, np.array(col), bake=bake)

    def openings(self, at, wide, count, w, h, colour, yaw=0, z=0.0, pointed=True):
        """A row of dark arches on a wall that looks along -y (turned by yaw); at: the middle of the foot of that wall."""
        c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
        v, f = [], []
        for i in range(count):
            x0 = (i + 0.5) * wide / count - wide / 2
            q = len(v)
            for x, y in ((-w / 2, 0), (w / 2, 0), (w / 2, h * 0.68), (0, h), (-w / 2, h * 0.68)):
                x += x0
                v.append((at[0] + x * c + 0.7 * s, at[1] + x * s - 0.7 * c, at[2] + z + y))
            f += [(q, q + 1, q + 2), (q, q + 2, q + 4), (q + 2, q + 3, q + 4)]
        self.part(v, f, colour, bake=0.5)

    def tower(self, at, r, h, sides=6, wall="#f3e9d8", foot="#d8d3dc", roof="#2f9f9c", spire=1.6, band="#e6c37a", turn=0.3, belt=True, dark=None, bake=0.5):
        """A slender tower with a cornice and a pointed roof."""
        x, y, z = at
        self.prism((x, y, z), (x, y, z + h), r, r * 0.84, sides, foot, wall, cap=False, turn=turn, bake=bake)
        if belt:
            self.prism((x, y, z + h * 0.97), (x, y, z + h * 1.02), r * 1.0, r * 1.22, sides, wall, band, cap=False, turn=turn, bake=bake)
        self.prism((x, y, z + h * 1.02), (x, y, z + h * 1.02 + r * 2 * spire), r * 1.2, 0, sides, mix(roof, "#1d4a68", 0.18), mix(roof, "#ffffff", 0.25), turn=turn, bake=bake)
        if dark:
            self.openings((x, y - r * 0.95, z), r * 1.2, 1, r * 0.5, h * 0.42, dark, z=h * 0.46)

    def dome(self, at, r, drum=0.5, sides=12, wall="#f3e9d8", roof="#2f9f9c", ribs=0.0, tall=1.0, foot="#d8d3dc", tip="#e6c37a", smooth=None, bake=0.5):
        """A dome on a drum; ribs: how deep its folds are (shells)."""
        x, y, z = at
        if drum:
            self.prism((x, y, z), (x, y, z + r * drum), r * 0.98, r * 0.94, sides, foot, wall, cap=False, bake=bake)
            z += r * drum
        ang = np.arange(sides) * 2 * math.pi / sides
        fold = 1 - ribs * (np.arange(sides) % 2)
        rows, cols = [], []
        for t in (0.0, 0.36, 0.68, 0.92):
            g = t * math.pi / 2
            k = r * 1.04 * math.cos(g)
            rows.append(np.stack([x + np.cos(ang) * k * fold, y + np.sin(ang) * k * fold, np.full(sides, z + r * tall * math.sin(g))], 1))
            cols.append(np.array([mix(mix(roof, "#33507c", 0.25), mix(roof, "#ffffff", 0.35), t * (1 if q % 2 == 0 or not ribs else 0.4)) for q in range(sides)]))
        v, f = _grid(rows)
        q = len(v)
        v = np.vstack([v, [(x, y, z + r * tall * 1.02)]])
        f += [(q - sides + i, q - sides + (i + 1) % sides, q) for i in range(sides)]
        self.part(v, f, np.vstack(cols + [mix(roof, "#ffffff", 0.4)[None]]), smooth=smooth, bake=bake)
        if tip:
            self.prism((x, y, z + r * tall), (x, y, z + r * tall * 1.5), r * 0.09, 0, 4, tip, tip, bake=bake)

    def house(self, at, size, yaw=0, wall="#f3e9d8", roof="#2f9f9c", arches=2, dark="#6470a4", foot="#d5cfda", high=0.45, bake=0.5):
        w, d, h = size
        self.box(at, size, wall, yaw, low=foot, bake=bake)
        c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
        if roof:
            o, k = 1.12, min(w, d) * 0.32
            pts = [(-w / 2 * o, -d / 2 * o, h), (w / 2 * o, -d / 2 * o, h), (w / 2 * o, d / 2 * o, h), (-w / 2 * o, d / 2 * o, h), (-w / 2 + k, 0, h + min(w, d) * high), (w / 2 - k, 0, h + min(w, d) * high)]
            v = [(at[0] + x * c - y * s, at[1] + x * s + y * c, at[2] + z) for x, y, z in pts]
            col = np.vstack([np.tile(mix(roof, "#1d4a68", 0.12), (4, 1)), np.tile(mix(roof, "#ffffff", 0.22), (2, 1))])
            self.part(v, [(0, 1, 5), (0, 5, 4), (1, 2, 5), (2, 3, 4), (2, 4, 5), (3, 0, 4)], col, bake=bake)
        if arches:
            self.openings((at[0] + d / 2 * s, at[1] - d / 2 * c, at[2]), w * 0.94, arches, w * 0.5 / arches, h * 0.72, dark, yaw)

    def crystal(self, at, r, h, lean=(0, 0), sides=6, low="#4f86d8", mid="#a9dcf6", tip="#ffffff", shoulder=0.66, turn=None, foot=0.72, seam=None):
        """A pointed prism; every other face is lighter."""
        if seam:
            turn = math.radians(-120)
        turn = self.rng.uniform(0, 1) if turn is None else turn
        a = np.array(at, float)
        ang = turn + np.arange(sides) * 2 * math.pi / sides
        ring = np.stack([np.cos(ang), np.sin(ang), np.zeros(sides)], 1)
        way = np.array([lean[0], lean[1], 1.0])
        rows = [a + ring * r * foot, a + way * h * shoulder * 0.45 + ring * r * 0.94, a + way * h * shoulder + ring * r]
        v, f = _grid(rows)
        top = a + way * h + np.array([r * 0.12, 0, 0])
        v = np.vstack([v, top[None]])
        k = 2 * sides
        f += [(k + i, k + (i + 1) % sides, 3 * sides) for i in range(sides)]
        cl, cm, ct = hx(low), hx(mid), hx(tip)
        c = []
        for t in f:
            side = min(q % sides for q in t[:2]) if t[2] == 3 * sides else t[0] % sides
            shade = (0.0, 0.34, 0.12, 0.42, 0.06, 0.26)[side % 6]
            row = []
            for q in t:
                g = cl if q < sides else mix(cl, cm, 0.62) if q < 2 * sides else cm if q < 3 * sides else ct
                row.append(mix(g, ct, shade))
            c.append(row)
        self.part(v, f, np.array(c))
        if seam:  # light in its front face
            p = [rows[i][0] * (1 - q) + rows[i][1] * q + np.array([0, -1.0, 0]) for i, w in ((0, 0.16), (1, 0.3), (2, 0.3)) for q in (0.5 - w / 2, 0.5 + w / 2)]
            p.append(rows[2][:2].mean(0) * 0.35 + top * 0.65 + np.array([0, -1.0, 0]))
            self.part(p, [(0, 1, 3), (0, 3, 2), (2, 3, 5), (2, 5, 4), (4, 5, 6)], seam, "GlowTeal")

    def icicle(self, at, r, length, low="#dff6ff", tip="#7fc0ee", sides=5, bake=1.0):
        self.prism(at, (at[0], at[1], at[2] - length), r, 0, sides, low, tip, bake=bake, turn=self.rng.uniform(0, 1))

    def fall(self, at, wide, drop, yaw=0, out=0.10, strands=4, rows=5, top="#f8fdff", body="#bfe9f8", deep="#7fcdea", end="#d3e7f6", torn=0.45, mat="Paint"):
        """Water that leaves an edge: strands of different length and light."""
        c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
        for q in range(strands):
            x0, w = (q + 0.5) * wide / strands - wide / 2, wide / strands * 0.74
            length = drop * (1 - torn * self.rng.random() * (1.4 if q in (0, strands - 1) else 0.6))
            k0 = (0.0, 0.55, 0.2, 0.75, 0.35)[q % 5]
            v, col = [], []
            for i in range(rows + 1):
                t = i / rows
                half = w * (1 - 0.55 * t ** 2.5)
                y = -drop * out * math.sqrt(t + 0.02) - 1.5 - q % 2
                for e in (-1, 1):
                    x = x0 * (1 + 0.12 * t) + e * half
                    v.append((at[0] + x * c - y * s, at[1] + x * s + y * c, at[2] - length * t))
                    g = mix(mix(top, body, min(1, t * 2.6)), deep, k0 * (0.4 + 0.6 * t) * 0.8)
                    col.append(mix(g, end, smooth(0.5, 1, t) * 0.9))
            f = []
            for i in range(rows):
                f += [(2 * i, 2 * i + 2, 2 * i + 3), (2 * i, 2 * i + 3, 2 * i + 1)]
            self.part(v, f, np.array(col), mat, bake=0.25)

    def ribbon(self, pts, wide, colours, up=(0, 0, 1), mat="Paint", bake=0.3, double=True, thick=0.0):
        """A band along a line; colours: first and last (or a list)."""
        p = np.array(pts, float)
        n = len(p)
        w = np.array([wide] * n if np.isscalar(wide) else wide, float)
        up = np.array(up, float)
        v = np.concatenate([p - up * w[:, None] / 2, p + up * w[:, None] / 2])
        if isinstance(colours, str):
            c = np.tile(hx(colours), (n, 1))
        else:
            c = ramp(np.linspace(0, 1, n), *[(i / (len(colours) - 1), q) for i, q in enumerate(colours)])
        f = []
        for i in range(n - 1):
            f += [(i, i + 1, n + i + 1), (i, n + i + 1, n + i)]
        if double:
            f += [t[::-1] for t in f]
        else:  # its one face looks at the town
            t = v[np.array(f)]
            if np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])[:, 1].sum() > 0:
                f = [q[::-1] for q in f]
        self.part(v, f, np.vstack([c, c]), mat, bake=bake)

    def orb(self, at, r, colour, mat="Paint", segments=10, rings=6, scale=(1, 1, 1), smooth=180, high=None):
        rows, cols = [], []
        ang = np.arange(segments) * 2 * math.pi / segments
        for i in range(1, rings):
            g = -math.pi / 2 + math.pi * i / rings
            rows.append(np.stack([at[0] + np.cos(ang) * r * math.cos(g) * scale[0], at[1] + np.sin(ang) * r * math.cos(g) * scale[1], np.full(segments, at[2] + r * math.sin(g) * scale[2])], 1))
            cols.append(np.tile(mix(colour, high or colour, i / rings), (segments, 1)))
        v, f = _grid(rows)
        q = len(v)
        v = np.vstack([v, [(at[0], at[1], at[2] - r * scale[2]), (at[0], at[1], at[2] + r * scale[2])]])
        f += [((i + 1) % segments, i, q) for i in range(segments)] + [(q - segments + i, q - segments + (i + 1) % segments, q + 1) for i in range(segments)]
        self.part(v, f, np.vstack(cols + [hx(colour)[None], hx(high or colour)[None]]), mat, smooth, bake=0.0 if mat != "Paint" else 1.0)

    def glow(self, at, colour, reach, power):
        """The light of a luminous thing on the paint around it."""
        self.lights.append((np.array(at, float), hx(colour), reach, power))

    # --- light and saving ----------------------------------------------------------------------------------------------

    def save(self, reach=150.0, rays=28, dark=0.82, shadow=0.42, air=0.05, foot=None, dust=0.9, feet=VIOLET, cloud=CLOUD, shade="#3f4478"):
        """foot: (height where the feet begin to turn violet, height where they are cloud)."""
        solid = [p for p in self.parts if p["mat"] == "Paint" and p["bake"] > 0.3]
        verts, polys, k = [], [], 0
        for p in solid:
            verts.append(p["v"])
            polys.append(p["f"] + k)
            k += len(p["v"])
        tree = BVHTree.FromPolygons(np.concatenate(verts).tolist(), np.concatenate(polys).tolist(), all_triangles=True)
        i = np.arange(rays) + 0.5
        phi, r = i * math.pi * (3 - math.sqrt(5)), np.sqrt(i / rays)
        local = np.stack([r * np.cos(phi), r * np.sin(phi), np.sqrt(1 - r * r)], 1)
        cool, total = hx(shade), 0
        m = Model(self.name)
        for p in self.parts:
            t = p["v"][p["f"]]
            n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
            n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]
            c = p["c"].copy()
            if p["mat"] == "Paint":
                corner = np.repeat(n[:, None], 3, 1)
                if p["smooth"]:
                    vn = np.zeros_like(p["v"])
                    for q in range(3):
                        np.add.at(vn, p["f"][:, q], n)
                    vn /= np.maximum(np.linalg.norm(vn, axis=1), 1e-9)[:, None]
                    corner = vn[p["f"]]
                spot = t * 0.88 + t.mean(1)[:, None] * 0.12 + corner * 1.2
                if p["bake"] > 0:
                    seen = {}
                    lit = np.ones(t.shape[:2])
                    sunny = np.ones(t.shape[:2])
                    for a in range(len(t)):
                        for b in range(3):
                            key = (*np.round(spot[a, b], 0), *np.round(corner[a, b], 1))
                            if key not in seen:
                                nv, pv = Vector(corner[a, b]), Vector(spot[a, b])
                                s = nv.orthogonal().normalized()
                                u = nv.cross(s)
                                hidden = 0.0
                                for x, y, z in local:
                                    hit = tree.ray_cast(pv, s * x + u * y + nv * z, reach)
                                    if hit[0] is not None:
                                        hidden += 1 - 0.6 * hit[3] / reach
                                sh = 1.0
                                if self.sun is not None and nv.dot(Vector(self.sun)) > 0.02:
                                    sh = 0.0 if tree.ray_cast(pv, Vector(self.sun), 900)[0] is not None else 1.0
                                seen[key] = (hidden / rays, sh)
                            lit[a, b], sunny[a, b] = seen[key]
                    occ = np.clip(lit * p["bake"], 0, 1) ** 0.9 * dark
                    c = c * (1 - occ[..., None]) + c * cool * occ[..., None]
                    dusk = (1 - sunny) * shadow * p["bake"]
                    c = c * (1 - dusk[..., None]) + c * np.array([0.42, 0.47, 0.72]) * dusk[..., None]
                for at, colour, far, power in self.lights:
                    d = at - t
                    dist = np.linalg.norm(d, axis=2)
                    face = np.clip(np.sum(d / np.maximum(dist, 1e-6)[..., None] * corner, 2), 0, 1)
                    c = c + colour * (power * np.clip(1 - dist / far, 0, 1) ** 2 * (0.25 + 0.75 * face))[..., None]
                c = np.clip(c, 0, 1)
                if foot:
                    z = t[..., 2]
                    u = np.clip((foot[0] - z) / (foot[0] - foot[1]), 0, 1)
                    c = mix(c, c * 0.35 + hx(feet) * 0.65, smooth(0.0, 0.6, u) * 0.75)
                    c = mix(c, hx(cloud), smooth(0.42, 1.0, u) * dust)
                c = mix(c, hx(AIR), np.full(c.shape[:2], air))
            o = m.mesh(p["mat"], p["v"], p["f"].tolist(), smooth=p["smooth"], ao=False)
            layer = o.data.color_attributes.new("gt", "BYTE_COLOR", "CORNER")
            flat = np.concatenate([np.clip(c, 0, 1).reshape(-1, 3), np.ones((len(t) * 3, 1))], 1)
            layer.data.foreach_set("color_srgb", flat.astype(np.float32).reshape(-1))
            total += len(t)
        return m.save(ao=0, ground=None)


# --- what a player sees ----------------------------------------------------------------------------------------------------------

def sky_look(material, haze):
    """The light of the game at that distance: sun and sky without shadows, back faces left out, air in front."""
    name = "sky_" + material
    mat = bpy.data.materials.get(name)
    if mat:
        return mat
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    t = mat.node_tree
    t.nodes.clear()
    N, L = t.nodes.new, t.links.new
    vc = N("ShaderNodeVertexColor")
    vc.layer_name = "gt"
    geo = N("ShaderNodeNewGeometry")

    def maths(kind, a, b):
        n = N("ShaderNodeVectorMath")
        n.operation = kind
        for i, v in enumerate((a, b)):
            if hasattr(v, "is_output"):
                L(v, n.inputs[i])
            else:
                n.inputs[i].default_value = v
        return n.outputs["Value"] if kind == "DOT_PRODUCT" else n.outputs["Vector"]

    def number(kind, a, b):
        n = N("ShaderNodeMath")
        n.operation = kind
        for i, v in enumerate((a, b)):
            if hasattr(v, "is_output"):
                L(v, n.inputs[i])
            else:
                n.inputs[i].default_value = v
        return n.outputs[0]
    if material == "Paint":
        sun = number("MAXIMUM", maths("DOT_PRODUCT", geo.outputs["Normal"], tuple(SUN)), 0.0)
        up = number("ADD", number("MULTIPLY", maths("DOT_PRODUCT", geo.outputs["Normal"], (0, 0, 1)), 0.22), 0.78)
        a, b = N("ShaderNodeCombineXYZ"), N("ShaderNodeCombineXYZ")
        for i, (s, k) in enumerate(zip((0.82, 0.75, 0.62), (0.47, 0.53, 0.62))):
            L(number("MULTIPLY", sun, s), a.inputs[i])
            L(number("MULTIPLY", up, k), b.inputs[i])
        colour = maths("MULTIPLY", vc.outputs["Color"], maths("ADD", a.outputs[0], b.outputs[0]))
    else:
        base = linear(rgb(CATALOG["materials"][material]["color"]))
        colour = maths("MULTIPLY", vc.outputs["Color"], tuple(v * 1.35 for v in base))
    cam = N("ShaderNodeCameraData")
    fac = number("SUBTRACT", 1.0, number("POWER", 2.71828, number("DIVIDE", cam.outputs["View Distance"], -haze)))
    m = N("ShaderNodeMix")
    m.data_type = "RGBA"
    L(fac, m.inputs["Factor"])
    L(colour, m.inputs[6])
    m.inputs[7].default_value = (*linear(rgb("#c3dcf5")), 1)
    e, clear, back, out = N("ShaderNodeEmission"), N("ShaderNodeBsdfTransparent"), N("ShaderNodeMixShader"), N("ShaderNodeOutputMaterial")
    L(m.outputs[2], e.inputs[0])
    L(geo.outputs["Backfacing"], back.inputs[0])
    L(e.outputs[0], back.inputs[1])
    L(clear.outputs[0], back.inputs[2])
    L(back.outputs[0], out.inputs[0])
    return mat


def sky_scene(places, haze=16000.0, extra=None):
    """A scene with all placed islands, in the axes of Blender."""
    scene = bpy.data.scenes.new("sky")
    w = bpy.data.worlds.new("sky")
    scene.world = w
    w.use_nodes = True
    t = w.node_tree
    t.nodes.clear()
    co, sep, rampn = t.nodes.new("ShaderNodeTexCoord"), t.nodes.new("ShaderNodeSeparateXYZ"), t.nodes.new("ShaderNodeValToRGB")
    half, bg, out = t.nodes.new("ShaderNodeMath"), t.nodes.new("ShaderNodeBackground"), t.nodes.new("ShaderNodeOutputWorld")
    half.operation = "MULTIPLY_ADD"
    half.inputs[1].default_value, half.inputs[2].default_value = 0.5, 0.5
    t.links.new(co.outputs["Generated"], sep.inputs[0])
    t.links.new(sep.outputs[2], half.inputs[0])
    t.links.new(half.outputs[0], rampn.inputs[0])
    t.links.new(rampn.outputs[0], bg.inputs[0])
    t.links.new(bg.outputs[0], out.inputs[0])
    e = rampn.color_ramp.elements
    for q, c in ((e[0], "#dce9f6"), (e[-1], "#2c64b8")):
        q.color = (*linear(rgb(c)), 1)
    for p, c in ((0.44, "#e6f0f9"), (0.5, "#c4def6"), (0.56, "#93c1ee"), (0.68, "#5b98de")):
        q = e.new(p)
        q.color = (*linear(rgb(c)), 1)
    for asset, at, yaw, scale in places:
        for material, (v, index) in load(asset).items():
            key = asset + material
            me = bpy.data.meshes.get(key)
            if me is None:
                me = bpy.data.meshes.new(key)
                g = v["p"]
                me.from_pydata(np.stack([g[:, 0], -g[:, 2], g[:, 1]], 1).tolist(), [], index.tolist())
                layer = me.color_attributes.new("gt", "BYTE_COLOR", "POINT")
                layer.data.foreach_set("color_srgb", (v["c"].astype(np.float32) / 255).reshape(-1))
                n = v["n"][:, :3].astype(np.float32) / 127
                me.normals_split_custom_set_from_vertices(np.stack([n[:, 0], -n[:, 2], n[:, 1]], 1).tolist())
                me.materials.append(sky_look(material, haze))
            o = bpy.data.objects.new(asset, me)
            o.location, o.rotation_euler, o.scale = (at[0], -at[2], at[1]), (0, 0, math.radians(yaw)), (scale,) * 3
            scene.collection.objects.link(o)
    if extra:
        extra(scene, haze)
    return scene


def shoot(scene, name, eye, target, lens, size=(1280, 720), samples=24):
    """eye and target in the axes of the game."""
    scene.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "OPTIX"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = d.type == "OPTIX"
    scene.cycles.device, scene.cycles.samples, scene.cycles.use_denoising = "GPU", samples, False
    scene.cycles.max_bounces, scene.cycles.transparent_max_bounces = 0, 16
    scene.render.resolution_x, scene.render.resolution_y = size
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.file_format, scene.render.image_settings.quality = "JPEG", 92
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.clip_end, cam.data.lens = 30000, lens
    e, t = Vector((eye[0], -eye[2], eye[1])), Vector((target[0], -target[2], target[1]))
    cam.location, cam.rotation_euler = e, (t - e).to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.filepath = os.path.join(PREVIEW, name + ".jpg")
    bpy.ops.render.render(write_still=True, scene=scene.name)
