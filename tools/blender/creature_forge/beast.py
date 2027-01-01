"""CREATURE FORGE: what the four-legged creatures share. Shapes cut from stone, paws, and a set of clips made from a few
numbers and poses. Each creature still brings its own anatomy, its own way to sleep, to appear and to attack."""
import math

import numpy as np

from .forge import Chunk, arr, basis, curve, euler, hull, join, lerp, noise, smoothstep, unit
from .motion import Clip, both, gait, merge, put


# ------------------------------------------------------------------------------------------------- shapes


def gem(k, stations, sides=7, width=0.1, turn=0.0, up=(0, 0, 1), angle=62.0, jitter=0.0):
    """A muscle cut from stone: the convex hull of outlines along a line. A station is (centre, across, tall)."""
    if k.lod == 2:
        sides = max(4, sides - 3)
    elif k.lod == 1:
        sides = max(5, sides - 1)
    pts = []
    c = arr([s[0] for s in stations])
    for i, (p, a, b) in enumerate(stations):
        d = c[min(i + 1, len(c) - 1)] - c[max(i - 1, 0)]
        m = basis(d, up)
        for j in range(sides):
            t = 2 * math.pi * (j + 0.5 * (i % 2)) / sides + math.radians(turn)
            q = 1 + (k.r.uniform(-jitter, jitter) if jitter else 0)
            pts.append(arr(p) + m[:, 0] * math.cos(t) * a * q + m[:, 2] * math.sin(t) * b * q)
    return hull(pts, width if k.lod == 0 else 0, angle, merge=7.0 if k.lod < 2 else 14.0)


def taper(a, b, r0, r1, belly=1.15, at=0.35, flat=1.0):
    """Stations of a limb from a to b that swells at `at`."""
    a, b = arr(a), arr(b)
    return [(a, r0 * 0.72, r0 * 0.72 * flat), (lerp(a, b, at), max(r0, r1) * belly, max(r0, r1) * belly * flat), (lerp(a, b, 0.78), lerp(r0, r1, 0.7), lerp(r0, r1, 0.7) * flat), (b, r1 * 0.8, r1 * 0.8 * flat)]


def paw(k, at, size, toes=4, spread=34.0, claw=0.5, forward=-90.0, flat=0.62):
    """(body of the paw, toes, claws) on the ground at z = 0, pointing to -y. `at`: middle of the paw on the ground."""
    x, y, _ = at
    body = gem(k, [((x, y + size * 0.55, size * 0.52), size * 0.5, size * 0.46), ((x, y, size * 0.46), size * 0.74, size * 0.5), ((x, y - size * 0.45, size * 0.3), size * 0.72, size * 0.34)], 8, size * 0.07)
    body.v[:, 2] = np.maximum(body.v[:, 2], 0)
    out, claws = [], []
    for i in range(toes):
        s = (i + 0.5) / toes * 2 - 1
        a = math.radians(forward + s * spread)
        d = np.array([math.cos(a), math.sin(a), 0])
        w = size * 0.235 * (4 / toes) ** 0.7
        base = np.array([x + s * size * 0.52, y - size * 0.3, 0])
        l = size * (0.86 - 0.16 * abs(s))
        st = [(base + (0, 0, size * 0.36), w * 0.9, size * 0.2), (base + d * l * 0.45 + (0, 0, size * 0.33), w * 1.05, size * 0.27), (base + d * l + (0, 0, size * 0.15), w * 0.72, size * 0.15)]
        toe = gem(k, st, 6, size * 0.05)
        toe.v[:, 2] = np.maximum(toe.v[:, 2], 0)
        out.append(toe)
        if claw:
            tip = base + d * l * 0.9 + (0, 0, size * 0.2)
            claws.append(k.blade([tip, tip + d * size * claw * 0.55 + (0, 0, size * 0.03), tip + d * size * claw - (0, 0, size * 0.16)], [w * 0.5, w * 0.36, 0.01], 0.9, 4))
    return body, out, claws


def chain(k, points, radii, sides=7, width=0.06, gap=0.06, turn=0.0, flat=1.0, belly=1.08):
    """Stones of a tail or a neck, one for each pair of points."""
    out = []
    p, r = arr(points), arr(radii)
    for i in range(len(p) - 1):
        d = unit(p[i + 1] - p[i])
        a, b = p[i] + d * gap, p[i + 1] + d * r[i + 1] * 0.25
        out.append(gem(k, [(a, r[i] * 0.86, r[i] * 0.86 * flat), (lerp(a, b, 0.3), r[i] * belly, r[i] * belly * flat), (b, r[i + 1] * 0.8, r[i + 1] * 0.8 * flat)], sides, width, turn))
    return out


