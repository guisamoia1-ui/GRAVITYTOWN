"""CREATURE FORGE: what the creatures of Frostveil share. Old ice that breaks in facets, shards that catch the sky, and
snow that lies on everything that looks up and hangs from its borders in teeth."""
import math

import numpy as np

from .beast import gem
from .forge import Look, arr, basis, curve, lerp, noise, resample, rgb, smoothstep, unit
from .motion import m_euler
from .storm import Trunk

CYAN, AMBER = "#7ADBE9", "#FFA735"
ICE = [rgb(x) for x in ("#3F8FDC", "#7CC6F4", "#BFC6FA", "#F2F1FF")]


def ice(t, hue=0.0):
    """From the blue at the root of a shard through lavender to a white point."""
    x = max(0.0, min(0.9999, t)) * 3
    i = int(x)
    return lerp(lerp(ICE[i], ICE[i + 1], x - i), rgb("#B9A6F5"), hue * 0.5)


def shard(k, at, d, size, r, face=(0, 0, 1), flat=0.62, width=0.3, hue=0.0, root=-0.15, chisel=0.22, dim=1.0):
    """A crystal of ice from `at` along `d`: six sides, a broken end, its broad side towards `face`."""
    at, d = arr(at), unit(d)
    m, q = basis(d, face), [k.u(-1, 1) for _ in range(24)]
    n = 6 if k.lod < 2 else 4
    pts = []
    for j, (t, f) in enumerate(((root, 0.66), (0.24, 1.0), (0.64, 0.76))):
        for i in range(n):
            a = 2 * math.pi * (i + 0.5 * (j % 2)) / n + 0.3 * q[j]
            g = q[3 + (i * 3 + j) % 18]
            pts.append((math.cos(a) * r * f * (1 + 0.10 * g), (t + 0.05 * g * (j > 0)) * size, math.sin(a) * r * f * flat * (1 - 0.08 * g)))
    pts += [(q[21] * 0.18 * r, size, 0), ((q[21] * 0.18 + chisel) * r, size * 0.90, 0.1 * r), ((q[21] * 0.18 - chisel) * r, size * 0.86, -0.1 * r)]
    c = k.stone([at + m @ arr(p) for p in pts], width)
    h = (c.v - at) @ d / size
    c.tint = arr([ice(0.06 + 0.86 * t, hue) * dim for t in h])
    return c


def icicle(k, at, size, r, lean=(0, 0, 0)):
    """A tooth of ice that hangs."""
    at, d = arr(at), unit(arr((0, 0, -1)) + arr(lean))
    m = basis(d, (0, 1, 0))
    pts = [(math.cos(a) * r * f, t * size, math.sin(a) * r * f) for t, f in ((-0.12, 0.9), (0.18, 1.0), (0.55, 0.5)) for a in (0.3, 1.9, 3.5, 4.9)] + [(0.05 * r, size, 0)]
    c = k.stone([at + m @ arr(p) for p in pts], r * 0.12)
    c.tint = arr([ice(0.25 + 0.7 * t) for t in (c.v - at) @ d / size])
    return c


class Bone(Trunk):
    """A limb as a surface: `point(along, angle, lift)`; `along` counts studs from a, angle 90 looks along `face`."""

    def __init__(self, a, b, radii, face, flat=1.0):
        self.a, self.b = arr(a), arr(b)
        self.size = float(np.linalg.norm(self.b - self.a))
        self.m = basis(self.b - self.a, face)
        self.radii = curve(arr([(t, r, 0) for t, r in radii]), 5)
        self.flat = flat

    def r(self, y):
        return float(np.interp(y / self.size, self.radii[:, 0], self.radii[:, 1]))

    def point(self, y, a, lift=0.0):
        q, r = math.radians(a), self.r(y) + lift
        return self.a + self.m[:, 1] * y + self.m[:, 0] * math.cos(q) * r + self.m[:, 2] * math.sin(q) * r * self.flat

    def core(self, k, fat=0.95, sides=10, ends=(0.0, 1.0), steps=5, width=0.3, turn=0.0):
        return gem(k, [(self.a + self.m[:, 1] * self.size * t, self.r(t * self.size) * fat, self.r(t * self.size) * fat * self.flat) for t in np.linspace(*ends, steps)], sides, width, turn, self.m[:, 2])


