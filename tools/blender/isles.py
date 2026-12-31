"""The distant islands of the ascending spiral, as landscapes in the sky of Gravity Town: `blend.sh isles [Name ...]`.
Places: `blend.sh isles Table` writes assets/gravity-town/skyline.json; `blend.sh isles Views` renders what a player sees,
`Portraits` each island through a long lens from the arrival square (all with GT_PREVIEW set).

They are seen a little from below, so grounds rise towards the back and buildings stand near the front edge."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from isles_clay import *

# --- where they stand -------------------------------------------------------------------------------------------------------

HOME = (0.0, -430.0)  # x, z: what the fronts look at


def spiral(angle, out, y):
    a = math.radians(angle)
    return [round(out * math.cos(a)), y, round(-3000 - out * math.sin(a))]


PLACES = [  # asset, place in the axes of the game, scale, turn on top of looking at us
    ("SkylineVerdant", spiral(-34, 2700, 400), 0.8, 0),
    ("SkylineAzure", spiral(19, 2650, 690), 1, 0),
    ("SkylineSunfall", spiral(59.5, 2700, 890), 1.1, 0),
    ("SkylineTempest", spiral(127, 2700, 990), 1.2, 0),
    ("SkylineFrost", spiral(186, 2750, 1040), 0.95, -18),  # these two turn a little to the sun
    ("SkylineMeridian", spiral(214, 4000, 1110), 1, -36),
    ("SkylineCityA", [1730, 310, -540], 1.0, 0),
    ("SkylineCityB", [1230, 120, 120], 1.0, 0),
    ("SkylineCityB", [-1540, 230, 150], 1.2, 0),
    ("SkylineRockA", [1290, 95, -235], 1.0, 0),
    ("SkylineRockC", [700, 190, -1690], 1.2, 0),
    ("SkylineRockB", [-1020, 95, 380], 1.0, 0),
    ("SkylineRockA", [620, 70, 760], 0.9, 40),
    ("SkylineRockC", [-420, 40, 980], 1.1, 0),
    ("SkylineSkiff", [640, 420, -1500], 1.4, 25),
    ("SkylineSkiff", [-760, 300, -1250], 1.2, 0),
    ("SkylineSkiff", [880, 235, -40], 1.0, 60),
]


def table():
    rows = []
    for asset, at, scale, turn in PLACES:
        yaw = math.degrees(math.atan2(HOME[0] - at[0], HOME[1] - at[2])) + turn
        rows.append((asset, at, round((yaw + 180) % 360 - 180, 1), scale))
    return rows


def yaw_of(name):
    """The turn of an island that stands in one place only (its cast shadows are baked for it), else None."""
    turns = [y for a, _, y, _ in table() if a == name]
    return turns[0] if len(turns) == 1 else None


# --- paint --------------------------------------------------------------------------------------------------------------------

def stone_paint(light, middle, dark, warm=None, top=0.0, deep=200.0, bands=None, step=34.0):
    """Rock: facets of three tones, streaks that run down, optional level bands (canyons)."""
    a, b, c, w = hx(light), hx(middle), hx(dark), hx(warm or light)

    def paint(P, N, R, C):
        t = 0.5 + 0.34 * noise(C[:, 0] / 46, C[:, 1] / 46, C[:, 2] / 60, 3) + 0.34 * (R - 0.5) + 0.20 * N[:, 2]
        out = np.where(t[:, None] > 0.5, mix(b, a, np.clip(t * 2 - 1, 0, 1)), mix(c, b, np.clip(t * 2, 0, 1)))
        if bands:
            q = ((C[:, 2] + 9 * noise(C[:, 0] / 70, C[:, 1] / 70, 0, 4)) / step) % len(bands)
            out = mix(np.array([hx(v) for v in bands])[q.astype(int)], out, np.full(len(out), 0.35))
        streak = noise(P[:, 0] / 13, P[:, 1] / 13, P[:, 2] / 120, 5)
        out = out * (1 + 0.10 * streak[:, None])
        return mix(out, w, smooth(0, 60, P[:, 2] - top + 45) * 0.35)
    return paint


def turf_paint(high, low, lip, spots=None, much=0.25):
    """A cap: its top, darker hollows, the hanging lip, and patches of another colour."""
    a, b, c = hx(high), hx(low), hx(lip)

    def paint(P, N, R, C):
        t = 0.5 + 0.5 * noise(C[:, 0] / 40, C[:, 1] / 40, C[:, 2] / 40, 8) + 0.5 * (R - 0.5)
        flat = mix(b, a, np.clip(t, 0, 1))
        side = mix(c * 0.86, mix(c, a, 0.35), np.clip(R + 0.4 * N[:, 2], 0, 1))
        out = np.where((N[:, 2] > 0.45)[:, None], flat, side)
        if spots:
            on = noise(C[:, 0] / 23, C[:, 1] / 23, 0, 12) > 1 - 2 * much
            out = np.where((on & (N[:, 2] > 0.3))[:, None], hx(spots) * (0.92 + 0.16 * R[:, None]), out)
        return out
    return paint


def leaf_paint(under, middle, top, sun, z0, z1):
    def paint(P, N, R, C):
        t = smooth(z0, z1, C[:, 2]) * 0.45 + 0.42 * (N[:, 2] * 0.5 + 0.5) + 0.26 * (R - 0.5) + 0.12 * noise(C[:, 0] / 26, C[:, 1] / 26, C[:, 2] / 26, 2)
        lean = N @ SUN
        t = t + 0.14 * lean
        return ramp(t, (0.12, under), (0.42, middle), (0.68, top), (0.92, sun))
    return paint


# --- 2, Verdant Crown -----------------------------------------------------------------------------------------------------------

def bark(low, middle, high, sun, scale=12):
    def paint(P, N, R, C):
        return ramp(0.5 + 0.55 * noise(C[:, 0] / scale, C[:, 1] / scale, C[:, 2] / (scale * 4), 6) + 0.4 * (R - 0.5) + 0.2 * N[:, 2], (0.1, low), (0.45, middle), (0.75, high), (1.0, sun))
    return paint


def verdant():
    s = Isle("SkylineVerdant", yaw_of("SkylineVerdant"), 2)
    lo, hi = (-440, -330, -330), (440, 280, 300)
    rock, turf, wood = Clay(lo, hi, 5), Clay(lo, hi, 5), Clay((-440, -330, -190), (440, 280, 480), 4.5)

    def hill(x, y):
        return 74 * np.exp(-(((x - 50) / 135) ** 2 + ((y - 40) / 120) ** 2)) + 0.16 * np.clip(y, -100, 200)

    def crown(x, y):  # the plates sweep up to points at the outer rim, and towards the back
        return 78 * np.clip((np.abs(x - 30) - 185) / 215, 0, 1.25) ** 2 + 0.2 * np.clip(y + 20, -120, 200)
    plates = [((50, 40), (215, 175), 18, 275, 12, hill, 11), ((-268, -95), (142, 100), -26, 185, 8, crown, 23), ((-245, 120), (130, 88), 66, 150, 7, crown, 35),
              ((282, -92), (132, 96), -40, 205, 8, crown, 41), ((305, 105), (108, 78), 48, 150, 6, crown, 52), ((-10, -205), (98, 58), -62, 120, 6, hill, 63)]
    for at, r, top, deep, spikes, rise, seed in plates:
        land(rock, turf, at, r, top, deep, seed, spikes, lobes=0.24, rise=rise, lip=20, over=12)
    seedling = Clay((90, -320, -230), (210, -200, -60), 4)
    land(seedling, None, (150, -262), (36, 30), -118, 84, 71, 3, lobes=0.1, base=8)  # the seed that floats alone
    # the tree: a trunk of twisted strands, roots over every plate, seven limbs
    tusk(wood, [(50, 40, 40), (54, 38, 140), (46, 36, 250)], [78, 52, 46], 10, bump=0.12, grain=26)
    for i in range(7):
        g = i * 2 * math.pi / 7
        line = [(50 + math.cos(g + t * 1.7) * (80 - 42 * t ** 0.6), 38 + math.sin(g + t * 1.7) * (80 - 42 * t ** 0.6), 34 + 220 * t) for t in (0, 0.2, 0.45, 0.7, 1)]
        tusk(wood, line, [25, 19, 17, 18, 21], 9, bump=0.08)
    roots = [[(10, 10, 100), (-90, -50, 62), (-180, -105, 12), (-280, -165, 6), (-335, -190, -90)], [(95, 5, 95), (180, -65, 46), (262, -120, -12), (330, -172, -10), (352, -190, -130)],
             [(40, -20, 95), (10, -110, 38), (-26, -196, -40), (-58, -248, -66), (-64, -262, -160)], [(0, 60, 110), (-120, 92, 100), (-230, 100, 98), (-330, 70, 118), (-372, 50, 10)],
             [(105, 50, 105), (210, 78, 84), (310, 82, 82), (392, 60, 104), (412, 44, -10)], [(80, -15, 92), (118, -110, 40), (132, -190, -10), (128, -214, -110)], [(20, -10, 100), (-60, -95, 36), (-120, -150, -4), (-140, -168, -110)]]
    for i, line in enumerate(roots):
        tusk(wood, line, [30, 19, 15, 12, 4] if len(line) == 5 else [27, 17, 13, 4], 16, bump=0.16, grain=20, seed=i)
    crowns = []
    for i in range(46):
        q = math.sqrt((i + 0.4) / 46)
        g = i * 2.39996 + 0.6
        x, y = 50 + 278 * q * math.cos(g), 34 + 200 * q * math.sin(g)
        z = 340 + 132 * (1 - q ** 2.1) + s.rng.uniform(-14, 14)
        crowns.append((x, y, z, tuple(v * s.rng.uniform(0.82, 1.22) for v in (82 - 24 * q, 76 - 20 * q, 55 - 13 * q))))
    for x, y, z in ((-228, -60, 288), (-150, -140, 296), (0, -180, 290), (170, -150, 284), (300, -70, 292), (340, 60, 306), (-250, 60, 310)):
        crowns.append((x, y, z, (58, 50, 27)))
    for x, y, z in ((-200, -40, 316), (-120, -120, 318), (170, -110, 314), (270, -20, 318), (210, 120, 338), (-110, 130, 338)):
        mid = (50 + (x - 50) * 0.42, 36 + (y - 36) * 0.42, 262 + 0.18 * (z - 262))
        tusk(wood, [(50 + (x - 50) * 0.10, 36 + (y - 36) * 0.10, 222), mid, (x, y, z)], [33, 23, 8], 9, bump=0.12)
    bushes = [(-330, -100, 34), (-290, -50, 40), (-238, -140, 26), (-370, -70, 26), (-300, 120, 34), (-250, 90, 26), (-200, 150, 34), (-340, 90, 24), (340, -60, 38), (300, -120, 26),
              (372, -90, 30), (232, -50, 28), (330, 90, 34), (290, 60, 24), (380, 110, 28), (-50, -190, 26), (40, -204, 24), (-90, -90, 28), (170, -40, 26)]
    crowns += [(x, y, (turf.top(x, y) or 0) + r * 0.55, (r * 1.25, r * 1.15, r * 0.85)) for x, y, r in bushes] + [(150, -262, -92, (46, 42, 32))]
    s.clay(rock, 2300, stone_paint("#d8b098", "#93708f", "#493d82", "#8c8a52", 0, 300), [(turf, 6)])
    s.clay(seedling, 60, stone_paint("#d8b098", "#93708f", "#493d82", "#8c8a52", -110, 80))
    s.clay(turf, 1150, turf_paint("#b2e650", "#66bb38", "#58b13e", "#e2ee84", 0.10), [(rock, 7)], bake=0.7)
    s.clay(wood, 1650, bark("#5d3f50", "#94633e", "#c98f50", "#efc478"), [(rock, 9)])
    s.puffs(crowns, leaf_paint("#15614a", "#2a9440", "#6fcb36", "#d2ee5c", 260, 520), [(turf, 4)], jag=0.17, small=36)
    s.orb((50, 34, 356), 100, "#1a5f45", segments=14, rings=6, scale=(2.35, 1.7, 0.95), high="#2f9440")  # no sky through the crown
    # the light in its crotch
    s.orb((54, 6, 270), 62, "#ffe9b8", "LampLit", 12, 7, (1.25, 0.6, 1.15), high="#fff6dc")
    for x, y, z, r, h in ((8, -4, 268, 13, 62), (58, -20, 262, 15, 74), (108, -2, 270, 13, 60)):
        s.prism((x, y, z), (x + (x - 56) * 0.22, y - 4, z + h), r, 0, 5, "#fff2c8", "#ffffff", mat="LampLit")
        s.prism((x, y, z), (x, y, z - h * 0.6), r, 0, 5, "#fff2c8", "#ffe0a0", mat="LampLit")
    s.glow((56, -46, 268), "#ffc24a", 250, 1.0)
    s.icicle((150, -262, -176), 13, 56, "#ffd98a", "#fff0c0")
    s.glow((150, -262, -190), "#ffcf70", 90, 0.8)
    for x, y, w, d in ((-196, -130, 26, 210), (-318, -120, 16, 150), (292, -130, 28, 240), (-130, 60, 28, 120), (214, -110, 16, 120), (36, -210, 16, 140), (372, 60, 16, 170), (-300, 80, 16, 80)):
        a, b, c = turf.brink(x, y)
        s.fall((a, b, c - 1), w, d)
    for x, y, r in ((-262, -128, 16), (-262, 78, 16), (262, -130, 15), (308, 64, 13), (-8, -222, 11)):
        s.dome((x, y, turf.top(x, y) - 4), r * 1.5, 0.9, 8)
    for x, y, r, h in ((-238, -118, 8, 50), (-286, 78, 8, 54), (284, -136, 8, 54), (330, 60, 7, 44), (-286, -134, 7, 38), (16, -226, 6, 34)):
        s.tower((x, y, turf.top(x, y) - 4), r * 1.4, h * 1.5)
    s.save(reach=150, foot=(-90, -300))


# --- 3, Azure Sanctum -------------------------------------------------------------------------------------------------------------

def coral(s, x, y, z, size, colour, count=7, seed=0):
    """A tuft of coral: fingers that spread from one foot."""
    rng = np.random.default_rng(seed)
    for i in range(count):
        g = i * 2.39996 + rng.uniform(-0.3, 0.3)
        q = 0.22 + 0.55 * (i / count)
        h = size * rng.uniform(0.75, 1.15) * (1 - 0.35 * (i / count))
        d = (math.cos(g) * q * size, math.sin(g) * q * size)
        s.prism((x + d[0] * 0.2, y + d[1] * 0.2, z - size * 0.12), (x + d[0], y + d[1], z + h), size * 0.2, 0, 4, mix(colour, "#6a3c86", 0.38), mix(colour, "#fff0f0", 0.42), bake=0.7)


def shell(s, x, y, z, r, tint="#f6b7a8", tall=1.0, ribs=0.13, drum=0.35):
    """A house of the Sanctum: a ribbed white shell."""
    s.dome((x, y, z), r, drum, 14, wall="#fbf4ea", roof="#f7e6dc", ribs=ribs, tall=tall, foot="#c9cfe6", tip="#f0c878")
    s.openings((x, y - r * 0.96, z), r * 1.1, 3 if r > 20 else 1, r * 0.24, r * 0.42, "#2d86b0")


BLOOM = (("#8e2f96", "#ee4f9c", "#ff8fbc", "#ffe2ec"), ("#6a35a6", "#b45ade", "#dc98f4", "#f8e4ff"), ("#b23c72", "#ff6f6c", "#ffa98c", "#ffe6d0"))


def bloom(s, spots, hide=()):
    """Gardens of coral: clumps in three colours. spots: x, y, z, size, colour."""
    for k in range(3):
        a, b, c, d = BLOOM[k]
        clumps = [(x + math.cos(i * 2.4 + x) * r * 0.72 * (i > 0), y + math.sin(i * 2.4 + x) * r * 0.6 * (i > 0), z + r * (0.5 if i == 0 else 0.2), (r * (0.95 if i == 0 else 0.6), r * (0.9 if i == 0 else 0.6), r * (0.85 if i == 0 else 0.55)))
                  for x, y, z, r, q in spots if q == k for i in range(4)]

        def paint(P, N, R, C):
            t = 0.42 + 0.42 * N[:, 2] + 0.5 * (R - 0.5) + 0.2 * (N @ SUN)
            return ramp(t, (0.0, a), (0.36, b), (0.7, c), (1.0, d))
        if clumps:
            s.puffs(clumps, paint, hide, jag=0.26, small=99, bake=0.7)


def azure():
    s = Isle("SkylineAzure", yaw_of("SkylineAzure"), 3)
    lo, hi = (-420, -290, -300), (420, 260, 440)
    rock, turf, arch = Clay(lo, hi, 5), Clay(lo, hi, 5), Clay(lo, hi, 4.6)

    def bowl(x, y):
        return 0.15 * np.clip(y + 40, -100, 220) + 30 * np.clip((np.abs(x) - 170) / 200, 0, 1.2) ** 2
    for at, r, top, deep, spikes, seed in (((0, 20), (235, 165), 0, 245, 12, 5), ((-252, -48), (138, 106), 22, 185, 8, 16), ((262, 24), (128, 98), 14, 165, 8, 27), ((40, -168), (128, 62), -34, 115, 7, 38), ((-120, -190), (62, 36), -78, 78, 4, 49)):
        land(rock, turf, at, r, top, deep, seed, spikes, lobes=0.22, rise=bowl, lip=17, over=11)
    ball, R = np.array([4.0, 6.0, 214.0]), 156.0
    # the arches of coral that hold it: two great ones on two feet each, two small ones in front
    lines = [([(-282, 30, 0), (-352, 34, 130), (-326, 20, 270), (-218, -14, 366), (-58, -96, 398)], [42, 38, 33, 25, 4]), ([(300, 40, 0), (358, 40, 110), (338, 26, 236), (250, -10, 322), (126, -84, 360)], [38, 34, 29, 21, 4]),
             ([(-206, -100, 0), (-240, -108, 62), (-200, -132, 114), (-116, -168, 128)], [22, 18, 13, 3]), ([(330, -40, 0), (376, -46, 48), (354, -58, 100), (290, -74, 116)], [18, 15, 11, 3]),
             ([(-206, 20, 6), (-262, 20, 74), (-330, 26, 168)], [24, 19, 17]), ([(236, 40, 6), (290, 36, 66), (344, 34, 146)], [21, 17, 15])]
    for i, (p, r) in enumerate(lines):
        tusk(arch, p, r, 20, 1.3, bump=0.10, grain=30, plates=0.12, step=40, seed=i)

    def pink(P, N, R_, C):
        t = 0.5 + 0.4 * N[:, 2] + 0.3 * (R_ - 0.5) + 0.25 * noise(C[:, 0] / 30, C[:, 1] / 30, C[:, 2] / 30, 5) - 0.2 * N[:, 1]
        return ramp(t, (0.05, "#b04a92"), (0.35, "#f0707e"), (0.65, "#ffa08c"), (0.95, "#ffe4cc"))
    s.clay(rock, 1800, stone_paint("#e0b4a6", "#97749e", "#42408c", "#5fae9c", 0, 260), [(turf, 6)])
    s.clay(turf, 850, turf_paint("#8ff0c0", "#4fcaa2", "#55c79a", "#fff2d8", 0.34), [(rock, 7)], bake=0.55)
    s.clay(arch, 1500, pink, [(rock, 8), (turf, 6)], bake=0.7)

    # the ocean itself: deep in its middle, light at its rim and on the side of the sun, with slow bands of current
    v, f = _sphere(ball, R, 32, 21)
    d = (v - ball) / R
    front = np.clip(-d[:, 1] * 0.985 - d[:, 2] * 0.17, 0, 1)
    band = noise(d[:, 0] * 2.1 + 0.9 * noise(d[:, 0] * 2, d[:, 1] * 2, d[:, 2] * 2, 3), d[:, 1] * 2.1, d[:, 2] * 5.2, 6)
    c = ramp(1 - front, (0.0, "#06a4cc"), (0.35, "#0cb4d4"), (0.62, "#22d0dc"), (0.82, "#8cf6ea"), (1.0, "#f0fffa"))
    c = mix(c, "#74fae4", smooth(0.12, 0.6, band) * 0.6)
    c = mix(c, "#0668b4", smooth(0.12, 0.6, -band) * 0.6)
    c = mix(c, "#4af0ea", smooth(0.72, 0.98, d @ np.array([0.02, -0.55, -0.83])) * 0.8)
    c = mix(c, "#ffffff", smooth(0.95, 0.99, d @ np.array([-0.40, -0.66, 0.64])) * 0.95)
    s.part(v, f, c, smooth=179, bake=0.05)
    # the great ray that swims in it, and lines of light in the current
    ray = [(-86, 2), (-46, 10), (-20, 14), (-8, 26), (4, 34), (12, 24), (30, 22), (62, 38), (92, 62), (74, 22), (40, 0), (14, -10), (-10, -8), (-34, -4)]
    q = np.array([(x * 1.12 + 16, z * 1.05 - 2) for x, z in ray] + [(22, 10)], float)
    p = np.stack([q[:, 0], -np.sqrt((R + 4) ** 2 - q[:, 0] ** 2 - q[:, 1] ** 2), q[:, 1]], 1) + ball
    s.part(p, [(i, (i + 1) % 14, 14) for i in range(14)], np.vstack([np.tile(hx("#f4ffff"), (14, 1)), hx("#7fb4f0")[None]]), bake=0)
    s.part(p, [(i, 14, (i + 1) % 14) for i in range(14)], np.vstack([np.tile(hx("#f4ffff"), (14, 1)), hx("#7fb4f0")[None]]), bake=0)
    for lat, g0, g1, tilt, w in ((0.62, -2.5, -1.1, 0.16, 9), (0.40, -1.3, -0.45, 0.10, 6), (-0.34, -2.6, -1.7, -0.12, 8), (-0.52, -1.75, -0.7, 0.10, 9), (0.10, -2.75, -2.2, 0.2, 5)):
        line = []
        for i in range(12):
            g = g0 + (g1 - g0) * i / 11
            h = lat + tilt * math.sin(i / 11 * math.pi)
            line.append(ball + (R + 3) * np.array([math.cos(g) * math.cos(h), math.sin(g) * math.cos(h), math.sin(h)]))
        s.ribbon(line, [w * math.sin(math.pi * (0.04 + 0.92 * i / 11)) + 0.3 for i in range(12)], "#ffffff", mat="GlowTeal", double=False)
    # water: down from the ocean into its basin, and up again around it
    s.fall((4, -56, 84), 66, 80, out=0.12, strands=5, rows=5, top="#f4ffff", body="#c4f8f8", deep="#5fdce6", end="#ffffff", torn=0.02)
    s.prism((2, -92, 0), (2, -92, 9), 62, 54, 12, "#ffffff", "#9ff0f0", bake=0.2)
    for g0, turns, r0, r1, z0, z1, w in ((4.05, -0.20, 236, 180, 8, 352, 21), (-0.86, 0.19, 232, 180, 6, 330, 20), (3.75, -0.12, 262, 226, 8, 214, 13), (-0.62, 0.10, 258, 224, 8, 180, 12)):
        line = []
        for i in range(19):
            t = i / 18
            g = g0 + turns * 2 * math.pi * t
            r = r0 + (r1 - r0) * t ** 0.7
            line.append((ball[0] + math.cos(g) * r, ball[1] + math.sin(g) * r * 0.92, z0 + (z1 - z0) * t ** 1.35))
        s.ribbon(line, [w * (0.25 + 1.0 * math.sin(math.pi * min(1, 0.06 + i / 19))) for i in range(19)], ["#8ce4f2", "#e4feff", "#ffffff"], up=(0.94, 0, 0.34 if g0 > 0 else -0.34), bake=0.05, double=False)
    for x, z, r in ((-150, 60, 9), (-178, 112, 7), (176, 84, 9), (192, 140, 7), (-60, 36, 7), (78, 44, 8), (150, 30, 6), (-128, 30, 6)):
        s.orb((x, -120, z), r, "#8ff0f4", segments=6, rings=4, high="#ffffff")
    for x, y, w, d in ((-284, -90, 26, 220), (-200, -100, 14, 150), (250, -20, 26, 190), (340, 10, 14, 150), (40, -180, 38, 200), (-120, -194, 16, 120), (120, -170, 16, 130)):
        a, b, c0 = turf.brink(x, y)
        s.fall((a, b, c0 - 1), w, d, top="#ffffff", body="#a8f2f2", deep="#4fd4e0")
    # shells and spires on the terraces
    for x, y, r in ((-292, -74, 38), (-226, -30, 28), (280, -14, 36), (222, 56, 26), (330, 26, 22), (70, -176, 28), (118, -160, 18), (-120, -194, 17), (-176, 60, 24)):
        shell(s, x, y, turf.top(x, y) - 4, r, drum=0.3)
    for x, y, r, h in ((-256, -92, 8, 84), (-322, -92, 7, 66), (246, -40, 8, 88), (310, -30, 7, 70), (32, -184, 7, 58), (-196, -56, 7, 70)):
        s.tower((x, y, turf.top(x, y) - 4), r, h, wall="#fff8ee", roof="#ff7f86", spire=2.6)
    spots = []
    for x, y, r, k in ((-372, -64, 42, 0), (-346, -112, 34, 2), (-252, -132, 30, 0), (-390, -10, 32, 1), (-160, -84, 26, 1), (156, -84, 28, 0), (196, -40, 24, 1), (310, -56, 28, 2), (362, -10, 34, 0), (384, 34, 28, 1), (4, -204, 24, 0), (152, -176, 24, 1), (-152, -196, 15, 0), (-90, -196, 14, 2)):
        z = turf.top(x, y)
        if z is not None:
            spots.append((x, y, z, r, k))
    for p, r in lines[:2]:  # reefs that grow on the backs of the arches
        a, b = spline(p, r, 10)
        for i in range(2, 10):
            out = a[i] - ball
            out /= np.linalg.norm(out)
            q = a[i] + out * b[i] * 0.75
            spots.append((q[0], q[1] - b[i] * 0.3, q[2] - 4, 12 + b[i] * 0.42 - i % 2 * 3, i % 3))
    bloom(s, spots, [(turf, 6), (arch, 6)])
    for i, (x, y, z, r, k) in enumerate(spots[:14:2]):
        coral(s, x + r * 0.9, y - r * 0.5, z, r * 1.1, BLOOM[k][1], 5, i)
    s.glow(ball + [0, -90, -120], "#35e0e8", 260, 0.35)
    s.save(reach=120, foot=(-80, -245))


def _sphere(at, r, segments, rings):
    ang = np.arange(segments) * 2 * math.pi / segments
    rows = [np.stack([np.cos(ang) * math.cos(g), np.sin(ang) * math.cos(g), np.full(segments, math.sin(g))], 1) for g in (-math.pi / 2 + math.pi * i / rings for i in range(1, rings))]
    v = np.vstack(rows + [np.array([(0, 0, -1), (0, 0, 1)], float)])
    f = []
    k = segments
    for i in range(rings - 2):
        for j in range(k):
            a, b, c, d = i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j
            f += [(a, b, c), (a, c, d)]
    q = (rings - 1) * k
    f += [((i + 1) % k, i, q) for i in range(k)] + [(q - k + i, q - k + (i + 1) % k, q + 1) for i in range(k)]
    return v * r + np.array(at), f


# --- 4, Sunfall ---------------------------------------------------------------------------------------------------------------------

SAND = dict(wall="#fbdca4", foot="#c58a66", dark="#7a3f46")


def sunfall():
    s = Isle("SkylineSunfall", yaw_of("SkylineSunfall"), 4)
    lo, hi = (-480, -280, -320), (480, 240, 480)
    rock, turf, horn = Clay(lo, hi, 5.5), Clay(lo, hi, 5.5), Clay(lo, hi, 5.2)

    def west(x, y):
        return 0.22 * np.clip(y + 60, -60, 160) + 36 * np.clip((-x - 260) / 150, 0, 1.2)

    def east(x, y):
        return 0.22 * np.clip(y + 60, -60, 160) + 30 * np.clip((x - 290) / 130, 0, 1.2)
    for at, r, top, deep, spikes, rise, seed in (((-275, -10), (182, 140), 0, 250, 11, west, 7), ((292, 0), (160, 122), -24, 215, 10, east, 18), ((-60, -168), (170, 64), -62, 150, 8, None, 29), ((176, -176), (96, 48), -92, 110, 5, None, 40)):
        land(rock, turf, at, r, top, deep, seed, spikes, lobes=0.2, rise=rise, lip=13, over=9, strata=4)
    west_line = ([(-300, 60, -30), (-402, 62, 110), (-392, 44, 262), (-300, 16, 384), (-168, -10, 440), (-52, -26, 432)], [104, 96, 80, 58, 31, 3])
    east_line = ([(310, 50, -50), (404, 52, 70), (398, 40, 196), (322, 16, 300), (214, -8, 352), (120, -22, 344)], [92, 84, 68, 47, 25, 3])
    for i, (p, r) in enumerate((west_line, east_line)):
        tusk(horn, p, r, 22, 1.15, bump=0.13, grain=44, plates=0.22, step=52, seed=i)
    horn.strata(36, 5.5, 2)
    # the inner faces are cut into terraces for the cities
    for x, y, w, d, z0, z1 in ((-262, -110, 210, 120, 0, 62), (-300, -84, 190, 110, 62, 118), (-330, -58, 170, 100, 118, 168), (300, -96, 190, 100, -20, 44), (330, -72, 170, 96, 44, 96)):
        horn.put(lambda X, Y, Z: np.maximum(np.maximum(np.abs(X - x) - w / 2, np.abs(Y - y) - d / 2), np.abs(Z - (z0 + z1) / 2) - (z1 - z0) / 2), (x - w, y - d, z0 - 12), (x + w, y + d, z1 + 12), how="cut")
    gold = stone_paint("#ffce78", "#ee9038", "#a84c44", "#ffe0a4", 0, 300, bands=["#f4a544", "#ffd27c", "#dc7a34", "#fbb85a", "#bf5c3a", "#ffdc94"], step=36)
    s.clay(horn, 3700, gold, [(rock, 9), (turf, 8)])
    s.clay(rock, 1800, stone_paint("#f8b466", "#c8703e", "#7a3c5c", "#fad89a", 0, 280, bands=["#e4933e", "#f6bc62", "#bf5f3c", "#e8a250"], step=30), [(turf, 6)])
    s.clay(turf, 650, turf_paint("#ffe08c", "#fac468", "#f8bc60", "#a9c04e", 0.16), [(rock, 7)], bake=0.7)
    # the column of light and the two bands that turn around it
    cx, cy = 26, -4
    s.prism((cx, cy, -60), (cx, cy, 612), 26, 24, 10, "#fffaf0", "#fffaf0", cap=False, mat="LampLit", smooth=50)
    for i in range(7):  # it thins out below, and has a veil around it
        g = i * 2.39996
        d = 8 + 2.4 * i
        s.prism((cx + math.cos(g) * d, cy + math.sin(g) * d, -56), (cx + math.cos(g) * d * 1.3, cy + math.sin(g) * d, -130 - 26 * ((i * 3) % 7)), 11, 0, 5, "#fffaf0", "#ffe6b0", mat="LampLit")
    for dx, z0, z1, w in ((-44, 20, 600, 4.5), (43, -30, 600, 4.5), (-60, 130, 560, 2.6), (59, 90, 590, 2.6)):
        s.prism((cx + dx, cy - 6, z0 + 60), (cx + dx, cy - 6, z1), w, w, 4, "#ffeab8", "#fff4d8", mat="LampLit", cap=False)
        s.prism((cx + dx, cy - 6, z0 + 60), (cx + dx, cy - 6, z0), w, 0, 4, "#ffeab8", "#ffe0a0", mat="LampLit")
    clouds = [(cx + math.cos(i * 2.39996) * 132 * math.sqrt(i / 13), cy + math.sin(i * 2.39996) * 60 * math.sqrt(i / 13), 628 + 10 * math.sin(i * 1.7) - 12 * i / 13, (60 - 1.6 * i, 46 - i, 33 - 1.0 * i)) for i in range(14)]
    s.puffs(clouds, lambda P, N, R, C: ramp(0.5 + 0.5 * N[:, 2] + 0.12 * (R - 0.5), (0.0, "#ffc04a"), (0.34, "#ffd98a"), (0.7, "#fff4dc"), (1.0, "#ffffff")), jag=0.07, small=10, bake=0.15)
    for g0, r, z0, rise, w, t in ((0.5, 104, 150, 86, 17, 0.82), (3.4, 86, 236, 70, 13, 0.78)):
        line = [(cx + math.cos(g0 + i / 24 * t * 6.283) * r, cy + math.sin(g0 + i / 24 * t * 6.283) * r * 0.9, z0 + rise * i / 24) for i in range(25)]
        sizes = [w * (0.25 + 0.9 * math.sin(math.pi * (0.06 + 0.88 * i / 24))) for i in range(25)]
        s.ribbon(line, sizes, ["#d98d4c", "#ffd68c", "#e8a45c"], bake=0.4)
        s.ribbon([(cx + (x - cx) * 0.86, cy + (y - cy) * 0.86, z + 1) for x, y, z in line], [v * 0.8 for v in sizes], ["#fff0b8", "#ffffff", "#fff0b8"], bake=0.2)
        for side in (-0.5, 0.5):
            s.part(*_shelf(line, sizes, cx, cy, side), "#c98248" if side < 0 else "#ffe0a0", bake=0.4)
    # cities: the great gate, terraces of arcades, towers, an aqueduct, ruins on the low table
    def ground(x, y):
        return turf.top(x, y) or -60
    s.house((-236, -118, ground(-236, -118) - 6), (112, 40, 104), 6, roof=None, arches=0, **SAND)
    s.openings((-232, -138, ground(-236, -118)), 34, 1, 34, 84, "#6a3550", 6)
    s.openings((-233, -138.6, ground(-236, -118)), 96, 2, 15, 60, "#c8403c", 6, z=26, pointed=False)
    s.house((-236, -120, ground(-236, -118) + 98), (126, 48, 10), 6, roof="#f4b45e", arches=0, high=0.5, **SAND)
    for i in range(4):
        x = -284 + i * 32.5
        s.prism((x, -146 + i * 3.4, ground(-236, -118) - 6), (x, -146 + i * 3.4, ground(-236, -118) + 98), 5.5, 4.6, 6, "#d59a70", "#ffe9bc", cap=False, bake=0.4)
    for x, y, z, w, h, n, yaw in ((-342, -112, 6, 92, 48, 4, 8), (-300, -84, 60, 170, 42, 7, 6), (-332, -58, 116, 150, 40, 6, 6), (-352, -30, 164, 110, 34, 5, 6), (300, -88, -22, 170, 50, 7, -8), (332, -60, 40, 140, 42, 6, -8), (346, -34, 92, 100, 36, 4, -8), (-60, -176, -64, 60, 30, 2, 0)):
        s.house((x, y, z - 4), (w, 44, h), yaw, roof=None, arches=n, **SAND)
        s.box((x, y, z + h - 4), (w * 1.05, 48, 6), "#ffe6b4", yaw, low="#e0a86c")
    for i in range(5):  # the aqueduct of the eastern bank
        x = 196 + i * 30
        s.box((x, -150, ground(230, -110) - 26), (9, 14, 84), "#fbdca4", low="#c58a66")
    s.box((256, -150, ground(230, -110) + 54), (136, 17, 11), "#ffe9bc", low="#d59a70")
    for x, y, r, h in ((-168, -96, 11, 92), (-196, -60, 9, 120), (-384, -84, 10, 104), (-150, -40, 8, 74), (214, -60, 10, 96), (246, -84, 8, 70), (390, -60, 10, 92), (-96, -190, 9, 62), (-30, -180, 12, 88), (6, -172, 8, 52), (-128, -176, 8, 46), (176, -186, 9, 60), (210, -178, 7, 42), (140, -176, 7, 36)):
        s.tower((x, y, ground(x, y) - 5), r, h, 6, wall="#ffe2ac", foot="#c98c68", roof="#e58a3e" if h > 60 else "#fbd592", spire=0.9, dark="#7a3f46")
    for x, y, r in ((-124, -84, 20), (268, -104, 18), (352, -92, 16), (-62, -186, 15)):
        s.dome((x, y, ground(x, y) - 4), r, 0.8, 10, wall="#ffe2ac", foot="#c98c68", roof="#f0a548")
    for x, y, w, d, water in ((-330, -100, 22, 190, 0), (-190, -90, 16, 150, 1), (360, -60, 20, 170, 0), (240, -80, 14, 130, 1), (-90, -190, 18, 130, 0), (30, -190, 14, 110, 1)):
        a, b, c0 = turf.brink(x, y)
        if water:
            s.fall((a, b, c0 - 1), w, d)
        else:
            s.fall((a, b, c0 - 1), w, d, top="#fff0c0", body="#ffd68c", deep="#eeb060", end="#f0dcc0")
    s.glow((cx, cy, 60), "#ffcf74", 330, 0.42)
    s.glow((cx, cy, 300), "#ffcf74", 330, 0.42)
    s.glow((cx, cy - 30, 575), "#ffd27c", 200, 0.75)
    s.save(reach=160, foot=(-110, -290), shade="#6b4470", feet="#8a78ae")


def _shelf(line, sizes, cx, cy, side):
    """The upper or lower face of a band that turns around a column."""
    v, f = [], []
    for (x, y, z), w in zip(line, sizes):
        for k in (1.0, 0.86):
            v.append((cx + (x - cx) * k, cy + (y - cy) * k, z + w * side * (1.0 if k == 1.0 else 0.8)))
    for i in range(len(line) - 1):
        a, b, c, d = 2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2
        f += [(a, d, c), (a, c, b)] if side > 0 else [(a, c, d), (a, b, c)]
    return v, f


# --- 5, Tempest Veil --------------------------------------------------------------------------------------------------------------------

def bolt(s, a, b, wide, seed, colour="#f1e2ff", steps=7, branch=True):
    """Lightning: a broken band that faces the town."""
    rng = np.random.default_rng(seed)
    a, b = np.array(a, float), np.array(b, float)
    side = np.cross(b - a, (0, 1, 0))
    side /= np.linalg.norm(side)
    p = [a + (b - a) * i / steps + side * (0 if i in (0, steps) else rng.uniform(0.35, 1) * (1 if i % 2 else -1) * np.linalg.norm(b - a) * 0.075) for i in range(steps + 1)]
    w = [wide * (1 - 0.65 * i / steps) for i in range(steps + 1)]
    s.ribbon(p, w, "#ff6cff", up=tuple(side), mat="GlowTeal", bake=0, double=False)
    s.ribbon([q + (0, -2, 0) for q in p], [v * 0.42 for v in w], colour, up=tuple(side), bake=0, double=False)
    if branch:
        k = p[steps // 2]
        bolt(s, k, k + (b - a) * 0.34 + side * np.linalg.norm(b - a) * 0.22 * (1 if seed % 2 else -1), wide * 0.55, seed + 50, colour, 4, False)


def tempest():
    s = Isle("SkylineTempest", yaw_of("SkylineTempest"), 5)
    lo, hi = (-440, -270, -310), (440, 230, 520)
    rock, turf, horn = Clay(lo, hi, 5.5), Clay(lo, hi, 5.5), Clay(lo, hi, 5)

    def up(x, y):
        return 0.2 * np.clip(y + 60, -60, 160)
    for at, r, top, deep, spikes, seed in (((-190, 0), (205, 145), 0, 270, 12, 3), ((236, -40), (150, 104), -44, 200, 9, 14), ((30, -168), (110, 50), -80, 120, 5, 25)):
        land(rock, turf, at, r, top, deep, seed, spikes, lobes=0.26, rise=up, lip=12, over=8, flute=9)
    # three claws that all lean the same way, as if one wind had bent them
    claws = [([(-262, 40, -40), (-364, 44, 104), (-356, 34, 268), (-262, 14, 408), (-112, -6, 488), (62, -20, 500)], [104, 92, 76, 56, 32, 3]),
             ([(196, 40, -70), (118, 44, 40), (128, 38, 168), (206, 22, 268), (312, 4, 316), (424, -8, 306)], [70, 60, 49, 36, 20, 3]),
             ([(262, -86, -70), (214, -90, 8), (232, -94, 82), (292, -100, 128), (366, -106, 128)], [40, 32, 24, 14, 2])]
    for i, (p, r) in enumerate(claws):
        tusk(horn, p, r, 24, 1.05, bump=0.16, grain=36, plates=0.42, step=52, seed=i + 5)
    for x, y, h, lean in ((-120, 40, 130, 34), (-80, 70, 96, 30), (320, 30, 110, 26), (-190, -90, 70, 22), (352, -30, 70, 22)):  # teeth of the same rock
        tusk(horn, [(x, y, -10), (x + lean * 0.2, y, h * 0.55), (x + lean, y, h)], [19, 13, 1.5], 6, 1, plates=0.2, step=24, seed=int(h))
    eye = np.array([-46.0, 10.0, 250.0])
    wheel = []
    for i in range(12):
        g = i * 2.39996
        q = 62 * math.sqrt(i / 12)
        wheel.append((q, g, 40 - 0.8 * i))
    for k in range(3):  # arms of cloud that wind into it
        for i in range(8):
            t = i / 7
            wheel.append((64 + 84 * t, k * 2.0944 + 0.5 - 1.75 * t, 38 - 19 * t))
    wheel = [(eye[0] + math.cos(g) * q, eye[1] + math.sin(g) * q * 0.42 + 12, eye[2] + math.sin(g) * q * 0.72, (r * 1.15, r * 0.8, r * 0.72)) for q, g, r in wheel]
    dark = stone_paint("#a298dc", "#564c9c", "#1e1a4c", "#6a66a8", 0, 300)
    s.clay(horn, 2630, dark, [(rock, 9), (turf, 8)])
    s.clay(rock, 1420, stone_paint("#8f84c8", "#4a3f88", "#1e1a48", "#5f7a78", 0, 300), [(turf, 6)])
    s.clay(turf, 480, turf_paint("#8fa488", "#5c7a72", "#54648a", "#b8b4dc", 0.22), [(rock, 7)], bake=0.7)

    def cloud(P, N, R, C):
        far = np.linalg.norm(C - eye, axis=1)
        t = 0.48 + 0.36 * N[:, 2] + 0.3 * (R - 0.5) + 0.2 * (N @ SUN)
        out = ramp(t, (0.05, "#33246e"), (0.4, "#6a4cb8"), (0.7, "#a58ae6"), (1.0, "#eadcff"))
        return mix(out, "#efc4ff", smooth(96, 30, far) * 0.55)
    s.puffs(wheel, cloud, [(horn, 6)], jag=0.16, small=26, bake=0.7)
    # its eye, open towards the town
    s.orb(eye + [0, -50, -2], 40, "#ff62ff", "GlowTeal", 12, 5, (1.2, 0.25, 0.95))
    star = [(0, -70, 0)]  # a burst of light, flat towards the town
    for i in range(18):
        g, far = i * math.pi / 9 + 0.2, (82, 17, 50, 17, 62, 17)[i % 6]
        star.append((math.cos(g) * far, -66, math.sin(g) * far * 0.85))
    s.part(np.array(star) + eye, [(0, i + 1, (i + 1) % 18 + 1) for i in range(18)], [[hx("#ffffff"), hx("#f0d0ff"), hx("#f0d0ff")]] * 18, bake=0)
    s.glow(eye + [0, -110, 0], "#a858ff", 230, 0.95)
    tips = []
    for x, y, h in ((-230, -110, 150), (-170, -118, 110), (-300, -86, 118), (-60, -60, 128), (190, -100, 120), (300, -112, 96), (20, -176, 108), (76, -170, 76), (330, -60, 130)):
        z = (turf.top(x, y) or -60) - 6
        s.prism((x, y, z), (x, y, z + h * 0.42), 9, 5.5, 5, "#4a4684", "#a39dd8", cap=False, bake=0.5)
        s.prism((x, y, z + h * 0.42), (x, y, z + h), 4.2, 2.2, 4, "#d8d2f4", "#ffffff", cap=False, bake=0.2)
        s.orb((x, y, z + h + 5), 7.5, "#d9b0ff", "Paint", 6, 4, high="#ffffff")
        s.orb((x, y - 1, z + h + 5), 11, "#ff62ff", "GlowTeal", 6, 3, (1.2, 0.3, 0.24))
        s.glow((x, y, z + h + 5), "#a060ff", 60, 0.6)
        tips.append((x, y, z + h + 6))
    for i, (k, w) in enumerate(((0, 13), (3, 10), (4, 12), (6, 10))):
        bolt(s, eye + [0, -80, -10], tips[k], w, i + 1)
    bolt(s, eye + [10, -70, 30], (14, -34, 482), 12, 9)
    bolt(s, (24, -34, 488), (226, -40, 312), 10, 12)
    for x, y, r in ((-256, -84, 17), (-120, -90, 14), (236, -78, 15), (60, -164, 13)):
        s.dome((x, y, (turf.top(x, y) or -60) - 4), r, 1.0, 9, wall="#d9d4f0", roof="#6f62c8", foot="#7d78b4", tip="#e6c37a")
    for x, y, w, d in ((-250, -90, 18, 170), (-110, -90, 14, 140), (250, -90, 16, 150)):
        a, b, c0 = turf.brink(x, y)
        s.fall((a, b, c0 - 1), w, d, out=0.3, top="#f0ecff", body="#b9b8ec", deep="#8a90d8")
    s.glow(eye + [-120, -20, 40], "#8a4cff", 260, 0.7)
    s.glow(eye + [150, -20, -10], "#8a4cff", 200, 0.6)
    s.save(reach=120, dark=0.6, foot=(-90, -300), shade="#1c1a48", feet="#5a5aa6")


# --- 6, Frostveil ---------------------------------------------------------------------------------------------------------------------------

def frost():
    s = Isle("SkylineFrost", yaw_of("SkylineFrost"), 6)
    lo, hi = (-410, -270, -260), (410, 250, 200)
    rock, snow = Clay(lo, hi, 5), Clay(lo, hi, 5)

    def peak(x, y):
        return 78 * np.exp(-(((x - 8) / 150) ** 2 + ((y - 50) / 95) ** 2)) + 0.2 * np.clip(y + 40, -80, 180) + 16 * np.maximum(0, noise(x / 38, y / 38, 0.4, 3))
    for at, r, top, deep, spikes, seed in (((10, 30), (270, 155), 0, 225, 13, 4), ((-266, -20), (112, 90), -22, 150, 7, 15), ((280, 0), (104, 84), -14, 140, 7, 26), ((-70, -160), (128, 54), -46, 120, 6, 37), ((130, -168), (92, 44), -72, 96, 5, 48)):
        land(rock, snow, at, r, top, deep, seed, spikes, lobes=0.24, rise=peak if seed == 4 else None, lip=19, over=11)
    s.clay(rock, 2500, stone_paint("#a4c6f8", "#5c84d8", "#2c3f9c", "#d6ecfb", 0, 240), [(snow, 6)])
    s.clay(snow, 2000, turf_paint("#ffffff", "#f2fbff", "#b0dcff", "#9ce6ff", 0.24), [(rock, 7)], bake=0.16)

    def on(x, y):
        return (snow.top(x, y) or -30) - 8
    big = [(8, 40, 47, 392, 0.02), (-62, 30, 34, 286, -0.10), (76, 36, 36, 306, 0.09), (-22, 2, 27, 214, -0.05), (44, 0, 25, 190, 0.06), (-118, 46, 29, 214, -0.16), (138, 44, 30, 226, 0.17), (-164, 26, 20, 140, -0.24), (184, 26, 22, 158, 0.24), (-92, -12, 19, 128, -0.14), (104, -10, 20, 138, 0.12), (30, 90, 33, 300, 0.03), (-60, 96, 27, 236, -0.08), (110, 96, 27, 240, 0.1)]
    for x, y, r, h, lean in big:
        s.crystal((x, y, on(x, y)), r, h, (lean, -0.03), 6, low="#1f78f0", mid="#7adcff", tip="#ffffff", seam="#ffffff" if h > 180 and y < 80 else None)
    for i in range(46):  # smaller ones, thinning out towards the rim
        g = i * 2.39996
        q = 0.45 + 0.5 * ((i * 0.618) % 1)
        x, y = math.cos(g) * q * 300 + 10, math.sin(g) * q * 130 + 10
        if snow.top(x, y) is None:
            continue
        h = s.rng.uniform(46, 104) * (1.35 - q)
        s.crystal((x, y, on(x, y)), h * 0.17, h, (x / 900 + s.rng.uniform(-0.1, 0.1), -0.06), 5, low="#2f86f0" if i % 3 else "#7a66ec", mid="#94e4ff" if i % 3 else "#c8b4ff", tip="#ffffff")
    for x, y, h, k in ((-318, -10, 130, -0.2), (-280, 20, 170, -0.1), (-246, 0, 110, 0.05), (290, 20, 160, 0.1), (330, 0, 120, 0.2), (256, 0, 100, 0)):
        s.crystal((x, y, on(x, y)), h * 0.15, h, (k, 0), 6, low="#2a7cf0", mid="#86dcff", seam="#ffffff" if h > 140 else None)
    # a white town between them
    for x, y, r, h in ((-40, -60, 11, 104), (10, -74, 13, 132), (62, -62, 11, 98), (-88, -70, 9, 78), (108, -66, 9, 82), (-210, -50, 9, 84), (-256, -66, 8, 66), (230, -40, 9, 82), (-110, -164, 8, 64), (-60, -172, 9, 82), (128, -172, 8, 60)):
        s.tower((x, y, on(x, y)), r, h, 6, wall="#ffffff", foot="#b7cdf0", roof="#4f8fe0", spire=2.2, band="#dff4ff", dark="#4a74c8")
    for x, y, w, h, n in ((10, -84, 120, 44, 6), (-86, -176, 74, 30, 4), (-226, -72, 60, 32, 3)):
        s.house((x, y, on(x, y)), (w, 30, h), wall="#fbfdff", foot="#b7cdf0", roof="#7fb4ee", arches=n, dark="#5a86d4")
    # the frozen fall: columns of ice that stopped on their way down
    x0, y0, z0 = snow.brink(-150, -40)
    for bx, by, wide, long, n in ((-196, -60, 92, 210, 11), (206, -60, 60, 150, 7), (-60, -180, 70, 130, 8)):
        a, b, c = snow.brink(bx, by)
        for i in range(n):
            u = (i + 0.5) / n * 2 - 1
            r = wide / n * s.rng.uniform(0.75, 1.1)
            y = b - 7 * math.cos(u * 1.4) - s.rng.uniform(0, 5)
            h = long * (1 - 0.55 * u * u) * s.rng.uniform(0.72, 1.08)
            col = ("#e6f8ff", "#a8e4ff", "#7ed0ff")[i % 3]
            s.prism((a + u * wide / 2, y + 7, c + 1), (a + u * wide / 2, y, c - h * 0.3), r, r * 1.12, 5, "#ffffff", col, cap=False, bake=0.35)
            s.prism((a + u * wide / 2, y, c - h * 0.3), (a + u * wide / 2, y + 3, c - h), r * 1.12, 0, 5, col, "#4aa8f4", bake=0.35)
    for i in range(34):  # icicles along the lip
        g = i / 34 * math.pi + math.pi
        x = -350 + i * 21.5
        for y in (-40, 0):
            if snow.top(x, y) is not None:
                a, b, c = snow.brink(x, y)
                s.icicle((a, b + 6, c - 16), s.rng.uniform(4, 8), s.rng.uniform(26, 74), "#e6f7ff", "#6fb4ee", 4, bake=0.3)
                break
    # the heart of the ice, hanging under the island
    for x, y, z, r, h, low, tip in ((-30, -96, -128, 32, 158, "#7ff0ff", "#10b8ff"), (-80, -90, -122, 23, 114, "#b89cff", "#5a34f0"), (24, -98, -118, 25, 128, "#8cb0ff", "#2c58ff"), (-2, -120, -112, 15, 78, "#b8ffff", "#1cd2f0")):
        s.prism((x, y, z), (x, y, z + h * 0.34), r, r * 0.2, 5, tip, low, bake=0.05)
        s.prism((x, y, z), (x, y, z - h * 0.66), r, 0, 5, tip, low, bake=0.05)
    s.prism((-30, -124, -140), (-30, -124, -196), 7, 0, 4, "#ffffff", "#c0fff8", mat="GlowTeal")
    s.prism((-30, -124, -140), (-30, -124, -112), 7, 0, 4, "#ffffff", "#c0fff8", mat="GlowTeal")
    s.glow((-30, -130, -130), "#54d8ff", 170, 0.75)
    s.glow((8, -20, 150), "#8fe0ff", 160, 0.25)
    s.save(reach=110, dark=0.6, foot=(-70, -235), shade="#3a4fa8", feet="#7f9ad8")


# --- 7, Meridiano -----------------------------------------------------------------------------------------------------------------------------

def meridian():
    s = Isle("SkylineMeridian", yaw_of("SkylineMeridian"), 7)
    lo, hi = (-390, -260, -240), (390, 260, 500)
    ring, rock, turf = Clay(lo, hi, 4.6), Clay((-200, -150, -240), (220, 150, 110), 4.5), Clay((-200, -150, -240), (220, 150, 110), 4.5)
    middle, tilt = np.array([0.0, 0.0, 150.0]), math.radians(56)
    e1, e2 = np.array([1.0, 0, 0]), np.array([0, math.cos(tilt), math.sin(tilt)])
    axis = np.cross(e1, e2)  # points at the town

    def arc(a0, a1, radius, half, thick, shift=(0, 0, 0), seed=0, chip=14):
        """A piece of a hoop between two angles (degrees), chipped at its ends, with a groove on its face."""
        m0, h = math.radians((a0 + a1) / 2), math.radians(abs(a1 - a0) / 2)

        def one(X, Y, Z):
            x, y, z = X - middle[0] - shift[0], Y - middle[1] - shift[1], Z - middle[2] - shift[2]
            u, v, w = x, y * e2[1] + z * e2[2], y * axis[1] + z * axis[2]
            r = np.sqrt(u * u + v * v) + 1e-3
            g = np.arctan2(v, u) - m0
            g = (g + math.pi) % (2 * math.pi) - math.pi
            body = np.maximum(np.abs(r - radius) - half, np.abs(w) - thick)
            k = (g + m0) / math.radians(30)  # a broad plate every thirty degrees, as on a dial
            k = np.abs(k - np.floor(k + 0.5)) * math.radians(30) * radius
            if chip:
                body = np.minimum(body, np.maximum(np.maximum(np.abs(r - radius) - half * 1.5, np.abs(w) - thick * 1.35), k - 17))
            end = (np.abs(g) - h) * radius + chip * noise(X / 18, Y / 18, Z / 18, seed)
            return np.maximum(body, end)
        ring.put(one)

    def on_ring(a, r, out=0.0, shift=(0, 0, 0)):
        a = math.radians(a)
        return middle + np.array(shift) + e1 * math.cos(a) * r + e2 * math.sin(a) * r + axis * out
    arc(112, 338, 318, 20, 15, seed=1)
    loose = ((345, 357, (7, 0, -4)), (4, 13, (16, -6, 4)), (22, 29, (32, 6, 8)), (39, 45, (38, -10, 26)), (57, 62, (26, 8, 42)), (74, 81, (10, -6, 30)), (90, 104, (-2, 0, 11)))
    for i, (a0, a1, d) in enumerate(loose):
        arc(a0, a1, 318, 20 - i % 3 * 2, 14, d, 2 + i)
    arc(200, 318, 232, 9, 7, seed=20, chip=5)
    arc(28, 118, 232, 9, 7, seed=21, chip=5)
    land(rock, turf, (0, 10), (132, 92), 24, 215, 9, 9, lobes=0.22, lip=12, over=8, rise=lambda x, y: 30 * np.exp(-((x / 60) ** 2 + (y / 50) ** 2)) + 0.12 * y)

    def pale(P, N, R, C):
        t = 0.62 + 0.30 * N[:, 2] + 0.22 * (R - 0.5) + 0.18 * noise(C[:, 0] / 40, C[:, 1] / 40, C[:, 2] / 40, 2)
        near = np.abs(np.linalg.norm(C - middle, axis=1) - 232) < 14
        out = ramp(t, (0.05, "#cbb0f6"), (0.4, "#ffe2ee"), (0.68, "#fff2dc"), (1.0, "#ffffff"))
        return np.where(near[:, None], out * hx("#fff4dc"), out)
    s.clay(ring, 3500, pale, bake=0.25)
    s.clay(rock, 1000, stone_paint("#f2e6f4", "#c2b4e4", "#8f88d0", "#fff4e6", 24, 190), [(turf, 5)], bake=0.6)
    s.clay(turf, 420, turf_paint("#ffffff", "#f8ecf0", "#efe4f6", "#c2f0dc", 0.2), [(rock, 6)], bake=0.4)
    for i in range(12):  # the marks of the hours, each a needle of ivory with a golden foot
        a = i * 30
        if 112 < a < 338:
            p, q = on_ring(a, 344), on_ring(a, 344 + (46 if i % 3 == 0 else 30))
            s.prism(p, q, 8, 0, 5, "#f3d592", "#ffffff", bake=0.2)
            p, q = on_ring(a, 294), on_ring(a, 294 - (30 if i % 3 == 0 else 18))
            s.prism(p, q, 7, 0, 5, "#f3d592", "#ffffff", bake=0.2)
    for x, y, r, deep in ((256, -60, 26, 74), (304, -20, 18, 50), (212, -120, 18, 54), (-226, -84, 20, 60)):  # what has come loose
        c = Clay((x - 50, y - 50, 0), (x + 50, y + 50, 130), 4)
        land(c, None, (x, y), (r, r * 0.8), 100, deep, int(x) % 90 + 90, 3, base=8)
        s.clay(c, 70, stone_paint("#fff8ee", "#dccfee", "#a9a2d6", "#fffaf0", 96, 60), bake=0.6)

    def on(x, y):
        return (turf.top(x, y) or 20) - 4
    look = dict(wall="#fffaf0", foot="#d9cff0", roof="#cdb8f4", band="#f6d48c", bake=0.35)
    for x, y, r, h, k in ((0, 14, 17, 128, 3.0), (-34, -2, 10, 88, 2.8), (36, -4, 10, 96, 2.8), (-66, 10, 9, 70, 2.6), (68, 6, 9, 66, 2.6), (-18, -34, 7, 58, 2.6), (22, -38, 7, 52, 2.6), (-92, -10, 7, 50, 2.4), (92, -6, 7, 46, 2.4)):
        s.tower((x, y, on(x, y)), r, h, 6, spire=k, **look)
    for x, y, w, h, n in ((0, -48, 84, 24, 5), (-62, -28, 44, 26, 3), (62, -26, 44, 22, 3)):
        s.house((x, y, on(x, y)), (w, 22, h), wall="#fffaf0", foot="#d9cff0", roof="#e6d9f8", arches=n, dark="#a094dc", bake=0.35)
    # the light that still turns in the relic
    for z0, z1 in ((300, 352), (300, 268)):
        s.prism((0, -2, z0), (0, -2, z1), 13, 0, 6, "#dffcff", "#ffffff", mat="GlowTeal")
    s.glow((0, -30, 290), "#a8f4ff", 170, 0.3)
    n = 34
    for r0, r1, w, big, lift in ((116, 334, 2.8, 318, 16.5), (204, 314, 1.9, 232, 8.5), (33, 113, 1.9, 232, 8.5)):
        p = np.array([on_ring(r0 + (r1 - r0) * i / n, big, lift) for i in range(n + 1)])
        out = np.array([e1 * math.cos(math.radians(r0 + (r1 - r0) * i / n)) + e2 * math.sin(math.radians(r0 + (r1 - r0) * i / n)) for i in range(n + 1)])
        f = []
        for i in range(n):
            f += [(i, n + 1 + i, n + 2 + i), (i, n + 2 + i, i + 1)]
        v = np.concatenate([p - out * w, p + out * w])
        t = v[np.array(f)]
        if np.cross(t[0, 1] - t[0, 0], t[0, 2] - t[0, 0]) @ axis < 0:
            f = [q[::-1] for q in f]
        s.part(v, f, "#fff0c0", "LampLit")
    s.save(reach=110, dark=0.5, air=0.12, foot=(-10, -200), shade="#9a90dc", feet="#b8b8ec")


# --- small cities, rocks, a skiff ---------------------------------------------------------------------------------------------------------------

IVORY = dict(wall="#fff4e0", foot="#c3cbe4", roof="#2fa8a4", band="#eac57c", dark="#5876b4")


def city_a():
    """The city of the Institute boards: a leaning white dish, needles of ivory, one long point of blue rock."""
    s = Isle("SkylineCityA", None, 8)
    lo, hi = (-150, -110, -170), (150, 110, 60)
    rock, plate = Clay(lo, hi, 3.2), Clay(lo, hi, 2.8)
    tip = math.tan(math.radians(7))

    def lean(x, y):
        return x * tip
    land(rock, None, (0, 6), (92, 62), -2, 146, 6, 10, lobes=0.2, base=14, rise=lean, flute=4)

    def dish(X, Y, Z):
        q = np.sqrt((X / 130) ** 2 + (Y / 82) ** 2)
        z = X * tip + 9 * q ** 3
        return np.maximum((q - 1) * 82, np.abs(Z - z + 3) - (6.5 - 3.4 * q))
    plate.put(dish)
    s.clay(rock, 620, stone_paint("#aebbe0", "#7787bf", "#4a5698", "#dfe4f0", -6, 140), [(plate, 4)])
    s.clay(plate, 330, turf_paint("#fff6e4", "#f0e6d8", "#ffefcc", "#7cc48a", 0.24), bake=0.45)
    for x, y, r, h, k in ((4, 6, 11, 112, 3.0), (-16, 0, 8, 78, 2.6), (22, 2, 8.5, 86, 2.6), (-32, 8, 7, 58, 2.4), (40, 8, 7, 62, 2.4), (-6, -18, 6, 54, 2.2), (14, -20, 6, 48, 2.2), (-48, -4, 5.5, 42, 2.0), (56, -2, 5.5, 44, 2.0), (-64, 6, 5, 30, 2.0), (72, 6, 5, 32, 2.0), (-24, -26, 5, 36, 2.0), (32, -26, 5, 34, 2.0), (-2, 30, 7, 72, 2.4), (-42, 28, 6, 48, 2.2), (46, 28, 6, 54, 2.2)):
        s.tower((x, y, x * tip - 3), r, h, 6, spire=k, **IVORY)
    s.prism((0, 4, -8), (0, 4, 15), 60, 57, 14, "#c3cbe4", "#fff4e0", wide=0.6, bake=0.6)
    s.openings((0, -31.5, -2), 62, 9, 3.6, 12, "#5876b4")
    for x, y, r in ((-78, -14, 11), (84, -14, 10), (0, -38, 12)):
        s.dome((x, y, x * tip - 2), r, 0.7, 9, wall="#fff4e0", roof="#2fa8a4", foot="#c3cbe4")
    for x, y, w, h, n in ((-46, -34, 34, 14, 4), (44, -34, 34, 13, 4), (-92, 8, 22, 10, 2), (98, 8, 22, 10, 2)):
        s.house((x, y, x * tip), (w, 14, h), wall="#fff4e0", foot="#c3cbe4", roof="#2fa8a4", arches=n, dark="#5876b4")
    s.fall((-104, -44, -14), 9, 74, strands=3, rows=4)
    s.fall((62, -62, 6), 8, 60, strands=3, rows=4)
    s.save(reach=46, dark=0.7, foot=(-40, -150), feet="#8f9fd4")


def city_b():
    """A town with one great dome on two tables of rock, joined by a bridge."""
    s = Isle("SkylineCityB", None, 9)
    lo, hi = (-110, -80, -130), (110, 80, 50)
    rock, turf = Clay(lo, hi, 2.8), Clay(lo, hi, 2.8)
    land(rock, turf, (-22, 4), (58, 44), 0, 112, 4, 9, lobes=0.2, base=11, lip=7, over=5, flute=3)
    land(rock, turf, (66, -6), (25, 21), 9, 62, 15, 5, lobes=0.15, base=8, lip=6, over=4, flute=2)
    s.clay(rock, 620, stone_paint("#c4b6d2", "#8c86b8", "#524f92", "#a8b48c", 0, 110), [(turf, 3)])
    s.clay(turf, 330, turf_paint("#a4dc62", "#64b84a", "#5cae4c", "#fff0d8", 0.3), [(rock, 3)], bake=0.7)

    def on(x, y):
        return (turf.top(x, y) or 0) - 2
    s.dome((-22, 6, on(-22, 6)), 23, 0.75, 14, wall="#fff4e0", roof="#2fa8a4", foot="#c3cbe4", tall=1.1)
    s.openings((-22, -16.5, on(-22, -16)), 34, 5, 4, 13, "#5876b4")
    for x, y, r, h, k in ((-48, 6, 5.5, 58, 2.4), (6, 8, 5.5, 66, 2.6), (-36, 26, 5, 74, 2.6), (-6, 28, 5, 52, 2.4), (-62, -6, 4.4, 34, 2.0), (22, -2, 4.4, 38, 2.0), (66, -4, 6, 56, 2.6), (56, -10, 4, 34, 2.2), (78, -8, 4, 30, 2.2)):
        s.tower((x, y, on(x, y)), r, h, 6, spire=k, **IVORY)
    for x, y, w, h, n in ((-46, -24, 22, 11, 3), (-8, -28, 24, 10, 3), (14, -18, 14, 12, 2)):
        s.house((x, y, on(x, y)), (w, 11, h), wall="#fff4e0", foot="#c3cbe4", roof="#2fa8a4", arches=n, dark="#5876b4")
    s.box((40, -2, 1), (30, 7, 6), "#fff4e0", low="#b9c2e0")
    s.puffs([(-68, 8, 6, (9, 8, 8)), (-34, -32, 4, (8, 7, 7)), (4, -34, 3, (7, 6, 6)), (30, 12, 6, (8, 8, 7)), (84, 2, 13, (7, 6, 6)), (50, 6, 12, (6, 6, 6))], leaf_paint("#1d6a4a", "#2f9440", "#74c93e", "#cdea62", 0, 16), small=99)
    a, b, c = turf.brink(-30, -10)
    s.fall((a, b, c), 9, 70, strands=3, rows=4)
    s.save(reach=34, dark=0.7, foot=(-34, -112), feet="#8f93cc")


def rock_small(name, seed, r, deep, extra, colours=("#cdb0a2", "#8f7296", "#4c4386"), rise=None, budget=(230, 110), step=3.0):
    s = Isle(name, None, seed)
    m = max(r) * 1.4 + 14
    lo, hi = (-m, -m, -deep * 1.3 - 10), (m, m, 70)
    rock, turf = Clay(lo, hi, step), Clay(lo, hi, step)
    land(rock, turf, (0, 0), r, 0, deep, seed, 6, lobes=0.24, base=deep * 0.13, lip=8, over=5, rise=rise, flute=3)
    extra(s, rock, turf, lambda x, y: (turf.top(x, y) or 0) - 2)
    s.clay(rock, budget[0], stone_paint(*colours, "#8f9a62", 0, deep), [(turf, 3)])
    s.clay(turf, budget[1], turf_paint("#aee25a", "#62b63e", "#58ad42", "#e4ee8a", 0.12), [(rock, 3)], bake=0.7)
    s.save(reach=40, dark=0.72, foot=(-deep * 0.4, -deep * 1.12), feet="#8a8cc8")


def rock_a():
    def extra(s, rock, turf, on):
        s.prism((8, 4, on(8, 4)), (4, 2, 26), 5, 3, 5, "#6d4a48", "#a87850", cap=False)
        s.puffs([(4, 2, 34, (22, 19, 12)), (-12, -4, 29, (14, 12, 8)), (20, 0, 30, (14, 12, 8))], leaf_paint("#1d6a4a", "#2f9440", "#74c93e", "#cdea62", 18, 48), small=15)
        s.dome((-26, -8, on(-26, -8)), 6, 0.9, 7)
        a, b, c = turf.brink(26, -6)
        s.fall((a, b, c), 8, 58, strands=2, rows=4)
    rock_small("SkylineRockA", 12, (44, 33), 72, extra, budget=(200, 128))


def rock_b():
    def extra(s, rock, turf, on):
        arch = Clay((-60, -30, -10), (60, 30, 70), 2.6)
        tusk(arch, [(-34, 4, -4), (-38, 4, 26), (-18, 2, 50), (10, 0, 52), (30, 0, 32), (32, 0, -4)], [10, 8, 6.5, 6, 6.5, 9], 14, 1.1, bump=0.2, grain=12)
        s.clay(arch, 170, stone_paint("#dcc0aa", "#a2829c", "#5a4c8c", "#9ab860", 60, 60), [(turf, 3)])
        s.puffs([(-34, -8, 8, (11, 10, 9)), (40, 2, 7, (9, 8, 8)), (-14, 2, 58, (10, 8, 5))], leaf_paint("#1d6a4a", "#2f9440", "#74c93e", "#cdea62", 0, 60), small=99)
        a, b, c = turf.brink(0, -4)
        s.fall((a, b, c), 9, 60, strands=2, rows=4)
    rock_small("SkylineRockB", 23, (47, 34), 78, extra, budget=(170, 80))


def rock_c():
    def extra(s, rock, turf, on):
        for x, y, h in ((-10, 4, 26), (-2, 6, 34), (12, 2, 22)):
            s.prism((x, y, on(x, y)), (x, y, on(x, y) + h * 0.4), 1.5, 4.6, 5, "#5a4850", "#237048", cap=False)
            s.prism((x, y, on(x, y) + h * 0.4), (x, y, on(x, y) + h), 4.6, 0, 5, "#237048", "#6fb84c")
        s.dome((2, -8, on(2, -8)), 6.5, 1.0, 8)
        a, b, c = turf.brink(-14, -2)
        s.fall((a, b, c), 5, 34, strands=2, rows=3)
    rock_small("SkylineRockC", 34, (25, 20), 44, extra, budget=(160, 80), step=2)


def skiff():
    """A white and gold airship, its nose to -x: a long hull, a fan of three sails, a lantern at the stern."""
    s = Isle("SkylineSkiff", None, 10)
    n, k = 8, 8
    rows, cols = [], []
    for i in range(n + 1):
        t = i / n
        r = (0.03 + math.sin(math.pi * min(1, t * 0.92 + 0.04)) ** 0.75) * 3.6
        x, z = -20 + 40 * t, 3.4 * (2 * t - 1) ** 2 + (2.4 if t < 0.15 else 0)
        rows.append([(x, math.cos(g) * r * 0.95, z + math.sin(g) * r * (1.0 if math.sin(g) < 0 else 0.45)) for g in (2 * math.pi * j / k for j in range(k))])
        cols.append([hx("#fffaf0") if math.sin(2 * math.pi * j / k) > -0.5 else hx("#d9b46a") for j in range(k)])
    v, f = _loft(rows)
    s.part(v, f, np.array(cols).reshape(-1, 3), smooth=40, bake=0.6)
    s.prism((8, -1, 0.6), (8.6, -1, 4.6), 3.0, 2.0, 7, "#f4ead8", "#2fa8a4")
    for (x0, x1, z0, z1, lean, c) in ((-9, 6, 1.6, 25, 4, "#fffdf6"), (4, 14, 1.8, 18, 5, "#fff3dc"), (-16, -7, 2.4, 14, 3, "#fffdf6")):
        m = 5
        for y in (-0.7, 0.7):
            p = [((x0 + (x1 - x0) * 0) + (x1 - 2 + lean - x0) * (i / m) ** 0.8, y - 0.9 * math.sin(math.pi * i / m), z0 + (z1 - z0) * i / m) for i in range(m + 1)]
            q = [(x1 + lean * i / m * 1.2, y, z0 + (z1 - z0) * i / m) for i in range(m + 1)]
            v = np.array(p + q)
            f = []
            for i in range(m):
                f += [(i, m + 1 + i, m + 2 + i), (i, m + 2 + i, i + 1)]
            if y > 0:
                f = [t[::-1] for t in f]
            s.part(v, f, np.vstack([np.tile(hx(c), (m + 1, 1)), np.tile(hx("#f0d9a2"), (m + 1, 1))]), smooth=60, bake=0)
    for y in (-1, 1):  # wings
        s.part([(-6, y * 3, 0), (10, y * 3, 0), (15, y * 10, 3.0), (10, y * 9.5, 2.4), (-6, y * 3, -0.8), (10, y * 3, -0.8), (15, y * 10, 2.6), (10, y * 9.5, 2.0)], [t if y > 0 else t[::-1] for t in ((0, 1, 2), (0, 2, 3), (5, 4, 6), (4, 7, 6), (0, 3, 7), (0, 7, 4))], "#f2dcae", bake=0.3)
    s.orb((19.4, 0, 4.3), 0.8, "#ffffff", "LampLit", 6, 4)
    s.orb((-2, 0, -3.3), 0.8, "#ffffff", "GlowTeal", 6, 4)
    s.save(reach=8, dark=0.5, air=0.04)


def _loft(rows):
    v, k, n = np.array(rows, float).reshape(-1, 3), len(rows[0]), len(rows)
    f = []
    for i in range(n - 1):
        for j in range(k):
            a, b, c, d = i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j
            f += [(a, c, b), (a, d, c)]
    f += [(0, j, j + 1) for j in range(1, k - 1)] + [((n - 1) * k, (n - 1) * k + j + 1, (n - 1) * k + j) for j in range(1, k - 1)]
    return v, f


# --- main ------------------------------------------------------------------------------------------------------------------------

MAKERS = {"SkylineVerdant": verdant, "SkylineAzure": azure, "SkylineSunfall": sunfall, "SkylineTempest": tempest, "SkylineFrost": frost, "SkylineMeridian": meridian,
          "SkylineCityA": city_a, "SkylineCityB": city_b, "SkylineRockA": rock_a, "SkylineRockB": rock_b, "SkylineRockC": rock_c, "SkylineSkiff": skiff}


def write_table():
    rows = [{"asset": a, "at": at, "yaw": y, "scale": s} for a, at, y, s in table()]
    about = "What stands in the sky around Gravity Town (tools/blender/isles.py): the islands of the ascending spiral, small cities, rocks and skiffs. Game axes: x east, y up, z south; yaw in degrees as CFrame.Angles(0, rad(yaw), 0): the front of a model looks to +z when it is 0. Far proxies without collisions."
    with open(os.path.join(ROOT, "assets", "gravity-town", "skyline.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write('{\n  "about": ' + json.dumps(about) + ',\n  "isles": [\n' + ",\n".join("    " + json.dumps(r) for r in rows) + "\n  ]\n}\n")
    for a, at, y, s in table():
        far = math.hypot(at[0], at[2])
        print("[gt] %-18s %s  yaw %6.1f  scale %.2f  distance %5.0f  bearing %6.1f  height %5.1f degrees" % (a, at, y, s, far, math.degrees(math.atan2(at[0], -at[2])), math.degrees(math.atan2(at[1] - 126, far))))


def stand_in(scene, haze):
    """The heart of our island and the far rims of its two crescents, roughly, for the views to the north."""
    v, f = [], []
    for side in (-1, 1):
        for i in range(12):
            q = len(v)
            for g in (math.radians(16 + 4 * i), math.radians(16 + 4 * i + 3.2)):
                ground = 130 + 115 * (math.cos(g) * 0.5 + 0.5)
                for y in (ground - 40, ground + 20 + 9 * (i * 7 % 4)):
                    v.append((side * math.sin(g) * 560, 560 + math.cos(g) * 480, y))
            f += [(q, q + 2, q + 3, q + 1), (q, q + 1, q + 3, q + 2)]
    me = bpy.data.meshes.new("town")
    me.from_pydata(v, [], f)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=30, matrix=Matrix.Translation((0, 620, 235)))
    for k in range(48):
        g = k * math.pi / 24
        bmesh.ops.create_cube(bm, size=1, matrix=Matrix.Translation((math.cos(g) * 78, 620 + math.sin(g) * 76, 235 + math.sin(g) * 16)) @ Matrix.Rotation(g, 4, "Z") @ Matrix.Diagonal((5, 10.6, 7, 1)))
    heart = bpy.data.meshes.new("heart")
    bm.to_mesh(heart)
    bm.free()
    for m, c in ((me, (0.80, 0.76, 0.70, 1)), (heart, (1.0, 0.95, 0.8, 1))):
        layer = m.color_attributes.new("gt", "BYTE_COLOR", "POINT")
        layer.data.foreach_set("color_srgb", np.tile(np.array(c, np.float32), len(m.vertices)))
        m.materials.append(sky_look("Paint", haze))
        scene.collection.objects.link(bpy.data.objects.new("town", m))


EYES = {  # name: eye, bearing from north to east, pitch, lens
    "North": ((0, 126, 0), 0, 9, 24), "NorthWide": ((0, 126, 0), 0, 9, 14.46), "East": ((0, 126, 0), 82, 5, 24), "West": ((0, 126, 0), -76, 7, 24), "SouthEast": ((0, 126, 0), 135, 1, 24),
    "Institute": ((440, 215, -470), 52, 4, 24), "SouthWest": ((0, 126, 0), -140, 0, 24), "NorthOpen": ((0, 260, -1040), 0, 7, 20)}


def views(names):
    scene = sky_scene(table_have(), extra=stand_in)
    for name in names:
        eye, bearing, pitch, lens = EYES[name]
        b, p = math.radians(bearing), math.radians(pitch)
        way = (math.sin(b) * math.cos(p), math.sin(p), -math.cos(b) * math.cos(p))
        shoot(scene, "View" + name, eye, tuple(e + w * 1000 for e, w in zip(eye, way)), lens)


def table_have():
    return [r for r in table() if os.path.exists(os.path.join(OUT, r[0] + ".gtb"))]


def check():
    """Which of them stand in front of each other, from four places of our island (boxes in the sky, so a little too strict)."""
    for name, eye in (("arrival", (0, 126, 0)), ("institute", (440, 215, -470)), ("western street", (-500, 215, -560)), ("northern rim", (0, 260, -1040))):
        seen = []
        for a, at, yaw, k in table_have():
            v = np.concatenate([p["p"] for p, _ in load(a).values()]) * k
            c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
            w = np.stack([v[:, 0] * c + v[:, 2] * s, v[:, 1], -v[:, 0] * s + v[:, 2] * c], 1) + np.array(at) - np.array(eye)
            mid = math.atan2(at[0] - eye[0], -(at[2] - eye[2]))
            b = np.degrees((np.arctan2(w[:, 0], -w[:, 2]) - mid + math.pi) % (2 * math.pi) - math.pi + mid)
            e = np.degrees(np.arctan2(w[:, 1], np.hypot(w[:, 0], w[:, 2])))
            seen.append((a[7:], b.min(), b.max(), e.min(), e.max()))
        print("[gt] from %s: %s" % (name, "; ".join("%s %.0f..%.0f, up %.0f..%.0f" % r for r in seen if r[2] - r[1] > 7)))
        for i, p in enumerate(seen):
            for q in seen[i + 1:]:
                if min(p[2], q[2]) > max(p[1], q[1]) and min(p[4], q[4]) > max(p[3], q[3]):
                    print("[gt]    %s and %s meet by %.1f x %.1f degrees" % (p[0], q[0], min(p[2], q[2]) - max(p[1], q[1]), min(p[4], q[4]) - max(p[3], q[3])))


if __name__ == "__main__":
    asked = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    reset()
    for name, make in MAKERS.items():
        if not asked or name in asked:
            for o in list(bpy.data.objects):
                bpy.data.objects.remove(o)
            make()
    if not asked or "Table" in asked:
        write_table()
        check()
    have = table_have()
    if PREVIEW and ("Views" in asked or not asked):
        views([n for n in EYES if n in asked] or list(EYES))
    if PREVIEW and have:
        seen = [r for r in have if r[0] in asked] if not ("Portraits" in asked or not asked) else have
        done = set()
        for a, at, y, k in seen:
            if a in done:
                continue
            done.add(a)
            scene = sky_scene([(a, at, y, k)])
            eye = (0, 126, 0)
            far = math.dist(eye, at)
            v = load(a)
            lo = np.min([c[0]["p"].min(0) for c in v.values()], 0) * k
            hi = np.max([c[0]["p"].max(0) for c in v.values()], 0) * k
            span = max(hi[0] - lo[0], (hi[1] - lo[1]) * 1.6) * 1.12
            shoot(scene, a + "-1", eye, (at[0], at[1] + (lo[1] + hi[1]) / 2, at[2]), 36 / 2 / (span / 2 / far), (960, 600))
            if "Turn" in asked:
                shoot(scene, a + "-2", (at[0] * 0.6 - at[2] * 0.35, at[1] + 420 * k, at[2] * 0.6 + at[0] * 0.35), (at[0], at[1] + 40, at[2]), 40, (960, 600))
