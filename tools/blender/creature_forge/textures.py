"""CREATURE FORGE: the tileable reliefs of the creatures, made from noise (no photographs, no outside files).

Every texture is four square planes: the slope of the surface (nx, ny), its roughness, and its `tone`, from -1 (the dark
of a crack) to 1 (a light stain). The colour itself comes from the vertex paint below it; the engine lays the tone over
it (SurfaceAppearance with AlphaMode.Overlay). Everything wraps around at the border.
"""
import math
import os

import numpy as np

SIZE = 512


def grid(n=SIZE):
    a = np.arange(n) / n
    return np.meshgrid(a, a)  # x, y


def spectral(seed, beta=2.0, low=1, high=None, stretch=(1, 1), n=SIZE):
    """Periodic noise whose strength falls as 1/f^beta/2, mean 0, deviation 1."""
    r = np.random.default_rng(seed)
    f = np.fft.fftfreq(n) * n
    fx, fy = np.meshgrid(f * stretch[0], f * stretch[1])
    k = np.sqrt(fx ** 2 + fy ** 2)
    k[0, 0] = 1
    amp = k ** (-beta / 2)
    amp[k < low] *= np.exp(-((low - k[k < low]) ** 2))
    if high:
        amp *= np.exp(-(k / high) ** 2)
    amp[0, 0] = 0
    s = np.fft.ifft2(np.fft.fft2(r.normal(size=(n, n))) * amp).real
    return (s - s.mean()) / (s.std() + 1e-9)


def sample(img, x, y):
    """Bilinear, wrapping, x and y in 0..1."""
    n = img.shape[0]
    x, y = (x % 1) * n, (y % 1) * n
    i, j = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - i, y - j
    i0, i1, j0, j1 = i % n, (i + 1) % n, j % n, (j + 1) % n
    return (img[j0, i0] * (1 - fx) + img[j0, i1] * fx) * (1 - fy) + (img[j1, i0] * (1 - fx) + img[j1, i1] * fx) * fy


def worley(seed, cells, stretch=(1, 1), warp=0.0, n=SIZE, jitter=0.9):
    """Distances to the nearest and the second nearest point, distance to the border between them, and a number per cell."""
    r = np.random.default_rng(seed)
    cx, cy = max(1, int(cells * stretch[0])), max(1, int(cells * stretch[1]))
    px = (np.arange(cx)[None, :] + 0.5 + (r.random((cy, cx)) - 0.5) * jitter) / cx
    py = (np.arange(cy)[:, None] + 0.5 + (r.random((cy, cx)) - 0.5) * jitter) / cy
    val = r.random((cy, cx))
    x, y = grid(n)
    if warp:
        x = x + spectral(seed + 1, 2.6, high=24, n=n) * warp
        y = y + spectral(seed + 2, 2.6, high=24, n=n) * warp
    gx, gy = np.floor((x % 1) * cx).astype(int), np.floor((y % 1) * cy).astype(int)
    best = np.full((n, n), 9.0)
    second = np.full((n, n), 9.0)
    bx, by, bid = np.zeros((n, n)), np.zeros((n, n)), np.zeros((n, n))
    sx, sy = np.zeros((n, n)), np.zeros((n, n))
    ax, ay = cells * 1.0, cells * 1.0
    for dj in range(-2, 3):
        for di in range(-2, 3):
            i, j = (gx + di) % cx, (gy + dj) % cy
            dx = px[j, i] - (x % 1)
            dy = py[j, i] - (y % 1)
            dx -= np.round(dx)
            dy -= np.round(dy)
            ex, ey = dx * ax * (cx / cells), dy * ay * (cy / cells)
            d = np.sqrt(ex ** 2 + ey ** 2)
            closer = d < best
            mid = ~closer & (d < second)
            second = np.where(closer, best, np.where(mid, d, second))
            sx, sy = np.where(closer, bx, np.where(mid, ex, sx)), np.where(closer, by, np.where(mid, ey, sy))
            bx, by, bid = np.where(closer, ex, bx), np.where(closer, ey, by), np.where(closer, val[j, i], bid)
            best = np.where(closer, d, best)
    mx, my = (bx + sx) / 2, (by + sy) / 2
    ux, uy = sx - bx, sy - by
    length = np.sqrt(ux ** 2 + uy ** 2) + 1e-9
    border = np.abs(mx * ux + my * uy) / length
    return best, second, border, bid


