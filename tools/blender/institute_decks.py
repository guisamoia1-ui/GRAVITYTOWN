"""The Gravity Institute, part 3: InstituteDecks, all that one walks on inside: the entry and launch balcony A, the walk around the
wall with its stairs, the launch pad, the observation galleries C, the winding stair, the landing E and the inverted deck D."""
from institute_shape import *

STONE = "WhiteStone"
Z = Vector((0, 0, 1))
FLOOR = "MarblePaving"
# the way around the wall as (s, height): from the entry east and up to E, on to the gallery C
_a = solve(lambda s: P(s).x - 27, 5, 60)
JOIN_E = _a  # where the walk leaves the balcony, on the line of the wall
JOIN_W = ROUND - _a
FLIGHTS = []  # (s0, h0, s1, h1, steps)
for _i in range(4):
    _m, _l = bay(_i)
    FLIGHTS.append((_m - 7.7, 6.5 * _i, _m + 7.7, 6.5 * (_i + 1), 7))
FLIGHTS += [(222.0, 26.0, 239.0, 35.0, 9), (244.5, 35.0, 261.5, 44.0, 9)]
E_S = (152.0, 215.0)  # the walk lies at the height of E between these
C_WEST = HELIX_S - 14.5  # west end of the galleries, at the winding stair


def level(s):
    """Height of the walk on the east side, from the entry to the gallery."""
    h = 0.0
    for a, h0, b, h1, n in FLIGHTS:
        if s >= b:
            h = h1
        elif s > a:
            return h0 + (h1 - h0) * (s - a) / (b - a)
    return h


def edge_of(x, off, side):
    """Where the line `off` crosses x = const near the balcony (side 1 east, -1 west)."""
    if side > 0:
        return solve(lambda s: P(s, off).x - x, 5, 70)
    return solve(lambda s: P(s, off).x - x, ROUND - 70, ROUND - 5)


def rim(m, line, thick=3.5, kerb=0.0, back=None, out=1, lights=True, light=(9.0, 6.0), smooth=20, warm=0.35):
    """The edge of a deck along a line (the void lies to the right of the way, or to the left with out = -1): nosing, brass, a face with
    strips of warm light, and the underside as far as `back` (a function of the station: the point where it ends; None: 2 studs)."""
    way = along(line)
    k = thick
    sec = [(-1.0, -0.4), (-1.0, kerb), (0.0, kerb)] if kerb else [(-0.7, 0.0), (0.0, 0.0)]
    sec += [(0.3, -0.18), (0.3, -0.95), (0.0, -1.2)] + ([(0.0, -k * 0.68), (0.25, -k * 0.74), (0.25, -k * 0.86), (-0.7, -k)] if k > 4 else [(0.0, -k * 0.8), (-0.7, -k)])
    rows, core = [], []
    for i, (p, (d, r)) in enumerate(zip(line, way)):
        r = r * out
        row = [p + r * a + Z * b for a, b in sec]
        row.append(Vector(back(i)) if back else p - r * 2.5 - Z * k)
        rows.append(row)
        core.append(p - r * 1.6 - Z * k * 0.55)
    loft(m, STONE, rows, core, smooth=smooth)
    loft(m, BRASS, [[p + r * out * a + Z * b for a, b in ((0.36, -0.34), (0.36, -0.76))] for p, (d, r) in zip(line, way)], core, smooth=smooth, ao=False)
    if lights:
        total, a = length(line), light[1] / 2
        n = max(1, round(total / sum(light)))
        one = total / n
        for i in range(n):
            part = cut(line, i * one + a, (i + 1) * one - a)
            if len(part) < 2:
                continue
            w = along(part)
            z0, z1 = -1.2 - (k * 0.68 - 1.2) * 0.25, -1.2 - (k * 0.68 - 1.2) * 0.72
            loft(m, "LampLit", [[p + r * out * 0.07 + Z * z0, p + r * out * 0.07 + Z * z1] for p, (d, r) in zip(part, w)], [p - r * out * 2 + Z * z0 for p, (d, r) in zip(part, w)], smooth=smooth, ao=False)
            for p, (d, r) in list(zip(part, w))[::2]:
                m.lamp(p + r * out * 1.6 - Z * k * 0.5, 6.0, warm)


def band(m, a, b, w, h, thick=3.5, kerb=0.0, step=7.0, seed=1, floor=True, cuts=None, light=(9.0, 6.0), off1=0.8, tile=6.6):
    """A floor along the wall from s = a to b, w wide; h: its height, or a function of s (then without floor: the steps come apart)."""
    ss = cuts or even(a, b, step)
    z = h if callable(h) else (lambda s: h)
    line = [P(s, -w, z(s)) for s in ss]
    rim(m, line, thick, kerb, back=lambda i: P(ss[i], off1, z(ss[i]) - thick), out=-1 if b > a else 1, light=light)
    loft(m, STONE, [[P(s, off1, z(s) - thick), P(s, off1, z(s))] for s in ss], [P(s, -2, z(s) - thick / 2) for s in ss], smooth=20)
    if floor and not callable(h):
        flat_band(m, a, b, w, h, seed, off1, tile)


def flat_band(m, a, b, w, h, seed=1, off1=0.8, tile=6.6):
    a, b = min(a, b), max(a, b)
    us = even(a, b, tile)
    d = us[1] - us[0]
    vs = [us[0]] + [u + d / 2 for u in us[:-1]] + [us[-1]]
    slabs(m, FLOOR, lambda u, v: P(u, v, h), [(-w, -w * 0.42, us), (-w * 0.42, off1, vs)], (0, 0, 1), seed=seed)


