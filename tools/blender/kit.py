"""kit: the architecture that all of Gravity Town shares (board 03-KIT and the Institute kit GI-03): ivory columns with bands of
brass, pointed and round arches with deep mouldings, balustrades with lamp posts, planters, cypresses, hanging green, teal banners
with the orbit of the city, ribbed domes, windows. Every maker draws into a gtlib.Model. Axes: x right, y back, z up; the front of
a thing looks along -y. Colours of the canon: ivory stone, brass, teal; glass and roofs are teal, never turquoise."""
import math
import random
from gtlib import *

BRASS, IVORY, TRIM, ASHLAR = "BrassMetal", "Ivory", "WhiteStone", "WhiteAshlar"
TEAL, TEAL_DARK, TEAL_LIGHT, CREAM = "#1f6a70", "#154d54", "#3f9aa0", "#f3ead6"
FRESH = ("#8dbb5c", "#7cae52", "#9cc56a", "#6fa04b")
DEEP = ("#6d9c54", "#5f8f4d", "#7aa65d", "#558146")
ROSE = ("#f3b3bd", "#eda1b0", "#f7c6c9", "#e58fa2")
LILAC = ("#c9a4e0", "#b98dd6", "#d8b9ea", "#a87bc8")
CYPRESS = ("#5d8a56", "#50794b", "#6b9a60", "#456d43")


def turn(x, y, yaw):
    a = math.radians(yaw)
    return x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)


def place(at, yaw=0):
    return Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Z")


def group(m, matrix, make, *args, **kw):
    """Draws something at the origin with `make(m, ...)` and moves all that it added."""
    first = len(m.objects)
    out = make(m, *args, **kw)
    for o in m.objects[first:]:
        o.data.transform(matrix)
    return out


# --- stone --------------------------------------------------------------------------------------------------------------------

def column(m, x, y, base, top, r=0.95, sides=14, bands=True, stone="IvoryStone"):
    """A round column: square plinth, torus, slim shaft with brass bands, a capital that flares."""
    h = top - base
    m.box(TRIM, (x, y, base + r * 0.45), (r * 2.9, r * 2.9, r * 0.9), bevel=r * 0.12, skip="d")
    b = r * 0.9
    m.lathe(stone, [(r * 1.36, b), (r * 1.4, b + r * 0.16), (r * 1.34, b + r * 0.34), (r * 1.12, b + r * 0.42), (r * 1.16, b + r * 0.6), (r * 1.04, b + r * 0.72), (r, b + r * 1.1), (r * 0.88, h - r * 2.6), (r * 0.9, h - r * 2.3),
                    (r * 0.96, h - r * 1.8), (r * 1.14, h - r * 1.3), (r * 1.46, h - r * 0.8), (r * 1.56, h - r * 0.7)], (x, y, base), sides, smooth=50)
    m.box(TRIM, (x, y, top - r * 0.35), (r * 3.2, r * 3.2, r * 0.7), bevel=r * 0.1)
    if bands:
        for z in (b + r * 1.35, h - r * 2.75):
            m.lathe(BRASS, [(r * 0.86, z - r * 0.2), (r * 1.1, z - r * 0.14), (r * 1.1, z + r * 0.14), (r * 0.86, z + r * 0.2)], (x, y, base), sides, smooth=50, ao=False)


def arch(m, at, width, height, half, spring, depth, kind="round", yaw=0, n=14, rise=None, wall=ASHLAR, mould=0.7, brass=True, back=True):
    """A wall with one arched opening, a moulding around it on both faces, a keystone and a thin line of brass."""
    m.arch_wall(wall, at, width, height, half, spring, depth, kind, yaw, n, rise)
    d = depth / 2
    for side in ((1, -1) if back else (1,)):
        t = yaw if side > 0 else yaw + 180
        m.sweep_arch(TRIM, at, half, spring, [(-0.02, d - 0.1), (-0.02, d + 0.32 * mould), (0.5 * mould, d + 0.42 * mould), (mould * 1.1, d + 0.3 * mould), (mould * 1.25, d - 0.1)], kind, t, n, rise, caps=False)
        if brass:
            m.sweep_arch(BRASS, at, half + mould * 1.42, spring, [(0, d - 0.05), (0, d + 0.1), (0.16, d + 0.1), (0.16, d - 0.05)], kind, t, n, rise, caps=False, ao=False)
        if rise is None:
            rise_ = half if kind == "round" else half * 1.55
        else:
            rise_ = rise
        x, y = turn(0, -(d + 0.34 * mould), t)
        m.box(TRIM, (at[0] + x, at[1] + y, at[2] + spring + rise_ + mould * 0.55), (mould * 1.05, mould * 0.7, mould * 1.9), t, bevel=0.08)