def lines(d, width):
    """1 on the line, 0 away from it."""
    return np.exp(-(d / width) ** 2)


def slope(h, strength):
    """Height to the x and y of an OpenGL normal (green up)."""
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * h.shape[0] / 512
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * h.shape[0] / 512
    nx, ny = -dx * strength, dy * strength
    z = 1 / np.sqrt(nx ** 2 + ny ** 2 + 1)
    return nx * z, ny * z


def c01(x):
    return np.clip(x, 0, 1)


def ivory():
    """Old cut stone: fine grain, chips, a few thin cracks, pale veins."""
    grain = spectral(11, 1.0, high=150)
    soft = spectral(12, 2.6, high=20)
    _, _, b, cell = worley(13, 3, warp=0.022)
    _, _, b2, _ = worley(14, 7, warp=0.014)
    gate = c01(spectral(15, 2.4, high=6) * 0.8 + 0.15)
    gate2 = c01(spectral(16, 2.4, high=8) * 0.9 - 0.2)
    crack = np.maximum(lines(b, 0.011) * gate, lines(b2, 0.012) * gate2 * 0.7)
    lip = np.maximum(lines(b, 0.05) * gate, lines(b2, 0.05) * gate2 * 0.6)
    pits = c01(spectral(17, 1.2, low=18, high=60) - 1.9)
    chisel = spectral(18, 1.6, low=3, high=26, stretch=(1, 0.35))
    h = grain * 0.10 + soft * 0.35 + chisel * 0.22 - crack * 4.2 - lip * 0.7 - pits * 2.0
    tone = -crack * 0.8 - pits * 0.35 + soft * 0.03 + c01(spectral(19, 2.2, high=14) - 0.7) * 0.18 - c01(-soft - 1.0) * 0.07
    return slope(h, 0.55), c01(0.62 + grain * 0.03 + soft * 0.04 + crack * 0.3), np.clip(tone, -1, 1)


def brass():
    """Satin champagne metal: brushed along u, a few scratches, patina in dents."""
    brush = spectral(21, 0.7, high=200, stretch=(0.04, 1))
    soft = spectral(22, 2.8, high=10)
    dent = c01(spectral(23, 1.8, low=5, high=22) - 1.3)
    scratch = np.zeros((SIZE, SIZE))
    r = np.random.default_rng(24)
    x, y = grid()
    for _ in range(26):
        a, px, py, l = r.uniform(-0.5, 0.5), r.random(), r.random(), r.uniform(0.05, 0.22)
        dx, dy = (x - px + 0.5) % 1 - 0.5, (y - py + 0.5) % 1 - 0.5
        u, v = dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a)
        scratch = np.maximum(scratch, np.exp(-(v / 0.0016) ** 2) * (np.abs(u) < l / 2) * r.uniform(0.3, 1))
    h = brush * 0.06 + soft * 0.5 - dent * 0.8 - scratch * 0.7
    tone = np.clip(-dent * 0.16 + scratch * 0.28 + brush * 0.04 + soft * 0.06 - c01(-soft - 1.1) * 0.25, -1, 1)
    return slope(h, 0.42), c01(0.33 + brush * 0.035 + soft * 0.05 + dent * 0.3), tone


