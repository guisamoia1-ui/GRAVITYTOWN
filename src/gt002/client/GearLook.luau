--!strict
-- GearLook: equipment that shows what it is doing, on every avatar this client can see. Only a picture: it reads the state
-- the server keeps on the avatar and changes nothing but lamps, the plaque, the line and the rings on this screen.
--
--   wrist           the lamp is on while its courier steers through the air
--   belt            LOCKED and lit while the line holds a ring, OPEN otherwise; the line itself runs to that ring
--   cradle          the lamp is on while something fragile is under the glass
--   chest           the rings turn faster and leave two threads of wind behind while the core lifts

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Gear = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Gear"))
local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("WorldRegistry"))
local UptownArt = require(script.Parent.UptownArt)
local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))

type Rig = {
	model: Model,
	gear: string,
	lit: boolean?,
	angle: number,
	line: { beam: Beam, from: Attachment, to: Attachment, hook: BasePart }?,
	reach: number, -- 0 the line is in the reel, 1 it is at the ring
	ring: Vector3,
	wind: { Trail },
}

local GEAR_TAG = "CourierGear"
local SEEN_FROM = 140 -- studs; further away nobody can tell
local LIT, UNLIT = Color3.fromRGB(255, 158, 38), Color3.fromRGB(150, 88, 28)
local THROW_SECONDS, REEL_SECONDS = 0.1, 0.22
local IDLE_TURN, LIFT_TURN = 0.5, 15 -- radians a second
local LIFT_SPEED = 6 -- studs/s upwards
local REEL_AT = Vector3.new(-0.6, 0.03, 0.8)

local GearLook = {}

local rigs: { [Instance]: Rig } = {}

local function newLine(model: Model): any
	local origin = model.PrimaryPart
	if origin == nil then
		return nil
	end
	local from = Instance.new("Attachment")
	from.Name = "LineFrom"
	from.Position = REEL_AT
	from.Parent = origin
	local hook = Instance.new("Part")
	hook.Name = "LineHook"
	hook.Size = Vector3.new(0.16, 0.34, 0.1)
	hook.Color = Color3.fromRGB(199, 154, 75)
	hook.Material = Enum.Material.Metal
	hook.Anchored, hook.CanCollide, hook.CanQuery, hook.CanTouch, hook.CastShadow = true, false, false, false, false
	hook.Transparency = 1
	hook.Parent = model
	local to = Instance.new("Attachment")
	to.Parent = hook
	local beam = Instance.new("Beam")
	beam.Name = "Line"
	beam.Attachment0, beam.Attachment1 = from, to
	beam.Width0, beam.Width1 = 0.09, 0.09
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Color = ColorSequence.new(Color3.fromRGB(176, 180, 178))
	beam.LightInfluence = 0.8
	beam.Transparency = NumberSequence.new(0)
	beam.Enabled = false
	beam.Parent = hook
	return { beam = beam, from = from, to = to, hook = hook }
end

local function newWind(model: Model): { Trail }
	local trails: { Trail } = {}
	local origin = model.PrimaryPart
	for _, side in if origin then { -1, 1 } else {} do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(side * 0.95, -0.5, 0.2), Vector3.new(side * 1.05, -0.5, 0.2)
		a.Parent, b.Parent = origin, origin
		local trail = Instance.new("Trail")
		trail.Name = "Wind"
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Lifetime = 0.45
		trail.Color = ColorSequence.new(Color3.fromRGB(244, 238, 224))
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
		trail.FaceCamera = true
		trail.LightInfluence = 0.5
		trail.Enabled = false
		trail.Parent = origin
		table.insert(trails, trail)
	end
	return trails
end

