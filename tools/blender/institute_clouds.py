"""The Gravity Institute, the clouds that it stands in (board GT-RESET02-GI-MASTER: the columns go down into a sea of cloud, and
through every lower arch one sees cloud and sky, never ground). One soft skin around some hundreds of balls, with the light of the
afternoon painted into its points: the material CloudLit shines by itself, so no window throws its shadow on a cloud. Nothing here
is solid: whoever falls goes through, and seen from inside a cloud is not there."""
import random

import bmesh
import bpy

from institute_shape import *

LIGHT = Vector((-0.42, -0.62, 0.66)).normalized()  # where the sun of the island stands (sky.py)
# half as light as they look: the engine doubles what shines by itself
RAMP = [(0.0, (0.31, 0.36, 0.455)), (0.3, (0.37, 0.41, 0.48)), (0.58, (0.43, 0.455, 0.495)), (0.82, (0.49, 0.485, 0.48)), (1.0, (0.52, 0.507, 0.48))]
STEPS = 15  # of the ramp: a palette can hold them
HOLES = [(-26, 8, 27, 19), (34, -34, 19, 13), (30, 44, 21, 12)]  # where one sees through to the sea far below: middle, half axes


def heap(balls, rnd, at, wide, high, count, small=0.42):
    """One cumulus: great balls at its foot, smaller ones towards the top."""
    for _ in range(count):
        a, q = rnd.uniform(0, 2 * math.pi), math.sqrt(rnd.random())
        up = rnd.random() ** 1.25 * (1 - 0.55 * q)
        r = wide * rnd.uniform(small, small * 1.7) * (1 - 0.42 * up)
        balls.append((at[0] + math.cos(a) * q * (wide - r * 0.55), at[1] + math.sin(a) * q * (wide - r * 0.55), at[2] + up * high, r))


def hole(x, y):
    return min(math.hypot((x - a) / p, (y - b) / q) for a, b, p, q in HOLES)


