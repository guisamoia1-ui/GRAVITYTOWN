"""sky.py: the sky of Gravity Town and the clouds that float in it, as pictures. No model, no upload, no outside picture.

    blender -b --factory-startup -P tools/blender/sky.py -- look [view ...]   quick pictures straight from the tracer
    blender -b --factory-startup -P tools/blender/sky.py -- build             everything into assets/gravity-town/sky
    blender -b --factory-startup -P tools/blender/sky.py -- faces | store | cards   the steps of `build`, one by one
    blender -b --factory-startup -P tools/blender/sky.py -- check             previews from the files that `build` left

The place is composed in PLACE below: a sea of cloud far down, great cumulus around the horizon, a few clouds between, ice above.
sky_trace.glsl looks at it. Pictures of the previews go to GT_PREVIEW (sky-*.png).
"""
import hashlib
import inspect
import json
import math
import os
import struct
import sys
import tempfile
import time
import zlib

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "assets", "gravity-town", "sky")
PREVIEW = os.environ.get("GT_PREVIEW", os.path.join(ROOT, "build"))

SUN = np.array([-0.42, 0.66, 0.62]) / np.linalg.norm([-0.42, 0.66, 0.62])
DEEP = 40.0      # from the eye down to the sea
CHART = 1400.0   # the side of the chart of the sea
SEA_SCALE = 0.72 # of the clouds of the sea
KNEE, TOP = 0.4, 0.97 # where the shoulder of the picture begins and ends
SKYLIGHT = 0.9   # how bright the blue is that falls into the shade

# ------------------------------------------------------------------------------------------------------------- the bodies
# A model is a heap of balls that stands on 0 and is about two units wide.


def crowd(rng, balls, count, low, high, sink, top=0.15):
    """Smaller balls that sit on the skin of `balls`, none of them buried in another."""
    n = len(balls)
    v = rng.normal(size=(n, count, 3))
    v /= np.linalg.norm(v, axis=2, keepdims=True)
    v[..., 1] = np.where(v[..., 1] < -0.3, -v[..., 1], v[..., 1])
    r = balls[:, None, 3] * rng.uniform(low, high, (n, count)) * (1 + top * np.maximum(v[..., 1], 0))
    c = balls[:, None, :3] + v * (balls[:, None, 3] - r * sink)[..., None]
    c, r = c.reshape(-1, 3), r.reshape(-1)
    keep = np.ones(len(r), bool)
    for at in range(0, len(r), 512):
        away = np.linalg.norm(c[at:at + 512, None] - balls[None, :, :3], axis=2)
        keep[at:at + 512] = ~(away + r[at:at + 512, None] * 0.5 < balls[None, :, 3]).any(axis=1)
    return np.column_stack([c, r])[keep]


def tower(seed, columns, small=(12, 6)):
    """The balls of a great cumulus. Columns: x, z, radius of the foot, height, lean x, lean z. Each is a pile of large balls that
    swells at the top; what stands between two columns stays a deep fold."""
    rng = np.random.default_rng(seed)
    big = []
    for x, z, foot, height, lean_x, lean_z in columns:
        y = foot * 0.3
        while True:
            u = min(y / height, 1.0)
            r = foot * (1.0 - 0.42 * math.sin(min(u * 1.5, 1.0) * 1.5708) + 0.3 * math.exp(-((u - 0.82) / 0.2) ** 2))
            if y + r * 0.9 > height and y > foot * 0.31:
                r = foot * 0.62
                big.append((x + lean_x * height, height - r, z + lean_z * height, r))
                break
            many = 1 if r < foot * 0.5 else int(rng.integers(2, 5))
            turn = rng.uniform(0, 6.283)
            for k in range(many):
                a = turn + k * 6.283 / many + rng.uniform(-0.5, 0.5)
                away = r * rng.uniform(0.34, 0.66)
                big.append((x + lean_x * u * height + math.cos(a) * away, y + rng.uniform(-0.2, 0.25) * r,
                            z + lean_z * u * height + math.sin(a) * away, r * rng.uniform(0.5, 0.74)))
            y += r * rng.uniform(0.45, 0.7)
    whole = balls = np.array(big)
    for many in small:
        more = crowd(rng, balls, many, 0.24, 0.56, 0.45)
        whole = np.vstack([whole, more])
        balls = more
    return whole


def ridge(seed, count, height, foot, across=0.1):
    """Columns of a long bank whose heads go up and down."""
    rng = np.random.default_rng(seed)
    columns = []
    for k in range(count):
        u = (k + 0.5) / count * 2 - 1
        fall = 1 - 0.62 * abs(u) ** 2.2
        columns.append((u * 0.86, rng.uniform(-across, across), foot * rng.uniform(0.75, 1.25) * (0.6 + 0.4 * fall),
                        height * rng.uniform(0.5, 1.0) * fall, rng.uniform(-0.1, 0.1), 0.0))
        if k % 2:
            columns.append((u * 0.8, across * 2.2, foot * 0.8, height * rng.uniform(0.35, 0.6) * fall, 0.0, 0.1))
    return columns


def deck(seed, count):
    """Columns of a piece of the sea: many heaps that touch, the highest near the middle, a torn edge."""
    rng = np.random.default_rng(seed)
    columns = []
    while len(columns) < count:
        a, far = rng.uniform(0, 6.283), 0.95 * math.sqrt(rng.uniform(0, 1))
        far *= 1 + 0.16 * math.sin(3 * a + 1.0) + 0.1 * math.sin(5 * a)
        x, z, foot = math.cos(a) * far, math.sin(a) * far * 0.9, rng.uniform(0.09, 0.27) * (1.1 - 0.5 * min(far, 1.0))
        if all(math.hypot(x - c[0], z - c[1]) > 0.62 * (foot + c[2]) for c in columns):
            columns.append((x, z, foot, foot * rng.uniform(1.0, 1.9), 0.0, 0.0))
    return columns