local function light(rig: Rig, on: boolean)
	if rig.lit == on then
		return
	end
	rig.lit = on
	for _, part in rig.model:GetChildren() do
		if part.Name == "Lamp" and part:IsA("BasePart") then
			part.Color = if on then LIT else UNLIT
			part.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		elseif part.Name == "Plaque" then
			local text = part:FindFirstChild("State", true)
			if text and text:IsA("TextLabel") then
				text.Text = UptownStrings.get(if on then "gear.line.locked" else "gear.line.open")
			end
		end
	end
end

local function drawLine(rig: Rig, root: BasePart, held: boolean, deltaTime: number)
	local line = rig.line
	if line == nil then
		return
	end
	local anchor = if held then WorldRegistry.getAnchor(tostring(root:GetAttribute("GT_AnchorId"))) else nil
	if anchor then
		rig.ring = anchor.part.Position
		rig.reach = math.min(1, rig.reach + deltaTime / THROW_SECONDS)
	else
		rig.reach = math.max(0, rig.reach - deltaTime / REEL_SECONDS)
	end
	local shown = rig.reach > 0
	line.beam.Enabled = shown
	line.hook.Transparency = if shown then 0 else 1
	if shown then
		local start = line.from.WorldPosition
		local tip = start:Lerp(rig.ring, rig.reach)
		line.hook.CFrame = if (rig.ring - start).Magnitude > 0.1 then CFrame.lookAt(tip, rig.ring) * CFrame.Angles(math.pi / 2, 0, 0) else CFrame.new(tip)
	end
end

local function turnRings(rig: Rig, lifting: boolean, deltaTime: number)
	rig.angle = (rig.angle + deltaTime * (if lifting then LIFT_TURN else IDLE_TURN)) % (2 * math.pi)
	local origin = rig.model:FindFirstChild("RingsOrigin")
	if origin and origin:IsA("BasePart") then
		for _, part in UptownArt.partsOf(origin) do
			local weld = part:FindFirstChild("ArtWeld")
			if weld and weld:IsA("Weld") then
				weld.C0 = CFrame.Angles(0.35, rig.angle, 0.2) * CFrame.new(weld.C0.Position)
			end
		end
	end
	for _, trail in rig.wind do
		trail.Enabled = lifting
	end
end

local function show(rig: Rig, deltaTime: number, from: Vector3)
	local character = rig.model.Parent
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (character and root and root:IsA("BasePart")) or (root.Position - from).Magnitude > SEEN_FROM then
		return
	end
	local state = root:GetAttribute("GT_State")
	local item = Gear.List[rig.gear]
	if item == nil then
		return
	elseif item.slot == "ANCHOR" then
		light(rig, state == "ANCHORED")
		drawLine(rig, root, state == "ANCHORED", deltaTime)
	elseif item.slot == "CORE" then
		local lifting = state == "FREE" and root.AssemblyLinearVelocity.Y > LIFT_SPEED
		light(rig, lifting)
		turnRings(rig, lifting, deltaTime)
	elseif item.impact then
		light(rig, character:FindFirstChild("CarriedCargo") ~= nil)
	else
		light(rig, state == "FREE")
	end
end

local function add(model: Instance)
	local gear = model:GetAttribute("Gear")
	if not model:IsA("Model") or type(gear) ~= "string" or rigs[model] then
		return
	end
	local slot = if Gear.List[gear] then Gear.List[gear].slot else nil
	rigs[model] = {
		model = model,
		gear = gear,
		angle = 0,
		line = if slot == "ANCHOR" then newLine(model) else nil,
		reach = 0,
		ring = Vector3.zero,
		wind = if slot == "CORE" then newWind(model) else {},
	}
end

function GearLook.start()
	CollectionService:GetInstanceAddedSignal(GEAR_TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(GEAR_TAG):Connect(function(model)
		rigs[model] = nil -- its line and trails are inside it and go with it
	end)
	for _, model in CollectionService:GetTagged(GEAR_TAG) do
		add(model)
	end
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		for _, rig in if camera then rigs else {} do
			show(rig, deltaTime, camera.CFrame.Position)
		end
	end)
end

return GearLook
