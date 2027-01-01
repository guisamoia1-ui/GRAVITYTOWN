--!strict
-- TurnWave: what a turn of gravity looks like. One ring of light leaves the core above the valley and runs across the whole
-- town, the view takes a breath with it, and from then on fine dust drifts the way everything is pulled. The sound of the
-- same moment is a cue of SoundBook with the town bent around it (Audio.warp). Only a picture: when it turns, and which way,
-- is what the clock and the fields of the server say. Reduced motion, or the player's own switch, leaves the dust alone.

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local DisplayClock = require(lab:WaitForChild("DisplayClock"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local LocalField = require(GravityLab:WaitForChild("LocalField"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local Audio = require(script.Parent.Audio)
local Nudge = require(script.Parent.Nudge)
local Quality = require(script.Parent.Quality)

local CORE = Vector3.new(0, 288, -630) -- the Orbital Heart (art/districts/horizon.json)
local SPEED, REACH = 880, 1500 -- studs a second, studs
local FIRST = 60 -- studs: the ring is born around the core
local ARCS = 16
local WIDE = 13 -- studs from edge to edge of the band
local AMBER, TEAL = Color3.fromRGB(255, 190, 96), Color3.fromRGB(120, 240, 222)
local BREATH = 1.15 -- seconds
local DUST = { LOW = 0, BALANCED = 9, HIGH = 16 } :: { [string]: number }
local ROOM = Vector3.new(76, 34, 76) -- around the camera

local TurnWave = {}

local tint: ColorCorrectionEffect
local dust: ParticleEmitter
local streaks: ParticleEmitter
local cloud: Part
local ring: { { beam: Beam, from: Attachment, to: Attachment } } = {}
local ringFolder: Folder
local bornAt: number? = nil
local breathAt, breathUp, breathSize = -10, true, 1

local function calm(): boolean
	return GuiService.ReducedMotionEnabled or not Nudge.isEnabled()
end

-- Degrees that the view is wider (or narrower) at this moment of the breath. Pure.
function TurnWave.swellAt(elapsed: number, isUp: boolean): number
	if elapsed < 0 or elapsed > BREATH then
		return 0
	end
	local share = elapsed / BREATH
	local wave = math.sin(share * math.pi * 2) * (1 - share) ^ 1.4
	return wave * (if isUp then 8 else -6.5)
end

-- How far the ring has run, and how clear it still is. Pure.
function TurnWave.ringAt(elapsed: number): (number, number)
	local radius = FIRST + SPEED * elapsed
	return radius, math.clamp(1 - radius / REACH, 0, 1) ^ 0.6 * math.clamp(elapsed / 0.08, 0, 1)
end

function TurnWave.swell(): number
	return if calm() then 0 else TurnWave.swellAt(os.clock() - breathAt, breathUp) * breathSize
end

-- The ring alone: the town turned, also for somebody whom a training field still holds.
function TurnWave.send(isUp: boolean)
	if calm() then
		return
	end
	bornAt = os.clock()
	for _, arc in ring do
		arc.beam.Color = ColorSequence.new(if isUp then AMBER else TEAL)
	end
end

-- One turn that this player feels. `isTown`: the whole town turned and not only the field of a chamber.
function TurnWave.turn(isUp: boolean, isTown: boolean)
	local now = os.clock()
	Audio.warp(isUp, if isTown then 1 else 0.6)
	breathAt, breathUp, breathSize = now, isUp, if isTown then 1 else 0.55
	if calm() then
		return
	end
	Nudge.dip(if isTown then 0.7 else 0.35)
	if Quality.getLevel() ~= "LOW" then
		streaks.EmissionDirection = if isUp then Enum.NormalId.Top else Enum.NormalId.Bottom
		streaks.Color = ColorSequence.new(if isUp then AMBER else TEAL)
		streaks:Emit(if isTown then 46 else 22)
	end
end

local function newRing()
	ringFolder = Instance.new("Folder")
	ringFolder.Name = "TurnWave"
	local hub = Instance.new("Part")
	hub.Name = "Core"
	hub.Anchored, hub.Transparency, hub.Size, hub.Position = true, 1, Vector3.one, CORE
	hub.CanCollide, hub.CanQuery, hub.CanTouch, hub.CastShadow = false, false, false, false
	hub.Parent = ringFolder
	for index = 1, ARCS do
		local beam = Instance.new("Beam")
		local from, to = Instance.new("Attachment"), Instance.new("Attachment")
		from.Name, to.Name = index .. "a", index .. "b"
		from.Parent, to.Parent = hub, hub
		beam.Attachment0, beam.Attachment1 = from, to
		beam.FaceCamera = true
		beam.Segments = 20
		beam.LightEmission, beam.LightInfluence, beam.Brightness = 1, 0, 2.2
		beam.Enabled = false
		beam.Parent = hub
		table.insert(ring, { beam = beam, from = from, to = to })
	end
	ringFolder.Parent = workspace
end

local function drawRing(now: number)
	local since = if bornAt then now - bornAt else math.huge
	local radius, clear = TurnWave.ringAt(since)
	local shown = bornAt ~= nil and radius < REACH
	if not shown then
		if bornAt then
			bornAt = nil
			for _, arc in ring do
				arc.beam.Enabled = false
			end
		end
		return
	end
	local step = math.pi * 2 / ARCS
	local lap = step / 40 -- every arc runs a little over the next one: the band has no seam
	local bow = 4 / 3 * math.tan((step + lap * 2) / 4) * radius -- the handle of a curve that follows a circle
	local clearness = NumberSequence.new(1 - 0.85 * clear)
	for index, arc in ring do
		for point, angle in { [arc.from] = (index - 1) * step - lap, [arc.to] = index * step + lap } do
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
			point.CFrame = CFrame.fromMatrix(out * radius, Vector3.new(-math.sin(angle), 0, math.cos(angle)), Vector3.yAxis)
		end
		arc.beam.CurveSize0, arc.beam.CurveSize1 = bow, bow
		arc.beam.Width0, arc.beam.Width1 = WIDE, WIDE
		arc.beam.Transparency = clearness
		arc.beam.Enabled = true
	end
end

local function newDust()
	cloud = Instance.new("Part")
	cloud.Name = "Drift"
	cloud.Anchored, cloud.Transparency, cloud.Size = true, 1, ROOM
	cloud.CanCollide, cloud.CanQuery, cloud.CanTouch, cloud.CastShadow = false, false, false, false
	dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.17), NumberSequenceKeypoint.new(1, 0.05) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(0.8, 0.5), NumberSequenceKeypoint.new(1, 1) })
	dust.Color = ColorSequence.new(AMBER)
	dust.LightEmission, dust.LightInfluence = 0.7, 0.3
	dust.Lifetime, dust.Speed, dust.SpreadAngle = NumberRange.new(4, 7), NumberRange.new(2, 5), Vector2.new(14, 14)
	dust.EmissionDirection = Enum.NormalId.Top
	dust.Rate, dust.Enabled = 0, false
	dust.Parent = cloud
	streaks = dust:Clone()
	streaks.Texture = "rbxasset://textures/particles/smoke_main.dds"
	streaks.Orientation = Enum.ParticleOrientation.VelocityParallel
	streaks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.3, 0.28), NumberSequenceKeypoint.new(1, 0) })
	streaks.Squash = NumberSequence.new(2.6)
	streaks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.25), NumberSequenceKeypoint.new(1, 1) })
	streaks.Lifetime, streaks.Speed, streaks.SpreadAngle = NumberRange.new(0.6, 1.1), NumberRange.new(26, 44), Vector2.new(3, 3)
	streaks.Parent = cloud
	cloud.Parent = ringFolder
