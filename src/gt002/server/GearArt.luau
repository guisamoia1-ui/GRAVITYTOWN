--!strict
-- GearArt: hangs the equipment a courier wears on their avatar, so that everybody sees it (REF-K01).
--
-- Like CargoArt this is only a picture: massless parts without collision, touch or queries on one weld. The server makes
-- the marks for the models, the lamps and the plaque; each client draws the models there (UptownArt) and lights the lamps
-- from the state of that avatar (GearLook). What a piece does is in Gear and GearStats, never here.
--
-- The models are drawn for the plain R15 body (tools/art/EquipmentKit.cs) and are stretched to the limb that wears them.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Gear"))

type Mark = { asset: string, at: CFrame?, name: string? }
type Lamp = { size: Vector3, at: CFrame }
type Look = {
	limbs: { string }, -- the first one the avatar has
	body: Vector3, -- the size of that limb for which it was drawn
	marks: { Mark },
	lamps: { Lamp },
	plaque: { size: Vector3, at: CFrame }?,
	name: string?,
}

local ORIGIN_TAG = "UptownArtOrigin"
local GEAR_TAG = "CourierGear" -- GearLook on each client lights and turns what has it
local UNLIT = Color3.fromRGB(150, 88, 28)
local INK = Color3.fromRGB(42, 39, 35)
local PLATE = Color3.fromRGB(205, 203, 192)

local ARM, TORSO, WAIST = Vector3.new(1, 1.05, 1), Vector3.new(2, 1.6, 1), Vector3.new(2, 0.4, 1)

local LOOKS: { [string]: Look } = {
	MK2 = {
		name = "GravityControllerMkII", -- as it has been called since GT-002
		limbs = { "RightLowerArm", "Right Arm" }, body = ARM,
		marks = { { asset = "GearMk2" } },
		lamps = { { size = Vector3.new(0.02, 0.17, 0.055), at = CFrame.new(0.738, 0, -0.32) } },
	},
	MK3 = {
		limbs = { "RightLowerArm", "Right Arm" }, body = ARM,
		marks = { { asset = "GearMk3" } },
		lamps = { { size = Vector3.new(0.02, 0.15, 0.045), at = CFrame.new(0.798, -0.11, -0.335) } },
	},
	LINEKEEPER = {
		limbs = { "LowerTorso", "Torso" }, body = WAIST,
		marks = { { asset = "GearLinekeeper" } },
		lamps = {
			{ size = Vector3.new(0.055, 0.095, 0.02), at = CFrame.new(-0.17, 0, -0.692) },
			{ size = Vector3.new(0.12, 0.05, 0.05), at = CFrame.new(-0.62, 0.335, 0.72) }, -- on the reel, for whoever walks behind
		},
		plaque = { size = Vector3.new(0.4, 0.14, 0.02), at = CFrame.new(0.12, 0, -0.67) },
	},
	FRAGILE_CRADLE = {
		limbs = { "UpperTorso", "Torso" }, body = TORSO,
		marks = { { asset = "GearCradle" } },
		lamps = { { size = Vector3.new(0.16, 0.055, 0.02), at = CFrame.new(0, 0.67, 1.253) } },
	},
	FREIGHT_HARNESS = {
		limbs = { "UpperTorso", "Torso" }, body = TORSO,
		marks = { { asset = "GearFreight" }, { asset = "GearFreightPack", name = "Pack" } },
		lamps = {},
	},
	WINDRUNNER = {
		limbs = { "UpperTorso", "Torso" }, body = TORSO,
		marks = { { asset = "GearWindrunner" }, { asset = "GearWindrunnerRings", name = "Rings", at = CFrame.new(-0.4, 0.3, -0.78) } },
		lamps = { { size = Vector3.new(0.1, 0.034, 0.02), at = CFrame.new(-0.4, -0.175, -0.792) } },
	},
}