def flight(m, s0, h0, s1, h1, n, w, off1=0.8):
    """Steps along the wall."""
    r, d = (h1 - h0) / n, (s1 - s0) / n
    verts, faces, nose = [], [], []
    for k in range(n):
        a, b, z0, z1 = s0 + d * k, s0 + d * (k + 1), h0 + r * k, h0 + r * (k + 1)
        q = len(verts)
        verts += [P(a, -w, z0), P(a, off1, z0), P(a, off1, z1 - 0.2), P(a, -w, z1 - 0.2)]
        faces.append((q, q + 1, q + 2, q + 3))
        q = len(nose)
        nose += [P(a, -w, z1 - 0.2), P(a, off1, z1 - 0.2), P(a, off1, z1), P(a, -w, z1), P(b, off1, z1), P(b, -w, z1)]
    way = -T((s0 + s1) / 2) if s1 > s0 else T((s0 + s1) / 2)
    o = facing(m, STONE, verts, faces, way, ao=False)
    m.tint(o, lambda p: (0.88, 0.85, 0.79))
    facing(m, BRASS, nose, [(i * 6, i * 6 + 1, i * 6 + 2, i * 6 + 3) for i in range(n)], way, ao=False)
    o = facing(m, STONE, nose, [(i * 6 + 3, i * 6 + 2, i * 6 + 4, i * 6 + 5) for i in range(n)], Z, ao=False)
    m.tint(o, lambda p: (0.97, 0.95, 0.91))


def bracket(m, foot, tip, half=1.0, n=5, material=STONE, brass=True):
    """A curved bracket from a wall (foot) up to the underside of a deck (tip): a quarter of an ellipse, three faces and a line of brass."""
    foot, tip = Vector(foot), Vector(tip)
    d = Vector((tip.x - foot.x, tip.y - foot.y, 0))
    run, rise = d.length, tip.z - foot.z
    d.normalize()
    side = Vector((-d.y, d.x, 0))
    pts = [(run * (1 - math.cos(math.pi / 2 * i / n)), rise * math.sin(math.pi / 2 * i / n)) for i in range(n + 1)]
    at = lambda u, v, w: foot + d * u + Z * v + side * w
    corner = (0.0, rise)
    for q in (-1, 1):
        verts = [at(u, v, half * q) for u, v in pts] + [at(-0.5, rise, half * q), at(-0.5, 0, half * q)]
        k = len(pts)
        facing(m, material, verts, [(k + 1, 0, 1)] + [(k + 1 if i < 1 else k, i, i + 1) for i in range(1, k - 1)] + [(k + 1, 1, k)], side * q)
    low = lambda i: pts[i]
    rows = [[at(u, v, -half), at(u + 0.35, v - 0.35, -half * 0.55), at(u + 0.35, v - 0.35, half * 0.55), at(u, v, half)] for u, v in pts]
    loft(m, material, rows, [at(0, rise, 0)] * len(rows), smooth=15)
    if brass:
        rows = [[at(u + 0.36, v - 0.36, -0.16), at(u + 0.5, v - 0.5, 0), at(u + 0.36, v - 0.36, 0.16)] for u, v in pts]
        loft(m, BRASS, rows, [at(0, rise, 0)] * len(rows), smooth=30, ao=False)


def flare(m, x, y, top, r_top, high, r0=4.2, ribs=12, foot=LOW, rows=5, warm=True):
    """The column of the terraces (GI-C): it opens like a palm under the deck, with ribs."""
    curve = [(r0 + (r_top - r0) * (1 - math.cos(math.pi / 2 * i / rows)), top - high + high * math.sin(math.pi / 2 * i / rows)) for i in range(rows + 1)]
    z = top - high
    m.lathe(STONE, curve, (x, y, 0), ribs * 2, smooth=60)
    for i in range(ribs):
        a = 2 * math.pi * i / ribs
        c, s = math.cos(a), math.sin(a)
        rows_, core = [], []
        for j, (r, h) in enumerate(curve):
            w = 0.42 + 0.5 * j / len(curve)
            e = 0.75
            t = math.pi / 2 * j / rows
            nx, nz = math.cos(t), -math.sin(t)
            p = lambda side, o: Vector((x + c * (r + nx * o) - s * side, y + s * (r + nx * o) + c * side, h + nz * o))
            rows_.append([p(-w, -0.2), p(-w * 0.8, e), p(w * 0.8, e), p(w, -0.2)])
            core.append(p(0, -1.5))
        loft(m, STONE, rows_, core, smooth=20)
    q = r0
    m.lathe(STONE, [(q * 1.7, foot), (q * 1.7, foot + 3), (q * 1.3, foot + 4.5), (q, foot + 6), (q * 0.95, (foot + z) / 2), (q, z - 6), (q, z - 4.4), (q * 1.3, z - 3.4), (q * 1.36, z - 1.2), (q * 1.12, z)], (x, y, 0), 12, smooth=20)
    m.lathe(BRASS, [(q * 1.3, z - 3.3), (q * 1.5, z - 3.1), (q * 1.5, z - 2.1), (q * 1.36, z - 1.9)], (x, y, 0), 12, smooth=20, ao=False)
    m.lathe(BRASS, [(q * 0.98, z - 6.6), (q * 1.1, z - 6.5), (q * 1.1, z - 5.9), (q * 0.98, z - 5.8)], (x, y, 0), 12, smooth=20, ao=False)
    m.lathe("LampLit", [(q * 1.39, z - 1.8), (q * 1.39, z - 1.2), (q * 1.3, z - 1.1)], (x, y, 0), 12, smooth=20, ao=False)
    if warm:
        for i in range(6):
            a = i * math.pi / 3
            m.lamp((x + math.cos(a) * (q + 3), y + math.sin(a) * (q + 3), z - 0.5), 13, 0.6)


def ring_line(at, r, a0, a1, step=6.0):
    """An arc on a floor, from a0 to a1 degrees, counter-clockwise: the void lies to its right."""
    n = max(2, math.ceil(abs(math.radians(a1 - a0)) * r / step))
    return [Vector((at[0] + math.cos(math.radians(a0 + (a1 - a0) * i / n)) * r, at[1] + math.sin(math.radians(a0 + (a1 - a0) * i / n)) * r, at[2])) for i in range(n + 1)]