def deepstone():
    """Dark broken rock between the plates and in the core."""
    d1, d2, b, cell = worley(31, 6, warp=0.01)
    _, _, b2, c2 = worley(32, 15, warp=0.006)
    grain = spectral(33, 1.1, high=150)
    x, y = grid()
    tiltx, tilty = np.sin(cell * 77.0), np.cos(cell * 131.0)
    facet = (tiltx * np.sin(2 * np.pi * x) + tilty * np.cos(2 * np.pi * y)) * 1.5 + cell * 3 + c2 * 1.2
    h = facet * 0.8 + grain * 0.18 - lines(b, 0.03) * 2.5 - lines(b2, 0.03) * 0.8
    tone = np.clip(-lines(b, 0.025) * 0.7 - lines(b2, 0.02) * 0.25 + (cell - 0.5) * 0.25 + grain * 0.03, -1, 1)
    return slope(h, 0.6), c01(0.58 + cell * 0.18 - 0.09 + grain * 0.03), tone


def bark():
    """Long ridges along v with cross breaks."""
    wob = spectral(41, 2.6, high=10, stretch=(1, 0.5))
    x, y = grid()
    base = spectral(42, 1.5, low=5, high=46, stretch=(0.55, 4.2))
    n = 9
    u = x * n + wob * 0.20 + base * 0.10
    ridge = np.abs(((u % 1) * 2) - 1)  # 0 in the middle of a ridge, 1 in the furrow
    fib = spectral(43, 1.0, low=8, high=180, stretch=(0.45, 7))
    _, _, b, cell = worley(44, 7, stretch=(1, 0.45), warp=0.03)
    deep = c01(spectral(45, 2.2, low=0, high=9) * 0.55 + 0.62)  # a furrow opens and closes along the trunk
    soft = spectral(46, 2.4, low=0, high=7)
    brk = lines(b, 0.045) * c01(1.2 - deep)
    h = (1 - ridge ** 2.4) * 3.0 * (0.45 + 0.55 * deep) + fib * 0.34 - brk * 0.9 + base * 0.5
    furrow = c01((ridge - 0.66) / 0.34) * deep
    tone = np.clip(-furrow * 0.46 - brk * 0.16 + fib * 0.10 + (1 - ridge) * 0.10 + soft * 0.10, -1, 1)
    return slope(h, 0.7), c01(0.84 + fib * 0.03 + furrow * 0.08), tone


def moss():
    """Soft cushions with fibres."""
    d1, _, b, cell = worley(51, 13, warp=0.016)
    fib = spectral(52, 0.6, low=20, high=200)
    soft = spectral(53, 2.4, high=12)
    h = (1 - d1 ** 1.4) * 3 + fib * 0.35 + soft * 0.6
    tone = np.clip(-c01(d1 - 0.42) * 0.8 + fib * 0.09 + (cell - 0.5) * 0.28 + soft * 0.06, -1, 1)
    return slope(h, 0.6), c01(0.9 + fib * 0.02), tone


def reef():
    """Limestone of a reef: pores in clusters, growth bands."""
    d1, _, b, cell = worley(61, 20, warp=0.008)
    d2, _, _, _ = worley(62, 42)
    gate = c01(spectral(63, 2.4, high=8) * 0.7 + 0.35)
    pore = c01(1 - d1 / 0.30) * gate
    small = c01(1 - d2 / 0.28) * (1 - gate)
    x, y = grid()
    band = np.sin(2 * np.pi * (y * 7 + spectral(64, 2.8, high=8) * 0.16))
    grain = spectral(65, 1.0, high=160)
    h = -pore * 3.6 - small * 1.4 + band * 0.45 + grain * 0.13 + lines(d1 - 0.33, 0.07) * gate * 0.9
    tone = np.clip(-pore * 0.75 - small * 0.3 + band * 0.07 + grain * 0.03 + c01(spectral(66, 2.2, high=14) - 0.8) * 0.2, -1, 1)
    return slope(h, 0.6), c01(0.66 + pore * 0.2 + grain * 0.03), tone


