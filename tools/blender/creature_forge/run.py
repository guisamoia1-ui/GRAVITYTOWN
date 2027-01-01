"""CREATURE FORGE, command line. From the root of the repository:

    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- look  <ID> [--lod 0] [--views hero,front,side,back] [--out folder]
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- clip  <ID> <Clip> <t,t,...> [--view hero]
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- build <ID>
    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- textures
"""
import importlib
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
    return {
        "front": ((c[0], c[1] - r * 5, c[2]), c, 50, fit * 1.78),
        "back": ((c[0], c[1] + r * 5, c[2]), c, 50, fit * 1.78),
        "side": ((c[0] + r * 5, c[1], c[2]), c, 50, fit * 1.78),
        "top": ((c[0], c[1] - 0.01, c[2] + r * 5), c, 50, max(s[0], s[1] * 1.78) * 1.15),
        "hero": ((c[0] + r * 1.55, c[1] - r * 2.45, lo[2] + s[2] * 0.22), (c[0], c[1], lo[2] + s[2] * 0.47), 42, None),
        "hero2": ((c[0] - r * 1.7, c[1] - r * 2.1, lo[2] + s[2] * 0.9), (c[0], c[1], lo[2] + s[2] * 0.45), 42, None),
        "rear": ((c[0] - r * 1.6, c[1] + r * 2.2, lo[2] + s[2] * 0.7), (c[0], c[1], lo[2] + s[2] * 0.47), 42, None),
        "head": None,
    }


def main():
    args = sys.argv[sys.argv.index("--") + 1:]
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
    views = cameras(lo, hi)
    views.update(getattr(module, "VIEWS", {}))
    paths = []
    if what == "look":
        actor = stage.Actor(live if "--dormant" not in args else parts, c.looks, rig)
        stage.avatar(at=(lo[0] - 3 if size < 60 else lo[0] * 0.55, lo[1] - 2, 0))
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