MODELS = {
    # the great one of the north-west: towers behind and beside each other, the highest left of the middle
    "monarch": (lambda: tower(11, [
        (-0.16, -0.02, 0.33, 1.02, -0.04, 0.0), (0.18, 0.08, 0.29, 0.76, 0.1, 0.0), (-0.47, 0.06, 0.27, 0.68, -0.12, 0.0),
        (0.46, -0.02, 0.25, 0.55, 0.12, 0.0), (0.68, 0.08, 0.2, 0.36, 0.12, 0.0), (-0.72, 0.0, 0.2, 0.4, -0.12, 0.0),
        (0.02, 0.36, 0.22, 0.47, 0.02, 0.05), (-0.32, 0.36, 0.2, 0.37, -0.05, 0.05), (0.34, 0.33, 0.18, 0.32, 0.05, 0.05),
        (0.86, 0.02, 0.14, 0.2, 0.0, 0.0), (-0.9, 0.05, 0.14, 0.2, 0.0, 0.0), (1.0, 0.0, 0.08, 0.1, 0.0, 0.0),
        (0.56, 0.3, 0.14, 0.2, 0.0, 0.0), (-0.62, 0.3, 0.14, 0.2, 0.0, 0.0)])),
    # the one of the east: two towers that part at the top
    "citadel": (lambda: tower(29, [
        (-0.19, 0.0, 0.32, 0.93, -0.12, 0.0), (0.24, 0.05, 0.3, 0.72, 0.16, 0.0), (0.02, 0.24, 0.25, 0.5, 0.0, 0.05),
        (0.54, 0.0, 0.24, 0.46, 0.12, 0.0), (-0.52, 0.05, 0.25, 0.5, -0.16, 0.0), (0.76, 0.05, 0.16, 0.26, 0.0, 0.0),
        (-0.78, 0.0, 0.17, 0.28, 0.0, 0.0), (-0.32, 0.34, 0.18, 0.3, 0.0, 0.0), (0.4, 0.33, 0.16, 0.27, 0.0, 0.0),
        (0.94, 0.0, 0.1, 0.13, 0.0, 0.0), (-0.96, 0.0, 0.1, 0.13, 0.0, 0.0)])),
    "tower": (lambda: tower(37, [
        (-0.04, 0.0, 0.31, 0.86, 0.07, 0.02), (0.27, 0.05, 0.25, 0.54, 0.12, 0.0), (-0.32, 0.03, 0.25, 0.46, -0.1, 0.0),
        (0.54, 0.0, 0.16, 0.26, 0.0, 0.0), (-0.58, 0.0, 0.16, 0.22, 0.0, 0.0), (0.05, 0.3, 0.2, 0.32, 0.0, 0.0),
        (0.74, 0.0, 0.09, 0.12, 0.0, 0.0), (-0.75, 0.0, 0.09, 0.12, 0.0, 0.0)])),
    "tower2": (lambda: tower(41, [
        (0.15, 0.0, 0.28, 0.7, -0.06, 0.02), (-0.2, 0.05, 0.27, 0.54, -0.1, 0.0), (0.46, 0.03, 0.24, 0.43, 0.12, 0.0),
        (-0.5, 0.0, 0.21, 0.33, -0.1, 0.0), (0.72, 0.0, 0.15, 0.2, 0.0, 0.0), (-0.75, 0.0, 0.14, 0.17, 0.0, 0.0),
        (0.0, 0.3, 0.18, 0.27, 0.0, 0.0), (0.9, 0.0, 0.08, 0.1, 0.0, 0.0), (-0.92, 0.0, 0.08, 0.1, 0.0, 0.0)])),
    "bank": (lambda: tower(53, ridge(53, 11, 0.34, 0.15), (10, 5))),
    "bank2": (lambda: tower(67, ridge(67, 8, 0.46, 0.19), (10, 5))),
    "puff": (lambda: tower(71, [
        (-0.12, 0.0, 0.27, 0.58, -0.05, 0.0), (0.24, 0.05, 0.24, 0.42, 0.12, 0.0), (-0.44, 0.0, 0.2, 0.3, -0.12, 0.0),
        (0.55, 0.0, 0.16, 0.23, 0.1, 0.0), (0.05, 0.27, 0.2, 0.33, 0.0, 0.0), (-0.68, 0.03, 0.11, 0.14, 0.0, 0.0),
        (0.76, 0.0, 0.09, 0.11, 0.0, 0.0)], (11, 5))),
    "puff2": (lambda: tower(83, [
        (0.2, 0.0, 0.23, 0.44, 0.06, 0.0), (-0.12, 0.03, 0.2, 0.3, -0.1, 0.0), (0.5, 0.0, 0.16, 0.25, 0.1, 0.0),
        (-0.42, 0.0, 0.14, 0.2, 0.0, 0.0), (-0.68, 0.0, 0.09, 0.1, 0.0, 0.0), (0.74, 0.0, 0.08, 0.1, 0.0, 0.0)], (11, 5))),
    # heaps of a field, to be seen from above
    "field": (lambda: tower(97, [
        (-0.1, -0.05, 0.3, 0.42, 0.0, 0.0), (0.3, 0.12, 0.25, 0.32, 0.1, 0.0), (-0.42, 0.2, 0.22, 0.28, -0.1, 0.0),
        (0.1, -0.45, 0.22, 0.26, 0.0, -0.1), (-0.15, 0.48, 0.2, 0.24, 0.0, 0.1), (0.62, -0.2, 0.16, 0.18, 0.0, 0.0),
        (-0.62, -0.3, 0.17, 0.2, 0.0, 0.0), (0.45, 0.55, 0.13, 0.14, 0.0, 0.0), (-0.65, 0.6, 0.1, 0.11, 0.0, 0.0),
        (0.72, 0.3, 0.1, 0.11, 0.0, 0.0), (-0.3, -0.7, 0.12, 0.13, 0.0, 0.0), (0.42, -0.68, 0.09, 0.1, 0.0, 0.0)], (11, 5))),
    "deck": (lambda: tower(103, deck(103, 64), (9, 4))),
}
NAMES = list(MODELS)
_made = {}


def kept(name, make):
    """Heaping thousands of balls takes a while: they are kept in the temporary folder until their recipe changes."""
    recipe = "".join(inspect.getsource(f) for f in (crowd, tower, ridge, deck, sea_balls, noise2, make))
    mark = hashlib.md5((recipe + name).encode()).hexdigest()[:16]
    path = os.path.join(tempfile.gettempdir(), f"gt-sky-{mark}.npy")
    if os.path.exists(path):
        return np.load(path)
    balls = make()
    np.save(path, balls)
    return balls


def model(name):
    """The balls of a model and the box around them: half width, height, half depth."""
    if name not in _made:
        balls = kept(name, MODELS[name])
        reach = lambda axis: float((np.abs(balls[:, axis]) + balls[:, 3]).max()) + 0.1
        _made[name] = balls, (reach(0), float((balls[:, 1] + balls[:, 3]).max()) + 0.08, reach(2))
    return _made[name]


GRID = (192, 144, 128)

# The sea is one square of cloud that repeats, wide enough that nobody sees it (the chart below thins and lifts it differently
# everywhere). Heaps of every size, crowded in streets, with clear water between them.
SEA_SIDE, SEA_TOP, SEA_GRID = 256.0, 18.0, (1024, 1024, 72)


