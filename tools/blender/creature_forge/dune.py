"""CREATURE FORGE: what the creatures of Sunfall share. Chiselled sandstone, copper, smoked joints and glass that holds the sun."""
import math

import numpy as np

from .beast import gem
from .forge import Look, arr, basis, curve, lerp, noise, resample, rgb, smoothstep, unit


def put(chunk, at, n, up=(0, 0, 1)):
    """Stands a slab (face at -y, up +z) on a place: the face looks along `n`."""
    return chunk.turn(basis(-arr(n), up)).move(at)


def slab(k, outline, thick, top=0.84, width=0.3, rough=0.2, ridge=0.16):
    """A chiselled slab. `outline` in x, z is convex; the face looks to -y and rises to an edge off its middle."""
    o = arr(outline)
    m = o.mean(axis=0)
    pts = []
    for x, z in o:
        f = top + k.u(-0.05, 0.05)
        pts.append((x, thick / 2, z))
        pts.append(((x - m[0]) * f + m[0], -thick * (0.5 - k.u(0, rough)), (z - m[1]) * f + m[1]))
    if k.lod < 2 and ridge:
        r = np.abs(o - m).max(axis=0) * 0.3
        for q in (1, -1):
            pts.append((m[0] + q * r[0] * k.u(0.2, 1), -thick * (0.5 + ridge), m[1] + q * r[1]))
    return k.stone(pts, width)


def shape(w, l, cut=0.28):
    """An outline for a slab: wide `w`, tall `l`, with broken corners."""
    w, l = w / 2, l / 2
    return [(-w, -l * (1 - cut)), (-w * (1 - cut), -l), (w * (1 - cut * 1.4), -l), (w, -l * (1 - cut * 1.2)), (w, l * (1 - cut * 1.6)), (w * (1 - cut * 1.6), l), (-w * (1 - cut), l), (-w, l * (1 - cut * 1.3))]


def beam(k, a, b, w, h, up=(0, 0, 1), width=0.2):
    """A squared bar from a to b."""
    a, b = arr(a), arr(b)
    m = basis(b - a, up)
    return k.stone([p + m[:, 0] * x * w / 2 + m[:, 2] * z * h / 2 for p in (a, b) for x in (-1, 1) for z in (-1, 1)], width)


def tier(k, bottom, top, height, bar=2.2):
    """(glass, copper) of a tray of sun glass that opens upwards. Stands on z = 0."""
    (a, b), (c, d) = (arr(bottom) / 2, arr(top) / 2)
    low = [(x * a, y * b, 0) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    high = [(x * c, y * d, height) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    glass = k.stone([arr(p) * (0.97, 0.97, 1) + (0, 0, 0.3) for p in low] + [arr(p) * (0.95, 0.95, 0.9) for p in high], 0.2)
    copper = [beam(k, high[i], high[(i + 1) % 4], bar, bar * 1.15) for i in range(4)]
    copper += [beam(k, low[i], high[i], bar * 0.8, bar * 0.8, (high[i][0], high[i][1], 0)) for i in range(4)]
    copper.append(k.box((a * 2 + bar, b * 2 + bar, bar * 1.2), 0.3, (0, 0, -bar * 0.6)))
    return glass, copper


def frieze(k, points, n, wide=0.9, deep=0.5):
    """A broken line of light let into a wall that looks along `n`."""
    return [beam(k, a, b, wide, deep, n, 0) for a, b in zip(points, points[1:])]


def axle(k, at, axis, radius, half, sides=12):
    """The pin of a hinge: a drum with chamfered lids."""
    c = 0.16 * radius
    q = k.lathe([(0, -half), (radius - c, -half), (radius, -half + c), (radius, half - c), (radius - c, half), (0, half)], sides)
    return q.turn(basis(axis) @ np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float)).move(at)


def limb(k, a, b, r0, r1, at=(0.06, 0.94), flat=0.9, up=(0, 0, 1), sides=7, width=0.35, turn=0):
    """A squared muscle of stone with a collar at both ends."""
    a, b = arr(a), arr(b)
    p = [lerp(a, b, lerp(at[0], at[1], t)) for t in (0, 0.16, 0.6, 0.9, 1)]
    r = [r0 * 0.84, r0, lerp(r0, r1, 0.45), r1, r1 * 0.82]
    return gem(k, [(q, s, s * flat) for q, s in zip(p, r)], sides, width, turn, up)


def looks(tile=18.0, freq=0.035, glow=1.7):
    def dusty(p, n, c, ao, joint):  # sand lies on what looks up, the foot of things is darker
        k = smoothstep(0.55, 0.98, n[:, 2]) * (0.55 + 0.45 * noise(p, freq * 3, 4, 2))
        c = lerp(c, rgb("#F0C98C"), np.clip(k * 0.5, 0, 1)[:, None])
        return c * (1 + 0.09 * noise(p * np.array([0.25, 0.25, 1.0]), freq * 2.4, 7, 2))[:, None]

    def sun(p, n, c, ao, joint):
        d = noise(p, freq * 1.2, 11, 3)
        v = np.abs(noise(p * np.array([1, 1, 0.6]), freq * 2.6, 13, 2))
        c = lerp(rgb("#B9500E"), rgb("#FFB42C"), smoothstep(-0.55, 0.45, d)[:, None])
        return lerp(c, rgb("#FFE39A"), (smoothstep(0.10, 0.0, v) * 0.65)[:, None])

    return [
        Look("Sand", "#DB9148", "#6B3014", "#FFDFA6", "sandstone", tile=tile, ao=0.95, edge=0.6, vary=0.10, rough=0.85, paint=dusty),
        Look("Copper", "#8A4427", "#2A120B", "#EE9C62", "brass", tile=tile * 0.7, ao=0.9, edge=0.7, vary=0.07, metal=0.55, rough=0.42),
        Look("Joint", "#4B3A33", "#1B1210", "#8A6E5C", "smokestone", tile=tile * 0.8, ao=0.9, edge=0.5, vary=0.07, rough=0.55),
        Look("Sun", "#E58A1C", "#8C3A08", "#FFE7A8", "sunglass", tile=tile * 0.9, ao=0.35, edge=0.5, vary=0.04, rough=0.16, paint=sun),
        Look("Glow", "#FFBE3C", "#FFBE3C", "#FFBE3C", None, ao=0, edge=0, vary=0, glow=glow),
        Look("Wall", "#BE7440", "#5A2C18", "#E9BC84", "sandstone", tile=tile * 1.5, ao=0.95, edge=0.5, vary=0.13, rough=0.92, paint=dusty),
        Look("Shade", "#2B1710", "#2B1710", "#2B1710", None, ao=0, edge=0, vary=0, alpha=0.46),
    ]
