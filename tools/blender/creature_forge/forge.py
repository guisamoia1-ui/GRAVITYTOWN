"""CREATURE FORGE: the modelling half of the bosses and mini-bosses (geometry, paint, joints, levels of detail).

A creature is a Python module with a `build(c)` function that fills a `Creature`. The same function runs once for each
level of detail (`c.lod` 0, 1, 2): the builders below spend fewer faces by themselves, with the same random numbers, so
the silhouette stays. Everything is deterministic: the same script and seed give the same bytes.

Axes: Blender x right, -y front, z up, 1 unit = 1 stud. The creature's own left hand is +x. Root is at the contact with
the ground. The game gets (x, z, -y).

Needs only what ships with Blender (bpy, numpy). See README.md for the commands.
"""
import math
import random

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree

H = 5.0  # the height of the avatar in studs; measured again in the laboratory (see the manifest)


def rgb(text):
    text = text.lstrip("#")
    return np.array([int(text[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def arr(points):
    return np.asarray(points, dtype=float)


def unit(v):
    v = arr(v)
    n = np.linalg.norm(v)
    return v / n if n > 1e-12 else v


def lerp(a, b, t):
    return a + (b - a) * t


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a + 1e-12), 0, 1)
    return t * t * (3 - 2 * t)


def euler(rx=0, ry=0, rz=0):
    """Degrees, applied x, then y, then z."""
    rx, ry, rz = (math.radians(a) for a in (rx, ry, rz))
    cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
    X = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Y = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Z = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Z @ Y @ X


def basis(forward, up=(0, 0, 1)):
    """Columns (side, forward, up'): turns local x right, y along, z up into a frame that looks along `forward`."""
    f = unit(forward)
    u = arr(up)
    if abs(np.dot(f, unit(u))) > 0.985:
        u = np.array([0.0, 1.0, 0.0]) if abs(f[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
    s = unit(np.cross(f, u))
    return np.stack([s, f, np.cross(s, f)], axis=1)


# ---------------------------------------------------------------------------------------------------- noise


def _hash(ix, iy, iz, seed):
    h = (ix.astype(np.int64) * 374761393 + iy.astype(np.int64) * 668265263 + iz.astype(np.int64) * 2147483647 + seed * 1274126177) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    h = (h ^ (h >> 16)) & 0xFFFFFFFF
    return h / 4294967295.0


def noise(p, freq=1.0, seed=0, octaves=1):
    """Smooth value noise of points (n,3), from -1 to 1."""
    p = np.atleast_2d(arr(p))
    total, amp, norm = np.zeros(len(p)), 1.0, 0.0
    for o in range(octaves):
        q = p * freq * (2 ** o) + 17.31 * (o + 1)
        i = np.floor(q)
        f = q - i
        f = f * f * (3 - 2 * f)
        i = i.astype(np.int64)
        v = 0
        for dx in (0, 1):
            for dy in (0, 1):
                for dz in (0, 1):
                    w = (f[:, 0] if dx else 1 - f[:, 0]) * (f[:, 1] if dy else 1 - f[:, 1]) * (f[:, 2] if dz else 1 - f[:, 2])
                    v = v + w * _hash(i[:, 0] + dx, i[:, 1] + dy, i[:, 2] + dz, seed + o * 101)
        total += amp * (v * 2 - 1)
        norm += amp
        amp *= 0.5
    return total / norm


# ---------------------------------------------------------------------------------------------------- chunk


class Chunk:
    """A piece of surface: points, polygons, and how to shade and paint it."""

    def __init__(self, v, f, uv=None, angle=50.0):
        self.v = arr(v).reshape(-1, 3)
        self.f = [tuple(int(i) for i in face) for face in f]
        self.uv = uv  # one list of (u, v) in studs for each face, or None for the box projection
        self.angle = angle  # edges sharper than this stay sharp
        self.fc = None  # (faces, 3) colour
        self.tint = None  # (points, 3) multiplier
        self.w = None  # list of [(joint, weight)] for each point
        self.frame = np.eye(3)  # the axes of the box projection

    def copy(self):
        c = Chunk(self.v.copy(), list(self.f), None if self.uv is None else list(self.uv), self.angle)
        c.fc = None if self.fc is None else self.fc.copy()
        c.tint = None if self.tint is None else self.tint.copy()
        c.w = None if self.w is None else list(self.w)
        c.frame = self.frame.copy()
        return c

    def move(self, d):
        self.v = self.v + arr(d)
        return self

    def rot(self, rx=0, ry=0, rz=0, at=(0, 0, 0)):
        return self.turn(euler(rx, ry, rz), at)

    def turn(self, m, at=(0, 0, 0)):
        at = arr(at)
        self.v = (self.v - at) @ arr(m).T + at
        self.frame = arr(m) @ self.frame
        return self

    def scale(self, s, at=(0, 0, 0)):
        s = np.array([s, s, s]) if np.isscalar(s) else arr(s)
        at = arr(at)
        self.v = (self.v - at) * s + at
        if s[0] * s[1] * s[2] < 0:
            self.f = [tuple(reversed(f)) for f in self.f]
            if self.uv is not None:
                self.uv = [list(reversed(u)) for u in self.uv]
        return self

    def mirror(self):
        return self.copy().scale((-1, 1, 1))

    def paint(self, colour):
        self.fc = np.tile(rgb(colour) if isinstance(colour, str) else arr(colour), (len(self.f), 1))
        return self

    def warp(self, fn):
        self.v = arr(fn(self.v))
        return self

    def roughen(self, amount, freq, seed=0, octaves=2, along=None):
        n = self.point_normals() if along is None else np.tile(unit(along), (len(self.v), 1))
        self.v = self.v + n * (noise(self.v, freq, seed, octaves) * amount)[:, None]
        return self

    def point_normals(self):
        n = np.zeros_like(self.v)
        for face in self.f:
            p = self.v[list(face)]
            k = newell(p)
            for i in face:
                n[i] += k
        length = np.linalg.norm(n, axis=1, keepdims=True)
        return n / np.maximum(length, 1e-9)

    def volume(self):
        total = 0.0
        for face in self.f:
            p = self.v[list(face)]
            for i in range(1, len(p) - 1):
                total += np.dot(p[0], np.cross(p[i], p[i + 1]))
        return total / 6

    def outward(self):
        if self.volume() < 0:
            self.f = [tuple(reversed(f)) for f in self.f]
            if self.uv is not None:
                self.uv = [list(reversed(u)) for u in self.uv]
        return self

    def tris(self):
        return sum(len(f) - 2 for f in self.f)

    def bounds(self):
        return self.v.min(axis=0), self.v.max(axis=0)


def newell(p):
    q = np.roll(p, -1, axis=0)
    return np.array([
        np.sum((p[:, 1] - q[:, 1]) * (p[:, 2] + q[:, 2])),
        np.sum((p[:, 2] - q[:, 2]) * (p[:, 0] + q[:, 0])),
        np.sum((p[:, 0] - q[:, 0]) * (p[:, 1] + q[:, 1])),
    ]) / 2


def join(chunks):
    chunks = [c for c in chunks if c is not None and len(c.f)]
    if not chunks:
        return Chunk(np.zeros((0, 3)), [])
    out = Chunk(np.concatenate([c.v for c in chunks]), [], angle=chunks[0].angle)
    at, faces, uv, fc, tint, w = 0, [], [], [], [], []
    some_uv, some_fc = any(c.uv is not None for c in chunks), any(c.fc is not None for c in chunks)
    some_t, some_w = any(c.tint is not None for c in chunks), any(c.w is not None for c in chunks)
    for c in chunks:
        faces += [tuple(i + at for i in f) for f in c.f]
        if some_uv:
            uv += c.uv if c.uv is not None else box_uv(c)
        if some_fc:
            fc.append(c.fc if c.fc is not None else np.ones((len(c.f), 3)))
        if some_t:
            tint.append(c.tint if c.tint is not None else np.ones((len(c.v), 3)))
        if some_w:
            w += c.w if c.w is not None else [None] * len(c.v)
        at += len(c.v)
    out.f = faces
    out.uv = uv if some_uv else None
    out.fc = np.concatenate(fc) if some_fc else None
    out.tint = np.concatenate(tint) if some_t else None
    out.w = w if some_w else None
    out.frame = chunks[0].frame
    return out


def box_uv(c):
    """Studs, from the side each face looks at, in the axes of the piece."""
    local = c.v @ c.frame
    out = []
    for face in c.f:
        p = local[list(face)]
        n = np.abs(newell(p))
        k = int(np.argmax(n * np.array([1.0, 1.0, 1.05])))
        if k == 0:
            out.append([(q[1], q[2]) for q in p])
        elif k == 1:
            out.append([(q[0], q[2]) for q in p])
        else:
            out.append([(q[0], q[1]) for q in p])
    return out


# ------------------------------------------------------------------------------------------- bmesh helpers


def _to_bm(c):
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in c.v]
    bm.verts.ensure_lookup_table()
    for f in c.f:
        if len(set(f)) >= 3:
            try:
                bm.faces.new([vs[i] for i in f])
            except ValueError:
                pass
    bm.normal_update()
    return bm


def _from_bm(bm, angle=50.0):
    bm.verts.ensure_lookup_table()
    bm.verts.index_update()
    c = Chunk([tuple(v.co) for v in bm.verts] or np.zeros((0, 3)), [[v.index for v in f.verts] for f in bm.faces], angle=angle)
    bm.free()
    return c


def bevel(c, width, segments=1, min_angle=25.0, angle=65.0):
    if width <= 0:
        return c
    bm = _to_bm(c)
    edges = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(min_angle)]
    if edges:
        bmesh.ops.bevel(bm, geom=edges, offset=width, offset_type="OFFSET", segments=segments, profile=0.5, affect="EDGES", clamp_overlap=True)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=width * 0.02)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=width * 0.02)
    out = _from_bm(bm, angle)
    out.frame = c.frame.copy()
    return out