def hide():
    """Wet skin of a sea creature: soft oval scales, mottled."""
    d1, _, b, cell = worley(71, 15, stretch=(1, 0.62), warp=0.010)
    soft = spectral(72, 2.4, high=14)
    grain = spectral(73, 1.0, high=120)
    h = (1 - lines(b, 0.14)) * 1.5 + (1 - d1) * 1.0 + soft * 0.35 + grain * 0.05
    tone = np.clip(-lines(b, 0.10) * 0.42 + (cell - 0.5) * 0.22 + c01(soft - 0.8) * 0.3 - c01(-soft - 0.8) * 0.2, -1, 1)
    return slope(h, 0.5), c01(0.36 + lines(b, 0.12) * 0.25 + soft * 0.04), tone


def sandstone():
    """Layers along u, wind-eaten pockets, grains."""
    x, y = grid()
    w = spectral(81, 2.6, high=8, stretch=(1, 0.6)) * 0.022
    lay = spectral(82, 1.1, low=3, high=40, stretch=(40, 1))
    lay = sample(lay, x * 0 + 0.3, y + w)
    hard = sample(spectral(83, 1.4, low=2, high=16, stretch=(40, 1)), x * 0 + 0.7, y + w)
    d1, _, _, _ = worley(84, 12, stretch=(0.7, 1), warp=0.02)
    pocket = c01(1 - d1 / 0.34) * c01(spectral(85, 2.4, high=8) - 0.25)
    grain = spectral(86, 0.5, high=220)
    h = lay * 0.55 + np.sign(hard) * 0.0 + hard * 0.9 + grain * 0.14 - pocket * 2.8
    tone = np.clip(lay * 0.055 + hard * 0.06 - pocket * 0.5 + grain * 0.045, -1, 1)
    return slope(h, 0.6), c01(0.88 + grain * 0.03), tone


def chitin():
    """A beetle's or a lizard's armour: smooth, fine growth lines, tiny pits, scuffs."""
    x, y = grid()
    w = spectral(91, 2.8, high=8)
    line = np.sin(2 * np.pi * (y * 16 + w * 0.5))
    pit = c01(spectral(92, 1.0, low=40, high=110) - 1.9)
    scuff = c01(spectral(93, 1.4, low=4, high=70, stretch=(0.5, 2)) - 1.4)
    h = line * 0.22 + w * 0.5 - pit * 1.5 - scuff * 0.3
    tone = np.clip(line * 0.05 - pit * 0.4 + scuff * 0.3 + w * 0.05, -1, 1)
    return slope(h, 0.5), c01(0.42 + scuff * 0.2 + w * 0.04), tone


def basalt():
    """Column breaks and gas bubbles."""
    _, _, b, cell = worley(101, 5, warp=0.006, jitter=0.6)
    d, _, _, _ = worley(102, 34)
    gate = c01(spectral(103, 2.0, high=10) * 0.8 + 0.2)
    bub = c01(1 - d / 0.24) * gate
    grain = spectral(104, 1.0, high=170)
    soft = spectral(105, 2.5, high=12)
    crack = lines(b, 0.022)
    h = -crack * 3.0 - lines(b, 0.07) * 0.8 - bub * 2.0 + grain * 0.16 + soft * 0.45 + cell * 0.8
    tone = np.clip(-crack * 0.7 - bub * 0.4 + (cell - 0.5) * 0.18 + grain * 0.03 + c01(soft - 0.9) * 0.2, -1, 1)
    return slope(h, 0.6), c01(0.55 + bub * 0.25 + grain * 0.03 + (cell - 0.5) * 0.12), tone