def cornice(m, points, closed=True, size=1.0, material=TRIM, brass=True):
    """A moulded band along a line that runs counter-clockwise around a building (seen from above). Its top is flat."""
    s = size
    sec = [(0, 0), (0.22 * s, 0.0), (0.3 * s, 0.22 * s), (0.62 * s, 0.42 * s), (0.7 * s, 0.7 * s), (0.95 * s, 0.78 * s), (0.95 * s, 1.0 * s), (0, 1.0 * s)]
    m.sweep(material, points, sec, closed, smooth=20)
    if brass:
        m.sweep(BRASS, [(p[0], p[1], p[2] - 0.32 * s) for p in points], [(0, 0), (0.12 * s, 0), (0.12 * s, 0.14 * s), (0, 0.14 * s)], closed, ao=False)


def balustrade(m, points, closed=False, style="brass", high=3.3, every=9.0, lamps=True, planters=False, seed=1):
    """A railing along a line on a floor. 'brass': stone posts with a warm lamp let into them and two slim rails (GI-G); 'stone':
    turned ivory balusters under a stone rail (the squares of the city)."""
    p = [Vector(q) for q in points]
    if closed:
        p.append(p[0])
    for a, b in zip(p, p[1:]):
        length = (b - a).length
        n = max(1, round(length / every))
        yaw = math.degrees(math.atan2(b.y - a.y, b.x - a.x))
        d = (b - a) / length
        for i in range(n):
            q, r = a + d * length * i / n, a + d * length * (i + 1) / n
            _post(m, q, yaw, high, lamps)
            c, w = (q + r) / 2, (r - q).length - 1.3
            if style == "brass":
                for z, t in ((high * 0.93, 0.15), (high * 0.5, 0.08), (high * 0.2, 0.08)):
                    m.cylinder(BRASS, q + d * 0.6 + Vector((0, 0, z)), r - d * 0.6 + Vector((0, 0, z)), t, sides=6, caps=False, ao=False)
                k = max(1, round(w / 3))
                for j in range(1, k):
                    s = q + d * (0.65 + w * j / k)
                    m.cylinder(BRASS, s, s + Vector((0, 0, high * 0.93)), 0.07, sides=5, caps=False, ao=False)
            else:
                m.box(TRIM, (c.x, c.y, c.z + 0.2 + (r.z - q.z) * 0), (w + 0.3, 0.9, 0.4), yaw, skip="d")
                m.box(TRIM, (c.x, c.y, c.z + high - 0.25), (w + 0.3, 1.0, 0.5), yaw, bevel=0.1)
                k = max(2, round(w / 1.15))
                for j in range(k):
                    s = q + d * (0.65 + w * (j + 0.5) / k)
                    h = high - 0.9
                    m.lathe("IvoryStone", [(0.3, 0.4), (0.3, 0.55), (0.17, 0.7), (0.33, 0.4 + h * 0.38), (0.15, 0.4 + h * 0.75), (0.27, 0.4 + h * 0.93), (0.27, 0.4 + h)], s, 7, smooth=60)
    if not closed:
        _post(m, p[-1], yaw, high, lamps)


def _post(m, at, yaw, high, lamp):
    m.box(TRIM, (at.x, at.y, at.z + 0.25), (1.55, 1.55, 0.5), yaw, skip="d")
    m.box("IvoryStone", (at.x, at.y, at.z + high * 0.5 + 0.1), (1.25, 1.25, high - 0.4), yaw, bevel=0.08, skip="td")
    m.box(TRIM, (at.x, at.y, at.z + high + 0.15), (1.7, 1.7, 0.42), yaw, bevel=0.12)
    if lamp:
        for side in (0, 180):
            x, y = turn(0, -0.64, yaw + side)
            m.box("LampLit", (at.x + x, at.y + y, at.z + high * 0.52), (0.42, 0.06, high * 0.42), yaw + side, ao=False, skip="b")


