"""houses_lib: what the houses of Gravity Town are built from (used by houses_*.py). A House draws two models at once: the near one
with real openings, mouldings and green, and the far one (`Paint` only) with the same masses, roofs and window places.

Frame: x right, y back, z up; the front face is y = 0 and looks along -y; walls go down to z = -9 as a plain stone foundation.
A wall is seen from outside, from a (left) to b (right). An opening has u (studs to the right of the middle of the wall) and z (its
foot above the foot of the wall). Families used: Plasters, TrimStones, PaleStones, HouseRoofs, Bronzes, Lights, Paint, Leaves."""
import math
import os
import random
import sys
sys.path.insert(0, os.path.dirname(__file__))
from kit import *
from mathutils.geometry import delaunay_2d_cdt

HEX = {"Ivory": "#ecdfc6", "IvorySand": "#e3cfa9", "IvoryBlush": "#e4c6b0", "IvoryStone": "#e2d6bd", "WhiteStone": "#eae1cf", "WhiteAshlar": "#d3c8b2",
       "RoofTeal": "#2f7577", "RoofBlue": "#46708a", "RoofTint": "#dadad6", "BrassMetal": "#b78d4a", "CopperMetal": "#a0673c", "EnamelTeal": "#2c5750"}
ROOF = BLUE = "RoofTint"  # pale: every house wears the roof colour of its ward (UptownArt.paint, FarArt.Painted)
PINK, WHITE, VIOLET, YELLOW = ("#ee8fb0", "#f5b3c8", "#e56f9c"), ("#fbf7ec", "#f3ecd8", "#ffffff"), ("#b98dd6", "#cfa9e6", "#a274c9"), ("#f6cf5a", "#f3dd8a", "#eebb3c")
GLASS = (("#8fcfd2", "#235d69"), ("#7cc0c8", "#1c5361"), ("#a6dadb", "#2f6d78"))
WOOD, WOOD_DARK, SOIL = "#94683f", "#6b4a30", "#4a3a2c"
BASE = -9.0
WARM = (1.0, 0.93, 0.82)


def paint(colour):
    """Which of the two painted materials of a far model: its roofs are apart from all the rest."""
    return "RoofPaint" if colour == ROOF else "Paint"


# --- openings: plain records that House.wall cuts and dresses ---------------------------------------------------------------------

def win(u, z, half=1.0, spring=3.1, kind="round", **k):
    """A window. kind: round, pointed, flat, segment, oculus (half = its radius, z = its lowest point). lit, box (flowers), shut
    (colour of shutters), balc (width of a small balcony), hood ('key', 'gable', 'bar', None), bars, cross."""
    return dict(dict(u=u, z=z, half=half, spring=spring, kind=kind, style="win", lit=False, box=None, shut=None, hood="key", bars=2, cross=2, sill=True, deep=0.55), **k)


def pair(u, z, half=0.75, spring=3.2, gap=0.28, n=2, **k):
    """Narrow windows side by side with colonnettes between them (n: two or three)."""
    a = 2 * half + 2 * gap
    return [win(u + a * (i - (n - 1) / 2), z, half, spring, **dict(dict(bars=1, hood=None, mate=i < n - 1, far=i == 0, sill=i == 0, wide=a * (n - 1)), **k)) for i in range(n)]


def cut(op):
    """The same hole in the wall behind, without anything around it."""
    return dict(op, style="cut", u=-op["u"], far=False)


def door(u, half=2.0, spring=6.0, kind="round", colour=TEAL, z=0.0, **k):
    return dict(dict(u=u, z=z, half=half, spring=spring, kind=kind, style="door", colour=colour, hood="key", deep=0.7, step=True, lamp=1, lit=False), **k)


def french(u, z=0.1, half=1.3, spring=4.6, kind="round", **k):
    """A tall glazed door that opens on a balcony or a terrace."""
    return win(u, z, half, spring, kind, **dict(dict(sill=False, bars=2, cross=3), **k))


def hole(u, z=0.0, half=3.0, spring=5.0, kind="round", rise=None, deep=0.9, mould=0.55, **k):
    """An open arch: the caller builds what stands behind it."""
    return dict(dict(u=u, z=z, half=half, spring=spring, kind=kind, rise=rise, style="open", deep=deep, mould=mould, hood="key"), **k)


def outline(op):
    """The line of an opening from its left foot over the top to its right foot (or around an oculus, clockwise)."""
    h, s, kind = op["half"], op["spring"], op["kind"]
    if kind == "oculus":
        return [(-math.cos(2 * math.pi * i / 12 + 0.2618) * h, h + math.sin(2 * math.pi * i / 12 + 0.2618) * h) for i in range(12)]
    if kind == "flat":
        return [(-h, 0), (-h, s), (h, s), (h, 0)]
    if kind == "pointed":
        n, rise = (3 if h < 1.6 else 5), op.get("rise") or h * 1.5
        r = (rise * rise + h * h) / (2 * h)
        t = math.asin(min(1, rise / r))
        left = [(-h + r - r * math.cos(t * i / n), s + r * math.sin(t * i / n)) for i in range(n + 1)]
        return [(-h, 0)] + left + [(-x, z) for x, z in reversed(left[:-1])] + [(h, 0)]
    rise = op.get("rise") or (h * 0.35 if kind == "segment" else h)
    n = op.get("n") or (6 if h < 1.6 else 8 if h < 2.6 else 10)
    return [(-h, 0)] + [(-h * math.cos(math.pi * i / n), s + rise * math.sin(math.pi * i / n)) for i in range(n + 1)] + [(h, 0)]


def _inside(p, poly):
    c, n = False, len(poly)
    for i in range(n):
        (x0, y0), (x1, y1) = poly[i], poly[(i + 1) % n]
        if (y0 > p[1]) != (y1 > p[1]) and p[0] < (x1 - x0) * (p[1] - y0) / (y1 - y0) + x0:
            c = not c
    return c


def _near(p, poly, limit):
    for i in range(len(poly)):
        (x0, y0), (x1, y1) = poly[i], poly[(i + 1) % len(poly)]
        dx, dy = x1 - x0, y1 - y0
        q = dx * dx + dy * dy
        t = 0 if q < 1e-9 else max(0, min(1, ((p[0] - x0) * dx + (p[1] - y0) * dy) / q))
        if (p[0] - x0 - t * dx) ** 2 + (p[1] - y0 - t * dy) ** 2 < limit * limit:
            return True
    return False


def mixed(a, b, t):
    a, b = rgb(a), rgb(b)
    return "#%02x%02x%02x" % tuple(round(255 * (a[i] * (1 - t) + b[i] * t)) for i in range(3))


def rect(x0, x1, y0, y1, z=0.0):
    return [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)]


def ngon(cx, cy, r, sides=8, z=0.0):
    """Corners of a tower, counter-clockwise, the first side looks to the front. r: from the middle to a corner."""
    return [(cx + r * math.cos(math.radians(-90 + (i - 0.5) * 360 / sides)), cy + r * math.sin(math.radians(-90 + (i - 0.5) * 360 / sides)), z) for i in range(sides)]


PROFILES = {"straight": [(0, 0), (1, 1)], "convex": [(0, 0), (0.05, 0.3), (0.2, 0.6), (0.45, 0.84), (0.75, 0.97), (1, 1)],
            "bell": [(0, 0), (0.22, 0.1), (0.5, 0.33), (0.75, 0.64), (1, 1)], "mansard": [(0, 0), (0.1, 0.42), (0.3, 0.74), (1, 1)]}


class HouseModel(Model):
    """A Model whose walls (gt_ao = 2) look for shadows from in front of the window frames: else every frame would leave a dark
    smudge as wide as the next triangle."""

    def _occlude(self, tris, reach, rays, ground, strength):
        verts = np.concatenate([tris[m][0] for m in tris if m not in SEE_THROUGH])
        tree = BVHTree.FromPolygons(verts.tolist(), np.arange(len(verts)).reshape(-1, 3).tolist(), all_triangles=True)
        i = np.arange(rays) + 0.5
        phi, r = i * math.pi * (3 - math.sqrt(5)), np.sqrt(i / rays)
        local = np.stack([r * np.cos(phi), r * np.sin(phi), np.sqrt(1 - r * r)], 1)
        result = {}
        for m, (co, nor, uv, colour, use) in tris.items():
            key = np.concatenate([np.round(co, 2), np.round(nor, 1), use[:, None]], 1)
            uniq, back = np.unique(key, axis=0, return_inverse=True)
            back = back.reshape(-1)
            first = np.zeros(len(uniq), np.int64)
            first[back] = np.arange(len(back))
            shade = np.ones(len(uniq), np.float32)
            for q in range(len(uniq)):
                at = first[q]
                if not use[at]:
                    continue
                n = Vector(nor[at])
                p = Vector(co[at]) + n * (0.42 if use[at] > 1 else 0.06)
                s = n.orthogonal().normalized()
                t = n.cross(s)
                hidden = 0.0
                for a, b, c in local:
                    d = s * a + t * b + n * c
                    hit = tree.ray_cast(p, d, reach)
                    if hit[0] is not None:
                        hidden += 1 - 0.55 * hit[3] / reach
                    elif ground is not None and d.z < -1e-3 and 0 <= (p.z - ground) / -d.z < reach:
                        hidden += (1 - 0.55 * (p.z - ground) / -d.z / reach) * 0.7
                shade[q] = 1 - strength * hidden / rays
            result[m] = shade[back]
        return result


