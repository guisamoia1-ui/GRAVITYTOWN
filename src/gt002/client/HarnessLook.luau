--!strict
-- HarnessLook: the Gravity Lock Harness as everybody sees it. The hand takes the clip from the belt, the clip flies to the
-- ring and closes, the cable stands between them, and all of it comes back. HarnessRules says when; the server alone says
-- whether (Latch). Only a picture and a sound: the hold itself is in PlayerTraversal and does not know about this module.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local HarnessRules = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("HarnessRules"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local Audio = require(script.Parent.Audio)
local Quality = require(script.Parent.Quality)
local UptownArt = require(script.Parent.UptownArt)

type Rig = {
	model: Model,
	root: BasePart,
	belt: BasePart, -- the origin of the model, in the middle of the belt
	clip: BasePart, -- the origin of the clip where it hangs on the belt
	hand: BasePart?,
	fist: CFrame,
	oval: Vector2, -- half the belt, from side to side and from front to back
	harness: HarnessRules.Harness,
	ring: Vector3,
	from: Attachment,
	beam: Beam,
	tip: BasePart, -- the eye of the clip while it is not on the belt
	copies: { BasePart },
	places: { CFrame },
	away: boolean, -- the clip of the belt is hidden
	shiver: number, -- 1 right after the strap creaked
	refusedAt: number,
	pat: number, -- 1 while the hand feels for a ring that is not there
}
export type Hold = { ring: Vector3, reach: number, locked: number, pulled: boolean, pat: number }

local NAME = "GravityHarness"
local SEEN_FROM, SEEN_FROM_LOW = 170, 70 -- studs
local RING_RADIUS = 0.62 -- of the drawn ring, where the clip closes
local CLIP_REACH = 0.36 -- from its eye to the bar that sits on the ring
local PAT_SECONDS, PAT_PAUSE = 0.3, 0.9
local STRAP = Color3.fromRGB(128, 88, 52)
local DOWN = CFrame.Angles(0, 0, -math.pi / 2) -- the first axis of an attachment looks down: that way a cable sags

local HarnessLook = {}

local rigs: { [Player]: Rig } = {}
local bits: { part: BasePart, spark: ParticleEmitter, flash: ParticleEmitter }? = nil
local dice = Random.new()

local function newBits()
	local part = Instance.new("Part")
	part.Name = "HarnessBits"
	part.Size = Vector3.one * 0.2
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	local spark = Instance.new("ParticleEmitter")
	spark.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spark.Color = ColorSequence.new(Color3.fromRGB(255, 214, 138), Color3.fromRGB(226, 142, 60))
	spark.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0) })
	spark.Lifetime = NumberRange.new(0.14, 0.3)
	spark.Speed = NumberRange.new(3, 8)
	spark.SpreadAngle = Vector2.new(180, 180)
	spark.Acceleration = Vector3.new(0, -26, 0)
	spark.LightEmission = 0.6
	spark.Rate = 0
	spark.Parent = part
	local flash = Instance.new("ParticleEmitter") -- one soft glint on the brass
	flash.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	flash.Color = ColorSequence.new(Color3.fromRGB(255, 238, 196))
	flash.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.25, 1.1), NumberSequenceKeypoint.new(1, 0.2) })
	flash.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
	flash.Lifetime = NumberRange.new(0.2)
	flash.Speed = NumberRange.new(0)
	flash.LightEmission = 0.8
	flash.Rate = 0
	flash.Parent = part
	part.Parent = workspace
	return { part = part, spark = spark, flash = flash }
end

local function glint(at: Vector3, count: number, bright: boolean)
	local found = bits or newBits()
	bits = found
	found.part.Position = at
	found.spark:Emit(if Quality.getLook().extras then count else math.ceil(count / 2))
	if bright then
		found.flash:Emit(1)
	end
end

