"""The Gravity Institute, the monument of the first island (boards GT-DPLAY10, GT-RESET02-GI-*): an open round hall in the sky.
`blend.sh institute [Institute InstituteHall InstituteDecks InstituteClouds InstituteCore InstituteHoops InstituteRing] [views[:n,n]] [solids[:n,n]]`
builds the named models (all without a name); `views` renders the whole as the boards show it, `solids` with its collision boxes."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from institute_shape import *
import institute_look as look

# the views of the boards: (where from, where to, lens)
VIEWS = {
    "entry": ((0, -100, 7), (10, 40, 40), 15.5),
    "landing": ((96, 28, 36), (-40, -20, 34), 16),
    "track": ((-101, -40, 26), (40, 30, 38), 15),
    "gallery": ((22, 88, 52), (-8, -60, 22), 15),
    "north": ((0, 86, 54), (0, -100, 26), 16),
    "city": ((0, -252, -8), (0, 0, 74), 17),
    "entrance": ((-4, -137, 3), (4, 0, 46), 16),
    "far": ((-300, -430, 40), (0, 0, 52), 48),
    "b": ((-330, -640, 150), (0, 0, 62), 58),
    "plan": ((0, -0.1, 470), (0, 0, 0), 40),
    "outside": ((-210, -150, 40), (0, 0, 30), 22),
    "ledge": ((250, -120, -2), (40, 0, -22), 22),
    "well": ((0, -54, 9.5), (0, 15, -24), 15),
    "above": ((60, -190, 230), (0, 0, 20), 24),
}


def framed(names, what, solids=None):
    for a in names:
        if a.split(":")[0] == what:
            keys = a.split(":")[1].split(",") if ":" in a else list(VIEWS)
            for k in keys:
                parts = [p for p in look.PARTS if not (k == "plan" and p[0] == "Institute")]
                look.show("Inst-%s%s" % (k, "-solids" if solids else ""), [VIEWS[k]], parts, solids=solids)


if __name__ == "__main__":
    names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    models = [n for n in names if n.startswith("Institute")]
    reset()
    TILE["IvoryStone"], TILE["WhiteStone"] = 22.0, 13.0  # big blocks: this is a monument
    import institute_hall, institute_decks, institute_small, institute_outside, institute_solids, institute_clouds
    built = {}
    if set(models) & {"InstituteHall", "InstituteDecks", "Institute"} or not names:
        for name, module in (("InstituteHall", institute_hall), ("InstituteDecks", institute_decks), ("Institute", institute_outside)):
            built[name] = module.build()
            t = built[name]._triangles(0)
            print("[gt]", name, {k: len(v[0]) // 3 for k, v in t.items()}, sum(len(v[0]) // 3 for v in t.values()))
        if not models or "Institute" in models:
            f = institute_outside.far()
            print("[gt] far", f.save(ao=0.34, reach=24, rays=16, ground=None, far=True))
        for name, m in built.items():
            m.neighbours = [o for k, o in built.items() if k != name]
        institute_solids.build(built["Institute"])  # Institute.solids.json is for the whole building
        for name, m in built.items():
            if not models or name in models:
                m.save(ao=0.55, reach=18, rays=20, ground=None)
    if not names or "InstituteClouds" in models:
        institute_clouds.build().save(ao=0, ground=None)
        institute_clouds.build(far=True).save(ao=0, ground=None, far=True)
    for name, make in (("InstituteCore", institute_small.core), ("InstituteHoops", institute_small.hoops), ("InstituteRing", institute_small.ring)):
        if not names or name in models:
            make().save(ao=0.5, reach=9, rays=24, ground=None, preview=[((22, -34, 9) if name == "InstituteRing" else (30, -90, -14), (0, 0, 0), 40)])
    framed(names, "views")
    if any(n.split(":")[0] == "solids" for n in names):
        framed(names, "solids", institute_solids.build(Model("boxes")))
    if "farview" in names:
        look.show("Inst-farshape", [VIEWS["b"], VIEWS["city"]], [("Institute.far", (0, 0, 0))], rings=False)
