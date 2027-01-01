"""agents: the people who work in Gravity Town (GT-RESET-03, board GT-R03-NPC-01-GRAVITY-AGENT): blocky bodies in the proportions of
an avatar, a simple face, and a uniform that says what somebody does. The agent of the Institute is the board: deep teal coat with a
high collar, ivory front with four square buttons, gold at every hem, epaulettes, ivory sleeves with a cuff of gold, a dark belt with
a pouch and a little armillary, a wrist device with a line of cyan, navy trousers with a stripe, teal boots, the orbit on chest and back.

Every person is six models, <Name>.Body .Head .ArmL .ArmR .LegL .LegR, which build-art.ps1 puts together: for somebody who stands
(Body, Head, Arm) and for somebody who walks (six limbs). Drawn here with the front along -y and turned round at the end: in the
game they look along -z, feet at 0, joints as in tools/art/Citizens.cs.
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from landmarks_common import *

GOLD, NAVY, IVORY_, TEAL_, BELT, CYAN = "#d0a14c", "#20284a", "#ecdfc8", "#1b565b", "#3b2a22", "#4fe3ee"
LIMBS = ("Body", "Head", "ArmL", "ArmR", "LegL", "LegR")


class Person:
    def __init__(self, name):
        self.limbs = {l: Model("%s.%s" % (name, l)) for l in LIMBS}

    def b(self, limb, c, x0, y0, z0, x1, y1, z1, bevel=0.05, skip=""):
        """A box by its corners: x to the viewer's right, y back, z up."""
        m = self.limbs[limb]
        o = m.box("Paint", ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), bevel=bevel, skip=skip, colour=c)
        return o

    def poly(self, limb, c, points, y, deep=0.05):
        """A flat piece in front of a face that looks along -y (deep > 0) or +y (deep < 0): points counter-clockwise seen from there."""
        m, n = self.limbs[limb], len(points)
        v = [(x, y - deep, z) for x, z in points] + [(x, y, z) for x, z in points]
        f = [tuple(range(n))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
        if deep < 0:
            f = [q[::-1] for q in f]
        return m.mesh("Paint", v, f, colour=c)

    def line(self, limb, c, points, y, w=0.09, deep=0.04):
        """A trim of gold along a line on a flat face."""
        for a, b in zip(points, points[1:]):
            a, b = Vector(a), Vector(b)
            d = (b - a).normalized()
            s, e = Vector((-d.y, d.x)) * w / 2, d * w * 0.4
            q = [a - e - s, b + e - s, b + e + s, a - e + s]
            self.poly(limb, c, [(p.x, p.y) for p in (q if deep > 0 else q[::-1])], y, deep)

    def badge(self, limb, x, z, y, r=0.24, front=True):
        """The orbit: an ellipse of gold that leans, a ball of cyan."""
        m, n, s = self.limbs[limb], 14, -1 if front else 1
        g = math.radians(32)
        out = lambda a, k: (x + (math.cos(a) * r * k * math.cos(g) - math.sin(a) * r * 0.42 * k * math.sin(g)) * -s, z + math.cos(a) * r * k * math.sin(g) + math.sin(a) * r * 0.42 * k * math.cos(g))
        v = []
        for k in (1.0, 0.72):
            v += [(out(TAU * i / n, k)[0], y + s * 0.045, out(TAU * i / n, k)[1]) for i in range(n)]
        f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        m.mesh("Paint", v, f, colour=GOLD)
        m.ball("Paint", (x, y + s * 0.04, z), r * 0.27, 8, 6, colour=CYAN)

    def lock(self, c, a, b, wide, thick, up=(0, 0, 1)):
        """A strand of hair: broad at a, a point at b."""
        a, b = Vector(a), Vector(b)
        d = (b - a).normalized()
        s = d.cross(Vector(up)).normalized()
        t = s.cross(d)
        m = a.lerp(b, 0.42) + t * thick * 0.35
        v = [a + s * wide / 2 - t * thick / 2, a + s * wide / 2 + t * thick / 2, a - s * wide / 2 + t * thick / 2, a - s * wide / 2 - t * thick / 2,
             m + s * wide * 0.52 - t * thick / 2, m + s * wide * 0.42 + t * thick / 2, m - s * wide * 0.42 + t * thick / 2, m - s * wide * 0.52 - t * thick / 2, b]
        f = [(0, 1, 2, 3), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0), (4, 8, 5), (5, 8, 6), (6, 8, 7), (7, 8, 4)]
        return self.limbs["Head"].mesh("Paint", v, f, colour=c, smooth=20)

    def save(self):
        for l, m in self.limbs.items():
            for o in m.objects:
                o.data.transform(Matrix.Rotation(math.pi, 4, "Z"))
            m.save(ao=0.32, reach=1.6, rays=24, ground=None)


# --- parts ------------------------------------------------------------------------------------------------------------------------

