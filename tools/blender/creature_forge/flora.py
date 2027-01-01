"""CREATURE FORGE: roots, bark, leaves, ferns and moss. For the creatures of Verdant Crown."""
import math

import numpy as np

from mathutils import Vector

from .forge import Chunk, Look, arr, basis, curve, euler, lerp, noise, resample, rgb, smoothstep, unit


def frames(p, up=(0, 0, 1)):
    """A frame for each point of a path that does not twist: columns are side, forward, up."""
    p = arr(p)
    t = np.gradient(p, axis=0)
    t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9)
    out, u = [], arr(up)
    if abs(np.dot(unit(u), t[0])) > 0.95:
        u = arr((0, -1, 0)) if abs(t[0][1]) < 0.9 else arr((1, 0, 0))
    for i in range(len(p)):
        if i:
            u = arr(Vector(t[i - 1]).rotation_difference(Vector(t[i])) @ Vector(u))
        b = basis(t[i], u)
        u = b[:, 2]
        out.append(b)
    return out


def bundle(k, path, radii, strands=7, thick=0.42, twist=150.0, sides=7, steps=12, wild=0.16, core=0.62, out=0.72, phase=0.0, knobs=0.16, ends=0.5):
    """Roots twisted around each other along a path. Returns (strands, core). `radii` of the bundle; `thick` and `out` are
    the radius of a strand and its distance from the middle, as shares."""
    p0 = resample(curve(path, 6), k.n(steps, 4) + 1)
    r0 = np.interp(np.linspace(0, 1, len(p0)), np.linspace(0, 1, len(radii)), radii)
    fr = frames(p0)
    count = strands if k.lod == 0 else max(4, int(round(strands * (0.85 if k.lod == 1 else 0.6))))
    fat = thick * (1 if k.lod == 0 else (strands / count) ** 0.7)
    made = []
    for i in range(count):
        a0 = 360 * i / count + phase + k.u(-14, 14)
        tw, own, far = twist * k.u(0.75, 1.25), k.u(0.8, 1.25), out * k.u(0.86, 1.12)
        w1, w2 = k.u(0, 6.28), k.u(0, 6.28)
        pts, rad = [], []
        for j, (q, f) in enumerate(zip(p0, fr)):
            t = j / (len(p0) - 1)
            a = math.radians(a0 + tw * t) + wild * 1.6 * math.sin(5 * t + w1)
            d = far * r0[j] * (1 + wild * math.sin(7 * t + w2))
            pts.append(q + f[:, 0] * math.cos(a) * d + f[:, 2] * math.sin(a) * d)
            rad.append(r0[j] * fat * own * (1 - (1 - ends) * max(0, (t - 0.86) / 0.14) ** 2) * (1 - (1 - ends) * max(0, (0.1 - t) / 0.1) ** 2))
        made.append(k.tube(pts, rad, sides, smooth=False, knobs=knobs, seed=i))
    inner = k.tube(p0, r0 * core, max(6, sides), smooth=False) if core else None
    return made, inner


def claw(k, path, radii, sides=8, knobs=0.14, seed=0):
    """A root that ends in a blunt point."""
    return k.tube(path, radii, sides, knobs=knobs, seed=seed)


def leaf_shape(length, width, fold=0.25, droop=0.2):
    """Four points of a folded leaf, two-sided: 4 triangles."""
    v = arr([(0, 0, 0), (width, length * 0.45, fold * width), (0, length, -droop * length), (-width, length * 0.45, fold * width), (0, length * 0.45, 0)])
    return v, [(0, 1, 4), (1, 2, 4), (4, 2, 3), (0, 4, 3)]