def green(m, line, drop, out=1, seed=1, size=1.9, flowers=None, one=False, thin=1.0):
    """A plant on the edge of a deck that hangs down over it."""
    a, b = line[0], line[-1]
    c = line[len(line) // 2]
    d = b - a
    yaw = math.degrees(math.atan2(d.y, d.x)) + (0 if out > 0 else 180)
    strands(m, c, yaw, d.length, drop, seed, thin=thin)
    x, y = turn(0, 0.5, yaw)
    many = 10 if one else 13
    for k in (0,) if one else (-1, 1):
        e = d.normalized() * k * d.length * 0.2
        bush(m, c + e + Vector((x, y, 0.2)), size, seed + 7 + k, DEEP if k > 0 else FRESH, flowers, many)


# --- the parts ----------------------------------------------------------------------------------------------------------------------------

def entry(m):
    """A: the round balcony, back through the portal to the head of the great stair."""
    x, y, r = 0.0, ENTRY.y, ENTRY_R
    f = lambda u, v: Vector((x + math.cos(u) * v, y + math.sin(u) * v, 0))
    rows = []
    for r0, r1, n in ((0.0, 5.6, 4), (5.6, 11.4, 7), (11.4, 17.0, 10), (17.0, 22.4, 13), (22.4, r - 0.6, 16)):
        rows.append((r0, r1, [math.pi * i / n for i in range(n + 1)]))
    for i, row in enumerate(rows):
        slabs(m, FLOOR, f, [row], Z, scale=lambda v: max(v, 2.0), bend_=1 if i < 4 else 0, seed=40 + i)
    o = facing(m, STONE, [f(math.pi * i / 16, r - 0.8) - Z * 0.07 for i in range(17)], [tuple(range(17))], Z, ao=False)  # a ground under the stones
    m.tint(o, lambda p: (0.84, 0.81, 0.75))
    # behind the middle: courses of stones to the portal and through it
    ys = [-74, -80.0, -86.0, -92.0, -98.0]
    rows = []
    for i in range(4):
        us = even(-26.4, 26.4, 7.6)
        if i % 2:
            d = us[1] - us[0]
            us = [us[0]] + [u - d / 2 for u in us[1:]] + [us[-1]]
        rows.append((ys[i + 1], ys[i], us))
    slabs(m, FLOOR, lambda u, v: Vector((u, v, 0)), rows, Z, seed=51)
    slabs(m, FLOOR, lambda u, v: Vector((u, v, 0)), [(-105.0, -98.0, even(-16.5, 16.5, 6.6)), (-112.0, -105.0, [-16.5] + even(-13.2, 13.2, 6.6) + [16.5])], Z, seed=52)
    medallion(m, (x, y, 0), 12.5, 28)
    inlay(m, BRASS, (x, y, 0), 21.6, 0.55, segments=60)
    inlay(m, BRASS, (x, y, 0), 14.4, 0.22, segments=48)
    patch(m, BRASS, [(-15, -97.6, 0.07), (15, -97.6, 0.07), (15, -97.1, 0.07), (-15, -97.1, 0.07)], Z)
    # the edge over the void
    ye, yw = P(edge_of(27, -WALK, 1), -WALK).y, P(edge_of(-27, -WALK, -1), -WALK).y
    line = [Vector((r, ye, 0)), Vector((r, y - 5, 0))] + ring_line((x, y, 0), r, 0, 180) + [Vector((-r, y - 5, 0)), Vector((-r, yw, 0))]
    rim(m, line, 5.0, light=(8.0, 4.4))
    facing(m, STONE, [(x + math.cos(a) * (r - 2.4), y + math.sin(a) * (r - 2.4), -5) for a in (math.pi * i / 16 for i in range(17))] + [(-r + 2.4, -98, -5), (r - 2.4, -98, -5)], [tuple(range(19))], -Z)
    inner = [Vector((r - 1, ye + 1, 0)), Vector((r - 1, y, 0))] + ring_line((x, y, 0), r - 1, 0, 180)[1:-1] + [Vector((-r + 1, y, 0)), Vector((-r + 1, yw + 1, 0))]
    rail(m, inner, every=14.5, step=6.0)
    flare(m, x, y, -5.0, 22.0, 24.0, 4.6, 9, rows=4)
    for q in (-1, 1):
        bracket(m, (q * 20, -98, -26), (q * 20, -84, -5), 1.2)
    # planters where the balcony meets the walk, and beside the portal
    for q in (-1, 1):
        trough(m, (q * 21.3, -94.9, 0), 6.0, 3.2, 2.6, 180, seed=5 + q, flowers="#f3ead6")
        trough(m, (q * 23.6, -76.5, 0), 5.0, 2.6, 2.3, -90 * q, seed=9 + q)


def walk(m):
    """The way around the wall: west level as far as the end of the training wall, east climbing to E and on to the gallery."""
    # west
    end = HELIX_S + 10.0
    s0 = [edge_of(-27, o, -1) for o in (0.8, -WALK)]
    ss = [s0[1]] + even(s0[1] - 4, end, 7.0)
    band(m, s0[1], end, WALK, 0.0, cuts=ss, floor=False)
    flat_band(m, end, s0[0], WALK, 0.0, 61)
    # east: landings at the piers, a flight in every bay
    e0 = [edge_of(27, o, 1) for o in (0.8, -WALK)]
    ss = sorted(set([e0[1]] + [round(v, 3) for a, h0, b, h1, n in FLIGHTS for v in even(a, b, 7.8)] + [PIERS[1], PIERS[2], PIERS[3], PIERS[4], 147.0] + even(E_S[0], E_S[1], 9) + [C_S[0] + 4]))
    # the kerb is interrupted where E joins the walk
    for part in ([s for s in ss if s <= E_S[0]], [s for s in ss if s >= E_S[1]]):
        band(m, part[0], part[-1], WALK, level, kerb=1.15, cuts=part, floor=False)
    mid = even(E_S[0], E_S[1], 7.9)
    loft(m, STONE, [[P(s, -WALK - 0.6, LANDING - 3.5), P(s, 0.8, LANDING - 3.5), P(s, 0.8, LANDING)] for s in mid], [P(s, -4, LANDING - 1) for s in mid], smooth=20)
    for a, h0, b, h1, n in FLIGHTS:
        flight(m, a, h0, b, h1, n, WALK)
    flats = [(e0[0], FLIGHTS[0][0], 0.0)] + [(FLIGHTS[i][2], FLIGHTS[i + 1][0], FLIGHTS[i][3]) for i in range(5)]
    for i, (a, b, h) in enumerate(flats):
        flat_band(m, a, b, WALK, h, 70 + i, tile=6.0)
    # brackets from the piers
    for i, s in enumerate(PIERS):
        if s < C_S[0] - 5:
            h = level(s) - 3.5
            if not (E_S[0] < s < E_S[1]):
                bracket(m, P(s, 0.6, h - 12), P(s, -9.0, h), 1.1, 4, brass=False)
        elif s > HELIX_S + 14:
            bracket(m, P(s, 0.6, -15.5), P(s, -9.0, -3.5), 1.1, 4, brass=False)


BACK_RAILS = list(range(0, 7)) + [15, 20, 21, 22]  # the bays with brass between the piers behind the walk


def walk_rails(m):
    w = WALK - 0.5
    # west, both sides of the launch pad
    gate = [solve(lambda s: (P(s, -w) - PAD).length - PAD_R - 0.4, a, b) for a, b in ((ROUND - 60, s_mid()), (s_mid(), 560))]
    a = edge_of(-26, -w, -1)
    rail(m, [P(s, -w) for s in even(a, gate[0], 5.5)], every=13, ends=(False, True))
    rail(m, [P(s, -w) for s in even(gate[1], HELIX_S + 11.5, 6.6)], every=17.5)
    # east: the kerb belongs to the edge, posts at the landings
    a = edge_of(26, -w, 1)
    marks = [a] + [PIERS[i] for i in (1, 2, 3)] + [E_S[0]]
    for i in range(4):
        cuts = [marks[i]] + [v for v in (FLIGHTS[i][0], FLIGHTS[i][2]) if marks[i] < v < marks[i + 1]] + [marks[i + 1]]
        line = [P(s, -w, level(s) + 0.2) for s in cuts]
        rail(m, dense_s(cuts, w, 0.2), every=60, ends=(i > 0, i == 3), kerb=False)
    cuts = [E_S[1], 222.0, 239.0, 244.5, 261.5]
    rail(m, dense_s(cuts, w, 0.2), every=60, ends=(True, False), kerb=False)
    # in the openings behind the walk: brass between the piers
    for i in BACK_RAILS:
        lo, hi = PIERS[i] + 3.0, PIERS[i + 1] - 3.0
        cuts = [lo] + [v for f in FLIGHTS for v in (f[0], f[2]) if lo < v < hi and i < 7] + [hi]
        z = level if i < 7 else (lambda s: 0.0)
        pts = []
        for p, q in zip(cuts, cuts[1:]):
            pts += [P(s, 0.3, z(s)) for s in even(p, q, 11)][0 if not pts else 1:]
        rail(m, pts, every=60, posts=False, kerb=False, mid=True, step=20)


def dense_s(cuts, w, lift, step=5.6):
    out = []
    for p, q in zip(cuts, cuts[1:]):
        out += [P(s, -w, level(s) + lift) for s in even(p, q, step)][0 if not out else 1:]
    return out


def s_mid():
    """The place on the wall nearest to the launch pad."""
    best = min(range(5600, 6500), key=lambda k: (P(k / 10) - PAD).length)
    return best / 10


def pad(m):
    """The launch pad (GI-H): brass and light, open to the north-east."""
    x, y, z = PAD
    z += 0.3
    disc_floor(m, (x, y, z), [0, 4.0, 8.0, PAD_R - 0.6], [10, 12, 18], seed=5)
    for r, w in ((3.0, 0.3), (5.4, 0.24), (7.6, 0.2)):
        inlay(m, "GlowTeal", (x, y, z), r, w, segments=26)
    inlay(m, BRASS, (x, y, z), 9.6, 0.45, segments=36)
    chevrons(m, lambda u, v: Vector((x + (u * 0.6 - v * 0.8), y + (u * 0.8 + v * 0.6), z + 0.1)), Z, 2, 2.4, 1.3, 0.55)
    line = ring_line((x, y, z), PAD_R, 0, 360, 5.0)
    rim(m, line, 3.6, light=(5.0, 4.2), back=lambda i: Vector((x + (line[i].x - x) * 0.4, y + (line[i].y - y) * 0.4, z - 3.6)))
    flare(m, x, y, z - 3.6, 9.5, 15, 2.6, 7, rows=4)
    out = math.degrees(math.atan2(*reversed((P(s_mid()) - PAD)[:2])))  # the way to the wall
    # rails: from the walk around the south-east and around the west, the north-east stays open
    for a, b in ((out + 62, -28), (118, out + 298)):
        rail(m, ring_line((x, y, z), PAD_R - 0.8, a, b, 6), every=12)


def landing(m):
    """E: the round deck in the east, joined to the walk."""
    x, y, z = DECK_E
    r = DECK_R
    disc_floor(m, (x, y, z), [0, 4.6, 10.4, 16.6, 22.6, r - 0.6], [12, 9, 14, 18, 24], seed=7)
    for q, w in ((4.0, 0.34), (7.4, 0.3), (10.6, 0.26)):
        inlay(m, "GlowTeal", (x, y, z), q, w, segments=40)
    inlay(m, BRASS, (x, y, z), 14.6, 0.5, segments=48)
    inlay(m, BRASS, (x, y, z), 25.4, 0.6, segments=60)
    spot(m, "GlowTeal", (x, y, z), 0.9)
    neck(m, DECK_E, r, z, E_S, WALK, 5.0, True)
    flat_band(m, E_S[0], E_S[1], WALK, z, 81)
    flare(m, x, y, z - 5, 24.0, 30.0, 5.0, 11, rows=5)
    a, b = NECK
    line = ring_line((x, y, z), r, b, 360 + a, 6.5)
    rim(m, line, 5.0, light=(9.0, 5.0))
    facing(m, STONE, [(x + math.cos(math.radians(i * 15)) * (r - 1), y + math.sin(math.radians(i * 15)) * (r - 1), z - 5) for i in range(24)], [tuple(range(24))], -Z)
    # rails: short pieces beside the way of the flyers, the west stays open
    for p, q in ((-118, a - 3), (b + 3, 128)):
        rail(m, ring_line((x, y, z), r - 1, p, q, 6.5), every=16.5)
    for i, (g, w) in enumerate(((-128, 5.4), (138, 5.4), (-62, 6.0), (70, 6.0))):
        c, s = math.cos(math.radians(g)), math.sin(math.radians(g))
        trough(m, (x + c * (r - 3.4 if abs(g) < 100 else r - 2), y + s * (r - 3.4 if abs(g) < 100 else r - 2), z), w, 2.8, 2.5, g + 90, seed=20 + i, hang=9 if abs(g) > 100 else 0, flowers="#f3ead6" if i == 2 else None)
    for i, g in enumerate((-104, 104, 158)):
        green(m, ring_line((x, y, z + 0.4), r, g - 9, g + 9, 5), 8, seed=30 + i)


NECK = (-46.0, 46.0)  # the part of the rims of E and D that opens to the wall, in degrees


def neck(m, deck, r, z, ss, w, thick, up):
    """Fills the floor between a round deck and the walk (or the wall): z is the height of the floor, up says which side it is."""
    n = 9
    arc = [deck + Vector((math.cos(math.radians(g)) * (r - 0.6), math.sin(math.radians(g)) * (r - 0.6), 0)) for g in even(NECK[0], NECK[1], (NECK[1] - NECK[0]) / n)]
    wall = [P(s, -w) for s in even(ss[0], ss[1], (ss[1] - ss[0]) / n)]
    f = lambda u, v: Vector((*arc_at(arc, u).lerp(arc_at(wall, u), v)[:2], z))
    slabs(m, FLOOR, f, [(0, 1, [i / 6 for i in range(7)])], Z if up else -Z, scale=lambda v: 60, gap=0.12, bend_=1, seed=90)
    # its two free edges
    for q, out in ((0, 1), (1, -1)):
        a, b = arc_at(arc, q), arc_at(wall, q)
        mid = (deck + (arc_at(wall, 0.5))) / 2
        a, b, mid = (Vector((p.x, p.y, 0)) for p in (a, b, mid))
        line = [Vector((p.x, p.y, z if up else z + thick)) for p in (a, a.lerp(b, 0.5), b)]
        rim(m, line, thick, out=1 if (q == 0) else -1, lights=False, back=lambda i: Vector((mid.x, mid.y, line[i].z - thick)))
    pts = [Vector((p.x, p.y, z - thick)) for p in arc] + [Vector((p.x, p.y, z - thick)) for p in reversed(wall)]
    if up:
        k = len(arc)
        facing(m, STONE, pts, [(i, i + 1, 2 * k - 2 - i, 2 * k - 1 - i) for i in range(k - 1)], -Z)


def arc_at(line, t):
    t = max(0.0, min(1.0, t)) * (len(line) - 1)
    i = min(int(t), len(line) - 2)
    return line[i].lerp(line[i + 1], t - i)


def inverted(m):
    """D: it hangs from the ring beam; its underside is a floor."""
    x, y, top = DECK_D
    z, r = UNDER, DECK_DR
    ss = (150.0, 207.0)
    disc_floor(m, (x, y, z), [0, 5.2, 11.4, 18.0, 24.4, r - 0.7], [12, 9, 14, 18, 24], up=False, seed=8)
    line = ring_line((x, y, top), r, NECK[1], 360 + NECK[0], 6.2)
    # the edge: above a nosing, below it goes over into the floor of whoever walks there
    way = along(line)
    sec = [(-2.0, 0.0), (0.2, 0.0), (0.5, -0.3), (0.5, -1.3), (0.1, -1.7), (0.1, -4.0), (0.45, -4.4), (0.45, -5.3), (-0.2, -5.9), (-0.7, -6.0)]
    core = [p - r_ * 2 - Z * 3 for p, (d, r_) in zip(line, way)]
    loft(m, STONE, [[p + r_ * a + Z * b for a, b in sec] for p, (d, r_) in zip(line, way)], core, smooth=20)
    loft(m, BRASS, [[p + r_ * a + Z * b for a, b in ((0.5, -0.5), (0.64, -0.5), (0.64, -1.0), (0.5, -1.0))] for p, (d, r_) in zip(line, way)], core, smooth=20, ao=False)
    loft(m, BRASS, [[p + r_ * a + Z * b for a, b in ((0.45, -4.6), (0.6, -4.6), (0.6, -5.1), (0.45, -5.1))] for p, (d, r_) in zip(line, way)], core, smooth=20, ao=False)
    total = length(line)
    n = 9
    for i in range(n):
        part = dense(cut(line, total * (i + 0.18) / n, total * (i + 0.82) / n), 6)
        w = along(part)
        loft(m, "LampLit", [[p + q * 0.17 - Z * 2.3, p + q * 0.17 - Z * 3.3] for p, (d, q) in zip(part, w)], [p - q * 2 - Z * 3 for p, (d, q) in zip(part, w)], smooth=20, ao=False)
    # the top
    facing(m, STONE, [(x + math.cos(math.radians(i * 15)) * (r - 1.9), y + math.sin(math.radians(i * 15)) * (r - 0.7), top - 0.02) for i in range(24)], [tuple(range(24))], Z)
    # rings of gold, warm strips and arrows on the floor below
    inlay(m, BRASS, (x, y, z), 26.6, 0.6, -1, 60)
    inlay(m, BRASS, (x, y, z), 13.4, 0.45, -1, 44)
    inlay(m, BRASS, (x, y, z), 6.0, 0.35, -1, 32)
    for i in range(8):
        inlay(m, "LampLit", (x, y, z), 28.6, 0.55, -1, 60, (NECK[1] + 8 + i * 33.5, NECK[1] + 8 + i * 33.5 + 19), lift=0.05)
    for px, py, g in ((63, 14, 180), (72, 17.5, 180), (66, -8, 180), (81, -4, 180), (92, 8, 180)):
        c, s = math.cos(math.radians(g)), math.sin(math.radians(g))
        chevrons(m, lambda u, v: Vector((px + u * c - v * s, py + u * s + v * c, z - 0.1)), -Z, 3 if px < 70 else 2, 5.4, 2.7, 1.15)
    # to the wall: the slab goes on as far as the piers, curved brackets carry it
    n = 9
    arc = [Vector((x, y, 0)) + Vector((math.cos(math.radians(g)) * (r - 0.7), math.sin(math.radians(g)) * (r - 0.7), 0)) for g in even(*NECK, (NECK[1] - NECK[0]) / n)]
    wall = [P(s, 0.8) for s in even(*ss, (ss[1] - ss[0]) / n)]
    f = lambda u, v: Vector((*arc_at(arc, u).lerp(arc_at(wall, u), v)[:2], z))
    slabs(m, FLOOR, f, [(0, 0.5, [i / 6 for i in range(7)]), (0.5, 1, [0, 0.09] + [(i + 0.5) / 6 for i in range(1, 5)] + [0.91, 1])], -Z, scale=lambda v: 60, gap=0.12, bend_=1, seed=91)
    k = len(arc)
    pts = [Vector((p.x, p.y, top)) for p in arc + wall[::-1]]
    facing(m, STONE, pts, [(i, i + 1, 2 * k - 2 - i, 2 * k - 1 - i) for i in range(k - 1)], Z)
    for a, b, q in ((arc[0], wall[0], 1), (arc[-1], wall[-1], -1)):
        ln = [Vector((p.x, p.y, top)) for p in (a, a.lerp(b, 0.5), b)]
        mid = Vector((x + 25, y, top - 3))
        loft(m, STONE, [[p + r_ * q * o + Z * h for o, h in sec[1:]] for p, (d, r_) in zip(ln, along(ln))], [mid] * 3, smooth=20)
    for s, reach, low in ((PIERS[4] + 1, 17, 27), (PIERS[5], 19, 30), (PIERS[6] - 1, 17, 27)):
        n_ = (P(s) - Vector((x, y, 0))).normalized()
        q = P(s, 0.6)
        bracket(m, (q.x, q.y, z - low), (q.x - n_.x * reach, q.y - n_.y * reach, z), 1.7, 8)
        m.lamp((q.x - n_.x * 3, q.y - n_.y * 3, z - low + 3), 14, 0.5)
    rail(m, ring_line((x, y, top), r - 1.2, NECK[1] - 4, 360 + NECK[0] + 4, 8), every=22)
    for i, g in enumerate((70, 112, 150, 186, 226, 262, 296)):
        w = 8 + 5 * (i % 2)
        green(m, ring_line((x, y, top + 0.6), r + 0.2, g - w, g + w, 5), 12 + 4 * (i % 3), seed=50 + i * 3, size=2.6)
    hook(m)


def hook(m):
    """The anchor for the line: a plate of brass under the rim of D with a light and a ring."""
    x, y, z = HOOK.x, HOOK.y, UNDER
    m.lathe(BRASS, [(3.4, z), (3.4, z - 0.45), (2.7, z - 0.75), (2.0, z - 0.75)][::-1], (x, y, 0), 16, smooth=30, ao=False)
    m.lathe("LampLit", [(1.0, z - 0.6), (2.0, z - 0.6)], (x, y, 0), 16, smooth=30, ao=False)
    m.lathe(BRASS, [(1.05, z), (1.05, z - 1.1), (0, z - 1.3)][::-1], (x, y, 0), 12, smooth=30, ao=False)
    m.ring(BRASS, (x, y, z - 2.7), 1.5, [(-0.3, -0.3), (0.3, -0.3), (0.3, 0.3), (-0.3, 0.3)], (0.3, 1, 0), 18, smooth=30, ao=False)
    m.lamp((x, y, z - 2), 8, 0.6)


def wings(m):
    """Two slabs that stand out from the ends of the training wall: floors for whoever falls sideways. The faces look at each other."""
    z0, z1 = WING_Z
    for y, way in WINGS:
        w = Vector((0, way, 0))
        wall = P(s_y(y, True)).x  # where the face meets the training wall
        back = P(s_y(y - way * 4, True)).x
        tip = WING_X - 1.1
        us = [wall] + even(wall + 8.2, tip, 7.6)
        rows = []
        for j, (a, b) in enumerate(((z0, 17.5), (17.5, 27.0), (27.0, 36.5), (36.5, z1))):
            rows.append((a, b, us if j % 2 else [wall] + even(wall + 4.6, tip, 7.6)))
        slabs(m, STONE, lambda u, v: Vector((u, y, v)), rows, w, gap=0.13, joint=0.62, tone=(0.94, 1.0), seed=95 + way)
        flat = lambda mat, a, b, lift: patch(m, mat, [(wall, y + way * lift, a), (tip, y + way * lift, a), (tip, y + way * lift, b), (wall, y + way * lift, b)], w)
        flat(BRASS, 13.0, 13.6, 0.09)
        flat("GlowTeal", 15.0, 15.4, 0.09)
        flat("GlowTeal", 43.6, 44.0, 0.09)
        flat(BRASS, 45.4, 46.0, 0.09)
        x = (wall + tip) / 2
        if way < 0:
            chevrons(m, lambda u, v: Vector((x + u, y + way * 0.1, 29.5 + v)), w, 3, 9.5, 4.2, 1.7)  # out into the chamber
        else:
            chevrons(m, lambda u, v: Vector((x + v, y + way * 0.1, 29.5 - u)), w, 3, 9.5, 4.2, 1.7)  # down
        # the free edge, the back, top and underside
        e = lambda u, d: Vector((u, y - way * d, 0))
        plan = [e(tip, 0), e(tip + 0.75, 0.35), e(WING_X, 1.2), e(WING_X, 2.8), e(tip + 0.75, 3.65), e(tip, 4), e(back - 0.5, 4)]
        levels = [z0, 17.5, 27.0, 36.5, z1]
        loft(m, STONE, [[p + Z * h for h in levels] for p in plan], [e(x, 2) + Z * 29] * len(plan), smooth=20)
        for h, up in ((z0, -1), (z1, 1)):
            pts = [Vector((wall - 0.5, y, h))] + [p + Z * h for p in plan]
            facing(m, STONE, pts, [tuple(range(len(pts)))], Z * up)
        for a, b in ((13.4, 14.2), (44.8, 45.6)):
            loft(m, BRASS, [[p + Z * a, p + Z * b] for p in [q + (q - e(x, 2)).normalized() * 0.1 for q in plan]], [e(x, 2) + Z * 29] * len(plan), smooth=20, ao=False)
        patch(m, "LampLit", [(WING_X + 0.07, y - way * a, h) for a, h in ((1.55, 17), (2.45, 17), (2.45, 42), (1.55, 42))], (1, 0, 0))
        for h in (19, 29, 39):
            m.lamp((WING_X + 1.5, y - way * 2, h), 8, 0.35)
        # it is held from behind, above the heads of those who walk below: curved gussets to the wall
        for h in (18.0, 41.0):
            run = 11.0
            foot = P(s_y(y - way * 8.0, True)).x
            pts = [(foot + (back + run - foot) * (1 - math.cos(math.pi / 2 * i / 5)), y - way * (8.0 - 4.0 * math.sin(math.pi / 2 * i / 5))) for i in range(6)]
            line = [Vector((a, b, h)) for a, b in pts]
            corner = Vector((back - 1.5, y - way * 4, h))
            loft(m, STONE, [[p - Z * 1.0, p + Z * 1.0] for p in line], [corner] * 6, smooth=30)
            for q in (-1, 1):
                facing(m, STONE, [corner + Z * q] + [p + Z * q for p in line], [(0, i, i + 1) for i in range(1, 6)], Z * q)
        yaw = 180 if way < 0 else 0
        trough(m, (WING_X - 6.5, y - way * 2.3, z1), 5.2, 2.4, 1.9, yaw, seed=33 + way, hang=9)


def slender(m, at, top, r=0.8):
    """A slim column with a band of brass and a spreading head."""
    x, y, z = at
    h = top - z
    m.lathe(STONE, [(r * 1.8, 0), (r * 1.8, 0.9), (r * 1.15, 1.5), (r, 2.4), (r * 0.9, h - 7), (r * 0.95, h - 5), (r * 1.6, h - 2.4), (r * 3.4, h)], at, 8, smooth=30)
    m.lathe(BRASS, [(r * 0.9, h - 6.4), (r * 1.3, h - 6.3), (r * 1.3, h - 5.6), (r * 0.9, h - 5.5)], at, 8, smooth=30, ao=False)


def galleries(m):
    """C: the crescent in the north and the shorter one above it."""
    a, b = FLIGHTS[-1][2], C_WEST
    band(m, a, b, 12.0, GALLERY, seed=3, step=7.4, light=(8.5, 6.2))
    for i, s in enumerate(PIERS):
        if a + 2 < s < b + 6:
            bracket(m, P(s, 0.6, GALLERY - 19), P(s, -10.4, GALLERY - 3.5), 1.15, 5)
            m.lamp(P(s, -2.5, GALLERY - 17), 9, 0.35)
    rail(m, [P(s, -11.4, GALLERY) for s in even(a, b, 5.6)], every=17.4)
    a2 = C2_S[0]
    band(m, a2, b, 10.0, UPPER, thick=3.0, seed=4, step=7.4, light=(8.0, 6.7))
    rail(m, [P(a2 + 0.6, o, UPPER) for o in (-0.5, -4.7)] + [P(a2 + 0.7, -9.4, UPPER)] + [P(s, -9.4, UPPER) for s in even(a2 + 5, b, 6.0)], every=18.0)
    loft(m, STONE, [[P(a2, o, UPPER), P(a2 - 0.4, o, UPPER - 0.3), P(a2 - 0.4, o, UPPER - 1.0), P(a2, o, UPPER - 1.3), P(a2, o, UPPER - 3.0)] for o in (-10, 0.8)], [P(a2 + 3, o, UPPER - 1.5) for o in (-10, 0.8)])
    for i, s in enumerate(PIERS):
        if a2 < s < b:
            slender(m, P(s, -8.6, GALLERY), UPPER - 3.0)
            bracket(m, P(s, 0.6, UPPER - 12), P(s, -7.6, UPPER - 3.0), 0.9, 4, brass=False)
            lo, hi = s + 3.0, PIERS[min(23, i + 1)] - 3.0
            if hi < b + 6:
                rail(m, [P(q, 0.3, UPPER) for q in even(lo, hi, 11)], every=60, posts=False, kerb=False, step=20)
    # green on the edges and in planters between the piers
    for i, s in enumerate((279, 298, 318, 338, 360, 381, 402, 414)):
        n_ = N(s)
        yaw = math.degrees(math.atan2(n_.y, n_.x)) - 90
        if i % 2 == 0:
            trough(m, P(s, -1.6, GALLERY), 6.4, 2.6, 2.3, yaw, seed=70 + i, flowers="#f3b3bd" if i % 4 == 0 else None)
        green(m, [P(s + d, -12.2, GALLERY + 0.7) for d in ((4, -4) if i % 2 else (6, 0, -6))], 7 + 3 * (i % 3), seed=80 + i * 2)
    for i, s in enumerate((296, 314, 333, 358, 385, 409)):
        n_ = N(s)
        green(m, [P(s + d, -10.2, UPPER + 0.7) for d in (4.5, -4.5)], 9 + 3 * (i % 2), seed=110 + i)
        if i % 2:
            trough(m, P(s, -1.6, UPPER), 6.4, 2.4, 2.3, math.degrees(math.atan2(n_.y, n_.x)) - 90, seed=120 + i)


# --- the winding stair -----------------------------------------------------------------------------------------------------------------------

def _turns():
    """Start and arrival angles of the winding stair, seen from its middle, in degrees; it climbs clockwise or not as the way is longer."""
    a = P(HELIX_S + 12.5, -6.0) - HELIX
    b = P(C_WEST - 1, -6.0) - HELIX
    ga, gb = math.degrees(math.atan2(a.y, a.x)), math.degrees(math.atan2(b.y, b.x))
    inner = (gb - ga) % 360  # counter-clockwise from the walk to the gallery
    return ga, inner


H_FROM, H_ARC = _turns()
H_REST = 26.0  # half of a landing, in degrees


def helix_height(g):
    """Height after g degrees of turning (0: at the walk)."""
    one = 360 + H_ARC
    a, b = H_REST, one - H_REST
    c, d = one + H_REST, one + 360 - H_REST
    if g <= a:
        return 0.0
    if g < b:
        return GALLERY * (g - a) / (b - a)
    if g <= c:
        return GALLERY
    if g < d:
        return GALLERY + (UPPER - GALLERY) * (g - c) / (d - c)
    return UPPER


def helix_point(g, r, h=0.0):
    a = math.radians(H_FROM + g)
    return Vector((HELIX.x + math.cos(a) * r, HELIX.y + math.sin(a) * r, helix_height(g) + h))


def loose_ends():
    """Rails where the ledge and the galleries end beside the landings of the winding stair, towards the wall."""
    one = 360 + H_ARC
    out = [[P(HELIX_S + 10.4, 0.3, 0), helix_point(-H_REST + 1, H_OUT + 0.5), helix_point(-H_REST + 1, H_IN + 0.2)]]
    out.append([P(C_WEST - 0.4, 0.3, GALLERY), helix_point(one + 24, H_OUT + 0.5)])
    out.append([P(C_WEST - 0.4, 0.3, UPPER), helix_point(one + 360 + H_REST - 1, H_OUT + 0.5), helix_point(one + 360 + H_REST - 1, H_IN + 0.2)])
    return out


def winding(m):
    """From the end of the training wall up to both galleries, around one slender shaft."""
    one = 360 + H_ARC
    parts = [(-H_REST, H_REST, 0.0, 0), (H_REST, one - H_REST, 0.0, 44), (one - H_REST, one + H_REST, GALLERY, 0), (one + H_REST, one + 360 - H_REST, GALLERY, 30), (one + 360 - H_REST, one + 360 + H_REST, UPPER, 0)]
    ri, ro = H_IN, H_OUT
    at = lambda g, r, z: Vector((HELIX.x + math.cos(math.radians(H_FROM + g)) * r, HELIX.y + math.sin(math.radians(H_FROM + g)) * r, z))
    treads, rises, nose, tv, rv, nv = [], [], [], [], [], []
    for g0, g1, h, n in parts:
        if not n:
            slabs(m, FLOOR, lambda u, v: at(u, v, h), [(ri, ro, even(g0, g1, 17.4))], Z, scale=lambda v: 0.18, seed=int(h) + 7)
            continue
        rise = (helix_height(g1) - h) / n
        for k in range(n):
            a, b = g0 + (g1 - g0) * k / n, g0 + (g1 - g0) * (k + 1) / n
            z0, z1 = h + rise * k, h + rise * (k + 1)
            q = len(tv)
            tv += [at(a, ri, z1), at(a, ro, z1), at(b, ro, z1), at(b, ri, z1)]
            treads.append((q, q + 1, q + 2, q + 3))
            q = len(rv)
            rv += [at(a, ri, z0), at(a, ro, z0), at(a, ro, z1 - 0.2), at(a, ri, z1 - 0.2)]
            rises.append((q, q + 1, q + 2, q + 3))
            q = len(nv)
            nv += [at(a, ri, z1 - 0.2), at(a, ro, z1 - 0.2), at(a, ro, z1), at(a, ri, z1)]
            nose.append((q, q + 1, q + 2, q + 3))
    back = lambda p: Vector((p.y - HELIX.y, -(p.x - HELIX.x), 0))
    o = facing(m, STONE, tv, treads, Z, ao=False)
    m.tint(o, lambda p: (0.95, 0.93, 0.88))
    o = facing(m, STONE, rv, rises, back, ao=False)
    m.tint(o, lambda p: (0.82, 0.79, 0.73))
    facing(m, BRASS, nv, nose, back, ao=False)
    end = one + 360 + H_REST
    gs = even(-H_REST, end, 18.0)
    # the string outside with its brass, the flaring underside down to the shaft, the string inside
    sec = [(ro, -0.3), (ro, 1.15), (ro + 0.9, 1.15), (ro + 1.1, 0.9), (ro + 1.1, 0.0), (ro + 0.8, -0.3), (ro + 0.8, -1.6), (ro - 0.8, -2.4), (ri, -4.6), (2.2, -10.0)]
    loft(m, STONE, [[helix_point(g, r, h) for r, h in sec] for g in gs], [helix_point(g, ro - 2, -0.9) for g in gs], smooth=25)
    loft(m, BRASS, [[helix_point(g, r, h) for r, h in ((ro + 1.16, 0.15), (ro + 1.16, 0.65))] for g in gs], [helix_point(g, ro, 0) for g in gs], smooth=25, ao=False)
    loft(m, STONE, [[helix_point(g, r, h) for r, h in ((ri, -0.3), (ri, 1.0), (ri - 0.8, 1.0), (2.0, 0.0))] for g in gs], [helix_point(g, ri - 0.6, -0.9) for g in gs], smooth=25)
    # rails, open where the walk and the galleries arrive
    def handrail(r, a, b, every):
        line = [helix_point(g, r, 0.6) for g in even(a, b, 18.0)]
        rail(m, line, every=every, posts=False, kerb=False, step=30, mid=r > 10)
    gap = 24.0
    handrail(ro + 0.45, gap, one - gap, 60)
    handrail(ro + 0.45, one + gap, one + 360 - gap, 60)
    handrail(ri - 0.4, -H_REST, end, 80)
    for line in loose_ends():
        rail(m, line, every=60, posts=False, kerb=False, step=20)
    for g in (gap, one - gap, one + gap, one + 360 - gap):
        p = helix_point(g, ro + 0.4)
        post(m, p, H_FROM + g + 90, 4.4, 1.8)
    # the shaft
    x, y = HELIX.x, HELIX.y
    m.lathe(STONE, [(4.4, LOW), (4.4, LOW + 3), (3.2, LOW + 4.5), (2.5, LOW + 6), (2.3, -20), (2.3, 30), (2.2, UPPER + 5), (2.2, UPPER + 8.4), (3.0, UPPER + 9.6), (3.0, UPPER + 10.6), (1.2, UPPER + 12), (0, UPPER + 12.4)], (x, y, 0), 12, smooth=30)
    m.lathe(BRASS, [(2.3, UPPER + 7.2), (2.75, UPPER + 7.4), (2.75, UPPER + 8.2), (2.3, UPPER + 8.4)], (x, y, 0), 12, smooth=30, ao=False)
    m.ball(BRASS, (x, y, UPPER + 14.4), 2.2, 12, 8, ao=False)
    m.ring(BRASS, (x, y, UPPER + 14.4), 3.4, [(-0.18, -0.18), (0.18, -0.18), (0.18, 0.18), (-0.18, 0.18)], (0.4, 0.2, 1), 24, smooth=30, ao=False)


def build():
    m = Big("InstituteDecks")
    entry(m)
    walk(m)
    walk_rails(m)
    pad(m)
    landing(m)
    inverted(m)
    galleries(m)
    winding(m)
    wings(m)
    return m
