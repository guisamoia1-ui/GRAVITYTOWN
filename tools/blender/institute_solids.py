"""The Gravity Institute, part 6: its collision boxes, for the whole building, written with the model Institute. Floors have exactly the
drawn height; stairs are leaning boxes; the bays stay open."""
from institute_shape import *
import institute_hall as hall
import institute_decks as decks
import institute_outside as outside

FLAT = Vector((0, 0, 1))


def run(m, a, b, wide, hi, lo, more=0.0, shift=0.0):
    """A box along the line a-b, from `lo` to `hi` over it, `wide` across, moved `shift` to its left; it leans if the line climbs."""
    a, b = Vector(a), Vector(b)
    d = b - a
    left = Vector((-d.y, d.x, 0)).normalized()
    at, long_ = (a + b) / 2 + left * shift, d.length + more
    if abs(d.z) < 1e-6:
        m.solid(at.x, at.z + (hi + lo) / 2, -at.y, long_, hi - lo, wide, math.degrees(math.atan2(d.y, d.x)))
    else:
        x = d.normalized()
        z = x.cross(left)
        f = Matrix((x, left, z)).transposed().to_4x4()
        f.translation = at + z * (hi + lo) / 2
        m.solid_frame(f, (long_, wide, hi - lo))


def curve(m, a, b, o0, o1, hi, lo, step=16.0, z=lambda s: 0.0, more=None):
    """Boxes along the wall from s = a to b between the lines o0 and o1; every one lies in the middle of its piece of the curve."""
    ss = even(a, b, step)
    om = (o0 + o1) / 2
    for s, t in zip(ss, ss[1:]):
        p, q = P(s, om, z(s)), P(t, om, z(t))
        flat = lambda v: Vector((v.x, v.y, 0))
        longest = max((P(t, o) - P(s, o)).length for o in (o0, o1))
        sag = (P((s + t) / 2, om) - flat((p + q) / 2)).length
        run(m, p, q, o1 - o0, hi, lo, longest - flat(q - p).length + 0.04 if more is None else more, -sag / 2 if t > s else sag / 2)


def disc(m, at, r, top, thick, n=5):
    """A round floor as n boxes through its middle: a figure of 2n sides, half of its error inside the circle, half outside."""
    r *= 2 / (1 + math.cos(math.pi / 2 / n))
    for i in range(n):
        m.solid(at[0], top - thick / 2, -at[1], 2 * r * math.cos(math.pi / 2 / n), thick, 2 * r * math.sin(math.pi / 2 / n), 180 * i / n)


def edge(m, a, b, deep, top, thick, out=0.3):
    """A floor whose outer edge is the line a-b (the floor lies to its left)."""
    run(m, (a[0], a[1], top), (b[0], b[1], top), deep + out, 0, -thick, 0, (deep - out) / 2)


def fence(m, line, high=3.3, wide=0.6, low=0.0, more=0.3):
    for a, b in zip(line, line[1:]):
        run(m, a, b, wide, high, low, more)


def block(m, x0, x1, y0, y1, z0, z1):
    m.solid((x0 + x1) / 2, (z0 + z1) / 2, -(y0 + y1) / 2, x1 - x0, z1 - z0, y1 - y0)


# --- the shell ------------------------------------------------------------------------------------------------------------------------------

def shell(m):
    for i, s in enumerate(PIERS):
        top = 132.0 if i in (0, 23) else 118.0  # two of them carry a cupola
        inside = i in range(17, 20)  # these stand in the training wall
        p, n = P(s), N(s)
        yaw = math.degrees(math.atan2(n.y, n.x))
        o0, o1 = 3.4 if inside else -0.3, 9.6
        c = p + n * (o0 + o1) / 2
        m.solid(c.x, (LOW + top) / 2, -c.y, o1 - o0, top - LOW, 5.8, yaw)
    # the ring beam with what is over the points of the arches; the sills with what is over the lower arcade
    for i in range(25):
        a, b = (PIERS[i], PIERS[i + 1]) if i < 23 else ((-PIERS[0], 0.0) if i == 23 else (0.0, PIERS[0]))
        curve(m, a, b, 0.4, 7.8, 118.3, 95.6, 99)
        if i not in WALL:
            curve(m, a, b, 0.8, 7.2, 0.0, -16.8, 99)
        if i in NORTH:
            curve(m, a, b, 0.8, 7.4, hall.SILL + 0.7, 40.2, 99)
    # B: the track in fine pieces, the wall over it
    curve(m, *WALL_S, 0.0, 7.0, 48.0, -14.0, 8.1)
    curve(m, *WALL_S, 3.0, 7.2, 96.0, 48.0, 23)
    for y, way in WINGS:
        wall = P(s_y(y, True)).x - 1.5
        block(m, wall, WING_X, min(y, y - way * 4), max(y, y - way * 4), *WING_Z)
        ends = sorted((y - way * 3.5, y - way * 8.0))
        block(m, P(s_y(y - way * 8, True)).x - 1, -99.0, *ends, 17.0, 19.0)  # its lower gusset