def scale_row(k, points, normals, length, half, ridge, thick, bend=20.0, lift=18.0, rows=5, edge=0.08):
    """Overlapping plates along a line: each starts at a point, lies on the normal and leans back along the line."""
    out = []
    p, n = arr(points), arr(normals)
    for i in range(len(p)):
        d = unit((p[i + 1] - p[i]) if i + 1 < len(p) else (p[i] - p[i - 1]))
        nn = unit(n[i] - d * np.dot(n[i], d))
        q = lambda v: v(i / max(1, len(p) - 1)) if callable(v) else v
        a = math.radians(q(lift))
        f = d * math.cos(a) + nn * math.sin(a)
        u = nn * math.cos(a) - d * math.sin(a)
        pl = k.plate(q(length), q(half), q(ridge), q(thick), bend=q(bend), rows=rows, edge=edge)
        out.append(pl.turn(basis(f, u)).move(p[i]))
    return out


def eye(k, at, forward, size, slant=18.0, side=1, squash=0.42):
    """A slit of light that looks forward."""
    o = [(-1.0, 0.1), (-0.2, 0.62), (0.75, 0.55), (1.05, 0.0), (0.3, -0.42), (-0.5, -0.36)]
    c = k.prism([(x * size * side, z * size * squash * 1.6) for x, z in o], size * 0.35, 0 if k.lod else size * 0.05)
    c.rot(0, -slant * side, 0)
    return c.turn(basis(-arr(forward), (0, 0, 1))).move(at)


# -------------------------------------------------------------------------------------------------- clips