local function newRig(model: Model, character: Model, root: BasePart): Rig?
	local belt, clip = model.PrimaryPart, model:FindFirstChild("Clip")
	if not (belt and clip and clip:IsA("BasePart")) then
		return nil
	end
	local size = belt:GetAttribute("Fit")
	local fit = if typeof(size) == "Vector3" then size else Vector3.one
	local from = Instance.new("Attachment")
	from.Name = "CableFrom"
	from.CFrame = DOWN
	from.Parent = belt
	local tip = Instance.new("Part")
	tip.Name = "ClipTip"
	tip.Size = Vector3.one * 0.2
	tip.Transparency = 1
	tip.Anchored = true
	tip.CanCollide, tip.CanQuery, tip.CanTouch, tip.CastShadow = false, false, false, false
	local eye = Instance.new("Attachment")
	eye.Name = "CableTo"
	eye.Parent = tip
	local beam = Instance.new("Beam")
	beam.Name = "Cable"
	beam.Attachment0, beam.Attachment1 = from, eye
	beam.Width0, beam.Width1 = 0.12, 0.09
	beam.FaceCamera = true
	beam.Segments = 10
	beam.Color = ColorSequence.new(STRAP)
	beam.LightInfluence = 1
	beam.Transparency = NumberSequence.new(0)
	beam.Enabled = false
	beam.Parent = tip
	tip.Parent = model
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	local palm = if hand and hand:IsA("BasePart") then hand else nil
	return {
		model = model, root = root, belt = belt, clip = clip, hand = palm,
		fist = if palm and palm.Name == "Right Arm" then CFrame.new(0, -palm.Size.Y * 0.42, 0) else CFrame.new(0, -0.12, 0),
		oval = Vector2.new(1.1 * fit.X, 0.62 * fit.Z), harness = HarnessRules.new(), ring = Vector3.zero,
		from = from, beam = beam, tip = tip, copies = {}, places = {}, away = false, shiver = 0, refusedAt = 0, pat = 0,
	}
end

local function rigOf(player: Player): Rig?
	local character = player.Character
	local model = character and character:FindFirstChild(NAME)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (character and model and model:IsA("Model") and root and root:IsA("BasePart")) then
		rigs[player] = nil
		return nil
	end
	local rig = rigs[player]
	if rig == nil or rig.model ~= model or rig.root ~= root or rig.clip.Parent == nil or (rig.hand == nil and character:FindFirstChild("RightHand")) then
		if rig and rig.tip.Parent then
			rig.tip:Destroy()
		end
		rig = newRig(model, character, root) :: any
		rigs[player] = rig
	end
	return rig
end

-- The clip is on the belt, or its double is under way. The pieces of the belt come with the art, sometimes later.
local function setAway(rig: Rig, away: boolean)
	local pieces = UptownArt.partsOf(rig.clip)
	if away and #rig.copies == 0 and #pieces > 0 then
		for _, piece in pieces do
			local weld = piece:FindFirstChild("ArtWeld")
			if piece:IsA("BasePart") and weld and weld:IsA("Weld") then
				local copy = piece:Clone()
				copy:ClearAllChildren()
				copy.Anchored = true
				copy.LocalTransparencyModifier = 0
				copy.Transparency = 1
				copy.Parent = rig.tip
				table.insert(rig.copies, copy)
				table.insert(rig.places, weld.C0)
			end
		end
	end
	if away == rig.away and not away then
		return
	end
	rig.away = away
	for _, piece in pieces do
		(piece :: BasePart).LocalTransparencyModifier = if away then 1 else 0
	end
	for _, copy in rig.copies do
		copy.Transparency = if away then 0 else 1
	end
end

-- The nearest point of the ring to its courier; the ring hangs upright.
local function rimOf(ring: Vector3, from: Vector3): Vector3
	local way = from - ring
	return if way.Magnitude < 0.05 then ring - Vector3.new(0, RING_RADIUS, 0) else ring + way.Unit * RING_RADIUS
end