def decimate(c, target):
    """Brings a piece without uvs near `target` triangles, keeping the silhouette."""
    have = c.tris()
    if have <= target or target < 4:
        return c
    mesh = bpy.data.meshes.new("t")
    mesh.from_pydata([tuple(p) for p in c.v], [], c.f)
    mesh.update()
    ob = bpy.data.objects.new("t", mesh)
    bpy.context.scene.collection.objects.link(ob)
    m = ob.modifiers.new("d", "DECIMATE")
    m.ratio = target / have
    m.use_collapse_triangulate = True
    dg = bpy.context.evaluated_depsgraph_get()
    ev = ob.evaluated_get(dg)
    em = ev.to_mesh()
    out = Chunk([tuple(v.co) for v in em.vertices], [tuple(p.vertices) for p in em.polygons], angle=c.angle)
    ev.to_mesh_clear()
    bpy.data.objects.remove(ob)
    bpy.data.meshes.remove(mesh)
    out.frame = c.frame.copy()
    return out


def fuse(chunks, voxel, smooth=4, target=None, angle=40.0, factor=0.6):
    """One skin over closed pieces that touch: voxel remesh, smoothing, then decimation. For flesh, roots and ice."""
    c = join([Chunk(k.v, k.f) for k in chunks])
    mesh = bpy.data.meshes.new("t")
    mesh.from_pydata([tuple(p) for p in c.v], [], c.f)
    mesh.update()
    ob = bpy.data.objects.new("t", mesh)
    bpy.context.scene.collection.objects.link(ob)
    r = ob.modifiers.new("r", "REMESH")
    r.mode = "VOXEL"
    r.voxel_size = voxel
    r.adaptivity = 0
    if smooth:
        s = ob.modifiers.new("s", "SMOOTH")
        s.iterations = smooth
        s.factor = factor
    dg = bpy.context.evaluated_depsgraph_get()
    ev = ob.evaluated_get(dg)
    em = ev.to_mesh()
    out = Chunk([tuple(v.co) for v in em.vertices], [tuple(p.vertices) for p in em.polygons], angle=angle)
    ev.to_mesh_clear()
    bpy.data.objects.remove(ob)
    bpy.data.meshes.remove(mesh)
    if target:
        out = decimate(out, target)
    return out


def hull(points, width=0.0, angle=62.0, merge=6.0, segments=1):
    """The convex stone around points, with a chamfer."""
    bm = bmesh.new()
    for p in points:
        bm.verts.new(p)
    res = bmesh.ops.convex_hull(bm, input=bm.verts)
    loose = [g for g in res.get("geom_interior", []) if isinstance(g, bmesh.types.BMVert)] + [g for g in res.get("geom_unused", []) if isinstance(g, bmesh.types.BMVert)]
    if loose:
        bmesh.ops.delete(bm, geom=list(set(loose)), context="VERTS")
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(merge), verts=bm.verts, edges=bm.edges)
    bm.normal_update()
    c = _from_bm(bm, angle).outward()
    return bevel(c, width, segments, angle=angle) if width > 0 else c


# ------------------------------------------------------------------------------------------------ builders


