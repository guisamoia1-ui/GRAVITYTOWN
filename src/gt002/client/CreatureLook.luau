--!strict
-- CreatureLook: how a creature is seen and heard (CreatureRules, server/Adventure/Creatures). The server keeps one invisible
-- part with its state; here it gets a body: a driftling is a heart with one eye and shards that turn around it, a guardian a
-- sphere in a white shell with brass orbits. The body says before every blow what comes: the shards close in, the eye goes
-- from teal to red, and a line on the floor shows the leap. After a miss it hangs open. Nothing here decides a hit.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CreatureRules = require(GravityTown:WaitForChild("CreatureRules"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local ArtRig = require(script.Parent.ArtRig)
local Audio = require(script.Parent.Audio)

local CALM, AWAKE, ANGRY, OPEN = Color3.fromRGB(95, 230, 212), Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 62, 38), Color3.fromRGB(196, 226, 255)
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
	line: Part?,
	bar: BillboardGui?,
	fill: Frame?,
	sparks: ParticleEmitter?,
	hurtAt: number,
	hurtShown: number,
}

local CreatureLook = {}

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

local function newBar(parent: Instance, adornee: BasePart, wide: number): (BillboardGui, Frame)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Health"
	gui.Size = UDim2.fromOffset(wide, 8)
	gui.LightInfluence, gui.MaxDistance = 0, 90
	gui.Adornee = adornee
	gui.Enabled = false
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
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
	return gui, fill
end

local function show(look: Look)
	local folder = Instance.new("Folder")
	folder.Name = look.name
	folder.Parent = shelf
	look.folder = folder
	look.at = look.part.Position
	if look.name == "GUARDIAN" then
		look.core = ArtRig.new("GuardianCore", folder)
		for _ = 1, 3 do
			table.insert(look.rings, ArtRig.new("GuardianRing", folder))
		end
		for _ = 1, 6 do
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
	local line = plain("Way")
	line.Material = Enum.Material.Neon
	line.Color = ANGRY
	line.Transparency = 1
	line.Parent = folder
	look.line = line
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
	heart.Parent = folder
	look.sparks = sparks
	look.bar, look.fill = newBar(folder, heart, if look.name == "GUARDIAN" then 150 else 74);
	(look.bar :: BillboardGui).StudsOffsetWorldSpace = Vector3.new(0, if look.name == "GUARDIAN" then 5.4 else 3.6, 0)
end

local function hide(look: Look)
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
	look.line, look.bar, look.fill, look.sparks = nil, nil, nil, nil
end

-- The floor in front of it while it gathers itself: from its middle to where the leap ends, as things stand now.
local function drawLine(look: Look, now: number)
	local line = look.line :: Part
	if look.state ~= "GATHER" then
		line.Transparency = 1
		return
	end
	local kind = CreatureRules.Kinds[look.name]
	local target = Players:GetPlayerByUserId(number(look.part, "Target"))
	local root = if target and target.Character then target.Character:FindFirstChild("HumanoidRootPart") else nil
	local from = vector(look.part, "From")
	local to = CreatureRules.aim(kind, from, if root and root:IsA("BasePart") then root.Position else vector(look.part, "To"), vector(look.part, "Home"))
	local since, till = number(look.part, "Since"), number(look.part, "Till")
	local share = math.clamp((now - since) / math.max(till - since, 0.01), 0, 1)
	local floor = Vector3.new(0, 0.12 - kind.hover, 0)
	local way = (to - from) * share
	if way.Magnitude < 0.2 then
		line.Transparency = 1
		return
	end
	line.Size = Vector3.new(kind.reach * 1.1, 0.08, way.Magnitude)
	line.CFrame = CFrame.lookAt(from + way / 2 + floor, to + floor)
	line.Transparency = 0.78 - 0.4 * share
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
	local hold = HOLDS[state] or HOLDS.PATROL
	local ease = 1 - math.exp(-(if state == "LEAP" or state == "FALLEN" then 14 else 8) * deltaTime)
	look.out += (hold.out - look.out) * ease
	look.turn += (hold.turn - look.turn) * ease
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
	local throb = if state == "GATHER" and not still then 0.5 + 0.5 * math.sin(now * 30) else 0
	look.color = look.color:Lerp(hold.color, 1 - math.exp(-10 * deltaTime))
	local color = look.color:Lerp(FLASH, math.max(flash, throb * 0.45))
	local shake = if flash > 0 and not still then Vector3.new(math.sin(now * 90), math.cos(now * 77), math.sin(now * 61)) * 0.3 * flash else Vector3.zero
	local at = look.at + Vector3.new(0, bob, 0) + shake
	local tip = if state == "OPEN" then math.rad(28) elseif state == "GATHER" then math.rad(-12) else 0
	local frame = CFrame.lookAt(at, at + look.facing) * CFrame.Angles(tip, 0, 0)
	local gone = if state == "FALLEN" then math.clamp((now - since) / 0.9, 0, 1) else 0

	if look.core then
		ArtRig.glow(look.core, color)
		ArtRig.fade(look.core, gone)
		ArtRig.place(look.core, frame, 1 - 0.5 * gone)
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
	for index, rig in look.rings do
		local tilt = CFrame.Angles(math.rad(({ 12, 74, -58 })[index]) + look.angle * 0.2 * index, look.angle * (if index == 2 then -0.7 else 0.9), math.rad(({ 8, 30, -24 })[index]))
		ArtRig.glow(rig, color)
		ArtRig.fade(rig, gone)
		ArtRig.place(rig, frame * tilt, ({ 1, 1.14, 0.9 })[index] * (0.86 + 0.14 * look.out))
	end
	for index, rig in look.plates do
		local away = 2.45 + math.max(0, look.out - 0.62) * 0.95
		local turn = if index <= 4 then CFrame.Angles(0, math.rad(({ 72, 144, 216, 288 })[index]), 0) else CFrame.Angles(math.rad(if index == 5 then 90 else -90), 0, 0)
		ArtRig.glow(rig, color)
		ArtRig.fade(rig, gone)
		ArtRig.place(rig, frame * CFrame.Angles(0, 0, look.angle * 0.12) * turn * CFrame.new(0, 0, -away) * CFrame.Angles(math.rad(24) * math.max(-look.lift, 0), 0, 0))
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
	drawLine(look, now)
	if look.bar and look.fill then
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
	return best, far, state
end

local function add(part: Instance)
	if part:IsA("BasePart") and part:IsDescendantOf(workspace) and looks[part] == nil then
		looks[part] = {
			part = part, name = tostring(part:GetAttribute("Kind")), folder = nil, core = nil, shards = {}, chips = {}, rings = {}, plates = {},
			at = part.Position, facing = Vector3.new(0, 0, -1), out = 1, turn = 1, lift = 0, spear = 0, angle = 0, color = CALM, state = "", since = 0,
			line = nil, bar = nil, fill = nil, sparks = nil, hurtAt = -1, hurtShown = -math.huge,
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
