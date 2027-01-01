"""CREATURE FORGE: the animation half. Clips are written as keys on joints, legs follow targets on the ground, and
everything is baked to one rotation and one shift per joint and frame, so the game and the renders show the same pose at
the same time.

At rest every joint is turned like the creature itself (x to its left, -y forward, z up). A pose gives a joint a turn
(degrees about x, y, z, in that order) about its pivot and a shift in studs, both in the axes of its parent.
"""
import math

import numpy as np

FPS = 30

# The names of the contract (05) and the older names of the same clips (01).
ALIASES = {"Dormant": "DORMANT_IDLE", "Reveal": "AWAKEN", "ReadyIdle": "IDLE", "Locomotion": "LOCOMOTION", "LookAt": "TURN", "TelegraphPreview": "PREPARE_A",
           "ActionPreview": "ACTION_A_PREVIEW", "Recovery": "RECOVER", "Stagger": "STAGGER", "CoreOpen": "CORE_OPEN", "CoreClose": "CORE_CLOSE", "Reset": "DEACTIVATE"}


def q_euler(d):
    """Quaternions (w, x, y, z) of degrees (..., 3): about x, then y, then z."""
    a = np.radians(np.asarray(d, float)) / 2
    c, s = np.cos(a), np.sin(a)
    cx, cy, cz, sx, sy, sz = c[..., 0], c[..., 1], c[..., 2], s[..., 0], s[..., 1], s[..., 2]
    return np.stack([cx * cy * cz + sx * sy * sz, sx * cy * cz - cx * sy * sz, cx * sy * cz + sx * cy * sz, cx * cy * sz - sx * sy * cz], axis=-1)


def q_mul(a, b):
    aw, ax, ay, az = (a[..., i] for i in range(4))
    bw, bx, by, bz = (b[..., i] for i in range(4))
    return np.stack([aw * bw - ax * bx - ay * by - az * bz, aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx, aw * bz + ax * by - ay * bx + az * bw], axis=-1)


def q_mat(q):
    w, x, y, z = (q[..., i] for i in range(4))
    return np.stack([
        np.stack([1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y)], -1),
        np.stack([2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x)], -1),
        np.stack([2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y)], -1)], -2)


