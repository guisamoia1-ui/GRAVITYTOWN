"""Tiling surfaces of Gravity Town: ivory in courses, ivory plaster, slabs of the squares, flags of the streets, glazed tiles.

Boards opened for them: GT-RESET02 03-KIT (clean warm ivory with fine joints, teal tiles that catch the light), 01-MASTER (pale
round square) and GT-RESET02-GI-KIT (large smooth courses). All of it is computed here, nothing is taken from anywhere.
    blender -b --factory-startup -P tools/blender/textures.py
Writes assets/uptown/materials/<name>/<name>_{Color,Normal,Roughness}.jpg and <name>.json. The same script gives the same pictures.
"""
import json
import os

import bpy
import numpy as np

N = 1024
ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "uptown", "materials"))
V, U = np.mgrid[0:N, 0:N] / N  # v runs down the picture


def noise(seed, low, high, slope=1.0):
    """Cloudy noise that repeats without an edge: waves of `low` to `high` periods in the tile, -1 to 1."""
    r = np.random.default_rng(seed)
    f = np.fft.fft2(r.standard_normal((N, N)))
    k = np.hypot(*np.meshgrid(np.fft.fftfreq(N, 1 / N), np.fft.fftfreq(N, 1 / N)))
    f *= np.where((k >= low) & (k <= high), 1 / np.maximum(k, 1) ** slope, 0)
    a = np.fft.ifft2(f).real
    return a / (np.abs(a).max() + 1e-9)


