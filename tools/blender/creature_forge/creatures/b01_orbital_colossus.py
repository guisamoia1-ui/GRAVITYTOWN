"""GT_B01_ORBITAL_COLOSSUS: two towers of an old gate that are the legs of a mineral titan, 24 H tall."""
import math

import numpy as np

from ..forge import Chunk, Look, arr, basis, curve, dome, drum, euler, hull, join, lerp, limb, noise, rgb, smoothstep, unit
from ..motion import Clip, both, gait, merge, put

SEED = 101
REACH = 9.0
LEGS = {
    "Leg_L": dict(hip="Thigh_L", knee="Shin_L", ankle="Foot_L", pole=(0.25, -1, 0)),
    "Leg_R": dict(hip="Thigh_R", knee="Shin_R", ankle="Foot_R", pole=(-0.25, -1, 0)),
}


def looks():
    def weathered(p, n, c, ao, joint):
        """Moss on the ledges that look up, grime at the foot of the towers."""
        k = smoothstep(0.55, 0.95, n[:, 2]) * smoothstep(0.02, 0.5, noise(p, 0.16, 5, 3) + 0.10) * smoothstep(104, 60, p[:, 2])
        c = lerp(c, rgb("#7F9449") * (0.75 + 0.4 * noise(p, 0.9, 6)[:, None] * 0.5 + 0.1), (k * 0.85)[:, None])
        d = smoothstep(16, 0, p[:, 2]) * 0.35
        return c * (1 - d[:, None] * np.array([0.35, 0.42, 0.55]))

    return [
        Look("Ivory", "#DDD0B2", "#6E5C43", "#FBF1D8", "ivory", tile=15, ao=1.0, edge=0.5, vary=0.09, rough=0.7, paint=weathered),
        Look("Brass", "#C88B46", "#3E2C16", "#FFDF9A", "brass", tile=11, ao=0.9, edge=0.65, vary=0.06, metal=1.0, rough=0.35),
        Look("Dark", "#403D3C", "#171515", "#85807A", "deepstone", tile=14, ao=0.9, edge=0.5, vary=0.08, rough=0.6),
        Look("Teal", "#1D5868", "#0A2028", "#3F93A3", "deepstone", tile=9, ao=0.8, edge=0.5, vary=0.05, rough=0.35),
        Look("Glow", "#58D8D7", "#58D8D7", "#58D8D7", None, ao=0, edge=0, vary=0, glow=5.0),
        Look("Moss", "#6F8B3E", "#2C3D1E", "#A9C266", "moss", tile=6, ao=0.9, edge=0.3, vary=0.12, rough=0.9),
    ]


BAND = [(-0.5, -1.1), (0.55, -1.1), (0.95, -0.7), (0.95, 0.7), (0.55, 1.1), (-0.5, 1.1)]


def band(k, fn, z, height=2.2, thick=1.0, sides=28, proud=0.25):
    """A brass belt around a drum at height z, with two lips."""
    n = k.n(sides, 8)
    h = height / 2
    prof = [(-0.6, -h), (thick, -h), (thick + proud, -h * 0.62), (thick * 0.72, -h * 0.5), (thick * 0.72, h * 0.5), (thick + proud, h * 0.62), (thick, h), (-0.6, h)]
    if k.lod:
        prof = [(-0.6, -h), (thick, -h), (thick, h), (-0.6, h)]
    v, f, uv = [], [], []
    m = len(prof)
    for i in range(n):
        for o, dz in prof:
            p, nn = fn(i / n, z + dz)
            nn = unit([nn[0], nn[1], 0])
            v.append(p + nn * o)
    for i in range(n):
        j = (i + 1) % n
        for a in range(m):
            b = (a + 1) % m
            f.append((i * m + a, j * m + a, j * m + b, i * m + b))
            uv.append([(a * 0.7, i * 2.0), (a * 0.7, i * 2.0 + 2), (b * 0.7, i * 2.0 + 2), (b * 0.7, i * 2.0)])
    return Chunk(v, f, uv, 35).outward()


def core_drum(k, fn, z0, z1, rows=3, sides=18, back=0.3):
    """The dark body behind the stones, closed."""
    n = k.n(sides, 7)
    v = []
    for r in range(rows + 1):
        z = lerp(z0, z1, r / rows)
        for i in range(n):
            p, nn = fn(i / n, z)
            v.append(p - unit([nn[0], nn[1], 0]) * back)
    f = [(r * n + i, r * n + (i + 1) % n, (r + 1) * n + (i + 1) % n, (r + 1) * n + i) for r in range(rows) for i in range(n)]
    f += [tuple(reversed(range(n))), tuple(range(rows * n, rows * n + n))]
    return Chunk(v, f, angle=50)


