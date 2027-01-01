"""landmarks_common: what the monuments, the skyport and the street kit share on top of kit.py: rings with a profile of several
materials, spheres with bands, planks and collars, collision boxes in the axes of Blender, the simple shape for far away (one
material, Paint, in the colours of the real one) and previews of several models with free matrices."""
import math
import random
import numpy as np
from kit import *

STONE = "IvoryStone"
TAU = 2 * math.pi
# what each material looks like from afar
FAR = {"IvoryStone": "#e2d6bd", "WhiteStone": "#eae1cf", "WhiteAshlar": "#d3c8b2", "Ivory": "#ecdfc6", "IvorySand": "#e3cfa9", "BrassMetal": "#c0934a", "CopperMetal": "#a0673c",
       "EnamelTeal": "#2c5750", "RoofTeal": "#2f7577", "RoofBlue": "#46708a", "RoofMetal": "#44636f", "Glass": "#8fc4c4", "GlassBelow": "#7fb0a8", "GlassDark": "#33464a", "LampLit": "#ffd98f", "GlowTeal": "#5fe6d4",
       "Water": "#3d8088", "Fall": "#cfe4e2", "MarblePaving": "#ddd2c0", "StonePaving": "#c9bda8", "WoodDark": "#6b4a30", "WoodLight": "#a87c4e", "CanvasStripeTeal": "#7fb2ae", "CanvasStripeCopper": "#d3a57e"}


for _name, _colour in (("WoodDark", "#5b3720"), ("WoodLight", "#a47748")):  # previews only: the game adds the colour to the grain
    CATALOG["materials"][_name].setdefault("color", _colour)


class Model(Model):
    """As in gtlib, but the shade in the corners runs from `dark` to 1 and not from 0: a corner that sits inside a moulding would else blacken the whole wall
    around it. `fold` turns materials of the shared makers that would each cost a draw call into ones the model has anyway."""
    dark = 0.7

    def _occlude(self, *a):
        return {k: self.dark + (1 - self.dark) * v for k, v in super()._occlude(*a).items()}

    def fold(self, swap=None):
        swap = swap or {"CopperMetal": BRASS, "EnamelTeal": "#2f7577", "WoodDark": "#6b4a30"}
        for o in self.objects:
            to = swap.get(o["gt_mat"])
            if to and to[0] == "#":
                o["gt_mat"], o["gt_hex"] = "Paint", to
            elif to:
                o["gt_mat"] = to


def ridge(m, r, z, h, at=(0, 0, 0), sides=12, out=0.12, **kw):
    """The cheapest band of brass around a round thing."""
    return m.lathe(BRASS, [(r * 0.99, z - h), (r + out, z - h * 0.6), (r + out, z + h * 0.6), (r * 0.99, z + h)] if out > 0.35 else [(r * 0.99, z - h), (r + out * 1.3, z), (r * 0.99, z + h)], at, sides, smooth=40, ao=False, **kw)


def flight(m, x0, x1, y0, z0, rise, run, steps, stone=TRIM, step=6.0, back=False):
    """Steps as one skin from their foot (y0, z0) away from the front; back: they climb towards the front."""
    n = max(1, round((x1 - x0) / step))
    line = []
    for i in range(steps):
        y, z = run * i / steps, rise * i / steps
        line += [(y, z), (y, z + rise / steps)]
    line.append((run, rise))
    v, f = [], []
    k = len(line)
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        v += [(x, y0 + (-y if back else y), z0 + z) for y, z in line]
        if i:
            f += [((i - 1) * k + q, i * k + q, i * k + q + 1, (i - 1) * k + q + 1) for q in range(k - 1)]
    return m.mesh(stone, v, [q[::-1] for q in f] if back else f, smooth=None)


def mix(a, b, t):
    a, b = rgb(a) if isinstance(a, str) else a, rgb(b) if isinstance(b, str) else b
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def far(name, build, ao=0.45, reach=14.0, ground=0.0, tess=0, preview=None):
    """The shape for a long distance: `build(m)` draws with any material, all of it becomes Paint."""
    m = Model(name)
    build(m)
    for o in m.objects:
        k = o["gt_mat"]
        if k == "Leaves":
            raise ValueError("no leaves in a far shape")
        if k != "Paint":
            o["gt_hex"], o["gt_mat"] = FAR[k], "Paint"
    n = m.save(ao=ao, reach=reach, rays=24, ground=ground, tess=tess, far=True, preview=preview)
    return n


def solid(m, at, size, yaw=0):
    """A collision box in the axes of Blender: at the middle, size x, y, z."""
    m.solid(at[0], at[2], -at[1], size[0], size[2], size[1], yaw)


def solid_drum(m, r, z0, z1, at=(0, 0), boxes=4):
    """A round block of boxes that cross (4: an octagon; 1: a square)."""
    side = 2 * r * math.tan(math.pi / (boxes * 2)) if boxes > 1 else 2 * r
    for i in range(boxes):
        solid(m, (at[0], at[1], (z0 + z1) / 2), (2 * r, side, z1 - z0), 180 * i / boxes)


def solid_wall(m, r, thick, z0, z1, at=(0, 0), n=8, arc=(0, 360), first=0.5):
    """A round wall of n boxes; r is its middle line."""
    step = (arc[1] - arc[0]) / n
    for i in range(n):
        a = math.radians(arc[0] + step * (i + first))
        solid(m, (at[0] + math.cos(a) * r, at[1] + math.sin(a) * r, (z0 + z1) / 2), (thick, 2 * (r + thick / 2) * math.tan(math.radians(step / 2)), z1 - z0), math.degrees(a))


def band(m, radius, edges, angles, scale=None, tone=None, at=(0, 0, 0), smooth=30, ao=True, matrix=None):
    """A ring whose section has several materials. edges: [(material, [(outwards, up), ...]), ...], each a line that runs
    counter-clockwise around the section (up on the outside). angles: degrees; a full circle when the last is the first + 360.
    scale(angle): size of the section there; tone(angle): shade of the stone, 0..1."""
    full = abs(angles[-1] - angles[0] - 360) < 1e-6
    turns = angles[:-1] if full else angles
    n = len(turns)
    out = []
    for material, line in edges:
        k, verts, faces, shades = len(line), [], [], []
        for a in turns:
            c, s, q = math.cos(math.radians(a)), math.sin(math.radians(a)), scale(a) if scale else 1
            for u, v in line:
                verts.append((at[0] + c * (radius + u * q), at[1] + s * (radius + u * q), at[2] + v * q))
                shades.append(tone(a) if tone and material not in (BRASS, "LampLit", "GlowTeal") else 1)
        for i in range(n if full else n - 1):
            j = (i + 1) % n
            for q in range(k - 1):
                faces.append((i * k + q, j * k + q, j * k + q + 1, i * k + q + 1))
        o = m.mesh(material, verts, faces, smooth=smooth, ao=ao)
        if tone and min(shades) < 1:
            ca = o.data.color_attributes.new("gt", "BYTE_COLOR", "POINT")
            ca.data.foreach_set("color_srgb", [w for t in shades for w in (t, t, t, 1)])
        if matrix is not None:
            o.data.transform(matrix)
        out.append(o)
    return out


def circle(n, start=0.0, sweep_=360.0):
    return [start + sweep_ * i / n for i in range(n + 1)]


def tilt(at=(0, 0, 0), lean=0.0, towards=0.0, spin=0.0):
    """Leans a thing by `lean` degrees towards the direction `towards` (0: +x)."""
    axis = Vector((-math.sin(math.radians(towards)), math.cos(math.radians(towards)), 0))
    return Matrix.Translation(at) @ Matrix.Rotation(math.radians(lean), 4, axis) @ Matrix.Rotation(math.radians(spin), 4, "Z")