-- Downtown makes the same six for the same places on the body (tools/art/LowerCity.cs): only the models are others.
local function alike(id: string, assets: { string }, name: string?)
	local look = table.clone(LOOKS[id])
	look.name = name
	look.marks = table.clone(look.marks)
	for index, asset in assets do
		local mark = table.clone(look.marks[index])
		mark.asset = asset
		look.marks[index] = mark
	end
	return look
end
LOOKS.SCRAP_DIAL = alike("MK2", { "GearScrapDial" })
LOOKS.RIVETLINE = alike("LINEKEEPER", { "GearRivetline" })
LOOKS.DUAL_COIL = alike("MK3", { "GearDualCoil" })
LOOKS.SHOCK_CRATE = alike("FRAGILE_CRADLE", { "GearShockCrate" })
LOOKS.RAIL_HARNESS = alike("FREIGHT_HARNESS", { "GearRailHarness", "GearRailPack" })
LOOKS.TETHER_CORE = alike("WINDRUNNER", { "GearTether", "GearTetherRings" })

local GearArt = {}

GearArt.TORSO = TORSO

-- How much a model has to be stretched for a limb. A body far from the plain one gets a piece that is a little loose or
-- tight, but never one that is out of shape.
function GearArt.fit(limb: Vector3, body: Vector3): Vector3
	local along = limb / body
	return Vector3.new(math.clamp(along.X, 0.6, 1.4), math.clamp(along.Y, 0.7, 1.4), math.clamp(along.Z, 0.6, 1.5))
end