def composition():
    rnd, balls = random.Random(71), []
    # the floor of the well: low and wide, with a few openings
    for i in range(-9, 10):
        for j in range(-7, 8):
            x, y = i * 15 + rnd.uniform(-5, 5), j * 15 + rnd.uniform(-5, 5)
            out = math.hypot(x / (EA + 4), y / (EB + 4))
            if out > 1 or hole(x, y) < 1:
                continue
            r = rnd.uniform(9.5, 15.5)
            balls.append((x, y, -76 + 9 * out + rnd.uniform(-4, 4), r))
            if rnd.random() < 0.55:
                balls.append((x + rnd.uniform(-7, 7), y + rnd.uniform(-7, 7), -68 + 9 * out + rnd.uniform(-3, 4), r * 0.62))
    # the shelf of the island (55 under the entry) reaches in along the foot of the wall
    n = 44
    for i in range(n):
        s, south = ROUND * (i + 0.5) / n, N(ROUND * (i + 0.5) / n).y < -0.72
        for off in (-4, -14, -25) if south else (-4, -14):
            o = P(s + rnd.uniform(-4, 4), off + rnd.uniform(-2, 2))
            balls.append((o.x, o.y, -59 + rnd.uniform(-2, 2), rnd.uniform(10, 13.5)))
    for x, y in ((92, 2), (106, 8), (90, 18), (104, 24), (99, 36), (118, 14), (112, -10), (80, 13), (78, 22), (70, 17), (83, 4)):  # a tongue of it under the east deck
        balls.append((x, y, -57.5, 11.5))
    # behind the arches
    n = 78
    for i in range(n):
        s = ROUND * (i + 0.5) / n
        q = N(s)
        if q.y < -0.72:  # blind arches, the hill is behind them
            continue
        if q.y > 0.5 or q.x < -0.3:  # a cave under the hill, north and west: cloud up to the head of the arches, before dark rock
            top = (-7, -2, -5, -1, -8, -3, -4)[i % 7]
            for k in range(6):
                t = k / 5
                p = P(s + rnd.uniform(-2, 2), 17.5 + rnd.uniform(-1, 3))
                balls.append((p.x, p.y, -60 + (top + 60 - 7) * t, 11.5 - 2.0 * t + rnd.uniform(-0.8, 0.8)))
        else:  # a bank against the wall, with a tower of cumulus here and there; open to the sky, and seen from out there too
            p = P(s, 13 + rnd.uniform(-1, 2))
            balls.append((p.x, p.y, -60 + rnd.uniform(-2, 1.5), rnd.uniform(7, 10)))
            tower = (0, 0, 9, 17, 11, 0, 0, 5, 13, 22, 14, 6, 0)[i % 13]
            for k in range(tower // 4):
                t = (k + 1) / (tower // 4)
                p = P(s + rnd.uniform(-2.5, 2.5), 14 + rnd.uniform(-1.5, 2.5))
                balls.append((p.x, p.y, -55 + tower * t, 8.2 - 3.6 * t + rnd.uniform(-0.7, 0.7)))
    # around the feet of what stands in the well
    for (x, y), wide, high in ((DECK_E.xy, 19, 15), (PAD.xy, 17, 13), ((0, -70), 24, 12), (HELIX.xy, 14, 12), ((58, 62), 18, 17), ((-52, 62), 19, 20), ((-96, 10), 17, 18), ((98, -34), 15, 15), ((6, 80), 20, 14)):
        heap(balls, rnd, (x, y, -70), wide, high, 11)
    # the curls of a cumulus: every ball wears smaller ones on its upper side
    for x, y, z, r in list(balls):
        if r < 5.5:
            continue
        for _ in range(int(4 + r * 0.55)):
            a, up = rnd.uniform(0, 2 * math.pi), rnd.uniform(0.0, 0.97)
            flat, size = math.sqrt(1 - up * up), r * rnd.uniform(0.26, 0.42)
            balls.append((x + math.cos(a) * flat * r * 0.86, y + math.sin(a) * flat * r * 0.86, z + up * r * 0.86, size))
    return balls


def skin(balls, voxel, triangles):
    """The balls as one closed skin."""
    one = bmesh.new()
    bmesh.ops.create_icosphere(one, subdivisions=2, radius=1)
    points, faces = [tuple(v.co) for v in one.verts], [tuple(v.index for v in f.verts) for f in one.faces]
    one.free()
    me = bpy.data.meshes.new("clouds")
    me.from_pydata([(x + a * r, y + b * r, z + c * r) for x, y, z, r in balls for a, b, c in points], [],
                   [tuple(k + i * len(points) for k in f) for i in range(len(balls)) for f in faces])
    o = bpy.data.objects.new("clouds", me)
    bpy.context.scene.collection.objects.link(o)
    for kind, values in (("REMESH", dict(mode="VOXEL", voxel_size=voxel)), ("SMOOTH", dict(factor=0.45, iterations=1))):
        change = o.modifiers.new(kind, kind)
        for key, value in values.items():
            setattr(change, key, value)
    dg = bpy.context.evaluated_depsgraph_get()
    whole = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
    o.modifiers.clear()
    o.data = whole
    bm = bmesh.new()
    bm.from_mesh(whole)
    drop = [f for f in bm.faces if not f.calc_center_median().z > -92]
    bmesh.ops.delete(bm, geom=drop, context="FACES")
    islands, seen = [], set()
    for f in bm.faces:  # crumbs and the hollows inside the skin
        if f in seen:
            continue
        stack, part = [f], []
        seen.add(f)
        while stack:
            g = stack.pop()
            part.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h not in seen:
                        seen.add(h)
                        stack.append(h)
        islands.append(part)
    most = max(len(p) for p in islands)
    bmesh.ops.delete(bm, geom=[f for p in islands if len(p) < most * 0.08 for f in p], context="FACES")
    bm.to_mesh(whole)
    bm.free()
    lighter(o, triangles * 4)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    unseen(bm)
    bm.to_mesh(o.data)
    bm.free()
    lighter(o, triangles)
    return o


def lighter(o, triangles):
    change = o.modifiers.new("DECIMATE", "DECIMATE")
    change.ratio = min(1.0, triangles / max(1, sum(len(p.vertices) - 2 for p in o.data.polygons)))
    dg = bpy.context.evaluated_depsgraph_get()
    light = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
    o.modifiers.clear()
    o.data = light


def unseen(bm):
    """Takes away what nobody can see: under the sea of cloud, and the backs of the heaps that stand against rock. The ward has
    a limit for all its models together (Shelf_Test), and a triangle that is seen is worth more than two that are not."""
    eyes = [Vector((x * EA * 0.62, y * EB * 0.62, z)) for x, y in ((math.cos(i * math.pi / 5), math.sin(i * math.pi / 5)) for i in range(6)) for z in (-38, 4, 60)]
    eyes += [Vector((0, 0, 40)), *(Vector((s * 300, y, z)) for s in (-1, 1) for y in (-120, 60) for z in (-40, 40))]
    bm.faces.ensure_lookup_table()
    tree, keep = BVHTree.FromBMesh(bm), set()
    for f in bm.faces:
        c = f.calc_center_median()
        n = f.normal
        for eye in eyes:
            way = eye - c
            if n.dot(way) <= 0:
                continue
            far = way.length
            hit = tree.ray_cast(c + n * 0.3, way / far, far)[3]
            if hit is None:
                keep.add(f)
                break
    for _ in range(2):  # and their neighbours, so that no edge shows
        keep |= {g for f in keep for e in f.edges for g in e.link_faces}
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f not in keep], context="FACES")