def sea_balls():
    rng = np.random.default_rng(29)
    lanes = [noise2(256, c, rng, wrap=True) for c in (6, 10)]
    crowdedness = lanes[0] * 0.65 + lanes[1] * 0.5

    def dense(x, z):
        return crowdedness[int(z / SEA_SIDE * 256) % 256, int(x / SEA_SIDE * 256) % 256]
    out, taken = [], []
    for many, low, high, need, tall in ((40, 13, 21, 0.1, 0.95), (170, 6, 11, -0.02, 0.85), (430, 2.8, 5.6, -0.16, 0.7), (420, 1.4, 2.8, -0.3, 0.55)):
        done = tries = 0
        while done < many and tries < many * 60:
            tries += 1
            x, z = rng.uniform(0, SEA_SIDE, 2)
            wide = rng.uniform(low, high)
            if dense(x, z) < need + rng.uniform(-0.12, 0.12):
                continue
            if any(((x - a + 128) % 256 - 128) ** 2 + ((z - b + 128) % 256 - 128) ** 2 < (0.42 * (wide + w)) ** 2 for a, b, w in taken):
                continue
            taken.append((x, z, wide))
            done += 1
            n = 9 if wide > 12 else 6 if wide > 5 else 4 if wide > 2.8 else 3
            piles = [(rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), rng.uniform(0.3, 0.42), tall * rng.uniform(0.8, 1.1), 0.0, 0.0)]
            for _ in range(n - 1):
                a, r = rng.uniform(0, 6.283), rng.uniform(0.35, 0.72)
                piles.append((math.cos(a) * r, math.sin(a) * r, rng.uniform(0.17, 0.33), tall * rng.uniform(0.25, 0.75), 0.0, 0.0))
            balls = tower(int(rng.integers(1 << 30)), piles, (9, 4) if wide > 12 else (8, 3) if wide > 5 else (7,))
            half = wide * 0.62
            a = rng.uniform(0, 6.283)
            balls = np.column_stack([balls[:, 0] * math.cos(a) - balls[:, 2] * math.sin(a), balls[:, 1],
                                     balls[:, 0] * math.sin(a) + balls[:, 2] * math.cos(a), balls[:, 3]]) * half
            foot = 1.6 + 0.25 * rng.uniform(-1, 1) * min(wide, 5)
            out.append(balls + np.array([x, foot, z, 0]))
    return np.vstack(out)


# ------------------------------------------------------------------------------------------------------------- the place
# azimuth: degrees from north (-z) towards east; far: units from the eye; scale: units per model unit; foot: height of its foot
# over the sea; turn: degrees; bump: the size of its largest bumps, in parts of the scale; flat: where its base is cut (or None).


def thing(model, azimuth, far, scale, foot=-2.0, turn=0.0, bump=0.085, flat=0.06, y=None):
    a = math.radians(azimuth)
    return dict(model=model, at=(math.sin(a) * far, (-DEEP + foot) if y is None else y, -math.cos(a) * far), scale=scale,
                turn=turn - azimuth, bump=bump, flat=flat)


def floating(model, azimuth, height, far, scale, turn=0.0, bump=0.26):
    """A cloud with a flat base in the free air, `height` degrees over the horizon."""
    return thing(model, azimuth, far * math.cos(math.radians(height)), scale, turn=turn, bump=bump, flat=0.06,
                 y=far * math.sin(math.radians(height)))


PLACE = [
    # the two that dominate
    thing("monarch", -50, 175, 96, foot=-6, turn=6, bump=0.115),
    thing("tower2", -14, 235, 62, foot=-5, turn=30, bump=0.125),
    thing("bank2", -84, 140, 50, foot=-3, turn=-14, bump=0.125),
    thing("citadel", 98, 205, 90, foot=-6, turn=-8, bump=0.115),
    thing("tower", 68, 300, 84, foot=-6, turn=20, bump=0.125),
    thing("bank", 122, 150, 46, foot=-3, turn=10, bump=0.125),
    # far away
    thing("tower2", 13, 480, 105, foot=-6, turn=0, bump=0.125),
    thing("bank2", 32, 390, 95, foot=-4, turn=10, bump=0.125),
    thing("tower", 46, 560, 120, foot=-6, turn=70, bump=0.125),
    thing("bank", -4, 360, 80, foot=-4, turn=-10, bump=0.125),
    thing("citadel", -98, 520, 130, foot=-6, turn=20, bump=0.125),
    thing("tower2", -122, 340, 84, foot=-5, turn=-30, bump=0.125),
    # the south, against the light
    thing("citadel", 164, 265, 78, foot=-6, turn=14, bump=0.12),
    thing("bank2", 190, 210, 56, foot=-4, turn=-8, bump=0.125),
    thing("tower", 141, 430, 110, foot=-6, turn=20, bump=0.125),
    thing("bank", 226, 330, 86, foot=-4, turn=6, bump=0.125),
    thing("tower2", 246, 500, 105, foot=-5, turn=50, bump=0.125),
    # standing out of the sea nearer by
    thing("puff", -24, 104, 20, foot=-3, turn=20, bump=0.16),
    thing("puff2", 26, 130, 26, foot=-3, turn=-20, bump=0.16),
    thing("puff", 58, 92, 17, foot=-3, turn=60, bump=0.16),
    thing("puff", 150, 110, 20, foot=-3, turn=10, bump=0.16),
    thing("puff2", -106, 96, 21, foot=-3, turn=0, bump=0.16),
    thing("puff", 205, 88, 16, foot=-3, turn=-30, bump=0.16),
    thing("bank", -135, 150, 40, foot=-3, turn=15, bump=0.125),
    # under the eye, around the opening
    thing("bank2", -78, 50, 27, foot=-3, turn=64, bump=0.14),
    thing("tower2", -128, 39, 17, foot=-3, turn=30, bump=0.14),
    thing("field", -112, 92, 34, foot=-3, turn=20, bump=0.12),
    thing("puff", -28, 46, 13, foot=-3, turn=100, bump=0.16),
    thing("puff2", 176, 34, 13, foot=-3, turn=40, bump=0.16),
    thing("field", -48, 82, 20, foot=-3, turn=70, bump=0.13),
    # in the free air
    floating("puff", 10, 19, 190, 27, turn=10),
    floating("puff2", 40, 27, 190, 22, turn=-15),
    floating("puff", -100, 27, 185, 24, turn=20),
    floating("puff2", 146, 29, 185, 23, turn=0),
    floating("puff2", -163, 13, 270, 27, turn=0),
]


def noise2(size, cells, rng, wrap=False):
    """Smooth noise over a square, -1 to 1."""
    grid = rng.uniform(-1, 1, (cells + 3, cells + 3))
    if wrap:
        grid[cells:] = grid[:3]
        grid[:, cells:] = grid[:, :3]
    x = np.linspace(0, cells, size, endpoint=False)
    i = x.astype(int)
    f = x - i
    f = f * f * (3 - 2 * f)
    a = grid[i][:, i] * (1 - f)[None, :] + grid[i][:, i + 1] * f[None, :]
    b = grid[i + 1][:, i] * (1 - f)[None, :] + grid[i + 1][:, i + 1] * f[None, :]
    return a * (1 - f)[:, None] + b * f[:, None]


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def chart(size=1024):
    """What becomes of the sea in each place. R: how full it is (1 is the whole of it), G: how high it is lifted. Rows go south."""
    rng = np.random.default_rng(5)
    line = (np.arange(size) + 0.5) / size * CHART - CHART / 2
    x, z = np.meshgrid(line, line)
    broad = sum(noise2(size, c, rng) * w for c, w in ((9, 0.5), (19, 0.35), (41, 0.22)))
    small = sum(noise2(size, c, rng) * w for c, w in ((70, 0.6), (140, 0.4)))
    full = 0.8 + 0.95 * broad + 0.35 * small
    # a valley of clear air that winds from the south-east, under the island, to the north
    bend = 16 * np.sin(z / 47.0 + 0.6) + 34 * np.sin(z / 131.0 + 2.0)
    way = np.abs(x - bend) / (3.2 + 0.04 * np.abs(z))
    full -= 0.6 * np.exp(-way ** 2) * (0.8 + 0.2 * np.sin(z / 17.0))
    full += 0.3 * np.exp(-(x ** 2 + z ** 2) / 110.0 ** 2)
    # straight down it parts: the deep blue is seen there (the heaps around it are in PLACE)
    for cx, cz, r, more in ((-7, 1, 14, -0.8), (34, 30, 10, -0.7)):
        full += more * np.exp(-((x - cx) ** 2 + (z - cz) ** 2) / r ** 2)
    out = np.zeros((size, size, 4), np.float32)
    out[..., 0] = np.clip(full, -0.6, 1.25)
    out[..., 1] = np.clip(3.0 * broad + 1.0 * small, -3.0, 3.6)
    return out