def membrane():
    """A taut sail: ribs along v, fine branching veins."""
    x, y = grid()
    w = spectral(111, 2.6, high=9, stretch=(1, 0.5))
    rib = np.abs(np.sin(np.pi * (x * 7 + w * 0.10)))
    _, _, b, _ = worley(112, 8, stretch=(1.4, 0.7), warp=0.03)
    _, _, b2, _ = worley(113, 20, stretch=(1.3, 0.8), warp=0.015)
    vein = lines(b, 0.030)
    fine = lines(b2, 0.035) * 0.4
    grain = spectral(114, 1.0, high=120, stretch=(1, 0.3))
    h = lines(rib, 0.16) * 1.6 + vein * 1.0 + fine * 0.5 + grain * 0.07 + w * 0.3
    tone = np.clip(lines(rib, 0.12) * 0.30 + vein * 0.34 + fine * 0.2 + w * 0.05 - 0.05, -1, 1)
    return slope(h, 0.5), c01(0.44 - vein * 0.1 + grain * 0.03), tone


def ice():
    """Dense glacier: flat breaks, white fractures inside, trapped air."""
    _, _, b, cell = worley(121, 4, warp=0.006, jitter=1.0)
    _, _, b2, c2 = worley(122, 9, warp=0.004)
    gate = c01(spectral(123, 2.2, high=7) * 0.9 + 0.2)
    soft = spectral(124, 2.6, high=10)
    frost = c01(spectral(125, 1.3, low=6, high=120) - 1.0)
    bub = c01(spectral(126, 0.8, low=50, high=130) - 2.4)
    x, y = grid()
    tilt = np.sin(cell * 91) * np.sin(2 * np.pi * x) + np.cos(cell * 57) * np.cos(2 * np.pi * y)
    frac = lines(b, 0.018) * gate + lines(b2, 0.014) * (1 - gate) * 0.7
    h = tilt * 1.2 + soft * 0.35 - frac * 1.3 + frost * 0.12
    tone = np.clip(frac * 0.62 + frost * 0.22 + bub * 0.4 + (cell - 0.5) * 0.22 + (c2 - 0.5) * 0.08, -1, 1)
    return slope(h, 0.55), c01(0.22 + frost * 0.35 + frac * 0.35 + (cell - 0.5) * 0.08), tone


def snow():
    """Wind-packed snow with a few sparkles."""
    dune = spectral(131, 2.4, low=2, high=18, stretch=(0.6, 1.5))
    grain = spectral(132, 0.4, high=230)
    spark = (spectral(133, 0.2, high=240) > 3.1) * 1.0
    h = dune * 0.9 + grain * 0.10
    tone = np.clip(grain * 0.03 + dune * 0.04 + spark * 0.5, -1, 1)
    return slope(h, 0.45), c01(0.82 - spark * 0.6 + grain * 0.02), tone


def crystal():
    """The inside of a core: slow swirls and bright threads. Used with an emissive mask."""
    w = spectral(141, 2.6, high=12)
    _, _, b, cell = worley(142, 5, warp=0.05)
    _, _, b2, _ = worley(143, 11, warp=0.03)
    thread = np.maximum(lines(b, 0.035), lines(b2, 0.03) * 0.55)
    h = w * 0.5 + cell * 0.8
    tone = np.clip(thread * 0.8 + w * 0.10 - 0.15, -1, 1)
    return slope(h, 0.5), c01(0.16 + thread * 0.1), tone


# name: (maker, dark colour, light colour, metalness, how much the dark of the tone is not metal)
TABLE = {
    "ivory": (ivory, "#4A4238", "#FFF9EA", 0.0, 0.0),
    "brass": (brass, "#3B3527", "#FFE9B8", 1.0, 1.2),
    "deepstone": (deepstone, "#10141B", "#8996A6", 0.0, 0.0),
    "bark": (bark, "#241C15", "#B8A382", 0.0, 0.0),
    "moss": (moss, "#16241A", "#B9D07F", 0.0, 0.0),
    "reef": (reef, "#3A3A44", "#FFF4E2", 0.0, 0.0),
    "hide": (hide, "#0B2436", "#C9F2E4", 0.0, 0.0),
    "sandstone": (sandstone, "#6B3F26", "#FFF0CF", 0.0, 0.0),
    "chitin": (chitin, "#1F1512", "#FFE3B0", 0.25, 0.0),
    "basalt": (basalt, "#0D0F15", "#9AA7BD", 0.0, 0.0),
    "membrane": (membrane, "#0F1E33", "#D9F6FF", 0.0, 0.0),
    "ice": (ice, "#173A58", "#FFFFFF", 0.0, 0.0),
    "snow": (snow, "#7E9BB8", "#FFFFFF", 0.0, 0.0),
    "crystal": (crystal, "#0A2C33", "#FFFFFF", 0.0, 0.0),
    "sunglass": (crystal, "#7A2F08", "#FFD78A", 0.0, 0.0),
    "smokestone": (deepstone, "#1A110E", "#A68B78", 0.0, 0.0),
    "redstone": (sandstone, "#45190C", "#D98D62", 0.0, 0.0),
    "stormglass": (crystal, "#3B2F6E", "#FFFFFF", 0.0, 0.0),
}


