"""The sheet of real leaves (board S061-V06 TREE, GRASS, ROCK): every cell is a small scene of modelled leaves, blades or petals,
lit once and seen from straight above, with the gaps between them cut out. `blend.sh boughs`.

The picture is grey. The vertices of a card bring the colour (Model.boughs), so one sheet serves every species and one draw call
a whole wood. Written to assets/gravity-town/sheets/boughs.png; tools/build-art.ps1 packs it for the client (LeafArt.EncodeFile).

Cells, from the top left, four in a row:
  0 BROAD   a rosette of lobed leaves, the outside of a crown      1 HANG    the same leaves hanging from a twig
  2 OLIVE   narrow leaves on thin twigs                             3 PLUME   upright sprays of a cypress
  4 CHERRY  blossom in bunches with a few leaves                    5 RACEME  a hanging raceme of wisteria
  6 BLADES  long arching blades of grass                            7 TURF    short thick grass with seed heads
  8 DAISY   white stars over low leaves                             9 SPIKE   lavender spikes between blades
 10 FERN    fronds that fan out                                    11 IVY     a curtain of ivy that hangs
 12 MASS    a whole clump of small leaves, for a distance          13 MASS2   another one, looser
 14 CLOUD   a whole clump of blossom, for a distance               15 DAPPLE  the light that falls through a crown"""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(__file__))
from gtlib import *

CELL, ROOM = 4.0, 1.86  # a cell is 4 wide; nothing reaches further than ROOM from its middle
OUT = os.path.join(ROOT, "assets", "gravity-town", "sheets", "boughs.png")

# half an outline of a leaf: (along, out)
LOBED = [(0.0, 0.012), (0.1, 0.02), (0.12, 0.17), (0.2, 0.32), (0.29, 0.26), (0.4, 0.31), (0.52, 0.39), (0.58, 0.26), (0.68, 0.23), (0.77, 0.22), (0.86, 0.1), (1.0, 0.0)]
OVAL = [(0.0, 0.012), (0.1, 0.02), (0.18, 0.17), (0.34, 0.27), (0.52, 0.27), (0.72, 0.18), (0.88, 0.07), (1.0, 0.0)]
NARROW = [(0.0, 0.01), (0.08, 0.05), (0.3, 0.11), (0.6, 0.11), (0.85, 0.05), (1.0, 0.0)]
IVY = [(0.0, 0.01), (0.12, 0.02), (0.1, 0.28), (0.22, 0.42), (0.36, 0.27), (0.5, 0.26), (0.72, 0.15), (1.0, 0.0)]
PETAL = [(0.0, 0.05), (0.2, 0.2), (0.5, 0.33), (0.8, 0.3), (0.97, 0.13), (1.0, 0.0)]