def grouped(m, matrix, first):
    for o in m.objects[first:]:
        o.data.transform(matrix)


def cube(m, material, matrix, size, skip="", bevel=0.0, **kw):
    """A box under any matrix."""
    o = m.box(material, (0, 0, 0), size, skip=skip, bevel=bevel, **kw)
    o.data.transform(matrix)
    return o


def polar(r, a, z=0.0):
    return Vector((math.cos(math.radians(a)) * r, math.sin(math.radians(a)) * r, z))


def around(a, r=0.0, z=0.0):
    """The frame of a thing that stands on a circle and looks outwards along its own -y."""
    return Matrix.Translation(polar(r, a, z)) @ Matrix.Rotation(math.radians(a + 90), 4, "Z")


def orbit(m, at, r, w, h, lean, towards, segments=40, stone="IvoryStone", brass=BRASS, gear=0):
    """An ivory ring with edges of brass, leaning: the sign of the city as a thing. w: across, h: along its axis."""
    a, b = w / 2, h / 2
    e = min(a, b) * 0.55
    q = tilt(at, lean, towards)
    band(m, r, [(stone, [(a, -b + e), (a, b - e)]), (brass, [(a, b - e), (a + 0.02, b), (-a - 0.02, b), (-a, b - e)]), (stone, [(-a, b - e), (-a, -b + e)]), (brass, [(-a, -b + e), (-a - 0.02, -b), (a + 0.02, -b), (a, -b + e)])],
         circle(segments), matrix=q, smooth=40)
    for i in range(gear):
        cube(m, brass, q @ around(360 * i / gear, r + a), (w * 0.8, w * 0.5, h * 0.7), skip="b", ao=False)


def lamp_box(m, matrix, w, h, frame=0.16, depth=0.18):
    """A warm lamp let into stone: a brass frame around a pane of light, looking along -y."""
    cube(m, "LampLit", matrix @ Matrix.Translation((0, -depth * 0.7, 0)), (w, 0.05, h), skip="blrtd", ao=False)
    for s in (-1, 1):
        cube(m, BRASS, matrix @ Matrix.Translation((s * (w / 2 + frame / 2), -depth / 2, 0)), (frame, depth, h + frame * 2), skip="b", ao=False)
        cube(m, BRASS, matrix @ Matrix.Translation((0, -depth / 2, s * (h / 2 + frame / 2))), (w, depth, frame), skip="blr", ao=False)


def pier(m, x, y, base, top, w, d=None, bands=True, lamps=False, bevel=0.1, foot=2.0, cap=1.5, stone=STONE, back=True):
    """The square pillar of board 03-KIT A: a broad plinth, a band of brass with a lamp, a plain shaft, a band, a cap in steps."""
    d = w if d is None else d
    m.box(TRIM, (x, y, base + foot / 2), (w + 0.7, d + 0.7, foot), bevel=bevel, skip="d")
    shaft = m.box(stone, (x, y, (base + foot + top - cap) / 2), (w, d, top - base - foot - cap), skip="td", ao=False)
    m.tint(shaft, lambda p: "#d6d3ce" if p.z > (base + top) / 2 else "#f4f1ec")  # its few corners all sit in the shade of the bands
    if bands:
        m.box(BRASS, (x, y, base + foot + 0.22), (w + 0.34, d + 0.34, 0.44), skip="d", ao=False)
        m.box(BRASS, (x, y, top - cap - 0.2), (w + 0.34, d + 0.34, 0.4), skip="t", ao=False)
    if lamps:
        for s, yaw in ((-1, 0), (1, 180)) if back else ((-1, 0),):
            cube(m, "LampLit", Matrix.Translation((x, y + s * (d / 2 + 0.2), base + foot + 0.22)) @ Matrix.Rotation(math.radians(yaw), 4, "Z"), (w * 0.44, 0.06, 0.28), skip="btdlr", ao=False)
    m.box(TRIM, (x, y, top - cap * 0.75), (w + 0.5, d + 0.5, cap * 0.5), skip="td")
    m.box(TRIM, (x, y, top - cap * 0.25), (w + 1.1, d + 1.1, cap * 0.5), bevel=bevel)


def spire(m, at, r, high, sides=10, material="RoofTeal", brass=True, tip=None):
    """A slim cone roof with a swept foot and a long tip of brass."""
    tip = high * 0.22 if tip is None else tip
    m.lathe(TRIM, [(r * 1.0, -r * 0.12), (r * 1.18, 0), (r * 1.18, r * 0.12)], at, sides, smooth=30)
    m.lathe(material, [(r * 1.18, r * 0.12), (r * 0.98, high * 0.08), (r * 0.72, high * 0.3), (r * 0.34, high * 0.68), (r * 0.1, high)], at, sides, smooth=50)
    if brass:
        q = max(0.18, r * 0.12)
        m.lathe(BRASS, [(q * 1.4, high - q), (q * 1.4, high + q * 0.6), (q * 0.6, high + q * 1.2), (q * 1.5, high + q * 2.6), (q * 0.6, high + q * 4), (0, high + tip)], at, 8, smooth=50, ao=False)


HYDRANGEA = ("#f2a9d0", "#d9a0ea", "#b98be0", "#fbe9f3", "#ee8fbf")  # the pinks and lilacs of the boards
BLUES = ("#8fa4ee", "#a9b8f5", "#c9b1ee", "#7f93e2")
WHITES = ("#fffaf0", "#f6ecd8", "#ffeef2")


def bloom(m, at, radii, leaves=10, heads=6, leaf=0.9, head=0.75, tones=HYDRANGEA, seed=1, greens=FRESH, matrix=None, lift=0.35):
    """A low bush under heads of blossom, seen from above and the sides. radii: half sizes x, y and the height.
    lift: how much the heads look up (below 0 for a bed above the eye)."""
    rnd, at, cards = random.Random(seed), Vector(at), []
    for i in range(leaves + heads):
        flower = i >= leaves
        k, n = (i - leaves, heads) if flower else (i, leaves)
        g, z = k * 2.39996 + rnd.uniform(-0.3, 0.3) + seed, ((k + 0.5) / n) ** (0.8 if flower else 1.0)
        h = math.sqrt(max(0.0, 1 - z * z))
        d = Vector((math.cos(g) * h, math.sin(g) * h, z))
        p = at + Vector((d.x * radii[0], d.y * radii[1], d.z * radii[2])) * (1.04 if flower else rnd.uniform(0.8, 0.98))
        face = (d + Vector((rnd.uniform(-0.35, 0.35), rnd.uniform(-0.35, 0.35), lift if flower else rnd.uniform(-0.2, 0.6) * (1 if lift > 0 else 0.3)))).normalized()
        a = face.orthogonal().normalized()
        a.rotate(Matrix.Rotation(rnd.uniform(0, 6.283), 3, face))
        s = (head if flower else leaf) * rnd.uniform(0.85, 1.2)
        shade = 0.72 + 0.28 * z
        col = tones[(k + seed) % len(tones)] if flower else (greens if k % 3 else DEEP)[(k + seed) % 4]
        cards.append((3 if flower else 0, p, a, face.cross(a), s, s, d + Vector((0, 0, 0.5)), col, 0.95 if flower else shade * 0.9, 1.0 if flower else shade))
    o = m.cards(cards)
    if matrix is not None:
        o.data.transform(matrix)
    return o


