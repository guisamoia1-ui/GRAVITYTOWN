"""A sheet of the shared kit, to look at it: `blend.sh arcade`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from kit import *

if __name__ == "__main__":
    reset()
    m = Model("KitSheet")
    for i in range(3):
        x = -12 + i * 12
        arch(m, (x, 0, 10), 12, 8.2, 4.7, 0, 1.6)
        column(m, x - 6, 0, 0, 10)
    column(m, 30, 0, 0, 10)
    column(m, 18 + 12, 0, 0, 10)
    arch(m, (24, 0, 10), 12, 9.6, 4.5, 0, 1.6, "pointed")
    cornice(m, [(-18, 0.8, 18.2), (-18, -0.8, 18.2), (18, -0.8, 18.2), (18, 0.8, 18.2)][::1], size=1.4)
    balustrade(m, [(-18, -9, 0), (0, -9, 0)], style="brass")
    balustrade(m, [(3, -9, 0), (21, -9, 0)], style="stone")
    lantern(m, (24, -9, 0))
    planter(m, (28, -9, 0), hang=True)
    cypress(m, (33, -9, 0))
    planter(m, (-22, -6, 0), 7, 3, flowers=["#f3b3bd", "#f3ead6"])
    banner(m, (-6, -1, 17), 3.4, 8)
    emblem(m, (6, -1.4, 15), 2.6)
    window(m, (12, 0.6, 1), 1.6, 5)
    awning(m, (0, -1, 9.6), 9)
    dome(m, (40, 0, 0), 7, drum=3)
    vines(m, (12, -0.9, 18), (30, -0.9, 19), 6, flowers="#e58fa2")
    top, ends = trunk(m, (48, -6, 0), 9, 0.55, 3)
    for i, e in enumerate(ends + [top]):
        crown(m, e + Vector((0, 0, 1)), (3, 3, 2.3), 30, 1.3, ROSE, seed=i)
    stairs(m, (40, -14, 0), 10, 5, 8, 8)
    m.save(tess=4, preview=[((14, -58, 16), (12, 0, 8), 28), ((-14, -26, 6), (-6, 0, 9), 28), ((34, -36, 9), (36, 0, 7), 28)])