# ------------------------------------------------------------------------------------------------------------- the tracer

FACES = { # the middle of a face, and where its right and its lower edge lie
    "Front": ((0, 0, -1), (1, 0, 0), (0, -1, 0)),
    "Left": ((1, 0, 0), (0, 0, 1), (0, -1, 0)),
    "Back": ((0, 0, 1), (-1, 0, 0), (0, -1, 0)),
    "Right": ((-1, 0, 0), (0, 0, -1), (0, -1, 0)),
    "Up": ((0, 1, 0), (0, 0, -1), (-1, 0, 0)),
    "Down": ((0, -1, 0), (0, 0, -1), (1, 0, 0)),
}


class Tracer:
    def __init__(self, place=PLACE):
        import gpu
        self.gpu = gpu
        gpu.init()
        self.noise = self._noise()
        self.bodies = self._bodies()
        self.ground = self._picture(chart(), "RGBA32F")
        self.place(place)
        self.shader = self._trace_shader()

    def _source(self, name):
        with open(os.path.join(HERE, name), encoding="utf-8") as f:
            return f.read()

    def _picture(self, array, form):
        g = self.gpu
        h, w = array.shape[:2]
        flat = np.ascontiguousarray(array, np.float32).ravel()
        t = g.types.GPUTexture((w, h), format=form, data=g.types.Buffer("FLOAT", flat.size, flat))
        t.filter_mode(True)
        t.extend_mode("EXTEND")
        return t

    def _wait(self):
        self.gpu.types.GPUTexture((1, 1), format="R32F").read()

    def _noise(self):
        g = self.gpu
        info = g.types.GPUShaderCreateInfo()
        info.image(0, "RGBA16", "FLOAT_3D", "tile", qualifiers={"WRITE"})
        info.push_constant("INT", "slice")
        info.local_group_size(8, 8, 8)
        info.compute_source(self._source("sky_noise.glsl"))
        shader = g.shader.create_from_info(info)
        texture = g.types.GPUTexture((256, 256, 257), format="RGBA16")
        for s in range(0, 257, 8):
            shader.image("tile", texture)
            shader.uniform_int("slice", s)
            g.compute.dispatch(shader, 32, 32, 1)
            self._wait()
        texture.filter_mode(True)
        texture.extend_mode("REPEAT")
        return texture

    def _bodies(self):
        g = self.gpu
        info = g.types.GPUShaderCreateInfo()
        info.image(0, "R16F", "FLOAT_3D", "body", qualifiers={"WRITE"})
        info.sampler(0, "FLOAT_2D", "balls")
        info.sampler(1, "FLOAT_3D", "noise")
        info.push_constant("VEC2", "swirl")
        info.push_constant("VEC3", "corner")
        info.push_constant("VEC3", "pace")
        info.push_constant("IVEC3", "first")
        info.push_constant("INT", "slice")
        info.push_constant("INT", "count")
        info.push_constant("INT", "flat_")
        info.local_group_size(8, 8, 4)
        info.compute_source(self._source("sky_volume.glsl"))
        shader = g.shader.create_from_info(info)

        def bake(texture, balls, corner, pace, first, size, flat, slices, swirl):
            order = balls[np.argsort(-balls[:, 3])]
            rows = (len(balls) + 127) // 128 or 1
            sheet = np.zeros((rows, 128, 4), np.float32)
            sheet.reshape(-1, 4)[:len(balls)] = order
            source = self._picture(sheet, "RGBA32F")
            source.filter_mode(False)
            for s in range(0, size[2], slices):
                shader.image("body", texture)
                shader.uniform_sampler("balls", source)
                shader.uniform_sampler("noise", self.noise)
                shader.uniform_float("swirl", swirl)
                shader.uniform_float("corner", corner)
                shader.uniform_float("pace", pace)
                shader.uniform_int("first", first)
                shader.uniform_int("slice", s)
                shader.uniform_int("count", len(balls))
                shader.uniform_int("flat_", 1 if flat else 0)
                g.compute.dispatch(shader, size[0] // 8, size[1] // 8, slices // 4)
                self._wait()

        w, h, d = GRID
        bodies = g.types.GPUTexture((w, h, d * len(NAMES)), format="R16F")
        for m, name in enumerate(NAMES):
            balls, (bx, by, bz) = model(name)
            bake(bodies, balls, (-bx, 0, -bz), (2 * bx / w, by / h, 2 * bz / d), (0, 0, m * d), GRID, False, 4, (0.5, 0.06))
        bodies.filter_mode(True)
        bodies.extend_mode("EXTEND")

        w, h, d = SEA_GRID
        sea = g.types.GPUTexture(SEA_GRID, format="R16F")
        balls = kept("sea", sea_balls)
        copies = np.vstack([balls + np.array([i * SEA_SIDE, 0, k * SEA_SIDE, 0]) for i in (-1, 0, 1) for k in (-1, 0, 1)])
        step_ = 64
        pace = (SEA_SIDE / w, SEA_TOP / d, SEA_SIDE / h)
        part = step_ * pace[0]
        for z in range(0, h, step_):
            for x in range(0, w, step_):
                x0, z0 = x * pace[0], z * pace[2]
                dx = np.maximum(np.maximum(x0 - copies[:, 0], copies[:, 0] - x0 - part), 0)
                dz = np.maximum(np.maximum(z0 - copies[:, 2], copies[:, 2] - z0 - part), 0)
                mine = copies[np.hypot(dx, dz) < copies[:, 3] + 9.0]
                bake(sea, mine if len(mine) else copies[:1] + np.array([0, 900, 0, 0]), (x0, 0, z0), pace, (x, z, 0), (step_, step_, d), True, 32, (SEA_SIDE / 25, 1.25))
        sea.filter_mode(True)
        sea.extend_mode("REPEAT")
        self.sea = sea
        return bodies

    def place(self, things):
        rows = np.zeros((max(1, len(things)), 4, 4), np.float32)
        for i, t in enumerate(things):
            box = model(t["model"])[1]
            a = math.radians(t["turn"])
            rows[i, 0] = (*t["at"], t["scale"])
            rows[i, 1] = (math.cos(a), math.sin(a), NAMES.index(t["model"]), i)
            rows[i, 2] = (*box, t["bump"] * t["scale"])
            rows[i, 3] = (-99 if t["flat"] is None else t["flat"], 0, 0, 0)
        self.things = self._picture(rows, "RGBA32F")
        self.things.filter_mode(False)
        self.count = len(things)

    def _trace_shader(self):
        info = self.gpu.types.GPUShaderCreateInfo()
        info.image(0, "RGBA32F", "FLOAT_2D", "sum", qualifiers={"READ", "WRITE"})
        info.sampler(0, "FLOAT_3D", "noise")
        info.sampler(1, "FLOAT_3D", "bodies")
        info.sampler(2, "FLOAT_2D", "ground")
        info.sampler(3, "FLOAT_2D", "things")
        info.sampler(4, "FLOAT_3D", "sea")
        info.push_constant("VEC4", "ahead")
        info.push_constant("VEC4", "side")
        info.push_constant("VEC4", "down")
        info.push_constant("IVEC4", "window")
        info.push_constant("IVEC2", "size_")
        info.push_constant("INT", "pass_")
        info.push_constant("INT", "count")
        info.push_constant("INT", "card")
        for name, value in (("MODELS", len(NAMES)), ("SEA_SIDE", SEA_SIDE), ("DEEP", DEEP), ("CHART", CHART), ("SKYLIGHT", SKYLIGHT),
                            ("SEA_SCALE", SEA_SCALE), ("KNEE", KNEE), ("TOP", TOP)):
            info.define(name, str(value))
        info.local_group_size(8, 8, 1)
        info.compute_source(self._source("sky_trace.glsl"))
        return self.gpu.shader.create_from_info(info)

    def look(self, ahead, side, down, width, height, passes, card=None, tile=128):
        """The light of a picture, linear, as (height, width, 4): colour and how much of the background is covered."""
        g = self.gpu
        target = g.types.GPUTexture((width, height), format="RGBA32F")
        s = self.shader
        middle = card if card is not None else (0, 0, 0)
        for n in range(passes):
            for y in range(0, height, tile):
                for x in range(0, width, tile):
                    w, h = min(tile, width - x), min(tile, height - y)
                    s.image("sum", target)
                    s.uniform_sampler("noise", self.noise)
                    s.uniform_sampler("bodies", self.bodies)
                    s.uniform_sampler("ground", self.ground)
                    s.uniform_sampler("things", self.things)
                    s.uniform_sampler("sea", self.sea)
                    s.uniform_float("ahead", (*ahead, middle[0]))
                    s.uniform_float("side", (*side, middle[1]))
                    s.uniform_float("down", (*down, middle[2]))
                    s.uniform_int("window", (x, y, w, h))
                    s.uniform_int("size_", (width, height))
                    s.uniform_int("pass_", n)
                    s.uniform_int("count", self.count)
                    s.uniform_int("card", 0 if card is None else 1)
                    g.compute.dispatch(s, (w + 7) // 8, (h + 7) // 8, 1)
                    self._wait()
        return np.asarray(target.read(), np.float32).reshape(height, width, 4) / passes


# ------------------------------------------------------------------------------------------------------------- the look


def develop(light):
    """Linear light to what the screen shows, 0 to 255, with a soft shoulder: the brightest cloud ends near 251."""
    x = np.maximum(light, 0)
    knee, top = KNEE, TOP
    y = np.where(x < knee, x, knee + (top - knee) * (1 - np.exp(-(x - knee) / (top - knee))))
    return np.where(y <= 0.0031308, y * 12.92, 1.055 * np.maximum(y, 1e-9) ** (1 / 2.4) - 0.055) * 255


class Cleaner:
    """Takes the grain out of a traced picture with the denoiser that comes with Blender (Open Image Denoise)."""

    def __init__(self):
        import ctypes
        import bpy
        self.c = ctypes
        folder = os.path.join(os.path.dirname(bpy.app.binary_path), "blender.shared")
        os.add_dll_directory(folder)
        lib = self.lib = ctypes.CDLL(os.path.join(folder, "OpenImageDenoise.dll"))
        for name in ("oidnNewDevice", "oidnNewFilter"):
            getattr(lib, name).restype = ctypes.c_void_p
        self.device = ctypes.c_void_p(lib.oidnNewDevice(1))
        lib.oidnCommitDevice(self.device)

    def __call__(self, light):
        c, lib = self.c, self.lib
        colour = np.ascontiguousarray(light[..., :3], np.float32).copy()
        out = np.zeros_like(colour)
        h, w = colour.shape[:2]
        f = c.c_void_p(lib.oidnNewFilter(self.device, b"RT"))
        size = c.c_size_t
        for name, a in ((b"color", colour), (b"output", out)):
            lib.oidnSetSharedFilterImage(f, name, a.ctypes.data_as(c.c_void_p), 3, size(w), size(h), size(0), size(0), size(0))
        lib.oidnSetFilterBool(f, b"hdr", True)
        lib.oidnCommitFilter(f)
        lib.oidnExecuteFilter(f)
        lib.oidnGetDeviceError.restype = c.c_int
        message = c.c_char_p()
        if lib.oidnGetDeviceError(self.device, c.byref(message)):
            raise RuntimeError(message.value)
        lib.oidnReleaseFilter(f)
        return np.concatenate([out, light[..., 3:]], axis=2)


def write_png(path, picture):
    a = np.clip(np.round(picture), 0, 255).astype(np.uint8)
    h, w, c = a.shape
    raw = np.zeros((h, w * c + 1), np.uint8)
    raw[:, 1:] = a.reshape(h, w * c)

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2 if c == 3 else 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw.tobytes(), 6)) + chunk(b"IEND", b""))