end

function TurnWave.start()
	newRing()
	newDust()
	tint = Instance.new("ColorCorrectionEffect")
	tint.Name = "TurnTint"
	tint.Enabled = false
	tint.Parent = Lighting
	local player = game:GetService("Players").LocalPlayer
	local lastPhase: number? = nil
	local lookedAt, sheltered = 0, false
	RunService.PreRender:Connect(function()
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		local now, time = os.clock(), DisplayClock.now()
		local clock, field = GravityState.resolve(time), LocalField.of(player, time)
		if clock then
			if lastPhase and clock.phaseId ~= lastPhase and clock.elapsed < 2 then
				TurnWave.send(clock.phase == "UP")
				-- Only whoever it really carries: where gravity never turns one sees the ring and feels nothing.
				local root = LocalAvatar.getRoot()
				if field == nil and not (root and WorldRegistry.isStable(root.Position)) then
					TurnWave.turn(clock.phase == "UP", true)
				end
			end
			lastPhase = clock.phaseId
		end
		drawRing(now)

		local since = now - breathAt
		local active = since < BREATH and not calm()
		if tint.Enabled ~= active then
			tint.Enabled = active
		end
		if active then
			local strength = math.sin(math.clamp(since / BREATH, 0, 1) * math.pi) * breathSize
			tint.TintColor = Color3.new(1, 1, 1):Lerp(if breathUp then AMBER else TEAL, 0.2 * strength)
			tint.Brightness, tint.Saturation = 0.05 * strength, 0.16 * strength
		end

		if now - lookedAt > 0.25 then
			lookedAt = now
			sheltered = WorldRegistry.isStable(camera.CFrame.Position)
			local isUp = if field then field.pull.Y > 0.5 else clock ~= nil and clock.phase == "UP"
			local rate = DUST[Quality.getLevel()] * (if sheltered and field == nil then 0 else 1) * (if calm() then 0.5 else 1)
			dust.Enabled = isUp and rate > 0
			dust.Rate = rate
		end
		cloud.CFrame = CFrame.new(camera.CFrame.Position + camera.CFrame.LookVector * Vector3.new(1, 0, 1) * 18)
	end)
end

return TurnWave
