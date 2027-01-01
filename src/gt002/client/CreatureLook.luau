--!strict
-- CreatureLook: how a creature is seen and heard (CreatureRules, server/Adventure/Creatures). The server keeps one invisible
-- part with its state; here it gets a body: a driftling is a heart with one eye and shards that turn around it, a guardian a
-- dark ball with one large eye in four shells of ivory. The body says before every blow what comes: the shards close in, the
-- shells shut to a ball, the eye goes from teal to amber, and a lane on the floor shows the leap (FightMarks). After a miss it
-- hangs open: the shells stand away from it in a cross. Nothing here decides a hit.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CreatureRules = require(GravityTown:WaitForChild("CreatureRules"))
local EncounterRules = require(GravityTown:WaitForChild("EncounterRules"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local ArtRig = require(script.Parent.ArtRig)
local Audio = require(script.Parent.Audio)
local FightMarks = require(script.Parent.FightMarks)

local CALM, AWAKE, ANGRY, OPEN = Color3.fromRGB(95, 230, 212), Color3.fromRGB(255, 226, 140), Color3.fromRGB(224, 104, 14), Color3.fromRGB(150, 255, 240)
local FLASH = Color3.fromRGB(255, 255, 255)
local SHOW_STUDS = 260
local FLASH_SECONDS = 0.14

-- How the body holds itself in a state: how far out its pieces are, how quickly they turn, how high they stand.
type Hold = { out: number, turn: number, lift: number, color: Color3 }
local HOLDS: { [string]: Hold } = {
	PATROL = { out = 1.0, turn = 0.8, lift = 0.25, color = CALM },
	NOTICE = { out = 1.45, turn = 2.4, lift = 0.7, color = AWAKE },
	CHASE = { out = 0.95, turn = 3.4, lift = 0.1, color = AWAKE },
	GATHER = { out = 0.62, turn = 11, lift = 0, color = ANGRY },
	LEAP = { out = 0.5, turn = 0, lift = 0, color = ANGRY },
	REST = { out = 1.1, turn = 1.6, lift = 0.2, color = AWAKE },
	OPEN = { out = 1.6, turn = 0.25, lift = -0.9, color = OPEN },
	PULSE = { out = 1.75, turn = 7, lift = 0.4, color = AWAKE },
	FALLEN = { out = 4.6, turn = 0.6, lift = -2.6, color = CALM },
}
-- The guardian: how far its shells stand away from it, how far they lean back (degrees), how quickly the whole turns around
-- the line it looks along, and the wheel behind the eye (radians a second).
type Guard = { out: number, lean: number, roll: number, wheel: number, lift: number, color: Color3 }
local GUARDS: { [string]: Guard } = {
	PATROL = { out = 0.28, lean = -5, roll = 0, wheel = 0.5, lift = 0.2, color = CALM },
	NOTICE = { out = 0.95, lean = -14, roll = 0, wheel = 2.2, lift = 0.4, color = AWAKE },
	CHASE = { out = 0.2, lean = -4, roll = 0, wheel = 2.6, lift = 0, color = AWAKE },
	GATHER = { out = 0, lean = 0, roll = 0, wheel = 9, lift = 0, color = ANGRY },
	LEAP = { out = 0, lean = 0, roll = 15, wheel = 12, lift = 0, color = ANGRY },
	REST = { out = 0.35, lean = -6, roll = 0, wheel = 1.4, lift = 0, color = AWAKE },
	OPEN = { out = 1.7, lean = -24, roll = 0, wheel = 0.3, lift = -0.3, color = OPEN },
	PULSE = { out = 1.1, lean = -32, roll = 0, wheel = 8, lift = 0.3, color = CALM },
	FALLEN = { out = 3.1, lean = -50, roll = 0, wheel = 0.2, lift = -2.6, color = CALM },
}
local BACK = CFrame.Angles(0, math.pi, 0) -- the models look along their +Z
local CUES: { [string]: string } = { NOTICE = "CREATURE_WAKES", GATHER = "CREATURE_GATHERS", LEAP = "CREATURE_LEAPS", OPEN = "CREATURE_OPEN", FALLEN = "CREATURE_FALLS", PULSE = "CREATURE_PULSE" }

type Look = {
	part: BasePart,
	name: string,
	folder: Folder?,
	core: ArtRig.Rig?,
	shards: { ArtRig.Rig },
	chips: { ArtRig.Rig },
	rings: { ArtRig.Rig },
	plates: { ArtRig.Rig },
	at: Vector3,
	facing: Vector3,
	out: number,
	turn: number,
	lift: number,
	spear: number,
	angle: number,
	color: Color3,
	state: string,
	since: number,
	lean: number,
	roll: number,
	marks: FightMarks.Marks?,
	trail: Trail?,
	word: TextLabel?,
	bar: BillboardGui?,
	fill: Frame?,
	sparks: ParticleEmitter?,
	hurtAt: number,
	hurtShown: number,
}

local CreatureLook = {}

-- What somebody else draws, and can be struck all the same (RayLook): each says where it is for whoever stands here.
CreatureLook.also = {} :: { (position: Vector3) -> (Vector3?, number, string) }

local looks: { [BasePart]: Look } = {}
local shelf: Folder

local function number(part: Instance, name: string): number
	local value = part:GetAttribute(name)
	return if type(value) == "number" then value else 0
end

local function vector(part: BasePart, name: string): Vector3
	local value = part:GetAttribute(name)
	return if typeof(value) == "Vector3" then value else part.Position
end

local function plain(name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	return part
end

-- The health, and over it one word at the moments that matter: it gathers itself, it hangs open.
local function newBar(parent: Instance, adornee: BasePart, wide: number): (BillboardGui, Frame, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Health"
	gui.Size = UDim2.fromOffset(wide, 34)
	gui.LightInfluence, gui.MaxDistance = 0, 90
	gui.Adornee = adornee
	gui.Enabled = false
	local word = Instance.new("TextLabel")
	word.Name = "Word"
	word.Size = UDim2.fromOffset(wide, 24)
	word.BackgroundTransparency = 1
	word.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
	word.TextSize, word.Text = 20, ""
	word.TextStrokeTransparency, word.TextStrokeColor3 = 0.25, Color3.fromRGB(16, 32, 34)
	word.Parent = gui
	local back = Instance.new("Frame")
	back.Position, back.Size = UDim2.new(0, 0, 1, -8), UDim2.new(1, 0, 0, 8)
	back.BackgroundColor3 = Color3.fromRGB(16, 32, 34)
	back.BorderSizePixel = 0
	back.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = back
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = Color3.fromRGB(222, 180, 92), 1.5
	edge.Parent = back
	local fill = Instance.new("Frame")
	fill.Position, fill.Size = UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -4)
	fill.BackgroundColor3 = CALM
	fill.BorderSizePixel = 0
	fill.Parent = back
	corner:Clone().Parent = fill
	gui.Parent = parent
	return gui, fill, word
end
CreatureLook.newBar = newBar

local function show(look: Look)
	local folder = Instance.new("Folder")
	folder.Name = look.name
	folder.Parent = shelf
	look.folder = folder
	look.at = look.part.Position
	if look.name == "GUARDIAN" then
		look.core = ArtRig.new("GuardianCore", folder)
		table.insert(look.rings, ArtRig.new("GuardianRing", folder))
		for _ = 1, 4 do
			table.insert(look.plates, ArtRig.new("GuardianPlate", folder))
		end
	else
		look.core = ArtRig.new("DriftlingCore", folder)
		for _ = 1, 5 do
			table.insert(look.shards, ArtRig.new("DriftlingShard", folder))
		end
		for _ = 1, 4 do
			table.insert(look.chips, ArtRig.new("DriftlingChip", folder))
		end
	end
	look.marks = FightMarks.new(folder, look.name ~= "GUARDIAN")
	local heart = plain("Heart")
	heart.Transparency = 1
	heart.Size = Vector3.one
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Shadows = 13, 1.6, false
	light.Parent = heart
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
	sparks.Lifetime = NumberRange.new(0.2, 0.55)
	sparks.Speed = NumberRange.new(9, 24)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag, sparks.LightEmission, sparks.Rate = 5, 1, 0
	sparks.Parent = heart
	-- what one sees of a leap besides the thing itself: a short band of light behind it
	local half = CreatureRules.Kinds[look.name].body * 0.8
	local top, low = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, low.Position = Vector3.new(0, half, 0), Vector3.new(0, -half, 0)
	top.Parent, low.Parent = heart, heart
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, low
	trail.Lifetime, trail.LightEmission, trail.FaceCamera = 0.28, 0.35, true
	trail.Color = ColorSequence.new(ANGRY)
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	trail.Enabled = false
	trail.Parent = heart
	look.trail = trail
	heart.Parent = folder
	look.sparks = sparks
	look.bar, look.fill, look.word = newBar(folder, heart, if look.name == "GUARDIAN" then 150 else 90);
	(look.bar :: BillboardGui).StudsOffsetWorldSpace = Vector3.new(0, if look.name == "GUARDIAN" then 6 else 3.8, 0)
end

local function hide(look: Look)
	if look.marks then
		FightMarks.drop(look.marks)
		look.marks = nil
	end
	if look.folder then
		look.folder:Destroy()
		look.folder = nil
	end
	for _, list in { look.shards, look.chips, look.rings, look.plates } do
		for _, rig in list do
			ArtRig.drop(rig)
		end
		table.clear(list)
	end
	if look.core then
		ArtRig.drop(look.core)
		look.core = nil
	end
	look.trail, look.word, look.bar, look.fill, look.sparks = nil, nil, nil, nil, nil
end

-- The floor in front of it while it gathers itself: where its leap will hit, as things stand now; from the moment the server
-- has locked it, exactly where it will. Then the circle of a field that is about to turn.
local function drawMarks(look: Look, now: number, still: boolean)
	local marks = look.marks
	if marks == nil then
		return
	end
	local part, kind = look.part, CreatureRules.Kinds[look.name]
	local home = vector(part, "Home")
	local floor = home.Y - kind.hover
	local since, till = number(part, "Since"), number(part, "Till")
	if look.state == "GATHER" or look.state == "LEAP" then
		local from, to, isSet = vector(part, "From"), vector(part, "To"), look.state == "LEAP" or part:GetAttribute("Locked") == true
		if not isSet then
			local target = Players:GetPlayerByUserId(number(part, "Target"))
			local root = if target and target.Character then target.Character:FindFirstChild("HumanoidRootPart") else nil
			to = CreatureRules.aim(kind, from, if root and root:IsA("BasePart") then root.Position else to, home)
		end
		local share = math.clamp((now - since) / math.max(till - since, 0.01), 0, 1)
		local see = if look.state == "LEAP" then 1 - share else math.min(share * 5, 1)
		FightMarks.lane(marks, Vector3.new(from.X, floor, from.Z), Vector3.new(to.X, floor, to.Z), CreatureRules.lane(kind), share, isSet, see)
	else
		FightMarks.noLane(marks)
	end
	if look.name == "GUARDIAN" and look.state == "PULSE" then
		local rules = EncounterRules.Fight
		FightMarks.field(marks, Vector3.new(home.X, floor, home.Z), now - since, rules.PulseWarn, rules.PulseWarn + rules.PulseUp, still)
	else
		FightMarks.field(marks, nil, 0, 0, 0, still)
	end
end

local function draw(look: Look, deltaTime: number, now: number, still: boolean)
	local part, name = look.part, look.name
	local kind = CreatureRules.Kinds[name]
	local state = tostring(part:GetAttribute("State"))
	local since, till = number(part, "Since"), number(part, "Till")
	local from, to = vector(part, "From"), vector(part, "To")
	if state ~= look.state or since ~= look.since then
		if state ~= look.state and look.state ~= "" and CUES[state] then
			Audio.at(CUES[state], look.at, false)
		end
		if state == "FALLEN" and look.sparks then
			look.sparks:Emit(60)
		end
		look.state, look.since = state, since
	end
	local wanted = CreatureRules.place(state :: any, from, to, since, till, now)
	local bob = if still or state == "LEAP" then 0 else math.sin(now * 2.1 + from.X) * 0.22
	local quick = if state == "LEAP" then 60 else 16
	look.at = look.at:Lerp(wanted, 1 - math.exp(-quick * deltaTime))
	if (look.at - wanted).Magnitude > 25 then
		look.at = wanted
	end
	local target = Players:GetPlayerByUserId(number(part, "Target"))
	local root = if target and target.Character then target.Character:FindFirstChild("HumanoidRootPart") else nil
	local ahead = if state ~= "LEAP" and state ~= "PATROL" and root and root:IsA("BasePart") then root.Position - look.at else to - from
	ahead *= Vector3.new(1, 0, 1)
	if ahead.Magnitude > 0.5 and state ~= "OPEN" and state ~= "FALLEN" then
		look.facing = look.facing:Lerp(ahead.Unit, 1 - math.exp(-9 * deltaTime))
	end
	if look.facing.Magnitude < 0.05 then
		look.facing = Vector3.new(0, 0, -1)
	end
	local guard = if name == "GUARDIAN" then GUARDS[state] or GUARDS.PATROL else nil
	local hold: { out: number, lift: number, color: Color3 } = guard or HOLDS[state] or HOLDS.PATROL
	local ease = 1 - math.exp(-(if state == "LEAP" or state == "FALLEN" or state == "OPEN" then 14 else 8) * deltaTime)
	look.out += (hold.out - look.out) * ease
	look.turn += ((if guard then guard.wheel else (HOLDS[state] or HOLDS.PATROL).turn) - look.turn) * ease
	if guard then
		look.lean += (guard.lean - look.lean) * ease
		-- it rolls while it leaps, and comes to stand on the nearest quarter afterwards: the shells are four alike
		look.roll = if guard.roll > 0 then look.roll + (if still then 0 else guard.roll) * deltaTime else look.roll + (math.round(look.roll / (math.pi / 2)) * math.pi / 2 - look.roll) * ease
	end
	look.lift += (hold.lift - look.lift) * ease
	look.spear += ((if state == "LEAP" then 1 else 0) - look.spear) * (1 - math.exp(-20 * deltaTime))
	look.angle += (if still then 0.35 else 1) * look.turn * deltaTime

	-- A hit: a flash and a jolt.
	local hurtAt = number(part, "HurtAt")
	if hurtAt ~= look.hurtAt then
		if look.hurtAt >= 0 then
			look.hurtShown = os.clock()
			if look.sparks then
				look.sparks:Emit(14)
			end
			Audio.at("CREATURE_HIT", look.at, false)
		end
		look.hurtAt = hurtAt
	end
	local flash = math.clamp(1 - (os.clock() - look.hurtShown) / FLASH_SECONDS, 0, 1)
	local throb = if state == "GATHER" and not still then 0.5 + 0.5 * math.sin(now * 14) else 0 -- under three times a second: no flicker
	look.color = look.color:Lerp(hold.color, 1 - math.exp(-10 * deltaTime))
	local color = look.color:Lerp(FLASH, math.max(flash, throb * 0.3))
	local shake = if flash > 0 and not still then Vector3.new(math.sin(now * 90), math.cos(now * 77), math.sin(now * 61)) * 0.3 * flash else Vector3.zero
	local at = look.at + Vector3.new(0, bob, 0) + shake
	local tip = if guard then (if state == "GATHER" then math.rad(-8) else 0) elseif state == "OPEN" then math.rad(28) elseif state == "GATHER" then math.rad(-12) else 0
	local frame = CFrame.lookAt(at, at + look.facing) * CFrame.Angles(tip, 0, 0)
	local gone = if state == "FALLEN" then math.clamp((now - since) / 0.9, 0, 1) else 0

	if look.core then
		ArtRig.glow(look.core, color)
		ArtRig.fade(look.core, gone)
		ArtRig.place(look.core, if guard then frame * CFrame.new(0, look.lift, 0) * BACK else frame, 1 - 0.5 * gone)
	end
	for index, rig in look.shards do
		local angle = look.angle + index * math.pi * 2 / 5
		local lift = math.sin(angle * 2 + index) * 0.45 + look.lift
		local orbit = frame * CFrame.Angles(0, angle, 0) * CFrame.new(0, lift, -2.15 * look.out) * CFrame.Angles(math.rad(-14 + 40 * math.max(-look.lift, 0)), 0, math.rad(8))
		local spear = frame * CFrame.new(math.sin(index * 2.5) * 0.6, math.cos(index * 2.5) * 0.6, -2.4 + index * 0.75) * CFrame.Angles(math.rad(-90), 0, 0)
		ArtRig.glow(rig, color)
		ArtRig.fade(rig, gone)
		ArtRig.place(rig, orbit:Lerp(spear, look.spear))
	end
	for index, rig in look.chips do
		local angle = -look.angle * 1.4 + index * math.pi / 2
		local orbit = frame * CFrame.Angles(math.rad(24), 0, math.rad(18)) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.6 + look.lift * 0.7, -2.9 * look.out) * CFrame.Angles(angle, 0, 0.6)
		local spear = frame * CFrame.new(math.sin(index * 1.6) * 1.1, math.cos(index * 1.6) * 1.1, 2.2 + index * 0.5) * CFrame.Angles(math.rad(-90), 0, 0)
		ArtRig.glow(rig, color)
		ArtRig.fade(rig, gone)
		ArtRig.place(rig, orbit:Lerp(spear, look.spear))
	end
	local body = frame * CFrame.new(0, if guard then look.lift else 0, 0) * BACK
	for _, rig in look.rings do
		ArtRig.glow(rig, color)
		ArtRig.fade(rig, gone)
		ArtRig.place(rig, body * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, 0, look.angle * 0.5))
	end
	for index, rig in look.plates do
		local turn = math.rad(45 + 90 * index) + look.roll
		ArtRig.glow(rig, color)
		ArtRig.fade(rig, gone)
		ArtRig.place(rig, body * CFrame.Angles(0, 0, turn) * CFrame.new(0, look.out, 0) * CFrame.Angles(math.rad(look.lean), 0, 0))
	end
	local heart = if look.sparks then look.sparks.Parent :: BasePart else nil
	if heart and look.sparks then
		heart.CFrame = frame
		look.sparks.Color = ColorSequence.new(color)
		local light = heart:FindFirstChildOfClass("PointLight")
		if light then
			light.Color, light.Brightness = color, 1.6 * (1 - gone)
		end
	end
	if look.trail then
		look.trail.Enabled = state == "LEAP" and not still
	end
	drawMarks(look, now, still)
	if look.bar and look.fill and look.word then
		look.word.Text = if state == "GATHER" then "!" elseif state == "OPEN" then UptownStrings.get("fight.open") else ""
		look.word.TextColor3 = if state == "GATHER" then AWAKE else OPEN
		local health, most = number(part, "Health"), math.max(number(part, "MaxHealth"), 1)
		look.bar.Enabled = state ~= "FALLEN" and (state ~= "PATROL" or health < most)
		look.fill.Size = UDim2.new(health / most, -4, 1, -4)
		look.fill.BackgroundColor3 = if state == "OPEN" then OPEN else CALM
	end
end

-- The nearest one that is awake or could be, for whoever wants to strike it: where it is, how far, and its state.
function CreatureLook.nearest(position: Vector3): (Vector3?, number, string)
	local best, far, state = nil :: Vector3?, math.huge, ""
	for _, look in looks do
		-- a guardian that hangs over its terrace fights nobody
		if look.folder and look.state ~= "FALLEN" and not (look.name == "GUARDIAN" and look.state == "PATROL") then
			local distance = (look.at - position).Magnitude
			if distance < far then
				best, far, state = look.at, distance, look.state
			end
		end
	end
	for _, ask in CreatureLook.also do
		local at, distance, its = ask(position)
		if at and distance < far then
			best, far, state = at, distance, its
		end
	end
	return best, far, state
end

local function add(part: Instance)
	if part:IsA("BasePart") and part:IsDescendantOf(workspace) and looks[part] == nil and part:GetAttribute("Kind") ~= "RAY" then
		looks[part] = {
			part = part, name = tostring(part:GetAttribute("Kind")), folder = nil, core = nil, shards = {}, chips = {}, rings = {}, plates = {},
			at = part.Position, facing = Vector3.new(0, 0, -1), out = 1, turn = 1, lift = 0, spear = 0, angle = 0, color = CALM, state = "", since = 0,
			lean = 0, roll = 0, marks = nil, trail = nil, word = nil, bar = nil, fill = nil, sparks = nil, hurtAt = -1, hurtShown = -math.huge,
		}
		looks[part].hurtAt = number(part, "HurtAt")
	end
end

function CreatureLook.start()
	shelf = Instance.new("Folder")
	shelf.Name = "CreatureLook"
	shelf.Parent = workspace
	for _, part in CollectionService:GetTagged(CreatureRules.TAG) do
		add(part)
	end
	CollectionService:GetInstanceAddedSignal(CreatureRules.TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(CreatureRules.TAG):Connect(function(part)
		local look = looks[part :: BasePart]
		if look then
			looks[part :: BasePart] = nil
			hide(look)
		end
	end)
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		local now, still = DisplayClock.now(), GuiService.ReducedMotionEnabled
		FightMarks.friends(EncounterRules.Fight.HelpStuds, now, still)
		for _, look in looks do
			local near = (camera.CFrame.Position - look.part.Position).Magnitude < SHOW_STUDS
			if near and look.folder == nil then
				show(look)
			elseif not near and look.folder then
				hide(look)
			end
			if look.folder then
				draw(look, deltaTime, now, still)
			end
		end
	end)
end

return CreatureLook
