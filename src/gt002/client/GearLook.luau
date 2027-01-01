--!strict
-- GearLook: equipment that shows what it is doing, on every avatar this client can see. Only a picture: it reads the state
-- the server keeps on the avatar and changes nothing but lamps, the plaque, the line and the rings on this screen.
--
--   wrist           the lamp is on while its courier steers through the air
--   belt            LOCKED and lit while the line holds a ring, OPEN otherwise; the line itself is drawn by HarnessLook
--   cradle          the lamp is on while something fragile is under the glass
--   chest           the rings turn faster and leave two threads of wind behind while the core lifts
--   stabilizer      the ring of light on the belt turns while the S0 is on, quicker in the air, and is out while it is off; a
--                   ring of light leaves it when it starts

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local StabilizerRules = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("StabilizerRules"))
local Gear = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Gear"))

local ArtRig = require(script.Parent.ArtRig)
local Audio = require(script.Parent.Audio)
local UptownArt = require(script.Parent.UptownArt)
local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))

type Rig = {
	model: Model,
	gear: string,
	lit: boolean?,
	angle: number,
	wind: { Trail },
}

local GEAR_TAG = "CourierGear"
local SEEN_FROM = 140 -- studs; further away nobody can tell
local LIT, UNLIT = Color3.fromRGB(255, 158, 38), Color3.fromRGB(150, 88, 28)

local IDLE_TURN, LIFT_TURN = 0.5, 15 -- radians a second
local LIFT_SPEED = 6 -- studs/s upwards


local SPIN, SPIN_IN_AIR = 1.4, 5.5 -- radians a second of the ring on the belt
local RUNS, RESTS = Color3.fromRGB(104, 232, 236), Color3.fromRGB(52, 74, 78)
local PULSE_SECONDS, PULSE_STUDS = 0.85, 3.1 -- of the light that leaves it, and how far it goes around the waist
local RING_RADIUS = 4.8 -- of TrialRing, as it was made

-- One stabilizer that is worn, whoever wears it.
type Steady = { mode: any, angle: number, spin: number, pulseAt: number, pulse: ArtRig.Rig?, dressed: Instance? }

local GearLook = {}

local rigs: { [Instance]: Rig } = {}
local steadies: { [Player]: Steady } = {}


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

		wind = if slot == "CORE" then newWind(model) else {},
	}
end

-- The stabilizer on the belt of one player: what it does is what the server wrote on them.
local function steady(player: Player, deltaTime: number, from: Vector3)
	local mode = player:GetAttribute(StabilizerRules.MODE)
	local character = player.Character
	local harness = character and character:FindFirstChild("GravityHarness")
	local place = harness and harness:FindFirstChild("Module")
	local state = steadies[player]
	if state == nil then
		state = { mode = mode, angle = 0, spin = 0, pulseAt = -math.huge, pulse = nil, dressed = nil }
		steadies[player] = state
	end
	local worn = state :: Steady
	if worn.mode == nil then
		worn.mode = mode -- what they came with
	end
	if place == nil or not place:IsA("BasePart") or (place.Position - from).Magnitude > SEEN_FROM then
		if place then
			worn.mode, worn.dressed = mode, nil -- it changed where nobody saw it
		end
		if worn.pulse then
			ArtRig.drop(worn.pulse)
			worn.pulse = nil
		end
		return
	end
	local runs = mode == "ON" or mode == nil
	if mode ~= worn.mode then
		-- Heard and seen when it changes under one's eyes: never for somebody who has just come in with it.
		if worn.mode ~= nil and mode ~= nil and (runs or mode == "OFF") then
			Audio.at(if runs then "STABILIZER_ON" else "STABILIZER_OFF", place.Position, player == Players.LocalPlayer)
			worn.pulseAt = if runs then os.clock() else -math.huge
		end
		worn.mode, worn.dressed = mode, nil
	end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local inAir = root ~= nil and root:GetAttribute("GT_State") == "FREE"
	worn.spin += ((if not runs then 0 elseif inAir then SPIN_IN_AIR else SPIN) - worn.spin) * (1 - math.exp(-5 * deltaTime))
	worn.angle = (worn.angle + worn.spin * deltaTime) % (2 * math.pi)
	for _, part in UptownArt.partsOf(place) do
		if part.Name == "GlowOwn" then
			local weld = part:FindFirstChild("ArtWeld")
			if weld and weld:IsA("Weld") then
				weld.C0 = CFrame.Angles(0, 0, worn.angle) * CFrame.new(weld.C0.Position)
			end
			if worn.dressed ~= part then
				worn.dressed = part
				part.Color = if runs then RUNS else RESTS
				part.Material = if runs then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
		end
	end
	local age = (os.clock() - worn.pulseAt) / PULSE_SECONDS
	if age < 1 then
		local pulse = worn.pulse or ArtRig.new("TrialRing", workspace)
		worn.pulse = pulse
		ArtRig.glow(pulse, RUNS)
		ArtRig.fade(pulse, age ^ 1.5)
		-- level with the belt, from the body outwards: it is seen from behind too, which is where one looks from
		ArtRig.place(pulse, place.CFrame * CFrame.new(0, 0, 0.685) * CFrame.Angles(math.pi / 2, 0, 0), (1.2 + (PULSE_STUDS - 1.2) * (1 - (1 - age) ^ 2)) / RING_RADIUS)
	elseif worn.pulse then
		ArtRig.drop(worn.pulse)
		worn.pulse = nil
	end
end

function GearLook.start()
	Players.PlayerRemoving:Connect(function(player)
		local worn = steadies[player]
		if worn and worn.pulse then
			ArtRig.drop(worn.pulse)
		end
		steadies[player] = nil
	end)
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
		for _, player in if camera then Players:GetPlayers() else {} do
			steady(player, deltaTime, camera.CFrame.Position)
		end
	end)
end

return GearLook
