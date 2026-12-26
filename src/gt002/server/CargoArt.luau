--!strict
-- CargoArt: the visual rigs that travel with an avatar: the cargo on a simple harness, its lock and the Mk II wrist.
--
-- Visual only. Every part is massless, unanchored and without collision, touch or queries, and hangs from the rig's
-- Origin by welds; attaching a rig adds one weld to the avatar and destroying it leaves nothing behind.
-- Who owns a cargo and what state it is in is decided elsewhere, on the server. This module only shows it.
-- The server makes the light parts and marks where the models go; each client hangs the meshes there (UptownArt).

local CollectionService = game:GetService("CollectionService")

export type LockState = "OFF" | "OPEN" | "LOCKED"

local STRAP_COLOR = Color3.fromRGB(217, 130, 43) -- WebbingOrange
local LEATHER_COLOR = Color3.fromRGB(92, 58, 38)
local BRASS_COLOR = Color3.fromRGB(199, 154, 75)
local PETROL_COLOR = Color3.fromRGB(31, 95, 99)
local AMBER_COLOR = Color3.fromRGB(235, 140, 45) -- neon turns the palette amber into yellow, so this one is deeper
local CREAM_COLOR = Color3.fromRGB(233, 217, 182)
local INK_COLOR = Color3.fromRGB(42, 39, 35)

local ORIGIN_TAG = "UptownArtOrigin"
local LOCK_SCALE = 0.5

local CargoArt = {}

local function prepare(part: BasePart)
	part.Anchored = false
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
end

local function hang(origin: BasePart, part: BasePart, offset: CFrame)
	prepare(part)
	part.CFrame = origin.CFrame * offset
	local weld = Instance.new("Weld")
	weld.Name = part.Name .. "Weld"
	weld.Part0 = origin
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = origin
	part.Parent = origin.Parent
end

local function newOrigin(name: string): Part
	local origin = Instance.new("Part")
	origin.Name = name
	origin.Size = Vector3.new(0.2, 0.2, 0.2)
	origin.Transparency = 1
	origin.CastShadow = false
	return origin
end

local function newRig(name: string): (Model, BasePart)
	local model = Instance.new("Model")
	model.Name = name
	local origin = newOrigin("Origin")
	prepare(origin)
	origin.Parent = model
	model.PrimaryPart = origin
	return model, origin
end