def roof(m):
    """A box on every pane (the same facets as the drawn glass); around the eye, where they are narrow and flat, one for two panes."""
    ts = hall.TS
    for j, (t0, t1) in enumerate(zip(ts, ts[1:])):
        by = 2 if j >= len(ts) - 3 else 1
        for k in range(0, 25, by):
            e = min(k + by, 25)
            a, b = ((hall.roof(k, t) + hall.roof(e, t)) / 2 for t in (t0, t1))
            if e - k == 2:  # between the chord and the rib in the middle
                a, b = ((v + hall.roof(k + 1, t)) / 2 for v, t in ((a, t0), (b, t1)))
            x = (b - a).normalized()
            side = hall.roof(e, t0) - hall.roof(k, t0)
            y = (side - x * side.dot(x)).normalized()
            n = x.cross(y)
            if n.z < 0:
                y, n = -y, -n
            f = Matrix((x, y, n)).transposed().to_4x4()
            f.translation = (a + b) / 2 + n * 1.2
            m.solid_frame(f, ((b - a).length + 0.8, side.length + 0.3, 2.4))
    # the pane in the eye, and what hangs from it
    disc(m, EYE, EYE_R, 174.4, 2.0, 4)
    m.solid(EYE[0], 166.4, -EYE[1], 9.4, 2.0, 9.4)
    m.solid(EYE[0], 154.5, -EYE[1], 3.0, 37.0, 3.0)


def portal(m):
    for q in (-1, 1):
        lo, hi = sorted((q * 15.0, q * 30.0))
        block(m, lo, hi, -112, -98, -16.8, hall.BLOCK_TOP + 0.6)
        lo, hi = sorted((q * 11.6, q * 15.0))
        block(m, lo, hi, -112, -98, 43.5, 50.0)
    block(m, -15, 15, -112, -98, 50.0, hall.BLOCK_TOP + 0.6)


# --- the floors inside ----------------------------------------------------------------------------------------------------------------------

def floors(m):
    # A, back through the portal
    disc(m, ENTRY, ENTRY_R, 0.0, 5.0)
    block(m, -27, 27, -99, -72, -5, 0)
    block(m, -16.5, 16.5, -112.2, -98.5, -5, 0)
    # the walk in the west; in the east it climbs
    w = WALK
    curve(m, ROUND - 24, HELIX_S + 10, -w, 1.0, 0, -3.5, 20)
    flats = [(20.0, decks.FLIGHTS[0][0])] + [(decks.FLIGHTS[i][2], decks.FLIGHTS[i + 1][0]) for i in range(5)]
    for i, (a, b) in enumerate(flats):
        n = decks.FLIGHTS[i]
        half = (n[2] - n[0]) / n[4] / 2
        before = 0 if i == 0 else (decks.FLIGHTS[i - 1][2] - decks.FLIGHTS[i - 1][0]) / decks.FLIGHTS[i - 1][4] / 2
        curve(m, a - before - 0.3, b - half + 0.3, -w, 1.0, n[1], n[1] - 3.5, 15)
    for a, h0, b, h1, n in decks.FLIGHTS:
        half = (b - a) / n / 2  # the slope runs through the middle of the steps
        a, b = a - half, b - half
        curve(m, a, b, -w, 1.0, 0, -3.0, 99, lambda s: h0 + (h1 - h0) * (s - a) / (b - a), 0.1)
    # C and the crescent above it
    curve(m, decks.FLIGHTS[-1][2] - 1, decks.C_WEST, -12.0, 1.0, GALLERY, GALLERY - 3.5, 20)
    curve(m, C2_S[0], decks.C_WEST, -10.0, 1.0, UPPER, UPPER - 3.0, 20)
    # E and D with their necks
    disc(m, DECK_E, DECK_R, LANDING, 5.0)
    neck(m, DECK_E, DECK_R - 0.6, decks.E_S, -w, LANDING, 5.0)
    disc(m, DECK_D, DECK_DR + 0.2, DECK_D.z, DECK_D.z - UNDER)
    neck(m, DECK_D, DECK_DR - 0.7, (150.0, 207.0), 0.8, DECK_D.z, DECK_D.z - UNDER)
    for s in (PIERS[4] + 1, PIERS[5], PIERS[6] - 1):  # the brackets under D, where they are thick
        p = P(s, 0.4)
        d = (Vector((DECK_D.x, DECK_D.y, 0)) - P(s)).normalized()
        run(m, p + FLAT * 91, p + d * 6.5 + FLAT * 91, 3.4, 11, -7)
    m.solid(HOOK.x, 101.6, -HOOK.y, 4.6, 0.9, 4.6)
    disc(m, PAD, PAD_R, PAD.z + 0.3, 3.6, 4)
    # their columns
    for c, r, top in ((ENTRY, 4.6, -16), (DECK_E, 5.0, 8), (PAD, 2.6, -9)):
        m.solid(c.x, (LOW + top) / 2, -c.y, r * 1.8, top - LOW, r * 1.8)