def scatter(k, places, size, tints, slim=0.34, flat=True, seed=0):
    """Many leaves in one piece. `places` is [(point, direction, face)]."""
    if not places:
        return Chunk(np.zeros((0, 3)), [])
    vs, fs, tint = [], [], []
    at = 0
    for p, d, n in places:
        s = size * k.u(0.72, 1.25)
        v, f = leaf_shape(s, s * slim)
        if k.lod:
            v, f = v[:4], [(0, 1, 2), (0, 2, 3)]
        m = basis(d, n)
        vs.append(v @ m.T + arr(p))
        fs += [tuple(i + at for i in q) for q in f] + [tuple(i + at for i in reversed(q)) for q in f]
        c = arr(tints[k.r.randrange(len(tints))]) * k.u(0.85, 1.12)
        tint += [c * (0.72 if i == 0 else 1.0) for i in range(len(v))]
        at += len(v)
    c = Chunk(np.concatenate(vs), fs, angle=20)
    c.tint = arr(tint)
    return c


GREENS = [(1, 1, 1), (1.1, 1.06, 0.82), (0.8, 0.9, 0.88), (1.18, 1.12, 0.8), (0.9, 1.05, 0.9)]


def foliage(k, centre, radius, count, size, tints=GREENS, heart=0.72, seed=0):
    """A cloud of leaves over a dark heart. Returns (leaves, heart)."""
    c, r = arr(centre), arr((radius,) * 3 if np.isscalar(radius) else radius)
    n = max(6, int(count * (1, 0.5, 0.24)[k.lod]))
    big = size * (1, 1.35, 1.95)[k.lod]
    places = []
    for i in range(n):
        z = 1 - 1.7 * (i + 0.5) / n
        a = i * 2.39996 + k.u(-0.3, 0.3)
        h = math.sqrt(max(0, 1 - z * z))
        d = arr((math.cos(a) * h, math.sin(a) * h, z))
        bump = 1 + 0.16 * math.sin(a * 3 + z * 5) + k.u(-0.1, 0.1)
        p = c + d * r * bump * 0.92
        side = unit(np.cross(d, unit(arr((k.u(-1, 1), k.u(-1, 1), k.u(-1, 1))))))
        out = unit(side * 0.9 + d * 0.45 + arr((0, 0, -0.25)))
        places.append((p, out, unit(d + arr((0, 0, 0.35)))))
    leaves = scatter(k, places, big, tints)
    inner = k.ball(r * heart, 12, c)
    inner.roughen(float(r.min()) * 0.16, 2.2 / float(r.max()), seed)
    return leaves, inner


def fern(k, base, direction, up, length, width, pairs=9, droop=0.55, tint=(1, 1, 1)):
    """One frond: a rib that bends down and leaflets on both sides."""
    f = basis(direction, up)
    pairs = max(4, k.n(pairs, 4))
    spine = [arr(base) + f[:, 1] * length * (t - 0.10 * droop * t * t) + f[:, 2] * length * (0.22 * math.sin(math.pi * 0.55 * t) * 1.0 - droop * t * t * 0.55) for t in np.linspace(0, 1, pairs + 2)]
    vs, fs, tn, at = [], [], [], 0
    for i in range(1, pairs + 1):
        t = i / (pairs + 1)
        d = unit(spine[i + 1] - spine[i - 1])
        nrm = unit(np.cross(f[:, 0], d))
        w = width * (math.sin(math.pi * (0.18 + 0.78 * t)) ** 0.8) * (1 - 0.25 * t)
        h = length / (pairs + 1) * 0.62
        for s in (1, -1):
            out = unit(f[:, 0] * s + d * 0.55)
            p = spine[i]
            v = [p - d * h * 0.6, p + out * w * 0.5 - d * h * 0.5 + nrm * w * 0.1, p + out * w - nrm * w * 0.12, p + out * w * 0.5 + d * h * 0.85 + nrm * w * 0.1]
            vs += v
            q = [(at, at + 1, at + 2), (at, at + 2, at + 3)]
            fs += q + [tuple(reversed(x)) for x in q]
            tn += [arr(tint) * 0.72, arr(tint), arr(tint) * 1.14, arr(tint)]
            at += 4
    leaf = Chunk(arr(vs), fs, angle=20)
    leaf.tint = arr(tn)
    tip = spine[-1]
    rib = k.tube(spine, np.linspace(width * 0.07, width * 0.02, len(spine)), 4, smooth=False)
    rib.tint = np.tile(arr(tint) * 0.8, (len(rib.v), 1))
    return [leaf, rib]