local function newPart(name: string, size: Vector3, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

-- Marks where an original model goes on a rig: `offset` is where the model's own origin ends up.
local function hangAsset(origin: BasePart, assetName: string, offset: CFrame, scale: number)
	local mark = newOrigin(assetName .. "Origin")
	mark:SetAttribute("Asset", assetName)
	mark:SetAttribute("Scale", scale)
	hang(origin, mark, offset)
	CollectionService:AddTag(mark, ORIGIN_TAG)
end

-- Clients turn the drum and light the lamp of the lock from this one value.
function CargoArt.setLockState(model: Model, state: LockState)
	model:SetAttribute("LockState", state)
end

local function addLabel(origin: BasePart, text: string, offset: CFrame)
	local plate = newPart("Label", Vector3.new(1.05, 0.55, 0.04), CREAM_COLOR, Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.MaxDistance = 60
	gui.PixelsPerStud = 120
	gui.LightInfluence = 0.5
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.9, 0.84)
	label.Position = UDim2.fromScale(0.05, 0.08)
	label.BackgroundTransparency = 1
	label.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
	label.TextColor3 = INK_COLOR
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
	gui.Parent = plate
	hang(origin, plate, offset)
end

-- A cargo to carry on the back. assetName is "CargoBoxRoof7", whose label is printed on it, or "CrateMedium", which
-- takes its destination from `label`. torsoSize fits the straps to the avatar. Starts OPEN.
function CargoArt.newCarry(assetName: string, torsoSize: Vector3, label: string?): Model
	local model, origin = newRig("CarriedCargo")
	local boxDepth = if assetName == "CrateMedium" then 1.5 else 1.29
	local boxHeight = if assetName == "CrateMedium" then 1.25 else 0.98
	local back = torsoSize.Z / 2
	local box = CFrame.new(0, 0.05, back + 0.12 + boxDepth / 2)
	hangAsset(origin, assetName, box, 1)
	if label then
		addLabel(origin, label, box * CFrame.new(0, 0, boxDepth / 2 + 0.03) * CFrame.Angles(0, math.pi, 0))
	end

	-- Lock and carabiner sit on top of the box. The display faces backwards, to the player's own camera.
	local top = boxHeight / 2
	local lockBase = box * CFrame.new(0.34, top + 0.18, 0.34) * CFrame.Angles(0, math.pi, 0)
	hangAsset(origin, "CargoLock", lockBase, LOCK_SCALE)
	hangAsset(origin, "CarabinerSmall", box * CFrame.new(-0.3, top + 0.22, 0) * CFrame.Angles(0, math.pi / 2, 0), 0.75)

	-- Harness: a board on the back, two shoulder straps and a chest strap.
	local x = torsoSize.X * 0.27
	hang(origin, newPart("BackBoard", Vector3.new(torsoSize.X * 0.72, torsoSize.Y * 0.9, 0.1), LEATHER_COLOR, Enum.Material.Leather), CFrame.new(0, 0, back + 0.05))
	for _, side in { -1, 1 } do
		local name = if side < 0 then "Left" else "Right"
		hang(origin, newPart("StrapFront" .. name, Vector3.new(0.2, torsoSize.Y * 0.98, 0.06), STRAP_COLOR, Enum.Material.Fabric), CFrame.new(side * x, 0, -back - 0.03))
		hang(origin, newPart("StrapTop" .. name, Vector3.new(0.2, 0.06, torsoSize.Z + 0.12), STRAP_COLOR, Enum.Material.Fabric), CFrame.new(side * x, torsoSize.Y / 2 + 0.02, 0))
	end
	hang(origin, newPart("ChestStrap", Vector3.new(x * 2 + 0.2, 0.16, 0.05), STRAP_COLOR, Enum.Material.Fabric), CFrame.new(0, torsoSize.Y * 0.12, -back - 0.06))
	hang(origin, newPart("Buckle", Vector3.new(0.26, 0.24, 0.05), BRASS_COLOR, Enum.Material.Metal), CFrame.new(0, torsoSize.Y * 0.12, -back - 0.1))
	CargoArt.setLockState(model, "OPEN")
	return model
end

-- Gravity Controller Mk II (REF-009 D, REF-004 D): leather band, brass bezel, amber dial, petrol plates.
-- An original made of simple parts: the library has no model for it. armSize fits the band to the lower arm.
function CargoArt.newWristController(armSize: Vector3): Model
	local model, origin = newRig("GravityControllerMkII")
	local wide, deep = armSize.X + 0.1, armSize.Z + 0.1
	hang(origin, newPart("Band", Vector3.new(wide, 0.42, deep), LEATHER_COLOR, Enum.Material.Leather), CFrame.identity)
	hang(origin, newPart("BandEdgeTop", Vector3.new(wide + 0.04, 0.07, deep + 0.04), BRASS_COLOR, Enum.Material.Metal), CFrame.new(0, 0.2, 0))
	hang(origin, newPart("BandEdgeBottom", Vector3.new(wide + 0.04, 0.07, deep + 0.04), BRASS_COLOR, Enum.Material.Metal), CFrame.new(0, -0.2, 0))
	-- The dial faces outwards (+X of the right arm). Cylinders lie along X already.
	local face = wide / 2
	hang(origin, newPart("Bezel", Vector3.new(0.16, 0.62, 0.62), BRASS_COLOR, Enum.Material.Metal, Enum.PartType.Cylinder), CFrame.new(face + 0.07, 0, 0))
	hang(origin, newPart("Dial", Vector3.new(0.05, 0.46, 0.46), CREAM_COLOR, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder), CFrame.new(face + 0.14, 0, 0))
	hang(origin, newPart("DialLight", Vector3.new(0.06, 0.18, 0.18), AMBER_COLOR, Enum.Material.Neon, Enum.PartType.Cylinder), CFrame.new(face + 0.15, 0, 0))
	hang(origin, newPart("Needle", Vector3.new(0.02, 0.2, 0.035), INK_COLOR, Enum.Material.Metal), CFrame.new(face + 0.185, 0.1, 0) * CFrame.Angles(math.rad(35), 0, 0) * CFrame.new(0, 0.05, 0))
	for _, side in { -1, 1 } do
		local name = if side < 0 then "Front" else "Back"
		hang(origin, newPart("Plate" .. name, Vector3.new(0.09, 0.36, 0.17), PETROL_COLOR, Enum.Material.Metal), CFrame.new(face + 0.05, 0, side * 0.4))
		hang(origin, newPart("Tube" .. name, Vector3.new(0.3, 0.09, 0.09), AMBER_COLOR, Enum.Material.Neon, Enum.PartType.Cylinder), CFrame.new(face + 0.12, 0, side * 0.4) * CFrame.Angles(0, 0, math.pi / 2))
	end
	return model
end

-- Puts a rig on a limb. The model must not be parented yet; destroying it later removes the weld with it.
function CargoArt.attach(limb: BasePart, model: Model, offset: CFrame?)
	local origin = model.PrimaryPart
	assert(origin, "the rig has no Origin")
	local place = offset or CFrame.identity
	model:PivotTo(limb.CFrame * place)
	local weld = Instance.new("Weld")
	weld.Name = "LimbWeld"
	weld.Part0 = limb
	weld.Part1 = origin
	weld.C0 = place
	weld.Parent = origin
	model.Parent = limb.Parent
end

return CargoArt