def camera(azimuth, height, width, tall, field=70.0, roll=0.0):
    """ahead, side and down of a camera like that of the game (vertical field of view)."""
    a, e = math.radians(azimuth), math.radians(height)
    ahead = np.array([math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e)])
    right = np.array([math.cos(a), 0, math.sin(a)])
    down = np.cross(ahead, right)
    r = math.radians(roll)
    right, down = right * math.cos(r) + down * math.sin(r), down * math.cos(r) - right * math.sin(r)
    t = math.tan(math.radians(field) / 2)
    return ahead, right * t * width / tall, down * t


def contact(pictures, across):
    """Pictures of one size side by side."""
    h, w, c = pictures[0].shape
    rows = (len(pictures) + across - 1) // across
    out = np.zeros((rows * (h + 6) - 6, across * (w + 6) - 6, c), np.float32)
    for i, p in enumerate(pictures):
        y, x = i // across * (h + 6), i % across * (w + 6)
        out[y:y + h, x:x + w] = p
    return out


VIEWS = { # azimuth, height, roll
    "north": (0, 6, 0), "northwest": (-45, 10, 0), "east": (90, 8, 0), "south": (195, 14, 0), "west": (-90, 6, 0),
    "northeast": (45, 2, 0), "southeast": (140, 0, 0),
    "up": (0, 89.9, 0), "down": (0, -89.9, 0), "down45": (-20, -45, 0), "turned": (20, -14, 180),
}


