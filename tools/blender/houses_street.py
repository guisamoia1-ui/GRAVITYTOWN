"""Two streets of finished houses, near and far, to compare them: `blend.sh houses_street [HouseStreetA ...]` (nothing is saved)."""
import os
import sys
sys.path.insert(0, os.path.dirname(__file__))
from houses_lib import *

WIDE = {"VA1": 15, "VA2": 13, "VA3": 20, "VA4": 17, "VA5": 16, "VA6": 21, "VA7": 13, "VA8": 17, "VB1": 13, "VB2": 16, "VB3": 17, "VB4": 11, "VC1": 28, "VC2": 24, "VC3": 26, "VC4": 22,
        "VT1": 24, "VT2": 24, "VT3": 24, "VT4": 24, "VD1": 18, "VD2": 15, "VD3": 22, "VD4": 14,
        "VE1": 14, "VE2": 20, "VE3": 18, "VE4": 20, "VE5": 23, "VE6": 22, "VE7": 20, "VE8": 16}


def row(names, y, yaw, x=0.0, far="", gap=1.5):
    parts = []
    for n in names:
        x += WIDE[n] / 2
        parts.append((n + far, x, y, 0, yaw))
        x += WIDE[n] / 2 + gap
    return parts


STREETS = {"HouseStreetA": (["VA1", "VA4", "VA2", "VA6", "VA8"], ["VA7", "VA3", "VA5", "VB2", "VC3"]),
           "HouseStreetB": (["VB1", "VD1", "VC1", "VB3", "VT4"], ["VB4", "VD3", "VD2", "VC2", "VC4"])}
PEOPLE = [(10, 3, 0), (16, -5, 0), (24, 6, 0), (34, -2, 0), (38, 4, 0), (52, -7, 0), (60, 2, 0)]

if __name__ == "__main__":
    for name, (left, right) in STREETS.items():
        for far in ("", ".far"):
            if wanted(name):
                reset()
                parts = row(left, 17, 0, 0, far) + row(right, -17, 180, 0, far)
                eye, over = ((-9, -3, 6.5), (46, 1.5, 11), 24), ((-34, -44, 62), (38, 0, 6), 30)
                show(name + far.replace(".", "-"), parts, [eye, over], PEOPLE, (1280, 720), 48)