def head(p, skin, eyes="#1b1614", brow="#2a1d15", lashes=False, smile=0.19, beard=None):
    m = p.limbs["Head"]
    p.b("Head", skin, -0.62, -0.6, 4.04, 0.62, 0.6, 5.2, 0.17)
    p.b("Head", skin, -0.4, -0.4, 3.9, 0.4, 0.4, 4.12, 0.02, "td")
    for s in (-1, 1):
        n = 8
        for w, h, c, dx, dz, d in ((0.085, 0.165, eyes, 0, 0, 0.012), (0.03, 0.045, "#ffffff", 0.03, 0.07, 0.02)):
            v = [(s * 0.24 + dx + math.cos(TAU * i / n) * w, -0.6 - d, 4.66 + dz + math.sin(TAU * i / n) * h) for i in range(n)]
            m.mesh("Paint", v, [tuple(range(n))], colour=c, ao=False)
        p.poly("Head", brow, [(s * 0.24 - 0.13, 4.92 - (0.0 if s > 0 else -0.045)), (s * 0.24 + 0.13, 4.92 + (0.045 if s > 0 else 0.0)), (s * 0.24 + 0.13, 4.975 + (0.045 if s > 0 else 0.0)), (s * 0.24 - 0.13, 4.975 - (0.0 if s > 0 else -0.045))], -0.6, 0.02)
        if lashes:
            p.poly("Head", eyes, [(s * 0.24 + s * 0.05, 4.79), (s * 0.24 + s * 0.17, 4.86), (s * 0.24 + s * 0.05, 4.84)][::1 if s > 0 else -1], -0.6, 0.015)
    pts = [(-smile + 2 * smile * i / 6, 4.345 + 0.075 * (2 * i / 6 - 1) ** 2) for i in range(7)]
    m.mesh("Paint", [(x, -0.612, z) for x, z in pts] + [(x, -0.612, z - 0.034) for x, z in pts], [(i, 7 + i, 8 + i, i + 1) for i in range(6)], colour="#5a2c22", ao=False)
    if beard:
        p.b("Head", beard, -0.64, -0.66, 4.0, 0.64, 0.1, 4.26, 0.08)
        p.b("Head", beard, -0.27, -0.68, 4.42, 0.27, -0.55, 4.52, 0.03)


def hair_messy(p, c, dark):
    """The board: thick strands thrown to one side."""
    p.b("Head", dark, -0.68, -0.44, 4.62, 0.68, 0.7, 5.34, 0.2)
    p.b("Head", c, -0.6, -0.5, 5.0, 0.64, 0.62, 5.5, 0.2)
    for x, y, z, tx, ty, tz, w in ((-0.55, -0.35, 5.42, 0.15, -0.86, 5.22, 0.5), (-0.2, -0.4, 5.5, 0.55, -0.84, 5.12, 0.5), (0.2, -0.35, 5.5, 0.92, -0.62, 5.0, 0.46), (-0.5, -0.3, 5.4, -0.42, -0.84, 4.98, 0.4), (-0.62, -0.1, 5.4, -0.86, -0.56, 4.74, 0.42),
                                   (0.5, 0.0, 5.45, 0.95, -0.3, 4.72, 0.42), (-0.6, 0.3, 5.4, -0.92, 0.1, 4.5, 0.46), (0.55, 0.35, 5.4, 0.92, 0.3, 4.5, 0.46), (-0.3, 0.5, 5.4, -0.55, 0.92, 4.42, 0.5), (0.25, 0.5, 5.42, 0.4, 0.95, 4.36, 0.5), (0.0, 0.55, 5.3, -0.1, 0.92, 4.3, 0.46),
                                   (-0.35, 0.1, 5.5, 0.1, -0.2, 5.82, 0.5), (0.15, 0.3, 5.5, 0.55, 0.1, 5.76, 0.46), (-0.2, 0.45, 5.45, -0.6, 0.6, 5.64, 0.4)):
        p.lock(c, (x, y, z), (tx, ty, tz), w, 0.24, (0.1, -0.2, 1))


def hair_short(p, c, dark):
    p.b("Head", dark, -0.67, -0.36, 4.68, 0.67, 0.68, 5.32, 0.16)
    p.b("Head", c, -0.64, -0.62, 5.1, 0.64, 0.6, 5.42, 0.13)
    for x in (-0.42, -0.1, 0.24):
        p.lock(c, (x, -0.35, 5.38), (x + 0.3, -0.82, 5.3), 0.4, 0.2)
    for s in (-1, 1):
        p.b("Head", dark, s * 0.6 - 0.07, -0.3, 4.5, s * 0.6 + 0.07, 0.1, 4.8, 0.03)


def hair_bob(p, c, dark):
    p.b("Head", c, -0.72, -0.5, 4.3, 0.72, 0.74, 5.4, 0.22)
    p.b("Head", c, -0.6, -0.6, 5.08, 0.6, 0.5, 5.46, 0.16)
    for s in (-1, 1):
        p.lock(c, (s * 0.6, -0.4, 5.2), (s * 0.66, -0.68, 4.2), 0.34, 0.26, (s, 0, 0.2))
        p.lock(c, (s * 0.64, 0.1, 4.7), (s * 0.8, -0.2, 4.1), 0.5, 0.2, (s, 0, 0.2))
    p.lock(c, (0.3, -0.45, 5.42), (-0.5, -0.76, 5.0), 0.5, 0.2, (0, -0.3, 1))
    p.lock(c, (0.25, -0.45, 5.42), (0.62, -0.74, 5.02), 0.4, 0.2, (0, -0.3, 1))
    p.b("Head", dark, -0.6, 0.6, 4.25, 0.6, 0.76, 4.5, 0.05)


def hair_tail(p, c, dark, high=True, tie=GOLD):
    p.b("Head", dark, -0.68, -0.4, 4.66, 0.68, 0.7, 5.34, 0.2)
    p.b("Head", c, -0.62, -0.62, 5.06, 0.62, 0.6, 5.44, 0.16)
    for x, tx in ((-0.1, -0.6), (0.1, 0.58), (0.0, 0.2)):
        p.lock(c, (x, -0.5, 5.4), (tx, -0.74, 4.98), 0.42, 0.18, (0, -0.3, 1))
    for s in (-1, 1):
        p.lock(c, (s * 0.62, -0.3, 5.0), (s * 0.68, -0.56, 4.3), 0.2, 0.16, (s, 0, 0.2))
    z = 5.2 if high else 4.5
    p.b("Head", tie, -0.17, 0.66, z - 0.14, 0.17, 0.86, z + 0.14, 0.04)
    p.limbs["Head"].ball("Paint", (0, 0.98, z - 0.02), 0.27, 10, 7, (1, 0.9, 1), colour=c)
    p.lock(c, (0, 1.0, z), (0.08, 1.16, z - 1.3), 0.46, 0.34, (0, 1, 0.1))
    p.lock(c, (0.05, 0.94, z), (-0.16, 0.96, z - 1.05), 0.34, 0.3, (0, 1, 0.1))


