"""Previews only: the rim of an island put together from the curtains, the falls and the spikes. `blend.sh rock_scene`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from rock import *


def rim(names, radius=250.0, step=70.0, sink=0.0):
    """Places curtains side by side along the outer rim (a circle around (0, radius)); returns rows for `assemble`."""
    rows = []
    for i, name in enumerate(names):
        a = (i - (len(names) - 1) / 2) * step / radius
        rows.append((name, radius * math.sin(a), radius - radius * math.cos(a), sink, math.degrees(a)))
    return rows


def at_rim(name, s, radius=250.0, out=6.5, z=0.0):
    a = s / radius
    r = radius + out
    return (name, r * math.sin(a), radius - r * math.cos(a), z, math.degrees(a))


if __name__ == "__main__":
    reset()
    order = ["CliffD", "CliffB", "CliffE", "CliffA", "CliffF"]
    parts = rim(order) + [at_rim("FallGreat", 37), at_rim("FallTall", -104), ("SpikeA", 30, 70, -52, 20), ("SpikeB", -60, 66, -46, 70), ("SpikeC", 96, 84, -50, 120)]
    extra = [p for p in (("RockIsletA", -190, -40, -30, 0), ("RockIsletB", 210, -30, -60, 40)) if os.path.exists(os.path.join(OUT, p[0] + ".gtb"))]
    who = [(q[1] * 0.985, q[2] + 3, 0.1) for q in rim(order)]
    if wanted("RockScene"):
        assemble("RockScene", parts + extra, [((-150, -430, 20), (0, 0, -92), 34), ((66, -96, 16), (18, 0, -26), 26), ((30, -120, -150), (0, 30, -60), 24)], people=who, floor=False, samples=64)
    if wanted("RockSceneIn"):  # an inner rim: the middle of the circle lies before the cliff
        rows, R, step = [], 250.0, 74.0
        for i, name in enumerate(["CliffF", "CliffC", "CliffB", "CliffA"]):
            a = (i - 1.5) * step / R
            rows.append((name, R * math.sin(a), R * math.cos(a) - R, 0, -math.degrees(a)))
        a = 0.5 * step / R + 37 / R
        rows.append(("FallTwin", (R - 6.5) * math.sin(0), (R - 6.5) * math.cos(0) - R, 0, 0))
        assemble("RockSceneIn", rows, [((-60, -330, 30), (0, -10, -80), 34), ((10, -90, 40), (0, 0, -10), 24)], people=[(q[1] * 1.02, q[2] + 4, 0.1) for q in rows[:4]], floor=False, samples=48)
    if wanted("RockSceneFar"):
        far = [(n + ".far" if os.path.exists(os.path.join(OUT, n + ".far.gtb")) else n, x, y, z, a) for n, x, y, z, a in parts]
        assemble("RockSceneFar", far, [((-150, -430, 20), (0, 0, -92), 34)], people=who, floor=False, samples=48)
