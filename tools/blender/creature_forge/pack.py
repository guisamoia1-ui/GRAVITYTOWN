"""CREATURE FORGE: writes what a creature leaves behind.

assets/creature-forge/<region>/<ID>/
    <ID>.json        joints, parts of each level of detail, clips, sockets, proxies, measures (game axes, studs)
    <ID>.lod0.cfz    meshes, packed (see FORMAT below), zstd; also lod1 and lod2
    <ID>.anim.cfz    the baked clips, zstd
    <ID>.blend       RIG, GEO_HIGH, GEO_MID, GEO_FAR, DORMANT, PROXY, SOCKETS, PREVIEW_LIGHTS, with an action for each clip

For another program, `run.py -- glb <ID>` turns the .blend into a local .glb (one level of detail, skeleton, clips). It is made
on demand and never kept here.

FORMAT of a mesh blob, little-endian, one part after another, each part starting at `at`:
    nv x (u16 x, u16 y, u16 z)   over the box centre +- half
    nv x (i8, i8)                octahedral normal
    nv x (u16, u16)              uv over [uv0, uv0 + uvs]
    nv x (u8, u8, u8)            colour
    nv x (u8 x4, u8 x4)          bones and weights, only for skinned parts
    nt x (u16 x3)                triangles, anticlockwise
The planes are stored one field after the other (all x, all y, ...), which packs better.
"""
import hashlib
import json
import math
import os
import time

import numpy as np

from . import forge, motion, stage

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
REGIONS = {"01": "01-gravity-town", "02": "02-verdant-crown", "03": "03-azure-sanctum", "04": "04-sunfall", "05": "05-tempest-veil", "06": "06-frostveil"}


def folder(ident):
    return os.path.join(REPO, "assets", "creature-forge", REGIONS[ident[4:6]], ident)


def game(v):
    """Blender axes to game axes."""
    v = np.asarray(v, float)
    return np.stack([v[..., 0], v[..., 2], -v[..., 1]], axis=-1)


def game_q(q):
    return np.stack([q[..., 0], q[..., 1], q[..., 3], -q[..., 2]], axis=-1)


def octa(n):
    n = n / np.maximum(np.abs(n).sum(axis=1, keepdims=True), 1e-9)
    x, y = n[:, 0].copy(), n[:, 1].copy()
    low = n[:, 2] < 0
    sx, sy = np.where(x >= 0, 1, -1), np.where(y >= 0, 1, -1)
    x2, y2 = (1 - np.abs(y)) * sx, (1 - np.abs(x)) * sy
    return np.stack([np.where(low, x2, x), np.where(low, y2, y)], axis=1)


def r3(v, d=4):
    return [round(float(x), d) for x in np.ravel(v)]


def split(m, limit=20000, verts=60000):
    """The engine takes 20,000 triangles for one mesh."""
    if len(m["tri"]) <= limit and len(m["v"]) <= verts:
        return [m]
    out = []
    for a in range(0, len(m["tri"]), limit):
        t = m["tri"][a:a + limit]
        u, back = np.unique(t, return_inverse=True)
        q = dict(m, v=m["v"][u], n=m["n"][u], uv=m["uv"][u], c=m["c"][u], tri=back.reshape(-1, 3), w=None if m.get("w") is None else m["w"][u])
        out.append(q)
    return out


