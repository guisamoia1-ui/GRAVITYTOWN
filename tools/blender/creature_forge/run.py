"""CREATURE FORGE, command line. From the root of the repository:

    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- look  <ID> [--lod 0] [--views hero,front,side,back] [--out folder]
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- clip  <ID> <Clip> <t,t,...> [--view hero]
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- build <ID>
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- textures
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- lineup <ID,ID,...> --out <picture> [--lod 1] [--scale 6] [--gap 30] [--wide 1920] [--turn 0] [--beside]
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- glb <ID> [--lod 1] [--out folder]
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- manifest
"""
import importlib
import math
import os
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)

from creature_forge import forge, motion, stage  # noqa: E402

MODULES = {
    "GT_B01_ORBITAL_COLOSSUS": "b01_orbital_colossus",
    "GT_M01_ORBITAL_RAY": "m01_orbital_ray",
    "GT_M01_ANCHOR_GARGOYLE": "m01_anchor_gargoyle",
    "GT_B02_ROOT_TITAN": "b02_root_titan",
    "GT_M02_ROOT_BOAR": "m02_root_boar",
    "GT_M02_HOLLOW_LYNX": "m02_hollow_lynx",
    "GT_B03_REEF_LEVIATHAN": "b03_reef_leviathan",
    "GT_M03_REEF_MANTA": "m03_reef_manta",
    "GT_M03_SHELL_CRAB": "m03_shell_crab",
    "GT_B04_DUNE_BASTION": "b04_dune_bastion",
    "GT_M04_DUNE_SCARAB": "m04_dune_scarab",
    "GT_M04_SOLAR_LIZARD": "m04_solar_lizard",
    "GT_B05_STORM_RAKER": "b05_storm_raker",
    "GT_M05_RIFT_HAWK": "m05_rift_hawk",
    "GT_M05_CRAG_CRAWLER": "m05_crag_crawler",
    "GT_B06_GLACIAL_BEHEMOTH": "b06_glacial_behemoth",
    "GT_M06_PRISM_WOLF": "m06_prism_wolf",
    "GT_M06_FROST_BORER": "m06_frost_borer",
}


def find(text):
    for k in MODULES:
        if k == text or text.upper() in k:
            return k
    raise SystemExit("unknown creature " + text)


def option(args, name, default):
    return args[args.index(name) + 1] if name in args else default


def load(ident):
    return importlib.import_module("creature_forge.creatures." + MODULES[ident])


def make(ident, lod, rays=20):
    module = load(ident)
    t = time.time()
    c = forge.Creature(ident, lod, module.SEED, module.looks(), reach=module.REACH)
    module.build(c)
    forge.trim(c)
    t1 = time.time()
    parts = forge.bake(c, rays=rays)
    print(f"  built in {t1 - t:.1f} s, baked in {time.time() - t1:.1f} s", flush=True)
    rig = motion.Rig(c, module.LEGS)
    return module, c, parts, rig