def neck(m, deck, r, ss, off, top, thick):
    """The floor between a round deck and the wall: a box along each of its free edges and one between them."""
    a0, a1 = (deck + Vector((math.cos(math.radians(g)) * r, math.sin(math.radians(g)) * r, 0)) for g in decks.NECK)
    b0, b1 = P(ss[0], off), P(ss[1], off)
    out = lambda a, b: b + (b - a).normalized() * 1.5
    edge(m, a0, out(a0, b0), 9, top, thick, 0.1)
    edge(m, out(a1, b1), a1, 9, top, thick, 0.1)
    x1 = P((ss[0] + ss[1]) / 2, off).x
    block(m, a0.x - 4, x1 + 0.4, a0.y + 1.0, a1.y - 1.0, top - thick, top)
    block(m, a0.x + 4, x1 - 2.0, b0.y + 7, b1.y - 7, top - thick, top)


def winding(m):
    one = 360 + decks.H_ARC
    rest = decks.H_REST
    r = (H_IN + H_OUT) / 2 + 0.2
    for a, b in ((-rest, rest), (rest, one - rest), (one - rest, one + rest), (one + rest, one + 360 - rest), (one + 360 - rest, one + 360 + rest)):
        climbs = abs(decks.helix_height(b) - decks.helix_height(a)) > 1
        # the slope lies in the middle of the steps: half a step lower than their edges
        gs = even(a, b, 30.0)
        for g, h in zip(gs, gs[1:]):
            p, q = decks.helix_point(g, r), decks.helix_point(h, r)
            wedge = 2 * (H_OUT + 0.4) * math.tan(math.radians((h - g) / 2)) - Vector((q.x - p.x, q.y - p.y, 0)).length
            run(m, p, q, H_OUT - H_IN + 0.9, 0.35 if climbs else 0, -2.0, wedge * (0.8 if climbs else 1.0), 0)
    # the rail outside, and the string inside with its rail
    gap = 24.0
    for a, b in ((gap, one - gap), (one + gap, one + 360 - gap)):
        fence(m, [decks.helix_point(g, H_OUT + 0.6, 0.6) for g in even(a, b, 45.0)], 3.3, 0.6, -1.0, 0.2)
    gs = even(-rest, one + 360 + rest, 60.0)
    for g, h in zip(gs, gs[1:]):  # upright: leaning ones would reach over the steps
        p, q = decks.helix_point(g, 4.6), decks.helix_point(h, 4.6)
        run(m, (p.x, p.y, 0), (q.x, q.y, 0), 4.4, q.z + 2.6, p.z - 2.0, 0.6)
    m.solid(HELIX.x, (LOW + UPPER + 11) / 2, -HELIX.y, 4.4, UPPER + 11 - LOW, 4.4)


# --- rails and planters ----------------------------------------------------------------------------------------------------------------------

