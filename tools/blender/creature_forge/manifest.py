"""CREATURE FORGE: gathers what was measured into the papers of the delivery.

    blender -b --factory-startup -P tools/blender/creature_forge/run.py -- manifest

Reads the packages (assets/creature-forge), the sites of the lab (test/creature-forge/src/shared/Sites.luau), the intentions
of the design (intent.json, a copy of the targets of 03-CREATURE-REGISTRY.json) and the results that were written down by hand
after each run in Studio (development/creature-forge/evidence/lab-results.json). Writes development/creature-forge/
MODEL-MANIFEST.json, SITE-MANIFEST.json and the tables between the marks of CREATURE-FORGE-QA.md. No number is typed twice."""
import hashlib
import json
import math
import os
import re

import numpy as np

from . import pack

DOCS = os.path.join(pack.REPO, "development", "creature-forge")
SITES = os.path.join(pack.REPO, "test", "creature-forge", "src", "shared", "Sites.luau")
VERSION = "1.0.0"
REQUIRED = ["Dormant", "Reveal", "ReadyIdle", "LookAt", "Locomotion", "TelegraphPreview", "ActionPreview", "Recovery", "Reset"]
MARKS = ["DISCOVERED", "OMEN_START", "EYE_REVEAL", "PART_RELEASE", "ASSEMBLED", "AWAKE_READY"]
BUDGET = {True: ((35000, 70000), (15000, 30000), (3000, 10000)), False: ((6000, 15000), (2000, 6000), (500, 2000))}
RELEASE = 1.6  # Lab.server.luau: nobody within range * release lets the site go back to sleep
EYE = 4.5  # studs above the ground
# Envelopes that reach over the discovery line: what it is that does, looked up piece by piece in the .blend.
OVER = {
    "GT_B02_ROOT_TITAN": "what crosses the line is the still grove (roots and leaves on the ground), where the visitor walks; the Titan itself stays behind it",
    "GT_B03_REEF_LEVIATHAN": "its two rear fins pass over the line at 37 studs or more above the ground and one shelf of the reef stands beside it; the body stays behind it",
    "GT_B06_GLACIAL_BEHEMOTH": "what crosses the line is the still snow of the glacier, which is the ground the visitor walks on; the Behemoth itself stays behind it",
}