def wisteria(m, a, b, drop=4.0, every=1.7, wide=1.5, yaw=0, seed=5, tones=LILAC, green=0.45):
    """Long clusters of lilac blossom that hang from a line, between green ones."""
    rnd = random.Random(seed)
    a, b = Vector(a), Vector(b)
    n = max(1, round((b - a).length / every))
    r, f = Vector((*turn(1, 0, yaw), 0)), Vector((*turn(0, -1, yaw), 0))
    cards = []
    for i in range(n):
        p = a.lerp(b, (i + 0.5) / n) + r * rnd.uniform(-0.3, 0.3) + f * rnd.uniform(0.05, 0.4)
        long_ = drop * rnd.uniform(0.5, 1.1)
        col = FRESH[i % 4] if rnd.random() < green else tones[i % len(tones)]
        cards.append((1, p + Vector((0, 0, 0.35 - long_ / 2)), r, (0, 0, 1), wide * rnd.uniform(0.8, 1.1), long_ / 2, f + Vector((0, 0, 0.45)), col, 0.8, 1.0, 0.02, 1))
        if i % 2 == 0:
            cards.append((0, p + Vector((0, 0, 0.3)) + f * 0.2, r, (0, 0, 1), 1.0, 0.8, f + Vector((0, 0, 0.8)), FRESH[(i + 1) % 4], 0.85, 1))
    return m.cards(cards)


def strip(m, material, points, line, closed=False, smooth=30, **kw):
    """A moulding without a back: the open line [(outwards, up), ...], from below to above, along a level way whose outside is on
    its right hand (counter-clockwise around a building)."""
    p, up = [Vector(q) for q in points], Vector((0, 0, 1))
    n, k, verts, faces = len(p), len(line), [], []
    for i in range(n):
        a = p[i - 1] if closed or i > 0 else None
        b = p[(i + 1) % n] if closed or i < n - 1 else None
        d0, d1 = (p[i] - a).normalized() if a else None, (b - p[i]).normalized() if b else None
        s0, s1 = (d0 or d1).cross(up), (d1 or d0).cross(up)
        s = (s0 + s1).normalized()
        s = s / max(0.3, s.dot(s0))
        verts += [p[i] + s * u + up * v for u, v in line]
    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        faces += [(i * k + q, j * k + q, j * k + q + 1, i * k + q + 1) for q in range(k - 1)]
    return m.mesh(material, verts, faces, smooth=smooth, **kw)


def flowers_ring(m, r, z, a0, a1, count, tones=HYDRANGEA, seed=1, high=0.9, wide=1.3, leaves=8, heads=5, head=0.8):
    """A curved bed: tufts of leaves and heads of blossom along an arc."""
    for i in range(count):
        a = a0 + (a1 - a0) * (i + 0.5) / count
        bloom(m, polar(r, a, z), (wide, wide, high), leaves, heads, 0.85, head, tones, seed + i)


# --- parts of buildings --------------------------------------------------------------------------------------------------------

def slab(m, material, x0, x1, y0, y1, z0, z1, skip="", **kw):
    """A box by its borders."""
    return m.box(material, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), skip=skip, **kw)


def ring_of(x0, x1, y0, y1, z):
    """The four corners of a building, counter-clockwise."""
    return [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)]


def ngon(r, n, z, first=None, at=(0, 0)):
    first = 180 / n if first is None else first
    return [(at[0] + math.cos(math.radians(first + 360 * i / n)) * r, at[1] + math.sin(math.radians(first + 360 * i / n)) * r, z) for i in range(n)]


def crownline(m, points, size=1.0, closed=True, brass=True, material=TRIM):
    """The cornice of kit.py without its back: cheap enough for every roof line."""
    s = size
    strip(m, material, points, [(0, 0), (0.24 * s, 0), (0.3 * s, 0.22 * s), (0.64 * s, 0.42 * s), (0.7 * s, 0.7 * s), (0.98 * s, 0.78 * s), (0.98 * s, 1.0 * s), (0, 1.0 * s)], closed, smooth=20)
    if brass:
        strip(m, BRASS, [(p[0], p[1], p[2] - 0.36 * s) for p in points], [(0, 0), (0.13 * s, 0), (0.13 * s, 0.17 * s), (0, 0.17 * s)], closed, ao=False)


def foot(m, points, high=1.6, out=0.5, closed=True, material=TRIM):
    strip(m, material, points, [(out, 0), (out, high * 0.7), (out * 0.5, high * 0.9), (0, high)], closed)


def column_lite(m, x, y, z0, z1, r=0.6, sides=8, stone=STONE, bands=True):
    """A column for places where kit.column would cost too much."""
    h, k = z1 - z0, r
    m.box(TRIM, (x, y, z0 + k * 0.4), (k * 2.9, k * 2.9, k * 0.8), skip="d")
    line = [(k * 1.3, k * 0.8), (k * 1.25, k * 1.2), (k, k * 1.5), (k * 0.88, h - k * 2.2), (k * 1.05, h - k * 1.5), (k * 1.45, h - k * 0.7)]
    o = m.lathe(stone, line if bands else [line[1], line[2], line[3], line[5]], (x, y, z0), sides, smooth=60)
    m.box(TRIM, (x, y, z1 - k * 0.35), (k * 3.1, k * 3.1, k * 0.7))
    if bands:
        for z in (k * 1.7, h - k * 2.5):
            ridge(m, k * 0.97, z, k * 0.24, (x, y, z0), sides, k * 0.16)
    return o


def rail(m, points, closed=False, high=3.3, every=9.0, lamps=True, w=1.1):
    """The railing of the city, cheap: stone posts with a lamp let in, two rails of brass and slim bars."""
    p = [Vector(q) for q in points]
    if closed:
        p.append(p[0])
    ends = []
    for a, b in zip(p, p[1:]):
        length = (b - a).length
        n = max(1, round(length / every))
        yaw = math.degrees(math.atan2(b.y - a.y, b.x - a.x))
        for i in range(n):
            q, r = a.lerp(b, i / n), a.lerp(b, (i + 1) / n)
            ends.append((q, yaw))
            f = Matrix.Translation((q + r) / 2) @ Matrix.Rotation(math.radians(yaw), 4, "Z")
            if abs(r.z - q.z) > 0.01:
                f = f @ Matrix.Rotation(-math.atan2(r.z - q.z, math.hypot(r.x - q.x, r.y - q.y)), 4, "Y")
            long_ = (r - q).length - w
            cube(m, BRASS, f @ Matrix.Translation((0, 0, high * 0.92)), (long_, 0.42, 0.26), skip="lr", ao=False)
            for z in (0.52, 0.2):
                cube(m, BRASS, f @ Matrix.Translation((0, 0, high * z)), (long_, 0.16, 0.16), skip="lr", ao=False)
            k = max(1, round(long_ / 3.6))
            for j in range(1, k):
                cube(m, BRASS, f @ Matrix.Translation((long_ * (j / k - 0.5), 0, high * 0.46)), (0.16, 0.16, high * 0.92), skip="td", ao=False)
    if not closed:
        ends.append((p[-1], ends[-1][1]))
    for q, yaw in ends:
        f = Matrix.Translation(q) @ Matrix.Rotation(math.radians(yaw), 4, "Z")
        o = cube(m, STONE, f @ Matrix.Translation((0, 0, high * 0.5)), (w, w, high), skip="td", ao=False)
        base = q.z
        m.tint(o, lambda v: "#d9d5cf" if v.z < base + 0.5 else "#f6f3ee")
        cube(m, TRIM, f @ Matrix.Translation((0, 0, high + 0.1)), (w + 0.45, w + 0.45, 0.4))
        if lamps:
            for s in (0, 180):
                cube(m, "LampLit", f @ Matrix.Rotation(math.radians(s), 4, "Z") @ Matrix.Translation((0, -w / 2 - 0.03, high * 0.52)), (0.4, 0.05, high * 0.4), skip="blrtd", ao=False)