def hair_bun(p, c, dark):
    p.b("Head", c, -0.68, -0.46, 4.66, 0.68, 0.7, 5.36, 0.2)
    p.b("Head", c, -0.6, -0.62, 5.1, 0.6, 0.5, 5.44, 0.16)
    p.limbs["Head"].ball("Paint", (0, 0.42, 5.62), 0.36, 12, 8, colour=c)
    p.limbs["Head"].lathe("Paint", [(0.37, 5.4), (0.4, 5.46), (0.37, 5.52)], (0, 0.42, 0), 12, colour=GOLD)
    for s in (-1, 1):
        p.lock(c, (s * 0.08, -0.5, 5.42), (s * 0.64, -0.72, 4.86), 0.44, 0.18, (0, -0.3, 1))


def hair_grey(p, c, dark):
    hair_short(p, c, dark)
    p.lock(c, (-0.5, -0.3, 5.36), (-0.75, -0.5, 4.8), 0.3, 0.2)


def coat(p, main, front, trim=GOLD, buttons=4, long_=0.0, collar=True, badge=True, epaulettes=True, dark=None):
    """The coat of the board. front: the ivory panel; long_: how far its tails reach below the belt."""
    dark = dark or main
    p.b("Body", main, -1.0, -0.5, 1.98, 1.0, 0.5, 4.0, 0.07)
    p.b("Body", main, -1.05, -0.56, 1.72 - long_, 1.05, 0.56, 2.5, 0.05)  # its skirt
    y = -0.5
    p.poly("Body", front, [(-0.36, 1.74 - long_), (0.12, 1.74 - long_), (0.12, 3.96), (-0.36, 3.96)], y - 0.055, 0.03)
    p.poly("Body", front, [(-0.5, 3.4), (0.12, 3.4), (0.12, 3.96), (-0.24, 3.96), (-0.5, 3.8)], y, 0.05)
    p.line("Body", trim, [(-0.36, 1.76 - long_), (-0.36, 3.12), (-0.54, 3.36), (-0.54, 3.76), (-0.2, 3.96)], y - 0.07, 0.085)
    p.line("Body", trim, [(0.13, 1.76 - long_), (0.13, 3.96)], y - 0.07, 0.085)
    p.line("Body", trim, [(-1.05, 1.78 - long_), (1.05, 1.78 - long_)], -0.56, 0.1)
    for i in range(buttons):
        z = 2.62 + 0.36 * i
        p.poly("Body", trim, [(-0.2, z), (-0.06, z), (-0.06, z + 0.13), (-0.2, z + 0.13)], y - 0.07, 0.04)
    p.line("Body", trim, [(0.62, 2.5), (0.62, 2.72), (0.98, 2.72)], y, 0.07)
    p.line("Body", trim, [(-0.98, 2.62), (-0.62, 2.7)], y, 0.07)
    p.line("Body", trim, [(-0.86, 3.62), (-0.62, 3.72)], y, 0.07)
    for s in (-1, 1):  # the seams of the back and its hem
        p.line("Body", trim, [(s * 0.62, 1.78 - long_), (s * 0.5, 2.3), (s * 0.5, 3.24), (s * 0.92, 3.66)][::-1], 0.5 if False else 0.56, 0.07, -0.03) if False else None
        q = [(s * 0.5, 2.5), (s * 0.5, 3.24), (s * 0.94, 3.66)]
        p.line("Body", trim, q, 0.5, 0.075, -0.04)
        p.line("Body", trim, [(s * 0.74, 1.78 - long_), (s * 0.6, 2.2)], 0.56, 0.075, -0.04)
        p.line("Body", trim, [(s * 1.05, 1.78 - long_), (s * 0.6, 1.78 - long_)], 0.56, 0.1, -0.04)
    if collar:
        for s in (-1, 1):
            p.b("Body", main, min(s * 0.14, s * 0.66), -0.6, 3.92, max(s * 0.14, s * 0.66), -0.4, 4.24, 0.03)
            p.b("Body", main, min(s * 0.5, s * 0.68), -0.56, 3.92, max(s * 0.5, s * 0.68), 0.6, 4.26, 0.03)
            p.b("Body", trim, min(s * 0.12, s * 0.7), -0.62, 4.2, max(s * 0.12, s * 0.7), -0.38, 4.28, 0.0)
            p.b("Body", trim, min(s * 0.48, s * 0.7), -0.5, 4.2, max(s * 0.48, s * 0.7), 0.62, 4.28, 0.0)
        p.b("Body", main, -0.6, 0.42, 3.92, 0.6, 0.6, 4.26, 0.03)
        p.b("Body", trim, -0.6, 0.4, 4.2, 0.6, 0.62, 4.28, 0.0)
        p.b("Body", front, -0.36, -0.52, 3.9, 0.36, -0.3, 4.14, 0.02)
    if badge:
        p.badge("Body", 0.6, 3.36, y - 0.01)
        p.badge("Body", 0.0, 3.62, 0.5, 0.26, False)


