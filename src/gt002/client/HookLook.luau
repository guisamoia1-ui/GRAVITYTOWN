--!strict
-- HookLook: the Gravity Hook as everybody sees it: the launcher goes from the thigh into the hand, the claw flies to the edge
-- and bites, the rope stands between them, and all of it comes back. Only a picture: it reads what the simulation keeps on an
-- avatar (PlayerTraversal, HOOKED and LEDGE) and changes nothing but parts of this screen.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local HookRules = require(GravityLab:WaitForChild("HookRules"))
local Chimes = require(script.Parent.Chimes)
local Nudge = require(script.Parent.Nudge)
local Quality = require(script.Parent.Quality)
local UptownArt = require(script.Parent.UptownArt)

type Rig = {
	root: BasePart,
	model: Model,
	hand: BasePart,
	inHand: CFrame, -- the launcher in it
	mouth: CFrame, -- where the claw sits, seen from the launcher
	launcher: BasePart, -- the origins that the server hung on the thigh
	claw: BasePart,
	places: { [BasePart]: CFrame }, -- of the drawn pieces, about their origin
	drawn: boolean?, -- in the hand
	state: string,
	since: number,
	edge: Vector3,
	from: Vector3, -- where the claw was when it began to come back
	reach: number, -- 0 the claw is on the launcher, 1 it sits on the edge
	bitten: boolean,
	muzzle: Attachment,
	line: { beam: Beam, tip: BasePart, eye: Attachment, meshes: { BasePart } }?,
}

local SEEN_FROM = 180 -- studs
local REEL_SECONDS = 0.16
local AWAY_SECONDS = 0.45 -- after that the launcher is back on the thigh
local FEET = 3 -- HookWorld.FEET
local GRIP = Vector3.new(0, 0.57, 0.57) -- of the drawn launcher: from its middle to where the fist holds it, down and back
local AXES = CFrame.fromMatrix(Vector3.zero, Vector3.xAxis, -Vector3.zAxis, Vector3.yAxis) -- the muzzle along the arm
local MUZZLE = 0.92 -- ahead of its middle
local ROPE = Color3.fromRGB(150, 122, 86)

local HookLook = {}

local rigs: { [Player]: Rig } = {}
local sparks: ParticleEmitter? = nil

local function newSparks(): ParticleEmitter
	local part = Instance.new("Part")
	part.Name = "HookSparks"
	part.Size = Vector3.one * 0.3
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 196, 96))
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.34), NumberSequenceKeypoint.new(1, 0) })
	emitter.Lifetime = NumberRange.new(0.18, 0.36)
	emitter.Speed = NumberRange.new(5, 12)
	emitter.SpreadAngle = Vector2.new(70, 70)
	emitter.Acceleration = Vector3.new(0, -40, 0)
	emitter.LightEmission = 0.7
	emitter.Rate = 0
	emitter.Parent = part
	part.Parent = workspace
	return emitter
end

local function spark(at: Vector3)
	local emitter = sparks or newSparks()
	sparks = emitter
	;(emitter.Parent :: BasePart).Position = at
	emitter:Emit(if Quality.getLook().extras then 9 else 4)
end

local function rigOf(player: Player): Rig?
	local character = player.Character
	local model = character and character:FindFirstChild("GravityHookRig")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (character and model and model:IsA("Model") and root and root:IsA("BasePart")) then
		rigs[player] = nil
		return nil
	end
	local rig = rigs[player]
	if rig and rig.model == model and rig.hand.Parent then
		return rig
	end
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	local launcher, claw = model:FindFirstChild("Launcher"), model:FindFirstChild("Claw")
	if not (hand and hand:IsA("BasePart") and launcher and launcher:IsA("BasePart") and claw and claw:IsA("BasePart")) then
		return nil
	end
	local fist = if hand.Name == "Right Arm" then CFrame.new(0, -hand.Size.Y * 0.36, 0) else CFrame.identity
	local size = launcher:GetAttribute("Scale")
	local scale = if type(size) == "number" then size else 1
	local mouth = CFrame.new(0, 0, -MUZZLE * scale)
	local inHand = fist * AXES * CFrame.new(0, GRIP.Y * scale, -GRIP.Z * scale)
	local muzzle = Instance.new("Attachment")
	muzzle.Name = "HookMuzzle"
	muzzle.CFrame = inHand * mouth
	muzzle.Parent = hand
	rigs[player] = {
		root = root, model = model, hand = hand, inHand = inHand, mouth = mouth, launcher = launcher, claw = claw, places = {}, state = "", since = 0,
		edge = Vector3.zero, from = Vector3.zero, reach = 0, bitten = false, muzzle = muzzle,
	}
	return rigs[player]
end

-- Hangs the drawn launcher on the hand or back on the thigh. The welds belong to this client (UptownArt.dress).
local function carry(rig: Rig, drawn: boolean)
	local settled = rig.drawn == drawn
	for _, origin in { rig.launcher, rig.claw } do
		local offset = if origin == rig.claw then rig.mouth else CFrame.identity
		for _, piece in UptownArt.partsOf(origin) do
			local weld = piece:FindFirstChild("ArtWeld")
			if weld and weld:IsA("Weld") and piece:IsA("BasePart") then
				local place = rig.places[piece]
				if place == nil then
					place = weld.C0
					rig.places[piece] = place
				elseif settled then
					continue
				end
				weld.Part0 = if drawn then rig.hand else origin
				weld.C0 = if drawn then rig.inHand * offset * place else place
			end
		end
	end
	rig.drawn = drawn