def opening(m, at, half, spring, yaw=0, kind="round", rise=None, n=6, depth=0.0, bars=2, cross=2, trim=0.45, glass=True, tone=("#9fd6d8", "#235d69"), sill=True, lit=False):
    """A window on a wall, half the price of kit.window: a pane with a gradient, bars of brass, a stone frame."""
    first = len(m.objects)
    pts = m.arch_points(half, spring, kind, n, rise)
    pts = [p for i, p in enumerate(pts) if i == 0 or (Vector(p) - Vector(pts[i - 1])).length > 1e-4]
    top = max(z for _, z in pts)
    if lit:
        m.mesh("WindowLit_B", [(x, -0.05, z) for x, z in pts], [tuple(range(len(pts)))], ao=False)
    elif glass:
        pane(m, [(x, -0.05, z) for x, z in pts], *tone)
    arch_strip(m, TRIM, (0, 0, 0), half, spring, [(0, 0.05), (0, 0.34), (trim, 0.38), (trim * 1.3, 0)], 0, kind, n, rise)
    for i in range(1, bars):
        x = -half + 2 * half * i / bars
        up = spring + (top - spring) * math.sqrt(max(0, 1 - (x / half) ** 2)) if kind == "round" else spring + (top - spring) * (1 - abs(x) / half)
        m.box(BRASS, (x, -0.12, up / 2), (0.14, 0.12, up), skip="btd", ao=False)
    for i in range(1, cross + 1):
        m.box(BRASS, (0, -0.12, spring * i / cross), (half * 2, 0.12, 0.14), skip="blr", ao=False)
    if sill:
        m.box(TRIM, (0, -0.35, -0.2), (half * 2 + trim * 3, 0.8, 0.42), skip="b")
    grouped(m, place(at, yaw), first)


def dome_lite(m, at, r, rise=None, ribs=12, rings=7, segments=24, material="RoofTeal", finial=1.0, rib=1.0, base=True):
    """A ribbed dome with a base moulding of ivory and brass."""
    rise = r if rise is None else rise
    if base:
        m.lathe(TRIM, [(r * 0.99, -0.03 * r), (r * 1.06, 0), (r * 1.06, 0.05 * r), (r * 1.0, 0.08 * r)], at, segments, smooth=30)
        m.lathe(BRASS, [(r * 1.0, 0.08 * r), (r * 1.03, 0.1 * r), (r * 1.0, 0.13 * r)], at, segments, smooth=30, ao=False)
    line = [(r * math.cos(i / rings * math.pi / 2), 0.08 * r + rise * math.sin(i / rings * math.pi / 2)) for i in range(rings + 1)]
    line[-1] = (0, line[-1][1])
    if material:
        m.lathe(material, line, at, segments, smooth=80)
    t = max(0.09, r * 0.026) * rib
    for i in range(ribs):
        a = TAU * i / ribs
        c, s = math.cos(a), math.sin(a)
        v, f = [], []
        for j, (q, h) in enumerate(line[:-1]):
            e = math.pi / 2 * j / rings
            out = Vector((c * math.cos(e), s * math.cos(e), math.sin(e))) * t * 1.3
            p, side = Vector((at[0] + c * q, at[1] + s * q, at[2] + h)), Vector((-s, c, 0)) * t * (1 - 0.45 * j / rings)
            v += [p - side, p - side + out, p + side + out, p + side]
            if j:
                k, b = j * 4 - 4, j * 4
                f += [(k + w, b + w, b + w + 1, k + w + 1) for w in range(3)]
        m.mesh(BRASS, v, f, smooth=60, ao=False)
    if finial:
        top, q = at[2] + line[-1][1], max(0.22, r * 0.085) * finial
        m.lathe(BRASS, [(q * 1.7, -q * 0.5), (q * 1.4, q * 0.5), (q * 0.5, q), (q * 0.45, q * 1.8), (q * 1.1, q * 2.5), (q * 1.1, q * 3.1), (q * 0.3, q * 3.8), (0, q * 6.5)], (at[0], at[1], top), 9 if r > 8 else 6, smooth=50, ao=False)


def kiosk(m, at, r, high, n=6, column_=0.32, dome_=True, sides=6, base=0.5, material="RoofTeal", rise=0.85, ribs=None, finial=1.4):
    """A little open temple: columns on a disc, a ring beam, a teal dome. high: from its floor to the foot of the dome."""
    x, y, z = at
    m.lathe(TRIM, [(r * 1.18, 0), (r * 1.18, base), (0, base)], at, max(10, n * 2), smooth=20)
    for i in range(n):
        p = polar(r * 0.94, 360 * (i + 0.5) / n)
        column_lite(m, x + p.x, y + p.y, z + base, z + high - r * 0.22, column_, sides, bands=column_ > 0.5)
    k = max(12, n * 2)
    m.lathe(TRIM, [(r * 0.8, high - r * 0.22), (r * 1.08, high - r * 0.22), (r * 1.08, high - r * 0.05), (r * 1.22, high), (r * 1.22, high + r * 0.08), (r * 0.98, high + r * 0.08)], at, k, smooth=25)
    m.lathe(TRIM, [(r * 0.8, high), (r * 0.8, high - r * 0.22)], at, k, smooth=25)
    if dome_:
        dome_lite(m, (x, y, z + high + r * 0.06), r * 1.0, r * rise, ribs or n, 5, k, material, finial, rib=1.5, base=False)