def lantern(m, at, high=9.0, yaw=0):
    """A lamp post: brass on a stone foot, a glass lantern with a little teal roof."""
    x, y, z = at
    m.box(TRIM, (x, y, z + 0.4), (1.5, 1.5, 0.8), yaw, bevel=0.14, skip="d")
    m.lathe("CopperMetal", [(0.42, 0.8), (0.44, 1.2), (0.24, 1.5), (0.17, 2.2), (0.13, high - 2.6), (0.3, high - 2.4), (0.12, high - 2.2)], (x, y, z), 8, smooth=50)
    m.lathe("LampLit", [(0.36, high - 2.1), (0.5, high - 0.6)], (x, y, z), 6, smooth=20, ao=False)
    m.lathe(BRASS, [(0.2, high - 2.2), (0.46, high - 2.14), (0.42, high - 2.0)], (x, y, z), 6, smooth=20, ao=False)
    for i in range(6):
        a = math.radians(i * 60)
        c, s = math.cos(a), math.sin(a)
        m.cylinder(BRASS, (x + c * 0.4, y + s * 0.4, z + high - 2.1), (x + c * 0.55, y + s * 0.55, z + high - 0.55), 0.05, sides=4, caps=False, ao=False)
    m.lathe("EnamelTeal", [(0.72, high - 0.6), (0.66, high - 0.45), (0.3, high - 0.05), (0.1, high + 0.15), (0.13, high + 0.35), (0, high + 0.6)], (x, y, z), 6, smooth=20)


def stairs(m, at, width, rise, run, steps, yaw=0, cheeks=True, stone=TRIM):
    """A flight that climbs away from the front (towards +y before `yaw`), from its foot at `at`."""
    first = len(m.objects)
    for i in range(steps):
        z, y = rise * i / steps, run * i / steps
        m.box(stone, (0, y + run / steps / 2 + 0.04, z + rise / steps / 2), (width, run / steps + 0.08, rise / steps), skip="db")
    if cheeks:
        for s in (-1, 1):
            x = s * (width / 2 + 0.9)
            v = [(x - 0.9, 0, 0), (x + 0.9, 0, 0), (x + 0.9, run, 0), (x - 0.9, run, 0), (x - 0.9, 0, 1.6), (x + 0.9, 0, 1.6), (x + 0.9, run, rise + 1.6), (x - 0.9, run, rise + 1.6)]
            m.mesh("IvoryStone", v, [(0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7)])
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))


def dome(m, at, r, rise=None, ribs=12, material="RoofTeal", rings=8, drum=0.0, finial=True, segments=None):
    """A ribbed dome with a base moulding, ribs of brass and a finial. drum: height of the round wall under it."""
    x, y, z = at
    rise = r if rise is None else rise
    if drum:
        m.lathe("IvoryStone", [(r * 0.97, 0), (r * 0.97, drum)], at, ribs * 2, smooth=50)
    m.lathe(TRIM, [(r * 0.97, drum - 0.05 * r), (r * 1.08, drum), (r * 1.1, drum + 0.06 * r), (r * 1.0, drum + 0.1 * r)], at, ribs * 2, smooth=30)
    line = [(r * math.cos(i / rings * math.pi / 2), drum + 0.08 * r + rise * math.sin(i / rings * math.pi / 2)) for i in range(rings + 1)]
    line[-1] = (0, line[-1][1])
    m.lathe(material, line, at, segments or ribs * 2, smooth=80)
    for i in range(ribs):
        a = 2 * math.pi * i / ribs
        c, s = math.cos(a), math.sin(a)
        pts = [(x + c * q * 1.008, y + s * q * 1.008, z + h) for q, h in line[:-1]]
        t = max(0.08, r * 0.028)
        m.sweep(BRASS, pts, [(-t, 0), (t, 0), (t, t * 1.3), (-t, t * 1.3)], up=(c, s, 0.4), caps=False, ao=False)
    if finial:
        top, q = line[-1][1], max(0.25, r * 0.09)
        m.lathe(BRASS, [(q * 1.6, top - q * 0.4), (q * 1.3, top + q * 0.5), (q * 0.5, top + q), (q * 0.45, top + q * 1.8), (q * 1.1, top + q * 2.5), (q * 1.1, top + q * 3.1), (q * 0.3, top + q * 3.8), (0, top + q * 6.5)], at, 10, smooth=50, ao=False)


# --- openings ------------------------------------------------------------------------------------------------------------------