def cameras(lo, hi):
    """Views that fit a box. Returns name -> (position, target, lens, ortho)."""
    import numpy as np
    c, s = (lo + hi) / 2, hi - lo
    r = float(np.linalg.norm(s)) / 2
    fit = max(s[2], max(s[0], s[1]) / 1.78) * 1.12
    # three quarters, from a little above the knees, as near as all eight corners allow
    d = np.array([0.66, -1.0, 0.1]) / np.linalg.norm([0.66, -1.0, 0.1])
    right = np.cross(-d, (0, 0, 1)) / np.linalg.norm(np.cross(-d, (0, 0, 1)))
    up = np.cross(right, -d)
    corners = np.array([[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]) - c
    wide, high = 18 / 42 * 0.94, 18 / 42 / 1.78 * 0.92
    far = float(np.max(np.maximum(np.abs(corners @ right) / wide, np.abs(corners @ up) / high) + corners @ d))
    return {
        "quarter": (tuple(c + d * far), c, 42, None),
        "front": ((c[0], c[1] - r * 5, c[2]), c, 50, fit * 1.78),
        "back": ((c[0], c[1] + r * 5, c[2]), c, 50, fit * 1.78),
        "side": ((c[0] + r * 5, c[1], c[2]), c, 50, fit * 1.78),
        "top": ((c[0], c[1] - 0.01, c[2] + r * 5), c, 50, max(s[0], s[1] * 1.78) * 1.15),
        "hero": ((c[0] + r * 1.55, c[1] - r * 2.45, lo[2] + s[2] * 0.22), (c[0], c[1], lo[2] + s[2] * 0.47), 42, None),
        "hero2": ((c[0] - r * 1.7, c[1] - r * 2.1, lo[2] + s[2] * 0.9), (c[0], c[1], lo[2] + s[2] * 0.45), 42, None),
        "rear": ((c[0] - r * 1.6, c[1] + r * 2.2, lo[2] + s[2] * 0.7), (c[0], c[1], lo[2] + s[2] * 0.47), 42, None),
        "head": None,
    }


def lineup(args):
    """Creatures awake side by side at one scale, each with the avatar at its foot, or next to it with `--beside`. `--scale`
    is pixels for a stud, `--turn` degrees away from a view straight into the face, `--wide` the width of the picture in
    pixels (the gap follows). Prints the middle of each creature in pixels, for the captions."""
    import numpy as np
    from mathutils import Matrix
    turn, beside = Matrix.Rotation(math.radians(float(option(args, "--turn", 0))), 4, "Z"), "--beside" in args
    out, lod, scale, gap = os.path.abspath(option(args, "--out", "lineup.png")), int(option(args, "--lod", 1)), float(option(args, "--scale", 6)), float(option(args, "--gap", 30))
    stage.clear()
    row = []
    for text in args[1].split(","):
        ident = find(text)
        module, c, parts, rig = make(ident, lod, rays=12)
        baked = next(k for k in module.clips(rig) if k.name == "ReadyIdle").bake()
        actor = stage.Actor([m for m in parts if not m["dormant"]], c.looks, rig)
        actor.pose(baked, 0)
        ends = []
        for _, o in actor.items:
            o.matrix_world = turn @ o.matrix_world
            v = np.empty(len(o.data.vertices) * 3)
            o.data.vertices.foreach_get("co", v)
            w = np.array(o.matrix_world)
            v = v.reshape(-1, 3) @ w[:3, :3].T + w[:3, 3]
            ends += [v.min(axis=0), v.max(axis=0)]
        row.append((ident, actor, np.min(ends, axis=0), np.max(ends, axis=0)))
    person = 5.0 if beside else 0.0  # studs the avatar takes in the row
    solid = sum(hi[0] - lo[0] + person for _, _, lo, hi in row)
    if "--wide" in args:
        gap = (int(option(args, "--wide", 0)) / scale - solid) / len(row)
    wide, top = solid + gap * (len(row) - 1), max(hi[2] for _, _, _, hi in row)
    w, h = int(round((wide + gap) * scale / 2)) * 2, int((top * 1.1 + 16 * (1 if beside else 3)) * scale / 2) * 2
    stage.setup(wide, width=w, height=h)
    x = 0.0
    for ident, actor, lo, hi in row:
        stage.avatar(at=(x + 2, 0, 0) if beside else (x + (hi[0] - lo[0]) / 2, lo[1] - 10, 0))
        for _, o in actor.items:
            o.matrix_world = Matrix.Translation((x + person - lo[0], 0, 0)) @ o.matrix_world
        print(f"CAPTION {ident} {(x + person + (hi[0] - lo[0]) / 2 + gap / 2) * scale:.0f}", flush=True)
        x += person + (hi[0] - lo[0]) + gap
    k = math.radians(5)
    middle, far = (wide / 2, 0, top * 0.5), wide * 3
    stage.aim((middle[0], -far * math.cos(k), middle[2] + far * math.sin(k)), middle, ortho=max(w, h) / scale)
    stage.shoot(out)
    print("done", out, w, h, flush=True)


def main():
    args = sys.argv[sys.argv.index("--") + 1:]
    if args[0] == "manifest":
        from creature_forge import manifest
        manifest.run()
        return
    if args[0] == "lineup":
        lineup(args)
        return
    if args[0] == "glb":
        from creature_forge import pack
        pack.glb(find(args[1]), int(option(args, "--lod", 1)), option(args, "--out", os.path.join(stage.CACHE, "glb")))
        return
    if args[0] == "textures":
        from creature_forge import textures
        textures.pack(os.path.join(os.path.dirname(os.path.dirname(ROOT)), "assets", "creature-forge", "textures"), args[1:])
        return
    what, ident = args[0], find(args[1])
    if what == "build":
        from creature_forge import pack
        pack.build(ident, make, load)
        return
    import numpy as np
    out = option(args, "--out", os.path.join(stage.CACHE, "looks"))
    os.makedirs(out, exist_ok=True)
    lod = int(option(args, "--lod", 0))
    stage.clear()
    module, c, parts, rig = make(ident, lod, rays=int(option(args, "--rays", 12)))
    live = [m for m in parts if not m["dormant"]]
    lo, hi = np.min([m["v"].min(axis=0) for m in live], axis=0), np.max([m["v"].max(axis=0) for m in live], axis=0)
    size = float(np.linalg.norm(hi - lo))
    w, h = (int(x) for x in option(args, "--size", "960x540").split("x"))
    stage.setup(size, width=w, height=h)
    beside = np.array([lo[0] - 3 if size < 60 else lo[0] * 0.55, lo[1] - 2, 0.0])  # where the avatar stands for scale
    views = cameras(np.minimum(lo, beside - (1.2, 0.5, 0)), np.maximum(hi, beside + (1.2, 0.5, 5))) if what == "look" else cameras(lo, hi)
    views.update(getattr(module, "VIEWS", {}))
    paths = []
    if what == "look":
        actor = stage.Actor(live if "--dormant" not in args else parts, c.looks, rig)
        stage.avatar(at=tuple(beside))
        names = option(args, "--views", "hero,front,side,back").split(",")
        for name in names:
            p, t, lens, ortho = views[name]
            stage.aim(p, t, lens, ortho)
            path = os.path.join(out, f"{ident}_{name}.png")
            stage.shoot(path)
            paths.append(path)
        stage.sheet(paths, min(2, len(paths)), os.path.join(out, f"{ident}_look.png"))
    elif what == "clip":
        clips = {x.name: x for x in module.clips(rig)}
        actor = stage.Actor(live if "--bare" in args else parts, c.looks, rig)
        stage.avatar(at=getattr(module, "AVATAR", (lo[0] * 0.55, lo[1] - size * 0.5, 0)))
        baked = clips[args[2]].bake()
        for name in option(args, "--view", "hero").split(","):
            p, t, lens, ortho = views[name]
            stage.aim(p, t, lens, ortho)
            for s in args[3].split(","):
                actor.pose(baked, float(s))
                path = os.path.join(out, f"{ident}_{args[2]}_{name}_{s}.png")
                stage.shoot(path)
                paths.append(path)
        stage.sheet(paths, int(option(args, "--columns", 3)), os.path.join(out, f"{ident}_clip.png"))
    print("done", out, flush=True)


main()