def tower(m, at, r, z1, spire_, sides=8, belfry=0.0, bands=(), slits=2, stone=IVORY, tip=None, foot_=2.0, taper=0.9):
    """A slim round tower: foot, shaft with bands of brass and slits, a cornice, an open belfry, a spire of teal."""
    x, y, z0 = at
    h = z1 - z0
    m.lathe(TRIM, [(r * 1.22, 0), (r * 1.22, foot_ * 0.6), (r * 1.04, foot_)], at, sides, smooth=20)
    n = max(2, round(h / 14))
    m.lathe(stone, [(r * (1 + (taper - 1) * i / n), foot_ + (h - foot_ - r * 0.5) * i / n) for i in range(n + 1)], at, sides, smooth=20)
    for b in bands:
        q = r * (1 + (taper - 1) * (b - z0) / h)
        m.lathe(BRASS, [(q * 0.98, b - z0 - 0.3), (q * 1.07, b - z0 - 0.2), (q * 1.07, b - z0 + 0.2), (q * 0.98, b - z0 + 0.3)], at, sides, smooth=20, ao=False)
    q = r * taper
    m.lathe(TRIM, [(q, h - r * 0.55), (q * 1.12, h - r * 0.4), (q * 1.3, h - r * 0.1), (q * 1.3, h + r * 0.06), (0, h + r * 0.06)], at, sides, smooth=20)
    step = 360 / sides
    for i in range(sides // 2 if slits else 0):
        a = step * (i * 2 + 0.5) + 0
        for k in range(slits):
            z = foot_ + (h - foot_) * (k + 0.75) / (slits + 0.4)
            q_ = r * (1 + (taper - 1) * z / h) * math.cos(math.pi / sides)
            opening(m, (x + math.cos(math.radians(a)) * q_, y + math.sin(math.radians(a)) * q_, z0 + z), r * 0.17, r * 0.62, a + 90, n=4, bars=1, cross=0, trim=r * 0.09, sill=False)
    top = z1 + r * 0.06
    if belfry:
        kiosk(m, (x, y, top - 0.2), q * 0.92, belfry, n=min(8, sides), column_=q * 0.13, sides=5, dome_=False, base=0.3)
        top += belfry - 0.1
    if spire_:
        spire(m, (x, y, top), q * 0.98, spire_, sides, tip=tip)


def wall(m, material, x0, x1, y0, y1, z0, z1, skip="td", step=8.0, tone=None, **kw):
    """A big block whose faces are cut into fields of about `step`, so that contact shadows have corners to live in."""
    verts, faces = [], []

    def field(o, u, v):
        n, k = max(1, round(u.length / step)), max(1, round(v.length / step))
        q = len(verts)
        verts.extend(o + u * (i / n) + v * (j / k) for j in range(k + 1) for i in range(n + 1))
        faces.extend((q + j * (n + 1) + i, q + j * (n + 1) + i + 1, q + (j + 1) * (n + 1) + i + 1, q + (j + 1) * (n + 1) + i) for j in range(k) for i in range(n))
    a, X, Y, Z = Vector((x0, y0, z0)), Vector((x1 - x0, 0, 0)), Vector((0, y1 - y0, 0)), Vector((0, 0, z1 - z0))
    for side, o, u, v in (("f", a, X, Z), ("r", a + X, Y, Z), ("b", a + X + Y, -X, Z), ("l", a + Y, -Y, Z), ("t", a + Z, X, Y), ("d", a + Y, X, -Y)):
        if side not in skip:
            field(o, u, v)
    return m.mesh(material, verts, faces, **kw)


def arch_strip(m, material, at, half, spring, line, yaw=0, kind="round", n=8, rise=None, feet=True, **kw):
    """A moulding around an opening without a back: line [(outwards, forwards), ...] from the opening to the wall."""
    pts = [Vector((p[0], 0, p[1])) for p in m.arch_points(half, spring, kind, n, rise)]
    pts = [p for i, p in enumerate(pts) if i == 0 or (p - pts[i - 1]).length > 1e-4]
    if not feet:
        pts = [p for p in pts if p.z >= spring - 1e-4]
    k, verts, faces = len(line), [], []
    for i, p in enumerate(pts):
        d0 = (p - pts[i - 1]).normalized() if i else (pts[1] - p).normalized()
        d1 = (pts[i + 1] - p).normalized() if i < len(pts) - 1 else d0
        s0, s = Vector((-d0.z, 0, d0.x)), Vector((-d0.z - d1.z, 0, d0.x + d1.x)).normalized()  # left of the way: away from the opening
        s = s / max(0.4, s.dot(s0))
        verts += [p + s * u + Vector((0, -w, 0)) for u, w in line]
        if i:
            faces += [(i * k + q, i * k + q + 1, i * k - k + q + 1, i * k - k + q) for q in range(k - 1)]
    o = m.mesh(material, verts, faces, smooth=30, **kw)
    o.data.transform(place(at, yaw))
    return o


def sign(m, at, r, yaw=0, material=BRASS, thick=None, n=20, matrix=None):
    """The orbit of the city in few triangles: a ball, a ring, two crossed orbits with a moon each. Flat against a wall."""
    first, t = len(m.objects), thick or r * 0.06
    m.ball(material, (0, 0, 0), r * 0.25, 8, 6, (1, 0.5, 1), ao=False)
    for turn_, squash, rr in ((0, 1, r), (35, 0.42, r * 0.92), (-50, 0.42, r * 0.92)):
        v, f = [], []
        for i in range(n):
            a = TAU * i / n
            c, s = math.cos(a), math.sin(a)
            for u, w in ((t, 0.0), (t, t), (-t, t), (-t, 0.0)):
                v.append((c * (rr + u), -w, s * (rr * squash + u)))
            j = (i + 1) % n
            f += [(i * 4 + q, i * 4 + q + 1, j * 4 + q + 1, j * 4 + q) for q in range(3)]
        o = m.mesh(material, v, f, smooth=20, ao=False)
        o.data.transform(Matrix.Rotation(math.radians(turn_), 4, "Y"))
        if squash < 1:
            a = math.radians(turn_)
            m.ball(material, (math.cos(a) * rr, -t * 0.6, -math.sin(a) * rr), r * 0.11, 6, 4, (1, 0.8, 1), ao=False)
    grouped(m, matrix if matrix is not None else place(at, yaw), first)


GOLD = "#d9a94a"


def crest(m, at, r, yaw=0, n=12, t=None, matrix=None):
    """The sign of the city painted flat in gold, for cloth and small plates: a hundred triangles, no draw call of its own."""
    first, t = len(m.objects), t or r * 0.075
    v, f = [], []
    for turn_, squash, rr in ((0, 1, r), (35, 0.42, r * 0.92), (-50, 0.42, r * 0.92)):
        c0, s0, k = math.cos(math.radians(turn_)), math.sin(math.radians(turn_)), len(v)
        for i in range(n):
            a = TAU * i / n
            for u in (t, -t):
                x, z = math.cos(a) * (rr + u), math.sin(a) * (rr * squash + u)
                v.append((x * c0 + z * s0, 0, z * c0 - x * s0))
            j = (i + 1) % n
            f.append((k + i * 2 + 1, k + j * 2 + 1, k + j * 2, k + i * 2))
        if squash < 1:
            c = Vector((c0 * rr, -0.01, -s0 * rr))
            k = len(v)
            v += [tuple(c + Vector((math.cos(TAU * i / 5), 0, math.sin(TAU * i / 5))) * r * 0.13) for i in range(5)]
            f.append(tuple(range(k, k + 5)))
    k = len(v)
    v += [(math.cos(TAU * i / 8) * r * 0.26, -0.01, math.sin(TAU * i / 8) * r * 0.26) for i in range(8)]
    f.append(tuple(range(k, k + 8)))
    m.mesh("Paint", v, f, ao=False, colour=GOLD)
    grouped(m, matrix if matrix is not None else place(at, yaw), first)


def pennant(m, at, width, high, yaw=0, off=0.5, wave=0.25, n=5, bar=True, both=False):
    """The teal banner with its golden hem and the orbit, ending in a point (kit.banner in a quarter of the triangles)."""
    first, w = len(m.objects), width / 2
    dark, light = rgb(TEAL_DARK), rgb(TEAL)
    bend = lambda t: -off - wave * math.sin(t * math.pi * 1.6) * t
    for hem, inset, y in ((BRASS, 0, 0.0), ("Paint", width * 0.07, -0.05)):
        v, f = [], []
        for i in range(n + 1):
            v += [(-w + inset, bend(i / n) + y, -high * 0.84 * i / n), (w - inset, bend(i / n) + y, -high * 0.84 * i / n)]
            if i:
                q = i * 2
                f.append((q, q + 1, q - 1, q - 2))
        v.append((0, bend(1) + y, -high + inset * 1.5))
        f.append((n * 2, len(v) - 1, n * 2 + 1))
        shade = lambda p: tuple(dark[k] + (light[k] - dark[k]) * min(1, max(0, 1 + p.z / high * 0.7)) for k in range(3))
        o = m.mesh(hem, v, f, smooth=60, ao=False)
        if hem == "Paint":
            m.tint(o, shade)
        if both or hem == BRASS:
            b = m.mesh("Paint" if both and hem == "Paint" else hem, [(x, q + (0.1 if hem == "Paint" else 0.0), z) for x, q, z in v], [c[::-1] for c in f], smooth=60, ao=False)
            if hem == "Paint":
                m.tint(b, shade)
    crest(m, (0, min(bend(0.3), bend(0.45), bend(0.6)) - 0.1, -high * 0.42), width * 0.34)
    if both:
        crest(m, (0, max(bend(0.3), bend(0.45), bend(0.6)) + 0.16, -high * 0.42), width * 0.34, 180)
    if bar:
        m.cylinder(BRASS, (-w - 0.45, -off, 0.1), (w + 0.45, -off, 0.1), 0.14, sides=5, ao=False)
        for s in (-1, 1):
            m.ball(BRASS, (s * (w + 0.5), -off, 0.1), 0.26, 5, 3, ao=False)
            if off > 0.2:
                m.cylinder(BRASS, (s * w * 0.7, 0, 0.1), (s * w * 0.7, -off, 0.1), 0.1, sides=4, caps=False, ao=False)
    grouped(m, place(at, yaw), first)


def needle(m, at, r, z1, tip, sides=8, bands=(), stone=IVORY, foot_=2.0, slits=(), orbit_=None, gallery=True):
    """A slender white spire: foot, shaft, a corbelled gallery, then a long needle of ivory with ribs and rings of brass.
    at: its foot; z1: height of the gallery; tip: the very end; both above the ground."""
    x, y, z0 = at
    h, t = z1 - z0, tip - z0
    m.lathe(TRIM, [(r * 1.25, 0), (r * 1.25, foot_ * 0.6), (r * 1.03, foot_)], at, sides, smooth=20)
    k = max(1, round(h / 16))
    m.lathe(stone, [(r * (1 - 0.1 * i / k), foot_ + (h - foot_) * i / k) for i in range(k + 1)], at, sides, smooth=20)
    q = r * 0.9
    if gallery:
        m.lathe(TRIM, [(q, h - r * 0.9), (q * 1.28, h - r * 0.25), (q * 1.36, h), (q * 1.36, h + r * 0.3), (q * 0.8, h + r * 0.3)], at, sides, smooth=20)
        ridge(m, q * 1.03, h - r, r * 0.13, at, sides, 0.16)
    up = t - h
    line = [(q * 0.84, h + r * 0.3), (q * 0.8, h + up * 0.16), (q * 0.62, h + up * 0.3), (q * 0.36, h + up * 0.55), (q * 0.12, h + up * 0.82)]
    m.lathe(stone, line, at, sides, smooth=20, ao=False)
    for b in list(bands) + [z1 + up * 0.17, z1 + up * 0.56]:
        z = b - z0
        e = r * (1 - 0.1 * z / h) if z < h else next(a + (c - a) * (z - za) / (zc - za) for (a, za), (c, zc) in zip(line, line[1:]) if za <= z <= zc)
        ridge(m, e, z, 0.4, at, sides, e * 0.05 + 0.1)
    m.lathe(BRASS, [(q * 0.13, h + up * 0.8), (q * 0.22, h + up * 0.82), (q * 0.1, h + up * 0.84), (q * 0.07, h + up * 0.9), (0, t)], at, 6, smooth=50, ao=False)
    for z, half in slits:
        for i in (0, 2, 3):
            a = 360 / sides * round(i * sides / 4) + 180 / sides
            e = r * (1 - 0.1 * (z - z0) / h) * math.cos(math.pi / sides)
            opening(m, (x + math.cos(math.radians(a)) * e, y + math.sin(math.radians(a)) * e, z), half, half * 3.4, a + 90, n=4, bars=1, cross=0, trim=half * 0.5, sill=False)
    if orbit_:
        z, rad = orbit_
        for lean, to in ((22, 40), (22, 220)):
            band(m, rad * (1 if to < 100 else 0.74), [(BRASS, [(0.18, -0.2), (0.18, 0.2), (-0.18, 0.2), (-0.18, -0.2), (0.18, -0.2)])], circle(16), matrix=tilt((x, y, z), lean, to), ao=False)


def fins(m, at, r, z0, z1, count=4, turn=45.0, spread=2.5, thick=0.8, edge=True, n=7):
    """Tall blades that lean on a spire and end in one point (boards GT-S061-V01 HERO and V03 CREST: the castle of white fins).
    r: of the spire; spread: how far out the blades start, in radii; z0, z1: their foot and their tip above the ground."""
    h = z1 - z0
    out = [(spread * (1 - t) ** 0.8 * min(1, 0.25 + t / 0.2) ** 0.7 * r + 0.12, z0 + h * t) for t in (i / n for i in range(n + 1))]
    for i in range(count):
        q = Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn + i * 360 / count), 4, "Z")
        v, f = [], []
        for k, (u, z) in enumerate(out):
            w = thick / 2 * (1 - 0.75 * k / n)
            v += [(0, w, z), (0, -w, z), (u, -w * 0.55, z), (u, w * 0.55, z)]
            if k:
                a = k * 4
                f += [(a - 3, a - 2, a + 2, a + 1), (a - 2, a - 1, a + 3, a + 2), (a - 1, a - 4, a, a + 3)]
        f.append((3, 2, 1, 0))
        o = m.mesh(IVORY, v, f, smooth=25, ao=edge)
        o.data.transform(q)
        if edge:  # a line of brass along the blade
            v = [(u + d, s * 0.12, z) for u, z in out for d, s in ((0.02, -1), (0.16, 0), (0.02, 1))]
            o = m.mesh(BRASS, v, [t for k in range(n) for t in ((k * 3, k * 3 + 1, k * 3 + 4, k * 3 + 3), (k * 3 + 1, k * 3 + 2, k * 3 + 5, k * 3 + 4))], ao=False)
            o.data.transform(q)