def ramp(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def bond(rows, columns, shift, joint, seed, round_=0.0):
    """Blocks in courses: how far each point is inside its block (0 in the joint, 1 on the face), a number 0..1 for each block."""
    row = np.floor(V * rows).astype(int)
    u = U * columns + (row % len(shift) == np.arange(len(shift))[:, None, None]).astype(float).transpose(1, 2, 0) @ np.array(shift)
    col = np.floor(u).astype(int) % columns
    a = (u % 1) / columns
    b = (V * rows % 1) / rows
    du = np.minimum(a, 1 / columns - a)
    dv = np.minimum(b, 1 / rows - b)
    d = np.minimum(du, dv)
    if round_:
        d = np.where((du < round_) & (dv < round_), round_ - np.hypot(round_ - du, round_ - dv), d)
    r = np.random.default_rng(seed).random((rows, columns))
    return ramp(d, joint * 0.35, joint), r[row % rows, col], d


def save(name, about, studs, base, colour, height, depth, rough):
    folder = os.path.join(ROOT, name)
    os.makedirs(folder, exist_ok=True)
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * depth * N / 2
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * depth * N / 2
    l = np.sqrt(gx * gx + gy * gy + 1)
    normal = np.dstack((0.5 - gx / l / 2, 0.5 + gy / l / 2, 0.5 + 0.5 / l))
    for part, data in (("Color", colour), ("Normal", normal), ("Roughness", np.repeat(rough[:, :, None], 3, 2))):
        px = np.ones((N, N, 4), np.float32)
        px[:, :, :3] = np.clip(data, 0, 1)[::-1]
        img = bpy.data.images.new(name + part, N, N)
        img.pixels.foreach_set(px.ravel())
        img.filepath_raw = os.path.join(folder, f"{name}_{part}.jpg")
        img.file_format = "JPEG"
        img.save(quality=90)
    with open(os.path.join(folder, name + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"name": "GT_" + name, "kind": "tile", "about": about, "generator": "tools/blender/textures.py", "studsPerTile": studs,
                   "resolution": N, "baseMaterial": base, "maps": [f"{name}_{p}.jpg" for p in ("Color", "Normal", "Roughness")]}, f, indent=1)
    print(name, "mean", [round(float(c), 3) for c in np.asarray(colour).reshape(-1, 3).mean(0)], "deviation", round(float(np.asarray(colour).std()), 3))


def tint(rgb, light):
    return np.asarray(rgb)[None, None, :] / 255 * light[:, :, None]


# ivory in courses: tall smooth blocks, the joints are thin and only a little darker
face, block, d = bond(4, 2, (0.0, 0.5), 0.0045, 11, 0.004)
cloud, dust, grit = noise(1, 2, 9), noise(2, 10, 60, 0.6), noise(3, 120, 400, 0.2)
light = (0.972 + 0.034 * (block - 0.5) + 0.024 * cloud + 0.012 * dust + 0.012 * grit) * (0.80 + 0.20 * face) + 0.02 * ramp(d, 0.0045, 0.012) * (1 - ramp(d, 0.012, 0.03))
save("IvoryCourses", "large smooth courses of ivory stone, GT-RESET02 03-KIT A and GI-KIT", 8, "Limestone",
     tint((236, 224, 200), light), 0.006 * face + 0.0009 * cloud + 0.00025 * grit, 1.0, 0.62 - 0.1 * cloud * 0.5 + 0.16 * (1 - face) + 0.05 * dust)

# ivory plaster and cut trim: nearly plain, a slow cloud and a fine grain that only the light finds
cloud, dust, grit = noise(21, 1, 6), noise(22, 8, 40, 0.8), noise(23, 90, 380, 0.3)
light = 0.98 + 0.026 * cloud + 0.014 * dust + 0.014 * grit
save("IvoryPlaster", "smooth ivory plaster and cut trim, GT-RESET02 03-KIT C", 6, "Plaster",
     tint((238, 226, 204), light), 0.0012 * cloud + 0.0007 * dust + 0.0003 * grit, 1.0, 0.66 + 0.1 * dust + 0.05 * grit)

# slabs of the squares: polished ivory with thin veins, one slab in five a little rosier
face, block, d = bond(4, 4, (0.0,), 0.0038, 31, 0.002)
warp = noise(32, 2, 10)
vein = np.exp(-np.abs(noise(33, 1, 5, 1.8)) * 40) * ramp(noise(34, 1, 5), 0.05, 0.6)
cloud, grit = noise(35, 2, 12), noise(36, 120, 400, 0.2)
light = (0.955 + 0.075 * (block - 0.5) + 0.028 * cloud + 0.01 * grit) * (0.66 + 0.34 * face) + 0.06 * ramp(d, 0.0038, 0.0065) * (1 - ramp(d, 0.0065, 0.012))
colour = tint((219, 201, 179), light)
colour *= 1 - 0.085 * vein[:, :, None] * np.array([0.6, 0.9, 1.15])
rosy, pale = (block > 0.72)[:, :, None] * face[:, :, None], (block < 0.24)[:, :, None] * face[:, :, None]
colour *= 1 + rosy * (np.array([1.005, 0.945, 0.895]) - 1) + pale * (np.array([1.0, 1.015, 1.045]) - 1)
save("IvorySlabs", "polished slabs of the round squares, GT-RESET02 01-MASTER", 14, "Marble",
     colour, 0.0065 * face + 0.0005 * cloud + 0.0012 * (block - 0.5) * face, 1.0, 0.27 + 0.05 * cloud + 0.4 * (1 - face) + 0.06 * vein)

# flags of the streets: small warm stones in courses, worn round at their edges
face, block, d = bond(6, 4, (0.0, 0.5, 0.22), 0.0072, 41, 0.012)
cloud, dust, grit = noise(42, 2, 12), noise(43, 12, 70, 0.7), noise(44, 120, 400, 0.2)
light = (0.95 + 0.17 * (block - 0.5) + 0.05 * cloud + 0.035 * dust + 0.02 * grit) * (0.58 + 0.42 * face)
colour = tint((208, 189, 161), light)
cool = ((block * 7.3) % 1 > 0.72)[:, :, None]
colour *= 1 + cool * (np.array([0.965, 0.985, 1.02]) - 1)
save("WarmFlags", "worn flags of the streets, GT-RESET02 02-VIEWS arrival", 12, "Pavement",
     colour, 0.0075 * face + 0.0012 * dust + 0.0004 * grit + 0.0012 * (block - 0.5) * face, 1.0, 0.7 + 0.08 * dust + 0.15 * (1 - face))

# brushed gold (GT-RESET03, NPC-01 and GI-01): soft, a slow cloud, brush marks that only the light finds. No dark streaks: with
# them every hoop and rail of the town looked like stained wood
brush = np.repeat(np.fft.ifft(np.fft.fft(np.random.default_rng(61).standard_normal((N, 1)), axis=0) * np.where(np.abs(np.fft.fftfreq(N, 1 / N)) > 60, 1, 0)[:, None], axis=0).real, N, 1)
brush = brush / np.abs(brush).max() * (0.6 + 0.4 * noise(62, 1, 7))
cloud, dust = noise(63, 1, 5), noise(64, 8, 40, 0.8)
save("BrushedGold", "brushed gold of rings, rails and trims, GT-RESET03 NPC-01", 4, "Metal",
     tint((196, 188, 176), 0.97 + 0.04 * cloud + 0.018 * dust + 0.014 * brush), 0.0006 * cloud + 0.00012 * brush, 1.0, 0.3 + 0.07 * cloud + 0.05 * dust + 0.05 * brush)

# glazed tiles: rows of scallops that overlap downwards, each with its own shade
ROWS, COLS = 10, 8
shade = np.zeros((N, N))
height = np.zeros((N, N))
number = np.random.default_rng(51).random((ROWS, COLS))
done = np.zeros((N, N), bool)
for k in (1, 0):  # the row above covers the head of the row below: first the one whose foot reaches this far down
    row = np.floor(V * ROWS).astype(int) - k
    foot = V * ROWS - row  # 0 at the head of the row, 1 at its line, up to 1.55 at the tip of the scallop
    u = U * COLS + (row % 2) * 0.5
    x = (u % 1) - 0.5
    reach = 1.0 + 0.5 * np.sqrt(np.clip(1 - (x / 0.5) ** 2, 0, 1)) - 0.02
    inside = (foot < reach) & ~done
    edge = np.clip(np.minimum((reach - foot) / ROWS, (0.5 - np.abs(x)) / COLS), 0, 1)
    own = number[row % ROWS, np.floor(u).astype(int) % COLS]
    lit = 0.86 + 0.2 * (own - 0.5) + 0.12 * ramp(foot, 0.4, 1.5) - 0.42 * (1 - ramp(edge, 0.0005, 0.0045))
    shade = np.where(inside, lit, shade)
    height = np.where(inside, 0.012 * foot / 1.5 + 0.004 * np.sqrt(np.clip(1 - (x / 0.55) ** 2, 0, 1)) - 0.006 * (1 - ramp(edge, 0.0, 0.006)), height)
    done |= inside
shade = np.where(done, shade, 0.5)
glaze = noise(52, 3, 30)
save("GlazedTiles", "scalloped glazed tiles of the roofs and domes, GT-RESET02 03-KIT C", 6, "Slate",
     tint((150, 178, 176), np.clip(shade + 0.03 * glaze, 0.3, 1.2)), height + 0.0004 * glaze, 0.8, 0.3 + 0.1 * glaze + 0.3 * (1 - np.clip(shade, 0, 1)))
