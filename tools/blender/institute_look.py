"""The Gravity Institute: how its previews are lit and framed: the sea of clouds below, the sky of the boards, the persons."""
import gtlib
from institute_shape import *


def stage(scene, warm=True):
    gtlib._stage_into(scene, False)
    t = scene.world.node_tree
    b = t.nodes["Background"]
    co = t.nodes.new("ShaderNodeTexCoord")
    sep = t.nodes.new("ShaderNodeSeparateXYZ")
    t.links.new(co.outputs["Generated"], sep.inputs[0])
    noise = t.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value, noise.inputs["Detail"].default_value = 5.0, 7.0
    t.links.new(co.outputs["Generated"], noise.inputs["Vector"])
    add = t.nodes.new("ShaderNodeMath")
    add.operation = "MULTIPLY_ADD"
    add.inputs[1].default_value, add.inputs[2].default_value = 0.55, -0.27
    t.links.new(noise.outputs[0], add.inputs[0])
    tot = t.nodes.new("ShaderNodeMath")
    tot.operation = "ADD"
    t.links.new(add.outputs[0], tot.inputs[0])
    t.links.new(sep.outputs["Z"], tot.inputs[1])
    ramp = t.nodes.new("ShaderNodeValToRGB")
    e = ramp.color_ramp.elements
    e[0].position, e[0].color = 0.0, (0.80, 0.87, 0.96, 1)
    e[1].position, e[1].color = 1.0, (0.10, 0.27, 0.66, 1)
    for p, c in ((0.42, (0.90, 0.93, 0.98, 1)), (0.47, (0.98, 0.98, 0.98, 1)), (0.51, (0.55, 0.74, 0.95, 1)), (0.7, (0.24, 0.48, 0.86, 1))):
        q = e.new(p)
        q.color = c
    half = t.nodes.new("ShaderNodeMath")
    half.operation = "MULTIPLY_ADD"
    half.inputs[1].default_value, half.inputs[2].default_value = 0.5, 0.5
    t.links.new(tot.outputs[0], half.inputs[0])
    t.links.new(half.outputs[0], ramp.inputs[0])
    t.links.new(ramp.outputs[0], b.inputs[0])
    b.inputs[1].default_value = 0.95
    for o in scene.collection.objects:
        if o.type == "LIGHT":
            o.data.energy, o.data.color = 3.4, (1.0, 0.94, 0.84)


PARTS = [("Institute", (0, 0, 0)), ("InstituteClouds", (0, 0, 0)), ("InstituteHall", (0, 0, 0)), ("InstituteDecks", (0, 0, 0)), ("InstituteCore", tuple(CORE)), ("InstituteHoops", tuple(CORE))]
PEOPLE = [(4, -84, 0), (-9, -62, 0), (92, 20, 26), (70, 4, 26), (-60, 79, 44), (12, 90, 44), (-72, -60, 0.3), (-108, -10, 0), (3, -120, -2.9), (-12, -150, -10.5), (12, -170, -14), (30, 84, 74)]


def show(name, cameras, parts=None, people=PEOPLE, size=(1280, 720), samples=48, solids=None, rings=True):
    if not PREVIEW:
        return
    scene = bpy.data.scenes.new("look")
    if bpy.context.window:
        bpy.context.window.scene = scene
    scene.world = bpy.data.worlds.new("sky")
    stage(scene)
    done = {}
    for model, at in (parts if parts is not None else PARTS) + ([("InstituteRing", tuple(q)) for q in RINGS] if rings else []):
        if os.path.exists(os.path.join(OUT, model + ".gtb")):
            f = Matrix.Translation(at)
            if model == "InstituteHoops":
                f = f @ Matrix.Rotation(0.12, 4, "X")
            gtlib._part_into(scene, load(model), f)
    for p in people:
        gtlib._person_into(scene, p)
    if solids:
        boxes(scene, solids)
    domes()
    if not os.environ.get("GT_BACK"):
        cull()
    if os.environ.get("GT_BACK"):
        backs()
    shoot(scene, name, cameras, size, samples)
    for o in list(scene.collection.objects):
        bpy.data.objects.remove(o)


def domes():
    """The panes of the dome as the game draws them: glossy teal from outside, nothing from inside, no shadow."""
    for mat in bpy.data.materials:
        if mat.name.startswith("pv_DomeGlass") and mat.use_nodes and "done" not in mat:
            mat["done"] = 1
            t = mat.node_tree
            p = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
            p.inputs["Alpha"].default_value, p.inputs["Roughness"].default_value = 0.9, 0.18
            out = next(n for n in t.nodes if n.type == "OUTPUT_MATERIAL")
            g, lp, mx, tr, either = (t.nodes.new("ShaderNode" + k) for k in ("NewGeometry", "LightPath", "MixShader", "BsdfTransparent", "Math"))
            either.operation = "MAXIMUM"
            t.links.new(g.outputs["Backfacing"], either.inputs[0])
            t.links.new(lp.outputs["Is Shadow Ray"], either.inputs[1])
            t.links.new(either.outputs[0], mx.inputs[0])
            t.links.new(out.inputs[0].links[0].from_socket, mx.inputs[1])
            t.links.new(tr.outputs[0], mx.inputs[2])
            t.links.new(mx.outputs[0], out.inputs[0])