local function show(rig: Rig, player: Player, isSelf: boolean, pulled: boolean, deltaTime: number)
	local root, still = rig.root, GuiService.ReducedMotionEnabled
	local wanted, latched = root:GetAttribute("GT_AnchorId"), player:GetAttribute("LatchedTo")
	local confirmed = if type(latched) == "string" then latched else nil
	local asked = if root:GetAttribute("GT_State") == "ANCHORED" and type(wanted) == "string" then wanted else nil
	if not isSelf then
		asked = confirmed -- for the others there is no guess to show
	end
	local anchor = if asked then WorldRegistry.getAnchor(asked) else nil
	if anchor and (rig.harness.throw == 0 or rig.harness.ring == asked) then
		rig.ring = anchor.part.Position
	elseif anchor == nil then
		asked = nil -- the ring is not on this screen: nothing to hang a picture on
	end
	local harness = rig.harness
	local moments = HarnessRules.step(harness, asked, confirmed, pulled, dice:NextNumber(), if still then deltaTime * 4 else deltaTime)

	local start = rig.belt.CFrame
	local rim = rimOf(rig.ring, start.Position)
	for _, moment in moments do
		if moment == "LOCK" then
			glint(rim, 7, true)
			Audio.at("GLH_LOCK", rim, isSelf)
		elseif moment == "RELEASE" then
			glint(rim, 3, false)
			Audio.at("GLH_RELEASE", start.Position, isSelf)
		elseif moment == "CREAK" then
			rig.shiver = if still then 0 else 1
			Audio.at("GLH_TENSION", start.Position, isSelf)
		end
	end
	rig.shiver = math.max(0, rig.shiver - deltaTime * 2.2)

	-- A press that found no ring: the hand feels for the clip, and that is all.
	if isSelf then
		local refusedAt, reason = root:GetAttribute("GT_RejectAt"), root:GetAttribute("GT_RejectReason")
		if type(refusedAt) == "number" and refusedAt ~= rig.refusedAt then
			local first = rig.refusedAt == 0 and refusedAt == 0
			if not first and (reason == "NO_TARGET" or reason == "BLOCKED") and refusedAt - rig.refusedAt > PAT_PAUSE then
				rig.pat = 1
				Audio.play("GLH_DENY")
			end
			rig.refusedAt = refusedAt
		end
		rig.pat = math.max(0, rig.pat - deltaTime / PAT_SECONDS)
	end

	if harness.reach == 0 then
		if rig.away then
			setAway(rig, false)
			rig.beam.Enabled = false
		end
		return
	end
	setAway(rig, true)
	local hip = rig.clip.CFrame
	local palm = if rig.hand and not still then rig.hand.CFrame * rig.fist else hip
	local held = hip:Lerp(palm, harness.reach)
	local toBelt = start.Position - rim
	local along = if toBelt.Magnitude > 0.05 then toBelt.Unit else Vector3.yAxis
	local side = if math.abs(along.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis:Cross(along).Unit
	local closed = CFrame.fromMatrix(rim + along * CLIP_REACH, side, along)
	local eased = 1 - (1 - harness.throw) ^ 2
	local at = held:Lerp(closed, eased)
	rig.tip.CFrame = at
	for index, copy in rig.copies do
		copy.CFrame = at * rig.places[index]
	end
	rig.from.CFrame = CFrame.new(HarnessRules.leaves(start:PointToObjectSpace(at.Position), rig.oval)) * DOWN
	local length = (at.Position - rig.from.WorldPosition).Magnitude
	local slack = HarnessRules.slack(length, harness.throw, pulled) + rig.shiver * 0.07 * math.sin(os.clock() * 70)
	local eye = rig.beam.Attachment1 :: Attachment
	eye.WorldCFrame = CFrame.new(at.Position) * DOWN
	rig.beam.CurveSize0, rig.beam.CurveSize1 = slack, -slack
	rig.beam.Enabled = harness.throw > 0
end

-- What the body has to know about it (Stride): where the hand goes and how much of that is seen.
function HarnessLook.holdOf(player: Player): Hold?
	local rig = rigs[player]
	if rig == nil or (rig.harness.reach == 0 and rig.pat == 0) then
		return nil
	end
	return { ring = rig.ring, reach = rig.harness.reach, locked = if rig.harness.locked then rig.harness.held else 0, pulled = rig.harness.locked, pat = rig.pat }
end

-- For the tests: the clip and the cable as this client shows them now.
function HarnessLook.stateOf(player: Player): { reach: number, throw: number, locked: boolean, cable: boolean, away: boolean }?
	local rig = rigs[player]
	return if rig then { reach = rig.harness.reach, throw = rig.harness.throw, locked = rig.harness.locked, cable = rig.beam.Enabled, away = rig.away } else nil
end

function HarnessLook.start()
	Players.PlayerRemoving:Connect(function(player)
		rigs[player] = nil
	end)
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		local clock = GravityState.resolve(DisplayClock.now())
		local pulled = clock ~= nil and clock.phase == "UP"
		local far = if Quality.getLevel() == "LOW" then SEEN_FROM_LOW else SEEN_FROM
		for _, player in Players:GetPlayers() do
			local rig = rigOf(player)
			local isSelf = player == Players.LocalPlayer
			if rig and (isSelf or rig.harness.reach > 0 or (rig.root.Position - camera.CFrame.Position).Magnitude < far) then
				show(rig, player, isSelf, pulled, deltaTime)
			end
		end
	end)
end

return HarnessLook