def read(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def write(path, data):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, indent=1, ensure_ascii=False)
        f.write("\n")
    print("  wrote", os.path.relpath(path, pack.REPO), os.path.getsize(path) // 1024, "KB", flush=True)


def sites():
    """The rows `add(...)` of Sites.luau: creature -> what the lab uses."""
    text = open(SITES, encoding="utf-8").read()
    vector = r"Vector3\.new\(([^)]*)\)"
    out = {}
    for line in text.splitlines():
        m = re.match(r'add\((\d), (true|false), "(\w+)", "(\w+)", "([^"]*)", "([^"]*)", (.*)\)$', line)
        if not m:
            continue
        region, boss, creature, ident, title, hint, rest = m.groups()
        commit = re.search(r"\{ at = " + vector + r", size = " + vector + r" \}", rest)
        if commit:
            rest = rest.replace(commit.group(0), "COMMIT")
        gaze = re.search(vector, rest)
        if gaze:
            rest = rest.replace(gaze.group(0), "GAZE")
        v = [x.strip() for x in rest.split(",")]
        number = lambda i: float(v[i]) if len(v) > i and v[i] != "nil" else 0.0
        numbers = lambda t: [float(x) for x in t.split(",")]
        out[creature] = dict(
            id=ident, region=int(region), boss=boss == "true", title=title, hint=hint, range=number(2), start=number(3), walk=number(4),
            commit=dict(at=numbers(commit.group(1)), size=numbers(commit.group(2))) if commit else None, gaze=numbers(gaze.group(1)) if gaze else None,
            turn=number(8), side=number(9),
        )
    lift = re.search(r"list\[#list\]\.lift = \{ from = " + vector + r", to = " + vector + r", ledge = " + vector + r", peak = ([\d.]+), seconds = ([\d.]+), radius = ([\d.]+)", text)
    numbers = [float(x) for x in ",".join(lift.groups()).split(",")]
    out["GT_B06_GLACIAL_BEHEMOTH"]["lift"] = {"from": numbers[0:3], "to": numbers[3:6], "ledge": numbers[6:9], "peak": numbers[9], "seconds": numbers[10], "radius": numbers[11]}
    assert len(out) == 18, len(out)
    return out


def turned(box, site):
    """A box of the creature in the axes of its site: the lab turns some creatures and sets them aside."""
    a = math.radians(site["turn"])
    c, s = math.cos(a), math.sin(a)
    p = np.array([(x, y, z) for x in (box["lo"][0], box["hi"][0]) for y in (box["lo"][1], box["hi"][1]) for z in (box["lo"][2], box["hi"][2])])
    q = np.stack([p[:, 0] * c + p[:, 2] * s + site["side"], p[:, 1], -p[:, 0] * s + p[:, 2] * c], axis=1)
    return dict(lo=pack.r3(q.min(axis=0), 1), hi=pack.r3(q.max(axis=0), 1))


def union(boxes):
    boxes = list(boxes)
    return dict(lo=pack.r3(np.min([b["lo"] for b in boxes], axis=0), 2), hi=pack.r3(np.max([b["hi"] for b in boxes], axis=0), 2))


def extent(box):
    return pack.r3(np.array(box["hi"]) - np.array(box["lo"]), 1)


def verdict(value, limits):
    return "PASS" if limits[0] <= value <= limits[1] else "PARTIAL"


def creature(ident, intent, site, results):
    folder = pack.folder(ident)
    where = os.path.relpath(folder, pack.REPO).replace(os.sep, "/")
    p = read(os.path.join(folder, ident + ".json"))
    hashes = read(os.path.join(folder, ident + ".hashes.json"))
    for name, h in hashes.items():  # the papers only speak of files that are really there
        data = open(os.path.join(folder, name), "rb").read()
        assert hashlib.sha256(data).hexdigest() == h["sha256"], name + " changed after the build"
    boss = site["boss"]
    target, size = intent["H"], p["size"]["H"]
    off = [round(100 * (a / b - 1)) for a, b in zip(size, target)]
    clips = {}
    for name, c in p["clips"].items():
        clips[name] = dict(alias=c["alias"], seconds=c["seconds"], frames=c["frames"], loop=c["loop"], markers={n: t for t, n in c["marks"]}, swept=p["bounds"]["swept"][name], swept_studs=extent(p["bounds"]["swept"][name]))
    marks = set(clips["Reveal"]["markers"])
    lods = [dict(level=("HIGH", "MID", "FAR")[i], triangles=l["tris"], dormant_triangles=l["dormant_tris"], parts=l["parts"], materials=l["materials"], packed_kb=round(l["packed"] / 1024)) for i, l in enumerate(p["lods"])]
    lab = results["sites"][ident]
    gates = dict(
        model="PASS", rig="PASS", sockets="PASS", proxies="PASS", dormant_kit="PASS" if p["mapping"] else "PARTIAL",
        scale="PASS" if max(map(abs, off)) <= 10 else "PASS WITH REASON",
        lod=[verdict(l["triangles"], b) for l, b in zip(lods, BUDGET[boss])],
        clips="PASS" if all(n in clips for n in REQUIRED) else "PARTIAL",
        markers="PASS" if all(m in marks for m in MARKS) else "PARTIAL: without " + ", ".join(m for m in MARKS if m not in marks),
        **lab["gates"],
    )
    return dict(
        id=ident, name=intent["name"], title=site["title"], version=VERSION, role="COLOSSAL" if boss else "MINI", region=intent["region"], law=intent["law"],
        status="MODEL AND ANIMATION IN LAB", gates=gates,
        source=dict(generator=f"tools/blender/creature_forge/creatures/{ident[3:].lower()}.py", seed=p["seed"], command=f"blender -b --factory-startup -P tools/blender/creature_forge/run.py -- build {ident}", blender="5.3.0"),
        files={f"{where}/{n}": h for n, h in hashes.items()},
        origin="Original work of this repository: shapes, textures and motion are written as code. No external asset, no upload, no asset id.",
        size=dict(avatar_studs=p["avatar"], order=p["size"]["order"], measured_H=size, measured_studs=p["size"]["studs"], design_H=target, deviation_percent=off, reason=intent.get("reason")),
        axes=p["axes"],
        bounds=dict(dormant=p["bounds"]["swept"]["Dormant"], active=p["bounds"]["active"], reveal=p["bounds"]["swept"]["Reveal"], all_clips=union(p["bounds"]["swept"].values()), all_clips_studs=extent(union(p["bounds"]["swept"].values()))),
        rig=dict(bones=len(p["joints"]), root="Root, at the contact with the ground; +Y is the local normal, +Z the front", joints=[j["n"] for j in p["joints"]], look=p["look"], step=p["step"]),
        materials={k: dict(texture=v["texture"], metal=v["metal"], rough=v["rough"], glow=v["glow"], alpha=v["alpha"]) for k, v in p["looks"].items()},
        lods=lods, clips=clips,
        proxies=[dict(name=q["n"], joint=p["joints"][q["j"]]["n"], centre=q["c"], size=q["s"]) for q in p["proxies"]],
        sockets={k: dict(joint=p["joints"][s["j"]]["n"], at=s["x"], front=s["f"]) for k, s in p["sockets"].items()},
        dormant_to_active=p["mapping"], notes=p["notes"],
        site=site["id"], lab=dict(measured=lab.get("measured"), films=lab.get("films")), render=f"development/creature-forge/renders/{ident}.jpg",
    )


def place(ident, m, site):
    """What a map needs to keep free, in the axes of the site: middle of the site on the ground, +z toward the visitor."""
    dormant, active, reveal, every = (turned(m["bounds"][k], site) for k in ("dormant", "active", "reveal", "all_clips"))
    boss, r = site["boss"], site["range"]
    gaze = site["gaze"] or [pack.r3((np.array(dormant["lo"]) + dormant["hi"]) / 2, 1)][0]
    span = max(m["size"]["measured_studs"][1:])
    front = every["hi"][2]
    load, near, middle = (620, 230, 430) if boss else (230, 60, 130)
    walk = max(40, round(span * 0.35)) if boss else 16
    return dict(
        id=site["id"], creature=ident, region=m["region"], status="PROPOSED NAME. NOT PLACED: no coordinate of a real island",
        axes="studs from the middle of the site, on the ground; +z toward the visitor who arrives, +y the local normal",
        creature_frame=dict(at=[site["side"], 0, 0], turn_degrees=site["turn"], facing="+z of the creature; awake it stays on its place, turned to where the visitor comes from" if not site["turn"] else "its side to the visitor, as a wall; awake only the head turns to the visitor"),
        law=m["law"], field=dict(normal="local up, given by the map; clips hold no world direction", pulls_visitor=False),
        bounds=dict(dormant=dormant, active=active, reveal=reveal, all_clips=every),
        approach_corridor=dict(start=[0, 0, site["start"]], end=[0, 0, r], width=walk, free_height=14, note="keep the view to the viewpoint target open along it"),
        viewpoint=dict(eye=[0, EYE, r], target=gaze, distance=round(float(np.linalg.norm(np.array(gaze) - [0, EYE, r])), 1)),
        triggers=dict(
            discover=dict(shape="cylinder around the middle of the site", radius=r, line_of_sight="from the head of the visitor to the middle of the creature", hold_seconds=0.35),
            commit=dict(shape="box", at=site["commit"]["at"], size=site["commit"]["size"], note="the reveal waits at HOLD until somebody passes") if site["commit"] else None,
            release=dict(radius=round(r * RELEASE, 1), alone_seconds=25, note="only then it goes back to sleep"),
        ),
        safe_exit=dict(direction=[0, 0, 1], clear_from_z=round(max(front, 0), 1), free_studs_at_trigger=round(r - front, 1), note="the way back is the way in; nothing closes it", over_the_line=OVER[ident] if front > r else None),
        markers={k: v for k, v in m["clips"]["Reveal"]["markers"].items()}, reveal_seconds=m["clips"]["Reveal"]["seconds"], reset_seconds=m["clips"]["Reset"]["seconds"],
        landing=site.get("lift") and dict(opt_in=True, **site["lift"], note="visible pulse for everybody; the lift only for a visitor who asked for it, without damage and with jump to let go"),
        lod=dict(load_radius=load, high_below=near, mid_below=middle, far_beyond=middle, note="distances of the lab; near x1.1 while HIGH is shown, so that it does not flicker at the border"),
        arena_hint=dict(free_width=[round(span * 1.6), round(span * 2.2)], free_height=round(every["hi"][1] * 1.15), note="from 02-SPAWN-AWAKENING-ARENA-CONTRACT: 1.6 to 2.2 times the largest span; to be tested with the map"),
    )


def number(n):
    return f"{n:,}".replace(",", ".")


def comma(x, d=1):
    return f"{x:.{d}f}".replace(".", ",")


def tables(models, places):
    short = lambda m: m["id"][3:6]
    by = {m["id"]: m for m in models}
    rows = ["### Situação por criatura", "", "| ID | Criatura | Modelo | Rig | Kit dormente | Despertar | Repouso | Passiva até o ataque | LOD no lab | Entrada tardia | FULL | FAST | 2 jogadores | Celular |", "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for m in models:
        g = m["gates"]
        rows.append(f"| `{m['id']}` | {m['name']} | " + " | ".join([g["model"], g["rig"], g["dormant_kit"], g["reveal_in_lab"], g["idle_in_lab"], g["passive_in_lab"], g["lod_in_lab"], g["late_join"], g["film_full"], g["film_fast"], g["two_players"], g["mobile"]]) + " |")
    rows += ["", "### Tamanho medido", "", "H = 5 studs (avatar do laboratório). Ordem: altura × envergadura × profundidade.", "", "| Criatura | Meta do dossiê (H) | Medido (H) | Medido (studs) | Desvio | Motivo, quando passa de 10 % |", "|---|---|---|---|---|---|"]
    for m in models:
        s = m["size"]
        x = lambda v, d=1: " × ".join(comma(a, d) for a in v)
        rows.append(f"| {m['name']} | {x(s['design_H'])} | {x(s['measured_H'])} | {x(s['measured_studs'], 0)} | {' / '.join(f'{v:+d} %' for v in s['deviation_percent'])} | {s['reason'] or ''} |")
    rows += ["", "### Geometria, rig e materiais", "", "| Criatura | LOD0 | LOD1 | LOD2 | Peças do kit dormente (LOD0) | Partes | Ossos | Materiais | Proxies | Sockets | Pacote (LOD0 + 1 + 2) |", "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|"]
    for m in models:
        l = m["lods"]
        rows.append(f"| {m['name']} | " + " | ".join(number(a["triangles"]) for a in l) + f" | {number(l[0]['dormant_triangles'])} | {l[0]['parts']} | {m['rig']['bones']} | {l[0]['materials']} | {len(m['proxies'])} | {len(m['sockets'])} | {number(sum(a['packed_kb'] for a in l))} KB |")
    rows += ["", "### Clipes (segundos)", "", "| Criatura | " + " | ".join(REQUIRED) + " | Outros |", "|---|" + "---:|" * len(REQUIRED) + "---|"]
    for m in models:
        c = m["clips"]
        rows.append(f"| {m['name']} | " + " | ".join(comma(c[n]["seconds"]) if n in c else "—" for n in REQUIRED) + " | " + ", ".join(f"{n} {comma(v['seconds'])}" for n, v in c.items() if n not in REQUIRED) + " |")
    rows += ["", "### Espaço que o mapa futuro precisa guardar", "", "| Site proposto | Criatura | Raio de descoberta | Envelope do despertar (studs) | Folga entre o envelope e quem está no raio | Largura livre sugerida | Altura livre sugerida |", "|---|---|---:|---|---:|---|---:|"]
    for p in places:
        e = extent(p["bounds"]["reveal"])
        rows.append(f"| `{p['id']}` | {by[p['creature']]['name']} | {p['triggers']['discover']['radius']:.0f} | {' × '.join(f'{v:.0f}' for v in e)} | {p['safe_exit']['free_studs_at_trigger']:.0f} | {p['arena_hint']['free_width'][0]}–{p['arena_hint']['free_width'][1]} | {p['arena_hint']['free_height']} |")
    rows += ["", "Folga negativa: o envelope passa do raio. No Titã e no Beemote é o chão parado do kit, onde se anda. No Leviatã são nadadeiras a 37 studs de altura ou mais e uma prateleira do recife ao lado."]
    return "\n".join(rows) + "\n"


def run():
    intent = read(os.path.join(os.path.dirname(__file__), "intent.json"))
    results = read(os.path.join(DOCS, "evidence", "lab-results.json"))
    spots = sites()
    models = [creature(i, intent["creatures"][i], spots[i], results) for i in intent["creatures"]]
    places = [place(m["id"], m, spots[m["id"]]) for m in models]
    head = dict(date=results["date"], branch="feature/gt-creature-forge-modeling", generated_by="tools/blender/creature_forge/manifest.py", vocabulary="PASS, PARTIAL, BLOCKED or NOT RUN; nothing here is a finished boss: no combat, AI, health, reward or arena exists")
    write(os.path.join(DOCS, "MODEL-MANIFEST.json"), dict(head, avatar_studs=5.0, not_produced=intent["not_produced"], lab=results["lab"], creatures=models))
    write(os.path.join(DOCS, "SITE-MANIFEST.json"), dict(head, note="Proposals for the map team. Names and volumes only; real coordinates wait for the approved islands.", sites=places))
    path = os.path.join(DOCS, "CREATURE-FORGE-QA.md")
    a, b = "<!-- TABELAS: geradas por run.py manifest -->", "<!-- FIM DAS TABELAS -->"
    if os.path.exists(path):
        text = open(path, encoding="utf-8").read()
        assert text.count(a) == 1 and text.count(b) == 1, "marks of the tables"
        text = text[:text.index(a) + len(a)] + "\n\n" + tables(models, places) + "\n" + text[text.index(b):]
        open(path, "w", encoding="utf-8", newline="\n").write(text)
        print("  tables of CREATURE-FORGE-QA.md", flush=True)
    for m, p in zip(models, places):
        odd = [f"{k}={v}" for k, v in m["gates"].items() if v != "PASS" and v != ["PASS"] * 3]
        print(f"  {m['id']:26s} free at trigger {p['safe_exit']['free_studs_at_trigger']:6.1f}  {'; '.join(map(str, odd))}", flush=True)
