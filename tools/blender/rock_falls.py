"""The waterfalls of the boards (01 MASTER, 02 VIEWS): bright blue-white veils that fall free into the clouds. `blend.sh rock_falls`.

A fall is made of ribbons: a see-through sheet (Fall) that splits into strands, each of which narrows and fades away at a height of
its own, foam strands (Mist) before it, and puffs of spray where it ends: nothing is cut off straight, and every border is soft (the
fourth part of a corner's colour says how much one sees of it). UV of every ribbon: u across and v along the water (growing
downwards), one unit for 24 studs in both, so the game can let the picture run by moving v."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from rock import *

FOAM, PALE, BLUE = np.array(rgb("#ffffff")), np.array(rgb("#d9f1f7")), np.array(rgb("#a9dcee"))
UNIT = 24.0
# the way of the water: over the lip and down (y, z)
WAY = [(7.0, 0.3), (3.0, 0.28), (0.8, 0.05), (-1.0, -0.7), (-2.6, -2.4), (-3.9, -6.0), (-4.9, -13.0), (-6.0, -30.0), (-7.2, -70.0), (-8.4, -150.0), (-9.6, -320.0)]


def measure(way):
    d = [0.0]
    for a, b in zip(way, way[1:]):
        d.append(d[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    return d


def along(way, d):
    k = measure(way)
    return float(np.interp(d, k, [p[0] for p in way])), float(np.interp(d, k, [p[1] for p in way]))


def soft(t, q, tail=0.45, head=0.0):
    """How much one sees of a ribbon whose borders are soft: all of its middle, nothing at its sides, less and less at its end."""
    return math.sin(math.pi * q) ** 0.8 * (1 - clamp((t - (1 - tail)) / tail) ** 1.3) * (clamp(t / head) if head else 1)


COARSE = False  # the shape for a long distance: half the rows, no foam


def ribbon(m, material, way, left, right, start, end, rows, colour, off=0.0, arch=0.0, both=False, head=False, cuts=(0, 1), point=True, seen=None):
    """A ribbon along the water from distance `start` to `end`. left(t), right(t): its borders, t from 0 to 1; off: how far before
    the way; arch: how much its middle stands out; cuts: where across it its lines run; seen(t, q): how much one sees of it. It ends
    in a point; head: it begins in one too."""
    verts, uvs, tones, faces = [], [], [], []
    if COARSE:
        if material == "Mist":
            return
        cuts, rows, both = (0, 0.5, 1), max(2, rows // 2), False
    if arch and len(cuts) < 3:
        cuts = (0, 0.5, 1)
    w = len(cuts)
    first = (2 if COARSE else 6) if start < 6 else 0
    ds = [start + (12 - start) * i / first for i in range(first)] if first and end > 20 else []
    begin = 12 if ds else start
    n = rows
    ds += [begin + (end - begin) * (i / n) for i in range(n + 1)]
    for d in ds:
        t = (d - start) / (end - start)
        y, z = along(way, d)
        a, b = left(t), right(t)
        if point and t > 0.999 or head and t < 0.001:
            a = b = (a + b) / 2
        for q in cuts:
            x = a + (b - a) * q
            verts.append((x, y - off * clamp(d / 14) - arch * 4 * q * (1 - q) * clamp(d / 10), z + off * 0.25 * (1 - clamp(d / 14))))
            uvs.append((x / UNIT, d / UNIT))
            tones.append((*np.clip(colour(t, q), 0, 1), clamp(seen(t, q)) if seen else 1.0))
    for i in range(len(ds) - 1):
        for k in range(w - 1):
            a, b = i * w + k, i * w + k + 1
            faces.append((a, a + w, b + w, b))
            if both:
                faces.append((a, b, b + w, a + w))
    o = m.mesh(material, verts, faces, uv="own", smooth=180 if not both else None, ao=False)
    me = o.data
    layer = me.uv_layers.new(name="UVMap")
    ca = me.color_attributes.new("gt", "BYTE_COLOR", "POINT")
    ca.data.foreach_set("color_srgb", np.array(tones, np.float32).reshape(-1))
    for loop in me.loops:
        u, v = uvs[loop.vertex_index]
        layer.uv[loop.index].vector = (u, 1 - v)
    return o


def puff(m, rnd, at, r, tone_=FOAM, flat=0.62, rings=(1.0,)):
    """Spray: a disc that is dense in the middle and nothing at its border."""
    n = 10
    for i, k in enumerate(rings):
        a0 = rnd.uniform(0, 6.28)
        pts = [(at[0], at[1] - i * 0.5, at[2])]
        for j in range(n):
            a = a0 + j / n * 2 * math.pi
            q = r * k * rnd.uniform(0.82, 1.12)
            pts.append((at[0] + math.cos(a) * q, at[1] - i * 0.5, at[2] + math.sin(a) * q * flat))
        o = m.mesh("Mist", pts, [(0, 1 + (j + 1) % n, 1 + j) if False else (0, 1 + j, 1 + (j + 1) % n) for j in range(n)], uv="own", ao=False)
        uv = o.data.uv_layers.new(name="UVMap")
        for loop in o.data.loops:
            p = o.data.vertices[loop.vertex_index].co
            uv.uv[loop.index].vector = (p.x / UNIT, 1 + p.z / UNIT)
        ca = o.data.color_attributes.new("gt", "BYTE_COLOR", "POINT")
        ca.data.foreach_set("color_srgb", np.array([[*tone_, 1.0 if j == 0 else 0.0] for j in range(n + 1)], np.float32).reshape(-1))


def drops(m, rnd, way, x0, half, start, end, count):
    """Water that has come apart: slivers, long and dense above, short and rare below."""
    verts, faces, tones = [], [], []
    for i in range(count):
        t = ((i + rnd.random()) / count) ** 0.8
        d = lerp(start, end, t)
        y, z = along(way, d)
        x = x0 + half * rnd.uniform(-1, 1) * (0.92 + 0.12 * t)
        w, h = rnd.uniform(0.35, 0.85) * (1.15 - 0.55 * t), rnd.uniform(8, 19) * (1.1 - 0.72 * t)
        y -= rnd.uniform(-0.6, 2.6)
        q, lean_ = len(verts), rnd.uniform(-0.03, 0.03) * h
        verts += [(x - lean_, y, z + h), (x - w, y, z + h * 0.15), (x + lean_, y, z - h * 0.8), (x + w, y, z + h * 0.15)]
        faces += [(q, q + 1, q + 2, q + 3)]
        tones += [tuple(lerp(FOAM, np.array(rgb("#bfe3ee")), rnd.random()))] * 4
    o = m.mesh("Mist", verts, faces, uv="own", ao=False)
    uv = o.data.uv_layers.new(name="UVMap")
    for loop in o.data.loops:
        p = o.data.vertices[loop.vertex_index].co
        uv.uv[loop.index].vector = (p.x / UNIT, 1 + p.z / UNIT)
    ca = o.data.color_attributes.new("gt", "BYTE_COLOR", "POINT")
    ca.data.foreach_set("color_srgb", np.array([[*t, 1] for t in tones], np.float32).reshape(-1))


def veil(m, rnd, way, x0, wide, high, strands, foams, spread=1.12, two_sided=True, spray=True, lipfoam=True):
    """One fall. x0: the middle of its lip; high: how far down its longest strand comes."""
    total = float(np.interp(-high, [p[1] for p in way][::-1], measure(way)[::-1]))
    half = wide / 2

    def border(q):  # a line that goes down the fall: q from -1 to 1
        wob, ph = rnd.uniform(0.15, 0.5), rnd.uniform(0, 6)
        return lambda d: x0 + half * q * (1 - 0.06 * clamp(d / 40) + (spread - 0.94) * clamp((d - 40) / total) ** 1.4) + wob * math.sin(d * 0.045 + ph) * clamp(d / 30)

    # the sheet: columns that share their borders above and part further down
    edges = [-1.0]
    for i in range(strands):
        edges.append(edges[-1] + rnd.uniform(0.7, 1.3))
    edges = [2 * (e + 1) / (edges[-1] + 1) - 1 for e in edges]
    lines = [border(e) for e in edges]
    for i in range(strands):
        middle = 1 - abs(edges[i] + edges[i + 1]) / 2
        end = total * clamp(0.6 + 0.42 * middle * rnd.uniform(0.75, 1.05) + rnd.uniform(-0.1, 0.08), 0.5, 1.0)
        part = rnd.uniform(0.34, 0.56)
        a, b = lines[i], lines[i + 1]
        lean_ = rnd.uniform(-0.25, 0.25)

        def side(which, a=a, b=b, end=end, part=part, lean_=lean_):
            def at(t):
                d = t * end
                l, r = a(d), b(d)
                c, h = (l + r) / 2, (r - l) / 2
                k = 1.0 if t < part else 1 - ((t - part) / (1 - part)) ** 1.7
                return c + h * lean_ * 2 * clamp((t - part) / (1 - part)) + which * h * k
            return at
        dark, first, last = rnd.uniform(0.92, 1.0), i == 0, i == strands - 1

        def seen(t, q, part=part, first=first, last=last):  # its outer border is soft from the lip on, one it shares when they part
            gone = 1 - clamp((t - part * 0.9) / 0.3)
            rim = (0.0 if first else gone) if q == 0 else (0.0 if last else gone) if q == 1 else 1.0
            return rim * (1 - clamp((t - part) / (1 - part)) ** 1.5)
        ribbon(m, "Fall", way, side(-1), side(1), 0, end, 6, lambda t, q, dark=dark: lerp(lerp(FOAM, PALE, clamp(t * 6)), BLUE, clamp(t * 1.1)) * dark, both=two_sided, cuts=(0, 0.26, 0.74, 1), seen=seen)
    # foam: narrower strands before it, white above, pale blue below
    for i in range(foams):
        q = -0.94 + 1.88 * (i + rnd.uniform(0.2, 0.8)) / foams
        line = border(q)
        w = half * rnd.uniform(0.07, 0.17) * (1.25 if wide < 18 else 1)
        start = 1.0 if i % 3 != 1 else rnd.uniform(0.05, 0.4) * total
        end = min(total, start + total * rnd.uniform(0.42, 0.8) * (1 - 0.25 * abs(q)))
        off = rnd.uniform(0.5, 1.7)

        def side(which, line=line, w=w, start=start, end=end):
            def at(t):
                body = (0.62 + 0.38 * math.sin(math.pi * clamp(t * 1.25))) if start < 2 else math.sin(math.pi * clamp(t * 0.96 + 0.02)) ** 0.7
                k = 1 if t < 0.55 else 1 - ((t - 0.55) / 0.45) ** 1.5
                return line(start + (end - start) * t) + which * w * body * k
            return at
        ribbon(m, "Mist", way, side(-1), side(1), start, end, 5 if end - start < 130 else 6, lambda t, q: lerp(FOAM, np.array(rgb("#bfe3ee")), clamp(t * 1.15)), off=off, arch=w * 0.35, head=start > 2, seen=lambda t, q, late=start > 2: soft(t, q, 0.5, 0.12 if late else 0))
    if lipfoam:
        n = round(wide / 3.6)
        for i in range(n):  # white where it breaks over the lip: short tongues side by side
            c, w = x0 - half + wide * (i + 0.5) / n, wide / n * rnd.uniform(0.5, 0.62)
            ribbon(m, "Mist", way, lambda t, c=c, w=w: c - w * (1.1 - 0.4 * t), lambda t, c=c, w=w: c + w * (1.1 - 0.4 * t), 5.4, rnd.uniform(15, 24), 3, lambda t, q: FOAM, off=0.3, cuts=(0, 0.5, 1), point=False, seen=lambda t, q: soft(t, q, 0.7))
    if spray:
        drops(m, rnd, way, x0, wide * 0.5 * spread, total * 0.5, total * 1.04, round(26 + wide * 0.7))
    return total


def rush(m, rnd, x0, wide, at, r):
    """Where water hits a ledge: a row of white puffs."""
    n = max(4, round(wide / 5.6))
    for i in range(n):
        x = x0 - wide / 2 + wide * (i + 0.5) / n + rnd.uniform(-0.8, 0.8)
        puff(m, rnd, (x, at[0] - rnd.uniform(0.3, 1.5), at[1] + rnd.uniform(-0.2, 1.0)), r * rnd.uniform(0.95, 1.5), FOAM)


def shelf(m, rnd, wide, y, z, seed):
    """A ledge of rock that breaks a fall."""
    shards = []
    x = -wide * 0.5
    while x < wide * 0.52:
        w = rnd.uniform(3.6, 5.4)
        shards.append(Shard(rnd, (lambda x: lambda h: (x, y + 2.5 + 0.12 * (z - h)))(x), z + rnd.uniform(-0.7, 0.5), z - rnd.uniform(13, 25), w, rnd.uniform(6.5, 8.5), -90 + x * 1.5, 6, (), 0, slant=0.8, hang=-0.5))
        x += w * 1.25
    o = union(shards)
    chisel(o, seed, 0.5)
    carve(o, lambda c, n: n.y > 0.3 and c.y > y + 3, 110, 16.0)
    paint(m, o, ROCK, lambda p, n: tone(p, n, 0.3 + 0.012 * (z - p.z), [], seed) * (0.86 if n.z < 0.5 else 0.95))


FALLS = {
    #             wide at the lip, high, strands, foam strands, seed
    "FallGreat": (34, 260, 7, 11, 3),
    "FallTall": (16, 300, 5, 10, 8),
}


def low(m, rnd, wide, high):
    """A river that drops into a lake: short strands that do not part, a white lip, and foam and mist all along its foot."""
    way = [(5.0, 0.7), (2.0, 0.6), (0.0, 0.3), (-2.2, -0.7), (-4.8, -3.6), (-7.2, -8.0), (-9.3, -13.0), (-10.6, -high)]
    end = measure(way)[-1]
    ribbon(m, "Fall", way, lambda t: -wide / 2 * lerp(1, 1.12, t), lambda t: wide / 2 * lerp(1, 1.12, t), 0, end - 0.01, 6, lambda t, q: lerp(lerp(FOAM, PALE, clamp(t * 4)), BLUE, t * 0.55), point=False, both=True, cuts=(0, 0.1, 0.36, 0.68, 0.9, 1), seen=lambda t, q: 0.0 if q in (0, 1) else 1.0)
    for i in range(9):
        q, w = -0.92 + 1.84 * (i + rnd.uniform(0.2, 0.8)) / 9, rnd.uniform(0.5, 1.15)
        ribbon(m, "Mist", way, lambda t, q=q, w=w: q * wide / 2 * lerp(1, 1.12, t) - w * (1 - 0.35 * t), lambda t, q=q, w=w: q * wide / 2 * lerp(1, 1.12, t) + w * (1 - 0.35 * t), rnd.uniform(0.5, 4.0), end * rnd.uniform(0.8, 1.0), 4, lambda t, q: lerp(FOAM, PALE, t), off=rnd.uniform(0.3, 0.9), cuts=(0, 0.5, 1), seen=lambda t, q: soft(t, q, 0.3, 0.1))
    for r, y, z in ((1.7, -11.0, 0.9), (1.5, -12.3, 0.3)):
        rush(m, rnd, 0, wide * 1.15, (y, -high + z), r)
    # foam that spreads on the water before it
    n = 14
    pts = [(0, -12.0, -high + 0.25)] + [(math.cos(a) * wide * 0.72 * rnd.uniform(0.85, 1.1), -12.0 + math.sin(a) * 5.4 * rnd.uniform(0.85, 1.15), -high + 0.25) for a in (i / n * 2 * math.pi for i in range(n))]
    o = m.mesh("Mist", pts, [(0, 1 + j, 1 + (j + 1) % n) for j in range(n)], uv="own", ao=False)
    uv = o.data.uv_layers.new(name="UVMap")
    for loop in o.data.loops:
        p = o.data.vertices[loop.vertex_index].co
        uv.uv[loop.index].vector = (p.x / UNIT, p.y / UNIT)
    ca = o.data.color_attributes.new("gt", "BYTE_COLOR", "POINT")
    ca.data.foreach_set("color_srgb", np.array([[*FOAM, 0.95 if j == 0 else 0.0] for j in range(n + 1)], np.float32).reshape(-1))


def finish(m, cams, high, again):
    global COARSE
    m.save(ao=0.0, ground=None)
    COARSE = True
    f = Model(m.name)
    again(f)
    f.save(ao=0.0, ground=None, far=True)
    COARSE = False
    assemble(m.name, [(m.name, 0, 0, 0, 0), ("CliffC", 0, 6.5, 0, 0)], cams, people=[(m_x(m), 7, 0.1)], floor=False, size=(960, 600), samples=48)


def m_x(m):
    return 22 if m.name != "FallTall" else 12


if __name__ == "__main__":
    for name, (wide, high, strands, foams, seed) in FALLS.items():
        if wanted(name):
            reset()

            def build(m, wide=wide, high=high, strands=strands, foams=foams, seed=seed):
                veil(m, random.Random(seed), WAY, 0, wide, high, strands, foams, spray=not COARSE)
            m = Model(name)
            build(m)
            finish(m, [((-60, -260, -30), (0, 0, -high * 0.42), 34), ((24, -44, 12), (0, 0, -9), 30)], high, build)
    if wanted("FallTwin"):
        reset()

        def twin(m):
            rnd = random.Random(21)
            veil(m, rnd, WAY, -7.6, 10.8, 220, 4, 6, two_sided=True, spray=not COARSE)
            veil(m, rnd, WAY, 8.4, 9.2, 196, 3, 5, two_sided=True, spray=not COARSE)
        m = Model("FallTwin")
        twin(m)
        finish(m, [((-60, -260, -30), (0, 0, -92), 34)], 220, twin)
    if wanted("FallLow"):
        reset()
        rnd = random.Random(45)
        m = Model("FallLow")
        low(m, rnd, 13, 17.0)
        m.save(ao=0.0, ground=None)
        assemble(m.name, [(m.name, 0, 0, 0, 0)], [((-14, -34, 2), (0, 0, -9), 40)], floor=False, size=(960, 600), samples=32)
    if wanted("FallStep"):
        reset()
        rnd = random.Random(33)
        m = Model("FallStep")
        one = WAY[:5] + [(-3.8, -6.0), (-4.6, -14.0), (-5.2, -33.0)]
        two = [(-3.6, -33.0), (-7.0, -33.3), (-8.4, -34.6), (-9.2, -38.0), (-9.8, -48.0), (-10.2, -79.0)]
        three = [(-8.4, -79.0), (-11.0, -79.3), (-12.4, -80.8), (-13.2, -85.0), (-14.0, -100.0), (-15.0, -190.0)]
        shelf(m, rnd, 24, -4.5, -33.6, 5)
        shelf(m, rnd, 27, -8.8, -79.6, 6)

        def sheet(way, x0, wide, foams, grow=1.06, m=m):
            end = measure(way)[-1]
            ribbon(m, "Fall", way, lambda t: x0 - wide / 2 * lerp(1, grow, t), lambda t: x0 + wide / 2 * lerp(1, grow, t), 0, end - 0.01, 5, lambda t, q: lerp(lerp(FOAM, PALE, clamp(t * 6)), BLUE, t * 0.8), point=False, cuts=(0, 0.1, 0.36, 0.68, 0.9, 1), seen=lambda t, q: 0.0 if q in (0, 1) else 1.0)
            for i in range(foams):
                q = -0.9 + 1.8 * (i + rnd.uniform(0.2, 0.8)) / foams
                w = rnd.uniform(0.7, 1.7)
                ribbon(m, "Mist", way, lambda t, q=q, w=w: x0 + q * wide / 2 * lerp(1, grow, t) - w * (1 - 0.6 * t), lambda t, q=q, w=w: x0 + q * wide / 2 * lerp(1, grow, t) + w * (1 - 0.6 * t), 1.0, end * rnd.uniform(0.7, 1.0), 4, lambda t, q: lerp(FOAM, PALE, t), off=rnd.uniform(0.4, 1.2), cuts=(0, 0.5, 1), seen=lambda t, q: soft(t, q, 0.4))
        sheet(one, 0, 22, 5)
        rush(m, rnd, 0, 23, (-6.2, -32.2), 3.7)
        sheet(two, 0.8, 20, 5)
        rush(m, rnd, 0.8, 22, (-11.0, -78.2), 4.0)
        veil(m, rnd, three, 0, 21, 186, 3, 5, spread=1.2, lipfoam=False)

        def step(f):
            sheet(one, 0, 22, 5, m=f)
            sheet(two, 0.8, 20, 5, m=f)
            veil(f, rnd, three, 0, 21, 186, 3, 5, spread=1.2, lipfoam=False, spray=False)
        finish(m, [((-60, -230, -20), (0, 0, -84), 34), ((30, -60, -18), (0, -4, -44), 30)], 190, step)