class Kit:
    """The builders, aware of the level of detail. `k.n(24)` is 24 sides near, fewer far."""

    def __init__(self, lod, seed):
        self.lod = lod
        self.r = random.Random(seed)

    def n(self, count, least=3):
        return max(least, int(round(count * (1.0, 0.6, 0.34)[self.lod])))

    def u(self, a, b):
        return self.r.uniform(a, b)

    # ---- solids

    def box(self, size, width=0.12, at=(0, 0, 0), taper=1.0, shear=(0, 0)):
        """Centred in x and y, standing on z = 0. `taper` scales the top."""
        x, y, z = size[0] / 2, size[1] / 2, size[2]
        t = (taper, taper) if np.isscalar(taper) else taper
        v = [(-x, -y, 0), (x, -y, 0), (x, y, 0), (-x, y, 0)] + [(sx * x * t[0] + shear[0], sy * y * t[1] + shear[1], z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        f = [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
        c = Chunk(v, f)
        if self.lod < 2 and width > 0:
            c = bevel(c, width, 1)
        return c.move(at)

    def prism(self, outline, height, width=0.1, top=1.0, at=(0, 0, 0)):
        """An outline in x, z pushed along y (front at -y). Convex or not."""
        o = arr(outline)
        area = 0.5 * np.sum(o[:, 0] * np.roll(o[:, 1], -1) - np.roll(o[:, 0], -1) * o[:, 1])
        if area < 0:
            o = o[::-1]
        m = o.mean(axis=0)
        n = len(o)
        front = [((x - m[0]) * top + m[0], -height / 2, (z - m[1]) * top + m[1]) for x, z in o]
        back = [(x, height / 2, z) for x, z in o]
        f = [tuple(range(n)), tuple(reversed(range(n, 2 * n)))] + [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]
        c = Chunk(front + back, f).outward()
        if self.lod < 2 and width > 0:
            c = bevel(c, width, 1)
        return c.move(at)

    def rock(self, size, width=None, points=14, at=(0, 0, 0), flat=0.0):
        """A chiselled stone that fits `size`."""
        s = arr(size) / 2
        pts = []
        for _ in range(points if self.lod < 2 else 9):
            d = unit([self.r.gauss(0, 1), self.r.gauss(0, 1), self.r.gauss(0, 1)])
            d = d / max(abs(d)) * lerp(0.62, 1.0, 0.8 if flat else 0.35) if self.r.random() < 0.55 else d
            pts.append(d * s * self.u(0.86, 1.0))
        w = (min(size) * 0.06 if width is None else width) if self.lod == 0 else 0
        return hull(pts, w, merge=9).move(at)

    def stone(self, points, width=0.1):
        return hull(points, width if self.lod == 0 else 0)

    def lathe(self, profile, sides=24, arc=(0, 360), angle=40.0, squash=(1, 1)):
        """Turns (radius, z) around z."""
        n = self.n(sides, 5)
        closed = arc[1] - arc[0] >= 359.9
        steps = n if closed else n + 1
        v, f, uv = [], [], []
        length = [0.0]
        for (r0, z0), (r1, z1) in zip(profile, profile[1:]):
            length.append(length[-1] + math.hypot(r1 - r0, z1 - z0))
        big = max(r for r, _ in profile)
        for i in range(steps):
            a = math.radians(lerp(arc[0], arc[1], i / n))
            for r, z in profile:
                v.append((math.cos(a) * r * squash[0], math.sin(a) * r * squash[1], z))
        m = len(profile)
        for i in range(n):
            j = (i + 1) % steps
            for k in range(m - 1):
                f.append((i * m + k, j * m + k, j * m + k + 1, i * m + k + 1))
                a0, a1 = (math.radians(lerp(arc[0], arc[1], q / n)) * big for q in (i, i + 1))
                uv.append([(a0, length[k]), (a1, length[k]), (a1, length[k + 1]), (a0, length[k + 1])])
        return Chunk(v, f, uv, angle)

    def ball(self, radius, sides=16, at=(0, 0, 0)):
        rings = max(3, self.n(sides, 6) // 2)
        r = (radius,) * 3 if np.isscalar(radius) else radius
        n = self.n(sides, 6)
        v = [(0, 0, -r[2])]
        for i in range(1, rings):
            a = math.pi * i / rings - math.pi / 2
            for j in range(n):
                b = 2 * math.pi * j / n
                v.append((math.cos(a) * math.cos(b) * r[0], math.cos(a) * math.sin(b) * r[1], math.sin(a) * r[2]))
        v.append((0, 0, r[2]))
        f = [(0, 1 + (j + 1) % n, 1 + j) for j in range(n)]
        for i in range(rings - 2):
            for j in range(n):
                a, b = 1 + i * n + j, 1 + i * n + (j + 1) % n
                f.append((a, b, b + n, a + n))
        last = len(v) - 1
        f += [(last, last - n + j, last - n + (j + 1) % n) for j in range(n)]
        return Chunk(v, f, angle=80).move(at)

    def ring(self, radius, section, arc=(0, 360), sides=36, width=0.0, axis="y", angle=40.0):
        """A hoop or a broken hoop. `section` is an outline (outward, across). Lies around `axis`."""
        closed = arc[1] - arc[0] >= 359.9
        n = max(2, int(round(self.n(sides, 8) * (arc[1] - arc[0]) / 360)))
        if self.lod == 2 and len(section) > 4:
            o, a = [p[0] for p in section], [p[1] for p in section]
            section = [(min(o), min(a)), (max(o), min(a)), (max(o), max(a)), (min(o), max(a))]
        m = len(section)
        v, f, uv = [], [], []
        steps = n if closed else n + 1
        per = [0.0]
        for i in range(m):
            p, q = section[i], section[(i + 1) % m]
            per.append(per[-1] + math.hypot(p[0] - q[0], p[1] - q[1]))
        for i in range(steps):
            t = math.radians(lerp(arc[0], arc[1], i / n))
            for o, across in section:
                v.append((math.cos(t) * (radius + o), across, math.sin(t) * (radius + o)))
        for i in range(n):
            j = (i + 1) % steps
            s0, s1 = (math.radians((arc[1] - arc[0]) * q / n) * radius for q in (i, i + 1))
            for k in range(m):
                q = (k + 1) % m
                f.append((i * m + k, i * m + q, j * m + q, j * m + k))
                uv.append([(per[k], s0), (per[k + 1], s0), (per[k + 1], s1), (per[k], s1)])
        if not closed:
            f.append(tuple(reversed(range(m))))
            f.append(tuple(range(n * m, n * m + m)))
            uv += [[(p[0], p[1]) for p in reversed(section)], [(p[0], p[1]) for p in section]]
        c = Chunk(v, f, uv, angle).outward()
        if axis == "z":
            c.turn(euler(90))
        elif axis == "x":
            c.turn(euler(0, 0, 90))
        return c

    # ---- sweeps

    def sweep(self, path, profile, scale=None, up=(0, 0, 1), cap=True, angle=45.0, twist=0.0, closed=True, steer=None):
        """Carries an outline (side, up) along a path. `profile` is a list or a function of t in 0..1."""
        p = arr(path)
        m = len(p)
        t = np.zeros_like(p)
        t[1:-1] = p[2:] - p[:-2]
        t[0], t[-1] = p[1] - p[0], p[-1] - p[-2]
        t = t / np.linalg.norm(t, axis=1, keepdims=True)
        frames = []
        u = arr(up)
        for i in range(m):
            if steer is not None:
                u = arr(steer(i / (m - 1)))
            elif i:
                q = Vector(t[i - 1]).rotation_difference(Vector(t[i]))
                u = arr(q @ Vector(u))
            b = basis(t[i], u)
            u = b[:, 2]
            frames.append(b)
        v, rings, along = [], [], [0.0]
        for i in range(1, m):
            along.append(along[-1] + np.linalg.norm(p[i] - p[i - 1]))
        k = None
        for i in range(m):
            o = arr(profile(i / (m - 1)) if callable(profile) else profile)
            k = len(o)
            s = 1.0 if scale is None else (scale(i / (m - 1)) if callable(scale) else scale[i])
            o = o * (s if np.isscalar(s) else arr(s))
            if twist:
                a = math.radians(twist * i / (m - 1))
                o = o @ np.array([[math.cos(a), math.sin(a)], [-math.sin(a), math.cos(a)]])
            b = frames[i]
            v.append(p[i] + o[:, :1] * b[:, 0] + o[:, 1:] * b[:, 2])
            per = np.concatenate([[0], np.cumsum(np.linalg.norm(np.roll(o, -1, axis=0) - o, axis=1))])
            rings.append(per)
        v = np.concatenate(v)
        widest = max(r[-1] for r in rings)
        f, uv = [], []
        last = k if closed else k - 1
        for i in range(m - 1):
            for j in range(last):
                q = (j + 1) % k
                f.append((i * k + j, (i + 1) * k + j, (i + 1) * k + q, i * k + q))
                a0, a1 = rings[i][j] / max(rings[i][-1], 1e-6) * widest, rings[i][j + 1] / max(rings[i][-1], 1e-6) * widest
                uv.append([(a0, along[i]), (a0, along[i + 1]), (a1, along[i + 1]), (a1, along[i])])
        if cap and closed:
            f.append(tuple(range(k)))
            f.append(tuple(reversed(range((m - 1) * k, m * k))))
            o0 = arr(profile(0) if callable(profile) else profile)
            o1 = arr(profile(1) if callable(profile) else profile)
            uv += [[tuple(q) for q in o0], [tuple(q) for q in o1[::-1]]]
        return Chunk(v, f, uv, angle)

    def tube(self, path, radii, sides=10, squash=1.0, angle=60.0, knobs=0.0, seed=0, up=(0, 0, 1), smooth=True, cap=True):
        """A limb, a root, a horn: round, with its own radius at each point of the path."""
        path = arr(path)
        radii = np.full(len(path), float(radii)) if np.isscalar(radii) else arr(radii)
        if smooth and len(path) > 2:
            path, radii = spline(path, radii, self.n(5, 2) if self.lod < 2 else 1)
        n = self.n(sides, 4 if self.lod == 2 else 5)
        sq = (1.0, squash) if np.isscalar(squash) else squash
        o = [(math.cos(2 * math.pi * j / n) * sq[0], math.sin(2 * math.pi * j / n) * sq[1]) for j in range(n)]
        c = self.sweep(path, o, radii, up=up, angle=angle, cap=cap)
        if knobs:
            base = np.repeat(path, n, axis=0)
            d = c.v - base
            c.v = base + d * (1 + knobs * noise(c.v, 1.1 / max(radii.max(), 1e-3), seed, 2))[:, None]
        return c

    def plate(self, length, half, ridge, thick, bend=0.0, rows=7, tip=0.06, flare=None, cross=0.0, edge=0.12, keel=1.0, root=1.0):
        """A chiselled leaf of armour along +y from the origin, face up (+z), with a ridge. `half` and `ridge` are numbers
        or functions of t. `bend` curls it down along the length (degrees), `cross` around it (share of the width)."""
        hf = half if callable(half) else (lambda t: half * (root + (1 - root) * min(1, t * 4)) * max(tip, (1 - t ** 2.6)) ** 0.8 * (1.0 if flare is None else 1 + flare * math.sin(math.pi * t)))
        rf = ridge if callable(ridge) else (lambda t: ridge * (0.55 + 0.45 * math.sin(math.pi * min(1, 0.15 + t * 0.85))) * (1 - 0.6 * t))
        m = max(3, self.n(rows, 3))
        path, a, pos = [(0, 0, 0)], 0.0, np.zeros(3)
        for i in range(1, m):
            a = math.radians(bend) * (i - 0.5) / (m - 1)
            pos = pos + np.array([0, math.cos(a), -math.sin(a)]) * length / (m - 1)
            path.append(tuple(pos))

        def profile(t):
            w, r = hf(t), rf(t)
            d = -cross * w
            e = min(edge, w * 0.3)
            h = min(thick, max(w * 0.9, thick * 0.25))
            if self.lod == 2:
                return [(-w, d), (0, d - h if False else -h * 0.2), (w, d), (0, r)]
            if self.lod == 1:
                return [(-w, d), (0, r - h * keel), (w, d), (w * 0.52, r * 0.62 + d * 0.27), (0, r), (-w * 0.52, r * 0.62 + d * 0.27)]
            return [(-w, d), (-w * 0.9, d - h * 0.8), (0, r - h * 1.3 * keel), (w * 0.9, d - h * 0.8), (w, d), (w - e, d + e * 0.9),
                    (w * 0.5, r * 0.64 + d * 0.25), (w * 0.1, r), (-w * 0.1, r), (-w * 0.5, r * 0.64 + d * 0.25), (-w + e, d + e * 0.9)]

        return self.sweep(path, profile, up=(0, 0, 1), angle=24.0)

    def blade(self, path, widths, thick, sides=6, up=(0, 0, 1), angle=30.0):
        """A horn, claw or fin: a flat diamond section that follows a path."""
        path = arr(path)
        widths = arr(widths)
        if len(path) > 2:
            path, widths = spline(path, widths, self.n(4, 2) if self.lod < 2 else 1)
        th = thick if callable(thick) else (lambda t: thick)
        m = len(path)

        def profile(t):
            w = max(widths[min(m - 1, int(round(t * (m - 1))))], 0.01)
            h = th(t) * w
            if self.lod == 2 or sides == 4:
                return [(-w, 0), (0, -h), (w, 0), (0, h)]
            return [(-w, 0), (-w * 0.35, -h), (w * 0.35, -h), (w, 0), (w * 0.35, h), (-w * 0.35, h)]

        return self.sweep(path, profile, up=up, angle=angle)

    def fan(self, left, right, thick, bow=0.0, rows=6, across=6, ripple=None, normal=None):
        """A sheet between two edges (a wing, a fin, a membrane). `bow` lifts its middle. Two sided, with thin edges."""
        a, b = arr(left), arr(right)
        m, n = self.n(rows, 2), self.n(across, 2)
        pa, pb = resample(a, m + 1), resample(b, m + 1)
        mid = (pa.mean(axis=0) - pb.mean(axis=0))
        al = (pa[-1] + pb[-1] - pa[0] - pb[0])
        nrm = unit(np.cross(al, mid)) if normal is None else unit(normal)
        g = np.zeros((m + 1, n + 1, 3))
        for i in range(m + 1):
            for j in range(n + 1):
                s = j / n
                p = lerp(pa[i], pb[i], s)
                lift = bow * 4 * s * (1 - s) * math.sin(math.pi * lerp(0.15, 0.85, i / m))
                if ripple:
                    lift += ripple(i / m, s)
                g[i, j] = p + nrm * lift
        return self.sheet(g, thick)

    def sheet(self, grid, thick, angle=60.0):
        """A grid of points (rows, columns, 3) with a thickness that closes at the border."""
        g = arr(grid)
        m, n = g.shape[0] - 1, g.shape[1] - 1
        du = np.gradient(g, axis=0)
        dv = np.gradient(g, axis=1)
        nr = np.cross(du, dv)
        nr /= np.maximum(np.linalg.norm(nr, axis=2, keepdims=True), 1e-9)
        th = np.full((m + 1, n + 1), float(thick) / 2) if np.isscalar(thick) else arr(thick) / 2
        th = th.copy()
        th[0, :] *= 0.25
        th[-1, :] *= 0.25
        th[:, 0] *= 0.25
        th[:, -1] *= 0.25
        top, bot = g + nr * th[..., None], g - nr * th[..., None]
        v = np.concatenate([top.reshape(-1, 3), bot.reshape(-1, 3)])
        k = (m + 1) * (n + 1)
        at = lambda i, j: i * (n + 1) + j
        lu = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(g, axis=0), axis=2).mean(axis=1))])
        lv = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(g, axis=1), axis=2).mean(axis=0))])
        f, uv = [], []
        for i in range(m):
            for j in range(n):
                q = (at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1))
                t = [(lv[j], lu[i]), (lv[j], lu[i + 1]), (lv[j + 1], lu[i + 1]), (lv[j + 1], lu[i])]
                f.append(q)
                uv.append(t)
                f.append(tuple(k + x for x in reversed(q)))
                uv.append(list(reversed(t)))
        edge = [at(i, 0) for i in range(m + 1)] + [at(m, j) for j in range(1, n + 1)] + [at(i, n) for i in range(m - 1, -1, -1)] + [at(0, j) for j in range(n - 1, 0, -1)]
        for a, b in zip(edge, edge[1:] + edge[:1]):
            f.append((a, a + k, b + k, b))
            uv.append([(0, 0), (0, 0.1), (0.1, 0.1), (0.1, 0)])
        return Chunk(v, f, uv, angle).outward()

    # ---- masonry

    def clad(self, fn, panels, thick=0.6, gap=0.12, width=0.14, jitter=0.25, chip=0.2, tilt=0.15, split=0):
        """Covers a surface with chamfered stones. `fn(u, v)` gives a point and its outward normal; `panels` are convex
        outlines in (u, v). Far away the stones become one plain skin."""
        out = []
        for poly in panels:
            r = self.r
            lift, lean, cut = r.uniform(-jitter, jitter), (r.uniform(-tilt, tilt), r.uniform(-tilt, tilt)), r.random() < chip
            corner, tone = r.randrange(len(poly)), r.uniform(0, 1)
            if cut and len(poly) >= 4:
                a, b, c = arr(poly[corner - 1]), arr(poly[corner]), arr(poly[(corner + 1) % len(poly)])
                s1, s2 = r.uniform(0.15, 0.45), r.uniform(0.15, 0.45)
                if self.lod < 2:
                    poly = list(poly[:corner]) + [tuple(lerp(b, a, s1)), tuple(lerp(b, c, s2))] + list(poly[corner + 1:])
            pn = [fn(u, v) for u, v in poly]
            p = arr([q[0] for q in pn])
            nn = arr([q[1] for q in pn])
            k = unit(newell(p))
            if np.dot(k, nn.mean(axis=0)) < 0:
                p, nn = p[::-1], nn[::-1]
                k = -k
            if self.lod == 2:
                g = 0.0
            else:
                g = gap / 2
            n = len(p)
            size = np.linalg.norm(p - p.mean(axis=0), axis=1).min()
            w = min(width, size * 0.3)
            p0 = inset(p, k, g)
            h = thick * (1 + lift)
            side = unit(p[1] - p[0])
            other = np.cross(k, side)
            rel = p0 - p0.mean(axis=0)
            slope = (rel @ side) * lean[0] + (rel @ other) * lean[1]
            top = p0 + k * h + k * np.clip(slope, -thick * 0.45, thick * 0.45)[:, None]
            if self.lod == 2:
                v = np.concatenate([p0 - nn * thick * 0.5, p0 + k * thick])
                f = [tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
            elif self.lod == 1:
                v = np.concatenate([p0 - nn * thick * 0.35, top])
                f = [tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
            else:
                t2 = inset(top, k, w)
                v = np.concatenate([p0 - nn * thick * 0.35, top - k * w, t2])
                f = [tuple(range(2 * n, 3 * n))]
                for i in range(n):
                    j = (i + 1) % n
                    f += [(i, j, j + n, i + n), (i + n, j + n, j + 2 * n, i + 2 * n)]
            c = Chunk(v, f, angle=62)
            c.tint = np.ones((len(v), 3)) * (0.84 + 0.2 * tone) * lerp(np.array([1.03, 1.0, 0.93]), np.array([0.97, 1.0, 1.05]), (tone * 7.3) % 1)
            out.append(c)
        if not out:
            return Chunk(np.zeros((0, 3)), [])
        return join(out)

    def bond(self, u0, u1, v0, v1, rows, cols, jitter=0.18, wrap=False, skip=None, rise=0.0):
        """Running bond of irregular stones in a (u, v) rectangle. `skip(u, v)` leaves a hole."""
        out = []
        r = self.r
        if self.lod == 2:
            rows, cols = max(1, rows // 2), max(7 if wrap else 2, cols // 2)  # fewer than seven around a limb cut into it
        edges = [v0]
        for i in range(1, rows):
            edges.append(lerp(v0, v1, (i + r.uniform(-jitter, jitter) * 0.8) / rows))
        edges.append(v1)
        for i in range(rows):
            cuts = [(j + (0.5 if i % 2 else 0) + r.uniform(-jitter, jitter)) / cols for j in range(cols)]
            if wrap:
                cuts = cuts + [cuts[0] + 1]
            else:
                cuts = [0.0] + [c for c in cuts if 0.12 / cols * 3 < c < 1 - 0.36 / cols] + [1.0]
            lean = [r.uniform(-jitter, jitter) * 0.5 / cols for _ in cuts]
            if wrap:
                lean[-1] = lean[0]
            else:
                lean[0] = lean[-1] = 0
            for j in range(len(cuts) - 1):
                a, b = cuts[j], cuts[j + 1]
                q = [(a - lean[j], edges[i]), (b - lean[j + 1], edges[i]), (b + lean[j + 1], edges[i + 1]), (a + lean[j], edges[i + 1])]
                q = [(lerp(u0, u1, x), y + rise * math.sin(x * 12.0 + i)) for x, y in q]
                mid = np.mean(q, axis=0)
                if skip and skip(mid[0], mid[1]):
                    continue
                out.append(q)
        return out

    def shards(self, outline, count, seed_gap=0.0):
        """Breaks a convex outline into irregular convex stones (Voronoi cells)."""
        o = arr(outline)
        lo, hi = o.min(axis=0), o.max(axis=0)
        if self.lod == 2:
            count = max(1, count // 3)
        pts, tries = [], 0
        area = (hi[0] - lo[0]) * (hi[1] - lo[1])
        far = 0.72 * math.sqrt(area / max(count, 1))
        while len(pts) < count and tries < 4000:
            tries += 1
            p = np.array([self.r.uniform(lo[0], hi[0]), self.r.uniform(lo[1], hi[1])])
            if not inside(p, o):
                continue
            if all(np.linalg.norm(p - q) > far for q in pts):
                pts.append(p)
            if tries % 200 == 0:
                far *= 0.9
        cells = []
        for i, p in enumerate(pts):
            cell = [tuple(q) for q in o]
            for j, q in enumerate(pts):
                if i != j and cell:
                    m, d = (p + q) / 2, q - p
                    cell = clip(cell, m, d)
            if len(cell) >= 3:
                cell = tidy(cell, 0.06 * math.sqrt(area / max(count, 1)))
                if len(cell) >= 3:
                    cells.append(cell)
        return cells


def spline(path, radii, per):
    """Catmull-Rom through the points, `per` pieces between each two."""
    if per <= 1:
        return path, radii
    p = np.concatenate([[2 * path[0] - path[1]], path, [2 * path[-1] - path[-2]]])
    rr = np.concatenate([[radii[0]], radii, [radii[-1]]])
    out, rad = [], []
    for i in range(1, len(p) - 2):
        for s in range(per):
            t = s / per
            out.append(0.5 * ((2 * p[i]) + (-p[i - 1] + p[i + 1]) * t + (2 * p[i - 1] - 5 * p[i] + 4 * p[i + 1] - p[i + 2]) * t * t + (-p[i - 1] + 3 * p[i] - 3 * p[i + 1] + p[i + 2]) * t ** 3))
            k = t * t * (3 - 2 * t)
            rad.append(lerp(rr[i], rr[i + 1], k))
    out.append(path[-1])
    rad.append(radii[-1])
    return arr(out), arr(rad)


def curve(points, per=6):
    p = arr(points)
    return spline(p, np.ones(len(p)), per)[0]


def resample(p, count):
    d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    t = np.linspace(0, d[-1], count)
    return np.stack([np.interp(t, d, p[:, k]) for k in range(3)], axis=1)


def inset(p, normal, d):
    """Moves every side of a flat convex outline inwards by d."""
    if d == 0:
        return p.copy()
    n = len(p)
    out = np.zeros_like(p)
    dirs = [unit(p[(i + 1) % n] - p[i]) for i in range(n)]
    inn = [np.cross(normal, e) for e in dirs]
    for i in range(n):
        a, b = inn[i - 1], inn[i]
        m = a + b
        k = d / max(0.35, 1 + np.dot(a, b)) * 1.0
        out[i] = p[i] + m * k
    # a side that turned around means the stone is too small for this inset
    c = p.mean(axis=0)
    for i in range(n):
        if np.dot(out[i] - c, p[i] - c) < 0:
            out[i] = c + (p[i] - c) * 0.1
    return out


def inside(p, o):
    n = len(o)
    s = 0
    for i in range(n):
        a, b = o[i], o[(i + 1) % n]
        k = (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        if abs(k) < 1e-12:
            continue
        if s == 0:
            s = 1 if k > 0 else -1
        elif (k > 0) != (s > 0):
            return False
    return True


def clip(cell, m, d):
    out = []
    for i in range(len(cell)):
        a, b = arr(cell[i]), arr(cell[(i + 1) % len(cell)])
        da, db = np.dot(a - m, d), np.dot(b - m, d)
        if da <= 0:
            out.append(tuple(a))
        if (da < 0 < db) or (db < 0 < da):
            out.append(tuple(lerp(a, b, da / (da - db))))
    return out


def tidy(cell, least):
    out = []
    for q in cell:
        if not out or math.dist(q, out[-1]) > least:
            out.append(q)
    if len(out) > 1 and math.dist(out[0], out[-1]) <= least:
        out.pop()
    return out


# ------------------------------------------------------------------------------------- surfaces for masonry


def drum(radius, centre=(0, 0), squash=(1, 1), power=2.0, turn=0.0, lean=None):
    """fn(u, v) of an upright drum: u in turns (0 is +x, 0.25 is +y), v is z. `radius` may be a function of z.
    `power` above 2 squares the section."""
    rf = radius if callable(radius) else (lambda z: radius)

    def point(u, v):
        a = 2 * math.pi * u + math.radians(turn)
        c, s = math.cos(a), math.sin(a)
        k = (abs(c) ** power + abs(s) ** power) ** (-1 / power)
        o = lean(v) if lean else (0, 0)
        r = rf(v)
        return np.array([centre[0] + o[0] + c * k * r * squash[0], centre[1] + o[1] + s * k * r * squash[1], v])

    def fn(u, v):
        e = 1e-3
        p = point(u, v)
        du = point(u + e, v) - point(u - e, v)
        dv = point(u, v + e * 50) - point(u, v - e * 50)
        return p, unit(np.cross(du, dv))

    return fn


def dome(radius, centre=(0, 0, 0), m=None):
    """fn(u, v) of a shell: u in turns, v from 0 (rim) to 1 (top). `radius` is (x, y, z). `m` turns it."""
    r = arr(radius if not np.isscalar(radius) else (radius,) * 3)
    c = arr(centre)
    m = np.eye(3) if m is None else arr(m)

    def fn(u, v):
        a, b = 2 * math.pi * u, math.pi / 2 * v
        d = np.array([math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)])
        return c + m @ (d * r), unit(m @ (d / r))

    return fn


def limb(path, radius, squash=1.0, up=(0, 0, 1), power=2.0):
    """fn(u, v) around a path: u in turns from the side, v from 0 to 1 along it. `radius` is a function of v."""
    p = arr(path)
    rf = radius if callable(radius) else (lambda t: radius)

    def at(v):
        d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
        t = min(max(v, 0), 1) * d[-1]
        q = np.array([np.interp(t, d, p[:, k]) for k in range(3)])
        e = 0.02 * d[-1]
        a = np.array([np.interp(max(t - e, 0), d, p[:, k]) for k in range(3)])
        b = np.array([np.interp(min(t + e, d[-1]), d, p[:, k]) for k in range(3)])
        return q, basis(b - a, up)

    def point(u, v):
        q, b = at(v)
        a = 2 * math.pi * u
        c, s = math.cos(a), math.sin(a)
        k = (abs(c) ** power + abs(s) ** power) ** (-1 / power)
        r = rf(v)
        return q + b[:, 0] * c * k * r + b[:, 2] * s * k * r * squash

    def fn(u, v):
        e = 1e-3
        q, b = at(v)
        x = point(u, v)
        du = point(u + e, v) - point(u - e, v)
        dv = point(u, min(1, v + 0.01)) - point(u, max(0, v - 0.01))
        n = unit(np.cross(dv, du))
        if np.dot(n, x - q) < 0:
            n = -n
        return x, n

    return fn


# ------------------------------------------------------------------------------------------------ creature


class Look:
    """How a family of surface is painted and which tileable relief it wears (see textures.py)."""

    def __init__(self, name, base, cavity, wear, texture, tile=8.0, ao=0.85, edge=0.5, vary=0.05, metal=0.0, rough=0.7, glow=0.0, alpha=1.0, paint=None, bump=1.0):
        self.name, self.texture, self.tile = name, texture, tile
        self.base, self.cavity, self.wear = (rgb(c) if isinstance(c, str) else arr(c) for c in (base, cavity, wear))
        self.ao, self.edge, self.vary = ao, edge, vary
        self.metal, self.rough, self.glow, self.alpha = metal, rough, glow, alpha
        self.paint, self.bump = paint, bump


class Creature:
    def __init__(self, ident, lod, seed, looks, reach=6.0):
        self.ident = ident
        self.id, self.lod, self.seed, self.reach = ident, lod, seed, reach
        self.k = Kit(lod, seed)
        self.looks = {l.name: l for l in looks}
        self.joints = {}  # name -> (parent, pivot)
        self.order = []
        self.pieces = []  # dicts
        self.sockets, self.proxies = {}, []
        self.notes = {}

    def joint(self, name, parent, pivot):
        assert name not in self.joints, name
        assert parent is None or parent in self.joints, (name, parent)
        self.joints[name] = (parent, arr(pivot))
        self.order.append(name)
        return arr(pivot)

    def at(self, name):
        return self.joints[name][1]

    def add(self, joint, look, *chunks, col=None, part=None, until=2, dormant=False):
        """Hangs pieces on a joint. `until` is the last level of detail that shows them."""
        if self.lod > until:
            return
        assert joint in self.joints, joint
        assert look in self.looks, look
        for c in chunks:
            if c is None or not len(c.f):
                continue
            c = c.copy()
            if col is not None:
                c.paint(col)
            self.pieces.append(dict(joint=joint, look=look, chunk=c, part=part or "", dormant=dormant))

    def both(self, fn):
        """Runs fn(side, suffix) for the left (+1) and the right (-1)."""
        fn(1, "_L")
        fn(-1, "_R")

    def socket(self, name, joint, position, forward=(0, -1, 0)):
        self.sockets[name] = (joint, arr(position), unit(forward))

    def proxy(self, name, joint, centre, size, m=None):
        """A simple box for the tests of touch. Size in the axes of `m`."""
        self.proxies.append((name, joint, arr(centre), arr(size), np.eye(3) if m is None else arr(m)))


# ------------------------------------------------------------------------------------------- bake to arrays


def triangulate(chunk):
    """Triangles as corners: point index, face index."""
    from mathutils.geometry import tessellate_polygon
    tri, owner, slot = [], [], []
    for fi, f in enumerate(chunk.f):
        n = len(f)
        if n == 3:
            tri.append(f)
            slot.append((0, 1, 2))
            owner.append(fi)
        elif n == 4:
            p = chunk.v[list(f)]
            if np.linalg.norm(p[0] - p[2]) <= np.linalg.norm(p[1] - p[3]):
                s = ((0, 1, 2), (0, 2, 3))
            else:
                s = ((0, 1, 3), (1, 2, 3))
            for q in s:
                tri.append(tuple(f[i] for i in q))
                slot.append(q)
                owner.append(fi)
        else:
            p = chunk.v[list(f)]
            nn = newell(p)
            for q in tessellate_polygon([[Vector(x) for x in p]]):
                q = tuple(q)
                if np.dot(np.cross(p[q[1]] - p[q[0]], p[q[2]] - p[q[0]]), nn) < 0:
                    q = (q[0], q[2], q[1])
                tri.append(tuple(f[i] for i in q))
                slot.append(q)
                owner.append(fi)
    return np.array(tri, dtype=np.int64).reshape(-1, 3), np.array(slot, dtype=np.int64).reshape(-1, 3), np.array(owner, dtype=np.int64)


def corner_normals(v, tri, owner, face_n, face_a, angle):
    """A normal for each corner: the faces around the point that are within `angle`, weighted by their size, so large
    faces stay flat and chamfers roll between them."""
    c_v = tri.reshape(-1)
    c_f = np.repeat(owner, 3)
    key = c_v * (len(face_n) + 1) + c_f
    uniq, back = np.unique(key, return_inverse=True)
    u_v, u_f = uniq // (len(face_n) + 1), uniq % (len(face_n) + 1)
    # u is sorted by point: pairs of faces that share a point
    start = np.searchsorted(u_v, u_v, side="left")
    stop = np.searchsorted(u_v, u_v, side="right")
    count = stop - start
    left = np.repeat(np.arange(len(u_v)), count)
    offset = np.arange(count.sum()) - np.repeat(np.cumsum(count) - count, count)
    right = np.repeat(start, count) + offset
    dot = np.einsum("ij,ij->i", face_n[u_f[left]], face_n[u_f[right]])
    good = dot >= math.cos(math.radians(angle)) - 1e-6
    good |= left == right
    w = face_a[u_f[right]] * good
    n = np.zeros((len(u_v), 3))
    for k in range(3):
        n[:, k] = np.bincount(left, weights=w * face_n[u_f[right], k], minlength=len(u_v))
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    return n[back].reshape(-1, 3, 3)


def sphere_rays(count):
    i = np.arange(count) + 0.5
    phi = np.pi * (1 + 5 ** 0.5) * i
    z = np.sqrt(1 - i / count)  # cosine weighted around +z
    r = np.sqrt(i / count)
    return np.stack([np.cos(phi) * r, np.sin(phi) * r, z], axis=1)


BUDGET = {  # triangles by level of detail: (living body, what it hides in)
    "boss": ((70000, 30000, 10000), (35000, 15000, 5000)),
    "mini": ((15000, 6000, 2000), (12000, 4500, 1600)),
}


def trim(c, report=True):
    """Holds a creature inside the budget of its level: closed stones and roots lose triangles, each in proportion.
    Leaves, sheets with weights and very small pieces stay as they are."""
    live, hide = BUDGET["boss" if "_B0" in c.ident else "mini"]
    for dormant, limit in ((False, live[c.lod]), (True, hide[c.lod])):
        group = [p for p in c.pieces if bool(p["dormant"]) == dormant]
        have = sum(p["chunk"].tris() for p in group)
        if have <= limit:
            continue
        soft = [p for p in group if p["chunk"].tint is None and p["chunk"].w is None and p["chunk"].tris() > 14 and c.looks[p["look"]].glow == 0]
        size = {id(p): p["chunk"].tris() for p in soft}
        fixed = have - sum(size.values())
        ratio = (limit * 0.985 - fixed) / max(1, sum(size.values()))
        floor = 0.3
        small = {k for k, n in size.items() if n * ratio < 10}
        for _ in range(4):  # what the small ones may not give, the others give
            rest = sum(n for k, n in size.items() if k not in small)
            r = (limit * 0.985 - fixed - 10 * len(small)) / max(1, rest)
            more = {k for k, n in size.items() if k not in small and n * r < 10}
            if not more:
                break
            small |= more
        r = max(floor, r)
        for p in soft:
            old = p["chunk"]
            n = size[id(p)]
            new = decimate(old, max(10, int(n * r)))
            if new is not old:
                if old.fc is not None and len(old.fc):
                    new.fc = np.tile(np.mean(np.asarray(old.fc), axis=0), (len(new.f), 1))
                new.angle = max(old.angle, 50.0)
                p["chunk"] = new
        now = sum(p["chunk"].tris() for p in group)
        if report:
            print(f"  trim LOD{c.lod} {'dormant' if dormant else 'live'}: {have} -> {now} (limit {limit}, ratio {r:.2f})", flush=True)


def bake(c, rays=20, report=True):
    """Everything that leaves the modelling: for each (joint, look, part) the corners with normal, uv and colour."""
    allv, alltri, at = [], [], 0
    for p in c.pieces:
        ch = p["chunk"]
        tri, slot, owner = triangulate(ch)
        n = np.array([newell(ch.v[list(f)]) for f in ch.f]).reshape(-1, 3)
        area = np.linalg.norm(n, axis=1)
        keep = area[owner] > 1e-9
        tri, slot, owner = tri[keep], slot[keep], owner[keep]
        fn = n / np.maximum(area[:, None], 1e-12)
        p.update(tri=tri, slot=slot, owner=owner, fn=fn, area=area, base=at)
        if not p["dormant"] and c.looks[p["look"]].glow == 0:
            allv.append(ch.v)
            alltri.append(tri + at)
            at += len(ch.v)
        p["normals"] = corner_normals(ch.v, tri, owner, fn, area, ch.angle)
    verts = np.concatenate(allv)
    tris = np.concatenate(alltri)
    tree = BVHTree.FromPolygons([tuple(x) for x in verts], [tuple(int(i) for i in t) for t in tris], epsilon=0.0)
    dirs = sphere_rays(rays)
    groups = {}
    for p in c.pieces:
        ch, look = p["chunk"], c.looks[p["look"]]
        tri, owner = p["tri"], p["owner"]
        nv = len(ch.v)
        if not len(tri):
            continue
        # smooth normal, curvature
        pn = np.zeros((nv, 3))
        for k in range(3):
            np.add.at(pn, tri[:, k], p["fn"][owner] * p["area"][owner][:, None])
        pn /= np.maximum(np.linalg.norm(pn, axis=1, keepdims=True), 1e-9)
        curve_ = curvature(ch, tri, owner, p["fn"])
        if look.glow == 0 and look.ao > 0:
            ao = occlusion(tree, ch.v, pn, dirs, c.reach)
        else:
            ao = np.ones(nv)
        base = ch.fc[owner] if ch.fc is not None else np.tile(look.base, (len(owner), 1))
        tint = ch.tint if ch.tint is not None else np.ones((nv, 3))
        vary = 1 + look.vary * noise(ch.v, 0.55 / max(look.tile * 0.35, 0.2), c.seed + 3, 2)
        wear = np.clip(curve_, 0, 1) * look.edge * (0.55 + 0.45 * noise(ch.v, 2.2 / max(look.tile * 0.25, 0.2), c.seed + 9, 2))
        wear = np.clip(wear, 0, 1)
        pit = np.clip(-curve_, 0, 1) * 0.35
        shade = np.clip(1 - (1 - ao) * look.ao - pit, 0, 1)
        col = base[:, None, :] * tint[tri] * vary[tri][..., None]
        cav = look.cavity / np.maximum(look.base, 0.02)
        s = shade[tri][..., None]
        col = col * (cav[None, None, :] * (1 - s) + s)
        w = wear[tri][..., None]
        col = col * (1 - w) + look.wear[None, None, :] * w
        uv = ch.uv if ch.uv is not None else box_uv(ch)
        uvc = np.zeros((len(tri), 3, 2))
        lens = [len(f) for f in ch.f]
        flat = arr([q for face in uv for q in face]).reshape(-1, 2)
        first = np.concatenate([[0], np.cumsum(lens)])[:-1]
        uvc[:] = flat[first[owner][:, None] + p["slot"]] / look.tile
        if look.paint is not None:
            col = look.paint(ch.v[tri].reshape(-1, 3), p["normals"].reshape(-1, 3), col.reshape(-1, 3), ao[tri].reshape(-1), p["joint"]).reshape(-1, 3, 3)
        wt = None
        if ch.w is not None:
            wt = ch.w
        key = (p["joint"] if wt is None else "*" + p["joint"], p["look"], p["part"], p["dormant"])
        g = groups.setdefault(key, dict(p=[], n=[], uv=[], c=[], w=[]))
        g["p"].append(ch.v[tri].reshape(-1, 3))
        g["n"].append(p["normals"].reshape(-1, 3))
        g["uv"].append(uvc.reshape(-1, 2))
        g["c"].append(np.clip(col.reshape(-1, 3), 0, 1))
        if wt is not None:
            g["w"] += [wt[i] or [(p["joint"], 1.0)] for i in tri.reshape(-1)]
    parts = []
    for (joint, look, part, dormant), g in groups.items():
        m = dict(joint=joint.lstrip("*"), look=look, part=part, dormant=dormant, skin=joint.startswith("*"))
        P, N, U, C = (np.concatenate(g[k]) for k in ("p", "n", "uv", "c"))
        W = None
        if m["skin"]:
            names = sorted({j for w in g["w"] for j, _ in w}, key=c.order.index)
            W = np.zeros((len(P), len(names)))
            for i, w in enumerate(g["w"]):
                for j, x in w:
                    W[i, names.index(j)] += x
            cut = np.sort(W, axis=1)[:, -4][:, None] if W.shape[1] > 4 else 0
            W = np.where(W >= cut, W, 0)
            W /= W.sum(axis=1, keepdims=True)
            m["bones"] = names
        pack = [np.round(P / max(1e-4, 0.0005 * np.ptp(P, axis=0).max()) * 1), np.round(N * 127), np.round(U * 2048), np.round(C * 255)]
        if W is not None:
            pack.append(np.round(W * 255))
        k = np.concatenate(pack, axis=1).astype(np.int64)
        _, first, back = np.unique(k, axis=0, return_index=True, return_inverse=True)
        order = np.argsort(first)
        rank = np.empty_like(order)
        rank[order] = np.arange(len(order))
        first = first[order]
        idx = rank[back.reshape(-1)].reshape(-1, 3)
        m.update(v=P[first], n=N[first], uv=U[first], c=C[first], tri=idx, w=None if W is None else W[first])
        good = (idx[:, 0] != idx[:, 1]) & (idx[:, 1] != idx[:, 2]) & (idx[:, 0] != idx[:, 2])
        m["tri"] = idx[good]
        if len(m["tri"]):
            parts.append(m)
    parts.sort(key=lambda m: (c.order.index(m["joint"]), m["look"], m["part"], m["skin"]))
    if report:
        lo = np.min([m["v"].min(axis=0) for m in parts if not m["dormant"]], axis=0)
        hi = np.max([m["v"].max(axis=0) for m in parts if not m["dormant"]], axis=0)
        t = sum(len(m["tri"]) for m in parts if not m["dormant"])
        d = sum(len(m["tri"]) for m in parts if m["dormant"])
        print(f"  {c.id} LOD{c.lod}: {t} tris (+{d} dormant), {len(parts)} parts, {sum(len(m['v']) for m in parts)} verts, size {np.round(hi - lo, 1)} lo {np.round(lo, 1)}", flush=True)
    return parts


def curvature(ch, tri, owner, fn):
    """Above 0 on outer edges, below 0 in creases."""
    edges = {}
    for fi, f in enumerate(ch.f):
        for a, b in zip(f, f[1:] + f[:1]):
            edges.setdefault((a, b) if a < b else (b, a), []).append(fi)
    total, count = np.zeros(len(ch.v)), np.zeros(len(ch.v))
    mid = {}
    for (a, b), fs in edges.items():
        if len(fs) != 2:
            continue
        n1, n2 = fn[fs[0]], fn[fs[1]]
        d = max(-1.0, min(1.0, float(n1 @ n2)))
        ang = math.acos(d) / (math.pi / 2)
        if ang < 0.03:
            sign = 0.0
        else:
            for k in fs:
                if k not in mid:
                    mid[k] = ch.v[list(ch.f[k])].mean(axis=0)
            sign = 1.0 if (mid[fs[1]] - mid[fs[0]]) @ n1 < 0 else -1.0
        for i in (a, b):
            total[i] += sign * min(ang * 1.5, 1)
            count[i] += 1
    return total / np.maximum(count, 1)


def occlusion(tree, v, n, dirs, reach):
    out = np.ones(len(v))
    cast = tree.ray_cast
    k = len(dirs)
    for i in range(len(v)):
        w = Vector(n[i])
        if w.length < 0.5:
            continue
        q = Vector((0, 0, 1)).rotation_difference(w).to_matrix()
        d = dirs @ np.array(q).T
        o = Vector(v[i] + n[i] * reach * 0.012)
        hit = 0.0
        for r in d:
            h = cast(o, Vector(r), reach)
            if h[0] is not None:
                hit += 1 - h[3] / reach
        out[i] = 1 - hit / k
    return np.clip(out, 0, 1) ** 1.25
