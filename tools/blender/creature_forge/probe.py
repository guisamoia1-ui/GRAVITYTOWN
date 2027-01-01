"""CREATURE FORGE: prints where joints stand in a named pose of a module, without baking anything.

    blender -b --factory-startup -P tools/blender/creature_forge/probe.py -- <ID> <POSE> [joint,joint,...]
"""
import importlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import numpy as np  # noqa: E402

from creature_forge import forge, motion  # noqa: E402


if __name__ == "__main__":
    ident, name, *only = sys.argv[sys.argv.index("--") + 1:]
    found = [f[:-3] for f in os.listdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "creatures")) if ident.lower() in f]
    m = importlib.import_module("creature_forge.creatures." + found[0])
    c = forge.Creature("GT_B00", 2, m.SEED, m.looks(), reach=m.REACH)
    m.build(c)
    rig = motion.Rig(c, m.LEGS)
    R, T = motion.stand(rig, getattr(m, name))
    for n in only[0].split(",") if only else rig.order:
        print(f"{n:10s} {np.round(T[rig.index[n]], 1)}")