class Cell:
    def __init__(self, seed):
        self.rnd, self.verts, self.faces, self.light = random.Random(seed), [], [], []

    def leaf(self, at, turn, length, form, value=1.0, lift=0.0, fold=0.35, droop=0.5, roll=0.0, wide=1.0):
        """A leaf from `at` towards the angle `turn`; lift: how steeply it rises out of the sheet; fold: its two halves."""
        fwd, side, up = Vector((math.cos(turn), math.sin(turn), 0)), Vector((-math.sin(turn), math.cos(turn), 0)), Vector((0, 0, 1))
        base = len(self.verts)
        for t, w in form:
            bend = lift * t - droop * t * t
            mid = Vector(at) + (fwd * (t * math.cos(lift * 0.7)) + up * bend) * length
            out = w * length * wide
            for s in (1, -1):
                self.verts.append(mid + side * (s * out * math.cos(fold)) + up * (out * math.sin(fold) + s * out * roll))
                self.light.append(value * (0.86 + 0.14 * t))
            self.verts.append(mid)  # the rib is a little lighter than the halves
            self.light.append(min(1, value * 1.16))
        for i in range(len(form) - 1):
            a, b = base + i * 3, base + i * 3 + 3
            self.faces += [(a, a + 2, b + 2, b), (a + 2, a + 1, b + 1, b + 2)]

    def blade(self, foot, lean, tall, wide, value, curl=0.5, z=0.0):
        """A blade of grass: up the sheet, over to one side, narrower towards the tip."""
        base, n = len(self.verts), 7
        for i in range(n):
            t = i / (n - 1)
            x = foot[0] + lean * tall * (t ** 1.6) + curl * lean * tall * t ** 3
            y = foot[1] + tall * (t - 0.42 * abs(lean) * curl * 1.4 * t ** 3)
            w = wide * (1 - t ** 2.2) * (0.75 + 0.5 * min(1, t * 4)) + 0.004
            for s in (-1, 0, 1):
                self.verts.append(Vector((x + s * w, y - s * w * lean * 0.4, z + (0.5 - abs(s)) * w * 1.2 + 0.3 * t)))
                self.light.append(value * (0.5 + 0.56 * t) * (1.1 if s == 0 else 1))
        for i in range(n - 1):
            for k in range(2):
                a = base + i * 3 + k
                self.faces.append((a, a + 1, a + 4, a + 3))

    def twig(self, points, r, value=0.34):
        for a, b in zip(points, points[1:]):
            a, b = Vector(a), Vector(b)
            d = (b - a).normalized()
            s = Vector((-d.y, d.x, 0)) * r
            base = len(self.verts)
            for p, q in ((a, 1), (b, 0.8)):
                self.verts += [p - s * q, p + Vector((0, 0, r)), p + s * q]
                self.light += [value * 0.8, value, value * 0.8]
            self.faces += [(base, base + 1, base + 4, base + 3), (base + 1, base + 2, base + 5, base + 4)]

    def star(self, at, r, petals, value, form=PETAL, tilt=0.25, heart=None):
        spin = self.rnd.uniform(0, 6.28)
        for k in range(petals):
            self.leaf(at, spin + k * 2 * math.pi / petals, r, form, value * self.rnd.uniform(0.93, 1.04), tilt, 0.12, 0.3, self.rnd.uniform(-0.2, 0.2), 1.0 if petals < 7 else 0.55)
        if heart:
            base = len(self.verts)
            n = 7
            for i in range(n):
                a = i / n * 6.283
                self.verts.append(Vector(at) + Vector((math.cos(a) * r * 0.24, math.sin(a) * r * 0.24, r * 0.2)))
                self.light.append(heart)
            self.faces.append(tuple(base + i for i in range(n)))


def rosette(form, n, length, seed, fill=1.0, wide=1.0, clumps=None):
    """Leaves in bunches: the lower ones dark and further out, the upper ones light. Between the bunches one sees through."""
    c = Cell(seed)
    rnd = c.rnd
    clumps = clumps or [(0, 0, 0.9)] + [(math.cos(a) * 1.02, math.sin(a) * 1.02, 0.62) for a in [i * 2 * math.pi / 6 + 0.3 for i in range(6)]]
    for j, (cx, cy, cr) in enumerate(clumps):
        c.twig([(0, 0, -1.6), (cx * 0.6, cy * 0.6, -1.3), (cx, cy, -1.0)], 0.035)
        m = round(n * cr * cr / sum(q[2] ** 2 for q in clumps))
        for i in range(m):
            t = i / m
            a, d = i * 2.39996 + rnd.uniform(-0.3, 0.3), math.sqrt(rnd.uniform(0.02, 1)) * cr * (1.0 - 0.35 * t) * fill
            x, y = cx + math.cos(a) * d * 0.8, cy + math.sin(a) * d * 0.8
            turn = a + rnd.uniform(-0.7, 0.7)
            s = length * rnd.uniform(0.75, 1.15) * (1.0 - 0.12 * t)
            far = math.hypot(x + math.cos(turn) * s, y + math.sin(turn) * s)
            if far > ROOM:
                x, y = x * (1 - (far - ROOM) / max(0.3, math.hypot(x, y))), y * (1 - (far - ROOM) / max(0.3, math.hypot(x, y)))
                if math.hypot(x + math.cos(turn) * s, y + math.sin(turn) * s) > ROOM + 0.05:
                    continue
            c.leaf((x, y, -1.3 + 2.0 * t + rnd.uniform(-0.1, 0.1)), turn, s, form, (0.4 + 0.57 * t) * rnd.uniform(0.86, 1.1), rnd.uniform(0.0, 0.5), rnd.uniform(0.2, 0.5), rnd.uniform(0.35, 0.8), rnd.uniform(-0.35, 0.35), wide)
    return c