def pad(k, at, normal, size, height=0.35, seed=0, sides=11):
    """A cushion of moss on a surface."""
    b = k.ball((size, size * k.u(0.75, 1.1), size * height), sides)
    b.roughen(size * 0.13, 3.4 / size, seed)
    return b.turn(basis(unit(np.cross(arr(normal), (0.3, 0.9, 0.2))), normal)).move(at)


def beard(k, at, length, width, seed=0):
    """Moss that hangs down."""
    p = [arr(at), arr(at) + (k.u(-0.1, 0.1) * width, 0, -length * 0.4), arr(at) + (k.u(-0.3, 0.3) * width, k.u(-0.3, 0.3) * width, -length)]
    return k.tube(p, [width * 0.5, width * 0.36, width * 0.06], 5, squash=0.5)


def shelf(k, at, out, size):
    """A bracket fungus: cap and pale underside in one."""
    f = basis(out, (0, 0, 1))
    c = k.lathe([(0, 0.34), (0.45, 0.32), (0.85, 0.2), (1.0, 0.02), (0.9, -0.08), (0.4, -0.12), (0, -0.2)], 14, angle=50)
    c.scale((size, size * 0.8, size * 0.8))
    return c.turn(f).move(at)


def bigleaf(k, base, direction, up, length, half, bend=30.0, fold=0.3, tint=(1, 1, 1), point=0.62):
    """One leaf with a keel, seen from both sides."""
    f = basis(direction, up)
    rows = (5, 4, 3)[k.lod]
    v, t = [], []
    for i in range(rows + 1):
        q = i / rows
        a = math.radians(bend) * q
        c = arr(base) + f[:, 1] * length * (math.sin(a) / max(1e-6, math.radians(bend)) if abs(bend) > 0.1 else q) + f[:, 2] * length * (-(1 - math.cos(a)) / max(1e-6, math.radians(bend)) if abs(bend) > 0.1 else 0)
        w = half * (math.sin(math.pi * (0.06 + 0.94 * q) ** point) + (0.12 if q < 1 else 0)) if q < 1 else 0.0
        n = f[:, 2] * math.cos(a) + f[:, 1] * math.sin(a)
        v += [c - f[:, 0] * w + n * w * fold, c, c + f[:, 0] * w + n * w * fold]
        g = 0.78 + 0.3 * q
        t += [arr(tint) * g * 1.06, arr(tint) * g * 0.8, arr(tint) * g * 1.06]
    fs = []
    for i in range(rows):
        for j in (0, 1):
            a, b = i * 3 + j, i * 3 + j + 1
            q = [(a, b, b + 3, a + 3)] if i < rows - 1 else [(a, b, b + 3)] if j == 0 else [(a, b, a + 3)]
            fs += q + [tuple(reversed(x)) for x in q]
    c = Chunk(arr(v), fs, angle=25)
    c.tint = arr(t)
    return c


def wood(moss=0.85, tile=5.0, bark="#614D3A", leaf="#55804A", glow="#F0A93C", freq=0.5):
    """The four materials of the small creatures of the forest."""
    def paint(p, n, c, ao, joint):
        m = smoothstep(0.35, 0.95, n[:, 2]) * smoothstep(-0.25, 0.35, noise(p, freq, 5, 3))
        return lerp(c, rgb("#6E8740"), (m * moss)[:, None])

    return [
        Look("Bark", bark, "#211911", "#AC9468", "bark", tile=tile, ao=1.0, edge=0.55, vary=0.12, rough=0.85, paint=paint),
        Look("Moss", "#617F38", "#22331A", "#A3BF5C", "moss", tile=tile * 0.7, ao=0.9, edge=0.35, vary=0.14, rough=0.95),
        Look("Leaf", leaf, "#1F3D22", "#A9C47C", None, ao=0.75, edge=0.0, vary=0.12, rough=0.8),
        Look("Glow", glow, glow, glow, None, ao=0, edge=0, vary=0, glow=2.2),
    ]


DARK = rgb("#2A2018")
PALE = rgb("#C99B5E")