def belt(p, colour=BELT, buckle=GOLD, pouch=True, charm=True, z=2.22):
    p.b("Body", colour, -1.09, -0.6, z, 1.09, 0.6, z + 0.3, 0.03)
    p.b("Body", buckle, -0.3, -0.67, z - 0.05, 0.1, -0.58, z + 0.35, 0.02)
    p.b("Body", colour, -0.21, -0.69, z + 0.04, 0.01, -0.6, z + 0.26, 0.0)
    if pouch:
        p.b("Body", "#4a352a", -0.98, -0.78, z - 0.24, -0.52, -0.56, z + 0.24, 0.05)
        p.b("Body", "#5a4334", -1.0, -0.8, z + 0.04, -0.5, -0.56, z + 0.27, 0.04)
        p.b("Body", buckle, -0.79, -0.83, z + 0.0, -0.71, -0.78, z + 0.09, 0.0)
    if charm:  # the little armillary
        m, c = p.limbs["Body"], (0.74, -0.68, z - 0.4)
        p.b("Body", buckle, 0.7, -0.7, z - 0.16, 0.78, -0.64, z + 0.06, 0.0)
        m.ball("Paint", c, 0.09, 8, 6, colour=CYAN)
        for ax in ((0, 1, 0), (1, 0, 0.3), (0.2, 0, 1)):
            m.ring("Paint", c, 0.2, [(-0.022, -0.022), (0.022, -0.022), (0.022, 0.022), (-0.022, 0.022)], ax, 12, colour=buckle)


def arms(p, upper, lower, skin, trim=GOLD, cuff=GOLD, device=False, epaulette=None, bare=False, band=True):
    for s, limb in ((-1, "ArmR"), (1, "ArmL")):  # the right hand of the person is on the left of who looks at them
        x0, x1 = (-1.98, -1.02) if s < 0 else (1.02, 1.98)
        p.b(limb, upper, x0, -0.47, 3.0, x1, 0.47, 4.02, 0.09)
        p.b(limb, skin if bare else lower, x0 + 0.02, -0.45, 2.42, x1 - 0.02, 0.45, 3.06, 0.04)
        p.b(limb, skin, x0 + 0.07, -0.4, 1.98, x1 - 0.07, 0.4, 2.46, 0.09)
        if band:
            p.b(limb, trim, x0 - 0.015, -0.485, 3.02, x1 + 0.015, 0.485, 3.11, 0.0)
            p.b(limb, trim, x0 - 0.01, -0.48, 2.9, x1 + 0.01, 0.48, 2.94, 0.0) if not bare else None
        if not bare:
            p.b(limb, cuff, x0 - 0.05, -0.52, 2.34, x1 + 0.05, 0.52, 2.62, 0.05)
        if device and s < 0:
            p.b(limb, "#24211f", x0 - 0.03, -0.5, 2.18, x1 + 0.03, 0.5, 2.36, 0.03)
            p.b(limb, "#24211f", x0 + 0.2, -0.58, 2.14, x1 - 0.2, -0.46, 2.4, 0.03)
            p.b(limb, CYAN, x0 + 0.3, -0.6, 2.21, x1 - 0.3, -0.56, 2.33, 0.0)
        if epaulette:
            p.b(limb, epaulette, x0 + 0.06, -0.3, 4.0, x1 - 0.1, 0.3, 4.1, 0.03)
            p.b(limb, trim, x0 + 0.2, -0.13, 4.08, x1 - 0.24, 0.13, 4.17, 0.04)


def legs(p, trousers, boots, trim=GOLD, stripe=True, sole="#191512", high=0.92):
    for s, limb in ((-1, "LegR"), (1, "LegL")):
        x0, x1 = (-0.98, -0.02) if s < 0 else (0.02, 0.98)
        p.b(limb, trousers, x0, -0.46, high - 0.1, x1, 0.46, 2.06, 0.04, "d")
        p.b(limb, boots, x0 - 0.05, -0.52, 0.06, x1 + 0.05, 0.52, high, 0.06)
        p.b(limb, sole, x0 - 0.06, -0.54, 0.0, x1 + 0.06, 0.54, 0.12, 0.0)
        if trim:
            p.b(limb, trim, x0 - 0.075, -0.545, high * 0.52, x1 + 0.075, 0.545, high * 0.52 + 0.09, 0.0)
        if stripe:
            x = -0.86 if s < 0 else 0.86
            for y, d in ((-0.46, 0.02), (0.46, -0.02)):
                p.line(limb, trim or stripe, [(x, high), (x - s * 0.04, 2.0)], y, 0.07, d)


def cape(p, c, trim=GOLD):
    """A short cape over the shoulders of an instructor: seen from behind and at the sides."""
    v, f, n = [], [], 6
    for i, z in enumerate((4.12, 3.5, 2.5, 1.5)):
        w, y = (0.95, 1.12, 1.2, 1.28)[i], (0.56, 0.66, 0.74, 0.86)[i]
        v += [(-w + 2 * w * k / n, y + 0.05 * math.sin(k * 2.1 + i), z) for k in range(n + 1)]
        if i:
            f += [((i - 1) * (n + 1) + k, (i - 1) * (n + 1) + k + 1, i * (n + 1) + k + 1, i * (n + 1) + k) for k in range(n)]
    m = p.limbs["Body"]
    m.mesh("Paint", v, [q[::-1] for q in f], colour=c, smooth=50)
    m.mesh("Paint", [(x, y - 0.05, z) for x, y, z in v], f, colour="#123c40", smooth=50)
    e = v[-(n + 1):]
    m.mesh("Paint", [(x, y + 0.02, z + 0.1) for x, y, z in e] + [(x, y + 0.02, z - 0.03) for x, y, z in e], [(k, k + 1, n + 2 + k, n + 1 + k)[::-1] for k in range(n)], colour=trim)