def lancet(k, width, height, depth=0.8):
    """A tall window with a pointed top: (frame, pane). Lies in x, z, faces -y, its foot at the origin."""
    w, h = width / 2, height
    seg = 5 if k.lod == 0 else 3 if k.lod == 1 else 1
    arch = [(w * math.cos(a) if a < math.pi / 2 else w * math.cos(a), h - w * 1.1 + w * 1.5 * math.sin(a)) for a in np.linspace(0, math.pi, seg * 2 + 1)]
    line = [(w, 0)] + arch + [(-w, 0)]
    o = []
    for (x, z) in line:
        o.append((x * 1.32, z if z <= 0 else z + w * 0.34))
    n = len(line)
    v, f = [], []
    for ring_, y in ((o, 0.45), (o, -depth), (line, -depth * 0.8), (line, 0.45)):
        v += [(x, y, z) for x, z in ring_]
    for r in range(3):
        for i in range(n - 1):
            f.append((r * n + i, r * n + i + 1, (r + 1) * n + i + 1, (r + 1) * n + i))
    frame = Chunk(v, f, angle=40)
    if frame.tris():
        fn = frame.point_normals()
        if fn[n + n // 2][1] > 0:
            frame.f = [tuple(reversed(q)) for q in frame.f]
    pane = Chunk([(x * 0.98, 0.0, z) for x, z in line], [tuple(range(n))])
    if pane.point_normals()[0][1] > 0:
        pane.f = [tuple(reversed(q)) for q in pane.f]
    return frame, pane


def on_wall(c, fn, u, z, out=0.0, lean=True):
    """Puts a piece that faces -y on a drum."""
    p, n = fn(u, z)
    up = fn(u, z + 0.5)[0] - p
    b = basis(-n, up if lean else (0, 0, 1))
    m = np.stack([b[:, 0], -(-b[:, 1]), b[:, 2]], axis=1)
    return c.copy().turn(m).move(p + n * out)


def leg(c, s, x):
    k = c.k
    hip, knee, ankle = c.at("Thigh" + x), c.at("Shin" + x), c.at("Foot" + x)
    # ---- foot: the plinth of the tower
    fx, fy = ankle[0], ankle[1] - 1.5
    f0 = drum(lambda z: lerp(11.6, 11.0, z / 4.4), (fx, fy), (1.0, 1.32), 4.0)
    f1 = drum(lambda z: lerp(10.6, 9.9, (z - 4.2) / 4.4), (fx, fy), (1.0, 1.26), 3.6)
    c.add("Foot" + x, "Dark", core_drum(k, f0, 0.0, 4.4, 1, 20, 0.0), core_drum(k, f1, 4.2, 8.6, 1, 20, 0.0))
    c.add("Foot" + x, "Ivory", k.clad(f0, k.bond(0, 1, 0.15, 4.3, 1, 15, 0.16, wrap=True), 1.15, 0.28, 0.32, 0.18, 0.25, 0.08))
    c.add("Foot" + x, "Ivory", k.clad(f1, k.bond(0, 1, 4.5, 8.3, 1, 13, 0.18, wrap=True), 1.0, 0.26, 0.3, 0.25, 0.3, 0.1))
    c.add("Foot" + x, "Brass", band(k, f1, 8.7, 1.5, 1.2, 32))
    for i, (tx, l, w) in enumerate(((-7.0, 8.6, 6.0), (0, 11.5, 7.0), (7.0, 9.2, 6.0))):
        y = fy - 13.0
        toe = [(-w / 2, 0, 0), (w / 2, 0, 0), (w * 0.42, -l, 0), (-w * 0.42, -l, 0), (-w / 2, 1.5, 6.2), (w / 2, 1.5, 6.2), (w * 0.4, -l * 0.55, 5.0), (-w * 0.4, -l * 0.55, 5.0), (w * 0.34, -l * 0.97, 2.2), (-w * 0.34, -l * 0.97, 2.2)]
        c.add("Foot" + x, "Ivory", k.stone([(fx + tx + px, y + py, pz) for px, py, pz in toe], 0.42))
        c.add("Foot" + x, "Brass", k.box((w * 0.86, 1.3, 1.0), 0.18, (fx + tx, y - l * 0.52, 4.75)).rot(24, at=(fx + tx, y - l * 0.52, 4.75)), until=1)
    # ---- shin: the lower storey
    lean = lambda z: (lerp(ankle[0], knee[0], (z - 9) / 27), lerp(fy, knee[1], (z - 9) / 27))
    shin = drum(lambda z: lerp(9.3, 6.9, (z - 9) / 25) + 0.5 * math.exp(-((z - 9) / 3.0) ** 2), (0, 0), (1, 1), 3.4, lean=lean)
    c.add("Shin" + x, "Dark", core_drum(k, shin, 9.0, 34.0, 4, 20, 0.15))
    windows = (0.0, 0.25, 0.5, 0.75)
    hole = lambda u, z: 15.6 < z < 28.5 and min(abs((u - w + 0.5) % 1 - 0.5) for w in windows) < 0.045
    c.add("Shin" + x, "Ivory", k.clad(shin, k.bond(0, 1, 9.9, 32.6, 6, 13, 0.24, wrap=True, skip=hole), 1.0, 0.22, 0.26, 0.35, 0.35, 0.12))
    for w in windows:
        fr, pane = lancet(k, 2.1, 11.2, 1.25)
        c.add("Shin" + x, "Brass", on_wall(fr, shin, w, 16.2, 0.15), until=1)
        c.add("Shin" + x, "Glow", on_wall(pane, shin, w, 16.2, 0.28), part="seam")
    for w in (0.125, 0.375, 0.625, 0.875):
        b = []
        for i in range(4):
            z0, z1 = 11.0 + i * 5.1, 11.0 + (i + 1) * 5.1 - 0.35
            p0, n0 = shin(w, z0)
            p1, n1 = shin(w, z1)
            t = np.cross(n0, (0, 0, 1))
            d = lerp(2.3, 1.5, i / 3)
            b.append(k.stone([p0 + t * 1.5 + n0 * 0.4, p0 - t * 1.5 + n0 * 0.4, p0 + t * 1.1 + n0 * d, p0 - t * 1.1 + n0 * d, p1 + t * 1.3 + n1 * 0.4, p1 - t * 1.3 + n1 * 0.4, p1 + t * 0.9 + n1 * (d - 0.4), p1 - t * 0.9 + n1 * (d - 0.4)], 0.26))
        c.add("Shin" + x, "Ivory", *b, until=1)
    c.add("Shin" + x, "Brass", band(k, shin, 11.2, 2.0, 1.3, 32), band(k, shin, 30.6, 1.7, 1.25, 32))
    # knee
    c.add("Shin" + x, "Dark", k.ball(5.3, 18, knee))
    c.add("Shin" + x, "Brass", k.ring(5.2, [(-0.6, -1.1), (0.7, -1.1), (0.9, 0), (0.7, 1.1), (-0.6, 1.1)], sides=26, axis="x").move(knee + (s * 2.6, 0, 0)), k.ring(5.2, [(-0.6, -1.1), (0.7, -1.1), (0.9, 0), (0.7, 1.1), (-0.6, 1.1)], sides=26, axis="x").move(knee - (s * 2.6, 0, 0)))
    c.add("Shin" + x, "Glow", k.ring(4.7, [(0.1, -0.7), (0.75, 0), (0.1, 0.7)], sides=22, axis="x").move(knee), part="seam", until=1)
    shield = k.plate(13.5, lambda t: 4.9 * (0.55 + 0.9 * t) * (1 - t ** 3.2) ** 0.6 + 0.15, lambda t: 1.7 * (1 - 0.5 * t) + 0.3, 1.5, bend=16, rows=7, edge=0.45)
    shield.turn(basis((0, 0.16, 1), (0, -1, 0.1))).move((knee[0], knee[1] - 7.8, 28.6))
    c.add("Shin" + x, "Ivory", shield)
    rim = k.plate(8.6, lambda t: 1.9 * (0.5 + 0.9 * t) * (1 - t ** 3.2) ** 0.6 + 0.1, lambda t: 1.6 * (1 - 0.5 * t) + 0.3, 0.8, bend=16, rows=6, edge=0.3)
    rim.turn(basis((0, 0.16, 1), (0, -1, 0.1))).move((knee[0], knee[1] - 9.35, 30.6))
    c.add("Shin" + x, "Brass", rim, until=1)
    # ---- thigh: the upper storey
    lean2 = lambda z: (lerp(knee[0], hip[0], (z - 36) / 22), lerp(knee[1], hip[1], (z - 36) / 22))
    thigh = drum(lambda z: lerp(6.9, 6.3, (z - 38) / 16) + 1.5 * smoothstep(51.5, 55.5, z), (0, 0), (1, 1), 3.2, lean=lean2)
    c.add("Thigh" + x, "Dark", core_drum(k, thigh, 38.6, 57.0, 4, 18, 0.15))
    hole2 = lambda u, z: 43.0 < z < 52.5 and min(abs((u - w + 0.5) % 1 - 0.5) for w in windows) < 0.05
    c.add("Thigh" + x, "Ivory", k.clad(thigh, k.bond(0, 1, 39.2, 51.6, 3, 11, 0.24, wrap=True, skip=hole2), 0.95, 0.22, 0.25, 0.35, 0.35, 0.12))
    for w in windows:
        fr, pane = lancet(k, 1.8, 7.4, 1.15)
        c.add("Thigh" + x, "Brass", on_wall(fr, thigh, w, 43.4, 0.15), until=1)
        c.add("Thigh" + x, "Glow", on_wall(pane, thigh, w, 43.4, 0.28), part="seam")
    c.add("Thigh" + x, "Brass", band(k, thigh, 39.6, 1.9, 1.3, 30), band(k, thigh, 52.9, 1.2, 1.2, 30))
    c.add("Thigh" + x, "Ivory", k.clad(thigh, k.bond(0, 1, 53.7, 57.4, 1, 10, 0.12, wrap=True), 1.5, 0.3, 0.34, 0.1, 0.2, 0.06))
    merlons = []
    for i in range(8):
        p, n = thigh((i + 0.5) / 8, 57.2)
        t = np.cross(n, (0, 0, 1))
        a, h = 1.75, k.u(2.3, 3.4)
        merlons.append(k.stone([p + t * a * q + n * o + np.array([0, 0, z]) for q in (-1, 1) for o, z in ((1.7, 0), (-1.0, 0), (1.45, h), (-0.7, h * 0.9))], 0.28))
    c.add("Thigh" + x, "Ivory", *merlons)
    # hip: three overlapping plates on the outside
    c.add("Thigh" + x, "Dark", k.ball(5.0, 16, hip))
    for i, (turn, size, lift) in enumerate(((0, 1.0, 0.0), (-50, 0.85, -0.6), (50, 0.85, -0.6))):
        pl = k.plate(11.5 * size, lambda t, q=size: 5.4 * q * (0.72 + 0.5 * math.sin(math.pi * min(1, t * 1.1))) * max(0.05, 1 - t ** 3) ** 0.7, lambda t: 1.8 * (1 - 0.45 * t), 1.4, bend=62, rows=7, edge=0.42)
        pl.turn(basis((s * 0.9, 0, 0.42), (s * -0.25, 0, 1))).move((hip[0] - s * 0.5, 0, hip[2] + 5.4 + lift)).turn(euler(0, 0, s * turn), at=hip)
        c.add("Thigh" + x, "Ivory", pl)
    # seams of light between the storeys
    c.add("Thigh" + x, "Glow", band(k, thigh, 38.6, 0.5, 0.35, 20, 0), part="seam", until=1)
    c.add("Shin" + x, "Glow", band(k, shin, 9.5, 0.5, 0.75, 20, 0), part="seam", until=1)
    c.socket("Foot" + x, "Foot" + x, (fx, fy, 0), (0, 0, -1))
    c.proxy("Foot" + x, "Foot" + x, (fx, fy - 3, 4.4), (23, 31, 8.8))
    c.proxy("Shin" + x, "Shin" + x, ((ankle[0] + knee[0]) / 2, -1.5, 21.5), (18, 18, 25))
    c.proxy("Thigh" + x, "Thigh" + x, ((hip[0] + knee[0]) / 2, -1, 48.5), (16.5, 16.5, 21))


def voussoirs(k, radius, a0, a1, count, thick, depth, gap=0.35, taper=0.86, key=None):
    """Wedge stones of an arch around y, angles from +x towards +z."""
    out = []
    if k.lod == 2:
        count = max(2, count // 2)
    for i in range(count):
        g = gap / radius
        t0, t1 = math.radians(lerp(a0, a1, i / count)) + g / 2, math.radians(lerp(a0, a1, (i + 1) / count)) - g / 2
        r0, r1, d = radius, radius + thick * k.u(0.9, 1.12), depth / 2 * k.u(0.93, 1.06)
        pts = []
        for t in (t0, (t0 + t1) / 2, t1):
            for r, y in ((r0, d * taper), (r0, -d * taper), (r0 + 0.6, d), (r0 + 0.6, -d), (r1, d * 0.8), (r1, -d * 0.8)):
                pts.append((math.cos(t) * r, y, math.sin(t) * r))
        out.append(k.stone(pts, 0.34))
    return out


def chest(c):
    k = c.k
    o = arr((0, 0, 84))
    # the fixed frame: the upper half of a round gate, and two lower quarters that hinge at the sides
    c.add("Torso", "Ivory", *[q.move(o) for q in voussoirs(k, 17.0, 3, 177, 11, 4.9, 10.5)])
    c.add("Torso", "Brass", k.ring(16.75, [(-0.5, -4.9), (0.5, -5.3), (0.5, 5.3), (-0.5, 4.9)], (2, 178), 44).move(o), k.ring(21.4, [(-0.3, -1.3), (0.75, -1.3), (0.95, 0), (0.75, 1.3), (-0.3, 1.3)], (8, 60), 60).move(o), k.ring(21.4, [(-0.3, -1.3), (0.75, -1.3), (0.95, 0), (0.75, 1.3), (-0.3, 1.3)], (120, 172), 60).move(o))
    for s, x in ((1, "_L"), (-1, "_R")):
        rib = voussoirs(k, 17.0, -62, -3, 5, 4.6, 10.0)
        brass = k.ring(16.75, [(-0.5, -4.7), (0.5, -5.1), (0.5, 5.1), (-0.5, 4.7)], (-61, -4), 44)
        tip = k.stone([(6.6, y, z) for y in (-3, 3) for z in (-15.5, -19.5)] + [(10, y, z) for y in (-4.2, 4.2) for z in (-14, -21)] + [(4.2, 0, -17.8)], 0.4)
        for piece, look in [(q, "Ivory") for q in rib] + [(brass, "Brass"), (tip, "Ivory")]:
            piece = piece if s > 0 else piece.mirror()
            c.add("Rib" + x, look, piece.move(o))
        hinge = k.lathe([(0, -5.9), (2.5, -5.9), (2.9, -5.3), (2.9, 5.3), (2.5, 5.9), (0, 5.9)], 18).turn(euler(90)).move(o + (s * 19.4, 0, -0.5))
        c.add("Rib" + x, "Brass", hinge)
        # back plates: a cloak of stone behind the shoulders, open in the middle
        for i, (a, l, w, y) in enumerate(((58, 19, 6.2, 5.2), (28, 21, 6.0, 6.0), (-4, 18, 5.4, 5.4))):
            d = arr((math.cos(math.radians(a)) * s, 0, math.sin(math.radians(a))))
            pl = k.plate(l, lambda t, q=w: q * (0.5 + 0.75 * t) * max(0.04, 1 - t ** 4) ** 0.6, lambda t: 2.0 * (1 - 0.4 * t), 1.6, bend=20, rows=7, edge=0.45)
            pl.turn(basis(-d * 0.55 + arr((0, 0.35, -0.75)), (0, 1, 0))).move(o + d * 19.5 + (0, y, 2.5))
            c.add("Torso", "Ivory", pl)
    # a mantle of long stones down the back
    for s, x in ((1, "_L"), (-1, "_R")):
        for px, l, w, lean, dz in ((8.0, 34, 5.6, 0.16, 0.0), (16.5, 27, 5.2, 0.24, -1.5)):
            pl = k.plate(l, lambda t, q=w: q * (0.72 + 0.45 * math.sin(math.pi * min(1, t * 1.15))) * max(0.03, 1 - t ** 5) ** 0.6, lambda t: 2.0 * (1 - 0.35 * t), 1.6, bend=-16, rows=9, edge=0.45)
            pl.turn(basis((s * 0.10, lean, -1), (0, 1, 0))).move(o + (s * px, 7.2, 14.5 + dz))
            c.add("Mantle" + x, "Ivory", pl)
            inlay = k.plate(l * 0.52, lambda t, q=w: 0.26 * q * max(0.03, 1 - t ** 2.4), lambda t: 0.8, 0.6, bend=-9, rows=6, edge=0.2)
            inlay.turn(basis((s * 0.10, lean, -1), (0, 1, 0))).move(o + (s * px, 9.6, 9.0 + dz))
            c.add("Mantle" + x, "Brass", inlay, until=1)
    # collar: two big stones that carry the crown, with a brass yoke
    for s in (1, -1):
        c.add("Torso", "Ivory", k.stone([(s * a, y, z) for a, z in ((5.2, 104.6), (13.5, 101.0), (15.5, 96.4), (7.2, 101.2)) for y in (-7.2, 5.5)] + [(s * 10.0, -9.2, 100.2), (s * 6.4, -8.6, 103.0)], 0.5))
        c.add("Torso", "Brass", k.sweep(curve([(s * 4.2, -8.9, 104.3), (s * 9.5, -9.6, 102.3), (s * 15.2, -7.6, 98.0), (s * 19.2, -4.4, 92.5)], 4 if k.lod == 0 else 2), [(-0.55, -0.75), (0.55, -0.75), (0.75, 0), (0.55, 0.75), (-0.55, 0.75)], up=(0, -1, 0)), until=1)
    c.add("Torso", "Dark", k.stone([(x, y, z) for x in (-6.5, 6.5) for y in (-4.5, 5) for z in (99.5, 103.5)], 0.5))
    # shoulder axles
    for s in (1, -1):
        c.add("Torso", "Dark", k.lathe([(0, 0), (3.6, 0), (3.6, 7), (0, 7)], 14).turn(euler(0, s * 90)).move((s * 19.0, 0, 92)))
        c.add("Torso", "Brass", k.ring(4.1, [(-0.5, -0.9), (0.8, -0.9), (0.8, 0.9), (-0.5, 0.9)], sides=22, axis="x").move((s * 22.0, 0, 92)))
    # three orbital plates, each its own joint
    def orbit(joint, r, arcs, w, d, studs):
        for a0, a1 in arcs:
            sec = [(-w * 0.5, -d * 0.5), (w * 0.35, -d * 0.5), (w * 0.5, -d * 0.3), (w * 0.5, d * 0.3), (w * 0.35, d * 0.5), (-w * 0.5, d * 0.5)]
            c.add(joint, "Brass", k.ring(r, sec, (a0, a1), 52).move(o + (0, -1.5, 0)))
            m = (a0 + a1) / 2
            ins = (a1 - a0) * 0.30
            c.add(joint, "Ivory", *[q.move(o + (0, -1.5, 0)) for q in voussoirs(k, r + w * 0.28, m - ins, m + ins, max(2, studs), w * 0.55, d * 1.25, 0.2)], until=1)
            for e in (a0, a1):
                t = math.radians(e)
                c.add(joint, "Teal", k.rock((w * 1.3, d * 1.35, w * 1.3), 0.12, 10).move(o + (math.cos(t) * r, -1.5, math.sin(t) * r)), until=1)
    orbit("Ring1", 14.2, ((20, 126), (146, 246), (268, 374)), 1.7, 3.2, 3)
    orbit("Ring2", 11.0, ((-32, 52), (72, 146), (164, 232), (250, 312)), 1.4, 2.7, 2)
    orbit("Ring3", 8.2, ((10, 112), (138, 232), (258, 342)), 1.1, 2.2, 2)
    # the core: a broken dark star with light inside
    q = arr(c.at("Core"))
    c.add("Core", "Glow", k.ball(3.1, 16, q), part="core")
    gold = (1 + 5 ** 0.5) / 2
    ico = [unit(p) for p in ((0, 1, gold), (0, -1, gold), (0, 1, -gold), (0, -1, -gold), (1, gold, 0), (-1, gold, 0), (1, -gold, 0), (-1, -gold, 0), (gold, 0, 1), (-gold, 0, 1), (gold, 0, -1), (-gold, 0, -1))]
    tri = [(a, b, d) for a in range(12) for b in range(a + 1, 12) for d in range(b + 1, 12) if all(abs(np.linalg.norm(ico[i] - ico[j]) - 1.0515) < 0.01 for i, j in ((a, b), (b, d), (a, d)))]
    for a, b, d in tri:
        m = (ico[a] + ico[b] + ico[d]) / 3
        h = k.u(4.9, 6.1)
        pts = [lerp(ico[i], m, 0.14) * 3.0 for i in (a, b, d)] + [lerp(ico[i], m, 0.10) * k.u(4.5, 5.1) for i in (a, b, d)] + [m * h]
        c.add("Core", "Dark", k.stone([q + p for p in pts], 0.16))
    c.socket("CoreExpose", "Core", q)
    c.socket("SfxCore", "Core", q)
    c.socket("Grab_Arch_L", "Torso", o + (16, 0, 16))
    c.socket("Grab_Arch_R", "Torso", o + (-16, 0, 16))
    c.proxy("Chest", "Torso", (0, 0, 88), (42, 15, 34))
    c.proxy("Core", "Core", q, (10, 10, 10))


def waist(c):
    k = c.k
    for i, (z, r) in enumerate(((66.2, 4.4), (68.6, 4.0), (71.0, 3.8))):
        joint = "Pelvis" if i < 2 else "Torso"
        c.add(joint, "Dark", k.lathe([(0, -1.3), (r, -1.3), (r + 0.5, 0), (r, 1.3), (0, 1.3)], 14).move((0, 1.5, z)))
        c.add(joint, "Brass", k.ring(r + 0.3, [(-0.5, -0.35), (0.6, -0.35), (0.6, 0.35), (-0.5, 0.35)], sides=20, axis="z").move((0, 1.5, z + 1.25)), until=1)
    c.add("Torso", "Ivory", k.stone([(x, y, z) for x, z in ((-7.5, 74.5), (7.5, 74.5), (-4.5, 70.6), (4.5, 70.6)) for y in (-4.2, 6)] + [(0, -6.4, 72.8)], 0.5))
    c.add("Torso", "Brass", k.stone([(x, y, z) for x, z in ((-3, 74.9), (3, 74.9), (0, 70.2)) for y in (-7.2, -5.4)], 0.2), until=1)
    # the chevron
    body = [(-10.5, 63.5), (10.5, 63.5), (8.5, 58.5), (0, 50.5), (-8.5, 58.5)]
    c.add("Pelvis", "Dark", k.prism(body, 7.5, 0.4))
    for s in (1, -1):
        for y, w in ((-5.6, 1.0), (5.6, 0.92)):
            a = [(0.4, 50.0), (0.4, 56.2), (6.2, 62.6), (12.6, 65.2), (12.2, 60.4), (8.4, 56.6)]
            c.add("Pelvis", "Ivory", k.prism([(s * px, pz) for px, pz in a], 3.6 * w, 0.5, 0.9).move((0, y, 0)))
            b = [(0.3, 47.6), (0.3, 49.6), (8.7, 56.0), (12.9, 59.9), (13.1, 58.2), (9.3, 54.2)]
            c.add("Pelvis", "Brass", k.prism([(s * px, pz) for px, pz in b], 4.4 * w, 0.25).move((0, y * 0.97, 0)))
        c.add("Pelvis", "Dark", k.lathe([(0, 0), (3.3, 0), (3.3, 7.5), (0, 7.5)], 14).turn(euler(0, s * 90)).move((s * 5.5, 0, 58)))
        c.add("Pelvis", "Brass", k.ring(4.3, [(-0.6, -0.9), (0.9, -0.9), (0.9, 0.9), (-0.6, 0.9)], sides=22, axis="x").move((s * 7.6, 0, 58)))
        wing = k.plate(12.0, lambda t: 4.0 * (0.8 + 0.4 * t) * max(0.05, 1 - t ** 3.5) ** 0.7, lambda t: 1.5 * (1 - 0.4 * t), 1.3, bend=38, rows=6, edge=0.4)
        for y, up in ((-4.8, -1), (4.8, 1)):
            c.add("Pelvis", "Ivory", wing.copy().turn(basis((s * 0.94, 0, 0.30), (0, up, 0.7))).move((s * 3.4, y, 64.2)))
    c.add("Pelvis", "Teal", k.stone([(x, y, z) for x, z in ((0, 54.6), (2.1, 57.6), (0, 61.4), (-2.1, 57.6)) for y in (-6.9,)] + [(0, -8.9, 57.9), (0, -5.5, 57.9)], 0.15))
    c.proxy("Pelvis", "Pelvis", (0, 0, 58.5), (25, 13, 16))


def crown(c):
    k = c.k
    o = arr(c.at("Head"))
    # a hood with a deep slit: the eye is set back, there is no face
    c.add("Head", "Dark", k.stone([(x, y, z) for x, z in ((-6.5, 102.5), (6.5, 102.5), (-7.6, 107.2), (7.6, 107.2), (-4, 110.6), (4, 110.6)) for y in (-3.6, 4)], 0.4))
    for s in (1, -1):
        c.add("Head", "Ivory", k.stone([(s * a, y, z) for a, z, y in ((0.0, 107.4, -7.0), (7.4, 108.2, -5.0), (8.8, 110.4, -3.5), (0.0, 111.0, -6.2), (0, 107.9, -3.0), (8.2, 108.6, -1.5), (0, 111.8, -2))], 0.3))
        c.add("Head", "Ivory", k.stone([(s * a, y, z) for a, z, y in ((1.0, 102.0, -6.3), (6.6, 104.4, -5.6), (9.4, 108.4, -3.2), (9.6, 103.6, -1.8), (3.2, 99.8, -5.0), (6.2, 100.8, -1.5), (1.0, 104.0, -5.4), (6.8, 105.9, -4.4))], 0.3))
        c.add("Head", "Brass", k.sweep([(s * 0.2, -6.9, 107.0), (s * 4.2, -6.4, 107.3), (s * 8.6, -3.9, 109.2)], [(-0.35, -0.3), (0.35, -0.3), (0.35, 0.35), (-0.35, 0.35)], up=(0, -1, 0)), until=1)
    c.add("Head", "Glow", k.stone([(x, y, z) for x, z in ((-4.6, 105.9), (0, 104.7), (4.6, 105.9), (3.0, 106.7), (-3.0, 106.7), (0, 106.2)) for y in (-4.5, -3.3)], 0), part="eye")
    # the sunburst
    c.add("Head", "Brass", k.ring(10.6, [(-0.9, -2.1), (0.5, -2.3), (1.0, -1.5), (1.0, 1.5), (0.5, 2.3), (-0.9, 2.1)], (8, 172), 50).move((0, 0.5, 101.5)))
    c.add("Head", "Ivory", *[q.move((0, 0.5, 101.5)) for q in voussoirs(k, 8.2, 14, 166, 9, 2.0, 5.2, 0.2)])
    n = 11
    for i in range(n):
        a = math.radians(lerp(12, 168, i / (n - 1)))
        mid = math.sin(a)
        l = lerp(3.4, 6.9, mid ** 1.5) * (1.0 if i % 2 == 0 else 0.84)
        w = 1.18
        d = arr((math.cos(a), 0, math.sin(a)))
        t = arr((-math.sin(a), 0, math.cos(a)))
        base = arr((0, 0.5, 101.5))
        pts = [base + d * r + t * q * w * g + arr((0, y, 0)) for r, g, y0 in ((11.3, 0.72, 1.7), (11.3 + l * 0.86, 1.12, 1.5)) for q in (-1, 1) for y in (-y0, y0)] + [base + d * (11.3 + l) + t * k.u(-0.5, 0.5) + arr((0, y, 0)) for y in (-1.0, 1.0)]
        c.add("Head", "Ivory", k.stone(pts, 0.24))
        if i % 2 == 0:
            c.add("Head", "Brass", k.box((1.5, 3.7, 0.7), 0.12).turn(np.stack([t, arr((0, 1, 0)), d], axis=1)).move(base + d * (11.6 + l * 0.55)), until=0)
    c.add("Head", "Dark", k.lathe([(0, 0), (3.0, 0), (3.4, 1.4), (2.6, 3.0), (0, 3.0)], 14).move((0, 0, 99.6)))
    c.socket("Head", "Head", (0, -6, 106))
    c.socket("Crown", "Head", (0, 0.5, 120))
    c.proxy("Head", "Head", (0, 0, 109), (30, 11, 19))


def pauldron(c, s, x):
    """Layers of stone over the shoulder. The right one is a great dome with a horn, the left one is a tall fin."""
    k = c.k
    o = arr(c.at("Shoulder" + x))
    j = "Shoulder" + x
    big = s < 0
    r = arr((14.6, 13.4, 11.6) if big else (12.6, 12.0, 10.6))
    m = euler(0, s * 24, 0)
    at = o + (s * 2.5, 0, 1.0)
    shell = dome(r, at, m)
    c.add(j, "Dark", k.ball(r * 0.93, 18).turn(m).move(at))
    tiers = ((-0.5, -0.14, 14, 1.3), (-0.12, 0.26, 13, 1.6), (0.26, 0.56, 11, 2.0), (0.56, 0.84, 8, 2.4))
    for i, (v0, v1, cols, th) in enumerate(tiers):
        c.add(j, "Ivory", k.clad(shell, k.bond(0, 1, v0, v1 - 0.015, 1, cols + (2 if big else 0), 0.16, wrap=True), th, 0.34, 0.38, 0.2, 0.3, 0.12))
    cap = [shell(u, 0.86)[0] + shell(u, 0.86)[1] * 0.4 for u in np.linspace(0, 1, 9)[:-1]] + [shell(0, 1.0)[0] + shell(0, 1.0)[1] * 2.9]
    c.add(j, "Ivory", k.stone(cap, 0.5))

    def rimmed(v, w, h):
        pts = [shell(u, v)[0] + shell(u, v)[1] * 0.7 for u in np.linspace(0, 1, k.n(30, 10) + 1)[:-1]]
        pts.append(pts[0])
        return k.sweep(pts, [(-w, -h * 0.4), (w, -h * 0.4), (w, h * 0.6), (w * 0.5, h), (-w * 0.5, h), (-w, h * 0.6)] if k.lod == 0 else [(-w, -h * 0.4), (w, -h * 0.4), (w, h), (-w, h)], steer=lambda t: shell(t % 1, v)[1], cap=False, angle=35)

    c.add(j, "Brass", rimmed(-0.53, 0.8, 1.9), rimmed(-0.13, 0.4, 2.0), rimmed(0.55, 0.45, 2.6))
    # the overhanging lip, towards the arm
    for a in ((-40, 0, 40) if big else (-30, 30)):
        pl = k.plate(13 if big else 11.5, lambda t: (6.0 if big else 5.4) * (0.62 + 0.55 * t) * max(0.04, 1 - t ** 3.4) ** 0.62, lambda t: 2.2 * (1 - 0.35 * t), 1.7, bend=44, rows=7, edge=0.5)
        pl.turn(basis((s * 0.95, 0, -0.1), (s * 0.1, 0, 1))).move(at + (s * 3.5, 0, r[2] * 0.52)).turn(euler(0, 0, a), at=at)
        c.add(j, "Ivory", pl)
    if big:
        horn = k.blade([at + (-3.0, 0, 9), at + (-9, -1, 14.5), at + (-15.5, -2.2, 16.0), at + (-20.5, -3.0, 13.2)], [3.6, 3.3, 2.1, 0.25], 0.62, up=(0, 1, 0))
        c.add(j, "Ivory", horn)
        c.add(j, "Brass", k.ring(3.4, [(-0.5, -0.8), (0.55, -0.8), (0.55, 0.8), (-0.5, 0.8)], sides=16, axis="x").scale((1, 0.8, 1)).turn(euler(0, 35)).move(at + (-8.0, -0.8, 13.6)))
    else:
        for i, (q, h, w) in enumerate(((1.0, 17.5, 4.6), (5.0, 13.0, 3.8), (8.2, 8.5, 3.0))):
            fin = k.blade([at + (q, 0, 6.0 - i), at + (q + 0.8, 0.6, 9 + h * 0.35), at + (q + 3.4, 2.0, 9 + h * 0.75)], [w, w * 0.82, 0.3], 0.42, up=(1, 0, 0))
            c.add(j, "Ivory", fin)
    c.add(j, "Moss", *[k.rock((k.u(2.2, 4.2), k.u(2.2, 4.0), k.u(1.0, 1.7)), 0.25, 12).move(shell(k.u(0.1, 0.9), k.u(0.35, 0.8))[0] + (0, 0, 2.0)) for _ in range(5)], until=1)
    c.proxy("Shoulder" + x, j, at, (28, 24, 22))


def finger(k, c, joint, root, d, up, lengths, w, claw=False):
    """Blocks that taper, with dark joints between them. Returns the place of the tip."""
    p = arr(root)
    d = unit(d)
    for i, l in enumerate(lengths):
        b = basis(d, up)
        t = 0.86 ** i
        pts = [p + b @ arr((qx * w * 0.5 * t * g, y, qz * w * 0.5 * t * g)) for y, g in ((0.18 * l, 0.88), (0.35 * l, 1.05), (0.9 * l, 0.92), (l, 0.7)) for qx in (-1, 1) for qz in (-1, 1)]
        c.add(joint[min(i, len(joint) - 1)], "Ivory", k.stone(pts, 0.2 * t))
        c.add(joint[min(i, len(joint) - 1)], "Dark", k.ball(w * 0.46 * t, 9, p))
        p = p + d * l
        d = unit(d + arr((0, 0, -0.12)) + b[:, 2] * -0.22)
    return p


def arm(c, s, x):
    k = c.k
    sh, el, wr = c.at("UpperArm" + x), c.at("Forearm" + x), c.at("Hand" + x)
    big = s < 0
    # upper arm
    d = unit(el - sh)
    bone = [sh + d * 1.0, lerp(sh, el, 0.5), el - d * 1.5]
    c.add("UpperArm" + x, "Dark", k.tube(bone, [5.6, 4.9, 4.0], 12, smooth=False))
    surf = limb([sh + d * 7.5, lerp(sh, el, 0.62), el - d * 4.0], lambda t: lerp(6.5, 5.2, t), up=(0, -1, 0), power=2.8)
    c.add("UpperArm" + x, "Ivory", k.clad(surf, k.bond(0, 1, 0.0, 1.0, 2, 8, 0.2, wrap=True), 1.0, 0.24, 0.28, 0.3, 0.3, 0.12))
    c.add("UpperArm" + x, "Brass", *[k.ring(r, [(-0.5, -0.7), (0.8, -0.9), (1.0, 0), (0.8, 0.9), (-0.5, 0.7)], sides=22, axis="z").turn(basis((1, 0, 0), d)).move(p) for r, p in ((6.8, sh + d * 7.2), (5.5, el - d * 3.9))])
    c.add("UpperArm" + x, "Glow", *[k.ring(4.4, [(0, -0.35), (0.5, 0), (0, 0.35)], sides=14, axis="z").turn(basis((1, 0, 0), d)).move(el - d * q) for q in (2.4,)], part="seam", until=1)
    # elbow
    c.add("Forearm" + x, "Dark", k.ball(4.4, 14, el))
    c.add("Forearm" + x, "Brass", *[k.ring(4.2, [(-0.5, -0.7), (0.7, -0.7), (0.9, 0), (0.7, 0.7), (-0.5, 0.7)], sides=20, axis="x").move(el + (q * 2.9, 0, 0)) for q in (-1, 1)])
    f = unit(wr - el)
    c.add("Forearm" + x, "Dark", k.tube([el, lerp(el, wr, 0.5), wr], [4.0, 4.9, 3.8], 12, smooth=False))
    # gauntlet
    g = 1.42 if big else 1.2
    prof = lambda t: g * (4.3 + 2.6 * math.sin(math.pi * min(1, t * 0.9 + 0.12)) ** 1.0)
    path = [el + f * 4.0, lerp(el, wr, 0.5), wr - f * 1.6]
    surf = limb(path, prof, up=(0, -1, 0), power=2.8)
    c.add("Forearm" + x, "Ivory", k.clad(surf, k.bond(0, 1, 0.0, 1.0, 3, 10, 0.22, wrap=True), 1.1, 0.26, 0.3, 0.3, 0.35, 0.12))
    for t in (0.0, 1.0):
        p = lerp(path[0], path[2], t)
        c.add("Forearm" + x, "Brass", k.ring(prof(t) + 0.5, [(-0.9, -1.0), (0.8, -1.1), (1.2, 0), (0.8, 1.1), (-0.9, 1.0)], sides=26, axis="z").turn(basis((1, 0, 0), f)).move(p))
    plates = ((90, 1.0), (30, 0.84), (150, 0.84)) if not big else ((60, 1.06), (0, 0.92), (120, 0.95), (180, 0.8))
    for a, q in plates:  # around the limb, 0 = outside, 90 = front
        out = arr((math.cos(math.radians(a)) * s, -math.sin(math.radians(a)), 0))
        out = unit(out - f * np.dot(out, f))
        pl = k.plate(20 * q * (1.1 if big else 1.0), lambda t, e=q: 4.5 * g * e * (0.55 + 0.65 * math.sin(math.pi * min(1, 0.25 + t * 0.75))) * max(0.03, 1 - t ** 3) ** 0.7, lambda t: 1.9 * (1 - 0.3 * t), 1.5, bend=-13, rows=8, edge=0.45)
        pl.turn(basis(-f, out)).move(wr - f * 1.2 + out * (prof(0.9) + 0.7))
        c.add("Forearm" + x, "Ivory", pl)
        inlay = k.plate(12 * q, lambda t, e=q: 1.25 * e * max(0.03, 1 - t ** 2.2), lambda t: 0.75, 0.6, bend=-9, rows=5, edge=0.2)
        inlay.turn(basis(-f, out)).move(wr - f * 3.4 + out * (prof(0.9) + 2.45))
        c.add("Forearm" + x, "Brass" if a % 60 else "Teal", inlay, until=1)
    # hand
    h = "Hand" + x
    c.add(h, "Dark", k.ball(4.0, 12, wr))
    c.add(h, "Brass", k.ring(4.0, [(-0.5, -0.6), (0.7, -0.6), (0.7, 0.6), (-0.5, 0.6)], sides=18, axis="z").turn(basis((1, 0, 0), f)).move(wr + f * 1.4))
    z = 1.5 if big else 1.3
    down, inn = arr((0, -0.10, -1.0)), arr((-s, 0, 0))
    side = arr((0, -1, 0))  # the knuckles run from front to back, the palm looks inwards
    b = np.stack([side, unit(down), unit(np.cross(side, unit(down)))], axis=1)
    palm = [wr + b @ arr((u * z, v * z, w * z)) for u, v, w in ((-3.2, 2.0, -2), (3.2, 2.0, -2), (-4.4, 5.2, -2.3), (4.4, 5.2, -2.3), (-4.1, 9.0, -1.9), (4.1, 9.0, -1.9), (-3.2, 2.0, 2), (3.2, 2.0, 2), (-4.2, 5.2, 2.3), (4.2, 5.2, 2.3), (-3.9, 9.0, 1.9), (3.9, 9.0, 1.9))]
    c.add(h, "Ivory", k.stone(palm, 0.45))
    back = -inn
    pl = k.plate(9.5 * z, lambda t: 3.9 * z * (0.8 + 0.3 * t) * max(0.05, 1 - t ** 4) ** 0.6, lambda t: 1.3, 1.0, bend=10, rows=5, edge=0.35)
    c.add(h, "Ivory", pl.turn(basis(down, back)).move(wr + back * 2.1 * z + unit(down) * 1.0))
    for i, u in enumerate((3.35, 1.1, -1.15, -3.4)):
        root = wr + b @ arr((u * z, 9.0 * z, 0))
        l = (5.0, 5.6, 5.3, 4.4)[i] * z
        finger(k, c, ["Fingers" + x, "Tips" + x], root, down + side * u * 0.035, back, [l, l * 0.8, l * 0.62], 2.15 * z)
    root = wr + b @ arr((4.3 * z, 3.6 * z, 0.6 * z * -s))
    finger(k, c, ["Thumb" + x], root, arr((0, -0.72, -0.7)) + inn * 0.35, back, [4.8 * z, 3.9 * z], 2.5 * z)
    c.socket("Palm" + x, h, wr + inn * 3 + unit(down) * 6, inn)
    c.proxy("UpperArm" + x, "UpperArm" + x, (sh + el) / 2, (12, 12, 20), basis((0, 1, 0), d))
    c.proxy("Forearm" + x, "Forearm" + x, (el + wr) / 2, (17, 17, 24), basis((0, 1, 0), f))
    c.proxy("Hand" + x, h, wr + (0, 0, -11), (8, 13, 20))


def small_arm(c, s, x):
    k = c.k
    a, b, e = c.at("AuxUpper" + x), c.at("AuxFore" + x), c.at("AuxHand" + x)
    d, f = unit(b - a), unit(e - b)
    c.add("AuxUpper" + x, "Dark", k.ball(3.0, 12, a), k.tube([a, b], [2.5, 2.0], 10, smooth=False))
    c.add("AuxUpper" + x, "Brass", k.ring(2.9, [(-0.4, -0.6), (0.6, -0.6), (0.6, 0.6), (-0.4, 0.6)], sides=16, axis="z").turn(basis((1, 0, 0), d)).move(a + d * 2.6))
    surf = limb([a + d * 3.4, b - d * 1.6], lambda t: lerp(2.9, 2.5, t), up=(0, 0, 1), power=2.6)
    c.add("AuxUpper" + x, "Ivory", k.clad(surf, k.bond(0, 1, 0, 1, 2, 6, 0.2, wrap=True), 0.7, 0.18, 0.2, 0.25, 0.3, 0.1))
    c.add("AuxFore" + x, "Dark", k.ball(2.4, 12, b), k.tube([b, e], [2.0, 1.7], 10, smooth=False))
    c.add("AuxFore" + x, "Brass", k.ring(2.3, [(-0.4, -0.5), (0.6, -0.5), (0.6, 0.5), (-0.4, 0.5)], sides=16, axis="x").move(b))
    for u, l in (((0, 0, 1), 1.0), ((s, 0, 0.1), 0.9), ((0, 0, -1), 0.8)):
        o = unit(arr(u) - f * np.dot(u, f))
        pl = k.plate(11.5 * l, lambda t: 2.5 * (0.6 + 0.6 * math.sin(math.pi * min(1, 0.3 + t * 0.7))) * max(0.03, 1 - t ** 3) ** 0.7, lambda t: 1.1, 0.9, bend=-9, rows=6, edge=0.28)
        c.add("AuxFore" + x, "Ivory", pl.turn(basis(-f, o)).move(e - f * 0.6 + o * 1.9))
    c.add("AuxHand" + x, "Dark", k.ball(1.9, 10, e))
    c.add("AuxHand" + x, "Ivory", k.stone([e + basis(f, (0, 0, 1)) @ arr(p) for p in ((-1.7, 0.6, -1.4), (1.7, 0.6, -1.4), (-1.7, 0.6, 1.4), (1.7, 0.6, 1.4), (-2.1, 3.6, -1.1), (2.1, 3.6, -1.1), (-2.1, 3.6, 1.1), (2.1, 3.6, 1.1))], 0.25))
    q = basis(f, (0, 0, 1))
    for u, v in ((-1.5, 0.5), (0.0, 0.8), (1.5, 0.5)):
        finger(k, c, ["AuxHand" + x], e + q @ arr((u, 3.5, v)), f + q[:, 0] * u * 0.12, q[:, 2], [2.9, 2.2], 1.25)
    finger(k, c, ["AuxHand" + x], e + q @ arr((-s * 1.9, 1.6, -0.9)), f * 0.7 - q[:, 0] * s * 0.6 - q[:, 2] * 0.5, q[:, 2], [2.6, 1.9], 1.3)
    c.proxy("Aux" + x, "AuxFore" + x, (b + e) / 2, (7, 7, 15), basis((0, 1, 0), f))


def dressing(c):
    """What the dormant towers wear: broken plinths that stay, moss caps and loose stones that fall."""
    k = c.k
    for s, x in ((1, "_L"), (-1, "_R")):
        o = c.at("Plinth" + x)
        for i in range(13 if k.lod == 0 else 7):
            a = 2 * math.pi * (i + k.u(-0.3, 0.3)) / 13
            r = k.u(15.5, 18.5)
            z = k.u(2.0, 5.2)
            c.add("Plinth" + x, "Ivory", k.rock((k.u(5, 8.5), k.u(4.5, 7), z * 1.5), 0.3, 12).rot(0, 0, k.u(0, 360)).move(o + (math.cos(a) * r, math.sin(a) * r * 1.15 - 2, z * 0.35)), dormant=True)
        for i in range(8 if k.lod == 0 else 4):
            a = k.u(0, 2 * math.pi)
            c.add("Plinth" + x, "Moss", k.rock((k.u(4, 7), k.u(4, 7), k.u(1.2, 2.2)), 0.3, 13).move(o + (math.cos(a) * k.u(14, 19), math.sin(a) * k.u(15, 20) - 2, 0.6)), dormant=True)
        # stones and vines that hang on the upper storey
        for n in range(3):
            j = f"Loose{n + 1}{x}"
            q = c.at(j)
            c.add(j, "Ivory", k.rock((k.u(4.5, 7), k.u(4, 6), k.u(3.5, 5.5)), 0.3, 13).move(q), dormant=True)
            c.add(j, "Moss", k.rock((k.u(4.5, 6.5), k.u(4, 6), 1.7), 0.25, 13).move(q + (0, 0, 2.2)), dormant=True)
            for v in range(3):
                p = q + (k.u(-2, 2), -2.0 + k.u(-0.5, 0.5), 1.0)
                l = k.u(7, 14)
                vine = k.tube([p, p + (k.u(-0.6, 0.6), -1.1, -l * 0.35), p + (k.u(-1, 1), -0.9, -l * 0.7), p + (k.u(-1, 1), -0.6, -l)], [0.28, 0.24, 0.2, 0.08], 5)
                c.add(j, "Moss", vine, dormant=True, until=1)
                for e in range(4):
                    t = 0.2 + e * 0.22
                    c.add(j, "Moss", k.rock((1.5, 0.7, 1.7), 0.1, 8).move(p + (k.u(-0.8, 0.8), -1.1, -l * t)), dormant=True, until=0)


def build(c):
    J = c.joint
    J("Root", None, (0, 0, 0))
    J("Pelvis", "Root", (0, 0, 60))
    J("Torso", "Pelvis", (0, 1, 70))
    J("Head", "Torso", (0, 0, 100))
    J("Core", "Torso", (0, -3, 84))
    for i in (1, 2, 3):
        J(f"Ring{i}", "Torso", (0, -1.5, 84))
    for s, x in ((1, "_L"), (-1, "_R")):
        J("Rib" + x, "Torso", (s * 19.4, 0, 83.5))
        J("Mantle" + x, "Torso", (s * 12, 7, 99))
        J("Shoulder" + x, "Torso", (s * 24, 0, 92))
        J("UpperArm" + x, "Shoulder" + x, (s * 27.0, 0, 90))
        J("Forearm" + x, "UpperArm" + x, (s * 33.5, 1.5, 70))
        J("Hand" + x, "Forearm" + x, (s * 34.0, -5.5, 46.5))
        k = 1.5 if s < 0 else 1.3
        J("Fingers" + x, "Hand" + x, (s * 34.0, -6.4, 46.5 - 9 * k))
        J("Tips" + x, "Fingers" + x, (s * 34.0, -7.0, 46.5 - 14.2 * k))
        J("Thumb" + x, "Hand" + x, (s * 34.0, -5.5 - 4.3 * k, 46.5 - 3.6 * k))
        J("AuxUpper" + x, "Torso", (s * 14.5, -5.0, 71.5))
        J("AuxFore" + x, "AuxUpper" + x, (s * 20.5, -11.5, 63.5))
        J("AuxHand" + x, "AuxFore" + x, (s * 14.0, -21.5, 66.5))
        J("Thigh" + x, "Pelvis", (s * 13.5, 0, 58))
        J("Shin" + x, "Thigh" + x, (s * 17, -2, 36))
        J("Foot" + x, "Shin" + x, (s * 20, 0, 9))
        J("Plinth" + x, "Root", (s * 30, 0, 0))
        for n, (px, py, pz) in enumerate(((30, -8.5, 62), (23.5, 3, 61), (37, 2, 62.5))):
            J(f"Loose{n + 1}{x}", "Root", (s * px, py, pz))
    waist(c)
    chest(c)
    crown(c)
    for s, x in ((1, "_L"), (-1, "_R")):
        leg(c, s, x)
        pauldron(c, s, x)
        arm(c, s, x)
        small_arm(c, s, x)
    dressing(c)
    c.socket("Root", "Root", (0, 0, 0), (0, 0, -1))
    c.socket("VfxSeam", "Torso", (0, 0, 72))
    c.socket("SpawnDust", "Root", (0, -12, 0), (0, 0, 1))


SEAM_DIM, SEAM_ON = 0.10, 0.85
READY = merge(
    {"Pelvis": (4, 0, 0, 0, 1.5, -3.2), "Torso": (4, 0, 0, 0, 0, 0), "Head": (6, 0, 0)},
    both("Shoulder", (0, 3, 0)), both("UpperArm", (-6, -7, 0)), both("Forearm", (-14, 2, 0)), both("Hand", (-4, 4, 0)),
    both("Fingers", (-10, 0, 0)), both("Tips", (-14, 0, 0)), both("Thumb", (0, 6, 0)), both("Mantle", (2, 0, 0)))
STANCE = {"Leg_L": (1.5, -2.5, 0), "Leg_R": (-1.5, 2.5, 0)}


def stand(clip, t=0.0):
    for leg, p in STANCE.items():
        clip.foot(t, leg, p=p, r=(0, 0, 6 if leg.endswith("L") else -6), w=1)
    return clip


def ready(clip):
    clip.pose(0, READY)
    for g, v in (("eye", 1), ("core", 1), ("seam", SEAM_ON)):
        clip.light(0, g, v)
    return stand(clip)


def gate(rig):
    """The two towers and the arch."""
    w = {"Head": (0, 1, 78, 0, 0, 180), "Pelvis": (0, 1.5, 72.5), "Torso": (0, 1, 48), "Core": (0, 0, 50.5, 0, 0, 20), "Ring3": (0, 0, 50.5), "Ring1": (30, 0, 92, 90, 0, 0), "Ring2": (-30, 0, 88, 90, 0, 0)}
    for s, x in ((1, "_L"), (-1, "_R")):
        w["Thigh" + x] = (s * 30, 0, 58.6)
        w["Shoulder" + x] = (s * 29.0, 0, 68.5, 0, -s * 24, 0)
        w["Rib" + x] = (s * 19.4, 0, 61.5, 0, -s * 61, 0)
        w["UpperArm" + x] = (s * 33, 17, 66, 0, s * 6, 0)
        w["Forearm" + x] = (s * 32, 18, 46, -4, 0, 0)
        w["Hand" + x] = (s * 32, 17, 23.5, -2, 0, 0)
        w["Mantle" + x] = (s * 30, 27, 57, -4, 0, 0)
        w["AuxUpper" + x] = (s * 24.5, 11.0, 46, 62, -s * 38, 0)
        w["AuxFore" + x] = (s * 24.5, 11.0, 33, 90, 0, s * 33)
    base = merge(both("Fingers", (-82, 0, 0)), both("Tips", (-88, 0, 0)), both("Thumb", (-20, 0, 0)))
    return put(rig, w, base)


def clips(rig):
    G = gate(rig)
    out = []

    def foot(x, p, r=(0, 0, 0)):
        s = 1 if x == "_L" else -1
        return (s * p[0], p[1], p[2])

    # ---- Dormant: a gate. Only the two halos drift, and a faint light crosses the seams.
    d = Clip(rig, "Dormant", 8, loop=True, pose=G)
    for x in ("_L", "_R"):
        d.foot(0, "Leg" + x, p=foot(x, (10, 0, 0)), w=1)
    r1, r2 = G["Ring1"], G["Ring2"]
    d.key(8, "Ring1", r=(r1[0], r1[1] , r1[2] + 120), ease="lin").key(8, "Ring2", r=(r2[0], r2[1], r2[2]), ease="lin")
    d.add(lambda t: {"Ring1": (0, 0, 0, 0, 0, 0.6 * math.sin(t * math.pi / 4)), "Ring2": (0, 0, 0, 0, 0, 0.6 * math.sin(t * math.pi / 4 + 2)), "Core": (0, 0, 3 * math.sin(t * math.pi / 4))})
    for t, v in ((0, 0.05), (3, 0.16), (5, 0.05), (8, 0.05)):
        d.light(t, "seam", v)
    d.light(0, "core", 0.0).light(0, "eye", 0.0)
    d.keys.pop(("Ring1", "r"))
    d.key(0, "Ring1", r=r1[:3])
    out.append(d)

    # ---- Reveal, 13 s
    c = Clip(rig, "Reveal", 13.0, pose=G)
    for x in ("_L", "_R"):
        c.foot(0, "Leg" + x, p=foot(x, (10, 0, 0)), r=(0, 0, 0), w=1)
    shake = lambda t, a, b: smoothstep(a, a + 0.3, t) * smoothstep(b, b - 0.4, t)
    c.add(lambda t: {"Torso": (0, 0, 0, 0.14 * math.sin(t * 47) * shake(t, 0.4, 3.2), 0, 0.10 * math.sin(t * 61) * shake(t, 0.4, 3.2)),
                     "Thigh_L": (0, 0, 0, 0.16 * math.sin(t * 53) * shake(t, 0.5, 2.6), 0, 0), "Thigh_R": (0, 0, 0, 0.16 * math.sin(t * 57 + 1) * shake(t, 0.7, 2.8), 0, 0)})
    # 2-5 s: the towers open into storeys, lift and turn; the arch swings up
    for s, x, dt in ((1, "_L", 0.0), (-1, "_R", 0.35)):
        g = G["Thigh" + x]
        c.key(1.9 + dt, "Thigh" + x, p=g[3:])
        c.key(3.4 + dt, "Thigh" + x, p=(g[3], g[4], g[5] + 9.5), ease="heavy")
        c.key(1.9 + dt, "Shin" + x, r=(0, 0, 0), p=(0, 0, 0)).key(3.4 + dt, "Shin" + x, p=(0, 0, -4.5), ease="heavy").key(5.3 + dt, "Shin" + x, p=(0, 0, 0), ease="land")
        c.key(1.9 + dt, "Foot" + x, r=(0, 0, 0), p=(0, 0, 0)).key(3.4 + dt, "Foot" + x, p=(0, 0, -5.0), ease="heavy").key(5.3 + dt, "Foot" + x, p=(0, 0, 0), ease="land")
        m = G["Mantle" + x]
        c.key(1.7 + dt, "Mantle" + x, r=m[:3], p=m[3:])
        sh = G["Shoulder" + x]
        c.key(1.5 + dt, "Shoulder" + x, r=sh[:3], p=sh[3:])
        c.key(3.3 + dt, "Shoulder" + x, r=(sh[0], sh[1] * 0.6, s * 18), p=(sh[3] + s * 3, sh[4], sh[5] - 4), ease="heavy")
        rb = G["Rib" + x]
        c.key(3.3 + dt, "Rib" + x, r=rb[:3], p=rb[3:]).key(5.4 + dt, "Rib" + x, r=(0, 0, 0), p=(0, 0, 0), ease="back")
        up, fo, ha = G["UpperArm" + x], G["Forearm" + x], G["Hand" + x]
        c.key(3.6 + dt, "UpperArm" + x, r=up[:3], p=up[3:]).key(3.9 + dt, "Forearm" + x, r=fo[:3], p=fo[3:]).key(4.2 + dt, "Hand" + x, r=ha[:3], p=ha[3:])
        for j, a in (("Fingers", -82), ("Tips", -88)):
            c.key(5.6 + dt, j + x, r=(a, 0, 0))
        au, af = G["AuxUpper" + x], G["AuxFore" + x]
        c.key(5.2 + dt, "AuxUpper" + x, r=au[:3], p=au[3:]).key(5.4 + dt, "AuxFore" + x, r=af[:3], p=af[3:])
    c.key(2.2, "Torso", r=G["Torso"][:3], p=G["Torso"][3:]).key(2.2, "Pelvis", r=G["Pelvis"][:3], p=G["Pelvis"][3:])
    # the two halves of the body meet: the pelvis comes down under the arch while the arch rises
    c.key(5.2, "Pelvis", r=(0, 0, 0), p=(0, 2, 6.0), ease="heavy").key(5.4, "Torso", r=(-6, 0, 0), p=(0, 0, 3.0), ease="heavy")
    c.key(6.6, "Pelvis", r=(8, 0, 0), p=(0, 2, -11.5), ease="heavy").key(6.4, "Torso", r=(10, 0, 0), p=(0, 0, 0), ease="land")
    # hips take the legs, one foot after the other steps off its plinth
    for s, x, a in ((1, "_L", 5.0), (-1, "_R", 6.5)):
        g = G["Thigh" + x]
        c.key(a + 0.1, "Thigh" + x, p=(g[3] - s * 1, g[4], g[5] + 9.5 - 4), ease="io")
        c.key(a + 1.35, "Thigh" + x, p=(0, 0, 0), ease="heavy")
        end = STANCE["Leg" + x]
        c.step(a + 0.35, a + 1.75, "Leg" + x, end, 15.0, turn=(0, 0, s * 6), toe=14)
    c.key(7.9, "Pelvis", r=(10, 0, -6), p=(2.0, 2.5, -14.0), ease="heavy").key(8.6, "Pelvis", r=(12, 0, 0), p=(0, 3, -15.5), ease="land")
    c.key(7.6, "Torso", r=(16, 4, 6), ease="io").key(8.6, "Torso", r=(20, 0, 0), ease="land")
    # the arms leave the buttresses and lock into the shoulders
    for s, x, dt in ((1, "_L", 0.0), (-1, "_R", 0.4)):
        c.key(5.9 + dt, "Shoulder" + x, r=(0, s * -16, 0), p=(s * 6, 0, 5), ease="io").key(7.0 + dt, "Shoulder" + x, r=(0, s * 3, 0), p=(0, 0, 0), ease="land")
        c.key(5.9 + dt, "UpperArm" + x, r=(-10, -s * 52, 0), p=(s * 15, -4, 6), ease="io").key(7.5 + dt, "UpperArm" + x, r=(-8, -s * 46, 0), p=(0, 0, 0), ease="land")
        c.key(6.1 + dt, "Forearm" + x, r=(-30, s * 20, 0), p=(s * 6, 0, -6), ease="io").key(7.7 + dt, "Forearm" + x, r=(-46, s * 10, 0), p=(0, 0, 0), ease="land")
        c.key(6.4 + dt, "Hand" + x, r=(-20, 0, 0), p=(0, 0, -6), ease="io").key(7.9 + dt, "Hand" + x, r=(10, 0, 0), p=(0, 0, 0), ease="land")
        c.key(8.3 + dt, "Fingers" + x, r=(20, 0, 0), ease="over").key(8.45 + dt, "Tips" + x, r=(14, 0, 0), ease="over").key(8.3 + dt, "Thumb" + x, r=(0, s * 24, 0), ease="over")
        c.key(6.6 + dt, "AuxUpper" + x, r=(20, -s * 30, 0), p=(s * 4, -5, -8), ease="io").key(8.0 + dt, "AuxUpper" + x, r=(0, -s * 24, 0), p=(0, 0, 0), ease="land")
        c.key(6.8 + dt, "AuxFore" + x, r=(20, 0, s * 18), p=(0, -2, -4), ease="io").key(8.2 + dt, "AuxFore" + x, r=(0, 0, s * 40), p=(0, 0, 0), ease="land")
        c.key(6.2 + dt, "Mantle" + x, r=(-30, 0, 0), p=(s * 6, 8, -10), ease="io").key(7.8 + dt, "Mantle" + x, r=(14, 0, 0), p=(0, 0, 0), ease="land")
    # the halos fall into orbit around the heart
    for ring, a, b, turns in (("Ring1", 4.4, 7.4, 360), ("Ring2", 4.8, 7.9, -360), ("Ring3", 5.4, 8.2, 360)):
        g = G[ring]
        c.key(a, ring, r=g[:3], p=g[3:]).key((a + b) / 2, ring, r=(g[0] * 0.6, 30, 40), p=(g[3] * 0.35, -10, g[5] * 0.5 + 6), ease="io")
        c.key(b, ring, r=(0, -90 if turns > 0 else 90, 0), p=(0, 0, 0), ease="land").key(13.0, ring, r=(0, 0, 0), ease="out")
    g = G["Core"]
    c.key(4.6, "Core", r=g[:3], p=g[3:]).key(6.2, "Core", r=(0, 0, 120), p=(0, -6, -14), ease="io").key(7.7, "Core", r=(0, 0, 360), p=(0, 0, 0), ease="land")
    c.key(2.9, "Head", r=G["Head"][:3], p=G["Head"][3:]).key(4.9, "Head", r=(0, 0, 0), p=(0, 0, 0), ease="heavy")
    # 9-13 s: it stands up, opens its arms, then lowers its head to whoever stands there
    c.key(9.0, "Head", r=(24, 0, 0), ease="io").key(10.8, "Head", r=(-12, 0, 0), ease="heavy").key(12.6, "Head", r=(16, 0, 0), ease="heavy").key(13.0, "Head", r=READY["Head"])
    c.key(9.0, "Pelvis", r=(12, 0, 0), p=(0, 3, -15.5)).key(11.0, "Pelvis", r=(1, 0, 0), p=(0, 1, -1.0), ease="heavy").key(13.0, "Pelvis", r=READY["Pelvis"][:3], p=READY["Pelvis"][3:])
    c.key(9.0, "Torso", r=(20, 0, 0)).key(11.0, "Torso", r=(-9, 0, 0), ease="heavy").key(13.0, "Torso", r=READY["Torso"][:3])
    for s, x in ((1, "_L"), (-1, "_R")):
        for j, mid, at in (("UpperArm", (4, -s * 34, 0), 11.0), ("Forearm", (-26, s * 4, 0), 11.1), ("Hand", (6, 0, 0), 11.2), ("Fingers", (16, 0, 0), 11.2), ("Tips", (10, 0, 0), 11.3), ("Thumb", (0, s * 20, 0), 11.2), ("Mantle", (-4, 0, 0), 11.2), ("Shoulder", (0, -s * 9, 0), 10.9)):
            c.key(at, j + x, r=mid, ease="heavy").key(13.0, j + x, r=READY[j + x][:3])
        c.key(11.0, "AuxUpper" + x, r=(0, -s * 8, 0), ease="heavy").key(13.0, "AuxUpper" + x, r=(0, 0, 0)).key(11.0, "AuxFore" + x, r=(0, 0, s * 14), ease="heavy").key(13.0, "AuxFore" + x, r=(0, 0, 0))
        for n in (1, 2, 3):
            j, a = f"Loose{n}{x}", 1.9 + n * 0.28 + (0.35 if s < 0 else 0)
            h = rig.pivot[rig.index[j]][2]
            fall = math.sqrt(2 * h / 90)
            c.key(a, j, r=(0, 0, 0), p=(0, 0, 0)).key(a + fall, j, r=(70 * n, 30 * s, 50), p=(s * 4 * n, -6.0 - 3 * n, -h + 1.5), ease="in").key(a + fall + 0.3, j, r=(80 * n, 34 * s, 60), p=(s * 5 * n, -8.0 - 3 * n, -h + 1.0), ease="out")
            c.key(10.0, j, p=(s * 5 * n, -8.0 - 3 * n, -h + 1.0)).key(12.0, j, p=(s * 5 * n, -8.0 - 3 * n, -h - 8.0))
    for t, v in ((0, 0.05), (0.5, 0.05), (1.2, 0.9), (1.7, 0.3), (2.6, 1.0), (9, 1.0), (13, SEAM_ON)):
        c.light(t, "seam", v)
    for t, v in ((0, 0), (3.0, 0), (3.15, 0.7), (3.3, 0.1), (3.5, 0.55), (8.6, 0.5), (9.4, 1.25), (13, 1)):
        c.light(t, "eye", v)
    for t, v in ((0, 0), (4.4, 0), (5.4, 0.3), (7.6, 0.35), (8.0, 1.6), (9.0, 1.0), (13, 1)):
        c.light(t, "core", v)
    for t, m in ((0.0, "DISCOVERED"), (0.4, "OMEN_START"), (1.9, "PART_RELEASE"), (3.15, "EYE_REVEAL"), (6.75, "FOOT_L"), (8.25, "FOOT_R"), (8.6, "ASSEMBLED"), (12.9, "AWAKE_READY")):
        c.mark(t, m)
    c.lag(["Mantle_L", "Mantle_R"], 34, 7, 0.8)
    out.append(c)

    # ---- ReadyIdle: slow breath; the rings turn once
    i = ready(Clip(rig, "ReadyIdle", 12, loop=True))
    w = 2 * math.pi / 12
    i.add(lambda t: merge({"Pelvis": (0.5 * math.sin(2 * w * t), 0, 0, 0.5 * math.sin(w * t), 0, 0.7 * math.sin(2 * w * t)), "Torso": (-1.6 * math.sin(2 * w * t), 0.8 * math.sin(w * t), 1.5 * math.sin(w * t)),
                           "Head": (1.2 * math.sin(2 * w * t - 0.9), 0, 3.0 * math.sin(w * t - 0.5)), "Core": (4 * math.sin(w * t), 0, 360 * t / 12, 0, 0, 0.5 * math.sin(2 * w * t)),
                           "Ring1": (0, 360 * t / 12, 0), "Ring2": (0, -360 * t / 12, 0), "Ring3": (0, 360 * t / 12, 0)},
                          both("Shoulder", (0, -1.4 * math.sin(2 * w * t - 0.4), 0)), both("UpperArm", (1.2 * math.sin(2 * w * t - 0.8), -1.5 * math.sin(2 * w * t - 0.6), 0)),
                          both("Forearm", (-2.0 * math.sin(2 * w * t - 1.1), 0, 0)), both("Fingers", (-5 * math.sin(2 * w * t - 1.5), 0, 0)), both("AuxUpper", (2 * math.sin(2 * w * t - 1), 0, 0)), both("AuxFore", (0, 0, 5 * math.sin(w * t + 1))),
                          both("Mantle", (1.2 * math.sin(2 * w * t - 1.4), 0, 0))))
    out.append(i)

    # ---- LookAt: what the head, the chest and the hips each give to a turn
    l = ready(Clip(rig, "LookAt", 6, loop=True))
    for t, a in ((1.5, 1), (2.4, 1), (4.4, -1), (5.2, -1), (6, 0)):
        l.key(t, "Head", r=(8, 0, 32 * a), ease="heavy").key(t + 0.001, "Torso", r=(4, 0, 16 * a), ease="heavy").key(t, "Pelvis", r=(4, 0, 5 * a), p=READY["Pelvis"][3:], ease="heavy")
    l.keys[("Head", "r")][-1] = (6.0, np.array(READY["Head"], float), "heavy")
    out.append(l)

    # ---- Locomotion: a march of two legs, 2 x 26 studs in 4.4 s
    m = Clip(rig, "Locomotion", 4.4, loop=True, pose=READY)
    for g, v in (("eye", 1), ("core", 1), ("seam", SEAM_ON)):
        m.light(0, g, v)
    gait(m, "Leg_L", 0.0, (0, -26, 0), 11, 0.64, 16, (-3.0, 0, 0), (0, 0, 4))
    gait(m, "Leg_R", 0.5, (0, -26, 0), 11, 0.64, 16, (3.0, 0, 0), (0, 0, -4))
    w2 = 2 * math.pi / 4.4
    m.add(lambda t: {"Pelvis": (1.5 * math.cos(2 * w2 * t), 2.2 * math.sin(w2 * t - 0.4), 6 * math.cos(w2 * t), 3.6 * math.sin(w2 * t - 0.4), 0, -3.0 + 1.8 * math.cos(2 * w2 * t - 0.9)),
                     "Torso": (1.5 * math.cos(2 * w2 * t - 0.6), -2.0 * math.sin(w2 * t - 0.5), -11 * math.cos(w2 * t - 0.2)), "Head": (-1.5 * math.cos(2 * w2 * t - 0.8), 0, 5 * math.cos(w2 * t - 0.2)),
                     "UpperArm_L": (-20 * math.cos(w2 * t - 0.35), 0, 0), "UpperArm_R": (20 * math.cos(w2 * t - 0.35), 0, 0), "Forearm_L": (-10 - 9 * math.cos(w2 * t - 0.8), 0, 0), "Forearm_R": (-10 + 9 * math.cos(w2 * t - 0.8), 0, 0),
                     "Hand_L": (-6 * math.cos(w2 * t - 1.3), 0, 0), "Hand_R": (6 * math.cos(w2 * t - 1.3), 0, 0), "Ring1": (0, 360 * t / 4.4, 0), "Ring2": (0, -360 * t / 4.4, 0)})
    m.lag(["Mantle_L", "Mantle_R"], 30, 6, 0.9)
    for t, n in ((0.02, "FOOT_L"), (2.22, "FOOT_R")):
        m.mark(t, n)
    out.append(m)

    # ---- TelegraphPreview, ActionPreview, Recovery: the long arm sweeps in front of it
    high = merge(READY, {"Pelvis": (2, 0, -12, -2, 3, -5), "Torso": (-8, -6, -30), "Head": (14, 0, 30), "Shoulder_R": (0, 14, 0), "UpperArm_R": (-78, 34, -20), "Forearm_R": (-58, 0, 0), "Hand_R": (-16, 0, 0), "Fingers_R": (-40, 0, 0), "Tips_R": (-40, 0, 0), "UpperArm_L": (-26, -26, 0), "Forearm_L": (-50, 0, 0)})
    low = merge(READY, {"Pelvis": (10, 0, 16, 3, -3, -9), "Torso": (20, 4, 38), "Head": (4, 0, -26), "Shoulder_R": (0, 0, 0), "UpperArm_R": (-62, 10, 46), "Forearm_R": (-16, 0, 0), "Hand_R": (10, 0, 0), "Fingers_R": (8, 0, 0), "Tips_R": (4, 0, 0), "UpperArm_L": (22, -30, 0), "Forearm_L": (-30, 0, 0)})
    t_ = ready(Clip(rig, "TelegraphPreview", 2.4))
    t_.pose(1.7, high, "heavy").light(1.7, "core", 1.7).light(1.7, "seam", 1.3).mark(0.0, "TELEGRAPH_START").mark(1.9, "TELEGRAPH_HOLD")
    t_.add(lambda t: {"Forearm_R": (1.0 * math.sin(t * 40) * smoothstep(1.5, 1.9, t), 0, 0)})
    a_ = stand(Clip(rig, "ActionPreview", 1.5, pose=high))
    a_.pose(0.62, low, "in", dict(Torso=-0.06, Pelvis=-0.10, Forearm_R=0.06, Hand_R=0.1, Fingers_R=0.12)).light(0, "core", 1.7).light(0.9, "core", 0.7).light(0, "eye", 1).light(0, "seam", 1.3).light(1.2, "seam", 0.5).mark(0.5, "PREVIEW_CONTACT")
    follow = merge(low, {"Torso": (22, 4, 44), "UpperArm_R": (-50, 4, 58)})
    a_.pose(1.5, follow, "out")
    r_ = stand(Clip(rig, "Recovery", 2.6, pose=follow))
    r_.pose(2.3, READY, "heavy").light(0, "core", 0.7).light(0.6, "core", 0.45).light(2.4, "core", 1).light(0, "seam", 0.5).light(2.4, "seam", SEAM_ON).light(0, "eye", 1)
    out += [t_, a_, r_]

    # ---- Stagger, CoreOpen, CoreClose
    g_ = ready(Clip(rig, "Stagger", 2.4))
    hurt = merge(READY, {"Pelvis": (-4, 0, 5, 1, 5, -7), "Torso": (-16, 5, 10), "Head": (-14, 6, 8), "UpperArm_L": (-20, -40, 0), "UpperArm_R": (-12, 46, 0), "Forearm_L": (-40, 0, 0), "Forearm_R": (-46, 0, 0)})
    g_.pose(0.35, hurt, "expo").pose(0.9, merge(hurt, {"Torso": (-10, 4, 7)}), "io").pose(2.3, READY, "heavy").light(0.1, "core", 0.2).light(0.5, "core", 1.3).light(0.8, "core", 0.5).light(2.2, "core", 1)
    o_ = ready(Clip(rig, "CoreOpen", 1.6))
    opened = merge(READY, {"Torso": (-10, 0, 0), "Head": (-6, 0, 0), "Core": (0, 0, 90, 0, -7, 0), "Ring1": (0, 60, 0, 0, 0, 0), "Ring2": (0, -60, 0, 0, -3.5, 0), "Ring3": (0, 90, 0, 0, -6, 0)}, both("Rib", (0, -38, 0)), both("UpperArm", (4, -32, 0)), both("Shoulder", (0, -8, 0)), both("AuxUpper", (0, -20, 0)), both("AuxFore", (0, 0, 30)))
    o_.pose(1.2, opened, "over").light(1.2, "core", 2.0).mark(1.2, "CORE_EXPOSED")
    q_ = stand(Clip(rig, "CoreClose", 1.6, pose=opened))
    q_.pose(1.3, merge(READY, {k: (0,) * 6 for k in ("Core", "Ring1", "Ring2", "Ring3", "Rib_L", "Rib_R", "AuxUpper_L", "AuxUpper_R", "AuxFore_L", "AuxFore_R")}), "heavy").light(0, "core", 2.0).light(1.3, "core", 1).light(0, "eye", 1).light(0, "seam", SEAM_ON)
    out += [g_, o_, q_]
    return out


RESET_SECONDS = 7.0
LOOK = {"Head": (1.0, 34, 22), "Torso": (0.45, 20, 6)}  # joint: share of the turn, most degrees sideways, up and down
STEP = dict(stride=26 / 0.64, seconds=4.4)


VIEWS = {
    "bust": ((38, -88, 82), (3, 0, 92), 42, None),
    "legs": ((48, -62, 14), (16, 0, 30), 40, None),
    "gate": ((-18, -190, 6), (0, 0, 48), 40, None),
}
MAPPING = {  # DORMANT_PART_ID -> ACTIVE_PART_ID: the same meshes, in another place
    "TOWER_L": ["Foot_L", "Shin_L", "Thigh_L"], "TOWER_R": ["Foot_R", "Shin_R", "Thigh_R"], "TOWER_ROOF_L": ["Shoulder_L"], "TOWER_ROOF_R": ["Shoulder_R"],
    "ARCH": ["Torso", "Head"], "ARCH_HAUNCH_L": ["Rib_L"], "ARCH_HAUNCH_R": ["Rib_R"], "KEYSTONE": ["Pelvis"], "BELL": ["Core", "Ring3"], "HALO_L": ["Ring1"], "HALO_R": ["Ring2"],
    "BUTTRESS_L": ["UpperArm_L", "Forearm_L", "Hand_L", "Mantle_L"], "BUTTRESS_R": ["UpperArm_R", "Forearm_R", "Hand_R", "Mantle_R"], "CORBEL_L": ["AuxUpper_L", "AuxFore_L"], "CORBEL_R": ["AuxUpper_R", "AuxFore_R"],
    "PLINTHS_AND_RUBBLE": ["Plinth_L", "Plinth_R", "Loose1_L", "Loose2_L", "Loose3_L", "Loose1_R", "Loose2_R", "Loose3_R"]}
LAMPS = [dict(socket="CoreExpose", channel="core", color="#7FEFE6", range=46, power=2.4), dict(socket="Head", channel="eye", color="#9CF6F0", range=26, power=1.2)]


def fx(t, kind, socket, size, seconds, **more):
    return dict(t=t, kind=kind, socket=socket, size=size, seconds=seconds, **more)


FX = {
    "Dormant": [fx(0, "spark", "CoreExpose", 3, 8, rate=0.12, wide=10)],
    "Reveal": [fx(0.5, "dust", "Foot_L", 7, 3.2, wide=26, rate=0.7), fx(0.9, "dust", "Foot_R", 7, 3.2, wide=26, rate=0.7), fx(1.9, "spark", "VfxSeam", 5, 2.2, wide=60, rate=1.2),
               fx(6.72, "dust", "Foot_L", 11, 0.9, wide=30, rate=2.2), fx(8.22, "dust", "Foot_R", 11, 0.9, wide=30, rate=2.2), fx(7.4, "spark", "CoreExpose", 7, 1.6, wide=8, rate=2.4)],
    "ReadyIdle": [fx(0, "spark", "CoreExpose", 3.5, 12, rate=0.3, wide=12)],
    "Locomotion": [fx(0.0, "dust", "Foot_L", 8, 0.35, wide=26), fx(2.2, "dust", "Foot_R", 8, 0.35, wide=26)],
    "ActionPreview": [fx(0.4, "spark", "Palm_R", 6, 0.5, rate=2)],
    "CoreOpen": [fx(0.5, "spark", "CoreExpose", 7, 1.1, rate=2, wide=8)],
}
NOTES = "Depth 9.6 H instead of 12 H: the body is an arch, and a deeper torso hid the ring and the core seen from the ground. Feet and gauntlets carry the depth."