def pane(m, corners, top="#8fcfd2", bottom="#235d69"):
    """Glass that shows the sky: a painted sheet, light above and deep teal below. corners: counter-clockwise from the outside."""
    zs = [c[2] for c in corners]
    lo, hi = min(zs), max(zs)
    a, b = rgb(bottom), rgb(top)
    o = m.mesh("Paint", corners, [tuple(range(len(corners)))], ao=False)
    return m.tint(o, lambda p: tuple(a[i] + (b[i] - a[i]) * ((p.z - lo) / max(0.01, hi - lo)) ** 1.4 for i in range(3)))


def window(m, at, half, spring, kind="round", yaw=0, rise=None, bars=2, cross=2, sill=True, hood=True, lit=False, n=8):
    """An arched window on the face of a wall (at: the middle of its foot): stone frame, brass bars, teal glass."""
    first = len(m.objects)
    pts = m.arch_points(half, spring, kind, n, rise)
    if lit:
        m.mesh("WindowLit_B", [(x, -0.06, z) for x, z in pts], [tuple(range(len(pts)))], ao=False)
    else:
        pane(m, [(x, -0.06, z) for x, z in pts])
    m.sweep_arch(TRIM, (0, 0, 0), half, spring, [(0, -0.1), (0, 0.3), (0.12, 0.42), (0.42, 0.38), (0.5, 0)], kind, 0, n, rise, caps=False)
    top = max(z for _, z in pts)
    for i in range(1, bars):
        x = -half + 2 * half * i / bars
        up = top if kind != "round" else spring + math.sqrt(max(0, half * half - x * x)) * (1 if rise is None else rise / half)
        if kind != "round":
            up = spring + (top - spring) * (1 - abs(x) / half)
        m.box(BRASS, (x, -0.14, up / 2), (0.13, 0.12, up), skip="btd", ao=False)
    for i in range(1, cross + 1):
        z = spring * i / cross
        m.box(BRASS, (0, -0.14, z), (half * 2, 0.12, 0.13), skip="blr", ao=False)
    if sill:
        m.box(TRIM, (0, -0.35, -0.2), (half * 2 + 1.5, 0.8, 0.42), bevel=0.08, skip="b")
    if hood:
        m.box(TRIM, (0, -0.32, top + 0.42), (0.5, 0.5, 0.95), bevel=0.06, skip="b")
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))


def awning(m, at, width, out=3.2, drop=1.5, yaw=0, canvas="CanvasStripeTeal", scallops=True):
    """A striped awning over a shop: at is the middle of its upper edge on the wall."""
    first = len(m.objects)
    w = width / 2
    k = max(4, round(width / 1.6))
    v = [(-w, 0, 0), (w, 0, 0), (w, -out, -drop), (-w, -out, -drop)]
    o = m.mesh(canvas, v, [(3, 2, 1, 0)], uv="own", ao=False)
    uv = o.data.uv_layers.new(name="UVMap")
    for loop in o.data.loops:
        p = o.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = (p.x / 4, p.y / 4)
    lip = 0.75
    verts, faces = [], []
    for i in range(k):
        a, b = -w + width * i / k, -w + width * (i + 1) / k
        q = len(verts)
        verts += [(a, -out, -drop), (b, -out, -drop), (b, -out, -drop - lip * 0.55), ((a + b) / 2, -out, -drop - lip), (a, -out, -drop - lip * 0.55)]
        faces += [(q, q + 4, q + 3, q + 2, q + 1), (q + 1, q + 2, q + 3, q + 4, q)]
    o = m.mesh(canvas, verts, faces, uv="own", ao=False)
    uv = o.data.uv_layers.new(name="UVMap")
    for loop in o.data.loops:
        p = o.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = (p.x / 4, p.z / 4)
    m.mesh(canvas, v, [(0, 1, 2, 3)], ao=False)
    m.cylinder(BRASS, (-w, -out, -drop), (w, -out, -drop), 0.09, sides=5, ao=False)
    for s in (-1, 1):
        m.cylinder(BRASS, (s * (w - 0.2), 0, -drop - 0.7), (s * (w - 0.2), -out, -drop), 0.07, sides=5, caps=False, ao=False)
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))


# --- the sign of the city -------------------------------------------------------------------------------------------------------

