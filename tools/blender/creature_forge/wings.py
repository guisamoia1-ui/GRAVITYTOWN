"""CREATURE FORGE: wings, fins and mantles that bend. Their points hang on a chain of joints with soft borders."""
import math

import numpy as np

from .beast import Beast
from .forge import arr, basis, curve, lerp, resample, smoothstep, unit
from .motion import Clip, both, merge


def along(chunk, coord, chain, blend):
    """Weights from a coordinate. `chain` is [(joint, where it begins)], rising; `blend` is half the soft border."""
    out = []
    for p in chunk.v:
        s = coord(p)
        k = [1.0] + [float(smoothstep(b - blend, b + blend, s)) for _, b in chain[1:]] + [0.0]
        w = [(chain[i][0], k[i] - k[i + 1]) for i in range(len(chain)) if k[i] - k[i + 1] > 0.004]
        out.append(w or [(chain[0][0], 1.0)])
    chunk.w = out
    return chunk


def line(points, per=8):
    """A smooth function through (x, y) pairs with rising x."""
    c = curve([(x, y, 0) for x, y in points], per)
    return lambda x: float(np.interp(x, c[:, 0], c[:, 1]))


def mantle(k, span, lead, trail, height, thick, rows=12, cols=30, side=None, part=(0.0, 1.0)):
    """The body sheet of a ray. Functions of a = 0..1 (middle to tip); height and thick also of s = 0..1 (front to back).
    `part` is the share of the depth it covers."""
    m, n = k.n(rows, 3), k.n(cols, 8)
    u = np.linspace(-1, 1, n + 1) if side is None else np.linspace(0, side, n + 1)
    g, th = np.zeros((m + 1, n + 1, 3)), np.zeros((m + 1, n + 1))
    for i in range(m + 1):
        s = lerp(part[0], part[1], i / m)
        for j, q in enumerate(u):
            a = abs(q)
            g[i, j] = (q * span, lerp(lead(a), trail(a), s), height(a, s))
            th[i, j] = max(thick(a, s), 0.02)
    return k.sheet(g, th)


def crescent(k, radius, arc, width, thick, steps=9, sharp=1.5):
    """A sickle around the origin in the y-z plane, its middle towards -y (the front)."""
    m = k.n(steps, 5)
    path = [(0, -radius * math.cos(a), radius * math.sin(a)) for a in np.linspace(-math.radians(arc) / 2, math.radians(arc) / 2, m + 1)]

    def profile(t):
        w = max(0.03, math.sin(math.pi * lerp(0.03, 0.97, t)) ** (1 / sharp))
        a, b = width * w, thick * w
        if k.lod == 2:
            return [(-b, 0), (0, -a * 0.45), (b, 0), (0, a)]
        return [(-b, 0.1 * a), (-b * 0.55, -a * 0.5), (b * 0.55, -a * 0.5), (b, 0.1 * a), (b * 0.25, a), (-b * 0.25, a)]

    return k.sweep(path, profile, angle=30, steer=lambda t: (0, -math.cos(lerp(-1, 1, t) * math.radians(arc) / 2), math.sin(lerp(-1, 1, t) * math.radians(arc) / 2)))


def ribbon(k, path, widths, thick, side=(1, 0, 0), across=3, curl=0.0):
    """A flat band along a path."""
    p = resample(curve(path, 6), k.n(12, 4) + 1)
    w = np.interp(np.linspace(0, 1, len(p)), np.linspace(0, 1, len(widths)), widths)
    n = k.n(across, 2)
    t = np.gradient(p, axis=0)
    g = np.zeros((len(p), n + 1, 3))
    for i in range(len(p)):
        x = unit(arr(side) - unit(t[i]) * np.dot(side, unit(t[i])))
        z = np.cross(x, unit(t[i]))
        for j in range(n + 1):
            q = 2 * j / n - 1
            g[i, j] = p[i] + x * q * w[i] + z * curl * w[i] * (q * q - 0.5)
    return k.sheet(g, thick)


class Flyer(Beast):
    """Clips of a creature that hangs in the air. `wings` is [(joint without side, share of the beat, delay in turns)]."""

    def __init__(self, rig, s, ready, sleep, wings, beat=16, **more):
        super().__init__(rig, s, ready, more.pop("stance", {}), sleep, more.pop("den", {}), **more)
        self.wings, self.beat = wings, beat

    def flap(self, turns, much=1.0, glide=0.0):
        """Wings at a moment of the beat (in turns). Down is quick, up is slow."""
        o = {}
        for joint, share, late in self.wings:
            q = 2 * math.pi * (turns - late)
            a = math.sin(q + 0.35 * math.sin(q))
            o = merge(o, both(joint, (4 * much * share * math.cos(q), -self.beat * share * much * a + glide, 0)))
        return o

    def hover(self, seconds=6, beats=2, much=0.7, sway=1.0, rise=0.03, extra=None):
        c = self.awake("ReadyIdle", seconds, True)
        w = 2 * math.pi / seconds
        body, chest = self.spine[0], self.spine[1]

        def fn(t):
            o = self.flap(beats * t / seconds, much)
            b = math.sin(w * beats * t - 1.1)
            o = merge(o, {body: (1.0 * sway * math.sin(w * t), 1.6 * sway * math.sin(w * t + 0.6), 2.0 * sway * math.sin(w * t - 0.4), 0.02 * self.s * sway * math.sin(w * t), 0, rise * self.s * b), chest: (1.0 * b, 0, 1.2 * sway * math.sin(w * t - 0.9))})
            for i, j in enumerate(self.tail):
                o[j] = (3.0 * math.sin(w * beats * t - 1.6 - 0.7 * i), 0, 5.0 * sway * math.sin(w * t - 0.6 * i))
            return o

        c.add(fn)
        if extra:
            c.add(extra)
        self.out.append(c)
        return c

    def glide(self, seconds, distance, beats=1, much=1.2, pitch=3.0, rise=0.05, lean=None, extra=None):
        c = self.lights(Clip(self.rig, "Locomotion", seconds, True, merge(self.ready, lean or {})))
        w = 2 * math.pi * beats / seconds
        body, chest = self.spine[0], self.spine[1]
        c.add(lambda t: merge(self.flap(beats * t / seconds, much), {body: (pitch * math.sin(w * t - 0.9), 0, 0, 0, 0, rise * self.s * math.sin(w * t - 1.3)), chest: (-pitch * 0.6 * math.sin(w * t - 1.3), 0, 0)}, {j: (5 * math.sin(w * t - 1.8 - 0.8 * i), 0, 0) for i, j in enumerate(self.tail)}))
        for i in range(beats):
            c.mark((i + 0.25) * seconds / beats, "WING_BEAT")
        if extra:
            c.add(extra)
        self.out.append(c)
        return dict(stride=distance, seconds=seconds)