def drape(k, point, along, across, thick, rows=5, cols=10, teeth=(0.0, 0.3), count=9, lift=0.0, angle=52.0, border=0.3, swap=False, round_=0.24, lump=0.5):
    """Snow on a surface. `point(u, v, lift)`; u runs `along`, v `across` from one border to the other; each border hangs
    over by up to `teeth` (a share of the width) in `count` teeth. `swap`: the surface takes (v, u)."""
    rows, cols = k.n(rows, 2), max(k.n(cols, 3), 4)
    zig = [[k.u(0.0, 0.45) if i % 2 else k.u(0.7, 1.0) for i in range(2 * count + 1)] for _ in range(2)]
    put = (lambda u, v, l: point(v, u, l)) if swap else point
    (u0, u1), (v0, v1) = along, across
    g, th = np.zeros((rows + 1, cols + 1, 3)), np.zeros((rows + 1, cols + 1))
    wide = v1 - v0
    side = [[k.u(-1, 1) for _ in range(9)] for _ in range(2)]
    freq = 0.11 / max(0.2, thick)
    for j in range(cols + 1):
        s = j / cols
        a, b = (float(np.interp(s * 2 * count, range(2 * count + 1), z)) for z in zig)
        for i in range(rows + 1):
            t = i / rows
            c = round_ * (max(0, 1 - s / 0.16) ** 2 + max(0, 1 - (1 - s) / 0.16) ** 2)  # no square corners
            v = lerp(v0 - wide * (teeth[0] * a - c), v1 + wide * (teeth[1] * b - c), t)
            e0, e1 = (float(np.interp(t * 8, range(9), z)) for z in side)
            u = lerp(u0 + (u1 - u0) * 0.05 * e0 * (round_ > 0), u1 + (u1 - u0) * 0.05 * e1 * (round_ > 0), s)
            fat = border + (1 - border) * math.sin(math.pi * min(1, max(0, 0.06 + 0.88 * t))) ** 0.6 * (0.45 + 0.55 * math.sin(math.pi * min(1, max(0, 0.08 + 0.84 * s))) ** 0.5)
            th[i, j] = 2 * thick * fat
            p = put(u, v, lift)
            g[i, j] = put(u, v, lift + lump * thick * float(noise(arr([p]), freq, 21, 2)[0]))
    return k.sheet(g, th, angle)


def tuft(k, at, d, n, l, w, h, curl=0.12, width=0.0):
    """Fur as ice would grow it: a leaf of three facets that lies back along `d`, its ridge towards `n`."""
    m = basis(d, n)
    pts = [(-0.42 * w, 0, 0), (0.42 * w, 0, 0), (-w, 0.40 * l, -0.1 * h), (w, 0.44 * l, -0.1 * h), (-0.5 * w, 0.78 * l, -0.2 * h), (0, l, -curl * l), (0, 0.04 * l, h), (0, 0.46 * l, 1.15 * h), (0, 0.3 * l, -0.7 * h)]
    return k.stone([arr(at) + m @ arr(p) for p in pts], width)


class Crust:
    """False snow over a sleeper, in plates that share their broken borders. `mound`: (y, top, half width) along the body;
    `cuts`: where the rows of plates end; `tier`: for each row the borders from the ridge (0) to the ground (1)."""

    def __init__(self, mound, cuts, tier, size=1.0, lumps=6.5, seed=300, wild=6.5):
        self.mound, self.cuts, self.tier, self.size, self.lumps, self.seed, self.wild = arr(mound), cuts, tier, size, lumps, seed, wild
        self.plates = {}  # name -> (row, tier, side)
        for i, t in enumerate(tier):
            for j in range(len(t) - 1):
                for s, x in ((1, "_L"), (-1, "_R")):
                    self.plates[f"Crust{i + 1}{'ab'[j] if len(t) > 2 else ''}{x}"] = (i, j, s)

    def height(self, x, y):
        top, w = (float(np.interp(y, self.mound[:, 0], self.mound[:, i])) for i in (1, 2))
        s, p = min(1.0, abs(x) / max(0.01 * self.size, w)), arr([(x, y, 0)]) / self.size
        fold = 1 - abs(2.0 * float(noise(p * (1, 0.55, 1), 0.030, 71, 2)[0]))  # drifts with an edge, as the wind leaves them
        step = float(noise(p, 0.075, 77, 2)[0])
        return top * (1 - s ** 2.3) ** 1.25 + self.size * self.lumps * ((fold - 0.55) + 0.37 * step) * (1 - s ** 3) * float(smoothstep(0, 24 * self.size, top))

    def _jag(self, a, seed, much):  # the same broken line for the two plates that share it
        return much * float(noise(arr([(a, 0.0, 0.0)]), 1.0, seed, 2)[0]) * 1.6

    def at(self, i, j, s, u, v, gap=0.0):
        """A place on the snow: u across the plate (0 at the ridge), v along the body."""
        t, side = self.tier[i], self.seed + (0 if s > 0 else 50)
        a, b = t[j], t[j + 1]
        a += self._jag(i * 2.3 + v * 2.0, side + j, 0.05) if j else 0
        b += self._jag(i * 2.3 + v * 2.0, side + 1 + j, 0.05) if j + 2 < len(t) else 0
        q = lerp(a + gap * 0.010, b - gap * 0.010, u)
        y0, y1 = (self.cuts[i + e] + (self._jag(q * 3.4, side + 100 + i + e, self.wild * self.size) if 0 < i + e < len(self.cuts) - 1 else 0) for e in (0, 1))
        y = lerp(y0 + gap * self.size, y1 - gap * self.size, v)
        x = s * q * float(np.interp(y, self.mound[:, 0], self.mound[:, 2]))
        return arr((x, y, max(0.3 * self.size, self.height(x, y))))

    def centre(self, n):
        return self.at(*self.plates[n], 0.5, 0.5)

    def normal(self, n):
        i, j, s = self.plates[n]
        m = unit(np.cross(self.at(i, j, s, 0.9, 0.5) - self.at(i, j, s, 0.1, 0.5), self.at(i, j, s, 0.5, 0.9) - self.at(i, j, s, 0.5, 0.1)))
        return m if m[2] > 0 else -m

    def sheet(self, k, n, thick, rows=7, cols=7, gap=0.35):
        i, j, s = self.plates[n]
        rows, cols = k.n(rows, 2), k.n(cols, 2)
        g = arr([[self.at(i, j, s, a / cols, b / rows, gap) for a in range(cols + 1)] for b in range(rows + 1)])
        return k.sheet(g - self.normal(n) * thick * 0.46, thick, 40)

    def lie(self, n, place, tilt=0.10):
        """(turn, shift) of a plate that has come to rest flat on a place."""
        i, j, s = self.plates[n]
        a, up = self.normal(n), unit(arr((tilt * math.sin(7 * i + 3 * j + s), tilt * math.cos(5 * i + 2 * j - s), 1)))
        f = np.cross(a, up)
        f = unit(f) if np.linalg.norm(f) > 1e-6 else arr((1, 0, 0))
        turn = np.stack([f, np.cross(up, f), up], axis=1) @ np.stack([f, np.cross(a, f), a], axis=1).T
        return m_euler(turn), arr(place) - self.centre(n)



