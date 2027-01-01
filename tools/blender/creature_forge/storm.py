"""CREATURE FORGE: what the creatures of the Tempest Veil share. Basalt that breaks in columns, sails between spars that
open like a fan, storm glass and lightning that runs in cracks."""
import math

import numpy as np

from .beast import gem
from .forge import Look, arr, basis, curve, lerp, noise, resample, rgb, smoothstep, unit
from .motion import m_euler, q_euler, q_mat

CYAN, VIOLET = "#69DCE1", "#A978FF"
SAIL = [rgb("#3A2C63"), rgb("#64459F"), rgb("#5C6FC0"), rgb("#74E0E4")]


def sky(t):
    """From violet at the root of a sail to cyan at its border."""
    x = max(0.0, min(0.9999, t)) * 3
    i = int(x)
    return lerp(SAIL[i], SAIL[i + 1], x - i)


class Trunk:
    """A body as stations along y: (y, half width, half height, height of the middle). Angles: 0 left, 90 back, -90 belly."""

    def __init__(self, stations, per=5):
        s = arr(stations)
        self.line = np.concatenate([curve(s[:, [0, 1, 2]], per), curve(s[:, [0, 3, 3]], per)[:, 1:2]], axis=1)

    def at(self, y):
        return [float(np.interp(y, self.line[:, 0], self.line[:, i])) for i in (1, 2, 3)]

    def point(self, y, a, lift=0.0):
        w, h, z = self.at(y)
        dz = (self.at(y + 1)[2] - self.at(y - 1)[2]) / 2
        n = unit((0, 1, dz))
        q = math.radians(a)
        up = arr((0, -n[2], n[1]))
        o = unit(arr((1, 0, 0)) * math.cos(q) / w + up * math.sin(q) / h)
        return arr((0, y, z)) + arr((1, 0, 0)) * math.cos(q) * w + up * math.sin(q) * h + o * lift

    def out(self, y, a):
        return unit(self.point(y, a, 1.0) - self.point(y, a))

    def core(self, k, y0, y1, fat=0.93, sides=11, steps=4):
        """The dark body under the armour, one piece for each joint."""
        return gem(k, [(arr((0, y, self.at(y)[2])), self.at(y)[0] * fat, self.at(y)[1] * fat) for y in np.linspace(y0, y1, steps)], sides, 0.3)

    def mail(self, k, y0, y1, a0, a1, lift=(0.3, 2.4), thick=1.6, ridge=0.9, beak=2.5, waist=0.8, tail=0.8, width=0.22):
        """A scale of stone: its front edge slips under the one before, its rear edge stands free and ends in a point."""
        m, pts = (a0 + a1) / 2, []
        for t, f in ((0.0, waist), (0.55, 1.0), (1.0, tail)):
            y, up = lerp(y0, y1, t), lerp(lift[0], lift[1], t)
            for a in (a0, a1):
                q = m + (a - m) * f
                pts += [self.point(y, q, up), self.point(y, q, up - thick)]
        pts += [self.point(lerp(y0, y1, 0.12), m, lift[0] + ridge * 0.8), self.point(y1, m, lift[1] + ridge), self.point(y1 + beak, m, lift[1] + ridge * 0.35)]
        return k.stone(pts, width)


def slate(k, a, b, face, w0, w1, thick, lean=0.0, tip=0.0, width=0.5, back=0.55):
    """A blade of basalt from a to b, its broad side towards `face`. Wide `w0` at a, `w1` at b; `lean` moves its ridge
    across; `tip` carries its end beyond b as a point."""
    a, b = arr(a), arr(b)
    m = basis(b - a, face)
    l = float(np.linalg.norm(b - a))
    o = [(-0.40 * w0, -0.05 * l), (0.44 * w0, -0.02 * l), (0.58 * w0, 0.34 * l), (0.50 * w1, 0.92 * l), (-0.46 * w1, 1.02 * l), (-0.56 * w0, 0.42 * l)]
    pts = [(x, y, -thick * back) for x, y in o] + [(x * 0.93, y, thick * 0.12) for x, y in o]
    pts += [((lean + 0.05) * w0, 0.08 * l, thick * 0.62), ((lean - 0.06) * lerp(w0, w1, 0.5), 0.55 * l, thick * 0.78), (lean * w1, 0.9 * l, thick * 0.5)]
    if tip:
        pts.append((lean * w1, l + tip, 0))
    return k.stone([a + m @ arr(p) for p in pts], width)


def spike(k, at, d, size, r, face=(0, 0, 1), width=0.2):
    """A broken point of stone."""
    m = basis(d, face)
    return k.stone([arr(at) + m @ arr(p) for p in ((-r, -0.1 * size, 0), (r, -0.12 * size, 0), (0, 0, r * 0.7), (0, 0, -r * 0.6), (-r * 0.75, 0.35 * size, 0), (r * 0.45, 0.45 * size, r * 0.2), (-r * 0.1, size, 0))], width)