def skin(m, rows, look, closed=False, smooth=40, ao=True, flip=False):
    """A surface through rows of points. look(i, j) gives the material of the field between row i, i + 1 and point j, j + 1:
    a name, or '#rrggbb' for Paint, or None for a hole."""
    n, k = len(rows), len(rows[0])
    parts = {}
    for i in range(n - 1):
        for j in range(k if closed else k - 1):
            w = look(i, j)
            if w:
                parts.setdefault(w, []).append((i, j))
    out = []
    for w, fields in parts.items():
        index, verts, faces = {}, [], []

        def at(i, j):
            j %= k
            if (i, j) not in index:
                index[(i, j)] = len(verts)
                verts.append(rows[i][j])
            return index[(i, j)]
        for i, j in fields:
            f = [at(i, j), at(i, j + 1), at(i + 1, j + 1), at(i + 1, j)]
            f = [q for z, q in enumerate(f) if (Vector(verts[q]) - Vector(verts[f[z - 1]])).length > 1e-4]
            if len(f) > 2:
                faces.append(f[::-1] if flip else f)
        paint = w[0] == "#"
        out.append(m.mesh("Paint" if paint else w, verts, faces, smooth=smooth, ao=ao and w not in (BRASS,), colour=w if paint else None))
    return out


def rod(m, a, b, r, sides=4, material=BRASS):
    return m.cylinder(material, a, b, r, sides=sides, caps=False, ao=False)


def vault(m, half, spring, rise, ys, kind="round", n=12, rib=(1.3, 1.6), glass="GlassBelow", purlins=(3, 6, 9), stone=IVORY, brass=True, every=1, glaze=True):
    """A barrel of ribs with glass between them, along y. Returns the line of the arch."""
    pts = [p for p in m.arch_points(half, 0, kind, n, rise)[1:-1]]
    w, d = rib
    for i, y in enumerate(ys):
        if i % every == 0:
            o = m.sweep_arch(stone, (0, y, spring), half - d * 0.5, 0.02, [(-d * 0.5, -w / 2), (-d * 0.5, w / 2), (d * 0.5, w / 2), (d * 0.5, -w / 2)], kind, 0, n, rise - d * 0.5, caps=False)
            if brass:
                m.sweep_arch(BRASS, (0, y, spring), half - d, 0.02, [(-0.14, -w * 0.3), (-0.14, w * 0.3), (0.02, w * 0.3), (0.02, -w * 0.3)], kind, 0, n, rise - d, caps=False, ao=False)
    if glaze:
        for y0, y1 in zip(ys, ys[1:]):
            a, b = y0 + w / 2, y1 - w / 2
            rows = [[(x, a, spring + z) for x, z in pts], [(x, b, spring + z) for x, z in pts]]
            skin(m, rows, lambda i, j: glass, smooth=60)
            skin(m, rows, lambda i, j: glass, smooth=60, flip=True)
    for j in purlins:
        x, z = pts[j]
        f = Vector((x / half / half, 0, z / rise / rise)).normalized() if z > 0.01 else Vector((math.copysign(1, x), 0, 0))
        a, b = Vector((x, ys[0], spring + z)), Vector((x, ys[-1], spring + z))
        m.sweep(BRASS, [a, b], [(-0.16, -0.18), (0.16, -0.18), (0.16, 0.18), (-0.16, 0.18)], up=f, caps=False, ao=False)
    return pts