def apron(p, c, pocket, z0=0.95):
    p.b("Body", c, -0.86, -0.68, z0, 0.86, -0.54, 2.44, 0.03)
    p.b("Body", c, -0.62, -0.62, 2.4, 0.62, -0.5, 3.5, 0.03)
    p.b("Body", pocket, -0.5, -0.73, 1.45, 0.5, -0.66, 1.98, 0.02)
    for s in (-1, 1):
        p.b("Body", c, s * 0.52 - 0.1, -0.58, 3.4, s * 0.52 + 0.1, 0.56, 4.05, 0.02)
    p.b("Body", c, -1.06, -0.56, 2.2, 1.06, 0.6, 2.42, 0.02)


def captain_cap(p, top, band_, trim=GOLD):
    m = p.limbs["Head"]
    m.lathe("Paint", [(0.7, 5.06), (0.72, 5.3)], (0, 0.04, 0), 14, smooth=40, colour=band_)
    m.lathe("Paint", [(0.72, 5.28), (0.98, 5.44), (0.96, 5.58), (0.6, 5.7), (0, 5.72)], (0, 0.02, 0), 14, smooth=40, colour=top)
    m.lathe("Paint", [(0.725, 5.06), (0.75, 5.1), (0.725, 5.15)], (0, 0.04, 0), 14, colour=trim)
    p.b("Head", "#1c1f2c", -0.5, -1.0, 5.0, 0.5, -0.55, 5.08, 0.03)
    p.badge("Head", 0.0, 5.34, -0.72, 0.2)


def straw_hat(p, c, ribbon):
    m = p.limbs["Head"]
    m.lathe("Paint", [(0.55, 5.02), (1.26, 4.94), (1.3, 5.0), (0.68, 5.12), (0.6, 5.5), (0.4, 5.62), (0, 5.64)], (0, 0.02, 0), 16, smooth=40, colour=c)
    m.lathe("Paint", [(0.69, 5.1), (0.71, 5.14), (0.66, 5.3)], (0, 0.02, 0), 16, colour=ribbon)