end

local function newLine(rig: Rig)
	local tip = Instance.new("Part")
	tip.Name = "HookTip"
	tip.Size = Vector3.one * 0.2
	tip.Transparency = 1
	tip.Anchored = true
	tip.CanCollide, tip.CanQuery, tip.CanTouch, tip.CastShadow = false, false, false, false
	local eye = Instance.new("Attachment")
	eye.Parent = tip
	local beam = Instance.new("Beam")
	beam.Name = "Rope"
	beam.Attachment0, beam.Attachment1 = rig.muzzle, eye
	beam.Width0, beam.Width1 = 0.13, 0.13
	beam.FaceCamera = true
	beam.Segments = 8
	beam.Color = ColorSequence.new(ROPE)
	beam.LightInfluence = 1
	beam.Enabled = false
	beam.Parent = tip
	local meshes: { BasePart } = {}
	for _, piece in UptownArt.partsOf(rig.claw) do
		if piece:IsA("BasePart") then
			local copy = piece:Clone()
			copy:ClearAllChildren()
			copy.Anchored = true
			copy.Transparency = 1
			copy.Parent = tip
			table.insert(meshes, copy)
		end
	end
	tip.Parent = rig.model
	rig.line = { beam = beam, tip = tip, eye = eye, meshes = meshes }
end

local function showClaw(rig: Rig, flying: boolean, at: CFrame)
	if rig.line == nil or (#rig.line.meshes == 0 and #UptownArt.partsOf(rig.claw) > 0) then
		if rig.line then
			rig.line.tip:Destroy()
		end
		newLine(rig)
	end
	local line = rig.line :: any
	line.beam.Enabled = flying
	line.tip.CFrame = at
	local pieces = UptownArt.partsOf(rig.claw)
	for index, mesh in line.meshes do
		mesh.Transparency = if flying then 0 else 1
		local place = if pieces[index] then rig.places[pieces[index] :: BasePart] else nil
		if flying and place then
			mesh.CFrame = at * place
		end
	end
	for _, piece in pieces do
		(piece :: BasePart).LocalTransparencyModifier = if flying then 1 else 0
	end
end

local function show(rig: Rig, isSelf: boolean, deltaTime: number)
	local root = rig.root
	local state = tostring(root:GetAttribute("GT_State"))
	local config = GravityConfig.Hook
	rig.since += deltaTime
	if state ~= rig.state then
		if state == "HOOKED" then
			local lip, inwards = root:GetAttribute("GT_HoldPoint"), root:GetAttribute("GT_AirVelocity")
			if typeof(lip) == "Vector3" and typeof(inwards) == "Vector3" then
				local onRing = root:GetAttribute("GT_AnchorId") ~= "" -- of a SkyLine (HookWorld)
				rig.edge = if onRing then lip + Vector3.new(0, GravityConfig.Line.Hang - GravityConfig.Line.RingDrop - 0.9, 0) else HookRules.edgeOf(lip, inwards, FEET, config)
			end
			rig.bitten = false
			if isSelf then
				Chimes.play("HOOK")
			end
		elseif state == "LEDGE" and isSelf then
			Chimes.play("OVER")
		elseif rig.state == "HOOKED" or rig.state == "LEDGE" then
			rig.from = rig.edge
		end
		rig.state, rig.since = state, 0
	end
	local held = state == "HOOKED" or state == "LEDGE"
	if held then
		rig.reach = math.min(1, rig.reach + deltaTime / config.CastSeconds)
		if rig.reach == 1 and not rig.bitten then
			rig.bitten = true
			spark(rig.edge)
			if isSelf then
				Chimes.play("BITE")
				Nudge.dip(0.3)
			end
		end
	else
		rig.reach = math.max(0, rig.reach - deltaTime / REEL_SECONDS)
	end
	if not held and rig.reach == 0 then
		if rig.line and rig.line.beam.Enabled then
			showClaw(rig, false, CFrame.new(rig.edge))
		end
		if rig.drawn and rig.since > AWAY_SECONDS or rig.drawn == nil then
			carry(rig, false)
		end
		return
	end
	carry(rig, true)
	local start = rig.muzzle.WorldPosition
	local way = rig.edge - start
	local tip = start + way * rig.reach
	local facing = if way.Magnitude > 0.5 then CFrame.lookAt(tip, tip + way, if math.abs(way.Unit.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis) else CFrame.new(tip)
	showClaw(rig, true, facing)
	local line = rig.line :: any -- the rope hangs through while it runs out and comes home, and is taut in between
	local slack = if held and rig.reach == 1 then 0 else way.Magnitude * 0.05
	line.beam.CurveSize0, line.beam.CurveSize1 = slack, -slack
end

-- Where the claw of this player sits while they hang on it, for the pose of the body (Stride).
function HookLook.edgeOf(player: Player): Vector3?
	local rig = rigs[player]
	return if rig and (rig.state == "HOOKED" or rig.state == "LEDGE") then rig.edge else nil
end

function HookLook.start()
	Players.PlayerRemoving:Connect(function(player)
		rigs[player] = nil
	end)
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		for _, player in Players:GetPlayers() do
			local rig = rigOf(player)
			if rig and (rig.root.Position - camera.CFrame.Position).Magnitude < SEEN_FROM then
				show(rig, player == Players.LocalPlayer, deltaTime)
			end
		end
	end)
end

return HookLook