def emblem(m, at, r, yaw=0, tilt=0, material=BRASS, thick=None, flat=False):
    """The orbit of Gravity Town: a ball, two crossed orbits with a small moon on each. Upright, looking along -y; flat: lying."""
    first = len(m.objects)
    t = thick or r * 0.055
    sec = [(-t, -t), (t, -t), (t, t), (-t, t)]
    m.ball(material, (0, 0, 0), r * 0.24, 14, 8, (1, 0.5, 1), ao=False)
    for turn_, squash in ((35, 0.42), (-50, 0.42)):
        o = m.ring(material, (0, 0, 0), r * 0.92, sec, (0, -1, 0), 36, scale=(1, 1), smooth=20, ao=False)
        o.data.transform(Matrix.Rotation(math.radians(turn_), 4, "Y") @ Matrix.Diagonal((1, 1, squash, 1)))
        a = math.radians(turn_)
        m.ball(material, (math.cos(a) * r * 0.92, 0, -math.sin(a) * r * 0.92), r * 0.1, 8, 6, (1, 0.7, 1), ao=False)
    o = m.ring(material, (0, 0, 0), r, sec, (0, -1, 0), 40, smooth=20, ao=False)
    q = place(at, yaw) @ (Matrix.Rotation(math.radians(-90), 4, "X") if flat else Matrix.Rotation(math.radians(tilt), 4, "X"))
    for o in m.objects[first:]:
        o.data.transform(q)


def banner(m, at, width, high, yaw=0, colour=TEAL, off=0.5, wave=0.25, bar=True):
    """A teal banner with a golden hem and the orbit, ending in a point; at: the middle of its bar, on the wall."""
    first = len(m.objects)
    w, n = width / 2, 8
    dark, light = rgb(TEAL_DARK if colour == TEAL else colour), rgb(colour)
    for hem, inset, y in ((BRASS, 0, 0.0), ("Paint", width * 0.055, -0.05)):
        verts, faces = [], []
        for i in range(n + 1):
            z = -high * 0.86 * i / n
            d = -off + y - wave * math.sin(i / n * math.pi * 1.6) * (i / n)
            verts += [(-w + inset, d, z), (w - inset, d, z)]
            if i:
                q = i * 2
                faces.append((q, q + 1, q - 1, q - 2))
        d = -off + y - wave * math.sin(math.pi * 1.6)
        verts.append((0, d, -high + inset * 1.6))
        faces.append((n * 2, len(verts) - 1, n * 2 + 1))
        o = m.mesh(hem, verts, faces, smooth=60, ao=False)
        if hem == "Paint":
            m.tint(o, lambda p: tuple(dark[i] + (light[i] - dark[i]) * min(1, max(0, 1 + p.z / high * 0.7)) for i in range(3)))
        b = m.mesh(hem, verts, [f[::-1] for f in faces], smooth=60, ao=False)
        if hem == "Paint":
            b.data.transform(Matrix.Translation((0, 0.08, 0)))
            m.tint(b, lambda p: tuple(dark[i] * 0.85 for i in range(3)))
    emblem(m, (0, -off - 0.16 - wave * 0.5, -high * 0.4), width * 0.33, thick=width * 0.018)
    if bar:
        m.cylinder(BRASS, (-w - 0.5, -off, 0.1), (w + 0.5, -off, 0.1), 0.16, sides=8, ao=False)
        for s in (-1, 1):
            m.ball(BRASS, (s * (w + 0.6), -off, 0.1), 0.3, 8, 6, ao=False)
            m.cylinder(BRASS, (s * w * 0.7, 0, 0.1), (s * w * 0.7, -off, 0.1), 0.12, sides=6, caps=False, ao=False)
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))


# --- green ------------------------------------------------------------------------------------------------------------------------