class House:
    def __init__(self, name, plaster="Ivory", flowers=PINK, seed=1, shutter=None):
        self.name, self.m, self.f = name, HouseModel(name), HouseModel(name)
        self.p, self.flowers, self.rnd, self.shutter = plaster, flowers, random.Random(seed), shutter
        self.count = seed * 7
        self.limit = 420 if name.startswith("VC") else 260

    # --- the two basic tools ----------------------------------------------------------------------------------------------------

    def _seed(self):
        self.count += 1
        return self.count

    def far(self, verts, faces, colour, ao=True):
        return self.f.mesh(paint(colour), verts, faces, colour=HEX.get(colour, colour), ao=ao)

    def far_box(self, x0, x1, y0, y1, z0, z1, colour, skip="d"):
        self.f.box("Paint", ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), skip=skip, colour=HEX.get(colour, colour))

    def box(self, mat, x0, x1, y0, y1, z0, z1, skip="d", far=None, **k):
        """A box by its limits. far: also in the far model, in this colour (True: of its material)."""
        if far:
            self.far_box(x0, x1, y0, y1, z0, z1, k.get("colour") or HEX.get(mat, "#cccccc") if far is True else far, skip)
        return self.m.box(mat, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), skip=skip, **k)

    def run(self, mat, points, section, closed=True, model=None, **k):
        """A moulding along a level line that runs counter-clockwise around a building; section: [(out, up), ...] from its lower
        inner edge over the outside to the upper inner edge. The side that touches the wall is not drawn."""
        p, n, s = [Vector(q) for q in points], len(points), len(section)
        verts, faces = [], []
        for i in range(n):
            a = p[(i - 1) % n] if closed or i else p[i]
            b = p[(i + 1) % n] if closed or i < n - 1 else p[i]
            d0, d1 = (p[i] - a), (b - p[i])
            d0 = d0.normalized() if d0.length > 1e-6 else d1.normalized()
            d1 = d1.normalized() if d1.length > 1e-6 else d0
            n0, n1 = Vector((d0.y, -d0.x, 0)).normalized(), Vector((d1.y, -d1.x, 0)).normalized()
            q = (n0 + n1).normalized()
            q = q / max(0.35, q.dot(n0))
            verts += [p[i] + q * o + Vector((0, 0, u)) for o, u in section]
        for i in range(n if closed else n - 1):
            j = (i + 1) % n
            faces += [(i * s + q, j * s + q, j * s + q + 1, i * s + q + 1) for q in range(s - 1)]
        if not closed and s > 2:
            faces += [tuple(range(s)), tuple((n - 1) * s + q for q in range(s))[::-1]]
        return (model or self.m).mesh(mat, verts, faces, **k)

    def rim(self, mat, pts, section, frame, closed=False, **k):
        """A moulding around an opening; section: [(outwards from the opening, forwards from the wall), ...], from the inside out."""
        n, s, verts, faces = len(pts), len(section), [], []
        for i in range(n):
            a = pts[(i - 1) % n] if closed or i else pts[i]
            b = pts[(i + 1) % n] if closed or i < n - 1 else pts[i]
            d = []
            for q, r in ((a, pts[i]), (pts[i], b)):
                l = math.hypot(r[0] - q[0], r[1] - q[1])
                if l > 1e-6:
                    d.append((-(r[1] - q[1]) / l, (r[0] - q[0]) / l))
            v = Vector((sum(e[0] for e in d), sum(e[1] for e in d))).normalized()
            v = v / max(0.4, v.x * d[0][0] + v.y * d[0][1])
            verts += [(pts[i][0] + v.x * o, -w, pts[i][1] + v.y * o) for o, w in section]
        for i in range(n if closed else n - 1):
            j = (i + 1) % n
            faces += [(i * s + q, j * s + q, j * s + q + 1, i * s + q + 1) for q in range(s - 1)]
        o = self.m.mesh(mat, verts, faces, smooth=k.pop("smooth", 32), **k)
        o.data.transform(frame)
        return o

    def prism(self, mat, profile, x0, x1, frame=None, caps=True, **k):
        """A profile [(forwards, up), ...] stretched from x0 to x1."""
        v = [(-a, b) for a, b in profile]
        if sum(v[i][0] * v[(i + 1) % len(v)][1] - v[(i + 1) % len(v)][0] * v[i][1] for i in range(len(v))) < 0:
            v.reverse()
        n = len(v)
        verts = [(x0, y, z) for y, z in v] + [(x1, y, z) for y, z in v]
        faces = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        if caps:
            faces += [tuple(range(n))[::-1], tuple(range(n, 2 * n))]
        o = self.m.mesh(mat, verts, faces, **k)
        if frame is not None:
            o.data.transform(frame)
        return o

    # --- walls --------------------------------------------------------------------------------------------------------------------

    def tone(self, co, z0):
        """Plaster is a little darker and warmer at the foot of a house and uneven all over."""
        k = 0.13 * math.exp(-max(0, co.z) / 1.7) + 0.022 * math.sin(co.x * 0.7 + co.z * 0.45) * math.sin(co.y * 0.6 - co.z * 0.3 + 1)
        return (1 - k * 0.8, 1 - k, 1 - k * 1.25)

    def wall(self, a, b, z0, z1, ops=(), mat=None, grid=3.7, top=None, far=True, tint=None):
        """A wall with real openings. top: [(u, z above z0), ...] from right to left instead of a straight upper edge (gables)."""
        mat = mat or self.p
        a, b = Vector(a[:2]), Vector(b[:2])
        length, mid = (b - a).length, (a + b) / 2
        frame = place((mid.x, mid.y, z0), math.degrees(math.atan2(b.y - a.y, b.x - a.x)))
        w, high = length / 2, z1 - z0
        flat = []
        for o in ops or ():
            flat += o if isinstance(o, list) else [o]
        poly = [(-w, 0.0), (w, 0.0)] + (list(top) if top else [(w, high), (-w, high)])
        holes = [[(o["u"] + x, o["z"] + z) for x, z in outline(o)] for o in flat]
        pts, edges = [], []

        def ring(line, step):
            first = len(pts)
            for i in range(len(line)):
                p, q = line[i], line[(i + 1) % len(line)]
                n = max(1, round(math.hypot(q[0] - p[0], q[1] - p[1]) / step)) if step else 1
                pts.extend((p[0] + (q[0] - p[0]) * t / n, p[1] + (q[1] - p[1]) * t / n) for t in range(n))
            edges.extend((i, i + 1 if i + 1 < len(pts) else first) for i in range(first, len(pts)))

        ring(poly, grid)
        for h in holes:
            ring(h, 0)
        if grid:
            nu, nz = max(1, round(length / grid)), max(1, round(high / grid))
            for i in range(1, nu):
                for j in range(1, nz):
                    p = (-w + length * i / nu, high * j / nz)
                    if _inside(p, poly) and not _near(p, poly, 0.8) and not any(_inside(p, h) or _near(p, h, 0.9) for h in holes):
                        pts.append(p)
        out = delaunay_2d_cdt([Vector(p) for p in pts], edges, [], 0, 1e-4)
        faces = []
        for t in out[2]:
            c = (sum(out[0][i].x for i in t) / len(t), sum(out[0][i].y for i in t) / len(t))
            if _inside(c, poly) and not any(_inside(c, h) for h in holes):
                faces.append(tuple(t))
        o = self.m.mesh(mat, [(v.x, 0, v.y) for v in out[0]], faces)
        o.data.transform(frame)
        o["gt_ao"] = 2
        self.m.tint(o, tint or (lambda co: self.tone(co, z0)))
        if far:
            v = [frame @ Vector((x, 0, z)) for x, z in poly]
            self.far(v, [tuple(range(len(v)))], mat)
        for op in flat:
            at = frame @ Matrix.Translation((op["u"], 0, op["z"]))
            self.dress(op, at)
            if far and op.get("far", True):
                self._far_op(op, at)
        return frame

    def _far_op(self, op, at):
        h, line = op["half"], outline(op)
        top = max(z for _, z in line)
        if op["style"] == "open":
            colour = op.get("dark", "#6d6455")
        elif op["style"] == "door":
            colour = op["colour"]
        else:
            colour = "#f0c274" if op["lit"] else "#3f818a"
        if op["kind"] in ("flat", "segment") or h < 1.7 and op["kind"] != "oculus":
            r = h + op.get("wide", 0)
            v = [(-h, 0), (r, 0), (r, top * 0.95), (-h, top * 0.95)]
        elif op["kind"] == "oculus":
            v = [(-h * 0.4, 0), (h * 0.4, 0), (h, h), (h * 0.4, 2 * h), (-h * 0.4, 2 * h), (-h, h)]
        else:
            s = op["spring"] + (top - op["spring"]) * 0.45
            v = [(-h, 0), (h, 0), (h, s), (h * 0.5, top), (-h * 0.5, top), (-h, s)]
        self.far([at @ Vector((x, -0.12, z)) for x, z in v], [tuple(range(len(v)))], colour, ao=False)["prio"] = 3 + min(4, (v[1][0] - v[0][0]) * top / 12)

    def pane(self, pts, y, at, lit=False, tones=None):
        n = len(pts)
        if lit:
            o = self.m.mesh("WindowLit_C", [(x, y, z) for x, z in pts], [tuple(range(n))[::-1]], ao=False, uv="own")
            xs, zs = [p[0] for p in pts], [p[1] for p in pts]
            uv = o.data.uv_layers.new(name="UVMap")  # the picture of the sheet wants 0..1
            for loop in o.data.loops:
                p = pts[loop.vertex_index]
                uv.data[loop.index].uv = (0.02 + 0.96 * (p[0] - min(xs)) / (max(xs) - min(xs)), 0.02 + 0.96 * (p[1] - min(zs)) / (max(zs) - min(zs)))
        else:
            hi, lo = (rgb(c) for c in (tones or GLASS[self._seed() % 3]))
            zs = [z for _, z in pts]
            o = self.m.mesh("Paint", [(x, y, z) for x, z in reversed(pts)], [tuple(range(n))], ao=False)
            self.m.tint(o, lambda p: tuple(lo[i] + (hi[i] - lo[i]) * min(1, max(0, (p.z - min(zs)) / (max(zs) - min(zs)))) ** 1.4 for i in range(3)))
        o.data.transform(at)

    def dress(self, op, at):
        """Everything around and inside an opening, in the frame `at` (its foot on the wall, x right, -y outwards)."""
        m, h, s, d, kind = self.m, op["half"], op["spring"], op["deep"], op["kind"]
        pts = outline(op)
        top, first, oc = max(z for _, z in pts), len(m.objects), kind == "oculus"
        put = Matrix.Identity(4)
        style = op["style"]
        if style == "cut":
            return
        if style == "open":
            w = op["mould"]
            self.rim(TRIM, pts, [(0, -d), (0, 0.24)] + ([(w * 0.35, 0.36), (w, 0.3), (w, 0)] if w else []), put)
            if op.get("brass"):
                self.rim(BRASS, pts, [(w + 0.02, 0), (w + 0.02, 0.12), (w + 0.2, 0.12), (w + 0.2, 0)], put, ao=False)
        else:
            w = 0.34 if h < 1.0 else 0.42 if style == "win" else 0.55
            self.rim(op.get("trim", TRIM), pts, [(0, -d), (0, 0.24), (w, 0.27), (w, 0)], put, oc)
        if style == "win":
            self.pane(pts, d, put, op["lit"], op.get("tones"))
            bars = op["bars"]
            for i in range(1, bars if kind != "oculus" else 1):
                x = -h + 2 * h * i / bars
                up = top if kind == "flat" else s + (top - s) * (math.sqrt(max(0, 1 - (x / h) ** 2)) if kind != "pointed" else 1 - abs(x) / h)
                m.box(BRASS, (x, d - 0.09, up / 2), (0.14, 0.16, up), skip="btd", ao=False)
            if oc:
                for q in range(3):
                    c, n = math.cos(q * math.pi / 3), math.sin(q * math.pi / 3)
                    v = [(-c * h - n * 0.07, d - 0.1, h - n * h + c * 0.07), (-c * h + n * 0.07, d - 0.1, h - n * h - c * 0.07), (c * h + n * 0.07, d - 0.1, h + n * h - c * 0.07), (c * h - n * 0.07, d - 0.1, h + n * h + c * 0.07)]
                    m.mesh(BRASS, v, [(0, 1, 2, 3)], ao=False)
            for i in range(1, op["cross"] + 1 if not oc else 1):
                m.box(BRASS, (0, d - 0.09, s * i / op["cross"]), (h * 2, 0.16, 0.14), skip="blr", ao=False)
            if op["sill"] and not oc:
                q = op.get("wide", 0)
                m.box(TRIM, (q / 2, (d - 0.55) / 2, -0.13), (h * 2 + 1.1 + q, d + 0.55, 0.3), skip="b")
            if op.get("mate"):
                m.lathe(TRIM, [(0.2, 0), (0.14, 0.2), (0.12, s - 0.5), (0.24, s)], (h + 0.28, -0.24, 0), 6, smooth=60)
            if op["shut"]:
                for side in (-1, 1):
                    x = side * (h + w + h * 0.5)
                    m.box("Paint", (x, -0.12, s * 0.5 + 0.05), (h * 0.96, 0.2, s), skip="b", colour=op["shut"])
                    for q in (0.27, 0.73):
                        m.box("Paint", (x, -0.25, s * q + 0.05), (h * 0.62, 0.08, s * 0.36), skip="b", colour=op["shut"])
            if op["box"]:
                self.flowerbox(put @ Matrix.Translation((0, -0.2, -0.2)), h * 2 + 1.0, op["box"] if op["box"] is not True else self.flowers)
        elif style == "door":
            self._door(op, pts, top, d)
        if not oc and not op.get("wide") and not op["sill" if style == "win" else "step"] if style in ("win", "door") else False:
            m.mesh(TRIM, [(-h, 0, 0), (h, 0, 0), (h, d, 0), (-h, d, 0)], [(0, 1, 2, 3)])
        hood = op["hood"]
        if hood == "key" and kind not in ("flat", "oculus"):
            self.prism(TRIM, [(0, top - 0.12), (0.4, top - 0.06), (0.5, top + 0.75), (0, top + 0.75)], -0.24, 0.24)
        elif hood == "bar":
            m.box(TRIM, (0, -0.3, top + 0.72), (h * 2 + 1.5, 0.75, 0.3), skip="b")
        elif hood == "gable":
            v = h + 0.9
            z = top + 0.55
            self.prism(TRIM, [(0, z), (0.6, z), (0.6, z + 0.26), (0, z + 0.26)], -v, v)
            verts = [(-v, 0, z + 0.26), (-v, -0.6, z + 0.26), (v, -0.6, z + 0.26), (v, 0, z + 0.26), (0, -0.6, z + 1.35), (0, 0, z + 1.35)]
            m.mesh(TRIM, verts, [(1, 2, 4), (0, 1, 4, 5), (2, 3, 5, 4)])
        for o in m.objects[first:]:
            if not o.get("gt_set"):
                o.data.transform(at)

    def _door(self, op, pts, top, d):
        m, h, s, c = self.m, op["half"], op["spring"], op["colour"]
        dark = tuple(v * 0.72 for v in rgb(c))
        leaf = m.mesh("Paint", [(-h, d, 0), (h, d, 0), (h, d, s), (-h, d, s)], [(0, 1, 2, 3)], ao=False)
        m.tint(leaf, lambda p: dark)
        for side in (-1, 1):
            for z0, z1 in ((0.35, s * 0.42), (s * 0.48, s - 0.3)):
                o = m.box("Paint", (side * h * 0.5, d - 0.08, (z0 + z1) / 2), (h * 0.74, 0.16, z1 - z0), skip="b", ao=False)
                m.tint(o, lambda p: rgb(c))
            m.box(BRASS, (side * 0.2, d - 0.22, s * 0.45), (0.13, 0.2, 0.9), skip="b", ao=False)
        arc = [p for p in pts if p[1] >= s - 0.01]
        if len(arc) > 2 and top > s + 0.2:
            self.pane(arc, d - 0.02, Matrix.Identity(4), True)
        m.box(BRASS, (0, d - 0.12, s), (2 * h, 0.24, 0.24), skip="blr", ao=False)
        if op["step"]:
            m.box(TRIM, (0, -0.45, 0.2), (h * 2 + 2.2, 1.5, 0.44), skip="bd")
        if op["lamp"]:
            for side in ((1,) if op["lamp"] == 1 else (-1, 1)):
                self.lamp(Matrix.Translation((side * (h + 1.25), 0, s + 0.2)))

    def lamp(self, at, scale=1.0):
        """A warm lantern on a bracket."""
        first, m = len(self.m.objects), self.m
        m.cylinder(BRASS, (0, 0, 0.75), (0, -0.8, 0.95), 0.07, sides=4, caps=False, ao=False)
        m.lathe("LampLit", [(0.2, -0.45), (0.33, 0.4)], (0, -0.8, 0), 6, smooth=20, ao=False)
        m.lathe(BRASS, [(0, -0.62), (0.26, -0.5), (0.2, -0.4)], (0, -0.8, 0), 6, smooth=20, ao=False)
        m.lathe(BRASS, [(0.46, 0.38), (0.16, 0.72), (0, 1.0)], (0, -0.8, 0), 6, smooth=20, ao=False)
        for o in m.objects[first:]:
            o.data.transform(at @ Matrix.Scale(scale, 4))

    def mass(self, x0, x1, y0, y1, z0, z1, f=(), b=(), l=(), r=(), mat=None, grid=3.7, solid=False, foot=False):
        """The four walls of a block; None leaves one out. foot: with a stone foundation under it."""
        for a, c, ops in (((x0, y0), (x1, y0), f), ((x1, y0), (x1, y1), r), ((x1, y1), (x0, y1), b), ((x0, y1), (x0, y0), l)):
            if ops is not None:
                if ops is not f:  # the quieter sides: no keystones, one segment less
                    ops = [dict(o, hood=None, n=o.get("n") or (5 if o["half"] < 1.6 else None)) if o["style"] == "win" and o["hood"] == "key" else o for o in ops]
                self.wall(a, c, z0, z1, ops, mat, grid)
        if foot:
            self.foot(x0, x1, y0, y1)
        if solid:
            self.solid(x0, x1, y0, y1, BASE if foot else z0, z1)

    def foot(self, x0, x1, y0, y1, out=0.3, high=0.9):
        """The plain stone foundation and the plinth that a house stands on."""
        p = rect(x0, x1, y0, y1)
        self.run("WhiteAshlar", p, [(out, BASE), (out, -0.05)])
        self.far([(v[0], v[1], z) for z in (BASE, 0.02) for v in rect(x0 - out, x1 + out, y0 - out, y1 + out)], [(i, (i + 1) % 4, 4 + (i + 1) % 4, 4 + i) for i in range(4)], "WhiteAshlar")

    def plinth(self, points, high=1.0, out=0.3, closed=False):
        """The moulded foot of a wall, along the parts of it that have no door."""
        self.run("WhiteAshlar", points, [(out, -0.1), (out, high - 0.18), (0, high)], closed)

    def cornice(self, points, size=1.0, closed=True, brass=True, far=None):
        s = size
        far = len(points) < 8 if far is None else far  # round towers: the eaves of their roof show from afar
        self.run(TRIM, points, [(0, 0), (0.24 * s, 0.1 * s), (0.36 * s, 0.42 * s), (0.78 * s, 0.6 * s), (0.95 * s, 0.76 * s), (0.95 * s, s), (0, s)], closed)
        if brass:
            self.run(BRASS, [(p[0], p[1], p[2] - 0.3 * s) for p in points], [(0, 0), (0.14, 0), (0.14, 0.17), (0, 0.17)], closed, ao=False)
        if far:
            self.run("Paint", points, [(0, 0), (0.95 * s, 0.8 * s), (0, s)], closed, model=self.f, colour=HEX[TRIM])

    def course(self, points, size=0.45, out=0.3, closed=True, mat=TRIM, far=False):
        """A string course."""
        self.run(mat, points, [(0, 0), (out, size * 0.25), (out, size * 0.8), (0, size)], closed)
        if far:
            self.run("Paint", points, [(0, 0), (out, size * 0.5), (0, size)], closed, model=self.f, colour=HEX[mat])["prio"] = 1.5  # goes before the windows

    def pilaster(self, x, y, z0, z1, yaw=0, wide=1.1, out=0.32, mat=TRIM, cap=True):
        """A flat pier on a wall."""
        at = place((x, y, 0), yaw)
        o = [self.shaft(mat, (0, -out / 2, (z0 + z1) / 2), (wide, out, z1 - z0))]
        if cap:
            o.append(self.m.box(TRIM, (0, -out * 0.75, z1 - 0.3), (wide + 0.5, out * 1.5, 0.6), skip="b"))
            o.append(self.m.box(TRIM, (0, -out * 0.75, z0 + 0.3), (wide + 0.4, out * 1.5, 0.6), skip="bd"))
        for q in o:
            q.data.transform(at)

    def deck(self, x0, x1, y0, y1, z, mat="WhiteAshlar", step=3.6, far=True, inlay=True):
        """The floor of a terrace, in tiles for the shadows, with a line of brass."""
        nx, ny = max(1, round((x1 - x0) / step)), max(1, round((y1 - y0) / step))
        v = [(x0 + (x1 - x0) * i / nx, y0 + (y1 - y0) * j / ny, z) for j in range(ny + 1) for i in range(nx + 1)]
        f = [(j * (nx + 1) + i, j * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i) for j in range(ny) for i in range(nx)]
        self.m.mesh(mat, v, f)
        if inlay and min(x1 - x0, y1 - y0) > 5:
            self.run(BRASS, rect(x0 + 1.5, x1 - 1.5, y0 + 1.5, y1 - 1.5, z + 0.03), [(0.16, 0), (0, 0)], ao=False)
        if far:
            self.far(rect(x0, x1, y0, y1, z), [(0, 1, 2, 3)], mat)

    def ceiling(self, x0, x1, y0, y1, z, mat=None, colour=None):
        """Seen from below."""
        o = self.m.mesh(mat or self.p, rect(x0, x1, y0, y1, z), [(3, 2, 1, 0)], colour=colour)
        return o

    def room(self, x0, x1, y0, y1, z0, z1, mat=None, back=(), left=(), right=(), floor="WhiteAshlar", sides="blr", tint=None):
        """The inside of a recess that is open to the front: back, left and right wall, floor and ceiling."""
        t = tint or (lambda co: WARM)
        first = len(self.m.objects)
        if "b" in sides:
            self.wall((x0, y1), (x1, y1), z0, z1, back, mat, 3.0, far=False, tint=t)
        if "l" in sides:
            self.wall((x0, y0), (x0, y1), z0, z1, left, mat, 3.0, far=False, tint=t)
        if "r" in sides:
            self.wall((x1, y1), (x1, y0), z0, z1, right, mat, 3.0, far=False, tint=t)
        if floor:
            self.deck(x0, x1, y0, y1, z0 + 0.02, floor, 4, far=False, inlay=False)
        self.ceiling(x0, x1, y0, y1, z1, mat)
        return self.m.objects[first:]

    # --- rails, balconies, terraces ---------------------------------------------------------------------------------------------

    def parapet(self, points, high=2.4, closed=True, thick=0.7, mat=None, gap=None, far=True, line=True):
        """A low wall around a terrace: the outer line at the floor. Its inside is drawn too."""
        t = -thick
        p = [(q[0], q[1], q[2]) for q in points]
        self.run(mat or self.p, p, [(0, 0), (0, high - 0.3), (t, high - 0.3), (t, 0)], closed)
        self.run(TRIM, p, [(0, high - 0.3), (0.16, high - 0.3), (0.16, high - 0.02), (t - 0.16, high - 0.02), (t - 0.16, high - 0.3), (t, high - 0.3)], closed)
        if line:
            self.run(BRASS, p, [(0, high * 0.42), (0.08, high * 0.42), (0.08, high * 0.42 + 0.15), (0, high * 0.42 + 0.15)], closed, ao=False)
        if far:
            self.run("Paint", p, [(0, 0), (0, high), (t, 0)], closed, model=self.f, colour=HEX.get(mat or self.p))

    def shaft(self, mat, at, size, yaw=0, skip="btd"):
        """A post or pier whose corners end inside its cap and its base: these corners would bake dark and shade all of it."""
        o = self.m.box(mat, at, size, yaw, skip=skip, ao=False)
        low = at[2] - size[2] / 2
        self.m.tint(o, lambda p: (0.8, 0.77, 0.73) if p.z < low + 0.01 else (0.97, 0.96, 0.94))
        return o

    def rail(self, points, high=2.6, closed=False, every=5.0, posts=True, style="brass", far=True, step=1.6):
        """An open railing: 'brass' (stone posts, two rails, pickets), 'stone' (turned balusters under a stone rail) or 'cross'."""
        p = [Vector(q) for q in points] + ([Vector(points[0])] if closed else [])
        m = self.m
        seen = []
        for a, b in zip(p, p[1:]):
            l = (b - a).length
            if l < 0.3:
                continue
            d, n = (b - a) / l, max(1, round(l / every))
            yaw = math.degrees(math.atan2(d.y, d.x))
            for i in range(n + 1):
                q = a + d * l * i / n
                if posts and not any((q - s).length < 0.5 for s in seen):
                    seen.append(q)
                    self.shaft("IvoryStone", (q.x, q.y, q.z + high / 2), (0.75, 0.75, high), yaw, "td")
                    m.box(TRIM, (q.x, q.y, q.z + high + 0.1), (1.05, 1.05, 0.28), yaw)
            if style == "stone":
                c = (a + b) / 2
                m.box(TRIM, (c.x, c.y, c.z + high - 0.12), (l, 0.7, 0.3), yaw)
                m.box(TRIM, (c.x, c.y, c.z + 0.12), (l, 0.6, 0.24), yaw, skip="dlr")
                k = max(1, round(l / 1.2))
                for j in range(k):
                    q = a + d * l * (j + 0.5) / k
                    if not any((q - s).length < 0.55 for s in seen):
                        m.lathe("IvoryStone", [(0.15, 0.2), (0.28, high * 0.4), (0.12, high * 0.72), (0.22, high - 0.25)], q, 5, smooth=70)
            else:
                for z, t in ((high * 0.94, 0.11), (high * 0.14, 0.07)):
                    m.cylinder(BRASS, a + Vector((0, 0, z)), b + Vector((0, 0, z)), t, sides=4, caps=False, ao=False)
                k = max(2, round(l / step))
                for j in range(k):
                    u, v = a + d * l * j / k, a + d * l * (j + 1) / k
                    if style == "cross":
                        m.cylinder(BRASS, u + Vector((0, 0, high * 0.14)), v + Vector((0, 0, high * 0.94)), 0.05, sides=3, caps=False, ao=False)
                        m.cylinder(BRASS, u + Vector((0, 0, high * 0.94)), v + Vector((0, 0, high * 0.14)), 0.05, sides=3, caps=False, ao=False)
                    elif j:
                        m.cylinder(BRASS, u, u + Vector((0, 0, high * 0.94)), 0.06, sides=3, caps=False, ao=False)
            if far:
                c = Vector((-d.y, d.x, 0)) * 0.2
                self.far([a, b, b + Vector((0, 0, high)), a + Vector((0, 0, high)), a + c, b + c, b + c + Vector((0, 0, high)), a + c + Vector((0, 0, high))], [(0, 1, 2, 3)] if closed else [(0, 1, 2, 3), (7, 6, 5, 4)], "#cfc2a4" if style != "stone" else "#d8ccb4")

    def bracket(self, x, y, z, out=1.4, high=1.5, wide=0.6, yaw=0):
        """A console under a balcony; (x, y) on the wall, z its upper edge."""
        o = self.prism(TRIM, [(0, -high), (out * 0.25, -high * 0.95), (out * 0.45, -high * 0.5), (out * 0.95, -high * 0.3), (out, 0), (0, 0)], -wide / 2, wide / 2)
        o.data.transform(place((x, y, z), yaw))

    def balcony(self, x, y, z, wide=5.0, out=2.2, yaw=0, style="stone", flowers=True, drop=1.8, high=2.5, far=True):
        """A balcony: z is its floor, (x, y) the middle of its inner edge on the wall."""
        m, w = self.m, wide / 2
        a, b = len(m.objects), len(self.f.objects)
        self.run(TRIM, [(-w, 0, -0.75), (-w, -out, -0.75), (w, -out, -0.75), (w, 0, -0.75)], [(-0.5, 0), (-0.25, 0.1), (0, 0.4), (0.15, 0.5), (0.15, 0.75), (-0.5, 0.75)], False)
        m.mesh(TRIM, rect(-w, w, -out, 0, 0), [(0, 1, 2, 3)])
        m.mesh(TRIM, rect(-w + 0.4, w - 0.4, -out + 0.4, 0, -0.72), [(3, 2, 1, 0)])
        for s in (-1, 1):
            self.bracket(s * (w - 0.7), 0, -0.7, out * 0.8, 1.5)
        e = 0.35
        self.rail([(-w + e, 0, 0), (-w + e, -out + e, 0), (w - e, -out + e, 0), (w - e, 0, 0)], high, False, 6, True, style, far=False)
        if flowers:
            self.trough(0, -out - 0.1, high - 0.9, wide - 1.4, 0.8, 0.9, flowers if flowers is not True else self.flowers, hang=drop)
        t = place((x, y, z), yaw)
        for o in m.objects[a:]:
            o.data.transform(t)
        if far:
            self.f.box("Paint", (0, -out / 2, 0.75), (wide, out, 3.0), skip="bt", colour="#d9ccb2")
            if flowers:
                self.lump((0, -out - 0.2, high * 0.75), (w * 0.8, 0.8, 0.9), flowers if flowers is not True else self.flowers)
            for o in self.f.objects[b:]:
                o.data.transform(t)
        if out > 1.5:  # one can land on it
            p, q = t @ Vector((-w, -out, 0)), t @ Vector((w, 0, 0))
            self.solid(min(p.x, q.x), max(p.x, q.x), min(p.y, q.y), max(p.y, q.y), z - 0.7, z)

    # --- roofs --------------------------------------------------------------------------------------------------------------------

    def _roof_sides(self, x0, x1, y0, y1, z, rise, prof, flat):
        s = min(x1 - x0, y1 - y0) / 2
        rings = []
        for t, h in prof:
            i = t * s * flat
            rings.append(rect(x0 + i, x1 - i, y0 + i, y1 - i, z + rise * h))
        return rings

    def hip(self, x0, x1, y0, y1, z, rise, over=0.9, profile="straight", mat=ROOF, flat=1.0, finials=1, ribs=True, far=True, solid=True, lip=0.3):
        """A roof with four sides over a block; profile: see PROFILES. flat < 1: it stops there and leaves a flat top."""
        x0, x1, y0, y1 = x0 - over, x1 + over, y0 - over, y1 + over
        prof = PROFILES[profile]
        rings = self._roof_sides(x0, x1, y0, y1, z + lip, rise, prof, flat)
        verts, faces = [], []
        for side in range(4):
            q = len(verts)
            for ring in [rect(x0, x1, y0, y1, z)] + rings:
                verts += [ring[side], ring[(side + 1) % 4]]
            faces += [(q + 2 * i, q + 2 * i + 1, q + 2 * i + 3, q + 2 * i + 2) for i in range(len(rings))]
        if flat < 1:
            q = len(verts)
            verts += rings[-1]
            faces.append((q, q + 1, q + 2, q + 3))
        o = self.m.mesh(mat, verts, faces, smooth=42 if profile != "straight" else None)
        self.run(TRIM, rect(x0, x1, y0, y1, z), [(-over - 0.05, -0.02), (0.02, -0.02), (0.02, 0.14)])
        self.run(BRASS, rect(x0, x1, y0, y1, z), [(0.03, 0.12), (0.12, 0.12), (0.12, 0.3), (0, 0.3)], ao=False)
        top = rings[-1]
        if ribs:
            for c in range(4):
                line = [Vector(r[c]) for r in rings]
                d = Vector((-1 if c in (0, 3) else 1, -1 if c < 2 else 1, 0)).normalized()
                self.m.sweep(BRASS, [p + d * 0.02 for p in line], [(-0.17, -0.03), (0.17, -0.03), (0, 0.2)], up=d + Vector((0, 0, 0.6)), caps=False, ao=False)
            along = (0, 1) if (x1 - x0) >= (y1 - y0) else (1, 2)
            a, b = Vector(top[along[0]]), Vector(top[along[1]])
            if flat == 1 and (b - a).length > 0.5:
                self.m.sweep(BRASS, [a, b], [(-0.2, -0.05), (0.2, -0.05), (0, 0.25)], caps=False, ao=False)
        if finials and flat == 1:
            along = (0, 1) if (x1 - x0) >= (y1 - y0) else (1, 2)
            a, b = Vector(top[along[0]]), Vector(top[along[1]])
            for p in ([a, b] if (b - a).length > 2.5 else [(a + b) / 2]):
                self.finial(p, 0.34 * finials)
        if far:
            keep = prof if len(prof) < 4 else [prof[0], prof[2], prof[3], prof[-1]] if profile == "convex" else [prof[0], prof[2], prof[-1]]
            rr = self._roof_sides(x0, x1, y0, y1, z, rise + lip, keep, flat)
            v, f = [p for r in rr for p in r], []
            for i in range(len(rr) - 1):
                f += [(i * 4 + c, i * 4 + (c + 1) % 4, i * 4 + 4 + (c + 1) % 4, i * 4 + 4 + c) for c in range(4)]
            if flat < 1:
                f.append(tuple(range(len(v) - 4, len(v))))
            f.append((3, 2, 1, 0))
            self.far(v, f, mat)
        if solid:
            self.hip_solid(x0, x1, y0, y1, z + lip, rise, profile, flat)

    def hip_solid(self, x0, x1, y0, y1, z, rise, profile, flat):
        w, d = x1 - x0, y1 - y0
        s = min(w, d) / 2 * flat
        if profile != "straight":
            a, b, p, q = (0.4 * s, 0.66 * s, 0.32, 0.66) if profile == "bell" else (0.13 * s, 0.42 * s, 0.55, 0.88)
            self.solid(x0 + a, x1 - a, y0 + a, y1 - a, z - 0.4, z + rise * p)
            self.solid(x0 + b, x1 - b, y0 + b, y1 - b, z + rise * p, z + rise * q)
            return
        tilt, cx, cy = math.atan2(rise, s), (x0 + x1) / 2, (y0 + y1) / 2
        part = 0.72 if flat == 1 else 1.0
        run, long = s * part, math.hypot(s, rise) * part
        for yaw, half, wide in ((0, d / 2, w), (180, d / 2, w), (90, w / 2, d), (-90, w / 2, d)):
            size = wide - s * 2 * (0.62 if wide > 2 * s + 1 or True else 0.7)
            q = place((cx, cy, z), yaw) @ Matrix.Translation((0, -half + run / 2, rise * part / 2)) @ Matrix.Rotation(tilt, 4, "X") @ Matrix.Translation((0, 0, -0.4))
            self.m.solid_frame(q, (max(1.5, size), long, 0.8))
        i = s * (0.7 if flat == 1 else 1)
        self.solid(x0 + i, x1 - i, y0 + i, y1 - i, z, z + rise * (0.86 if flat == 1 else 1))

    def gable(self, x0, x1, y0, y1, z, rise, axis="y", over=0.8, mat=ROOF, front=None, back=None, far=True, solid=True, finial=True, wall=True):
        """A roof with two sides; axis: the way its ridge runs. front/back: openings in the gable walls (z above the eaves)."""
        if axis == "y":
            t, half, long, mid = Matrix.Identity(4), (x1 - x0) / 2, (y1 - y0), ((x0 + x1) / 2, y0)
        else:  # the gable `front` looks along +x
            t, half, long, mid = None, (y1 - y0) / 2, (x1 - x0), (x1, (y0 + y1) / 2)
        frame = place((*mid, z), 0 if axis == "y" else 90)
        k = rise / half
        o, e = over, 0.32
        lo, hi = -o * k, rise
        for s in (-1, 1):
            v = [(s * (half + o), -o, lo), (0, -o, hi), (0, long + o, hi), (s * (half + o), long + o, lo)]
            v += [(p[0], p[1], p[2] + e) for p in v]
            f = [(4, 5, 6, 7), (0, 3, 2, 1), (0, 4, 7, 3)] if s < 0 else [(4, 7, 6, 5), (0, 1, 2, 3), (0, 3, 7, 4)]
            q = self.m.mesh(mat, v, f)
            q.data.transform(frame)
            q = self.m.mesh(TRIM, v, [(0, 1, 5, 4), (3, 7, 6, 2)] if s < 0 else [(0, 4, 5, 1), (3, 2, 6, 7)])
            q.data.transform(frame)
            if far:
                q = self.far(v[4:] + v[:4], [(0, 1, 2, 3), (7, 6, 5, 4)] if s < 0 else [(0, 3, 2, 1), (4, 5, 6, 7)], mat)
                q.data.transform(frame)
            if solid:
                w = math.hypot(half + o, rise + o * k)
                c = frame @ Matrix.Translation((s * (half + o) / 2, long / 2, (lo + hi) / 2 + e)) @ Matrix.Rotation(s * math.atan(k), 4, "Y") @ Matrix.Translation((0, 0, -0.4))
                self.m.solid_frame(c, (w, long + 2 * o, 0.8))
        q = self.m.sweep(BRASS, [(0, -o - 0.05, hi + e), (0, long + o + 0.05, hi + e)], [(-0.22, -0.1), (0.22, -0.1), (0, 0.22)], ao=False)
        q.data.transform(frame)
        if finial:
            self.finial(frame @ Vector((0, -o, hi + e)), 0.3)
        if wall:
            tri = [(0.0, rise)]
            a, b = frame @ Vector((-half, 0, 0)), frame @ Vector((half, 0, 0))
            self.wall(a, b, z, z + rise, front or (), top=tri)
            a, b = frame @ Vector((half, long, 0)), frame @ Vector((-half, long, 0))
            self.wall(a, b, z, z + rise, back or (), top=tri)

    def barrel(self, x0, x1, y0, y1, z, rise=None, axis="y", over=0.5, n=8, ribs=4, mat=ROOF, solid=True):
        """A round vault, like the nave of the Institute. Its ends are closed by the caller (see `lunette`)."""
        if axis == "y":
            half, long, frame = (x1 - x0) / 2 + 0.3, (y1 - y0), place(((x0 + x1) / 2, y0, z))
        else:
            half, long, frame = (y1 - y0) / 2 + 0.3, (x1 - x0), place((x1, (y0 + y1) / 2, z), 90)
        rise = rise or half
        line = [(-half * math.cos(math.pi * i / n), rise * math.sin(math.pi * i / n)) for i in range(n + 1)]
        for model, step, far in ((self.m, 1, False), (self.f, 2, True)):
            p = line[::step]
            k = max(1, round(long / 5)) if not far else 1
            v = [(x, -over + (long + 2 * over) * j / k, h) for x, h in p for j in range(k + 1)]
            f = [(i * (k + 1) + j, i * (k + 1) + j + 1, (i + 1) * (k + 1) + j + 1, (i + 1) * (k + 1) + j) for i in range(len(p) - 1) for j in range(k)]
            f = [q[::-1] for q in f]
            o = model.mesh(paint(mat) if far else mat, v, f, smooth=60, **(dict(colour=HEX[mat]) if far else {}))
            o.data.transform(frame)
        for y in (-over, long):
            v = [(x * 0.99, y + d, h - 0.05) for x, h in line for d in (0, over)]
            o = self.m.mesh(TRIM, v, [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(n)], smooth=60)
            o.data.transform(frame)
        for i in range(ribs + 1):
            y = -over + (long + 2 * over) * i / ribs
            end = i in (0, ribs)
            t = 0.42 if end else 0.17
            o = self._hoop(TRIM if end else BRASS, half, rise, y, t, 0.32 if end else 0.17, n)
            o.data.transform(frame)
        if solid:
            for a, b in ((0, 0.25), (0.25, 0.75), (0.75, 1)):
                (xa, ha), (xb, hb) = ((-half * math.cos(math.pi * q), rise * math.sin(math.pi * q)) for q in (a, b))
                if a == 0.25:
                    ha = hb = rise * 0.94
                c = frame @ Matrix.Translation(((xa + xb) / 2, long / 2, (ha + hb) / 2)) @ Matrix.Rotation(-math.atan2(hb - ha, xb - xa), 4, "Y") @ Matrix.Translation((0, 0, -0.35))
                self.m.solid_frame(c, (math.hypot(xb - xa, hb - ha), long + 2 * over, 0.8))

    def _hoop(self, mat, half, rise, y, t, out, n):
        v, f = [], []
        for i in range(n + 1):
            c, s = -math.cos(math.pi * i / n), math.sin(math.pi * i / n)
            for o, dy in ((-0.05, -t), (out, -t), (out, t), (-0.05, t)):
                v.append((c * (half + o), y + dy, s * (rise + o)))
            if i:
                f += [((i - 1) * 4 + q, i * 4 + q, i * 4 + (q + 1) % 4, (i - 1) * 4 + (q + 1) % 4) for q in range(4 if mat == TRIM else 3)]
        return self.m.mesh(mat, v, f, smooth=30, ao=mat == TRIM)

    def dome(self, x, y, z, r, rise=None, drum=0.0, ribs=8, rings=5, segments=16, mat=ROOF, half=None, finial=True, far=True, solid=True, stone=None):
        """A ribbed dome on a round drum. half: only its half towards this yaw (0: the front)."""
        m, rise = self.m, rise or r
        arc = (0, 360) if half is None else (180 + half, 360 + half)
        at = (x, y, z)
        if drum:
            m.lathe(stone or "IvoryStone", [(r * 0.98, 0), (r * 0.98, drum)], at, segments, arc, smooth=50)
        m.lathe(TRIM, [(r * 0.98, drum - 0.25), (r * 1.0 + 0.35, drum), (r * 1.0 + 0.35, drum + 0.3), (r, drum + 0.34)], at, segments, arc, smooth=30)
        base = drum + 0.3
        line = [(r * math.cos(i / rings * math.pi / 2), base + rise * math.sin(i / rings * math.pi / 2)) for i in range(rings + 1)]
        line[-1] = (0, line[-1][1])
        m.lathe(mat, line, at, segments, arc, smooth=80)
        n = ribs if half is None else ribs // 2 + 1
        for i in range(n):
            a = math.radians(arc[0]) + 2 * math.pi * i / ribs
            c, s = math.cos(a), math.sin(a)
            t = max(0.1, r * 0.03)
            m.sweep(BRASS, [(x + c * q, y + s * q, z + h) for q, h in line[:-1]] + [(x + c * 0.2, y + s * 0.2, z + line[-1][1])], [(-t, -0.04), (t, -0.04), (0, t * 1.7)], up=(c, s, 0.4), caps=False, ao=False)
        if finial:
            self.finial((x, y, z + base + rise), max(0.3, r * 0.1))
        if far:
            k = 8 if r > 2.7 else 6
            if drum:
                self.f.lathe("Paint", [(r, 0), (r, drum)], at, k, arc, smooth=50, colour=HEX.get(stone or "IvoryStone"))
            self.f.lathe(paint(mat), [(r + 0.2, drum), (r * 0.8, base + rise * 0.62), (0, base + rise)], at, k, arc, smooth=70, colour=HEX[mat])
        if solid and half is None:
            q = r * 0.84
            self.solid(x - q, x + q, y - q, y + q, z, z + base + rise * 0.42)
            q = r * 0.55
            self.solid(x - q, x + q, y - q, y + q, z + base + rise * 0.42, z + base + rise * 0.86)

    def spire(self, x, y, z, r, rise, sides=8, mat=ROOF, flare=True, ribs=True, finial=True, far=True, solid=True):
        """The pointed cap of a turret; r: to its corners."""
        off = -90 - 180 / sides
        line = [(r * 0.9, -0.02), (r, 0), (r, 0.25)] + ([(r * 0.74, rise * 0.2), (r * 0.42, rise * 0.52)] if flare else []) + [(0, rise)]
        self.m.lathe(mat, line, (x, y, z), sides, (off, off + 360), smooth=28)
        if ribs:
            for i in range(sides):
                a = math.radians(off + 360 * i / sides)
                c, s = math.cos(a), math.sin(a)
                self.m.sweep(BRASS, [(x + c * q, y + s * q, z + h) for q, h in line[2:]], [(-0.09, -0.03), (0.09, -0.03), (0, 0.16)], up=(c, s, 0.3), caps=False, ao=False)
        if finial:
            self.finial((x, y, z + rise - 0.1), max(0.26, r * 0.1))
        if far:
            self.f.lathe(paint(mat), ([(0, 0)] if r > 3 else []) + [(r, 0)] + ([(r * 0.62, rise * 0.32)] if flare else []) + [(0, rise)], (x, y, z), min(sides, 8), (off, off + 360), smooth=30, colour=HEX[mat])
        if solid:
            q = r * 0.66
            self.solid(x - q, x + q, y - q, y + q, z, z + rise * 0.3)

    def finial(self, at, q=0.3, far=True):
        self.m.lathe(BRASS, [(q * 1.5, -q * 0.3), (q * 0.5, q * 0.9), (q * 0.45, q * 1.5), (q * 1.15, q * 2.4), (q * 0.4, q * 3.5), (0, q * 6.5)], at, 6, smooth=60, ao=False)
        if far and q > 0.28:
            self.f.lathe("Paint", [(q * 1.1, 0), (0, q * 6.3)], at, 3, colour=HEX[BRASS], ao=False)["prio"] = 2

    def tower(self, x, y, r, z0, z1, ops=None, sides=8, mat=None, grid=3.7, skip=(), far=True, solid=True):
        """A tower with `sides` flat faces; ops: {number of the face from the front, to the right: openings}."""
        p = ngon(x, y, r, sides)
        for i in range(sides):
            if i not in skip:
                self.wall(p[i], p[(i + 1) % sides], z0, z1, (ops or {}).get(i, ()), mat, grid, far=far)
        if solid:
            q = r * 0.8
            self.solid(x - q, x + q, y - q, y + q, z0, z1)
        return p

    # --- columns, stairs, garden --------------------------------------------------------------------------------------------------

    def pillar(self, x, y, z0, z1, r=0.55, sides=8, stone="IvoryStone", brass=True, far=True):
        m, h = self.m, z1 - z0
        m.box(TRIM, (x, y, z0 + 0.25), (r * 2.7, r * 2.7, 0.5), skip="d")
        m.lathe(stone, [(r * 1.25, 0.5), (r * 1.25, 0.75), (r, 0.95), (r * 0.86, h - 1.0), (r * 1.35, h - 0.45)], (x, y, z0), sides, smooth=50)
        m.box(TRIM, (x, y, z1 - 0.22), (r * 2.9, r * 2.9, 0.46))
        if brass:
            m.lathe(BRASS, [(r * 0.86, h - 1.4), (r * 1.06, h - 1.32), (r * 1.06, h - 1.12), (r * 0.86, h - 1.04)], (x, y, z0), sides, smooth=50, ao=False)
        if far:
            self.f.box("Paint", (x, y, (z0 + z1) / 2), (r * 1.7, r * 1.7, h), skip="td", colour=HEX[stone])

    def steps(self, x, y, z, width, rise, run, n, yaw=0, cheek=0.0, stone="WhiteAshlar", under=True, far=True):
        """A flight that climbs away from (x, y, z) towards its back (+y before yaw). cheek: height of a low wall at both sides."""
        a, b = len(self.m.objects), len(self.f.objects)
        for i in range(n):
            self.m.box(stone, (0, run * (i + 0.5) / n + 0.04, rise * (i + 0.5) / n), (width, run / n + 0.08, rise / n), skip="db")
        w = width / 2
        if under:
            self.m.mesh(self.p, [(-w, 0, 0), (-w, run, 0), (-w, run, rise), (w, 0, 0), (w, run, 0), (w, run, rise)], [(0, 2, 1), (3, 4, 5)])
        if cheek:
            for s in (-1, 1):
                t = s * w
                self.prism(TRIM, [(0, 0), (0, cheek), (-run, rise + cheek), (-run, rise)], t - 0.25, t + 0.25)
        if far:
            self.far([(-w, 0, 0), (w, 0, 0), (w, run, rise), (-w, run, rise), (-w, run, 0), (w, run, 0)], [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2)], stone)
        t = place((x, y, z), yaw)
        for o in self.m.objects[a:] + self.f.objects[b:]:
            o.data.transform(t)

    def stair_wall(self, x0, x1, y0, y1, y2, z0, z1, rail=2.0, mat=None):
        """The wall beside a flight that climbs from (y0, z0) to (y1, z1) and goes on level to y2."""
        mid, l, high = (y0 + y2) / 2, (y2 - y0) / 2, z1 - z0 + rail
        a, b = [(l, high), (y1 - mid, high), (-l, rail)], [(l, rail), (mid - y1, high), (-l, high)]
        self.wall((x1, y0), (x1, y2), z0, z0 + high, (), mat, top=a)
        self.wall((x0, y2), (x0, y0), z0, z0 + high, (), mat, top=b)
        self.wall((x0, y0), (x1, y0), z0, z0 + rail, (), mat, far=False)
        self.wall((x1, y2), (x0, y2), z0, z0 + high, (), mat, far=False)
        self.prism(TRIM, [(-y0 + 0.1, rail), (-y0 + 0.1, rail + 0.3), (-y1, high + 0.3), (-y2, high + 0.3), (-y2, high), (-y1, high)], x0 - 0.1, x1 + 0.1, Matrix.Translation((0, 0, z0)))

    def ramp_solid(self, x, y, z, width, rise, run, yaw=0):
        c = place((x, y, z), yaw) @ Matrix.Translation((0, run / 2, rise / 2)) @ Matrix.Rotation(math.atan2(rise, run), 4, "X") @ Matrix.Translation((0, 0, -0.3))
        self.m.solid_frame(c, (width, math.hypot(rise, run), 0.8))

    def lump(self, at, radii, flowers=None):
        """A green lump of the far model."""
        leaf, top = mixed(DEEP[0], DEEP[3], 0.5), mixed(DEEP[0], flowers[0], 0.8) if flowers else FRESH[1]
        x, y, z = at
        r = radii
        v = [(x, y, z + r[2]), (x + r[0], y, z), (x, y + r[1], z), (x - r[0], y, z), (x, y - r[1], z)]
        o = self.f.mesh("Paint", v, [(1, 2, 0), (2, 3, 0), (3, 4, 0), (4, 1, 0)], ao=False, smooth=180)
        self.f.tint(o, lambda p: top if p.z > z + r[2] * 0.5 else leaf)
        o["prio"] = 1 + r[0] * r[1] * r[2]

    def green(self, at, radii, count=16, size=0.9, flowers=None, palette=None, far=False, blossom=0.45):
        """A bush: sprays of leaves around a small dark core, with blossom."""
        at, s = Vector(at), self._seed()
        pal = palette or (FRESH if s % 2 else DEEP)
        o = self.m.ball("Paint", at, 1, 6, 4, tuple(v * 0.72 for v in radii), ao=False)
        c = tuple(v * 0.45 for v in rgb(pal[1]))
        self.m.tint(o, lambda p: c)
        crown(self.m, at, radii, count, size, pal, 0, s, list(flowers) if flowers else None, blossom)
        if far:
            self.lump(at, (radii[0] * 1.25, radii[1] * 1.25, radii[2] * 1.2), flowers)

    def trough(self, x, y, z, wide, deep, high, flowers=None, hang=0, mat="IvoryStone", yaw=0, far=False, count=None, tall=0.75):
        """A stone trough with flowers; hang: how far green falls over its front."""
        first = len(self.m.objects)
        m = self.m
        m.box(mat, (0, 0, high / 2), (wide, deep, high), skip="t" if hang else "td")
        m.box(TRIM, (0, 0, high - 0.12), (wide + 0.3, deep + 0.3, 0.26))
        long, n = max(wide, deep), max(1, round(max(wide, deep) / 2.6))
        for i in range(n):
            t = ((i + 0.5) / n - 0.5) * long
            at = (t, 0, high + 0.35) if wide >= deep else (0, t, high + 0.35)
            r = (long / n * 0.58, max(0.6, deep * 0.55), tall) if wide >= deep else (max(0.6, wide * 0.55), long / n * 0.58, tall)
            self.green(at, r, count or 13, 0.8, flowers or self.flowers)
        if hang:
            self.hang((-wide / 2, -deep / 2 - 0.1, high), (wide / 2, -deep / 2 - 0.1, high), hang, flowers or self.flowers)
        for o in m.objects[first:]:
            o.data.transform(place((x, y, z), yaw))
        if far:
            c, s = abs(math.cos(math.radians(yaw))), abs(math.sin(math.radians(yaw)))
            self.lump((x, y, z + high + 0.3), ((wide * c + deep * s) * 0.55, (wide * s + deep * c) * 0.55, 1.1), flowers or self.flowers)

    def flowerbox(self, at, wide, flowers):
        first, m = len(self.m.objects), self.m
        m.box("Paint", (0, -0.5, -0.42), (wide, 0.85, 0.8), skip="b", colour=WOOD_DARK)
        m.box(BRASS, (0, -0.95, -0.25), (wide + 0.05, 0.06, 0.12), skip="btdlr", ao=False)
        s = self._seed()
        crown(m, (0, -0.55, 0.15), (wide * 0.52, 0.55, 0.5), 12, 0.7, FRESH if s % 2 else DEEP, 0, s, list(flowers), 0.42)
        self.hang((-wide / 2, -1.0, 0.1), (wide / 2, -1.0, 0.1), 1.1, flowers, 0.9)
        for o in m.objects[first:]:
            o.data.transform(at)

    def hang(self, a, b, drop=3.0, flowers=None, wide=1.6, yaw=0, off=0.15, every=1.9, bloom=0.8, far=False):
        """Green with blossom that falls over an edge, seen from the side `yaw` looks to."""
        rnd = random.Random(self._seed())
        a, b = Vector(a), Vector(b)
        n = max(1, round((b - a).length / every))
        r, f = Vector((*turn(1, 0, yaw), 0)), Vector((*turn(0, -1, yaw), 0))
        cards = []
        for i in range(n):
            p = a.lerp(b, (i + 0.5) / n) + r * rnd.uniform(-0.4, 0.4)
            for layer in range(2):
                l = drop * rnd.uniform(0.6, 1.15) * (1 if layer == 0 else 0.62)
                h = wide * (0.62 if layer == 0 else 0.5)
                col = DEEP[rnd.randrange(4)] if layer == 0 else FRESH[rnd.randrange(4)]
                cards.append((1, p + f * (off + layer * 0.3) + Vector((0, 0, 0.35 - l / 2)), r, (0, 0, 1), h, l / 2, f + Vector((0, 0, 0.45)), col, 0.74, 0.96, 0.02, 1))
            if flowers:
                for _ in range(4 if rnd.random() < bloom else 2):
                    s = rnd.uniform(0.38, 0.62)
                    cards.append((3, p + f * (off + 0.55) + r * rnd.uniform(-0.7, 0.7) + Vector((0, 0, rnd.uniform(-drop * 0.55, 0.3))), r, (0, 0, 1), s, s, f + Vector((0, 0, 0.3)), flowers[rnd.randrange(len(flowers))], 0.86, 1))
        self.m.cards(cards)
        if far:
            z, leaf, blossom = Vector((0, 0, drop * 0.8)), FRESH[3], mixed(DEEP[0], (flowers or FRESH)[0], 0.75)
            v = [a + f * 0.3 - z, b + f * 0.3 - z, b + f * 0.4, a + f * 0.4]
            o = self.f.mesh("Paint", v, [(0, 1, 2, 3)], ao=False)
            self.f.tint(o, lambda p: blossom if min((p - v[0]).length, (p - v[2]).length) < 0.05 else leaf)

    def climb(self, x, y, yaw, line, width=1.6, flowers=None, density=3.0, size=1.0, far=True, bloom=0.55):
        """Bougainvillea that runs over a wall: line [(u, z), ...] in the frame of the wall at (x, y)."""
        rnd = random.Random(self._seed())
        frame = place((x, y, 0), yaw)
        r, f = Vector((*turn(1, 0, yaw), 0)), Vector((*turn(0, -1, yaw), 0))
        flowers, cards = flowers or self.flowers, []
        for (u0, z0), (u1, z1) in zip(line, line[1:]):
            l = math.hypot(u1 - u0, z1 - z0)
            for i in range(max(1, round(l * density))):
                t = rnd.random()
                g, w = rnd.uniform(0, 6.283), width * math.sqrt(rnd.random())
                u, z = u0 + (u1 - u0) * t + math.cos(g) * w, z0 + (z1 - z0) * t + math.sin(g) * w * 0.8
                deep = 0.25 + 0.55 * (1 - w / width) + rnd.uniform(0, 0.15)
                tilt = (f + r * rnd.uniform(-0.45, 0.45) + Vector((0, 0, rnd.uniform(-0.2, 0.5)))).normalized()
                a = tilt.cross(Vector((0, 0, 1))).normalized() * -1
                a.rotate(Matrix.Rotation(rnd.uniform(-1.2, 1.2), 3, tilt))
                s = size * rnd.uniform(0.8, 1.25)
                at = frame @ Vector((u, -deep, z))
                light = f + Vector((0, 0, 0.5))
                if rnd.random() < bloom:
                    q = s * 0.52
                    cards.append((3, at + f * 0.2, a, tilt.cross(a), q, q, light, flowers[rnd.randrange(len(flowers))], 0.84, 1))
                else:
                    cards.append((0, at, a, tilt.cross(a), s, s, light, (DEEP + FRESH)[rnd.randrange(8)], 0.72, 0.96))
        # behind: quieter sprays that close the holes
        self.m.cards(cards)
        if far:
            green, blossom = mixed(DEEP[0], FRESH[0], 0.4), mixed(DEEP[0], flowers[0], 0.35 + bloom * 0.6)
            for (u0, z0), (u1, z1) in zip(line, line[1:]):
                d = Vector((u1 - u0, z1 - z0)).normalized()
                n = Vector((-d.y, d.x)) * width * 0.75
                v = [frame @ Vector((p[0], -0.3, p[1])) for p in ((u0 - n.x, z0 - n.y), (u0 + n.x, z0 + n.y), (u1 + n.x, z1 + n.y), (u1 - n.x, z1 - n.y))]
                e = (Vector(v[1]) - Vector(v[0])).cross(Vector(v[2]) - Vector(v[0])).dot(f)
                o = self.f.mesh("Paint", v, [(0, 1, 2, 3) if e > 0 else (0, 3, 2, 1)], ao=False)
                self.f.tint(o, lambda p: blossom if min((p - v[1]).length, (p - v[3]).length) < 0.05 else green)

    def cypress(self, x, y, z, high=9.0, wide=1.25, pot=True, count=34, far=True):
        base = 1.7 if pot else 0
        if pot:
            self.m.lathe("IvoryStone", [(0.75, 0), (0.7, 0.2), (1.0, 1.5), (1.15, 1.55), (1.15, 1.75), (0.9, 1.75), (0, 1.6)], (x, y, z), 8, smooth=40)
        s = self._seed()
        first = len(self.m.objects)
        cypress(self.m, (x, y, z + base * 0.75), high, wide, s, count)
        for o in self.m.objects[first:]:
            if o["gt_mat"] == "WoodDark":  # no draw call of its own
                o["gt_mat"], o["gt_hex"] = "Paint", WOOD_DARK
        if far:
            o = self.f.lathe("Paint", [(wide * 0.95, high * 0.12), (wide * 0.9, high * 0.42), (0, high)], (x, y, z + base * 0.7), 5, smooth=60, ao=False)
            self.f.tint(o, lambda p: tuple(v * (0.62 + 0.3 * (p.z - z) / high) for v in rgb(CYPRESS[1])))
            if pot:
                self.f.box("Paint", (x, y, z + 0.85), (1.7, 1.7, 1.7), skip="td", colour=HEX["IvoryStone"])["prio"] = 0

    def pergola(self, x0, x1, y0, y1, z, high=7.0, posts=2, rafters=6, stone=True, flowers=None, green=True, far=True, axis="x"):
        """A garden roof of beams with climbing blossom. The beams run along `axis`."""
        m, n = self.m, posts
        ys = (y0 + 0.4, y1 - 0.4)
        for y in ys:
            for i in range(n):
                x = x0 + 0.5 + (x1 - x0 - 1) * i / max(1, n - 1)
                if stone:
                    self.shaft("IvoryStone", (x, y, z + high / 2), (0.62, 0.62, high), 0, "td")
                    m.box(TRIM, (x, y, z + high - 0.15), (0.95, 0.95, 0.32))
                else:
                    m.box("Paint", (x, y, z + high / 2), (0.45, 0.45, high), skip="td", colour=WOOD)
                if far and i in (0, n - 1):
                    o = self.f.lathe("Paint", [(0.42, 0), (0.42, high)], (x, y, z), 3, colour=HEX["IvoryStone"] if stone else WOOD)
                    if y > y0 + 1:
                        o["prio"] = 2.5
            m.box("Paint", ((x0 + x1) / 2, y, z + high + 0.25), (x1 - x0 + 1.2, 0.42, 0.5), colour=WOOD)
        for i in range(rafters):
            x = x0 + (x1 - x0) * (i + 0.5) / rafters
            m.box("Paint", (x, (y0 + y1) / 2, z + high + 0.65), (0.3, y1 - y0 + 1.6, 0.36), colour=WOOD)
        if green:
            rnd, cards, fl = random.Random(self._seed()), [], flowers or self.flowers
            area = (x1 - x0) * (y1 - y0)
            for _ in range(round(area * 0.75)):
                p = Vector((rnd.uniform(x0, x1), rnd.uniform(y0 - 0.5, y1 + 0.5), z + high + rnd.uniform(0.85, 1.25)))
                g = rnd.uniform(0, 6.283)
                q = Vector((math.cos(g), math.sin(g), rnd.uniform(-0.35, 0.35))).normalized()
                up = Vector((rnd.uniform(-0.4, 0.4), rnd.uniform(-0.4, 0.4), 1)).normalized().cross(q)
                bloom = rnd.random() < 0.35
                s = rnd.uniform(0.9, 1.35) * (0.62 if bloom else 1)
                cards.append((3 if bloom else 0, p + Vector((0, 0, 0.25 if bloom else 0)), q, up, s, s, (0, -0.2, 1), (fl if bloom else DEEP + FRESH)[rnd.randrange(len(fl) if bloom else 8)], 0.8, 0.98))
            m.cards(cards)
            self.hang((x0, y0 - 0.5, z + high + 0.7), (x1, y0 - 0.5, z + high + 0.7), 2.2, fl)
        if far:
            leaf, blossom = (FRESH[3], mixed(DEEP[0], (flowers or self.flowers)[0], 0.7)) if green else (WOOD, WOOD)
            o = self.f.box("Paint", ((x0 + x1) / 2, (y0 + y1) / 2, z + high + 0.5), (x1 - x0 + 0.8, y1 - y0 + 1, 1.1), ao=False)
            self.f.tint(o, lambda p: blossom if (p.x > (x0 + x1) / 2) == (p.y > (y0 + y1) / 2) else leaf)

    # --- shops --------------------------------------------------------------------------------------------------------------------

    def canopy(self, x, y, z, wide, out=3.0, drop=1.5, yaw=0, colours=("#2c8088", "#f4ecd8"), stripes=None, far=True, solid=False):
        """A striped awning (in Paint: no draw call of its own); z: its upper edge on the wall."""
        m, w = self.m, wide / 2
        n = stripes or max(5, round(wide / 1.05)) | 1
        verts, faces, tones = [], [], []
        for i in range(n):
            a, b, c = -w + wide * i / n, -w + wide * (i + 1) / n, colours[i % 2]
            q, lip = len(verts), 0.72
            verts += [(a, 0, 0), (b, 0, 0), (b, -out, -drop), (a, -out, -drop), (b, -out - 0.05, -drop - lip * 0.5), ((a + b) / 2, -out - 0.05, -drop - lip), (a, -out - 0.05, -drop - lip * 0.5)]
            faces += [(q + 3, q + 2, q + 1, q), (q + 3, q + 6, q + 5, q + 4, q + 2)]
            tones += [rgb(c)] * 7
            q = len(verts)
            verts += [(a, 0, -0.06), (b, 0, -0.06), (b, -out, -drop - 0.06), (a, -out, -drop - 0.06), (b, -out, -drop - lip * 0.5), ((a + b) / 2, -out, -drop - lip), (a, -out, -drop - lip * 0.5)]
            faces += [(q, q + 1, q + 2, q + 3), (q + 2, q + 4, q + 5, q + 6, q + 3)]
            tones += [tuple(v * 0.62 for v in rgb(c))] * 7
        at = place((x, y, z), yaw)
        o = m.mesh("Paint", verts, faces, ao=False)
        it = iter(tones)
        m.tint(o, lambda p: next(it))
        o.data.transform(at)
        for o in (m.cylinder(BRASS, (-w - 0.1, -out, -drop), (w + 0.1, -out, -drop), 0.1, sides=4, ao=False), *(m.cylinder(BRASS, (s * (w - 0.15), 0, -drop - 0.9), (s * (w - 0.15), -out, -drop - 0.1), 0.08, sides=4, caps=False, ao=False) for s in (-1, 1))):
            o.data.transform(at)
        if far:
            for i, (a, b) in enumerate(((-w, -w / 3), (-w / 3, w / 3), (w / 3, w))):
                o = self.far([(a, 0, 0), (b, 0, 0), (b, -out, -drop), (a, -out, -drop), (b, -out, -drop - 0.6), (a, -out, -drop - 0.6)], [(3, 2, 1, 0), (0, 1, 2, 3), (5, 4, 2, 3)], mixed(colours[0], colours[1], 0.25) if i % 2 == 0 else mixed(colours[0], colours[1], 0.8), ao=False)
                o.data.transform(at)

    def shop(self, x, half, goods, middle=0.0, spring=6.6, deep=4.2, kind="segment", awn=True, sign=None, out=3.0, counter=True, y=0.0, z=0.0, side=1, colours=None):
        """A shop in the front wall: draws what stands in its recess and in front of it and returns the opening to cut.
        x: its middle, `middle`: the middle of the wall it is cut in."""
        m, top = self.m, spring + half * 0.35
        lamp = Vector((x, y + 1.4, z + top - 1.4))
        glow = lambda co: tuple(max(0.2, v * min(1, 1.12 - 0.062 * (co - lamp).length)) for v in (1.0, 0.86, 0.66))
        for o in self.room(x - half - 0.35, x + half + 0.35, y + 0.02, y + deep, z, z + top + 0.3):
            o["gt_ao"] = 0
            m.tint(o, glow)
        o = m.box("Paint", (x, y + deep - 0.5, z + 2.1), (half * 2 - 0.6, 0.8, 0.2), skip="b", colour=WOOD_DARK, ao=False)
        for h in (3.9, 5.6):
            m.box("Paint", (x, y + deep - 0.5, z + h), (half * 2 - 0.6, 0.85, 0.16), skip="b", colour=WOOD, ao=False)
        if counter:
            w = half * 2 - 0.7
            m.box("Paint", (x, y + 0.35, z + 1.35), (w, 1.5, 2.7), skip="d", colour=WOOD)
            m.box("Paint", (x, y + 0.3, z + 2.8), (w + 0.3, 1.9, 0.22), colour="#b98a56")
            k = max(2, round(w / 2))
            for i in range(k):
                m.box("Paint", (x - w / 2 + w * (i + 0.5) / k, y - 0.42, z + 1.35), (w / k - 0.35, 0.1, 1.9), skip="b", colour="#2b7279" if i % 2 == 0 else "#a97a48")
        m.lathe("LampLit", [(0, -0.35), (0.34, -0.1), (0.34, 0.25), (0, 0.5)], (x, y + 1.4, z + top - 1.4), 6, smooth=60, ao=False)
        m.cylinder(BRASS, (x, y + 1.4, z + top - 0.9), (x, y + 1.4, z + top + 0.3), 0.05, sides=3, caps=False, ao=False)
        GOODS[goods](self, x, y, z, half, deep)
        if awn:
            self.canopy(x, y - 0.1, z + top + 1.35, half * 2 + 1.7, out, 1.6, **(dict(colours=colours) if colours else {}))
        if sign:
            self.sign(x + side * (half + 1.6), y, z + top + 0.9, sign)
        return hole(x - middle, z, half, spring, kind, deep=0.8, dark="#8a7355", hood=None if awn else "key")

    def sign(self, x, y, z, what, yaw=0):
        """A small hanging sign: no letters, a picture of the trade in brass on teal."""
        m, first = self.m, len(self.m.objects)
        m.cylinder(BRASS, (0, 0, 0), (0, -2.5, 0.1), 0.09, sides=4, ao=False)
        m.cylinder(BRASS, (0, 0, -1.1), (0, -1.3, 0.05), 0.06, sides=4, caps=False, ao=False)
        for y1 in (-0.95, -2.05):
            m.cylinder(BRASS, (0, y1, 0.05), (0, y1, -0.5), 0.04, sides=3, caps=False, ao=False)
        m.lathe(BRASS, [(0, -0.09), (0.98, -0.09), (0.98, 0.09), (0, 0.09)], (0, -1.5, -1.3), 10, axis=(1, 0, 0), ao=False, smooth=20)
        m.lathe("Paint", [(0, -0.12), (0.84, -0.12), (0.84, 0.12), (0, 0.12)], (0, -1.5, -1.3), 10, axis=(1, 0, 0), ao=False, colour=TEAL, smooth=20)
        shapes = {"fruit": [[(math.cos(a / 8 * 6.283) * 0.4, math.sin(a / 8 * 6.283) * 0.4 - 0.05) for a in range(8)], [(0, 0.3), (0.35, 0.6), (0.1, 0.62)]],
                  "flower": [[(math.cos(a / 5 * 6.283 + q) * (0.55 if q == 0 else 0.2), math.sin(a / 5 * 6.283 + q) * (0.55 if q == 0 else 0.2)) for a in range(5) for q in (0, 0.628)]],
                  "cup": [[(-0.4, 0.3), (-0.3, -0.35), (0.3, -0.35), (0.4, 0.3)], [(0.4, 0.2), (0.62, 0.15), (0.55, -0.15), (0.36, -0.15)]],
                  "pot": [[(-0.2, 0.5), (-0.14, 0.25), (-0.42, 0), (-0.25, -0.5), (0.25, -0.5), (0.42, 0), (0.14, 0.25), (0.2, 0.5)]],
                  "book": [[(-0.55, 0.3), (-0.55, -0.35), (0, -0.2), (0, 0.42)], [(0.06, 0.42), (0.06, -0.2), (0.55, -0.35), (0.55, 0.3)]],
                  "cloth": [[(-0.5, 0.35), (-0.5, -0.05), (0.5, -0.05), (0.5, 0.35)], [(-0.2, -0.05), (-0.2, -0.5), (0.35, -0.5), (0.35, -0.05)]],
                  "star": [[(math.cos(a / 8 * 6.283) * (0.62 if a % 2 == 0 else 0.2), math.sin(a / 8 * 6.283) * (0.62 if a % 2 == 0 else 0.2)) for a in range(8)]],
                  "flask": [[(-0.13, 0.55), (-0.13, 0.1), (-0.45, -0.45), (0.45, -0.45), (0.13, 0.1), (0.13, 0.55)]]}
        for poly in shapes[what]:
            for s in (-1, 1):
                v = [(s * 0.17, -1.5 + (a if s > 0 else -a), -1.3 + b) for a, b in poly]
                area = sum(poly[i][0] * poly[(i + 1) % len(poly)][1] - poly[(i + 1) % len(poly)][0] * poly[i][1] for i in range(len(poly)))
                m.mesh("Paint", v, [tuple(range(len(v))) if area > 0 else tuple(range(len(v)))[::-1]], ao=False, colour="#f1d58c")
        for o in m.objects[first:]:
            o.data.transform(place((x, y, z), yaw))

    def banner(self, x, y, z, wide=2.6, high=7.5, yaw=0, off=0.55, far=True):
        """A teal banner with a golden hem and the orbit of the city, light enough for a house."""
        m, w, first = self.m, wide / 2, len(self.m.objects)
        for mat, i, d in ((BRASS, 0, 0.0), ("Paint", 0.17, -0.05)):
            v = [(-w + i, -off + d, 0), (-w + i, -off + d - 0.12, -high * 0.45), (-w + i, -off + d, -high * 0.86 + i * 0.3), (0, -off + d, -high + i * 1.4), (w - i, -off + d, -high * 0.86 + i * 0.3), (w - i, -off + d - 0.12, -high * 0.45), (w - i, -off + d, 0)]
            o = m.mesh(mat, v, [(0, 1, 5, 6), (1, 2, 4, 5), (2, 3, 4)], ao=False)
            if mat == "Paint":
                a, b = rgb(TEAL_DARK), rgb("#26808a")
                m.tint(o, lambda p: tuple(a[q] + (b[q] - a[q]) * max(0, 1 + p.z / high) for q in range(3)))
            else:
                m.mesh(mat, v, [(6, 5, 1, 0), (5, 4, 2, 1), (4, 3, 2)], ao=False)
        self.orbit((0, -off - 0.24, -high * 0.42), w * 0.62)
        m.cylinder(BRASS, (-w - 0.45, -off, 0.08), (w + 0.45, -off, 0.08), 0.13, sides=6, ao=False)
        for s in (-1, 1):
            m.cylinder(BRASS, (s * w * 0.7, 0, 0.08), (s * w * 0.7, -off, 0.08), 0.1, sides=4, caps=False, ao=False)
        for o in m.objects[first:]:
            o.data.transform(place((x, y, z), yaw))
        if far:
            t = place((x, y, z), yaw)
            o = self.far([t @ Vector(p) for p in ((-w, -off, 0), (-w, -off, -high * 0.86), (0, -off, -high), (w, -off, -high * 0.86), (w, -off, 0))], [(0, 1, 2, 3, 4)], "#23737b", ao=False)

    def orbit(self, at, r, yaw=0, thick=0.09):
        """The sign of the city in few triangles: a ball, a hoop and two crossed orbits, upright."""
        m, first = self.m, len(self.m.objects)
        m.ball(BRASS, (0, 0, 0), r * 0.26, 8, 5, (1, 0.6, 1), ao=False)
        for turn_, squash, n in ((0, 1, 16), (35, 0.42, 16), (-50, 0.42, 16)):
            k, v, f = r * (1 if squash == 1 else 0.93), [], []
            for i in range(n):
                a = 2 * math.pi * i / n
                for o, d in ((-thick, 0.03), (0, -0.07), (thick, 0.03)):
                    v.append(((k + o * r) * math.cos(a), d, (k + o * r) * math.sin(a) * squash))
                j = (i + 1) % n
                f += [(i * 3, i * 3 + 1, j * 3 + 1, j * 3), (i * 3 + 1, i * 3 + 2, j * 3 + 2, j * 3 + 1)]
            o = m.mesh(BRASS, v, f, ao=False)
            o.data.transform(Matrix.Rotation(math.radians(turn_), 4, "Y"))
        for o in m.objects[first:]:
            o.data.transform(place(at, yaw))

    # --- larger parts that several houses use -----------------------------------------------------------------------------------

    def path(self, x0, x1, y0, y1, z, sides):
        """The line along some sides of a block (letters of f r b l, next to each other), counter-clockwise; and whether it is closed."""
        c = {"f": ((x0, y0, z), (x1, y0, z)), "r": ((x1, y0, z), (x1, y1, z)), "b": ((x1, y1, z), (x0, y1, z)), "l": ((x0, y1, z), (x0, y0, z))}
        if len(sides) == 4:
            return [c[s][0] for s in "frbl"], True
        order = "frbl"
        first = next(i for i in range(4) if order[i] in sides and order[i - 1] not in sides)
        way = [order[(first + i) % 4] for i in range(len(sides))]
        return [c[way[0]][0]] + [c[s][1] for s in way], False

    def terrace(self, x0, x1, y0, y1, z, sides="frbl", high=2.4, kind="wall", solids=None, floor="WhiteAshlar", mat=None, **k):
        """A floor for people: deck, parapet or rail along `sides`, and the low boxes that hold a player back."""
        self.deck(x0, x1, y0, y1, z, floor)
        if sides:
            p, closed = self.path(x0, x1, y0, y1, z, sides)
            if kind == "wall":
                self.parapet(p, high, closed, mat=mat, **k)
            else:
                e = 0.4
                p, closed = self.path(x0 + e, x1 - e, y0 + e, y1 - e, z, sides)
                self.rail(p, high, closed, style=kind, **k)
            self.edge_solids(x0, x1, y0, y1, z, high, sides if solids is None else solids)

    def belt(self, x0, x1, y0, y1, z, sides="frbl", size=0.45, out=0.3, far=False):
        p, closed = self.path(x0, x1, y0, y1, z, sides)
        self.course(p, size, out, closed, far=far)

    def crowning(self, x0, x1, y0, y1, z, sides="frbl", size=0.9, brass=True, far=True):
        p, closed = self.path(x0, x1, y0, y1, z, sides)
        self.cornice(p, size, closed, brass, far)

    def loggia(self, x0, x1, y0, deep, z0, z1, ops, back=(), wall=0.8, mat=None, inner=None, floor="WhiteAshlar", ends=((), ())):
        """An arcade that one can walk behind: the front with open arches (their `deep` should be `wall`), its inner face, the wall
        behind with its openings, floor and ceiling. ends: openings in the left and the right end."""
        self.wall((x0, y0), (x1, y0), z0, z1, ops, mat)
        self.wall((x1, y0 + wall), (x0, y0 + wall), z0, z1, [cut(o) for o in ops], mat, 5, far=False)
        self.wall((x0, y0 + deep), (x1, y0 + deep), z0, z1, back, inner or mat, far=False)
        for i, (a, b) in enumerate((((x0, y0 + deep), (x0, y0)), ((x1, y0), (x1, y0 + deep)))):
            if ends[i] is None:
                continue
            self.wall(a, b, z0, z1, ends[i], mat)
            if ends[i]:
                q = wall * (1 if i == 0 else -1)
                self.wall((b[0] + q, b[1]), (a[0] + q, a[1]), z0, z1, [cut(o) for o in ends[i]], mat, 5, far=False)
            else:
                self.wall((b[0], b[1]), (a[0], a[1]), z0, z1, (), mat, 5, far=False)
        for o in ops:
            if o["z"] > 0.3:  # an opening that begins above the floor needs a sill across the whole wall
                x = (x0 + x1) / 2 + o["u"]
                self.box(TRIM, x - o["half"] - 0.15, x + o["half"] + 0.15, y0 - 0.14, y0 + wall + 0.1, z0 + o["z"] - 0.16, z0 + o["z"] + 0.05, skip="")
        for i, x in enumerate((x0, x1 - wall)):
            for o in ends[i] or ():
                if o["z"] > 0.3:
                    self.box(TRIM, x - 0.12, x + wall + 0.12, y0 + deep / 2 - o["half"], y0 + deep / 2 + o["half"], z0 + o["z"] - 0.16, z0 + o["z"] + 0.05, skip="")
        self.deck(x0, x1, y0, y0 + deep, z0 + 0.04, floor, far=False, inlay=False)
        self.ceiling(x0, x1, y0, y0 + deep, z1 - 0.02, mat)

    def cap(self, points, apex, mat=ROOF, over=0.35, lip=0.25, ribs=True):
        """A little pointed roof over a bay: points counter-clockwise, ending on the wall."""
        mid = Vector((sum(p[0] for p in points) / len(points), sum(p[1] for p in points) / len(points), points[0][2]))
        out = [Vector(p) + (Vector(p) - mid).normalized() * over for p in points]
        n = len(out)
        v = out + [p + Vector((0, 0, lip)) for p in out] + [Vector(apex)]
        f = [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)] + [(n + i, n + i + 1, 2 * n) for i in range(n - 1)] + [tuple(range(n))[::-1]]
        self.m.mesh(mat, v, f)
        self.far(v, f[:-1], mat)
        if ribs:
            for p in out[1:-1]:
                p = p + Vector((0, 0, lip))
                self.m.sweep(BRASS, [p, Vector(apex)], [(-0.09, -0.02), (0.09, -0.02), (0, 0.16)], caps=False, ao=False)

    def bay(self, points, z0, z1, ops=None, corbel=1.8, mat=None):
        """A bay window on a line of points (counter-clockwise, from wall to wall) with a corbel under it."""
        for i, (a, b) in enumerate(zip(points, points[1:])):
            self.wall(a, b, z0, z1, (ops or {}).get(i, ()), mat)
        p = [(q[0], q[1], z0) for q in points]
        self.run(TRIM, p, [(-1.5, -corbel), (-0.9, -corbel * 0.8), (-0.55, -corbel * 0.4), (0.2, -0.35), (0.2, 0.05), (0, 0.15)], False)
        self.run("Paint", p, [(-1.5, -corbel), (0.1, 0)], False, model=self.f, colour=HEX[TRIM])
        self.cornice([(q[0], q[1], z1 - 0.5) for q in points], 0.6, False)

    def frame_steps(self, wide, out, high, n=3, x=0.0, stone="WhiteAshlar"):
        """Low steps in front of a civic door, going round its three sides."""
        for i in range(n):
            k = out * (n - i) / n
            self.box(stone, x - wide / 2 - k * 0.6, x + wide / 2 + k * 0.6, -k, 0, high * i / n - (0.05 if i == 0 else 0), high * (i + 1) / n, skip="db")
        self.far([(x - wide / 2, 0, high), (x - wide / 2 - out * 0.6, -out, 0), (x + wide / 2 + out * 0.6, -out, 0), (x + wide / 2, 0, high)], [(0, 1, 2, 3)], stone)

    def tub(self, x, y, z=0.0, r=0.95, flowers=None, tall=1.0, far=False):
        """A round stone tub with a flowering bush, beside a door."""
        self.m.lathe("IvoryStone", [(r * 0.72, 0), (r * 0.72, 0.25), (r, 1.25), (r * 1.12, 1.3), (r * 1.12, 1.55), (r * 0.85, 1.55)], (x, y, z), 8, smooth=40)
        self.m.lathe(BRASS, [(r * 0.86, 0.62), (r * 0.92, 0.62), (r * 0.98, 0.82), (r * 0.93, 0.82)], (x, y, z), 8, smooth=40, ao=False)
        self.green((x, y, z + 1.75 + tall * 0.25), (r * 1.15, r * 1.15, 0.85 * tall), 16, 0.8, flowers or self.flowers)
        if far:
            self.lump((x, y, z + 1.4), (r * 1.3, r * 1.3, 1.5), flowers or self.flowers)

    def table(self, x, y, z, r=1.1, cloth="#f3ead6"):
        self.m.lathe(BRASS, [(0.5, 0), (0.12, 0.15), (0.1, 2.2)], (x, y, z), 6, smooth=50, ao=False)
        self.m.lathe("Paint", [(r, 2.2), (r, 2.38), (0, 2.38)], (x, y, z), 10, smooth=20, colour=cloth)
        for s in (-1, 1):
            self.m.box("Paint", (x + s * (r + 0.7), y, z + 0.7), (1.0, 1.0, 1.4), skip="d", colour="#2f7f86")
            self.m.box("Paint", (x + s * (r + 1.15), y, z + 2.0), (0.14, 1.0, 1.3), skip="d", colour="#2f7f86")

    def quoins(self, x, y, z0, z1, sx, sy, mat="WhiteAshlar", step=1.25):
        """Corner stones, long and short in turn; sx, sy: where the house lies from the corner (+1 / -1)."""
        n = max(2, round((z1 - z0) / step))
        for i in range(n):
            a, b = (1.5, 0.95) if i % 2 else (0.95, 1.5)
            z, t = z0 + (z1 - z0) * i / n, (z1 - z0) / n - 0.08
            xs, ys = sorted((x - sx * 0.14, x + sx * a)), sorted((y - sy * 0.14, y + sy * b))
            self.box(mat, xs[0], xs[1], ys[0], ys[1], z, z + t, skip=("r" if sx > 0 else "l") + ("b" if sy > 0 else "f"))

    # --- solids and saving --------------------------------------------------------------------------------------------------------

    def solid(self, x0, x1, y0, y1, z0, z1):
        """A collision box by its limits in Blender axes."""
        self.m.solid((x0 + x1) / 2, (z0 + z1) / 2, -(y0 + y1) / 2, x1 - x0, z1 - z0, y1 - y0)

    def edge_solids(self, x0, x1, y0, y1, z, high, sides="fblr", t=0.8):
        """The parapet of a terrace as low boxes."""
        for s, b in (("f", (x0, x1, y0, y0 + t)), ("b", (x0, x1, y1 - t, y1)), ("l", (x0, x0 + t, y0, y1)), ("r", (x1 - t, x1, y0, y1))):
            if s in sides:
                self.solid(*b, z, z + high)

    def thin(self, limit):
        """Leaves out the least visible parts of the far model until it is light enough."""
        size = lambda o: sum(len(p.vertices) - 2 for p in o.data.polygons)
        total = sum(size(o) for o in self.f.objects)
        for o in sorted((o for o in self.f.objects if "prio" in o), key=lambda o: o["prio"]):
            if total <= limit:
                break
            total -= size(o)
            self.f.objects.remove(o)
            self.left = getattr(self, "left", 0) + 1
        if total > limit:
            print("[house] %s: the far model stays at %d" % (self.name, total))

    def save(self, views=("front", "back")):
        lo, hi = 1e9, 0
        for o in self.m.objects:
            hi = max(hi, max((v.co.z for v in o.data.vertices), default=0))
        mid = Vector((0, 5, hi * 0.47))
        far = 26 + hi * 0.75
        cams = {"front": (Vector((-far * 0.52, -far * 0.85, 6.5)), mid, 30), "right": (Vector((far * 0.6, -far * 0.8, 6.5)), mid, 30),
                "back": (Vector((far * 0.75, 8 + far * 0.8, hi * 1.15)), mid, 30), "top": (Vector((far * 0.3, -far * 0.75, hi * 1.6)), mid, 30), "eye": (Vector((-7, -15, 6)), Vector((1, 0, 7.5)), 24)}
        wish = os.environ.get("GT_VIEWS")
        views = wish.split(",") if wish else views
        n = self.m.save(ao=0.52, reach=8, rays=34)
        self.thin(self.limit)
        k = self.f.save(ao=0.3, reach=9, rays=30, far=True)
        show(self.name, [(self.name, 0, 0, 0, 0)], [cams[v] for v in views if v in cams], [(7.5, -5, 0)], (960, 600), 40)
        fam = {FAMILY[m][0] if m in FAMILY else m for m in {o["gt_mat"] for o in self.m.objects}}
        note = []
        if len(fam) > 8:
            note.append("TOO MANY FAMILIES")
        if len(self.m.solids) > 14:
            note.append("TOO MANY SOLIDS")
        print("[house] %s near %d far %d solids %d families %d %s high %.1f %s" % (self.name, n, k, len(self.m.solids), len(fam), "thinned %d" % getattr(self, "left", 0), hi, " ".join(note)))