def fan(m, half, spring, rise, y, n=12, kind="round", hub=0.34, spokes=7, glass="GlassBelow", yaw=0, stone=IVORY):
    """The tracery of an open end: spokes of brass from a half wheel to the arch, with glass between, over a tie beam."""
    first = len(m.objects)
    pts = [p for p in m.arch_points(half, 0, kind, n, rise)[1:-1]]
    inner = [(x * hub, z * hub) for x, z in pts]
    v = [(x, 0, z) for x, z in pts] + [(x, 0, z) for x, z in inner]
    k = len(pts)
    f = [(i + k, i + k + 1, i + 1, i) for i in range(k - 1)]
    m.mesh(glass, v, [q[::-1] for q in f], ao=False)
    m.mesh(glass, v, f, ao=False)
    for i in range(spokes):
        j = round(1 + (k - 3) * i / (spokes - 1)) if spokes > 1 else k // 2
        a, b = inner[j], pts[j]
        rod(m, (a[0], 0, a[1]), (b[0], 0, b[1]), 0.2, 4)
    for s, t in ((hub, 0.55), ((1 + hub) / 2, 0.3)):
        m.sweep_arch(BRASS if t < 0.5 else stone, (0, 0, 0), half * s, 0.02, [(-t / 2, -t / 2), (-t / 2, t / 2), (t / 2, t / 2), (t / 2, -t / 2)], kind, 0, n, rise * s, caps=False, ao=False)
    for o in m.objects[first:]:
        o.data.transform(Matrix.Translation((0, y, spring)) @ Matrix.Rotation(math.radians(yaw), 4, "Z"))


def hall(m, wide, deep, high, spring, bays, kind="round", back=False, fans=(True, True), side="glass", hub=0.4, pointed=1.0, n=12, purlins=(3, 5, 6, 7, 9), rib=(1.3, 1.5), door=0, crest=True, buttress=True):
    """The family of the great halls of the port and the gardens: ribs of ivory and brass on piers, glass between them, arcades
    along both sides, open ends (or a back with a fan window over an arched door). Solids are added too."""
    x0, y0 = wide / 2 - 1.5, deep / 2 - 0.8
    half, rise = x0 - 0.2, high - spring - (1.6 if crest else 0.6)
    ys = [-y0 + 2 * y0 * i / bays for i in range(bays + 1)]
    pitch = ys[1] - ys[0]
    vault(m, half, spring, rise, ys, kind, n, rib, "GlassBelow", purlins)
    for s in (-1, 1):
        yaw = 90 * s
        for i, y in enumerate(ys):  # piers with a small finial
            m.box(TRIM, (s * x0, y, 0.7), (3.0, 2.7, 1.4), skip="d")
            m.box(STONE, (s * x0, y, spring / 2 + 0.6), (2.2, 1.9, spring - 1.6), skip="td", ao=False)
            for z in (1.7, spring - 1.6):
                m.box(BRASS, (s * x0, y, z), (2.5, 2.2, 0.36), skip="td", ao=False)
            if buttress:
                m.box(TRIM, (s * (x0 + 0.35), y, spring + 1.7), (1.7, 1.7, 2.0), skip="d")
                m.lathe(BRASS, [(0.55, 0), (0.75, 0.6), (0.25, 1.2), (0, 3.0)], (s * (x0 + 0.35), y, spring + 2.7), 4, smooth=40, ao=False)
        for i in range(bays):
            c = (ys[i] + ys[i + 1]) / 2
            o = min((pitch - 2.4) / 2, (spring - 3.2) * 0.52)
            m.arch_wall(IVORY, (s * x0, c, 0), pitch, spring, o, spring - 2.0 - o, 1.1, "round", yaw, 6)
            for t in (yaw, yaw + 180):
                arch_strip(m, TRIM, (s * x0, c, 0), o, spring - 2.0 - o, [(0, 0.5), (0, 0.85), (0.5, 0.85), (0.65, 0.5)], t, n=6)
            if side == "glass":
                for t in (yaw, yaw + 180):
                    pts = m.arch_points(o, spring - 2.0 - o, "round", 6)[1:-1]
                    g = m.mesh("GlassBelow", [(-o, 0, 1.6)] + [(x, 0, z) for x, z in pts] + [(o, 0, 1.6)], [tuple(range(len(pts) + 2))[::-1]], ao=False)
                    g.data.transform(place((s * x0, c, 0), t))
                q = place((s * x0, c, 0), yaw)
                cube(m, STONE, q @ Matrix.Translation((0, 0, 0.8)), (o * 2, 0.9, 1.6), skip="lrd")
                for x in (-o / 3, o / 3):
                    cube(m, BRASS, q @ Matrix.Translation((x, 0, (spring - 0.8) / 2)), (0.2, 0.24, spring - 4.2), skip="td", ao=False)
                cube(m, BRASS, q @ Matrix.Translation((0, 0, spring * 0.5)), (o * 2, 0.24, 0.2), skip="lr", ao=False)
        way = [(s * (x0 + 0.55), -y0 - 0.8, spring - 0.6), (s * (x0 + 0.55), y0 + 0.8, spring - 0.6)]
        crownline(m, way if s > 0 else way[::-1], 1.2, False)
        slab(m, TRIM, *sorted((s * (x0 - 0.6), s * (x0 + 0.6))), -y0 - 0.8, y0 + 0.8, spring + 0.55, spring + 0.6, skip="dlrfb")
        slab(m, TRIM, *sorted((s * (x0 - 0.9), s * (x0 - 0.55))), -y0 - 0.8, y0 + 0.8, spring - 0.6, spring + 0.6, skip="fbd")
        solid(m, (s * x0, 0, spring / 2), (2.4, deep, spring))
        solid(m, (s * (half * 0.86), 0, spring + rise * 0.3), (half * 0.2, deep, rise * 0.55))
        solid(m, (s * (half * 0.54), 0, spring + rise * 0.72), (half * 0.48, deep, rise * 0.25))  # leaves room on the step below for whoever lands there by the hook
    solid(m, (0, 0, spring + rise * 0.96), (half * 0.9, deep, rise * 0.14))
    # the ends: a deeper arch with a keystone that bears the sign of the city, tracery in its head
    for k, (y, yaw) in enumerate(((-y0, 0), (y0, 180))):
        arch_strip(m, STONE, (0, y, spring), half - 1.4, 0.02, [(0, -0.6), (0, 1.0), (1.8, 1.15), (1.8, -0.6)], yaw, kind, n, rise - 1.4)
        arch_strip(m, BRASS, (0, y, spring), half - 0.55, 0.02, [(0, 1.0), (0.05, 1.32), (0.45, 1.32), (0.5, 1.0)], yaw, kind, n, rise - 0.55, ao=False)
        f = place((0, y, 0), yaw)
        cube(m, TRIM, f @ Matrix.Translation((0, -0.9, spring + rise - 0.6)), (4.4, 1.4, 4.4), bevel=0.3)
        sign(m, (0, 0, 0), 1.7, matrix=f @ Matrix.Translation((0, -1.65, spring + rise - 0.6)), n=16)
        for s in (-1, 1):
            m.box(STONE, (s * (x0 - 0.2), y, spring / 2 + 0.4), (3.2, 3.0, spring - 0.8), skip="td", ao=False)
            m.box(TRIM, (s * (x0 - 0.2), y, 0.9), (4.0, 3.8, 1.8), skip="d")
            m.box(TRIM, (s * (x0 - 0.2), y, spring + 0.1), (4.2, 4.0, 1.4))
            m.box(BRASS, (s * (x0 - 0.2), y, spring - 0.8), (3.5, 3.3, 0.4), skip="td", ao=False)
            m.box(BRASS, (s * (x0 - 0.2), y, 2.05), (3.5, 3.3, 0.5), skip="td", ao=False)
            needle(m, (s * (x0 - 0.2), y, spring + 0.8), 1.15, spring + 5.4, spring + 13.5, 6, foot_=1.0)
            lamp_box(m, f @ Matrix.Translation((s * (x0 - 0.2), -1.5, 4.2)), 0.9, 1.7)
        if fans[k] and not (back and k):
            fan(m, half - 1.4, spring, rise - 1.4, y, n, kind, hub, 7)
    if back:
        w = half - 1.0
        pts = m.arch_points(w, 0, kind, n, rise - 1)[1:-1]
        o, sp = door, 7.5
        y = y0 + 0.2
        for flip, dy in ((False, -0.6), (True, 0.4)):  # the wall under the fan
            d = m.arch_points(o, sp, "round", 8)
            v = [(x, y + dy, z) for x, z in d] + [(-w, y + dy, 0), (-w, y + dy, spring), (0, y + dy, spring), (w, y + dy, spring), (w, y + dy, 0)]
            a, mid = len(d), len(d) // 2
            fs = [(a, i, i + 1) if i == 0 else (a + 1, i, i + 1) for i in range(mid)] + [(a + 3, i, i + 1) for i in range(mid, a - 1)] + [(a + 1, a, 1), (a + 1, mid, a + 2), (a + 2, mid, a + 3), (a + 3, a - 2, a + 4), (a + 4, a - 2, a - 1)]
            m.mesh(IVORY, v, [q[::-1] for q in fs] if not flip else fs)
            arch_strip(m, TRIM, (0, y + dy, 0), o, sp, [(0, -0.5), (0, 0.4), (0.9, 0.45), (1.1, 0)], 0 if not flip else 180, n=8)
        fan(m, w, spring, rise - 1, y, n, kind, hub, 9)
        solid(m, (0, y, (spring + sp + o) / 2), (w * 2, 1.4, spring - sp - o)) if spring > sp + o else None
        for s in (-1, 1):
            solid(m, (s * (w + o) / 2, y, spring / 2), (w - o, 1.4, spring))
        solid(m, (0, y, spring + rise * 0.4), (w * 1.6, 1.0, rise * 0.8))
    if crest:
        z = spring + rise
        m.box(BRASS, (0, 0, z + 0.35), (0.5, deep - 2, 0.5), skip="dfb", ao=False)
        for i in range(bays * 2 + 1):
            y = -y0 + 2 * y0 * i / (bays * 2)
            m.lathe(BRASS, [(0.3, 0.4), (0.42, 0.8), (0.12, 1.1), (0, 2.2 if i % 2 == 0 else 1.6)], (0, y, z), 4, smooth=40, ao=False)
    return half, rise, ys