def encode(parts, c):
    blob, rows, at = [], [], 0
    for m in [q for p in parts for q in split(p)]:
        v, n = game(m["v"]), game(m["n"])
        lo, hi = v.min(axis=0), v.max(axis=0)
        mid, half = (lo + hi) / 2, np.maximum((hi - lo) / 2, 1e-4)
        uv = m["uv"].copy()
        uv[:, 1] = -uv[:, 1]
        uv -= np.floor(uv.min(axis=0))
        u0, us = uv.min(axis=0), np.maximum(np.ptp(uv, axis=0), 1e-6)
        data = [np.round((v - mid) / half * 32767 + 32767).astype("<u2")[:, k].tobytes() for k in range(3)]
        o = np.round(octa(n) * 127).astype("<i1")
        data += [o[:, 0].tobytes(), o[:, 1].tobytes()]
        q = np.round((uv - u0) / us * 65535).astype("<u2")
        data += [q[:, 0].tobytes(), q[:, 1].tobytes()]
        col = np.round(m["c"] * 255).astype("<u1")
        data += [col[:, k].tobytes() for k in range(3)]
        row = dict(j=c.order.index(m["joint"]), l=m["look"], c=r3(mid), h=r3(half), uv=r3(np.concatenate([u0, us]), 5), nv=len(v), nt=len(m["tri"]), at=at)
        if m["part"]:
            row["p"] = m["part"]
        if m["dormant"]:
            row["d"] = 1
        if m.get("w") is not None:
            w = m["w"]
            top = np.argsort(-w, axis=1)[:, :4]
            if top.shape[1] < 4:
                top = np.concatenate([top, np.zeros((len(w), 4 - top.shape[1]), int)], axis=1)
            val = np.take_along_axis(w, top, axis=1)
            val[:, min(4, w.shape[1]):] = 0
            byte = np.round(val / val.sum(axis=1, keepdims=True) * 255).astype(int)
            byte[:, 0] += 255 - byte.sum(axis=1)
            data += [top[:, k].astype("<u1").tobytes() for k in range(4)] + [byte[:, k].astype("<u1").tobytes() for k in range(4)]
            row["b"] = [c.order.index(b) for b in m["bones"]]
        data.append(m["tri"].astype("<u2").tobytes())
        chunk = b"".join(data)
        blob.append(chunk)
        at += len(chunk)
        rows.append(row)
    return b"".join(blob), rows


def encode_clip(b, rig, at):
    q, p = game_q(b["q"]), game(b["p"])
    turn, shift, still = [], [], {}
    for i in range(len(rig.order)):
        if np.abs(q[:, i] - q[0, i]).max() > 2e-4:
            turn.append(i)
        elif abs(abs(q[0, i, 0]) - 1) > 1e-5:
            still.setdefault(str(i), [0, 0, 0, 1, 0, 0, 0])[:4] = r3([q[0, i, 1], q[0, i, 2], q[0, i, 3], q[0, i, 0]], 5)
        if np.abs(p[:, i] - p[0, i]).max() > 2e-3:
            shift.append(i)
        elif np.abs(p[0, i]).max() > 1e-3:
            still.setdefault(str(i), [0, 0, 0, 1, 0, 0, 0])[4:] = r3(p[0, i], 3)
    n = len(q)
    a = np.round(q[:, turn][:, :, [1, 2, 3, 0]] * 32767).astype("<i2").tobytes()
    s = p[:, shift].astype("<f4").tobytes()
    row = dict(seconds=round(b["seconds"], 4), frames=n, loop=b["loop"], turn=turn, shift=shift, still=still, at=at, marks=[[round(t, 3), m] for t, m in b["marks"]], alias=motion.ALIASES.get(b["name"], b["name"]))
    row["glow"] = {}
    for k, v in b["glow"].items():
        keep = [0]
        for i in range(1, n - 1):  # only where the line bends
            if abs(v[i] - v[keep[-1]]) > 0.02 or i % 30 == 0:
                keep.append(i)
        keep.append(n - 1)
        row["glow"][k] = [[round(float(b["times"][i]), 2), round(float(v[i]), 3)] for i in keep]
    if b["hide"]:
        row["hide"] = {k: [[round(t, 2), int(on)] for t, on in v] for k, v in b["hide"].items()}
    data = a + b"\0" * (-len(a) % 4) + s
    return data, row


def settle(baked, reveal, rig):
    """What the discovery threw aside stays where it fell: joints that a later clip does not move keep the last pose of Reveal."""
    for b in baked:
        if b["name"] in ("Dormant", "Reveal", "Reset", "Watching"):
            continue
        for i in range(len(rig.order)):
            still = np.abs(b["p"][:, i]).max() < 1e-6 and np.abs(np.abs(b["q"][:, i, 0]) - 1).max() < 1e-6
            if still:
                b["q"][:, i], b["p"][:, i] = reveal["q"][-1, i], reveal["p"][-1, i]


def measure(parts):
    live = [m for m in parts if not m["dormant"]]
    lo, hi = np.min([m["v"].min(axis=0) for m in live], axis=0), np.max([m["v"].max(axis=0) for m in live], axis=0)
    return lo, hi


def squash(data, path):
    import zstandard
    z = zstandard.ZstdCompressor(level=19).compress(data)
    with open(path, "wb") as f:
        f.write(z)
    return len(z)


