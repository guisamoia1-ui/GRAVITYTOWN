"""landmarks_heart: the Orbital Heart of Gravity Town (boards 01-MASTER F, 02-VIEWS, 03-KIT F). A sun of gold in a flower of ivory
petals, three colossal rings that the client leans and turns, and a shaft of light. The origin of every part is the centre of the
sphere. `blend.sh landmarks_heart [HeartOrb ...] [HeartSheet]`."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from landmarks_common import *

R = 44.0
STONE = IVORY  # smooth ivory: joints of masonry would make these colossal things small


def on_sphere(r, lat, lon):
    a, b = math.radians(lat), math.radians(lon)
    return Vector((r * math.cos(a) * math.cos(b), r * math.cos(a) * math.sin(b), r * math.sin(a)))


def petal(m, lon, lat0, lat1, half, rows=6, r=R, thick=1.5):
    """A curved plate of ivory that rises along the sphere from lat0 and ends in a point at lat1, with a hem of brass."""
    lines = []
    for i in range(rows + 1):
        t = i / rows
        w = half * (0.62 + 0.62 * t - 0.2 * t * t) if t < 0.45 else half * 0.86 * math.cos((t - 0.45) / 0.55 * math.pi / 2) ** 0.8
        lat = lat0 + (lat1 - lat0) * t
        w = min(w, 170 / max(1, 12)) if w > 14.6 else w
        lines.append((lat, w))
    left = [on_sphere(r - 0.5, a, lon - w) for a, w in lines]
    mid = [on_sphere(r + 0.55, a, lon) for a, w in lines]
    right = [on_sphere(r - 0.5, a, lon + w) for a, w in lines]
    up = 1 if lat1 > lat0 else -1
    verts, faces, inner, back = [], [], [], []
    for i in range(rows + 1):
        verts += [left[i], mid[i], right[i]]
        inner += [left[i] * (1 - thick / r), right[i] * (1 - thick / r)]
    for i in range(rows):
        a, b = i * 3, i * 3 + 3
        faces += [(a, a + 1, b + 1, b), (a + 1, a + 2, b + 2, b + 1)]
        back.append((i * 2 + 1, i * 2, i * 2 + 2, i * 2 + 3))
    if up < 0:
        faces, back = [f[::-1] for f in faces], [f[::-1] for f in back]
    o = m.mesh(STONE, verts, faces, smooth=50)
    m.mesh(STONE, inner, back, smooth=50)
    line = left[:-1] + [mid[-1]] + right[:-1][::-1]
    t = 0.62
    v, f = [], []
    for i, p in enumerate(line):  # the hem: a flat band of brass that stands proud of the plate
        q = line[max(0, i - 1)], line[min(len(line) - 1, i + 1)]
        along, n = (q[1] - q[0]).normalized(), p.normalized()
        side = along.cross(n).normalized() * up
        v += [p - side * t * 1.2 + n * 1.1, p + side * t + n * 1.0, p + side * t * 0.8 - n * (thick + 0.4)]
        if i:
            a, b = i * 3 - 3, i * 3
            f += [(a, a + 1, b + 1, b), (a + 1, a + 2, b + 2, b + 1)]
    if up > 0:
        f = [q[::-1] for q in f]
    m.mesh(BRASS, v, f, smooth=30, ao=False)
    return o


def meridian(m, lon, lat0, lat1, r, w, h, n=16, material=BRASS):
    """A slim rib of brass along the sphere."""
    v, f = [], []
    side = Vector((-math.sin(math.radians(lon)), math.cos(math.radians(lon)), 0))
    for i in range(n + 1):
        p = on_sphere(r, lat0 + (lat1 - lat0) * i / n, lon)
        out = p.normalized()
        v += [p - side * w, p - side * w + out * h, p + side * w + out * h, p + side * w]
        if i:
            a, b = i * 4 - 4, i * 4
            f += [(a + q, a + q + 1, b + q + 1, b + q) for q in range(3)]
    m.mesh(material, v, [q[::-1] for q in f], smooth=40, ao=False)


def heart_orb():
    m = Model("HeartOrb")
    # the sun: a cut stone of light, every facet a little different
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=4, radius=28)
    verts, faces, tones, rnd = [], [], [], random.Random(4)
    for f in bm.faces:
        c = f.calc_center_median().normalized()
        star = max(abs(c.x), abs(c.y), abs(c.z)) > 0.93  # the six points where the light breaks through
        t = "#fff0c8" if star else ("#b59c74", "#baaa8a", "#ad8f62", "#bfb8a4")[rnd.randrange(4)]  # gold, not white: a cut stone has to be seen in the light
        faces.append(tuple(range(len(verts), len(verts) + 3)))
        verts += [v.co.copy() for v in f.verts]
        tones += [t] * 3
    bm.free()
    core = m.mesh("HeartLit", verts, faces, ao=False)
    it = iter(tones)
    m.tint(core, lambda p: next(it))
    # an armillary of brass between the sun and the shell
    for lean, towards in ((62, 20), (62, 140), (62, 260)):
        band(m, 36, [(BRASS, [(0, -0.9), (0.9, -0.9), (0.9, 0.9), (0, 0.9), (0, -0.9)])], circle(36), matrix=tilt((0, 0, 0), lean, towards), ao=False)
    # the flower: petals from below (long and short in turn) and, smaller, from above
    for i in range(12):
        petal(m, i * 30, -70, -6 if i % 2 == 0 else -28, 14.2, rows=6 if i % 2 == 0 else 5)
    for i in range(8):
        petal(m, i * 45 + 22.5, 70, 42 if i % 2 else 30, 20.0, rows=4)
    # the equator: an engraved band
    n = circle(48)
    band(m, R, [(STONE, [(0.9, -2.1), (0.9, 2.1)]), (BRASS, [(0.9, 2.1), (1.5, 2.3), (1.5, 3.2), (-0.8, 3.2)]), (STONE, [(-0.8, 3.2), (-0.8, -3.2)]), (BRASS, [(-0.8, -3.2), (1.5, -3.2), (1.5, -2.3), (0.9, -2.1)])], n, smooth=30)
    for i in range(36):
        long_ = i % 3 == 0
        cube(m, BRASS, around(i * 10, R + 0.9), (0.8 if long_ else 0.5, 0.7, 3.4 if long_ else 1.7), skip="btd", ao=False)
    for i in range(8):
        meridian(m, i * 45 + 22.5, -62, 62, R - 1.6, 0.75, 1.5, n=14)
    # the rings at the poles, where the light goes through
    for s in (1, -1):
        line = [(15.4, 40.0), (16.2, 41.2), (15.4, 42.8), (12.4, 44.4), (10.6, 45.6), (9.0, 45.2), (9.0, 42.0)]
        if s > 0:
            m.lathe(STONE, line[:4], (0, 0, 0), 24, smooth=40)
            m.lathe(BRASS, line[3:], (0, 0, 0), 24, smooth=40, ao=False)
        else:
            m.lathe(STONE, [(r, -z) for r, z in line[:4]][::-1], (0, 0, 0), 24, smooth=40)
            m.lathe(BRASS, [(r, -z) for r, z in line[3:]][::-1], (0, 0, 0), 24, smooth=40, ao=False)
    m.save(ao=0.4, reach=9, ground=None)


def node(m, at, r, matrix=None, sides=14):
    """A small world that rides on a ring: ivory with a belt and two caps of brass."""
    first = len(m.objects)
    m.ball(STONE, at, r, sides, 8)
    band(m, r, [(BRASS, [(-0.2, -r * 0.2), (r * 0.12, -r * 0.16), (r * 0.12, r * 0.16), (-0.2, r * 0.2)])], circle(sides), at=at, ao=False)
    for s in (1, -1):
        m.lathe(BRASS, [(r * 0.5, r * 0.86), (r * 0.36, r * 1.06), (r * 0.12, r * 1.12), (0, r * 1.6)] if s > 0 else [(0, -r * 1.6), (r * 0.12, -r * 1.12), (r * 0.36, -r * 1.06), (r * 0.5, -r * 0.86)], at, 8, smooth=40, ao=False)
    if matrix is not None:
        grouped(m, matrix, first)


def section(w, h):
    """The beam of a great ring: ivory faces, a channel on the outside, rolls of brass at the edges."""
    a, b = w / 2, h / 2
    return [(STONE, [(a - 0.6, -b * 0.5), (a - 0.6, b * 0.5)]), (BRASS, [(a - 0.6, b * 0.5), (a, b * 0.56), (a - 0.1, b * 0.92), (a - w * 0.16, b)]), (STONE, [(a - w * 0.16, b), (-a + w * 0.12, b)]),
            (BRASS, [(-a + w * 0.12, b), (-a, b * 0.62)]), (STONE, [(-a, b * 0.62), (-a, -b * 0.62)]), (BRASS, [(-a, -b * 0.62), (-a + w * 0.12, -b)]), (STONE, [(-a + w * 0.12, -b), (a - w * 0.16, -b)]),
            (BRASS, [(a - w * 0.16, -b), (a - 0.1, -b * 0.92), (a, -b * 0.56), (a - 0.6, -b * 0.5)])]


def hoop(name, radius, w, h, panels, nodes, ball, arc=None, studs=24):
    m = Model(name)
    taper = 15.0
    if arc:
        a0, a1 = arc
        turns = [a0 + (a1 - a0) * i / (panels * 3) for i in range(panels * 3 + 1)]

        def scale(a):
            t = min(a - a0, a1 - a) / taper
            return 1 if t >= 1 else 0.2 + 0.8 * math.sin(max(0, t) * math.pi / 2)
    else:
        a0, a1, scale = 0, 360, None
        turns = circle(panels * 3)
    step = (a1 - a0) / panels
    band(m, radius, section(w, h), turns, scale=scale, tone=lambda a: 0.9 if int((a - a0) / step + 1e-6) % 2 else 1.0)
    whole = lambda a, off=0.0: (a0 + taper + off <= a <= a1 - taper - off) if arc else True
    for i in range(panels + (1 if arc else 0)):  # collars of brass at every joint
        a = a0 + step * i
        if not whole(a, 1):
            continue
        g, p, q = math.degrees(0.8 / radius), w / 2 + 0.3, h / 2 + 0.3
        ring_ = [(p, -q), (p, q), (-p, q), (-p, -q), (p, -q)]
        band(m, radius, [(BRASS, ring_)], [a - g, a + g], smooth=10, ao=False)
        for s in (-g, g):
            c = [polar(radius + u, a + s, v) for u, v in ring_[:4]]
            m.mesh(BRASS, c, [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], ao=False)
    for i in range(panels):  # between them: lamps in the channel and below, ticks, a stud on the back
        for k in (1, 2, 3):
            a = a0 + step * (i + k / 4)
            if not whole(a):
                continue
            f = around(a, radius + w / 2 - 0.6)
            if k == 2:
                cube(m, "LampLit", f, (2.6, 0.8, h * 0.24), skip="b", ao=False)
                cube(m, "LampLit", around(a, radius, -h / 2 - 0.1), (2.2, w * 0.2, 0.5), skip="t", ao=False)
            else:
                cube(m, BRASS, f, (0.8, 0.9, h * 0.36), skip="btd", ao=False)
    for i in range(studs):
        a = a0 + (a1 - a0) * (i + 0.5) / studs
        if whole(a):
            m.lathe(BRASS, [(1.0, 0), (0.55, 1.2), (0, 3.4 if i % 2 else 2.2)], polar(radius, a, h / 2 - 0.1), 5, smooth=20, ao=False)
    for a in nodes:
        node(m, tuple(polar(radius, a)), ball)
    if arc:  # the ends run out in a point, and a moon waits in the gap
        for a, s in ((a0, -1), (a1, 1)):
            d = Vector((-math.sin(math.radians(a)), math.cos(math.radians(a)), 0)) * s
            p = polar(radius, a)
            m.lathe(BRASS, [(w * 0.13, -0.8), (w * 0.2, 0), (w * 0.16, 1.2), (w * 0.06, 2.0), (w * 0.14, 3.2), (w * 0.05, 4.6), (0, 11)], tuple(p), 8, axis=d, smooth=40, ao=False)
    m.save(ao=0.35, reach=8, ground=None)

    def simple(f):
        a, b, n = w / 2, h / 2, 36
        band(f, radius, [(STONE, [(a, -b * 0.6), (a, b * 0.6)]), (BRASS, [(a, b * 0.6), (a * 0.6, b)]), (STONE, [(a * 0.6, b), (-a, b), (-a, -b)]), (STONE, [(-a, -b), (a * 0.6, -b)]), (BRASS, [(a * 0.6, -b), (a, -b * 0.6)])], [a0 + (a1 - a0) * i / n for i in range(n + 1)], scale=scale)
        for a_ in nodes:
            f.ball(STONE, tuple(polar(radius, a_)), ball * 1.05, 6, 4)
    far(name, simple, ao=0.2, ground=None)


def heart_cradle():
    """Four slender arms rise from a collar around the light and hold a piece of a ring each, with claws that point at the sphere.
    They float with it: nothing touches the sphere (r 45.6) or the first hoop (r 74 and more, in any pose)."""
    m = Model("HeartCradle")
    r, foot_, end, seat = 54.0, -77.0, 13.0, -15.0

    def arm(a):  # full in the middle, slim at the collar, a point at the end
        t = (a - foot_) / (end - foot_)
        return 0.55 + 0.45 * math.sin(min(1, t / 0.5) * math.pi / 2) if t < 0.62 else 0.14 + 0.86 * math.cos((t - 0.62) / 0.38 * math.pi / 2)
    for i in range(4):
        lon = 45 + i * 90
        c, s = math.cos(math.radians(lon)), math.sin(math.radians(lon))
        up = Matrix(((c, 0, s, 0), (s, 0, -c, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # its ring stands upright over the longitude
        band(m, r, section(4.6, 3.8), [foot_ + (end - foot_) * k / 11 for k in range(12)], scale=arm, matrix=up)
        p = up @ polar(r, end)
        d = up.to_3x3() @ Vector((-math.sin(math.radians(end)), math.cos(math.radians(end)), 0))
        m.lathe(BRASS, [(0.35, -0.6), (0.75, 0.2), (0.3, 1.2), (0.6, 2.2), (0, 7.5)], tuple(p), 7, axis=tuple(d), smooth=40, ao=False)
        z = r * math.sin(math.radians(seat))
        half = 28.0
        ends = lambda a, lon=lon: 0.06 + 0.94 * math.sqrt(max(0, 1 - (abs(a - lon) / half) ** 2.6))
        band(m, r + 1.2, section(4.0, 5.0), [lon + half * u for u in (-1, -0.93, -0.7, -0.25, 0.25, 0.7, 0.93, 1)], scale=ends, at=(0, 0, z))
        for k in (-1, 0, 1):  # the claws, each with a spark
            a = lon + k * 17
            q = polar(r - (0.9 if k else 1.6), a, z)
            inward = tuple(-polar(1, a) + Vector((0, 0, 0.16)))
            m.lathe(BRASS, [(0.95, 0), (0.42, 3.4)], tuple(q), 5, axis=inward, smooth=40, ao=False)
            m.lathe("LampLit", [(0.42, 3.4), (0.55, 4.0), (0, 5.0)], tuple(q), 5, axis=inward, smooth=40, ao=False)
        for lat in (-58, -38):  # collars of brass on the arm
            g = arm(lat)
            cube(m, BRASS, up @ around(lat, r), (1.7, 4.6 * g + 0.8, 3.8 * g + 0.8), ao=False)
    # the collar the light falls through
    low = r * math.sin(math.radians(foot_))
    m.lathe(STONE, [(9.4, low - 1.8), (13.4, low - 1.8), (14.4, low - 0.6), (14.4, low + 1.0), (13.0, low + 2.2), (9.4, low + 2.2), (9.4, low - 1.8)], (0, 0, 0), 20, smooth=30)
    m.lathe(BRASS, [(14.35, low - 0.7), (15.0, low - 0.5), (15.0, low + 0.8), (14.35, low + 1.0)], (0, 0, 0), 20, smooth=30, ao=False)
    for i in range(8):
        p = polar(12.2, i * 45, low - 1.6)
        m.lathe(BRASS, [(0, -7.5 if i % 2 else -4.5), (0.7, -0.8), (0.9, 0)], tuple(p), 5, smooth=30, ao=False)
    m.save(ao=0.35, reach=8, ground=None)

    def simple(f):
        for i in range(4):
            lon = 45 + i * 90
            c, s = math.cos(math.radians(lon)), math.sin(math.radians(lon))
            up = Matrix(((c, 0, s, 0), (s, 0, -c, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
            box = lambda w, h: [(STONE, [(w / 2, -h / 2), (w / 2, h / 2)]), (BRASS, [(w / 2, h / 2), (-w / 2, h / 2)]), (STONE, [(-w / 2, h / 2), (-w / 2, -h / 2)]), (BRASS, [(-w / 2, -h / 2), (w / 2, -h / 2)])]
            band(f, r, box(4.6, 3.8), [foot_ + (end + 6 - foot_) * k / 6 for k in range(7)], scale=lambda a: max(0.12, arm(min(a, end))), matrix=up)
            band(f, r + 1.2, box(4.0, 5.0), [lon - 28 + 14 * k for k in range(5)], at=(0, 0, r * math.sin(math.radians(seat))))
        f.lathe(STONE, [(13.4, low - 1.8), (14.6, low), (13.0, low + 2.2)], (0, 0, 0), 10)
    far("HeartCradle", simple, ao=0.2, ground=None)


def cradle_sheet():
    """The Heart with its cradle in the recommended pose, from the height of a street."""
    show("CradleSheet", [("HeartOrb", Matrix()), ("HeartCradle", Matrix()), ("HeartBeam", Matrix()), ("HeartHoopA", tilt((0, 0, 0), 12, 115)), ("HeartHoopB", tilt((0, 0, 0), 17, 62))],
         [((-70, -270, -42), (0, 0, -6), 34)], [])


def heart_beam():
    """Two nested shafts that are wide at the sphere and end as a thread, with a few loose rays beside them."""
    m = Model("HeartBeam")
    outer = [(0.4, -420), (1.1, -300), (1.8, -170), (2.7, -100), (4.2, -68), (7.0, -47), (6.0, -30), (6.0, 30), (7.0, 47), (4.2, 66), (2.7, 96), (1.8, 150), (1.0, 215), (0.3, 260)]
    inner = [(0.15, -420), (0.6, -260), (1.0, -120), (1.8, -60), (2.8, -40), (2.8, 40), (1.8, 58), (1.0, 110), (0.5, 190), (0.15, 260)]
    gold, warm, pale = rgb("#ffc866"), rgb("#ffe6ae"), rgb("#dff1ff")

    def tone(k):
        def at(p):
            d = abs(p.z)
            base = mix(gold, warm, min(1, max(0, d - 46) / 60)) if d < 106 else mix(warm, pale, min(1, (d - 106) / 130))
            return mix(base, (1, 1, 1), k)
        return at
    m.tint(m.lathe("Halo", outer, sides_at(0), 14, smooth=80, ao=False), tone(0.0))
    m.tint(m.lathe("Halo", inner, sides_at(0), 10, smooth=80, ao=False), tone(0.75))
    rnd = random.Random(7)
    for i in range(9):
        a, r, up = i * 137.5, rnd.uniform(12, 34), i % 3 != 0
        z0, long_ = (rnd.uniform(38, 62), rnd.uniform(40, 120)) if up else (-rnd.uniform(110, 150), rnd.uniform(40, 80))
        p = polar(r, a, z0)
        m.tint(m.lathe("Halo", [(0.05, 0), (0.42, long_ * 0.25), (0.05, long_)], tuple(p), 3, smooth=80, ao=False), tone(0.5))
    m.save(ao=0, ground=None)


def sides_at(z):
    return (0, 0, z)


def sheet():
    """The whole Heart as the client sets it, from the streets of the south (board 01-MASTER) and from close by."""
    hoops = [("HeartOrb", Matrix()), ("HeartBeam", Matrix()), ("HeartHoopA", tilt((0, 0, 0), 12, 115)), ("HeartHoopB", tilt((0, 0, 0), 17, 62)), ("HeartHoopC", tilt((0, 0, 40), 19, 135, 60))]
    show("HeartSheet", hoops, [((-40, -560, -70), (0, 0, 22), 40), ((-60, -190, -46), (0, 0, 0), 30)])
    far_ = [(n + (".far" if "Hoop" in n else ""), q) for n, q in hoops]
    show("HeartFar", far_, [((-40, -560, -70), (0, 0, 22), 40)])


if __name__ == "__main__":
    main({"HeartOrb": heart_orb, "HeartCradle": heart_cradle, "HeartBeam": heart_beam,
          "HeartHoopA": lambda: hoop("HeartHoopA", 78, 7, 5, 12, (30, 210), 5.2, studs=12),
          "HeartHoopB": lambda: hoop("HeartHoopB", 104, 9, 6, 14, (75, 195, 315), 6.4, studs=14),
          "HeartHoopC": lambda: hoop("HeartHoopC", 132, 11, 7, 14, (70, 180, 300), 7.6, arc=(18, 342), studs=16)},
         {"HeartSheet": sheet, "CradleSheet": cradle_sheet})