def goggles(p, z=5.2):
    m = p.limbs["Head"]
    p.b("Head", BELT, -0.7, -0.66, z - 0.08, 0.7, 0.72, z + 0.06, 0.02)
    for s in (-1, 1):
        m.lathe("Paint", [(0.21, 0), (0.21, 0.13), (0.15, 0.15)], (0, 0, 0), 10, axis=None, colour=GOLD)
        m.objects[-1].data.transform(Matrix.Translation((s * 0.25, -0.66, z)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
        m.lathe("Paint", [(0.15, 0.14), (0, 0.16)], (0, 0, 0), 10, colour="#7fd6da")
        m.objects[-1].data.transform(Matrix.Translation((s * 0.25, -0.66, z)) @ Matrix.Rotation(math.pi / 2, 4, "X"))


# --- the people ----------------------------------------------------------------------------------------------------------------------

def agent(name, skin, hair, c, dark, lashes=False, device=True):
    p = Person(name)
    head(p, skin, lashes=lashes, brow=dark)
    hair(p, c, dark)
    coat(p, TEAL_, IVORY_)
    belt(p)
    arms(p, TEAL_, IVORY_, skin, device=device, epaulette="#20304a")
    legs(p, NAVY, TEAL_)
    p.save()


def instructor():
    """Who teaches at the terminal: the coat is longer, the shoulders carry a cape, the hair has seen many turns."""
    p = Person("AgentInstructor")
    head(p, "#c58d62", brow="#8d8880", beard="#c9c4ba")
    hair_grey(p, "#d8d3c8", "#a8a297")
    coat(p, TEAL_, IVORY_, long_=0.55)
    belt(p)
    arms(p, TEAL_, IVORY_, "#c58d62", device=True, epaulette=GOLD)
    legs(p, NAVY, TEAL_)
    cape(p, "#17494e")
    p.save()


def mentor():
    """Who gives the first lesson (board GT-R03-FEEL-02): white hair swept back, round glasses, an ivory vest-coat over navy
    sleeves, and the left hand held out with the palm up: the game lays the stabilizer on it (client/FirstLesson)."""
    p = Person("AgentMentor")
    skin, ivory, navy = "#eeb98e", "#e9dcc2", "#232d4f"
    head(p, skin, brow="#b9b6b4", smile=0.21)
    hair, shade = "#dcdbdd", "#b4b3b9"
    p.b("Head", shade, -0.68, -0.3, 4.6, 0.68, 0.72, 5.32, 0.2)
    p.b("Head", hair, -0.64, -0.5, 5.08, 0.64, 0.64, 5.5, 0.2)
    for x, y, z, tx, ty, tz, w in ((0.36, -0.44, 5.34, -0.5, -0.8, 5.5, 0.46), (0.5, -0.4, 5.3, 0.1, -0.86, 5.56, 0.42), (0.45, -0.42, 5.3, 0.74, -0.7, 5.02, 0.34), (-0.5, -0.36, 5.36, -0.84, -0.52, 4.92, 0.4),
                                   (-0.3, -0.1, 5.5, -0.6, 0.6, 5.62, 0.5), (0.1, -0.1, 5.52, 0.0, 0.8, 5.58, 0.52), (0.42, 0.0, 5.48, 0.6, 0.72, 5.4, 0.5),
                                   (-0.62, 0.2, 5.3, -0.86, 0.3, 4.5, 0.44), (0.62, 0.2, 5.3, 0.86, 0.3, 4.5, 0.44), (-0.3, 0.6, 5.3, -0.46, 0.9, 4.4, 0.5), (0.3, 0.6, 5.3, 0.46, 0.9, 4.4, 0.5), (0.0, 0.62, 5.2, 0.0, 0.94, 4.34, 0.46)):
        p.lock(hair, (x, y, z), (tx, ty, tz), w, 0.22, (0.1, -0.2, 1))
    for s in (-1, 1):  # the glasses
        m, n = p.limbs["Head"], 14
        at = lambda a, r: (s * 0.245 + math.cos(a) * r, -0.66, 4.67 + math.sin(a) * r)
        rim = [at(TAU * i / n, r) for r in (0.245, 0.2) for i in range(n)]
        m.mesh("Paint", rim, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], colour="#25211f", ao=False)
        back = [(x, y + 0.03, z) for x, y, z in rim[:n]]
        m.mesh("Paint", rim[:n] + back, [((i + 1) % n, i, n + i, n + (i + 1) % n) for i in range(n)], colour="#25211f", ao=False)
        p.b("Head", "#25211f", min(s * 0.48, s * 0.65), -0.66, 4.68, max(s * 0.48, s * 0.65), -0.6, 4.72, 0.0)
        p.b("Head", "#25211f", min(s * 0.62, s * 0.66), -0.62, 4.68, max(s * 0.62, s * 0.66), 0.1, 4.72, 0.0)
    p.b("Head", "#25211f", -0.06, -0.67, 4.7, 0.06, -0.63, 4.74, 0.0)
    # a navy shirt with a zip, and the vest-coat open over it
    p.b("Body", navy, -0.98, -0.47, 1.98, 0.98, 0.47, 4.0, 0.07)
    p.b("Body", navy, -0.5, -0.56, 3.9, 0.5, 0.56, 4.2, 0.05)
    p.b("Body", GOLD, -0.5, -0.575, 4.15, -0.04, 0.575, 4.21, 0.0)
    p.b("Body", GOLD, 0.04, -0.575, 4.15, 0.5, 0.575, 4.21, 0.0)
    p.b("Body", GOLD, -0.025, -0.5, 2.5, 0.025, -0.475, 4.1, 0.0)
    for s in (-1, 1):
        p.b("Body", ivory, min(s * 0.3, s * 1.04), -0.55, 1.0, max(s * 0.3, s * 1.04), 0.55, 3.36, 0.05)
        p.b("Body", ivory, min(s * 0.5, s * 1.04), -0.55, 3.3, max(s * 0.5, s * 1.04), 0.55, 4.04, 0.06)
        flap = [(s * 0.3, 2.5), (s * 0.3, 3.1), (s * 0.52, 3.98), (s * 0.66, 3.98), (s * 0.66, 2.5)]
        p.poly("Body", ivory, flap[::-1] if s > 0 else flap, -0.53, 0.05)
        edge = [(s * 0.3, 1.02), (s * 0.3, 3.1), (s * 0.52, 3.98)]
        p.line("Body", GOLD, edge, -0.575, 0.08)
        p.line("Body", GOLD, [(s * 1.04, 1.05), (s * 0.3, 1.05)][::s], -0.55, 0.09)
        p.line("Body", "#cdb88f", [(s * 0.72, 1.1), (s * 0.66, 2.2)], -0.55, 0.045)
        p.line("Body", "#cdb88f", [(s * 0.5, 1.1), (s * 0.44, 3.9)], 0.57, 0.05, -0.03)
        p.b("Body", GOLD, min(s * 0.98, s * 1.055), -0.5, 3.98, max(s * 0.98, s * 1.055), 0.5, 4.06, 0.0)
    p.b("Body", ivory, -0.5, 0.3, 1.0, 0.5, 0.56, 4.02, 0.04)
    p.line("Body", GOLD, [(1.04, 1.05), (-1.04, 1.05)], 0.55, 0.09, -0.04)
    p.badge("Body", 0.0, 3.36, 0.56, 0.3, False)
    m = p.limbs["Body"]
    m.lathe("Paint", [(0.19, 0.0), (0.19, 0.04), (0.14, 0.055)], (0, 0, 0), 14, colour=GOLD)
    m.objects[-1].data.transform(Matrix.Translation((0.74, -0.55, 3.42)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    m.lathe("Paint", [(0.14, 0.05), (0, 0.05)], (0, 0, 0), 14, colour=TEAL_)
    m.objects[-1].data.transform(Matrix.Translation((0.74, -0.55, 3.42)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    p.badge("Body", 0.74, 3.42, -0.6, 0.11)
    belt(p, "#5a3b27", pouch=False, charm=False, z=2.26)
    for s, limb in ((-1, "ArmR"), (1, "ArmL")):
        x0, x1 = (-1.98, -1.04) if s < 0 else (1.04, 1.98)
        p.b(limb, navy, x0, -0.46, 2.96, x1, 0.46, 4.0, 0.12)
        if s < 0:
            p.b(limb, navy, x0 + 0.02, -0.44, 2.4, x1 - 0.02, 0.44, 3.02, 0.05)
            for z in (2.44, 2.62):
                p.b(limb, GOLD, x0 - 0.02, -0.48, z, x1 + 0.02, 0.48, z + 0.09, 0.0)
            p.b(limb, skin, x0 + 0.07, -0.4, 1.96, x1 - 0.07, 0.4, 2.44, 0.1)
        else:  # bent at the elbow, the forearm towards whoever stands in front, the palm up
            p.b(limb, navy, x0 + 0.02, -0.98, 2.6, x1 - 0.02, 0.44, 3.4, 0.1)
            for y in (-0.94, -0.77):
                p.b(limb, GOLD, x0 - 0.02, y, 2.56, x1 + 0.02, y + 0.09, 3.44, 0.0)
            p.b(limb, skin, x0 + 0.08, -1.66, 2.72, x1 - 0.08, -0.94, 3.1, 0.1)
            p.b(limb, skin, x0 - 0.06, -1.42, 2.9, x0 + 0.16, -1.08, 3.3, 0.06)  # the thumb
    legs(p, "#262d47", "#4a3123", trim=None, stripe=False, sole="#2a1b13", high=0.66)
    for s in (-1, 1):
        p.b("LegL" if s > 0 else "LegR", "#33211a", s * 0.5 - 0.54, -0.545, 0.46, s * 0.5 + 0.54, 0.545, 0.6, 0.0)
    p.save()


def cadet(name, skin, hair, c, dark, lashes=False):
    """Who still learns: an ivory jacket without a skirt, teal shoulders and collar, one stripe, no epaulettes."""
    p = Person(name)
    head(p, skin, lashes=lashes, brow=dark)
    hair(p, c, dark)
    p.b("Body", IVORY_, -1.0, -0.5, 1.98, 1.0, 0.5, 4.0, 0.07)
    p.b("Body", TEAL_, -1.02, -0.52, 3.42, 1.02, 0.52, 4.01, 0.06)
    p.b("Body", GOLD, -1.03, -0.53, 3.37, 1.03, 0.53, 3.45, 0.0)
    p.b("Body", TEAL_, -0.6, -0.56, 3.92, 0.6, 0.58, 4.18, 0.04)
    p.line("Body", GOLD, [(0, 2.5), (0, 3.98)], -0.52, 0.07)
    p.badge("Body", 0.58, 3.1, -0.5, 0.2)
    p.badge("Body", 0.0, 2.95, 0.5, 0.3, False)
    belt(p, charm=False)
    arms(p, TEAL_, IVORY_, skin, cuff=TEAL_, device=True)
    legs(p, NAVY, "#4a352a", stripe=False)
    p.save()


def navigator(name, skin, woman=False):
    """The harbour: a navy coat, a white cap, an ivory scarf, a spyglass at the belt."""
    p = Person(name)
    head(p, skin, brow="#1d1714" if not woman else "#a06a2c", beard=None if woman else "#241a16", lashes=woman)
    if woman:
        hair_tail(p, "#c98d3f", "#a87230", False, "#27365f")
    else:
        p.b("Head", "#1d1714", -0.66, -0.3, 4.6, 0.66, 0.68, 5.2, 0.14)
    captain_cap(p, "#f2ead9", NAVY)
    coat(p, "#27365f", "#e9ddc6", long_=0.1 if woman else 0.4)
    p.b("Body", "#f0e6d2", -0.58, -0.68, 3.78, 0.58, 0.66, 4.12, 0.09)
    p.b("Body", "#f0e6d2", 0.1, -0.72, 3.1, 0.42, -0.56, 3.9, 0.05)
    belt(p, charm=False, pouch=False)
    m = p.limbs["Body"]
    m.cylinder("Paint", (0.86, -0.66, 1.9), (0.86, -0.66, 2.5), 0.12, sides=8, colour="#6b4a2c")
    m.cylinder("Paint", (0.86, -0.66, 2.45), (0.86, -0.66, 2.75), 0.15, sides=8, colour=GOLD)
    arms(p, "#27365f", "#27365f", skin, epaulette=GOLD, band=False)
    legs(p, "#e3d8c2", "#2a2320", stripe=False)
    p.save()


def researcher(name, skin, woman=True):
    """The Observatory: a long ivory coat, a violet waistcoat, goggles on the hair, a chart under the arm."""
    p = Person(name)
    head(p, skin, lashes=woman, brow="#7a4526" if woman else "#3a3230")
    if woman:
        hair_bun(p, "#8b4d22", "#6d3a18")
    else:
        hair_short(p, "#4c4440", "#332c29")
    goggles(p, 5.16)
    p.b("Body", "#efe7d6", -1.0, -0.5, 1.98, 1.0, 0.5, 4.0, 0.07)
    for s in (-1, 1):
        p.b("Body", "#efe7d6", min(s * 0.3, s * 1.06), -0.56, 0.85, max(s * 0.3, s * 1.06), 0.56, 3.98, 0.05)
        p.line("Body", GOLD, [(s * 0.3, 0.9), (s * 0.3, 3.3), (s * 0.62, 3.9)][::1 if s > 0 else -1], -0.56, 0.07)
    p.b("Body", "#efe7d6", -0.6, 0.3, 0.85, 0.6, 0.57, 3.98, 0.04)
    p.b("Body", "#5a4a86", -0.34, -0.55, 2.1, 0.34, -0.4, 3.7, 0.02)
    p.b("Body", "#f7f1e4", -0.26, -0.56, 3.6, 0.26, -0.4, 4.04, 0.02)
    for i in range(3):
        p.b("Body", GOLD, -0.05, -0.6, 2.4 + 0.4 * i, 0.05, -0.54, 2.5 + 0.4 * i, 0.0)
    p.badge("Body", 0.68, 3.4, -0.56, 0.2)
    p.badge("Body", 0.0, 3.4, 0.57, 0.3, False)
    belt(p, pouch=True, charm=True, z=2.24)
    arms(p, "#efe7d6", "#efe7d6", skin, cuff="#5a4a86", band=False)
    p.limbs["ArmL"].cylinder("Paint", (1.5, -0.95, 2.5), (1.5, 0.75, 2.72), 0.17, sides=8, colour="#f3e6c6")
    for y, z in ((-0.6, 2.545), (0.4, 2.675)):
        p.limbs["ArmL"].cylinder("Paint", (1.5, y, z), (1.5, y + 0.1, z + 0.013), 0.19, sides=8, colour=GOLD)
    legs(p, "#3c3560", "#4a352a", stripe=False)
    p.save()


def merchant(name, skin, hair, c, dark, stripe, stripe2, scarf, cloth, woman=False, beard=None):
    """The market: rolled sleeves, a striped waistcoat, an apron with a pocket, a neckerchief."""
    p = Person(name)
    head(p, skin, brow=dark, smile=0.24, lashes=woman, beard=beard)
    hair(p, c, dark)
    p.b("Body", "#f1e7d3", -1.0, -0.5, 1.98, 1.0, 0.5, 4.0, 0.07)
    for i, x in enumerate((-0.86, -0.6, 0.6, 0.86)):
        p.b("Body", stripe if i % 3 else stripe2, x - 0.14, -0.55, 2.1, x + 0.14, 0.55, 3.96, 0.02)
    p.b("Body", stripe, -0.8, 0.4, 2.1, 0.8, 0.56, 3.96, 0.03)
    p.b("Body", scarf, -0.52, -0.62, 3.74, 0.52, 0.6, 4.08, 0.08)
    p.poly("Body", scarf, [(-0.26, 3.78), (0.0, 3.36), (0.26, 3.78)], -0.6, 0.06)
    apron(p, cloth, "#c9803a")
    arms(p, "#f1e7d3", "#f1e7d3", skin, trim="#e0d3b8", bare=True)
    legs(p, "#5a4634", "#33271f", trim=None, stripe=False)
    p.save()


def gardener(name, skin, woman=True):
    """The gardens: a straw hat, a green apron with shears, gloves, high boots."""
    p = Person(name)
    head(p, skin, lashes=woman, brow="#1d1714" if woman else "#b9b2a6", beard=None if woman else "#cfc9bd")
    if woman:
        hair_tail(p, "#241812", "#1a110c", False, "#c8553f")
    else:
        p.b("Head", "#cfc9bd", -0.66, -0.3, 4.6, 0.66, 0.68, 5.2, 0.14)
    straw_hat(p, "#e2c684", "#c8553f" if woman else "#2f7f86")
    p.b("Body", "#f1e7d3", -1.0, -0.5, 1.98, 1.0, 0.5, 4.0, 0.07)
    p.b("Body", "#c8553f", -0.54, -0.62, 3.74, 0.54, 0.6, 4.08, 0.08)
    apron(p, "#4f7d4c", "#3c6340", 0.7)
    p.b("Body", GOLD, -0.3, -0.78, 1.8, -0.2, -0.72, 2.3, 0.0)
    p.b("Body", GOLD, -0.12, -0.78, 1.8, -0.02, -0.72, 2.3, 0.0)
    arms(p, "#f1e7d3", "#f1e7d3", "#8a6a44", trim="#4f7d4c", bare=True)
    legs(p, "#6a5a42", "#4f7d4c", trim="#e2c684", stripe=False, high=1.1)
    p.save()


PEOPLE = {
    "AgentA": lambda: agent("AgentA", "#f0b98a", hair_messy, "#2f2522", "#211a18"),
    "AgentB": lambda: agent("AgentB", "#8f5b3b", hair_tail, "#1f1613", "#17100e", True),
    "AgentC": lambda: agent("AgentC", "#e6b48c", hair_bob, "#a5532a", "#84401f", True),
    "AgentInstructor": instructor,
    "AgentMentor": mentor,
    "CadetA": lambda: cadet("CadetA", "#f3c9a4", hair_bun, "#d9b15c", "#b98f43", True),
    "CadetB": lambda: cadet("CadetB", "#74492f", hair_short, "#1b1412", "#14100e"),
    "NavigatorA": lambda: navigator("NavigatorA", "#8a5a3a"),
    "NavigatorB": lambda: navigator("NavigatorB", "#f0c39c", True),
    "ResearcherA": lambda: researcher("ResearcherA", "#efc7a2"),
    "ResearcherB": lambda: researcher("ResearcherB", "#a8714a", False),
    "MerchantA": lambda: merchant("MerchantA", "#d9a06b", hair_short, "#5d3a22", "#442a18", "#a5492f", "#7e3524", "#2f7f86", "#e9dcc0"),
    "MerchantB": lambda: merchant("MerchantB", "#7a4e33", hair_bun, "#1d1714", "#15100e", "#3c6a9a", "#2b4d74", "#e0a63c", "#f0e4cc", True),
    "MerchantC": lambda: merchant("MerchantC", "#f0c9a4", hair_grey, "#b9b0a2", "#8f877b", "#4f7d6a", "#3a5f50", "#a8433a", "#d8c39c", False, "#b9b0a2"),
    "GardenerA": lambda: gardener("GardenerA", "#94623f"),
    "GardenerB": lambda: gardener("GardenerB", "#e6b48c", False),
}


def sheet():
    q = []
    for i, name in enumerate(PEOPLE):
        at = Matrix.Translation(((i % 5) * 5.2 - 10.4, i // 5 * 8, i // 5 * 4.5)) @ Matrix.Rotation(math.pi + math.radians(-14), 4, "Z")
        q += [("%s.%s" % (name, l), at) for l in LIMBS]
    show("AgentSheet", q, [((0, -34, 15), (0, 4, 6.4), 44)])


def mentor_sheet():
    q = []
    for i, turn in enumerate((-32, 40, 190)):
        at = Matrix.Translation((i * 5 - 5, 0, 0)) @ Matrix.Rotation(math.pi + math.radians(turn), 4, "Z")
        q += [("AgentMentor.%s" % l, at) for l in LIMBS]
    show("MentorSheet", q, [((0, -22, 6), (0, 0, 2.9), 42)])


if __name__ == "__main__":
    main(PEOPLE, {"AgentSheet": sheet, "MentorSheet": mentor_sheet})