def broad():
    return rosette(LOBED, 64, 0.86, 3, 1.0, 1.12)


def hang():
    c = Cell(8)
    rnd = c.rnd
    for k, (x, sway, end) in enumerate(((-1.1, -0.35, -0.9), (-0.35, -0.1, -1.5), (0.45, 0.2, -1.3), (1.15, 0.3, -0.7))):
        line = [(x * 0.35, 1.8, 0)] + [(x * (0.5 + 0.5 * t) + sway * t, 1.8 + (end + 0.35 - 1.8) * t, 0.05 * k) for t in (0.3, 0.6, 1.0)]
        c.twig(line, 0.035)
        for i in range(17):
            t = (i + 0.4) / 17
            j = min(2, int(t * 3))
            p = Vector(line[j]).lerp(Vector(line[j + 1]), t * 3 - j)
            turn = -math.pi / 2 + (1 if i % 2 else -1) * rnd.uniform(0.35, 1.05)
            s = rnd.uniform(0.62, 0.84)
            e = (p.x + math.cos(turn) * s, p.y + math.sin(turn) * s)
            if abs(e[0]) > ROOM or abs(e[1]) > ROOM:
                continue
            c.leaf((p.x, p.y, 0.1 * k + rnd.uniform(-0.2, 0.5)), turn, s, LOBED, rnd.uniform(0.62, 1.0), rnd.uniform(0, 0.3), rnd.uniform(0.2, 0.5), 0.3, rnd.uniform(-0.3, 0.3), 1.1)
    return c


def olive():
    c = Cell(14)
    rnd = c.rnd
    for k in range(15):
        a, r0 = k * 2.39996, 0.25 + 0.5 * rnd.random() if k < 11 else -0.45
        x, y = math.cos(a) * r0, math.sin(a) * r0
        turn, z = a + rnd.uniform(-0.5, 0.5), -0.9 + 0.17 * k
        line = [(x + math.cos(turn) * 0.95 * t, y + math.sin(turn) * 0.95 * t, z) for t in (0, 0.5, 1)]
        c.twig(line, 0.022)
        for i in range(11):
            t = i / 10
            q = turn + (0.8 if i % 2 else -0.8) * (1 - 0.6 * t) + rnd.uniform(-0.2, 0.2)
            s = rnd.uniform(0.5, 0.68)
            p = (x + math.cos(turn) * 0.95 * t, y + math.sin(turn) * 0.95 * t)
            if math.hypot(p[0] + math.cos(q) * s, p[1] + math.sin(q) * s) < ROOM:
                c.leaf((*p, z + rnd.uniform(0, 0.2)), q, s, NARROW, (0.46 + 0.036 * k) * rnd.uniform(0.88, 1.12), rnd.uniform(0, 0.4), 0.3, 0.4, rnd.uniform(-0.4, 0.4), 1.15)
    return c