def rails(m):
    x, y = ENTRY.x, ENTRY.y
    r = ENTRY_R - 1
    ye, yw = (P(decks.edge_of(q * 27, -WALK, q), -WALK).y for q in (1, -1))
    fence(m, [Vector((r, ye + 1, 0))] + decks.ring_line((x, y, 0), r, 0, 180, 12) + [Vector((-r, yw + 1, 0))])
    w = WALK - 0.5
    ring = lambda at, r, a, b, step: decks.ring_line(at, r, a, b, step)
    gate = [solve(lambda s: (P(s, -w) - PAD).length - PAD_R - 0.4, a, b) for a, b in ((ROUND - 60, decks.s_mid()), (decks.s_mid(), 560))]
    fence(m, [P(s, -w) for s in even(decks.edge_of(-26, -w, -1), gate[0], 16)])
    fence(m, [P(s, -w) for s in even(gate[1], HELIX_S + 11.5, 17)])
    # east: over the kerb, bent where the stairs begin and end
    fence(m, [P(s, -w, decks.level(s)) for s in [decks.edge_of(26, -w, 1)] + [v for f in decks.FLIGHTS[:4] for v in (f[0], f[2])] + [decks.E_S[0]]], 3.5)
    fence(m, [P(s, -w, decks.level(s)) for s in (decks.E_S[1], 222.0, 239.0, 244.5, 261.5)], 3.5)
    # brass between the piers behind the walk
    for i in decks.BACK_RAILS:
        lo, hi = PIERS[i] + 2.6, PIERS[i + 1] - 2.6
        z = decks.level if i < 7 else (lambda s: 0.0)
        cuts = [lo] + [v for f in decks.FLIGHTS for v in (f[0], f[2]) if lo + 1.5 < v < hi - 1.5 and i < 7] + [hi]
        if len(cuts) == 2:
            cuts = even(lo, hi, 14)
        fence(m, [P(s, 0.3, z(s)) for s in cuts])
    a, b = decks.FLIGHTS[-1][2], decks.C_WEST
    fence(m, [P(s, -11.4, GALLERY) for s in even(a, b, 20)])
    a2 = C2_S[0]
    fence(m, [P(a2 + 0.6, -0.5, UPPER), P(a2 + 0.7, -9.4, UPPER)] + [P(s, -9.4, UPPER) for s in even(a2 + 1, b, 20)[1:]])
    for i, s in enumerate(PIERS):
        if a2 < s < b and PIERS[i + 1] - 3 < b + 6:
            fence(m, [P(s + 2.6, 0.3, UPPER), P(PIERS[i + 1] - 2.6, 0.3, UPPER)])
    n0, n1 = decks.NECK
    for p, q in ((-118, n0 - 3), (n1 + 3, 128)):
        fence(m, ring(DECK_E, DECK_R - 1, p, q, 14))
    fence(m, ring(DECK_D, DECK_DR - 1.2, n1 - 4, 360 + n0 + 4, 17))
    out = math.degrees(math.atan2(*reversed((P(decks.s_mid()) - PAD)[:2])))
    for a, b in ((out + 62, -28), (118, out + 298)):
        fence(m, ring(PAD + FLAT * 0.3, PAD_R - 0.8, a, b, 9))
    for line in decks.loose_ends():
        fence(m, line)
    # planters
    for q in (-1, 1):
        m.solid(q * 21.3, 1.4, 94.9, 6.2, 2.8, 3.4)
        m.solid(q * 23.6, 1.3, 76.5, 2.8, 2.6, 5.2)
    for g, wide in ((-128, 5.4), (138, 5.4), (-62, 6.0), (70, 6.0)):
        r = DECK_R - (3.4 if abs(g) < 100 else 2.0)
        c, s = math.cos(math.radians(g)), math.sin(math.radians(g))
        m.solid(DECK_E.x + c * r, LANDING + 1.3, -(DECK_E.y + s * r), wide, 2.6, 3.0, g + 90)


# --- outside ---------------------------------------------------------------------------------------------------------------------------------

def approach(m):
    f, h, go, half = (outside.STAIR[k] for k in ("foot", "head", "run", "half"))
    step = go / (outside.STEPS / 2)
    for y0, z0 in ((f, -14.0), (h - go, -7.0)):  # the slope runs through the middle of the steps
        run(m, (0, y0 - step / 2, z0), (0, y0 + go - step / 2, z0 + 7.0), half * 2, 0, -3.0)
    block(m, -half, half, f + go - step / 2, h - go, -10, -7.0)
    block(m, -half, half, h - step / 2 - 0.2, h + 0.5, -5, 0)
    ys = [f, f + go, h - go, h]
    for q in (-1, 1):
        for a, b in zip(ys, ys[1:]):
            line = [Vector((q * (half + 2.8), y, outside.stair_line(y) + 2.0)) for y in (a, b)]
            run(m, *line, 5.6, 0, -9.0)
            if a > f:
                run(m, *(p - Vector((q * 1.8, 0, 0)) for p in line), 0.6, 2.8, 0)
        m.solid(q * (half + 2.8), -10.6, -(f + 1.6), 7.8, 7.6, 7.4)
        m.solid(q * 34, -11.9, 161, 5.8, 4.2, 5.8)
        m.solid(q * 34, 9.0, 161, 1.6, 38.0, 1.6)
        inner = 7.0
        for off, z, end in outside.TERRACES:
            start = solve(lambda s: P(s, off).x - 27.3, 2, 60)
            way = (lambda s: s) if q > 0 else (lambda s: ROUND - s)
            curve(m, way(start), way(end), inner, off - 0.6, z, z - 6.8, 34)
            curve(m, way(start), way(end), off - 1.2, off + 0.4, z + 3.8, z - 1.0, 34)
            inner = off - 1.0


def build(m):
    """Writes the boxes into the model m."""
    m.solids = []
    count = {}
    for part in (shell, roof, portal, floors, winding, rails, approach):
        n = len(m.solids)
        part(m)
        count[part.__name__] = len(m.solids) - n
    # the globe of the core: nothing of it reaches out of a ball of 17
    x, y, z = CORE
    m.solid(x, z, -y, 22.0, 13.4, 22.0)
    m.solid(x, z, -y, 16.4, 25.0, 16.4, 45)
    print("[gt] solids", len(m.solids), count)
    assert len(m.solids) <= 520
    return m.solids