def crown(m, at, radii, count, size, palette=FRESH, core=0.8, seed=1, flowers=None, flower_size=0.4):
    """Sprays of leaves all around an egg, over a dark core: a crown, a hedge, a bush. flowers: '#rrggbb' or a list of them."""
    rnd = random.Random(seed)
    at = Vector(at)
    if core:
        c = tuple(v * 0.5 for v in rgb(palette[1]))
        o = m.ball("Paint", at, 1, 9, 6, (radii[0] * core * 0.84, radii[1] * core * 0.84, radii[2] * core * 0.84), ao=False)
        m.tint(o, lambda p: c)
    cards = []
    for i in range(count):
        z = 1 - 2 * (i + 0.5) / count
        h, g, k = math.sqrt(max(0, 1 - z * z)), i * 2.39996 + rnd.uniform(-0.35, 0.35), rnd.uniform(0.78, 1.04)
        d = Vector((math.cos(g) * h, math.sin(g) * h, z))
        face = (d + Vector((rnd.uniform(-0.7, 0.7), rnd.uniform(-0.7, 0.7), rnd.uniform(-0.5, 0.7)))).normalized()
        a = face.orthogonal().normalized()
        a.rotate(Matrix.Rotation(rnd.uniform(0, 6.283), 3, face))
        s, shade = size * rnd.uniform(0.85, 1.2), 0.62 + 0.38 * min(1, (z + 1) * 0.62)
        cards.append((0, at + Vector((d.x * radii[0] * k, d.y * radii[1] * k, d.z * radii[2] * k)), a, face.cross(a), s, s, d + Vector((0, 0, 0.35)), palette[i % len(palette)], shade * 0.94, shade))
    if flowers:
        tones = [flowers] if isinstance(flowers, str) else flowers
        for i in range(max(4, count // 2)):
            g, z = i * 2.39996 + rnd.uniform(0, 0.8), rnd.uniform(-0.1, 0.95)
            h = math.sqrt(1 - z * z)
            d = Vector((math.cos(g) * h, math.sin(g) * h, z))
            a = d.orthogonal().normalized()
            cards.append((3, at + Vector((d.x * radii[0], d.y * radii[1], d.z * radii[2])) * 1.05, a, d.cross(a), flower_size, flower_size, d + Vector((0, 0, 0.3)), tones[i % len(tones)], 0.9, 1))
    return m.cards(cards)


def vines(m, a, b, drop=5.0, wide=2.2, every=2.6, yaw=0, off=0.25, seed=3, palette=DEEP, flowers=None):
    """Green that hangs over an edge from a to b, seen from the side `yaw` looks to (0: along -y). Uneven lengths."""
    rnd = random.Random(seed)
    a, b = Vector(a), Vector(b)
    n = max(1, round((b - a).length / every))
    r, f = Vector((*turn(1, 0, yaw), 0)), Vector((*turn(0, -1, yaw), 0))
    cards = []
    for i in range(n):
        p = a.lerp(b, (i + 0.5) / n)
        for layer in range(2):
            long_ = drop * rnd.uniform(0.55, 1.15) * (1 if layer == 0 else 0.6)
            half = wide * 0.62 * (1 if layer == 0 else 0.8)
            q = p + r * rnd.uniform(-0.5, 0.5) + f * (off + layer * 0.35)
            col = palette[rnd.randrange(4)] if layer == 0 else FRESH[rnd.randrange(4)]
            z = 0.5
            while long_ > half * 3:
                part = half * 1.5
                cards.append((1, q + Vector((0, 0, z - part / 2)), r, (0, 0, 1), half, part / 2, f + Vector((0, 0, 0.45)), col, 0.84, 0.95, 0.06, 0.5))
                z -= part * 0.94
                long_ -= part * 0.94
            cards.append((1, q + Vector((0, 0, z - long_ / 2)), r, (0, 0, 1), half, long_ / 2, f + Vector((0, 0, 0.45)), col, 0.78, 0.96, 0.02, 1))
        if flowers and rnd.random() < 0.8:
            cards.append((3, p + f * (off + 0.6) + Vector((rnd.uniform(-0.6, 0.6) * r.x, rnd.uniform(-0.6, 0.6) * r.y, rnd.uniform(-drop * 0.5, 0.3))), r, (0, 0, 1), 0.7, 0.7, f + Vector((0, 0, 0.3)), flowers, 0.9, 1))
    return m.cards(cards)


def trunk(m, at, tall, r, spread, branches=5, seed=1, material="WoodDark"):
    """A stem with roots and branches; returns where the branches end."""
    rnd = random.Random(seed)
    x, y, z = at
    lx, ly = rnd.uniform(-0.07, 0.07) * tall, rnd.uniform(-0.07, 0.07) * tall
    m.lathe(material, [(r * 1.9, -0.3), (r * 1.25, tall * 0.05), (r, tall * 0.14), (r * 0.86, tall * 0.4)], at, 9, smooth=60)
    top = Vector((x + lx, y + ly, z + tall * 0.8))
    m.cylinder(material, (x, y, z + tall * 0.4), top, r * 0.86, r * 0.5, 9, False, smooth=60)
    ends = []
    for i in range(branches):
        g, h = i * 6.283 / branches + rnd.uniform(-0.4, 0.4), 0.55 + 0.25 * i / branches
        a = Vector((x + lx * h, y + ly * h, z + tall * h))
        b = a + Vector((math.cos(g) * spread * 0.55, math.sin(g) * spread * 0.55, tall * 0.2))
        c = a + Vector((math.cos(g) * spread, math.sin(g) * spread, tall * 0.34))
        m.cylinder(material, a, b, r * 0.45, r * 0.3, 6, False, smooth=60)
        m.cylinder(material, b, c, r * 0.3, r * 0.12, 6, False, smooth=60)
        ends.append(c)
    return top, ends


def cypress(m, at, high=14.0, wide=1.7, seed=1, count=54):
    """The slim dark cypress of all the boards."""
    rnd = random.Random(seed)
    x, y, z = at
    m.cylinder("WoodDark", (x, y, z - 0.2), (x, y, z + high * 0.16), 0.34, 0.28, 7, False)
    o = m.lathe("Paint", [(0.2, high * 0.07), (wide * 0.72, high * 0.17), (wide * 0.8, high * 0.36), (wide * 0.58, high * 0.62), (wide * 0.25, high * 0.86), (0, high * 0.97)], at, 9, smooth=80, ao=False)
    m.tint(o, lambda p: tuple(v * (0.42 + 0.16 * (p.z - z) / high) for v in rgb(CYPRESS[1])))
    cards = []
    for i in range(count):
        t = (i + 0.5) / count
        h = 0.09 + 0.88 * t
        r = wide * (math.sin(math.pi * min(1, h * 1.02) ** 0.62) ** 0.72) * 0.98
        g = i * 2.39996 + rnd.uniform(-0.3, 0.3)
        d = Vector((math.cos(g), math.sin(g), 0))
        s = (0.95 + 0.4 * (1 - t)) * wide / 1.7
        side = Vector((-d.y, d.x, 0))
        up = (Vector((0, 0, 1)) + d * rnd.uniform(-0.15, 0.25)).normalized()
        cards.append((0, Vector((x, y, z + high * h)) + d * r * rnd.uniform(0.82, 1.0), (side + d * rnd.uniform(-0.4, 0.4)).normalized(), up, s, s * 1.5, d + Vector((0, 0, 0.45)), CYPRESS[i % 4], 0.72 + 0.12 * t, 0.86 + 0.14 * t))
    return m.cards(cards)


def planter(m, at, wide=3.0, deep=3.0, high=1.9, flowers="#f3b3bd", yaw=0, green=True, seed=1, brass=True, hang=False):
    """A stone trough with a moulded rim, a line of brass, and flowers."""
    first = len(m.objects)
    m.box(TRIM, (0, 0, 0.2), (wide + 0.3, deep + 0.3, 0.4), skip="d")
    m.box("IvoryStone", (0, 0, high * 0.5), (wide, deep, high - 0.5), skip="td", bevel=0.06)
    m.box(TRIM, (0, 0, high - 0.2), (wide + 0.45, deep + 0.45, 0.45), bevel=0.1)
    m.box("Paint", (0, 0, high + 0.02), (wide - 0.2, deep - 0.2, 0.08), colour="#4a3a2c", skip="dlrfb", ao=False)
    if brass:
        m.box(BRASS, (0, 0, high * 0.62), (wide + 0.1, deep + 0.1, 0.12), skip="td", ao=False)
    if green:
        n = max(1, round(max(wide, deep) / 2.4))
        for i in range(n):
            t = (i + 0.5) / n - 0.5
            c = (wide * t if wide >= deep else 0, 0 if wide >= deep else deep * t, high + 0.55)
            s = min(wide, deep, 3.2) * 0.5
            crown(m, c, (max(s, wide / n * 0.55) if wide >= deep else s, s if wide >= deep else max(s, deep / n * 0.55), s * 0.85), 16, 0.95, FRESH if (seed + i) % 2 else DEEP, seed=seed + i, flowers=flowers, flower_size=0.42)
    if hang:
        vines(m, (-wide / 2, -deep / 2 - 0.2, high), (wide / 2, -deep / 2 - 0.2, high), high * 1.1, 1.8, 1.7, seed=seed)
    for o in m.objects[first:]:
        o.data.transform(place(at, yaw))