def plume():
    c = Cell(21)
    rnd = c.rnd
    for k in range(15):
        x = (k % 5 - 2) * 0.5 + rnd.uniform(-0.15, 0.15)
        y0, tall, lean = -1.75 + (k // 5) * 0.55, rnd.uniform(1.9, 2.4), (k % 5 - 2) * 0.09 + rnd.uniform(-0.06, 0.06)
        for i in range(26):
            t = i / 26
            p = (x + lean * tall * t, y0 + tall * t * 0.9)
            s = (0.44 - 0.26 * t) * rnd.uniform(0.85, 1.15)
            turn = math.pi / 2 + (1 if i % 2 else -1) * rnd.uniform(0.35, 0.75) * (1 - 0.5 * t) - lean
            if abs(p[0] + math.cos(turn) * s) < ROOM and p[1] + math.sin(turn) * s < ROOM:
                c.leaf((*p, -0.8 + 0.1 * k + rnd.uniform(0, 0.1)), turn, s, NARROW, (0.5 + 0.02 * k + 0.24 * t) * rnd.uniform(0.9, 1.1), 0.2, 0.3, 0.2, rnd.uniform(-0.3, 0.3), 1.3)
    return c


def cherry(seed=31, leaves=16):
    c = Cell(seed)
    rnd = c.rnd
    clumps = [(0.0, 0.1, 0.8), (1.0, 0.45, 0.6), (-0.95, 0.6, 0.62), (0.75, -0.85, 0.62), (-0.7, -0.8, 0.66), (0.1, 1.2, 0.5), (0.05, -1.3, 0.42)]
    for cx, cy, cr in clumps:
        c.twig([(0, 0, -1.2), (cx * 0.5, cy * 0.5, -1.0), (cx, cy, -0.9)], 0.04)
    for i in range(leaves):
        a, d = i * 2.39996, rnd.uniform(0.5, 1.1)
        c.leaf((math.cos(a) * d, math.sin(a) * d, -0.9), a + rnd.uniform(-0.5, 0.5), 0.7, OVAL, 0.42, 0.1, 0.3, 0.3)
    for cx, cy, cr in clumps:
        for i in range(round(34 * cr)):
            t = i / (34 * cr)
            a, d = i * 2.39996 + cx, math.sqrt(rnd.random()) * cr * (1 - 0.3 * t)
            c.star((cx + math.cos(a) * d, cy + math.sin(a) * d, -0.7 + 1.1 * t), rnd.uniform(0.2, 0.27), 5, (0.66 + 0.34 * t) * rnd.uniform(0.92, 1.04), heart=0.5)
    return c


def raceme():
    c = Cell(44)
    rnd = c.rnd
    for x, top, end, wide in ((-1.15, 1.8, -0.5, 0.42), (0.0, 1.85, -1.8, 0.56), (1.15, 1.8, -1.0, 0.46)):
        c.twig([(x, top, 0), (x, end + 0.2, 0)], 0.03)
        n = round((top - end) * 30)
        for i in range(n):
            t = i / n
            w = wide * (0.55 + 0.45 * math.sin(min(1, t * 2.4 + 0.25) * math.pi / 2)) * (1 - t ** 2.6)
            a = i * 2.39996
            c.star((x + math.cos(a) * w, top - (top - end) * t, 0.5 * math.sin(a)), 0.2 * (1 - 0.35 * t), 4, (0.72 + 0.28 * (0.5 + 0.5 * math.sin(a))) * rnd.uniform(0.86, 1.08) * (1 - 0.18 * t))
        for k in range(4):
            c.leaf((x, top - 0.1, -0.4), -math.pi / 2 + (k - 1.5) * 0.8, 0.6, OVAL, 0.5, 0.1, 0.3, 0.3)
    return c


def blades():
    c = Cell(52)
    rnd = c.rnd
    for i in range(78):
        t = i / 78
        x = (rnd.random() - 0.5) * 1.5
        lean = x * 0.42 + rnd.uniform(-0.3, 0.3)
        tall = (3.5 - 1.1 * abs(x)) * rnd.uniform(0.62, 1.0) * (1 - 0.3 * t)
        if abs(x + lean * tall * 1.5) < ROOM:
            c.blade((x, -1.95), lean, tall, rnd.uniform(0.05, 0.085), (0.62 + 0.38 * t) * rnd.uniform(0.88, 1.08), 0.5, -0.6 + 1.2 * t)
    return c


def turf():
    c = Cell(61)
    rnd = c.rnd
    for i in range(170):
        t = i / 170
        x = (rnd.random() - 0.5) * 3.1
        lean, tall = rnd.uniform(-0.45, 0.45) + x * 0.1, rnd.uniform(1.1, 2.5) * (1 - 0.35 * t) * (1 - 0.1 * abs(x))
        if abs(x + lean * tall * 1.4) < ROOM:
            c.blade((x, -1.95), lean, tall, rnd.uniform(0.035, 0.06), (0.58 + 0.42 * t) * rnd.uniform(0.86, 1.1), 0.5, -0.6 + 1.2 * t)
    for i in range(9):
        x, lean = (i - 4) * 0.36 + rnd.uniform(-0.1, 0.1), rnd.uniform(-0.14, 0.14)
        tall = rnd.uniform(2.6, 3.4)
        c.twig([(x, -1.9, 0.4), (x + lean * tall, -1.9 + tall, 0.6)], 0.016, 0.8)
        for k in range(10):
            p = (x + lean * tall * (1 - k * 0.022), -1.9 + tall * (1 - k * 0.03), 0.6)
            c.leaf(p, math.pi / 2 + (0.5 if k % 2 else -0.5), 0.15, NARROW, 0.95, 0.1, 0.2, 0.1)
    return c


def daisy():
    c = Cell(70)
    rnd = c.rnd
    for i in range(54):
        x = (rnd.random() - 0.5) * 2.9
        c.blade((x, -1.95), rnd.uniform(-0.5, 0.5), rnd.uniform(0.9, 1.9), rnd.uniform(0.04, 0.075), rnd.uniform(0.4, 0.62), 0.5, -0.5)
    for i in range(17):
        a, d = i * 2.39996, math.sqrt((i + 0.5) / 17)
        x, y = math.cos(a) * d * 1.45, 0.3 + math.sin(a) * d * 1.15
        c.twig([(x * 0.7, -1.8, -0.4), (x, y, 0.3)], 0.018, 0.5)
        c.star((x, y, 0.5), rnd.uniform(0.25, 0.34), 9, rnd.uniform(0.93, 1.0), tilt=0.12, heart=0.62)
    return c


def spike():
    c = Cell(83)
    rnd = c.rnd
    for i in range(46):
        x = (rnd.random() - 0.5) * 1.9
        lean, tall = x * 0.45 + rnd.uniform(-0.3, 0.3), rnd.uniform(1.0, 2.3)
        if abs(x + lean * tall * 1.5) < ROOM:
            c.blade((x, -1.95), lean, tall, rnd.uniform(0.045, 0.07), rnd.uniform(0.36, 0.58), 0.5, -0.5)
    for i, x in enumerate((-1.25, -0.72, -0.2, 0.3, 0.8, 1.3)):
        end, foot = 1.75 - abs(x) * 0.5 - 0.2 * (i % 2), (x * 0.5, -1.8)
        c.twig([(*foot, 0.1), (x, end, 0.4)], 0.02, 0.45)
        for k in range(44):
            t = k / 44
            p = Vector((*foot, 0.3)).lerp(Vector((x, end, 0.5)), 1 - t * 0.52)
            a = k * 2.39996
            w = 0.19 * (0.35 + 0.65 * min(1, t * 2.4))
            c.leaf((p.x + math.cos(a) * w * 0.6, p.y, p.z + math.sin(a) * 0.1), a * 0 + (0.5 if math.cos(a) > 0 else math.pi - 0.5), 0.19, PETAL, (0.78 + 0.22 * math.sin(a)) * rnd.uniform(0.9, 1.1), 0.2, 0.2, 0.2)
    return c


def fern():
    c = Cell(91)
    rnd = c.rnd
    for k in range(9):
        a = math.pi / 2 + (k - 4) * 0.34 + rnd.uniform(-0.08, 0.08)
        long = 3.1 - abs(k - 4) * 0.28
        line = []
        for i in range(8):
            t = i / 7
            line.append((math.cos(a) * long * t * (0.55 + 0.1 * t), -1.85 + (0.25 + 0.75 * math.sin(a)) * long * t - 0.7 * abs(math.cos(a)) * t * t, -0.5 + 0.1 * (k % 3) + 0.5 * t))
        c.twig(line, 0.022, 0.5)
        for i in range(30):
            t = (i + 2) / 32
            j = min(6, int(t * 7))
            p = Vector(line[j]).lerp(Vector(line[j + 1]), t * 7 - j)
            d = Vector(line[j + 1]) - Vector(line[j])
            turn = math.atan2(d.y, d.x) + (1 if i % 2 else -1) * 1.05
            if p.y < -1.3:
                continue
            s = 0.62 * math.sin(min(1, t * 3.2) * math.pi / 2) * (1 - t) ** 0.7 + 0.06
            if abs(p.x + math.cos(turn) * s) < ROOM:
                c.leaf(p, turn, s, NARROW, (0.6 + 0.3 * t + 0.04 * (k % 3)) * rnd.uniform(0.92, 1.08), 0.1, 0.25, 0.3, 0, 1.25)
    return c


def ivy():
    c = Cell(101)
    rnd = c.rnd
    for k in range(7):
        x, end, z = (k - 3) * 0.5, (-1.7, -0.3, -1.2, -1.8, -0.6, -1.5, -0.2)[k], 0.16 * (k % 3)
        high = (1.25, 1.62, 1.4, 1.75, 1.5, 1.66, 1.15)[k]  # no two start at one height: on a bare wall it has no straight upper edge
        line = [(x + 0.1 * math.sin(k + t * 7), high + (end + 0.3 - high) * t, z) for t in [i / 6 for i in range(7)]]
        c.twig(line, 0.025, 0.4)
        for i in range(5):
            c.leaf((x + rnd.uniform(-0.25, 0.25), high - 0.1 * i, z + 0.1), rnd.uniform(0.3, 2.8), rnd.uniform(0.36, 0.5), IVY, 0.8 * rnd.uniform(0.85, 1.15), 0.15, 0.25, 0.3, 0)
        n = round((high - end) * 7.5)
        for i in range(n):
            t = (i + 0.3) / n
            j = min(5, int(t * 6))
            p = Vector(line[j]).lerp(Vector(line[j + 1]), t * 6 - j)
            turn = -math.pi / 2 + (1 if i % 2 else -1) * rnd.uniform(0.3, 1.0)
            s = rnd.uniform(0.42, 0.6) * (1 - 0.35 * t)
            if abs(p.x + math.cos(turn) * s) < ROOM:
                c.leaf((p.x, p.y, z + rnd.uniform(0, 0.3)), turn, s, IVY, (0.66 + 0.1 * (k % 3)) * rnd.uniform(0.8, 1.2) * (1 - 0.1 * t), 0.15, 0.25, 0.3, rnd.uniform(-0.3, 0.3))
    return c


def mass(seed, n, loose, form=OVAL, size=0.36):
    clumps = []
    rnd = random.Random(seed)
    for i in range(13):
        a, d = i * 2.39996, math.sqrt((i + 0.3) / 13) * 1.3
        clumps.append((math.cos(a) * d * rnd.uniform(0.9, 1.05), math.sin(a) * d * rnd.uniform(0.85, 1.0), rnd.uniform(0.4, 0.58) * loose))
    return rosette(form, n, size, seed, 1.0, 1.15, clumps)


def cloud():
    c = mass(131, 90, 1.0)
    for v in range(len(c.light)):
        c.light[v] *= 0.6
    rnd = c.rnd
    for i in range(190):
        t = i / 190
        a, d = i * 2.39996, math.sqrt(rnd.random()) * 1.62 * (1 - 0.2 * t)
        wave = 1 + 0.12 * math.sin(a * 5 + 1)
        c.star((math.cos(a) * d * wave, math.sin(a) * d * wave, -0.5 + 1.2 * t), rnd.uniform(0.15, 0.22), 5, (0.62 + 0.38 * t) * rnd.uniform(0.9, 1.05))
    return c


def dapple():
    """Round soft spots of light: the sun seen through the gaps of a crown, each one a small picture of it."""
    c = Cell(151)
    rnd = c.rnd
    for i in range(46):
        a, d = i * 2.39996 + rnd.uniform(-0.2, 0.2), math.sqrt((i + 0.5) / 46) * 1.7
        x, y, r = math.cos(a) * d, math.sin(a) * d, rnd.uniform(0.07, 0.24) * (1.15 - 0.4 * d / 1.7)
        base = len(c.verts)
        for k in range(12):
            q = k / 12 * 6.283
            c.verts.append(Vector((x + math.cos(q) * r * 1.25, y + math.sin(q) * r, 0)))
            c.light.append(1.0)
        c.faces.append(tuple(base + k for k in range(12)))
    return c


CELLS = [broad, hang, olive, plume, cherry, raceme, blades, turf, daisy, spike, fern, ivy, lambda: mass(111, 260, 1.0), lambda: mass(122, 190, 0.82), cloud, dapple]


def sheet():
    reset()
    scene = bpy.context.scene
    mat = bpy.data.materials.new("leaf")
    mat.use_nodes = True
    p = mat.node_tree.nodes["Principled BSDF"]
    vc = mat.node_tree.nodes.new("ShaderNodeVertexColor")
    vc.layer_name = "v"
    mat.node_tree.links.new(vc.outputs["Color"], p.inputs["Base Color"])
    p.inputs["Roughness"].default_value = 0.6
    p.inputs["Specular IOR Level"].default_value = 0.25
    for n, make in enumerate(CELLS):
        c = make()
        me = bpy.data.meshes.new(f"cell{n}")
        x, y = (n % 4 - 1.5) * CELL, (1.5 - n // 4) * CELL
        me.from_pydata([(v[0] + x, v[1] + y, v[2]) for v in c.verts], [], c.faces)
        ca = me.color_attributes.new("v", "FLOAT_COLOR", "POINT")
        ca.data.foreach_set("color", np.array([[v ** 1.9 * 0.86] * 3 + [1] for v in c.light], np.float32).reshape(-1))
        for poly in me.polygons:
            poly.use_smooth = True
        o = bpy.data.objects.new(f"cell{n}", me)
        scene.collection.objects.link(o)
        me.materials.append(mat)
    sun = bpy.data.lights.new("sun", "SUN")
    sun.energy, sun.angle = 2.6, 0.35
    o = bpy.data.objects.new("sun", sun)
    o.rotation_euler = (math.radians(-38), math.radians(-20), 0)
    scene.collection.objects.link(o)
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    scene.world = world
    cam = bpy.data.cameras.new("cam")
    cam.type, cam.ortho_scale, cam.clip_end = "ORTHO", CELL * 4, 60
    o = bpy.data.objects.new("cam", cam)
    o.location = (0, 0, 20)
    scene.collection.objects.link(o)
    scene.camera = o
    scene.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "OPTIX"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = True
    scene.cycles.device, scene.cycles.samples, scene.cycles.use_denoising = "GPU", 64, False
    scene.render.film_transparent = True
    scene.render.resolution_x = scene.render.resolution_y = 2048
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.file_format, scene.render.image_settings.color_mode = "PNG", "RGBA"
    raw = os.path.join(os.environ.get("GT_PREVIEW", os.path.dirname(OUT)), "boughs-raw.png")
    scene.render.filepath = raw
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(raw)
    a = np.array(img.pixels[:], np.float32).reshape(2048, 2048, 4)
    grey, cover = a[:, :, :3].mean(axis=2), a[:, :, 3]
    # half the size; the grey is the mean of what is covered
    g, c = (grey * cover).reshape(1024, 2, 1024, 2).sum(axis=(1, 3)), cover.reshape(1024, 2, 1024, 2).sum(axis=(1, 3))
    grey, cover = np.where(c > 0.02, g / np.maximum(c, 1e-4), -1), c / 4
    for cell in range(16):  # every cell as light as the others: its brighter leaves are white
        y0, x0 = (3 - cell // 4) * 256, cell % 4 * 256
        part = grey[y0:y0 + 256, x0:x0 + 256]
        top = np.percentile(part[cover[y0:y0 + 256, x0:x0 + 256] > 0.6], 97)
        part[part >= 0] = np.clip(part[part >= 0] / top * 0.97, 0.16, 1)
    # the grey of the leaves runs on into the gaps: no dark rim in the distance
    known = grey >= 0
    fill = np.where(known, grey, 0)
    for _ in range(40):
        s, k = np.zeros_like(fill), np.zeros_like(fill)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            s += np.roll(np.where(known, fill, 0), (dy, dx), (0, 1))
            k += np.roll(known.astype(np.float32), (dy, dx), (0, 1))
        new = ~known & (k > 0)
        fill[new] = s[new] / k[new]
        known = known | new
    fill[~known] = 0.6
    cover = np.clip((cover - 0.12) * 1.35, 0, 1)
    out = np.stack([fill, fill, fill, cover], axis=2).astype(np.float32)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    for path, alpha in ((OUT, True), (raw.replace("-raw", "-look"), False)):
        if not alpha:  # for the eye: on green
            out = np.concatenate([out[:, :, :3] * cover[:, :, None] * np.array([0.75, 1, 0.5]) + (1 - cover[:, :, None]) * np.array([0.1, 0.16, 0.3]), np.ones((1024, 1024, 1))], axis=2).astype(np.float32)
        res = bpy.data.images.new("out", 1024, 1024, alpha=True)
        res.colorspace_settings.name = "Non-Color"
        res.alpha_mode = "STRAIGHT"
        res.pixels.foreach_set(out.reshape(-1))
        res.filepath_raw, res.file_format = path, "PNG"
        res.save()
    print("covered", [round(float(cover[(3 - n // 4) * 256:(4 - n // 4) * 256, n % 4 * 256:(n % 4 + 1) * 256].mean()), 2) for n in range(16)])


if __name__ == "__main__":
    sheet()