def hall_far(f, wide, deep, high, spring, bays, kind="round", rise=None, glass="#8fc0bd", back=False, n=6):
    x0, y0 = wide / 2 - 1.5, deep / 2 - 0.8
    half, rise = x0 - 0.2, high - spring - 1.6 if rise is None else rise
    pts = f.arch_points(half, 0, kind, n, rise)[1:-1]
    ys = [-y0 + 2 * y0 * i / bays for i in range(bays + 1)]
    rows = []
    for y in ys:
        rows += [[(x, y - 0.8, spring + z) for x, z in pts], [(x, y + 0.8, spring + z) for x, z in pts]]
    look = lambda i, j: "#e8dcc4" if i % 2 == 0 else glass
    skin(f, rows, look, smooth=60)
    skin(f, rows, look, smooth=60, flip=True)
    for s in (-1, 1):
        for y in ys:
            f.box(STONE, (s * x0, y, spring / 2), (2.6, 2.6, spring), skip="td")
        slab(f, TRIM, *sorted((s * (x0 - 0.7), s * (x0 + 1.6))), -y0 - 1, y0 + 1, spring - 1.6, spring + 0.6, skip="")
        slab(f, "GlassBelow", *sorted((s * (x0 - 0.3), s * (x0 + 0.3))), -y0, y0, 0, spring - 1.4, skip="tdfb")
        for y in (-y0, y0):
            f.lathe(IVORY, [(1.9, 0), (1.6, 5), (0.7, 8), (0, 13)], (s * x0, y, spring), 4)
    if back:
        k = len(pts)
        for flip in (0, 1):
            v = [(x, y0 + (0.2 if flip else -0.2), spring + z) for x, z in pts] + [(half, y0, 0), (-half, y0, 0)]
            f.tint(f.mesh("Paint", v, [tuple(range(k + 2))[::1 if flip else -1]]), lambda p: "#8fc0bd" if p.z > spring - 1 else "#d8ccb4")


def show(name, parts, cameras, people=(), floor=False, size=(960, 600), samples=48):
    """A preview of saved models with free frames: parts [(model, matrix), ...]."""
    if not PREVIEW:
        return
    import gtlib
    scene = bpy.data.scenes.new("show")
    if bpy.context.window:
        bpy.context.window.scene = scene
    scene.world = bpy.data.worlds.new("day")
    gtlib._stage_into(scene, floor)
    _daylight(scene.world)
    halo_look()
    for model, matrix in parts:
        gtlib._part_into(scene, load(model), matrix)
    for p in people:
        gtlib._person_into(scene, p)
    gtlib._shoot_into(scene, name, cameras, size, samples)
    for o in list(scene.collection.objects):
        bpy.data.objects.remove(o)


def _daylight(world):
    """The sky stays blue for the eye, the light of its shadows is paler: what stands high in the air is judged by its own colour."""
    t = world.node_tree
    b, out = t.nodes["Background"], next(n for n in t.nodes if n.type == "OUTPUT_WORLD")
    pale, path, choose = t.nodes.new("ShaderNodeBackground"), t.nodes.new("ShaderNodeLightPath"), t.nodes.new("ShaderNodeMixShader")
    pale.inputs[0].default_value, pale.inputs[1].default_value = (0.8, 0.86, 1.0, 1), 0.85
    t.links.new(path.outputs["Is Camera Ray"], choose.inputs[0])
    t.links.new(pale.outputs[0], choose.inputs[1])
    t.links.new(b.outputs[0], choose.inputs[2])
    t.links.new(choose.outputs[0], out.inputs[0])


def halo_look():
    """A see-through glow for the material Halo in previews (the game gives it its own look)."""
    import gtlib
    for lamp in ("LampLit", "GlowTeal"):
        gtlib._look(lamp).node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 0.0
        n = gtlib._look(lamp).node_tree
        p = n.nodes["Principled BSDF"]
        n.links.new(p.inputs["Base Color"].links[0].from_socket, p.inputs["Emission Color"])
        p.inputs["Emission Strength"].default_value = 1.3
    if bpy.data.materials.get("pv_Halo"):
        return
    mat = bpy.data.materials.new("pv_Halo")
    mat.use_nodes = True
    t = mat.node_tree
    for n in list(t.nodes):
        t.nodes.remove(n)
    out, add, clear, glow, vc = (t.nodes.new("ShaderNode" + k) for k in ("OutputMaterial", "AddShader", "BsdfTransparent", "Emission", "VertexColor"))
    vc.layer_name = "gt"
    glow.inputs[1].default_value = 0.3
    t.links.new(vc.outputs[0], glow.inputs[0])
    t.links.new(clear.outputs[0], add.inputs[0])
    t.links.new(glow.outputs[0], add.inputs[1])
    t.links.new(add.outputs[0], out.inputs[0])


def main(makers, sheets=()):
    """Runs the makers that were asked for by name on the command line, then the sheets that look at saved models."""
    for name, make in makers.items():
        if wanted(name):
            reset()
            make()
    names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for name, make in dict(sheets).items():
        if name in names:
            reset()
            make()