def looks(tile=18.0, freq=0.035, glow=1.9):
    def frosted(p, n, c, ao, joint):  # rime on what looks up
        up = smoothstep(0.45, 0.92, n[:, 2] + 0.35 * noise(p, freq * 2.6, 5, 2))
        c = c * (1 + 0.12 * noise(p, freq * 1.4, 3, 2))[:, None]
        return lerp(c, rgb("#C9DAEE"), (up * 0.55)[:, None])

    def banked(p, n, c, ao, joint):  # snow: blue where it turns away from the sky
        low = smoothstep(0.45, -0.5, n[:, 2])
        return lerp(c, rgb("#8FB0DE"), (low * 0.6)[:, None]) * (1 + 0.04 * noise(p, freq * 2.0, 8, 2))[:, None]

    def layered(p, n, c, ao, joint):  # old ice: bands of blue and lavender
        d = noise(p * arr((1, 1, 1.8)), freq * 1.5, 11, 3)
        return lerp(lerp(c, rgb("#5F86C8"), (smoothstep(0.0, -0.6, d) * 0.6)[:, None]), rgb("#C6C3F0"), (smoothstep(0.1, 0.7, d) * 0.5)[:, None])

    return [
        Look("Snow", "#E4EDF6", "#6F92C4", "#FFFFFF", "snow", tile=tile * 0.9, ao=0.75, edge=0.35, vary=0.03, rough=0.85, paint=banked),
        Look("Frost", "#9CB8DF", "#2A4A86", "#F0F7FF", "ice", tile=tile, ao=0.9, edge=0.8, vary=0.08, rough=0.45, paint=layered),
        Look("Deep", "#465A84", "#0D1528", "#93ACD6", "deepstone", tile=tile * 0.9, ao=0.95, edge=0.6, vary=0.10, rough=0.6, paint=frosted),
        Look("Joint", "#1F2A43", "#080C18", "#4A6190", "deepstone", tile=tile * 0.8, ao=0.9, edge=0.5, vary=0.07, rough=0.6),
        Look("Shard", "#FFFFFF", "#5E8FD8", "#FFFFFF", "stormglass", tile=tile * 1.2, ao=0.55, edge=0.7, vary=0.05, rough=0.16),
        Look("Claw", "#C9B9A6", "#5A4A44", "#F6EDE0", "ivory", tile=tile * 0.7, ao=0.9, edge=0.6, vary=0.06, rough=0.55),
        Look("Glow", CYAN, CYAN, CYAN, None, ao=0, edge=0, vary=0, glow=glow),
        Look("Ember", AMBER, AMBER, AMBER, None, ao=0, edge=0, vary=0, glow=glow),
    ]