def mat_q(m):
    t = np.trace(m)
    if t > 0:
        s = math.sqrt(t + 1) * 2
        q = [s / 4, (m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s]
    else:
        i = int(np.argmax(np.diag(m)))
        j, k = (i + 1) % 3, (i + 2) % 3
        s = math.sqrt(max(1e-12, 1 + m[i, i] - m[j, j] - m[k, k])) * 2
        q = [0, 0, 0, 0]
        q[0] = (m[k, j] - m[j, k]) / s
        q[1 + i] = s / 4
        q[1 + j] = (m[j, i] + m[i, j]) / s
        q[1 + k] = (m[k, i] + m[i, k]) / s
    q = np.array(q)
    return q / np.linalg.norm(q)


def _unit(v):
    return v / max(1e-9, np.linalg.norm(v))


def _back(t, k=1.4):
    t -= 1
    return t * t * ((k + 1) * t + k) + 1


def _bounce(t):
    """Arrives hard, gives a little, settles."""
    if t < 0.62:
        return (t / 0.62) ** 2.4
    u = (t - 0.62) / 0.38
    return 1 - math.sin(u * math.pi) * 0.06 * (1 - u)


EASE = {
    "lin": lambda t: t,
    "io": lambda t: t * t * (3 - 2 * t),
    "sine": lambda t: 0.5 - 0.5 * math.cos(math.pi * t),
    "in": lambda t: t ** 2.4,
    "out": lambda t: 1 - (1 - t) ** 2.6,
    "expo": lambda t: 1 - (1 - t) ** 5,
    "heavy": lambda t: t ** 3 * (t * (6 * t - 15) + 10),
    "back": _back,
    "over": lambda t: _back(t, 2.6),
    "land": _bounce,
    "hold": lambda t: 0.0 if t < 1 else 1.0,
}


class Rig:
    def __init__(self, creature, legs=None):
        self.order = list(creature.order)
        self.index = {n: i for i, n in enumerate(self.order)}
        self.parent = [self.index[creature.joints[n][0]] if creature.joints[n][0] else -1 for n in self.order]
        self.pivot = np.array([creature.joints[n][1] for n in self.order])
        self.legs = {}  # name -> dict(hip, knee, ankle, pole)
        for name, leg in (legs or {}).items():
            self.leg(name, **leg)

    def leg(self, name, hip, knee, ankle, pole=(0, -1, 0)):
        """Two bones that reach for the ankle. `pole` is where the knee points."""
        self.legs[name] = dict(hip=self.index[hip], knee=self.index[knee], ankle=self.index[ankle], pole=np.array(pole, float))

    def rest(self, leg):
        return self.pivot[self.legs[leg]["ankle"]]

    def solve(self, q, p, targets=None):
        """World matrices of one frame. `q` (joints, 4), `p` (joints, 3). `targets`: leg -> (place, foot turn, weight).
        Writes the turns of the legs back into q, so that the baked clip needs no solver."""
        n = len(self.order)
        R, T = np.zeros((n, 3, 3)), np.zeros((n, 3))
        local = q_mat(q)
        by_hip = {}
        for name, t in (targets or {}).items():
            by_hip[self.legs[name]["hip"]] = (self.legs[name], t)
        done = {}
        for i in range(n):
            a = self.parent[i]
            if a < 0:
                T[i] = self.pivot[i] + p[i]
                R[i] = local[i]
                continue
            T[i] = T[a] + R[a] @ (self.pivot[i] - self.pivot[a] + p[i])
            R[i] = R[a] @ local[i]
            if i in by_hip:
                leg, (goal, turn, weight) = by_hip[i]
                if weight > 0:
                    for j, m in self._reach(leg, T[i], goal, turn, R[a]).items():
                        done[j] = (m, weight)
            if i in done:
                m, w = done[i]
                if w >= 1:
                    R[i] = m
                else:
                    R[i] = q_mat(slerp(mat_q(R[i]), mat_q(m), w))
                q[i] = mat_q(R[a].T @ R[i])
        return R, T

    def _reach(self, leg, hip, goal, turn, up):
        h, k, a = self.pivot[leg["hip"]], self.pivot[leg["knee"]], self.pivot[leg["ankle"]]
        l1, l2 = np.linalg.norm(k - h), np.linalg.norm(a - k)
        d = goal - hip
        dist = np.linalg.norm(d)
        dist = min(max(dist, abs(l1 - l2) + 1e-3), (l1 + l2) * 0.9995)
        d = _unit(d)
        pole = turn @ leg["pole"]
        side = _unit(np.cross(d, pole))
        front = np.cross(side, d)
        cos1 = (l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)
        sin1 = math.sqrt(max(0, 1 - cos1 * cos1))
        knee = hip + (d * cos1 + front * sin1) * l1
        ankle = hip + d * dist
        rest_side = _unit(np.cross(_unit(a - h), leg["pole"]))

        def frame(x, s):
            x = _unit(x)
            s = _unit(s - x * np.dot(s, x))
            return np.stack([x, s, np.cross(x, s)], axis=1)

        m1 = frame(knee - hip, side) @ frame(k - h, rest_side).T
        m2 = frame(ankle - knee, side) @ frame(a - k, rest_side).T
        return {leg["hip"]: m1, leg["knee"]: m2, leg["ankle"]: turn}


def slerp(a, b, t):
    d = float(np.dot(a, b))
    if d < 0:
        b, d = -b, -d
    if d > 0.9995:
        q = a + (b - a) * t
        return q / np.linalg.norm(q)
    o = math.acos(d)
    return (math.sin((1 - t) * o) * a + math.sin(t * o) * b) / math.sin(o)


class Clip:
    """Keys: `key(time, joint, r=(x, y, z), p=(x, y, z), ease=...)`. The ease shapes the way INTO that key."""

    def __init__(self, rig, name, seconds, loop=False, pose=None):
        self.rig, self.name, self.seconds, self.loop = rig, name, float(seconds), loop
        self.keys = {}  # (joint, "r" or "p") -> [(t, value, ease)]
        self.feet = {}  # leg -> {"p": keys, "r": keys, "w": keys}
        self.extra = []  # fn(t) -> {joint: ((rx, ry, rz), (px, py, pz))}
        self.lags = []
        self.marks = []
        self.glow = {}  # channel -> keys of brightness
        self.hide = {}  # part -> [(t, visible)]
        self.pins = {}  # joint -> fn(t) giving (turn, place, share) in the world
        if pose:
            self.pose(0, pose)

    def key(self, t, joint, r=None, p=None, ease="io"):
        assert joint in self.rig.index, joint
        if r is not None:
            self.keys.setdefault((joint, "r"), []).append((float(t), np.array(r, float), ease))
        if p is not None:
            self.keys.setdefault((joint, "p"), []).append((float(t), np.array(p, float), ease))
        return self

    def pose(self, t, pose, ease="io", late=None):
        """A whole pose: {joint: (rx, ry, rz)} or {joint: (rx, ry, rz, px, py, pz)}; `late` delays single joints."""
        for joint, v in pose.items():
            at = t + (late or {}).get(joint, 0)
            self.key(at, joint, r=v[:3], p=v[3:6] if len(v) > 3 else None, ease=ease)
        return self

    def foot(self, t, leg, p=None, r=None, w=None, ease="io"):
        """Where the ankle is, from its place at rest (studs), how the foot is turned, and how much the leg obeys."""
        f = self.feet.setdefault(leg, {"p": [], "r": [], "w": []})
        for k, v in (("p", p), ("r", r)):
            if v is not None:
                f[k].append((float(t), np.array(v, float), ease))
        if w is not None:
            f["w"].append((float(t), np.array([w], float), ease))
        return self

    def step(self, t0, t1, leg, to, lift, turn=(0, 0, 0), toe=10.0, land=0.0):
        """One step: lifts, carries and sets down the foot."""
        keys = self.feet.setdefault(leg, {"p": [], "r": [], "w": []})
        now = keys["p"][-1][1] if keys["p"] else np.zeros(3)
        was = keys["r"][-1][1] if keys["r"] else np.zeros(3)
        to, turn = np.array(to, float), np.array(turn, float)
        mid = (now + to) / 2 + np.array([0, 0, lift])
        self.foot(t0, leg, p=now, r=was)
        self.foot(t0 + (t1 - t0) * 0.45, leg, p=mid, r=(was + turn) / 2 + np.array([toe, 0, 0]), ease="io")
        self.foot(t0 + (t1 - t0) * 0.82, leg, p=to + np.array([0, 0, lift * 0.28]), r=turn + np.array([-toe * 0.6, 0, 0]), ease="lin")
        self.foot(t1, leg, p=to, r=turn, ease="in")
        return self

    def add(self, fn):
        self.extra.append(fn)
        return self

    def lag(self, joints, stiff=60.0, damp=9.0, much=1.0):
        """Loose ends: these joints trail behind the turning of their parents and swing back."""
        self.lags.append((list(joints), stiff, damp, much))
        return self

    def pin(self, joint, fn):
        """A joint (and what hangs on it) follows a place of the world. fn(t) gives (3x3 turn, place, share 0..1).
        Without a place (None) it stays on its own hinge and only keeps its heading."""
        self.pins[joint] = fn
        return self

    def mark(self, t, name):
        self.marks.append((float(t), name))
        return self

    def light(self, t, channel, value, ease="io"):
        self.glow.setdefault(channel, []).append((float(t), np.array([value], float), ease))
        return self

    def show(self, t, part, visible):
        self.hide.setdefault(part, []).append((float(t), bool(visible)))
        return self

    def _value(self, keys, t, zero):
        if not keys:
            return zero
        if t <= keys[0][0]:
            return keys[0][1]
        for (t0, a, _), (t1, b, e) in zip(keys, keys[1:]):
            if t < t1:
                return a + (b - a) * EASE[e]((t - t0) / max(1e-6, t1 - t0))
        return keys[-1][1]

    def frames(self):
        return max(2, int(round(self.seconds * FPS)) + 1)

    def bake(self):
        for d in [self.keys] + list(self.feet.values()) + [self.glow]:
            for k in d:
                d[k].sort(key=lambda x: x[0])
        rig, n, m = self.rig, self.frames(), len(self.rig.order)
        e, p = np.zeros((n, m, 3)), np.zeros((n, m, 3))
        zero = np.zeros(3)
        times = np.arange(n) / FPS
        times[-1] = self.seconds
        for (joint, kind), keys in self.keys.items():
            out = e if kind == "r" else p
            i = rig.index[joint]
            for f, t in enumerate(times):
                out[f, i] += self._value(keys, t, zero)
        for fn in self.extra:
            for f, t in enumerate(times):
                for joint, v in fn(t).items():
                    i = rig.index[joint]
                    e[f, i] += v[:3]
                    if len(v) > 3:
                        p[f, i] += v[3:6]
        q = q_euler(e)
        if self.lags:
            self._swing(q, p)
        R, T = np.zeros((n, m, 3, 3)), np.zeros((n, m, 3))
        for f, t in enumerate(times):
            targets = {}
            for leg, k in self.feet.items():
                w = self._value(k["w"], t, np.array([1.0]))[0]
                targets[leg] = (rig.rest(leg) + self._value(k["p"], t, zero), q_mat(q_euler(self._value(k["r"], t, zero))), float(w))
            if self.pins:
                bent = q[f].copy()  # a pinned part may hang from a leg: first see how the leg bends
                rig.solve(bent, p[f], targets)
                self._pin(q[f], p[f], t, bent)
            R[f], T[f] = rig.solve(q[f], p[f], targets)
        for f in range(1, n):
            flip = np.sum(q[f] * q[f - 1], axis=1) < 0
            q[f][flip] *= -1
        glow = {c: np.array([self._value(k, t, np.array([0.0]))[0] for t in times]) for c, k in self.glow.items()}
        return dict(name=self.name, seconds=self.seconds, loop=self.loop, times=times, q=q, p=p, R=R, T=T, marks=sorted(self.marks), glow=glow, hide=self.hide)

    def _pin(self, q, p, t, bent):
        rig = self.rig
        R, T = np.zeros((len(rig.order), 3, 3)), np.zeros((len(rig.order), 3))
        for i, name in enumerate(rig.order):
            a = rig.parent[i]
            Ra, Ta, pa = (np.eye(3), np.zeros(3), np.zeros(3)) if a < 0 else (R[a], T[a], rig.pivot[a])
            if name in self.pins:
                turn, at, share = self.pins[name](t)
                if share > 0:
                    shift = p[i] if at is None else Ra.T @ (np.array(at, float) - Ta) - (rig.pivot[i] - pa)
                    q[i] = slerp(q[i], mat_q(Ra.T @ turn), min(1.0, share))
                    bent[i] = q[i]
                    p[i] = p[i] * (1 - share) + shift * share
            R[i] = Ra @ q_mat(bent[i])
            T[i] = Ta + Ra @ (rig.pivot[i] - pa + p[i])

    def _swing(self, q, p):
        """A damped spring per loose joint, driven by how its parent turns. Loops run twice so that the ends meet."""
        rig = self.rig
        n = len(q)
        dt = 1 / FPS
        for joints, stiff, damp, much in self.lags:
            for joint in joints:
                i = rig.index[joint]
                a = rig.parent[i]
                world = np.zeros((n, 3, 3))
                chain = []
                while a >= 0:
                    chain.append(a)
                    a = rig.parent[a]
                for f in range(n):
                    M = np.eye(3)
                    for j in reversed(chain):
                        M = M @ q_mat(q[f, j])
                    world[f] = M
                x, v = np.zeros(3), np.zeros(3)
                out = np.zeros((n, 3))
                for turn in range(2 if self.loop else 1):
                    for f in range(n):
                        g = world[f] @ world[f - 1].T if f else (world[0] @ world[-2].T if self.loop else np.eye(3))
                        w = np.array([g[2, 1] - g[1, 2], g[0, 2] - g[2, 0], g[1, 0] - g[0, 1]]) / 2
                        x = x - world[f].T @ w * much
                        v = v + (-stiff * x - damp * v) * dt
                        x = x + v * dt
                        out[f] = x
                if self.loop:
                    out[-1] = out[0]
                q[:, i] = q_mul(q[:, i], q_euler(np.degrees(np.clip(out, -1.1, 1.1))))


def copy_end(baked, rig):
    """The last frame of a clip as a pose that another clip can start from (turns as quaternions)."""
    return baked["q"][-1].copy(), baked["p"][-1].copy()


def swept(parts, baked_list, rig, every=6):
    """The box that the creature sweeps through in each clip, from the corners of the boxes of its parts."""
    corners = {}
    for m in parts:
        lo, hi = m["v"].min(axis=0), m["v"].max(axis=0)
        names = m.get("bones") or [m["joint"]]
        for j in names:
            corners.setdefault(rig.index[j], []).append(np.array([[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]))
    out = {}
    for b in baked_list:
        lo, hi = np.full(3, 1e9), np.full(3, -1e9)
        for f in range(0, len(b["q"]), every):
            for j, boxes in corners.items():
                v = np.concatenate(boxes) - rig.pivot[j]
                w = v @ b["R"][f, j].T + b["T"][f, j]
                lo, hi = np.minimum(lo, w.min(axis=0)), np.maximum(hi, w.max(axis=0))
        out[b["name"]] = (lo, hi)
    return out


def place(m, baked, frame, rig):
    """The points and normals of a part in a frame of a clip."""
    R, T = baked["R"][frame], baked["T"][frame]
    if m.get("w") is not None:
        v, n = np.zeros_like(m["v"]), np.zeros_like(m["n"])
        for k, name in enumerate(m["bones"]):
            j = rig.index[name]
            w = m["w"][:, k:k + 1]
            v += w * ((m["v"] - rig.pivot[j]) @ R[j].T + T[j])
            n += w * (m["n"] @ R[j].T)
        return v, n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    j = rig.index[m["joint"]]
    return (m["v"] - rig.pivot[j]) @ R[j].T + T[j], m["n"] @ R[j].T


# ------------------------------------------------------------------------------------------ tools for the clips


def both(joint, v):
    """The same turn on both sides: {"Arm": v} for the left and its mirror image for the right."""
    v = tuple(v) + (0,) * (6 - len(v))
    return {joint + "_L": v, joint + "_R": (v[0], -v[1], -v[2], -v[3], v[4], v[5])}


def merge(*poses):
    out = {}
    for p in poses:
        out.update(p)
    return out


def m_euler(m):
    """Degrees about x, then y, then z, of a matrix."""
    y = math.asin(max(-1, min(1, -m[2, 0])))
    if abs(m[2, 0]) < 0.99999:
        x, z = math.atan2(m[2, 1], m[2, 2]), math.atan2(m[1, 0], m[0, 0])
    else:
        x, z = math.atan2(-m[1, 2], m[1, 1]), 0.0
    return tuple(math.degrees(a) for a in (x, y, z))


def put(rig, world, base=None):
    """A pose in which joints stand at places of the world: {joint: (x, y, z, rx, ry, rz)}; the others follow their
    parent or `base`, a pose in the usual form."""
    out = {}
    R, T = {}, {}
    for i, name in enumerate(rig.order):
        a = rig.parent[i]
        Ra, Ta, pa = (np.eye(3), np.zeros(3), np.zeros(3)) if a < 0 else (R[a], T[a], rig.pivot[a])
        v = (base or {}).get(name)
        if name in world:
            w = tuple(world[name]) + (0,) * (6 - len(world[name]))
            T[i] = np.array(w[:3], float)
            R[i] = q_mat(q_euler(w[3:6]))
            r = m_euler(Ra.T @ R[i])
            p = Ra.T @ (T[i] - Ta) - (rig.pivot[i] - pa)
            out[name] = (*r, *p)
        else:
            v = tuple(v) + (0,) * (6 - len(v)) if v else (0,) * 6
            T[i] = Ta + Ra @ (rig.pivot[i] - pa + np.array(v[3:6]))
            R[i] = Ra @ q_mat(q_euler(v[:3]))
            if name in (base or {}):
                out[name] = v
    return out


def gait(clip, leg, phase, stride, lift, duty=0.62, toe=12.0, base=(0, 0, 0), turn=(0, 0, 0), cycles=1):
    """A foot that stands still on moving ground: `stride` is how far the creature goes while the foot stands."""
    stride, base = np.array(stride, float), np.array(base, float)
    length = clip.seconds / cycles

    def fn(t):
        u = (t / length + phase) % 1.0
        if u < duty:
            k = u / duty
            return base + stride * (0.5 - k), (0, 0, 0)
        k = (u - duty) / (1 - duty)
        e = k * k * (3 - 2 * k)
        up = math.sin(math.pi * k ** 0.85) * lift
        roll = math.sin(2 * math.pi * k) * toe
        return base + stride * (e - 0.5) + np.array([0, 0, up]), (roll, 0, 0)

    for i in range(clip.frames()):
        t = min(i / FPS, clip.seconds)
        p, r = fn(t if t < clip.seconds else 0.0)
        clip.foot(t, leg, p=p, r=tuple(np.array(r) + np.array(turn)), ease="lin")
    return clip


def reverse(baked, name, seconds, rig, hide=None):
    """A clip played backwards in another time (the Reset of most creatures is the Reveal undone)."""
    n = max(2, int(round(seconds * FPS)) + 1)
    src = (1 - np.linspace(0, 1, n)) * (len(baked["q"]) - 1)
    lo = np.floor(src).astype(int)
    hi = np.minimum(lo + 1, len(baked["q"]) - 1)
    k = (src - lo)[:, None, None]
    q = baked["q"][lo] * (1 - k) + baked["q"][hi] * k
    q /= np.linalg.norm(q, axis=2, keepdims=True)
    p = baked["p"][lo] * (1 - k) + baked["p"][hi] * k
    R, T = np.zeros((n, len(rig.order), 3, 3)), np.zeros((n, len(rig.order), 3))
    for f in range(n):
        R[f], T[f] = rig.solve(q[f], p[f])
    glow = {c: v[lo] * (1 - k[:, 0, 0]) + v[hi] * k[:, 0, 0] for c, v in baked["glow"].items()}
    flip = {part: [(0.0, keys[-1][1])] + [(seconds * (1 - t / baked["seconds"]), keys[i - 1][1] if i else True) for i, (t, _) in reversed(list(enumerate(keys)))] for part, keys in baked["hide"].items()}
    return dict(name=name, seconds=float(seconds), loop=False, times=np.linspace(0, seconds, n), q=q, p=p, R=R, T=T, marks=[(0.0, "RESET_START"), (float(seconds), "DORMANT")], glow=glow, hide=flip)


def hold(clip, pose, glow=None):
    """Sets a pose for the whole clip."""
    clip.pose(0, pose)
    for channel, v in (glow or {}).items():
        clip.light(0, channel, v)
    return clip


def aim(rig, pose, joint, point, goal, move="Pelvis"):
    """The pose with `move` (a child of the root) shifted, so that `point`, given at rest and carried by `joint`, lies at `goal`."""
    q, p = np.tile([1.0, 0, 0, 0], (len(rig.order), 1)), np.zeros((len(rig.order), 3))
    for n, v in pose.items():
        i = rig.index[n]
        q[i] = q_euler(v[:3])
        p[i] = v[3:6] if len(v) > 3 else (0, 0, 0)
    R, T = rig.solve(q, p)
    i = rig.index[joint]
    at = T[i] + R[i] @ (np.array(point, float) - rig.pivot[i])
    v = tuple(pose.get(move, (0, 0, 0)))
    v = v + (0, 0, 0) if len(v) == 3 else v
    return dict(pose, **{move: v[:3] + tuple(np.array(v[3:6]) + np.array(goal, float) - at)})


def tilt(angle, degrees):
    """Euler turn that lets something at `angle` (degrees around z) fall outwards."""
    a, b = math.radians(angle), math.radians(degrees)
    t = np.array([-math.sin(a), math.cos(a), 0.0])
    k = np.array([[0, 0, t[1]], [0, 0, -t[0]], [-t[1], t[0], 0]])
    return m_euler(np.eye(3) + math.sin(b) * k + (1 - math.cos(b)) * (k @ k))


def stand(rig, pose):
    """World turns and places of all joints in a pose: what the builder needs to lay things on a body that is curled up."""
    q, p = np.tile([1.0, 0, 0, 0], (len(rig.order), 1)), np.zeros((len(rig.order), 3))
    for n, v in pose.items():
        if n in rig.index:
            q[rig.index[n]] = q_euler(v[:3])
            p[rig.index[n]] = v[3:6] if len(v) > 3 else (0, 0, 0)
    return rig.solve(q, p)


def track(keys):
    """A smooth way through places of the world for `Clip.pin`. Keys are (t, place, 3x3 turn); it rests at both ends."""
    ts = np.array([k[0] for k in keys], float)
    qs = [mat_q(np.array(k[2], float)) for k in keys]
    for i in range(1, len(qs)):
        if np.dot(qs[i], qs[i - 1]) < 0:
            qs[i] = -qs[i]
    x = np.array([np.concatenate([np.array(k[1], float), q]) for k, q in zip(keys, qs)])
    d = np.zeros_like(x)
    for i in range(1, len(x) - 1):
        d[i] = (x[i + 1] - x[i - 1]) / (ts[i + 1] - ts[i - 1])

    def fn(t):
        t = min(max(t, ts[0]), ts[-1])
        i = min(len(ts) - 2, int(np.searchsorted(ts, t, "right")) - 1)
        h = ts[i + 1] - ts[i]
        u = (t - ts[i]) / h
        v = (2 * u ** 3 - 3 * u ** 2 + 1) * x[i] + (u ** 3 - 2 * u ** 2 + u) * h * d[i] + (-2 * u ** 3 + 3 * u ** 2) * x[i + 1] + (u ** 3 - u ** 2) * h * d[i + 1]
        return q_mat(v[3:] / np.linalg.norm(v[3:])), v[:3]

    return fn
