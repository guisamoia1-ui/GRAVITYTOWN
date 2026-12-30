--!strict
-- CargoArt: the cargo that travels with an avatar, on a simple harness or in the equipment made for it, with its lock.
--
-- Visual only. Every part is massless, unanchored and without collision, touch or queries, and hangs from the rig's
-- Origin by welds; attaching a rig adds one weld to the avatar and destroying it leaves nothing behind.
-- Who owns a cargo and what state it is in is decided elsewhere, on the server. This module only shows it.
-- The server makes the light parts and marks where the models go; each client hangs the meshes there (UptownArt).

local CollectionService = game:GetService("CollectionService")

local GearArt = require(script.Parent.GearArt)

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

-- How a box sits on a harness: its model, its size, and where its destination is written.
type Box = { asset: string, wide: number, high: number, deep: number, plate: Vector2, at: Vector2 }
local BOXES: { [string]: Box } = {
	CargoBoxRoof7 = { asset = "CargoBoxRoof7", wide = 1.29, high = 0.98, deep = 1.29, plate = Vector2.new(1.05, 0.55), at = Vector2.zero },
	CrateMedium = { asset = "CrateMedium", wide = 1.5, high = 1.25, deep = 1.5, plate = Vector2.new(1.05, 0.55), at = Vector2.zero },
	FRAGILE = { asset = "CrateFragile", wide = 1.32, high = 0.84, deep = 1.06, plate = Vector2.new(0.72, 0.36), at = Vector2.new(-0.18, 0) },
	CrateGlass = { asset = "CrateGlass", wide = 1.32, high = 0.84, deep = 1.06, plate = Vector2.new(0.72, 0.36), at = Vector2.new(-0.18, 0) },
	HEAVY = { asset = "CrateHeavy", wide = 1.3, high = 1.12, deep = 0.94, plate = Vector2.new(0.8, 0.28), at = Vector2.new(0, -0.34) },
}
local GOOD, WORN, POOR = Color3.fromRGB(111, 170, 98), AMBER_COLOR, Color3.fromRGB(190, 62, 40)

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

-- The strip on a fragile cargo: as long and as green as what is left of it.
function CargoArt.setCondition(model: Model, condition: number)
	local strip, origin = model:FindFirstChild("Condition"), model.PrimaryPart
	local weld = origin and origin:FindFirstChild("ConditionWeld")
	if strip and strip:IsA("BasePart") and weld and weld:IsA("Weld") then
		local share = math.clamp(condition / 100, 0.02, 1)
		local full = strip:GetAttribute("Full") :: number
		strip.Size = Vector3.new(full * share, strip.Size.Y, strip.Size.Z)
		strip.Color = if condition > 70 then GOOD elseif condition > 40 then WORN else POOR
		local middle = strip:GetAttribute("Middle") :: CFrame
		weld.C0 = middle * CFrame.new(full * (1 - share) / 2, 0, 0)
	end
end

local function addCondition(model: Model, origin: BasePart, offset: CFrame, long: number)
	hang(origin, newPart("ConditionBack", Vector3.new(long + 0.06, 0.12, 0.03), INK_COLOR, Enum.Material.SmoothPlastic), offset)
	local strip = newPart("Condition", Vector3.new(long, 0.07, 0.03), GOOD, Enum.Material.Neon)
	local middle = offset * CFrame.new(0, 0, -0.012)
	strip:SetAttribute("Full", long)
	strip:SetAttribute("Middle", middle)
	hang(origin, strip, middle)
	CargoArt.setCondition(model, 100)
end

local function addLabel(origin: BasePart, text: string, offset: CFrame, size: Vector2)
	local plate = newPart("Label", Vector3.new(size.X, size.Y, 0.04), CREAM_COLOR, Enum.Material.SmoothPlastic)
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

-- A cargo to carry on the back. assetName is "CargoBoxRoof7", whose label is printed on it, "CrateGlass", or "CrateMedium",
-- which takes its destination from `label`; a fragile or a heavy cargo has its own crate instead. torsoSize fits the straps to the
-- avatar. `gear` is what the courier wears on the back: what was made for a kind of cargo carries it, and GearArt hides
-- what was not. Starts OPEN.
function CargoArt.newCarry(assetName: string, torsoSize: Vector3, label: string?, kind: string?, gear: string?): Model
	local model, origin = newRig("CarriedCargo")
	local back, turned = torsoSize.Z / 2, CFrame.Angles(0, math.pi, 0)
	if kind == "FRAGILE" and (gear == "FRAGILE_CRADLE" or gear == "SHOCK_CRATE") then
		-- Under the dome of the Cradle, on its cushion (GearArt has the same numbers).
		local fit = GearArt.fit(torsoSize, GearArt.TORSO)
		hangAsset(origin, if assetName == "CrateGlass" then "ParcelGlass" else "ParcelFragile", CFrame.new(Vector3.new(0, -0.27, 1) * fit), 1.15)
		hangAsset(origin, "CargoLock", CFrame.new(Vector3.new(0, 0.86, 0.98) * fit) * turned, LOCK_SCALE)
		if label then
			addLabel(origin, label, CFrame.new(Vector3.new(0, -0.5, 1.4) * fit) * turned, Vector2.new(0.52, 0.17))
		end
		addCondition(model, origin, CFrame.new(Vector3.new(0, 0.44, 1.23) * fit) * turned, 0.4)
		CargoArt.setLockState(model, "OPEN")
		return model
	end
	local size = BOXES[if kind and BOXES[kind] and assetName ~= "CrateGlass" then kind else assetName] or BOXES.CrateMedium
	local framed = (gear == "FREIGHT_HARNESS" or gear == "RAIL_HARNESS") and kind ~= nil and kind ~= "FRAGILE"
	local scale, box = 1, CFrame.new(0, 0.05, back + 0.12 + size.deep / 2)
	if framed then -- on the tray of the frame, against its rungs
		local fit = GearArt.fit(torsoSize, GearArt.TORSO)
		scale = math.min(1, 1.02 / size.high, 1.2 / size.wide)
		box = CFrame.new(0, -0.36 * fit.Y + size.high * scale / 2, 0.68 * fit.Z + size.deep * scale / 2)
	end
	hangAsset(origin, size.asset, box, scale)
	if label then
		addLabel(origin, label, box * CFrame.new(-size.at.X * scale, size.at.Y * scale, size.deep * scale / 2 + 0.03) * turned, size.plate * scale)
	end
	if kind == "FRAGILE" then
		addCondition(model, origin, box * CFrame.new(-size.at.X, -size.high / 2 + 0.1, size.deep / 2 + 0.04) * turned, 0.7)
	end

	-- Lock and carabiner sit on top of the box. The display faces backwards, to the player's own camera.
	local top = size.high * scale / 2
	local lockBase = box * CFrame.new(0.34, top + 0.18, math.min(0.34, size.deep * scale / 2 - 0.14)) * turned
	hangAsset(origin, "CargoLock", lockBase, LOCK_SCALE)
	hangAsset(origin, "CarabinerSmall", box * CFrame.new(-0.3, top + 0.22, 0) * CFrame.Angles(0, math.pi / 2, 0), 0.75)

	if framed then
		CargoArt.setLockState(model, "OPEN")
		return model
	end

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

-- One model on an avatar, and nothing else (server/Field).
function CargoArt.newHung(assetName: string, scale: number): Model
	local model, origin = newRig(assetName)
	hangAsset(origin, assetName, CFrame.identity, scale)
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