def build(ident, make, load, blend=True):
    t0 = time.time()
    out = folder(ident)
    os.makedirs(out, exist_ok=True)
    stage.clear()
    lods, info = [], {}
    module = load(ident)
    for lod in range(3):
        mod, c, parts, rig = make(ident, lod, rays=(24, 16, 12)[lod])
        lods.append((c, parts))
        if lod == 0:
            first, rig0 = c, rig
    lo, hi = measure(lods[0][1])
    baked = [x.bake() for x in module.clips(rig0)]
    reveal = next(b for b in baked if b["name"] == "Reveal")
    if not any(b["name"] == "Reset" for b in baked):
        baked.append(motion.reverse(reveal, "Reset", module.RESET_SECONDS, rig0))
    settle(baked, reveal, rig0)
    data, clips, at = [], {}, 0
    for b in baked:
        d, row = encode_clip(b, rig0, at)
        data.append(d)
        at += len(d)
        clips[b["name"]] = row
    anim = squash(b"".join(data), os.path.join(out, ident + ".anim.cfz"))
    sweep = motion.swept(lods[2][1], baked, rig0)
    looks = {}
    for l in first.looks.values():
        looks[l.name] = dict(texture=l.texture, metal=l.metal, rough=l.rough, glow=l.glow, alpha=l.alpha, colour=[int(round(x * 255)) for x in l.base])
    levels = []
    for lod, (c, parts) in enumerate(lods):
        blob, rows = encode(parts, c)
        size = squash(blob, os.path.join(out, f"{ident}.lod{lod}.cfz"))
        live, sleep = [m for m in parts if not m["dormant"]], [m for m in parts if m["dormant"]]
        levels.append(dict(tris=int(sum(len(m["tri"]) for m in live)), dormant_tris=int(sum(len(m["tri"]) for m in sleep)), parts=len(rows), materials=len({m["look"] for m in parts}), raw=len(blob), packed=size, rows=rows))
    box = lambda a, b: dict(lo=r3(np.minimum(game(a), game(b)), 2), hi=r3(np.maximum(game(a), game(b)), 2))
    info = dict(
        id=ident, seed=module.SEED, avatar=forge.H, axes="game: x right of the viewer's left hand, y up, +z front; studs; root at the ground contact",
        size=dict(H=r3((hi - lo)[[2, 0, 1]] / forge.H, 2), studs=r3((hi - lo)[[2, 0, 1]], 2), order="height, span, depth"),
        joints=[dict(n=n, p=rig0.parent[i], x=r3(game(rig0.pivot[i]))) for i, n in enumerate(rig0.order)],
        looks=looks, lods=levels, clips=clips,
        sockets={k: dict(j=first.order.index(j), x=r3(game(p)), f=r3(game(f), 3)) for k, (j, p, f) in first.sockets.items()},
        proxies=[dict(n=n, j=first.order.index(j), c=r3(game(p), 3), s=r3([s[0], s[2], s[1]], 3), m=r3(np.stack([game(m[:, 0]), game(m[:, 2]), game(-m[:, 1])], axis=1), 4)) for n, j, p, s, m in first.proxies],
        bounds=dict(active=box(lo, hi), swept={k: box(a, b) for k, (a, b) in sweep.items()}),
        look={k: list(v) for k, v in module.LOOK.items()}, step=getattr(module, "STEP", None), mapping=getattr(module, "MAPPING", None),
        notes=getattr(module, "NOTES", None), fx=getattr(module, "FX", {}), lamps=getattr(module, "LAMPS", []),
    )
    with open(os.path.join(out, ident + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(info, f, separators=(",", ":"), ensure_ascii=False)
    print(f"  packed: lods {[l['packed'] // 1024 for l in levels]} KB, clips {anim // 1024} KB ({', '.join(clips)})", flush=True)
    if blend:
        save_blend(ident, out, first, lods, rig0, baked, lo, hi)
    hashes = {}
    for name in sorted(os.listdir(out)):
        if name.startswith(ident) and not name.endswith(".hashes.json"):
            p = os.path.join(out, name)
            hashes[name] = dict(bytes=os.path.getsize(p), sha256=hashlib.sha256(open(p, "rb").read()).hexdigest())
    with open(os.path.join(out, ident + ".hashes.json"), "w", newline="\n") as f:
        json.dump(hashes, f, indent=1)
    print(f"BUILT {ident} in {time.time() - t0:.1f} s: " + ", ".join(f"{k.replace(ident, '')} {v['bytes'] // 1024} KB" for k, v in hashes.items()), flush=True)


# --------------------------------------------------------------------------------------------- .blend and .glb


def save_blend(ident, out, c, lods, rig, baked, lo, hi):
    import bpy
    from mathutils import Matrix, Quaternion, Vector
    stage.clear()
    scene = bpy.context.scene
    groups = {}
    for name in ("RIG", "GEO_HIGH", "GEO_MID", "GEO_FAR", "DORMANT", "PROXY", "SOCKETS", "PREVIEW_LIGHTS"):
        groups[name] = bpy.data.collections.new(name)
        scene.collection.children.link(groups[name])
    size = float(np.linalg.norm(hi - lo))
    arm = bpy.data.armatures.new(ident + "_rig")
    ob = bpy.data.objects.new(ident + "_RIG", arm)
    groups["RIG"].objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    made = []
    for i, n in enumerate(rig.order):  # every bone points along +y: its axes are the axes of the creature
        b = arm.edit_bones.new(n)
        b.head = Vector(rig.pivot[i])
        b.tail = b.head + Vector((0, size * 0.03, 0))
        b.roll = 0
        b.use_deform = True
        if rig.parent[i] >= 0:
            b.parent = made[rig.parent[i]]
        made.append(b)
    bpy.ops.object.mode_set(mode="OBJECT")
    for lod, (cc, parts) in enumerate(lods):
        for m in parts:
            name = f"{ident}.LOD{lod}.{m['joint']}.{m['look']}" + (f".{m['part']}" if m["part"] else "") + (".dormant" if m["dormant"] else "")
            me = stage.mesh_of(name, m)
            look = cc.looks[m["look"]]
            mat = bpy.data.materials.get("GTCF_" + look.name)
            if mat is None:
                mat = stage.material(look)
            me.materials.append(mat)
            o = bpy.data.objects.new(name, me)
            groups["DORMANT" if m["dormant"] and lod == 0 else ("GEO_HIGH", "GEO_MID", "GEO_FAR")[lod]].objects.link(o)
            o.parent = ob
            mod = o.modifiers.new("rig", "ARMATURE")
            mod.object = ob
            if m.get("w") is not None:
                for k, b in enumerate(m["bones"]):
                    g = o.vertex_groups.new(name=b)
                    for i in np.nonzero(m["w"][:, k] > 0.002)[0]:
                        g.add([int(i)], float(m["w"][i, k]), "REPLACE")
            else:
                o.vertex_groups.new(name=m["joint"]).add(list(range(len(m["v"]))), 1.0, "REPLACE")
            o["gt_part"], o["gt_joint"] = m["part"], m["joint"]
    for n, j, p, s, m in c.proxies:
        me = bpy.data.meshes.new("PROXY." + n)
        x, y, z = np.array(s) / 2
        me.from_pydata([(a * x, b * y, e * z) for a in (-1, 1) for b in (-1, 1) for e in (-1, 1)], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        o = bpy.data.objects.new("PROXY." + n, me)
        o.matrix_world = Matrix.Translation(Vector(p)) @ Matrix(np.array(m).tolist()).to_4x4()
        o.display_type = "WIRE"
        o.hide_render = True
        o["gt_joint"] = j
        groups["PROXY"].objects.link(o)
    for n, (j, p, f) in c.sockets.items():
        o = bpy.data.objects.new("SOCKET." + n, None)
        o.empty_display_type = "ARROWS"
        o.empty_display_size = size * 0.02
        o.matrix_world = Matrix.Translation(Vector(p)) @ Vector(f).to_track_quat("-Y", "Z").to_matrix().to_4x4()
        o["gt_joint"] = j
        groups["SOCKETS"].objects.link(o)
    # actions: the baked frames, thinned to what a straight line between keys reproduces
    ob.animation_data_create()
    scene.render.fps = motion.FPS
    for b in baked:
        act = bpy.data.actions.new(b["name"])
        act.use_fake_user = True
        slot = act.slots.new(id_type="OBJECT", name=ob.name)
        strip = act.layers.new("bake").strips.new(type="KEYFRAME")
        bag = strip.channelbag(slot, ensure=True)
        n = len(b["q"])
        frames = np.arange(n)
        for i, joint in enumerate(rig.order):
            for path, data, count in (("rotation_quaternion", b["q"][:, i], 4), ("location", b["p"][:, i], 3)):
                moving = np.ptp(data, axis=0).max() > 1e-4
                rest = np.abs(data[0] - (np.array([1, 0, 0, 0]) if count == 4 else 0)).max() < 1e-5
                if not moving and rest:
                    continue
                keep = thin(data, 2e-3 if count == 4 else size * 2e-4) if moving else np.array([0])
                for k in range(count):
                    fc = bag.fcurves.new(f'pose.bones["{joint}"].{path}', index=k)
                    fc.keyframe_points.add(len(keep))
                    fc.keyframe_points.foreach_set("co", np.stack([frames[keep], data[keep, k]], axis=1).astype(np.float32).ravel())
                    fc.keyframe_points.foreach_set("interpolation", np.ones(len(keep), np.int32))
        for t, mark in b["marks"]:
            act.pose_markers.new(mark).frame = int(round(t * motion.FPS))
        b["_action"], b["_slot"] = act, slot
    stage.setup(size, ground=False)
    for o in list(scene.collection.objects):
        scene.collection.objects.unlink(o)
        groups["PREVIEW_LIGHTS"].objects.link(o)
    ob.animation_data.action = baked[0]["_action"]
    ob.animation_data.action_slot = baked[0]["_slot"]
    layer = bpy.context.view_layer.layer_collection.children
    layer["GEO_MID"].hide_viewport = layer["GEO_FAR"].hide_viewport = True
    for im in bpy.data.images:
        if im.filepath:
            im.filepath = "//../../textures/" + os.path.basename(bpy.path.abspath(im.filepath))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, ident + ".blend"), compress=True, relative_remap=False)
    backup = os.path.join(out, ident + ".blend1")
    if os.path.exists(backup):
        os.remove(backup)


def thin(data, tolerance):
    """The frames that straight lines need (Douglas-Peucker on all channels at once)."""
    n = len(data)
    keep = {0, n - 1}
    todo = [(0, n - 1)]
    while todo:
        a, b = todo.pop()
        if b - a < 2:
            continue
        t = ((np.arange(a + 1, b) - a) / (b - a))[:, None]
        err = np.abs(data[a + 1:b] - (data[a] * (1 - t) + data[b] * t)).max(axis=1)
        k = int(np.argmax(err))
        if err[k] > tolerance:
            keep.add(a + 1 + k)
            todo += [(a, a + 1 + k), (a + 1 + k, b)]
    return np.array(sorted(keep))


def glb(ident, lod, out):
    """One level of detail on its skeleton with all clips. glTF knows nothing of our mixture of vertex colour and texture:
    the materials arrive plain, with the vertex colours."""
    import bpy
    os.makedirs(out, exist_ok=True)
    bpy.ops.wm.open_mainfile(filepath=os.path.join(folder(ident), ident + ".blend"))
    wanted = {("GEO_HIGH", "GEO_MID", "GEO_FAR")[lod], "RIG"} | ({"DORMANT"} if lod == 0 else set())
    for child in bpy.context.view_layer.layer_collection.children:
        child.hide_viewport = child.name not in wanted
    for o in bpy.context.view_layer.objects:
        o.select_set(any(c.name in wanted for c in o.users_collection))
    path = os.path.join(out, f"{ident}.lod{lod}.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_animations=True, export_animation_mode="ACTIONS", export_yup=True, export_materials="EXPORT", export_image_format="NONE", export_vertex_color="ACTIVE", export_all_vertex_colors=True)
    data = open(path, "rb").read()
    head = json.loads(data[20:20 + int.from_bytes(data[12:16], "little")])
    tris = sum(head["accessors"][p["indices"]]["count"] // 3 for m in head["meshes"] for p in m["primitives"])
    print(f"GLB {path}: {len(data) // 1024} KB, {len(head['meshes'])} meshes, {tris} triangles, {len(head['skins'][0]['joints'])} joints, clips {[a['name'] for a in head.get('animations', [])]}", flush=True)