local function newPart(name: string, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = false
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

local function hang(origin: BasePart, part: BasePart, offset: CFrame)
	part.CFrame = origin.CFrame * offset
	local weld = Instance.new("Weld")
	weld.Name = part.Name .. "Weld"
	weld.Part0, weld.Part1 = origin, part
	weld.C0 = offset
	weld.Parent = origin
	part.Parent = origin.Parent
end

local function stretch(at: CFrame, fit: Vector3): CFrame
	return CFrame.new(at.Position * fit) * at.Rotation
end

-- The rig of one piece for a limb of this size; its Origin goes to the middle of the limb.
function GearArt.new(gearId: string, limbSize: Vector3): Model
	local look = LOOKS[gearId]
	local fit = GearArt.fit(limbSize, look.body)
	local model = Instance.new("Model")
	model.Name = look.name or "Gear" .. gearId
	model:SetAttribute("Gear", gearId)
	local origin = newPart("Origin", Vector3.one * 0.2)
	origin.Transparency = 1
	origin.Parent = model
	model.PrimaryPart = origin
	for _, mark in look.marks do
		local place = newPart((mark.name or mark.asset) .. "Origin", Vector3.one * 0.2)
		place.Transparency = 1
		place:SetAttribute("Asset", mark.asset)
		place:SetAttribute("Scale", fit)
		hang(origin, place, stretch(mark.at or CFrame.identity, fit))
		CollectionService:AddTag(place, ORIGIN_TAG)
	end
	for _, lamp in look.lamps do
		local part = newPart("Lamp", lamp.size * fit)
		part.Color = UNLIT
		part.Material = Enum.Material.SmoothPlastic
		hang(origin, part, stretch(lamp.at, fit))
	end
	if look.plaque then
		local plate = newPart("Plaque", look.plaque.size * fit)
		plate.Color = PLATE
		plate.Material = Enum.Material.Metal
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 260
		gui.MaxDistance = 40
		gui.LightInfluence = 0.6
		local text = Instance.new("TextLabel")
		text.Name = "State"
		text.Size = UDim2.fromScale(0.94, 0.9)
		text.Position = UDim2.fromScale(0.03, 0.05)
		text.BackgroundTransparency = 1
		text.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
		text.TextColor3 = INK
		text.TextScaled = true
		text.Text = ""
		text.Parent = gui
		gui.Parent = plate
		hang(origin, plate, stretch(look.plaque.at, fit))
	end
	return model
end

-- The launcher of the Gravity Hook, on the thigh of everybody who has a leg to strap it to. It is no item of a slot: whoever
-- carries parcels has one. HookLook on each client takes it into the hand while it is in use.
local HOOK_BODY = Vector3.new(1, 1.2, 1)
local HOOK_SIZE = 0.64 -- of the drawn launcher, for an avatar of the usual height
-- The muzzle down along the leg, the grip to the back.
local HOLSTERED = CFrame.fromMatrix(Vector3.new(0.72, 0.14, 0.04), Vector3.xAxis, -Vector3.zAxis, Vector3.yAxis)

function GearArt.holster(character: Model)
	local limb = character:FindFirstChild("RightUpperLeg") or character:FindFirstChild("Right Leg")
	if character:FindFirstChild("GravityHookRig") or not (limb and limb:IsA("BasePart")) then
		return
	end
	local fit = GearArt.fit(limb.Size, HOOK_BODY)
	local root = character:FindFirstChild("HumanoidRootPart")
	local size = HOOK_SIZE * (if root and root:IsA("BasePart") then math.clamp(root.Size.Y / 2, 0.7, 1.4) else 1)
	local rig = Instance.new("Model")
	rig.Name = "GravityHookRig"
	local origin = newPart("Origin", Vector3.one * 0.2)
	origin.Transparency = 1
	origin.Parent = rig
	rig.PrimaryPart = origin
	for name, mark in { Holster = { "GearHookHolster", CFrame.identity }, Launcher = { "GearHook", HOLSTERED }, Claw = { "GearHookClaw", HOLSTERED * CFrame.new(0, 0, -0.92 * size) } } :: { [string]: { any } } do
		local place = newPart(name, Vector3.one * 0.2)
		place.Transparency = 1
		place:SetAttribute("Asset", mark[1])
		place:SetAttribute("Scale", if name == "Holster" then fit else size)
		hang(origin, place, stretch(mark[2], fit))
		CollectionService:AddTag(place, ORIGIN_TAG)
	end
	local place = CFrame.new(0, if limb.Name == "Right Leg" then limb.Size.Y * 0.2 else 0, 0)
	rig:PivotTo(limb.CFrame * place)
	local weld = Instance.new("Weld")
	weld.Name = "LimbWeld"
	weld.Part0, weld.Part1 = limb, origin
	weld.C0 = place
	weld.Parent = origin
	rig.Parent = character
end

-- The Gravity Lock Harness of everybody: the belt with its reel, and the clip that HarnessLook sends to a ring. Whoever has
-- bought a better belt wears that one instead and keeps the clip. It is no item of a slot and costs nothing.
local CLIPPED = CFrame.new(0.58, -0.25, 0.71)
local BUCKLED = CFrame.new(0, 0, -0.685) -- the stabilizer S0, over the buckle

-- `steady`: the stabilizer S0 sits on it, whichever belt it is (StabilizerRules).
function GearArt.belt(character: Model, bought: boolean, steady: boolean)
	local wanted = (if bought then "CLIP" else "BELT") .. (if steady then "+S0" else "")
	local worn = character:FindFirstChild("GravityHarness")
	if worn and worn:GetAttribute("Look") == wanted then
		return
	end
	local limb = character:FindFirstChild("LowerTorso") or character:FindFirstChild("Torso")
	if not (limb and limb:IsA("BasePart")) then
		return
	elseif worn then
		worn:Destroy()
	end
	local fit = GearArt.fit(limb.Size, if limb.Name == "Torso" then Vector3.new(WAIST.X, limb.Size.Y, WAIST.Z) else WAIST)
	local rig = Instance.new("Model")
	rig.Name = "GravityHarness"
	rig:SetAttribute("Look", wanted)
	local origin = newPart("Origin", Vector3.one * 0.2)
	origin.Transparency = 1
	origin:SetAttribute("Fit", fit)
	origin.Parent = rig
	rig.PrimaryPart = origin
	for _, mark in { { "Belt", "GearHarness", CFrame.identity }, { "Clip", "GearHarnessClip", CLIPPED }, { "Module", "GearStabilizer", BUCKLED } } :: { { any } } do
		if (mark[1] == "Belt" and bought) or (mark[1] == "Module" and not steady) then
			continue
		end
		local place = newPart(mark[1], Vector3.one * 0.2)
		place.Transparency = 1
		place:SetAttribute("Asset", mark[2])
		place:SetAttribute("Scale", if mark[1] == "Belt" then fit else (fit.X + fit.Z) / 2)
		hang(origin, place, stretch(mark[3], fit))
		CollectionService:AddTag(place, ORIGIN_TAG)
	end
	local place = CFrame.new(0, if limb.Name == "Torso" then -limb.Size.Y / 2 + 0.2 else 0, 0)
	rig:PivotTo(limb.CFrame * place)
	local weld = Instance.new("Weld")
	weld.Name = "LimbWeld"
	weld.Part0, weld.Part1 = limb, origin
	weld.C0 = place
	weld.Parent = origin
	rig.Parent = character
end

-- What the back shows while a cargo of this kind is on it: nothing that would stand in the box, and no bedroll in its place.
local function variantOf(gearId: string, carried: string?): string?
	if carried == nil then
		return "WHOLE"
	elseif gearId == "FRAGILE_CRADLE" or gearId == "SHOCK_CRATE" then
		return if carried == "FRAGILE" then "WHOLE" else nil
	elseif gearId == "FREIGHT_HARNESS" or gearId == "RAIL_HARNESS" then
		return if carried == "FRAGILE" then nil else "LOADED"
	end
	return "WHOLE"
end

-- Brings an avatar to exactly this loadout. Costs nothing when nothing changed; an avatar without the limb goes without the
-- picture and keeps the effect.
function GearArt.dress(character: Model, loadout: Gear.Loadout, carried: string?)
	for _, slot in Gear.Slots do
		local id = loadout[slot]
		local variant = if id and LOOKS[id] then variantOf(id, carried) else nil
		local wanted = if variant then `{id}:{variant}` else nil
		local worn = false
		for _, child in character:GetChildren() do
			if child:GetAttribute("GearSlot") == slot then
				if child:GetAttribute("Look") == wanted and not worn then
					worn = true
				else
					child:Destroy()
				end
			end
		end
		if wanted == nil or worn then
			continue
		end
		local limb: BasePart?
		for _, name in LOOKS[id].limbs do
			local found = character:FindFirstChild(name)
			if limb == nil and found and found:IsA("BasePart") then
				limb = found
			end
		end
		if limb == nil then
			continue
		end
		local rig = GearArt.new(id, limb.Size)
		rig:SetAttribute("GearSlot", slot)
		rig:SetAttribute("Look", wanted)
		if variant == "LOADED" then
			local pack = rig:FindFirstChild("PackOrigin")
			if pack then
				pack:Destroy()
			end
		end
		local origin = rig.PrimaryPart :: BasePart
		-- An R6 avatar has one torso: its belt goes to the lower end of it.
		local place = CFrame.identity
		if limb.Name == "Torso" then
			place = CFrame.new(0, if slot == "ANCHOR" then -limb.Size.Y / 2 + 0.2 else 0, 0)
		elseif limb.Name == "Right Arm" then
			place = CFrame.new(0, -limb.Size.Y * 0.2, 0)
		elseif slot == "CONTROL" then
			place = CFrame.new(0, -limb.Size.Y * 0.08, 0)
		end
		rig:PivotTo(limb.CFrame * place)
		local weld = Instance.new("Weld")
		weld.Name = "LimbWeld"
		weld.Part0, weld.Part1 = limb, origin
		weld.C0 = place
		weld.Parent = origin
		rig.Parent = character
		CollectionService:AddTag(rig, GEAR_TAG)
	end
end

return GearArt