def show(name, parts, cameras, people, size=(960, 600), samples=40):
    """gtlib.assemble with the pictures of the lit windows, which its own preview leaves white."""
    if not PREVIEW or not cameras:
        return
    for which in "C":
        mat = bpy.data.materials.get("pv_WindowLit_" + which) or bpy.data.materials.new("pv_WindowLit_" + which)
        mat.use_nodes = True
        t = mat.node_tree
        img = t.nodes.new("ShaderNodeTexImage")
        img.image = bpy.data.images.load(os.path.join(MATERIALS, "WindowLit_" + which, "WindowLit_%s_Color.jpg" % which), check_existing=True)
        p = t.nodes["Principled BSDF"]
        t.links.new(img.outputs["Color"], p.inputs["Emission Color"])
        p.inputs["Base Color"].default_value, p.inputs["Emission Strength"].default_value = (0, 0, 0, 1), 1.0
    assemble(name, parts, cameras, people, True, size, samples)


# --- goods ----------------------------------------------------------------------------------------------------------------------------

def _ball(h, at, r, colour, scale=(1, 1, 1), s=6, k=3):
    h.m.ball("Paint", at, r, s, k, scale, ao=False, colour=colour)


def _heaps(h, x, y, z, half, tones, tilt=0.5):
    """Crates with round fruit along the counter."""
    n = max(2, round((half * 2 - 1) / 1.9))
    w = (half * 2 - 0.9) / n
    for i in range(n):
        cx = x - half + 0.45 + w * (i + 0.5)
        h.m.box("Paint", (cx, y - 0.1, z + 3.15), (w - 0.16, 1.5, 0.5), skip="d", colour="#7d5836", ao=False)
        for j in range(5):
            _ball(h, (cx + (j % 3 - 1) * w * 0.27, y - 0.45 + (j // 3) * 0.62, z + 3.52 + (j // 3) * 0.14), w * 0.17, tones[(i * 2 + (j == 4)) % len(tones)])


def goods_fruit(h, x, y, z, half, deep):
    _heaps(h, x, y, z, half, ("#d8443a", "#7fae3e", "#f0a63a", "#e8cf4c", "#e8794a", "#9b3d5c", "#c9d65b", "#d8443a"))
    n = round(half * 1.6)
    for i in range(n):
        cx = x - half + 0.7 + (half * 2 - 1.4) * i / max(1, n - 1)
        h.m.box("Paint", (cx, y + deep - 0.55, z + 4.4), (0.95, 0.6, 0.85), skip="bd", ao=False, colour=("#c98b4a", "#a86c39", "#d9b26a")[i % 3])
    h.green((x - half + 0.7, y + deep - 0.6, z + 6.1), (0.6, 0.45, 0.5), 8, 0.6)


def goods_flower(h, x, y, z, half, deep):
    n = max(3, round(half * 1.3))
    tones = (PINK, YELLOW, WHITE, VIOLET)
    for i in range(n):
        cx = x - half + 0.9 + (half * 2 - 1.8) * i / (n - 1)
        h.m.lathe("Paint", [(0.42, 0), (0.55, 0.9), (0.45, 0.9)], (cx, y - 0.1, z + 2.9), 6, smooth=50, colour=("#3b8790", "#e7dcc2", "#b9773f")[i % 3])
        crown(h.m, (cx, y - 0.1, z + 4.15), (0.75, 0.7, 0.6), 7, 0.6, FRESH, 0, h._seed(), list(tones[i % 4]), 0.52)
    for i in range(3):
        cx = x - half + 1.1 + (half * 2 - 2.2) * i / 2
        crown(h.m, (cx, y + deep - 0.7, z + 4.6), (0.8, 0.45, 0.5), 6, 0.6, DEEP, 0, h._seed(), list(tones[(i + 2) % 4]), 0.45)


def goods_bread(h, x, y, z, half, deep):
    n = max(2, round(half * 0.9))
    for i in range(n):
        cx = x - half + 1.0 + (half * 2 - 2) * i / max(1, n - 1)
        h.m.box("Paint", (cx, y - 0.1, z + 3.02), (1.7, 1.2, 0.24), skip="d", colour="#e9dcc0", ao=False)
        for j in range(3):
            _ball(h, (cx - 0.5 + j * 0.5, y - 0.1, z + 3.35), 0.3, ("#c98a45", "#d9a35a", "#b8742f")[(i + j) % 3], (0.75, 1.7, 0.9), 6, 3)
    for i in range(round(half * 1.8)):
        cx = x - half + 0.7 + i * 1.05
        _ball(h, (cx, y + deep - 0.55, z + (4.25 if i % 2 else 5.95)), 0.36, ("#c98a45", "#d9a35a", "#a86a30")[i % 3], (1.2, 0.8, 0.8))
    for s in (-1, 1):
        h.m.lathe("Paint", [(0, 0), (0.22, 0.02), (0.3, 0.5), (0.24, 0.5)], (x + s * 0.3, y + 0.5, z + 2.95), 6, smooth=50, colour="#f3ead6", ao=False)


def goods_pot(h, x, y, z, half, deep):
    n = max(3, round(half * 1.35))
    for i in range(n):
        cx = x - half + 0.8 + (half * 2 - 1.6) * i / (n - 1)
        k = (1.0, 0.72, 0.86)[i % 3]
        h.m.lathe("Paint", [(0.28, 0), (0.6, 0.55), (0.52, 0.95), (0.2, 1.25), (0.34, 1.5)], (cx, y - 0.1, z + 2.9), 6, smooth=60, colour=("#2f8088", "#c9764a", "#e8dcc0", "#d2a24e")[i % 4]).data.transform(Matrix.Translation((0, 0, (z + 2.9) * (1 - k))) @ Matrix.Diagonal((1, 1, k, 1)))
    for i in range(n + 1):
        cx = x - half + 0.7 + (half * 2 - 1.4) * i / n
        h.m.lathe("Paint", [(0.2, 0), (0.42, 0.4), (0.16, 0.85), (0.24, 1.0)], (cx, y + deep - 0.5, z + (4.0 if i % 2 else 5.7)), 5, smooth=60, ao=False, colour=("#c9764a", "#e8dcc0", "#2f8088")[i % 3])


def goods_book(h, x, y, z, half, deep):
    rnd = random.Random(5)
    tones = ("#8c2f34", "#2f7577", "#c9a24e", "#3d4f7a", "#6d8a4c", "#e3d3ae", "#7a4a34")
    for lv in (2.2, 4.0, 5.7):
        cx = x - half + 0.5
        while cx < x + half - 0.7:
            w, t = rnd.uniform(0.28, 0.6), rnd.uniform(0.95, 1.4)
            h.m.box("Paint", (cx + w / 2, y + deep - 0.5, z + lv + t / 2), (w - 0.03, 0.6, t), skip="bdlr", ao=False, colour=tones[rnd.randrange(7)])
            cx += w
    for i in range(3):
        cx = x - half * 0.6 + i * half * 0.6
        for j in range(i % 2 + 1):
            h.m.box("Paint", (cx, y - 0.1, z + 3.03 + j * 0.26), (1.2 - j * 0.2, 0.95, 0.24), 12 * (i + j) - 14, skip="d", colour=tones[(i * 2 + j) % 7], ao=False)
    h.m.lathe("Paint", [(0, 0), (0.4, 0), (0.1, 0.12), (0.1, 0.35)], (x + half - 1.0, y + 0.1, z + 2.92), 6, colour="#b78d4a", ao=False)
    _ball(h, (x + half - 1.0, y + 0.1, z + 3.75), 0.46, "#3f8f9a", s=8, k=6)


def goods_cloth(h, x, y, z, half, deep):
    tones = ("#c9505e", "#2f8088", "#ecc76a", "#8f6bb0", "#f0e4c9", "#4f77a8")
    n = max(3, round(half * 1.4))
    for i in range(n):
        cx = x - half + 0.7 + (half * 2 - 1.4) * i / (n - 1)
        h.m.cylinder("Paint", (cx, y - 0.75, z + 3.2), (cx, y + 0.75, z + 3.2), 0.33, sides=6, colour=tones[i % 6], ao=False)
        h.m.cylinder("Paint", (cx + 0.35, y - 0.7, z + 3.75), (cx + 0.35, y + 0.7, z + 3.75), 0.3, sides=6, colour=tones[(i + 2) % 6], ao=False)
    for i in range(3):
        w = (half * 2 - 1.2) / 3
        cx = x - half + 0.6 + w * (i + 0.5)
        o = h.m.mesh("Paint", [(cx - w * 0.42, y + deep - 0.95, z + 6.2), (cx + w * 0.42, y + deep - 0.95, z + 6.2), (cx + w * 0.38, y + deep - 1.05, z + 3.0), (cx - w * 0.38, y + deep - 1.05, z + 3.0)], [(3, 2, 1, 0)], ao=False, colour=tones[(i * 2 + 1) % 6])


def goods_lamp(h, x, y, z, half, deep):
    n = max(3, round(half * 1.2))
    for i in range(n):
        cx = x - half + 0.8 + (half * 2 - 1.6) * i / (n - 1)
        up = 5.6 + 0.5 * (i % 2)
        h.m.cylinder(BRASS, (cx, y + 0.7, z + up + 0.5), (cx, y + 0.7, z + 7.6), 0.04, sides=3, caps=False, ao=False)
        h.m.lathe("LampLit" if i % 2 == 0 else "Paint", [(0, -0.45), (0.36, -0.1), (0.36, 0.25), (0.1, 0.55)], (cx, y + 0.7, z + up), 6, smooth=60, ao=False, **({} if i % 2 == 0 else dict(colour="#58b6b4")))
        h.m.lathe(BRASS, [(0, 0), (0.4, 0), (0.12, 0.2), (0.12, 0.6), (0.34, 0.75), (0.34, 1.15), (0, 1.5)], (cx, y - 0.1, z + 2.92), 6, smooth=40, ao=False)
    h.m.ball("Paint", (x, y + deep - 0.7, z + 4.6), 0.55, 8, 6, ao=False, colour="#3f8f9a")


def goods_flask(h, x, y, z, half, deep):
    tones = ("#e0607a", "#58b6b4", "#f0c14a", "#8f6bb0", "#7fae3e")
    n = max(4, round(half * 1.7))
    for i in range(n):
        cx = x - half + 0.7 + (half * 2 - 1.4) * i / (n - 1)
        h.m.lathe("Paint", [(0, 0), (0.38, 0.05), (0.38, 0.45), (0.1, 0.8), (0.12, 1.15), (0, 1.15)], (cx, y - 0.1, z + 2.92), 6, smooth=40, colour=tones[i % 5], ao=False)
        h.m.lathe("Paint", [(0.24, 0), (0.24, 0.6), (0.08, 0.8), (0.08, 1.0)], (cx, y + deep - 0.5, z + (4.0 if i % 2 else 5.7)), 5, smooth=40, ao=False, colour=tones[(i + 2) % 5])


GOODS = {"fruit": goods_fruit, "flower": goods_flower, "bread": goods_bread, "pot": goods_pot, "book": goods_book, "cloth": goods_cloth, "lamp": goods_lamp, "flask": goods_flask}