class Sail:
    """A sheet between spars that leave one wrist. `spars`: [(points, [(joint, distance where it begins)])]; `x` counts
    the spars, `t` goes from the wrist to the border. Folding the spars folds the sheet."""

    def __init__(self, spars, face, notch=0.2, billow=0.05, soft=5.0, start=0.05):
        self.spars = [(resample(curve(p, 6), 40), j) for p, j in spars]
        self.size = max(float(np.linalg.norm(p[-1] - p[0])) for p, _ in self.spars)
        self.face, self.notch, self.billow, self.soft, self.start = unit(face), notch, billow, soft, start

    def _spar(self, i, t):
        p, joints = self.spars[i]
        u = min(max(t, 0), 1) * (len(p) - 1)
        q = min(int(u), len(p) - 2)
        d = t * float(np.linalg.norm(np.diff(p, axis=0), axis=1).sum())
        k = [1.0] + [float(smoothstep(b - self.soft, b + self.soft, d)) for _, b in joints[1:]] + [0.0]
        return lerp(p[q], p[q + 1], u - q), {joints[n][0]: k[n] - k[n + 1] for n in range(len(joints))}

    def at(self, x, t, lift=0.0):
        """(point, weights) of a place on the sheet."""
        i = min(int(x), len(self.spars) - 2)
        f = x - i
        t = lerp(self.start, 1.0, t) * (1 - self.notch * math.sin(math.pi * f) * t)
        (a, wa), (b, wb) = self._spar(i, t), self._spar(i + 1, t)
        w = {n: v * (1 - f) for n, v in wa.items()}
        for n, v in wb.items():
            w[n] = w.get(n, 0) + v * f
        return lerp(a, b, f) + self.face * (-self.billow * self.size * math.sin(math.pi * f) * math.sin(math.pi * 0.85 * t) + lift), [(n, v) for n, v in w.items() if v > 0.004]

    def sheet(self, k, thick=0.8, sub=4, rows=9, dark=0.9):
        sub, rows = max(2, sub - k.lod), k.n(rows, 3)
        n = (len(self.spars) - 1) * sub
        q = [[self.at(j / sub, i / rows) for j in range(n + 1)] for i in range(rows + 1)]
        g = arr([[p for p, _ in row] for row in q])
        c = k.sheet(g, arr([[lerp(thick, thick * 0.4, i / rows)] * (n + 1) for i in range(rows + 1)]), 75)
        c.w = [w for row in q for _, w in row] * 2
        tone = arr([sky((i / rows) ** 0.85 * (1 - 0.16 * math.cos(2 * math.pi * j / sub))) * (1.0 - 0.10 * (j % sub == 0)) for i in range(rows + 1) for j in range(n + 1)])
        c.tint = np.concatenate([tone, tone * dark])
        return c

    def bolt(self, k, path, r, wild=0.05, per=3):
        """Lightning on the sheet through places (x, t)."""
        pts, ws = [], []
        for (x0, t0), (x1, t1) in zip(path, path[1:]):
            for i in range(per):
                pts.append((lerp(x0, x1, i / per) + k.u(-wild, wild) * 1.6, lerp(t0, t1, i / per) + k.u(-wild, wild)))
        pts.append(path[-1])
        hi = len(self.spars) - 1.001
        q = [self.at(min(max(x, 0.02), hi), min(max(t, 0.02), 1)) for x, t in pts]
        m = len(q)
        c = k.tube([p for p, _ in q], [r * (1 - 0.8 * i / (m - 1)) for i in range(m)], 4, smooth=False)
        c.w = [q[i][1] for i in range(m) for _ in range(len(c.v) // m)]
        return c


def bolt(k, fn, path, r, wild=3.0, per=3, sides=4):
    """Lightning in the cracks of a body: `fn(u, v)` gives places, `path` is a list of (u, v)."""
    pts = []
    for (u0, v0), (u1, v1) in zip(path, path[1:]):
        for i in range(per):
            pts.append(fn(lerp(u0, u1, i / per) + k.u(-wild, wild) * 0.3, lerp(v0, v1, i / per) + k.u(-wild, wild)))
    pts.append(fn(*path[-1]))
    m = len(pts)
    return k.tube(pts, [r * (0.45 + 0.55 * math.sin(math.pi * lerp(0.12, 0.98, i / (m - 1)))) for i in range(m)], sides, smooth=False)


def strike_at(stone, o, d):
    """Where a ray enters a convex stone; None when it passes by."""
    o, d = arr(o), unit(d)
    near, far = -1e9, 1e9
    for f in stone.f:
        p = stone.v[list(f)]
        n = np.cross(p[1] - p[0], p[2] - p[1])
        s, h = float(np.dot(n, d)), float(np.dot(n, p[0] - o))
        if abs(s) < 1e-9:
            continue
        near, far = (max(near, h / s), far) if s < 0 else (near, min(far, h / s))
    return o + d * near if near < far else None


def crack(k, stone, n, path, r, wild=0.1, per=2, lift=0.0):
    """A lit crack on a stone: the path is thrown onto it along -n."""
    n, pts = unit(n), []
    for a, b in zip(path, path[1:]):
        for i in range(per):
            pts.append(lerp(arr(a), arr(b), i / per) + arr((k.u(-wild, wild), k.u(-wild, wild), k.u(-wild, wild))) * (i > 0))
    pts.append(arr(path[-1]))
    q = [strike_at(stone, p + n * 20, -n) for p in pts]
    q = [p + n * lift for p in q if p is not None]
    m = len(q)
    return k.tube(q, [r * (0.5 + 0.5 * math.sin(math.pi * lerp(0.15, 0.97, i / (m - 1)))) for i in range(m)], 4, smooth=False)


def column(k, x, y, r, top, low=0.0, turn=0.0, tilt=0.12, flat=False, width=0.35):
    """One column of basalt: six sides, a broken lid."""
    a = [math.radians(turn + 60 * i + k.u(-7, 7)) for i in range(6)]
    sx, sy = (0, 0) if flat else (k.u(-tilt, tilt), k.u(-tilt, tilt))
    q = [(math.cos(t) * r * k.u(0.92, 1.06), math.sin(t) * r * k.u(0.92, 1.06)) for t in a]
    return k.stone([(x + u, y + v, low) for u, v in q] + [(x + u * 0.97, y + v * 0.97, top + u * sx + v * sy) for u, v in q], width)


def turned(rest_axis, rest_face, axis, face):
    """The world turn that carries a piece (its axis and its broad side at rest) to a new axis and side."""
    return basis(axis, face) @ basis(rest_axis, rest_face).T


def heading(rig, base, world):
    """`base` with some joints turned so that they stand as given in the world: {joint: 3x3}. Shifts stay as they are."""
    out, R = dict(base), {}
    for i, name in enumerate(rig.order):
        up = np.eye(3) if rig.parent[i] < 0 else R[rig.parent[i]]
        v = tuple(base.get(name, (0, 0, 0)))
        if name in world:
            r = m_euler(up.T @ world[name])
            out[name] = (*r, *v[3:6])
            R[i] = up @ q_mat(q_euler(r))
        else:
            R[i] = up @ q_mat(q_euler(v[:3]))
    return out


def looks(tile=18.0, freq=0.035, glow=1.9, slate_tone="#4A4677"):
    def rain(p, n, c, ao, joint):  # wet stone: what looks up takes the violet of the sky, what looks down the night
        up = smoothstep(0.2, 0.95, n[:, 2])
        c = lerp(c, rgb("#7C78B0"), (up * 0.34 * (0.6 + 0.4 * noise(p, freq * 2.2, 5, 2)))[:, None])
        return c * (1 + 0.10 * noise(p * np.array([1, 1, 0.3]), freq * 3, 3, 2))[:, None]

    def clouded(p, n, c, ao, joint):
        d = noise(p, freq * 1.5, 11, 3)
        return lerp(lerp(c, rgb("#8C7FD0"), (smoothstep(0.05, -0.6, d) * 0.55)[:, None]), rgb("#F4F2FF"), (smoothstep(0.15, 0.7, d) * 0.45)[:, None])

    return [
        Look("Basalt", "#3C3F4E", "#12131B", "#8F93B4", "basalt", tile=tile, ao=0.95, edge=0.75, vary=0.12, rough=0.72, paint=rain),
        Look("Slate", slate_tone, "#15182C", "#98A6DC", "basalt", tile=tile * 0.9, ao=0.95, edge=0.7, vary=0.12, rough=0.62, paint=rain),
        Look("Pale", "#A29CB2", "#3F3A4E", "#E9E6F4", "basalt", tile=tile * 0.8, ao=0.95, edge=0.6, vary=0.10, rough=0.7, paint=rain),
        Look("Joint", "#2A2638", "#0B0A12", "#5D5678", "deepstone", tile=tile * 0.8, ao=0.9, edge=0.5, vary=0.07, rough=0.6),
        Look("Glass", "#B4ACE0", "#4B4484", "#FFFFFF", "stormglass", tile=tile * 0.9, ao=0.6, edge=0.6, vary=0.06, rough=0.2, paint=clouded),
        Look("Sail", "#FFFFFF", "#9A92C8", "#FFFFFF", "membrane", tile=tile * 1.5, ao=0.35, edge=0.0, vary=0.0, rough=0.5),
        Look("Glow", CYAN, CYAN, CYAN, None, ao=0, edge=0, vary=0, glow=glow),
        Look("Volt", VIOLET, VIOLET, VIOLET, None, ao=0, edge=0, vary=0, glow=glow),
    ]