# ------------------------------------------------------------------------------------------------------------- the files
# GTS1: blocks of 8 x 8 as waves (the cosine transform), rounded more coarsely the finer the wave, luminance whole and colour at half
# the size, then Zstandard. Where a sky is smooth the rounding stays below what an eye sees and the reader (SkyCodec.luau) adds the
# grain that hides the steps. All numbers little-endian:
#   "GTS1", u16 width, u16 height, u8 planes (Y Cb Cr, or Y Cb Cr A), u8 0, u16 bytes of notes, notes (JSON)
#   each plane: u8 halvings of its size, u8 0, u16 0, 64 x u8 steps in quarters (rows of waves, zigzag order),
#               u32 bytes of the means, of the tokens in four parts, of the large values; then those parts
#   means: one byte per block, 128 + the difference to the block before (above, at the start of a row); 255: an i16 among the large
#   tokens: 16 x zeros before + 8 + value (-7 to 7); 0 ends the block; 8 + 16 x 15 is fifteen zeros and no value; another 8: an i16
#   the part of a token depends on where in the zigzag it starts: 1-2, 3-9, 10-27, 28 and on

N = 8
WAVES = np.array([[math.sqrt((1 if u == 0 else 2) / N) * math.cos((2 * x + 1) * u * math.pi / (2 * N)) for x in range(N)] for u in range(N)])
ZIGZAG = sorted(range(64), key=lambda i: (i // 8 + i % 8, i // 8 if (i // 8 + i % 8) % 2 else i % 8)) # row * 8 + column
PART = [0 if k < 3 else 1 if k < 10 else 2 if k < 28 else 3 for k in range(64)]


def steps(mean, first, last):
    """How coarsely each wave is rounded."""
    out = []
    for k, i in enumerate(ZIGZAG):
        v, u = divmod(i, 8)
        out.append(mean if k == 0 else min(63.75, first + (last - first) * (math.hypot(u, v) / 9.9) ** 1.25))
    return [int(round(q * 4)) for q in out]


def encode_plane(a, quarters, dead):
    h, w = a.shape
    blocks = (a - 128).reshape(h // N, N, w // N, N).transpose(0, 2, 1, 3)
    waves = np.einsum("ux,...xy,vy->...uv", WAVES, blocks, WAVES).reshape(-1, 64)[:, ZIGZAG]
    q = waves / (np.array(quarters) / 4)
    whole = np.sign(q) * np.floor(np.abs(q) + dead)
    whole[:, 0] = np.round(q[:, 0])
    whole = whole.astype(int)
    means, parts, large = bytearray(), [bytearray() for _ in range(4)], bytearray()
    across = w // N
    dc = whole[:, 0]
    for i in range(len(whole)):
        before = dc[i - 1] if i % across else dc[i - across] if i else 0
        gap = int(dc[i] - before)
        if -128 <= gap < 127:
            means.append(gap + 128)
        else:
            means.append(255)
            large += struct.pack("<h", gap)
        row = whole[i]
        at = 1
        for k in np.nonzero(row[1:])[0] + 1:
            zeros = k - at
            while zeros >= 15:
                parts[PART[at]].append(15 * 16 + 8)
                at += 15
                zeros -= 15
            v = int(row[k])
            if -7 <= v <= 7:
                parts[PART[at]].append(zeros * 16 + 8 + v)
            else:
                parts[PART[at]].append(zeros * 16 + 8)
                large += struct.pack("<h", v)
            at = k + 1
        if at < 64:
            parts[PART[at]].append(0)
    return means, parts, large


def halved(a):
    h, w = a.shape
    return a.reshape(h // 2, 2, w // 2, 2).mean(axis=(1, 3))


def encode(picture, notes=None, luma=(2.0, 2.6, 9.5), chroma=(2.0, 4.0, 22.0), cover=(3.0, 5.0, 14.0), dead=0.38):
    """A picture of 0 to 255, three or four channels, sides that 16 divides, to the bytes of a file."""
    import zstandard
    r, g, b = (picture[..., i].astype(np.float64) for i in range(3))
    planes = [(0.299 * r + 0.587 * g + 0.114 * b, 0, luma), (128 - 0.168736 * r - 0.331264 * g + 0.5 * b, 1, chroma),
              (128 + 0.5 * r - 0.418688 * g - 0.081312 * b, 1, chroma)]
    if picture.shape[2] == 4:
        planes.append((picture[..., 3].astype(np.float64), 0, cover))
    text = json.dumps(notes, separators=(",", ":")).encode() if notes else b""
    h, w = picture.shape[:2]
    raw = bytearray(b"GTS1" + struct.pack("<HHBBH", w, h, len(planes), 0, len(text)) + text)
    for a, halvings, rough in planes:
        quarters = steps(*rough)
        means, parts, large = encode_plane(halved(a) if halvings else a, quarters, dead)
        raw += struct.pack("<BBH", halvings, 0, 0) + bytes(quarters)
        raw += struct.pack("<6I", len(means), *(len(p) for p in parts), len(large)) + means + b"".join(parts) + large
    return zstandard.ZstdCompressor(level=22).compress(bytes(raw)), len(raw)


def grain(h, w):
    """The unevenness, 0 to 1, that is added before rounding down (the same numbers in SkyCodec)."""
    y, x = np.mgrid[0:h, 0:w]
    v = 0.06711056 * (x % 64) + 0.00583715 * (y % 64)
    v = 52.9829189 * (v - np.floor(v))
    return v - np.floor(v)


def doubled(a):
    """Twice the size, each point three quarters of its own and one of the next one."""
    p = np.pad(a, 1, mode="edge")
    rows = np.empty((a.shape[0] * 2, p.shape[1]))
    rows[0::2], rows[1::2] = 0.75 * p[1:-1] + 0.25 * p[:-2], 0.75 * p[1:-1] + 0.25 * p[2:]
    out = np.empty((a.shape[0] * 2, a.shape[1] * 2))
    out[:, 0::2], out[:, 1::2] = 0.75 * rows[:, 1:-1] + 0.25 * rows[:, :-2], 0.75 * rows[:, 1:-1] + 0.25 * rows[:, 2:]
    return out


def decode(data):
    """What SkyCodec.luau does, in the same steps: the previews are made from this and not from the traced light."""
    import zstandard
    raw = zstandard.ZstdDecompressor().decompress(data)
    assert raw[:4] == b"GTS1"
    w, h, count, _, words = struct.unpack_from("<HHBBH", raw, 4)
    at = 12 + words
    notes = json.loads(raw[12:at]) if words else None
    planes = []
    for _ in range(count):
        halvings = raw[at]
        q = np.frombuffer(raw, np.uint8, 64, at + 4) / 4
        sizes = struct.unpack_from("<6I", raw, at + 68)
        at += 92
        cursors = []
        for size in sizes:
            cursors.append(at)
            at += size
        pw, ph = w >> halvings, h >> halvings
        across = pw // N
        total = across * (ph // N)
        waves = np.zeros((total, 64))
        dc = [0] * total
        c = cursors
        for i in range(total):
            gap = raw[c[0]] - 128
            c[0] += 1
            if gap == 127:
                gap = struct.unpack_from("<h", raw, c[5])[0]
                c[5] += 2
            dc[i] = (dc[i - 1] if i % across else dc[i - across] if i else 0) + gap
            waves[i, 0] = dc[i] * q[0]
            k = 1
            while k < 64:
                part = PART[k] + 1
                token = raw[c[part]]
                c[part] += 1
                if token == 0:
                    break
                k += token >> 4
                v = (token & 15) - 8
                if v == 0:
                    if token >> 4 == 15:
                        continue
                    v = struct.unpack_from("<h", raw, c[5])[0]
                    c[5] += 2
                waves[i, ZIGZAG[k]] = v * q[k]
                k += 1
        blocks = np.einsum("ux,...uv,vy->...xy", WAVES, waves.reshape(-1, 8, 8), WAVES) + 128
        a = blocks.reshape(ph // N, across, N, N).transpose(0, 2, 1, 3).reshape(ph, pw)
        planes.append(doubled(a) if halvings else a)
    y, cb, cr = planes[0], planes[1] - 128, planes[2] - 128
    rgb = np.stack([y + 1.402 * cr, y - 0.344136 * cb - 0.714136 * cr, y + 1.772 * cb], axis=2)
    rgb = np.clip(np.floor(rgb + grain(h, w)[..., None]), 0, 255)
    if count == 4:
        rgb = np.dstack([rgb, np.clip(np.floor((planes[3] - 6) * 255 / 243 + 0.5), 0, 255)])
    return rgb, notes


# ------------------------------------------------------------------------------------------------------------- the faces

SIZES = {"Front": 1024, "Left": 1024, "Back": 1024, "Right": 1024, "Down": 1024, "Up": 512} # the ice above is soft
MARGIN = 32 # traced around a face and cut off, so that the denoiser sees the same at both sides of an edge
FIRST = 128 # the side of the faces of the first small sky


def face(tracer, clean, name, size, passes):
    middle, right, down = (np.array(v, float) for v in FACES[name])
    wide = (size + 2 * MARGIN) / size
    light = clean(tracer.look(middle, right * wide, down * wide, size + 2 * MARGIN, size + 2 * MARGIN, passes))
    return develop(light[MARGIN:-MARGIN, MARGIN:-MARGIN, :3])


def shrink(a, size):
    k = a.shape[0] // size
    return a.reshape(size, k, size, k, -1).mean(axis=(1, 3))


def store(name, picture, notes=None, **rough):
    data, raw = encode(picture, notes, **rough)
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, name + ".bin"), "wb") as f:
        f.write(data)
    print(f"{name}: {picture.shape[1]} x {picture.shape[0]}, {len(data) / 1024:.0f} kB ({raw / 1024:.0f} kB before Zstandard)")


# --------------------------------------------------------------------------------------------------------- the cloud cards
# Clouds one by one with a soft edge, for the cards of CloudSea.luau. Cell: x, y, width, height in the atlas. sun: where it stands
# seen from the camera, degrees to the right (all to the left: a card that needs it on the other side shows its back). foot: how
# much of the lower edge melts away. The names are those of CloudSea.

ATLAS = 1024
CARDS = {
    "greatA": dict(cell=(0, 0, 512, 288), model="tower", turn=0, sun=-128, tilt=-5, bump=0.12, foot=0.1),
    "greatB": dict(cell=(512, 0, 512, 288), model="tower2", turn=150, sun=-128, tilt=-5, bump=0.12, foot=0.1),
    "greatDusk": dict(cell=(0, 288, 512, 288), model="tower2", turn=25, sun=-38, tilt=-5, bump=0.12, foot=0.1),
    "bank": dict(cell=(512, 288, 512, 144), model="bank2", turn=10, sun=-128, tilt=-20, bump=0.13, foot=0.3),
    "bankDusk": dict(cell=(512, 432, 512, 144), model="bank2", turn=190, sun=-38, tilt=-20, bump=0.13, foot=0.3),
    "field": dict(cell=(0, 576, 448, 448), model="deck", turn=0, sun=None, tilt=-89.9, bump=0.11, foot=0),
    "puff": dict(cell=(448, 576, 576, 224), model="puff", turn=0, sun=-128, tilt=-8, bump=0.15, foot=0.16),
    "puffDusk": dict(cell=(448, 800, 576, 224), model="puff2", turn=170, sun=-38, tilt=-8, bump=0.15, foot=0.16),
}
OUTLINE = 12 # columns of the outline that a card is cut to


def spread(colour, seen):
    """Colour for the points where there is no cloud, from the nearest ones that have it: no dark or blue fringe on a card."""
    levels = [(colour * seen[..., None], seen)]
    while min(levels[-1][1].shape) > 1:
        c, s = levels[-1]
        h, w = s.shape[0] // 2 * 2, s.shape[1] // 2 * 2
        levels.append((c[:h, :w].reshape(h // 2, 2, w // 2, 2, 3).mean(axis=(1, 3)), s[:h, :w].reshape(h // 2, 2, w // 2, 2).mean(axis=(1, 3))))
    under = levels[-1][0] / max(float(levels[-1][1].max()), 1e-6)
    for c, s in reversed(levels[:-1]):
        up = under.repeat(2, axis=0).repeat(2, axis=1)
        up = np.pad(up, ((0, max(0, s.shape[0] - up.shape[0])), (0, max(0, s.shape[1] - up.shape[1])), (0, 0)), mode="edge")[:s.shape[0], :s.shape[1]]
        known = np.clip(s * 4, 0, 1)[..., None]
        under = c / np.maximum(s, 1e-6)[..., None] * known + up * (1 - known)
    return under


def card(tracer, clean, spec, passes):
    """One cloud alone, fitted into its cell: colour as shown, how much of the background it covers (0 to 1)."""
    x, y, w, h = spec["cell"]
    size = 10.0
    sunny = math.degrees(math.atan2(SUN[0], -SUN[2]))
    azimuth = 0.0 if spec["sun"] is None else sunny - spec["sun"]
    ahead, right, down = (v / np.linalg.norm(v) for v in camera(azimuth, spec["tilt"], 1, 1))
    tracer.place([dict(model=spec["model"], at=(0, 0, 0), scale=size, turn=spec["turn"] - azimuth, bump=spec["bump"], flat=0.05)])
    middle = np.array([0, model(spec["model"])[1][1] * size / 2, 0])
    wide = 16.0
    seen = tracer.look(ahead, right * wide, down * wide, 256, 256, 6, card=middle)[..., 3] > 0.03
    across, along = np.nonzero(seen.any(axis=0))[0], np.nonzero(seen.any(axis=1))[0]
    left, far, top, low = ((v / 128 - 1) * wide for v in (across[0] - 1, across[-1] + 2, along[0] - 1, along[-1] + 2))
    middle = middle + right * (left + far) / 2 + down * (top + low) / 2
    half = max((far - left) / 2, (low - top) / 2 * w / h) * 1.03
    light = tracer.look(ahead, right * half, down * half * h / w, w, h, passes, card=middle)
    cover = np.clip(clean(np.repeat(light[..., 3:], 4, axis=2))[..., 0], 0, 1)
    colour = clean(light)[..., :3] / np.maximum(cover, 0.05)[..., None]
    colour = spread(colour, np.where(cover > 0.3, cover, 0))
    if spec["foot"]:
        rng = np.random.default_rng(x + y)
        rows = np.nonzero((cover > 0.05).any(axis=1))[0]
        up = (rows[-1] - np.arange(h)[:, None]) / (rows[-1] - rows[0]) + 0.1 * noise2(w, 9, rng)[:h] + 0.05 * noise2(w, 31, rng)[:h]
        cover = cover * step(0, spec["foot"], up)
    edge = np.minimum(np.minimum(np.arange(w), np.arange(w)[::-1])[None, :], np.minimum(np.arange(h), np.arange(h)[::-1])[:, None])
    return develop(colour), cover * step(0.5, 5, edge) # nothing reaches the next cell


def outline(cover):
    """The upper and the lower edge of a cloud at OUTLINE + 1 places from left to right, in parts of its height."""
    h, w = cover.shape
    some = cover > 0.02
    tops, lows = [], []
    for j in range(OUTLINE):
        part = some[:, j * w // OUTLINE:(j + 1) * w // OUTLINE].any(axis=1).nonzero()[0]
        tops.append((part[0] - 1) / h if len(part) else 0.5)
        lows.append((part[-1] + 2) / h if len(part) else 0.5)
    at = lambda values, pick: [round(float(np.clip(pick(values[max(0, j - 1):j + 1]), 0, 1)), 3) for j in range(OUTLINE + 1)]
    return at(tops, min), at(lows, max)


def cards(tracer, clean, passes):
    sheet = np.zeros((ATLAS, ATLAS, 4))
    sheet[..., :3] = (225, 235, 250)
    notes = {}
    for name, spec in CARDS.items():
        x, y, w, h = spec["cell"]
        colour, cover = card(tracer, clean, spec, passes)
        sheet[y:y + h, x:x + w, :3], sheet[y:y + h, x:x + w, 3] = colour, cover * 255
        top, low = outline(cover)
        notes[name] = {"cell": [x, y, w, h], "top": top, "low": low}
        print(name, "traced", flush=True)
    return sheet, {"side": ATLAS, "cards": notes}


def check_cards():
    """The atlas over blue, as it was stored, with the outlines the cards are cut to."""
    sheet, notes = load("clouds")
    cover = sheet[..., 3:] / 255
    y = np.linspace(0, 1, ATLAS)[:, None, None]
    out = sheet[..., :3] * cover + (np.array([46, 107, 199.0]) * (1 - y) + np.array([110, 175, 235.0]) * y) * (1 - cover)
    for c in notes["cards"].values():
        x0, y0, w, h = c["cell"]
        for edge in (c["top"], c["low"]):
            for i in range(w):
                j = min(int(i / w * OUTLINE), OUTLINE - 1)
                f = i / w * OUTLINE - j
                out[min(int(y0 + h * (edge[j] * (1 - f) + edge[j + 1] * f)), ATLAS - 1), x0 + i] = (255, 200, 80)
    write_png(os.path.join(PREVIEW, "sky-clouds.png"), out)


def load(name):
    with open(os.path.join(OUT, name + ".bin"), "rb") as f:
        return decode(f.read())


def perspective(faces, ahead, side, down, width, height):
    """What a camera sees of six decoded faces, sampled like the engine does."""
    v, u = np.mgrid[0:height, 0:width]
    u, v = (u + 0.5) / width * 2 - 1, (v + 0.5) / height * 2 - 1
    d = ahead + side * u[..., None] + down * v[..., None]
    out = np.zeros((height, width, 3))
    best = np.zeros((height, width))
    for name, (middle, right, low) in FACES.items():
        a = faces[name]
        size = a.shape[0]
        front = d @ np.array(middle, float)
        mine = front > best
        best = np.where(mine, front, best)
        f = np.where(front > 1e-6, front, 1)
        x = np.clip(((d @ np.array(right, float)) / f + 1) / 2 * size - 0.5, 0, size - 1.001)
        y = np.clip(((d @ np.array(low, float)) / f + 1) / 2 * size - 0.5, 0, size - 1.001)
        i, j = x.astype(int), y.astype(int)
        fx, fy = (x - i)[..., None], (y - j)[..., None]
        c = (a[j, i] * (1 - fx) + a[j, i + 1] * fx) * (1 - fy) + (a[j + 1, i] * (1 - fx) + a[j + 1, i + 1] * fx) * fy
        out[mine] = c[mine]
    return out


def check(names=None):
    faces = {name: load(name.lower())[0] for name in FACES}
    sheet = []
    for name in names or VIEWS:
        a, e, roll = VIEWS[name]
        sheet.append(perspective(faces, *camera(a, e, 960, 540, roll=roll), 960, 540))
        write_png(os.path.join(PREVIEW, f"sky-{name}.png"), sheet[-1])
    write_png(os.path.join(PREVIEW, "sky-all.png"), contact([shrink2(p) for p in sheet], 3))


def shrink2(a):
    return a.reshape(a.shape[0] // 2, 2, a.shape[1] // 2, 2, -1).mean(axis=(1, 3))


def traced(name):
    """Where a face waits between `faces` and `store`."""
    return os.path.join(tempfile.gettempdir(), f"gt-sky-face-{name}.npy")


def main():
    words = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    what = words[0] if words else "build"
    began = time.time()
    if what == "look":
        tracer = Tracer()
        print("ready", round(time.time() - began, 1))
        passes = int(os.environ.get("PASSES", "4"))
        w, h = (960, 540) if not os.environ.get("SMALL") else (640, 360)
        sheet = []
        clean = Cleaner()
        for name in words[1:] or VIEWS:
            a, e, roll = VIEWS[name]
            t0 = time.time()
            light = tracer.look(*camera(a, e, w, h, 70.0, roll), w, h, passes)
            sheet.append(develop(clean(light)[..., :3]))
            write_png(os.path.join(PREVIEW, f"sky-look-{name}.png"), sheet[-1])
            print(name, round(time.time() - t0, 1), "s")
        write_png(os.path.join(PREVIEW, "sky-look.png"), contact(sheet, 2))
    elif what == "check":
        check()
        check_cards()
    elif what in ("build", "faces", "cards", "store"):
        passes = int(os.environ.get("PASSES", "96"))
        if what in ("build", "faces"):
            tracer, clean = Tracer(), Cleaner()
            for name in words[1:] or FACES:
                np.save(traced(name), face(tracer, clean, name, SIZES[name], passes).astype(np.float32))
                print(name, "traced", round(time.time() - began), "s", flush=True)
        if what in ("build", "store"):
            pictures = {name: np.load(traced(name)) for name in FACES}
            for name, picture in pictures.items():
                store(name.lower(), picture)
            store("first", np.vstack([shrink(pictures[name], FIRST) for name in FACES]), luma=(2.0, 4.0, 14.0))
            check()
        if what in ("build", "cards"):
            sheet, notes = cards(Tracer([]), Cleaner(), passes)
            store("clouds", sheet, notes, luma=(2.0, 3.0, 11.0))
            check_cards()
    else:
        sys.exit(f"sky.py does not know '{what}'")


if __name__ == "__main__":
    main()