def cull():
    """The camera does not see faces from behind, as in the game."""
    for mat in bpy.data.materials:
        if mat.name.startswith("pv_") and mat.name[3:] not in ("Leaves", "DomeGlass") and mat.use_nodes and "done" not in mat:
            mat["done"] = 1
            t = mat.node_tree
            out = next(n for n in t.nodes if n.type == "OUTPUT_MATERIAL")
            g, lp, mx, tr, both = (t.nodes.new("ShaderNode" + k) for k in ("NewGeometry", "LightPath", "MixShader", "BsdfTransparent", "Math"))
            both.operation = "MULTIPLY"
            t.links.new(g.outputs["Backfacing"], both.inputs[0])
            t.links.new(lp.outputs["Is Camera Ray"], both.inputs[1])
            t.links.new(both.outputs[0], mx.inputs[0])
            t.links.new(out.inputs[0].links[0].from_socket, mx.inputs[1])
            t.links.new(tr.outputs[0], mx.inputs[2])
            t.links.new(mx.outputs[0], out.inputs[0])


def backs():
    """Paints every face that is seen from behind red: the game does not draw it."""
    for mat in bpy.data.materials:
        if mat.name.startswith("pv_") and mat.name[3:] not in ("Leaves", "Glass", "DomeGlass") and mat.use_nodes:
            t = mat.node_tree
            out = next(n for n in t.nodes if n.type == "OUTPUT_MATERIAL")
            was = out.inputs[0].links[0].from_socket
            lp, both = t.nodes.new("ShaderNodeLightPath"), t.nodes.new("ShaderNodeMath")
            both.operation = "MULTIPLY"
            g, mx, e = t.nodes.new("ShaderNodeNewGeometry"), t.nodes.new("ShaderNodeMixShader"), t.nodes.new("ShaderNodeEmission")
            e.inputs[0].default_value = (1, 0, 0.02, 1)
            t.links.new(g.outputs["Backfacing"], both.inputs[0])
            t.links.new(lp.outputs["Is Camera Ray"], both.inputs[1])
            t.links.new(both.outputs[0], mx.inputs[0])
            t.links.new(was, mx.inputs[1])
            t.links.new(e.outputs[0], mx.inputs[2])
            t.links.new(mx.outputs[0], out.inputs[0])


def shoot(scene, name, cameras, size, samples):
    """As gtlib does it, with the light of a bright day and less contrast."""
    view = scene.view_settings
    prefs = bpy.context.preferences.addons["cycles"].preferences
    scene.render.engine = "CYCLES"
    prefs.compute_device_type = "OPTIX"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = d.type == "OPTIX"
    scene.cycles.device, scene.cycles.samples, scene.cycles.use_denoising = "GPU", samples, True
    scene.cycles.max_bounces, scene.cycles.transparent_max_bounces = 5, 16
    scene.render.resolution_x, scene.render.resolution_y = size
    view.view_transform, view.look, view.exposure = "AgX", "AgX - Medium High Contrast", 0.25
    scene.render.image_settings.file_format, scene.render.image_settings.quality = "JPEG", 90
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.clip_end = 20000
    scene.collection.objects.link(cam)
    scene.camera = cam
    os.makedirs(PREVIEW, exist_ok=True)
    for i, (eye, target, lens) in enumerate(cameras):
        cam.location, cam.data.lens = eye, lens
        cam.rotation_euler = (Vector(target) - Vector(eye)).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(PREVIEW, "%s-%d.jpg" % (name, i + 1))
        bpy.ops.render.render(write_still=True, scene=scene.name)


def boxes(scene, solids):
    """The collision boxes as red-grey glass over the model."""
    m = bpy.data.materials.new("solid")
    m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value, p.inputs["Alpha"].default_value = (0.8, 0.12, 0.08, 1), 0.45
    for row in solids:
        x, u, s, sx, su, ss = row[:6]
        if len(row) > 7:
            c = [Vector(row[6 + i::3][:3]) for i in range(3)]
        else:
            a = math.radians(row[6] if len(row) > 6 else 0)
            c = [Vector((math.cos(a), 0, -math.sin(a))), Vector((0, 1, 0)), Vector((math.sin(a), 0, math.cos(a)))]
        v = []
        for i in range(8):
            q = Vector((x, u, s)) + c[0] * sx / 2 * (1 if i & 1 else -1) + c[1] * su / 2 * (1 if i & 2 else -1) + c[2] * ss / 2 * (1 if i & 4 else -1)
            v.append((q.x, -q.z, q.y))
        me = bpy.data.meshes.new("solid")
        me.from_pydata(v, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        me.materials.append(m)
        scene.collection.objects.link(bpy.data.objects.new("solid", me))