class Beast:
    """Clips of a creature with four feet (or more). Numbers in studs; `s` is the size that amplitudes scale with.

    `ready`   pose of the joints when it stands awake          `stance`  leg -> (place from rest, turn) when awake
    `sleep`   pose of the joints in the Dormant state           `den`     leg -> (place, turn) when asleep
    """

    def __init__(self, rig, s, ready, stance, sleep, den, spine=("Pelvis", "Torso", "Neck", "Head"), tail=(), jaw=None, seam=0.85, dim=0.06, channels=("eye", "core", "seam"), lag=(40, 7, 0.9)):
        self.rig, self.s, self.ready, self.stance, self.sleep, self.den = rig, s, ready, stance, sleep, den
        self.spine, self.tail, self.jaw, self.lag = spine, tuple(tail), jaw, lag
        self.level = {"eye": 1.0, "core": 1.0, "seam": seam}
        self.night = {"eye": 0.0, "core": 0.0, "seam": dim}
        self.channels = channels
        self.out = []

    def feet(self, clip, t=0.0, which=None, ease="io"):
        for leg, (p, r) in (which or self.stance).items():
            clip.foot(t, leg, p=p, r=r, w=1, ease=ease)
        return clip

    def lights(self, clip, t=0.0, asleep=False, **more):
        for c in self.channels:
            clip.light(t, c, more.get(c, (self.night if asleep else self.level)[c]))
        return clip

    def awake(self, name, seconds, loop=False, pose=None):
        return self.lights(self.feet(Clip(self.rig, name, seconds, loop, pose or self.ready)))

    def asleep(self, name, seconds, loop=False):
        return self.lights(self.feet(Clip(self.rig, name, seconds, loop, self.sleep), 0, self.den), 0, True)

    def dormant(self, seconds=6, breath=0.5, pulse=0.10):
        c = self.asleep("Dormant", seconds, True)
        w = 2 * math.pi / seconds
        body, chest = self.spine[0], self.spine[1]
        c.add(lambda t: {chest: (breath * math.sin(w * t), 0, 0), body: (0, 0, 0, 0, 0, 0.004 * self.s * breath * math.sin(w * t))})
        if "seam" in self.channels:
            c.light(seconds * 0.45, "seam", self.night["seam"] + pulse).light(seconds * 0.8, "seam", self.night["seam"]).light(seconds, "seam", self.night["seam"])
        self.out.append(c)
        return c

    def idle(self, seconds=6, breath=1.0, sway=1.0, extra=None):
        c = self.awake("ReadyIdle", seconds, True)
        w, s = 2 * math.pi / seconds, self.s
        body, chest, neck, head = (list(self.spine) + [None] * 4)[:4]

        def fn(t):
            b, y = math.sin(2 * w * t), math.sin(w * t)
            o = {body: (0.5 * breath * b, 0, 0.8 * sway * y, 0.012 * s * sway * y, 0, 0.012 * s * breath * b), chest: (-1.1 * breath * b, 0, 1.0 * sway * math.sin(w * t - 0.5))}
            if neck:
                o[neck] = (1.0 * breath * math.sin(2 * w * t - 0.7), 0, 2.0 * sway * math.sin(w * t - 0.9))
            if head:
                o[head] = (1.2 * breath * math.sin(2 * w * t - 1.2), 1.0 * sway * math.sin(w * t), 2.5 * sway * math.sin(w * t - 1.3))
            if self.jaw:
                o[self.jaw] = (1.5 * breath * (1 + math.sin(2 * w * t - 1.0)), 0, 0)
            for i, j in enumerate(self.tail):
                o[j] = (1.2 * math.sin(2 * w * t - 0.5 * i), 0, 4.0 * sway * math.sin(w * t - 0.55 * i))
            return o

        c.add(fn)
        if extra:
            c.add(extra)
        self.out.append(c)
        return c

    def look(self, seconds=5, yaw=(6, 16, 20, 26)):
        c = self.awake("LookAt", seconds, True)
        k = seconds / 5
        for t, a in ((1.1, 1), (1.9, 1), (3.3, -1), (4.1, -1), (5.0, 0)):
            for i, j in enumerate(self.spine):
                v = np.array(tuple(self.ready.get(j, (0, 0, 0)))[:3], float)
                c.key((t + 0.05 * (len(self.spine) - i - 1)) * k if t < 5 else seconds, j, r=v + np.array([0, 0, yaw[i] * a]), ease="heavy")
        if self.tail:
            c.lag(self.tail, *self.lag)
        self.out.append(c)
        return c

    def walk(self, phases, stride, seconds, lift, duty=0.6, toe=14.0, bob=1.0, twist=1.0, roll=1.0, pitch=1.0, drop=0.0, marks=None, extra=None):
        """`stride` is how far the body goes while one foot stands."""
        c = self.lights(Clip(self.rig, "Locomotion", seconds, True, self.ready))
        for leg, ph in phases.items():
            p, r = self.stance.get(leg, ((0, 0, 0), (0, 0, 0)))
            gait(c, leg, ph, (0, -stride, 0), lift, duty, toe, p, r)
            c.feet[leg]["w"].append((0.0, np.array([1.0]), "io"))
            if marks is None or leg in marks:
                c.mark((1 - ph) % 1 * seconds, "FOOT_" + leg)
        w, s = 2 * math.pi / seconds, self.s
        body, chest, neck, head = (list(self.spine) + [None] * 4)[:4]

        def fn(t):
            a, b = math.sin(w * t), math.cos(2 * w * t - 0.5)
            o = {body: (1.2 * pitch * b, 2.0 * roll * math.sin(w * t - 0.3), 3.5 * twist * math.cos(w * t), 0.02 * s * roll * a, 0, -drop + 0.03 * s * bob * b), chest: (-1.6 * pitch * math.cos(2 * w * t - 1.1), -1.4 * roll * math.sin(w * t - 0.3), -5.0 * twist * math.cos(w * t - 0.3))}
            if neck:
                o[neck] = (2.0 * pitch * math.cos(2 * w * t - 1.5), 0, 2.0 * twist * math.cos(w * t - 0.4))
            if head:
                o[head] = (-2.2 * pitch * math.cos(2 * w * t - 1.6), 0, 2.0 * twist * math.cos(w * t - 0.6))
            for i, j in enumerate(self.tail):
                o[j] = (2.0 * math.cos(2 * w * t - 0.6 * i), 0, 6.0 * twist * math.sin(w * t - 0.7 * i))
            return o

        c.add(fn)
        if extra:
            c.add(extra)
        self.out.append(c)
        return dict(stride=stride / duty, seconds=seconds)

    def strike(self, prepare, strike, follow=None, feet=None, feet2=None, t=(1.1, 0.35, 1.3), hold=0.5, late=None, glow="core", lift=0.0, hop=None):
        """TelegraphPreview, ActionPreview and Recovery from two poses. `feet`: where feet go for the preparation,
        `feet2` for the blow. `hop`: height of the jump of the blow."""
        a, b = merge(self.ready, prepare), merge(self.ready, strike)
        f = merge(b, follow) if follow else b
        x = self.awake("TelegraphPreview", t[0] + hold)
        x.pose(t[0], a, "heavy")
        for leg, (p, r) in (feet or {}).items():
            x.foot(t[0] * 0.35, leg, p=self.stance.get(leg, ((0, 0, 0),))[0], r=self.stance.get(leg, (0, (0, 0, 0)))[1])
            x.foot(t[0] * 0.95, leg, p=p, r=r, ease="heavy")
        if glow in self.channels:
            x.light(t[0], glow, 1.7)
        x.add(lambda q: {self.spine[1]: (0.5 * math.sin(q * 46) * smoothstep(t[0] * 0.8, t[0], q), 0, 0)})
        x.mark(0, "TELEGRAPH_START").mark(t[0], "TELEGRAPH_HOLD")
        y = self.lights(Clip(self.rig, "ActionPreview", t[1] + 0.55, False, a))
        place = {leg: (p, r) for leg, (p, r) in self.stance.items()}
        place.update(feet or {})
        self.feet(y, 0, place)
        y.pose(t[1], b, "in", late)
        for leg, (p, r) in (feet2 or {}).items():
            y.foot(0.02, leg, p=place[leg][0], r=place[leg][1])
            if hop:
                y.foot(t[1] * 0.55, leg, p=(arr(place[leg][0]) + arr(p)) / 2 + (0, 0, hop), r=(0, 0, 0), ease="out")
            y.foot(t[1], leg, p=p, r=r, ease="in")
        y.pose(t[1] + 0.5, f, "out")
        if glow in self.channels:
            y.keys_glow = None
            y.glow[glow] = []
            y.light(0, glow, 1.7).light(t[1], glow, 1.2).light(t[1] + 0.45, glow, 0.6)
        y.mark(t[1] * 0.9, "PREVIEW_CONTACT").mark(t[1], "IMPACT")
        z = self.lights(Clip(self.rig, "Recovery", t[2], False, f))
        place.update(feet2 or {})
        self.feet(z, 0, place)
        z.pose(t[2] * 0.9, self.ready, "heavy")
        moved = [leg for leg in place if leg in (feet or {}) or leg in (feet2 or {})]
        for i, leg in enumerate(moved):
            p, r = self.stance.get(leg, ((0, 0, 0), (0, 0, 0)))
            t0 = t[2] * (0.1 + 0.5 * i / max(1, len(moved)))
            z.step(t0, t0 + t[2] * 0.34, leg, p, self.s * 0.05 + lift, turn=r, toe=8)
        if glow in self.channels:
            z.glow[glow] = []
            z.light(0, glow, 0.6).light(t[2], glow, 1)
        if self.tail:
            for q in (x, y, z):
                q.lag(self.tail, *self.lag)
        self.out += [x, y, z]
        return x, y, z

    def stagger(self, hurt, seconds=1.5):
        c = self.awake("Stagger", seconds)
        h = merge(self.ready, hurt)
        c.pose(seconds * 0.16, h, "expo").pose(seconds * 0.4, {j: tuple(lerp(np.array((tuple(h[j]) + (0,) * 6)[:6], float), np.array((tuple(self.ready.get(j, (0,) * 6)) + (0,) * 6)[:6], float), 0.3)) for j in h}, "io").pose(seconds * 0.95, self.ready, "heavy")
        if "core" in self.channels:
            c.light(0.08, "core", 0.2).light(0.3, "core", 1.3).light(0.6, "core", 0.5).light(seconds * 0.9, "core", 1)
        if self.tail:
            c.lag(self.tail, *self.lag)
        self.out.append(c)
        return c

    def core(self, opened, seconds=1.2, ease="over"):
        o = self.awake("CoreOpen", seconds + 0.5)
        full = merge(self.ready, opened)
        o.pose(seconds, full, ease).light(seconds, "core", 2.0).mark(seconds, "CORE_EXPOSED")
        q = self.lights(self.feet(Clip(self.rig, "CoreClose", seconds + 0.3, False, full)), core=2.0)
        q.pose(seconds, merge({j: (0,) * 6 for j in opened}, self.ready), "heavy").light(seconds, "core", 1)
        self.out += [o, q]


def lying(rig, body, feet_at):
    """`den` from places on the ground: leg -> world place of the ankle."""
    return {leg: (tuple(arr(p) - rig.rest(leg)), r) for leg, (p, r) in feet_at.items()}


def march(rig, c, home, path, steps, lift, toe=12.0):
    """Feet that carry a body along a way. `path(t)` -> (x, y, yaw) of the body from where it stands at rest, turning about
    `home`; `steps`: leg -> [(from, until, aim)]: the foot comes down where it belongs when the body is at path(aim)."""
    q = arr((home[0], home[1], 0))
    for leg, list_ in steps.items():
        for t0, t1, aim in list_:
            x, y, yaw = path(aim)
            p = euler(0, 0, yaw) @ (rig.rest(leg) - q) + q + (x, y, 0) - rig.rest(leg)
            c.step(t0, t1, leg, tuple(p), lift, turn=(0, 0, yaw), toe=toe)
            c.mark(t1, "FOOT_" + leg)