def paint(o, balls):
    """The light of a cloud: sun on its shoulders, sky on its sides, blue where heaps stand close, brighter towards the top."""
    me = o.data
    tree = BVHTree.FromPolygons([tuple(v.co) for v in me.vertices], [tuple(p.vertices) for p in me.polygons])
    rnd, rays = random.Random(5), []
    while len(rays) < 26:
        d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.2, 1)))
        if 0.1 < d.length < 1:
            rays.append(d.normalized())
    ca = me.color_attributes.new("gt", "BYTE_COLOR", "POINT")
    flat = []
    for v in me.vertices:
        n = v.normal
        open_, total = 0.0, 0.0
        for d in rays:
            w = n.dot(d)
            if w <= 0.05:
                continue
            total += w
            hit = tree.ray_cast(v.co + n * 0.6, d, 46)[3]
            open_ += w * (1 if hit is None else 0.55 * min(1, hit / 46) ** 0.7 + 0.45 * min(1, hit / 13))
        sky = open_ / total if total else 0.35
        sun = max(0.0, (n.dot(LIGHT) + 0.35) / 1.35)
        if tree.ray_cast(v.co + n * 0.8, LIGHT, 60)[3] is not None:
            sun *= 0.45
        t = -0.1 + 0.58 * sun + 0.42 * sky + 0.12 * n.z + 0.005 * (v.co.z + 62)
        t = round(max(0.0, min(1.0, t)) * STEPS) / STEPS
        for (a, ca_), (b, cb) in zip(RAMP, RAMP[1:]):
            if t <= b + 1e-6:
                k = (t - a) / (b - a)
                flat += [*(ca_[i] + (cb[i] - ca_[i]) * k for i in range(3)), 1]
                break
    ca.data.foreach_set("color_srgb", flat)


def build(far=False):
    m = Model("InstituteClouds")
    balls = composition()
    o = skin(balls, 3.2 if far else 1.9, 2000 if far else 12000)
    paint(o, balls)
    m.add("CloudLit", o, ao=False, smooth=180)
    return m