def make(name):
    (nx, ny), rough, tone = TABLE[name][0]()
    return nx, ny, rough, tone


def planes(name):
    """The bytes that the game unpacks: nx, ny, rough, tone, one plane after the other."""
    nx, ny, rough, tone = make(name)
    q = lambda a, step: (np.round(a / step) * step).clip(0, 255).astype(np.uint8)
    return np.stack([q(127 + nx * 127, 2), q(127 + ny * 127, 2), q(rough * 255, 6), q(128 + tone * 127, 4)])


def images(name, folder):
    """Ordinary pictures of the same texture, for Blender and for an importer: colour (RGBA), normal, rough, metal."""
    from . import pictures
    os.makedirs(folder, exist_ok=True)
    _, dark, light, metal, loss = TABLE[name]
    p = planes(name).astype(float)
    nx, ny = (p[0] - 127) / 127, (p[1] - 127) / 127
    nz = np.sqrt(np.clip(1 - nx ** 2 - ny ** 2, 0, 1))
    tone = (p[3] - 128) / 127
    hexa = lambda t: np.array([int(t[i:i + 2], 16) for i in (1, 3, 5)], dtype=float)
    col = np.where((tone < 0)[..., None], hexa(dark), hexa(light))
    rgba = np.concatenate([col, np.abs(tone)[..., None] * 255], axis=2)
    pictures.save(os.path.join(folder, f"{name}_color.png"), rgba)
    pictures.save(os.path.join(folder, f"{name}_normal.png"), np.stack([p[0], p[1], 127 + nz * 127], axis=2))
    pictures.save(os.path.join(folder, f"{name}_rough.png"), p[2][..., None])
    pictures.save(os.path.join(folder, f"{name}_metal.png"), (255 * metal * np.clip(1 + np.minimum(tone, 0) * loss, 0, 1))[..., None])


def pack(folder, only=()):
    """The planes of every texture for the game (delta along each row, zstd) and the ordinary pictures beside them."""
    import json
    import zstandard
    os.makedirs(folder, exist_ok=True)
    index = os.path.join(folder, "index.json")
    looks = {}
    if only and os.path.exists(index):  # the others keep what they have
        with open(index) as f:
            looks = json.load(f)["looks"]
    for name, (_, dark, light, metal, loss) in TABLE.items():
        if only and name not in only:
            continue
        p = planes(name)
        d = p.copy()
        d[:, :, 1:] = p[:, :, 1:] - p[:, :, :-1]
        data = zstandard.ZstdCompressor(level=19).compress(d.tobytes())
        with open(os.path.join(folder, name + ".cfz"), "wb") as f:
            f.write(data)
        images(name, folder)
        looks[name] = dict(dark=dark, light=light, metal=metal, loss=loss, bytes=len(data))
        print(f"  {name}: {len(data) // 1024} KB", flush=True)
    with open(index, "w", newline="\n") as f:
        json.dump(dict(size=SIZE, planes="nx, ny, rough, tone; each row is a running difference", looks=looks), f, indent=1)
