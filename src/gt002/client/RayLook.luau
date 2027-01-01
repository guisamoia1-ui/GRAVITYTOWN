--!strict
-- RayLook: how the Orbital Ray is seen and heard (RayRules, server/Adventure/OrbitalRay). The server keeps one invisible part with
-- its state, as for every creature; here it gets a body of pale skin, wings in two halves that beat one after the other, a tail
-- that swings behind, and six pieces of the ring that broke around it. The body says what comes without a colour: before it
-- shoots the wings rise and the pieces close to a hoop around the way it will take, and the lane is drawn on the ceiling
-- (FightMarks); after a miss it hangs with its wings down and the pieces far apart; when it is calm they lie around it as one
-- ring again. It is drawn from far away, because it is meant to be seen from the whole town. Nothing here decides a hit.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CreatureRules = require(GravityTown:WaitForChild("CreatureRules"))
local RayRules = require(GravityTown:WaitForChild("RayRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local ArtRig = require(script.Parent.ArtRig)
local Audio = require(script.Parent.Audio)
local CreatureLook = require(script.Parent.CreatureLook)
local FightMarks = require(script.Parent.FightMarks)

local CALM, AWAKE, ANGRY, OPEN = Color3.fromRGB(95, 230, 212), Color3.fromRGB(255, 226, 140), Color3.fromRGB(224, 104, 14), Color3.fromRGB(150, 255, 240)
local FLASH = Color3.fromRGB(255, 255, 255)
local SHOWN, CLOSE = 1500, 230 -- studs of the camera: it is drawn; it is heard, and has its marks and its bar
local FLASH_SECONDS = 0.14
local BACK = CFrame.Angles(0, math.pi, 0) -- the models look along their +Z
local ROOT, JOINT = 1.5, 3.4 -- studs: where a wing begins, and from there to its joint
local SEGMENTS, SHRINK, LONG = 7, 0.87, 1.65 -- the tail
local PLATES = 6

-- How it holds itself: beat (radians a second) and swing (degrees) of the wings, how high they stand, how far they lie back, how
-- the pieces of the ring stand (0 broken, 1 a hoop around its way, 2 one ring around it), how fast they turn and how far out.
type Hold = { beat: number, swing: number, raise: number, sweep: number, ring: number, turn: number, wide: number, color: Color3 }
local HOLDS: { [string]: Hold } = {
	CRUISE = { beat = 1.9, swing = 19, raise = 5, sweep = 0, ring = 0, turn = 0.35, wide = 1.28, color = CALM },
	DIVE = { beat = 1.2, swing = 6, raise = 9, sweep = 26, ring = 0, turn = 1.1, wide = 1.12, color = AWAKE },
	PATROL = { beat = 2.2, swing = 16, raise = 6, sweep = 0, ring = 0, turn = 0.5, wide = 1.22, color = CALM },
	NOTICE = { beat = 3, swing = 9, raise = 24, sweep = 0, ring = 0, turn = 1.5, wide = 1.32, color = AWAKE },
	CHASE = { beat = 4.4, swing = 20, raise = 4, sweep = 9, ring = 0, turn = 1.7, wide = 1.15, color = AWAKE },
	GATHER = { beat = 0, swing = 0, raise = 44, sweep = 20, ring = 1, turn = 4.6, wide = 1, color = ANGRY },
	LEAP = { beat = 0, swing = 0, raise = -5, sweep = 40, ring = 1, turn = 8, wide = 0.92, color = ANGRY },
	REST = { beat = 2.4, swing = 12, raise = 10, sweep = 0, ring = 0, turn = 0.9, wide = 1.2, color = AWAKE },
	OPEN = { beat = 1.1, swing = 5, raise = -30, sweep = 0, ring = 0, turn = 0.12, wide = 1.72, color = OPEN },
	FALLEN = { beat = 0.7, swing = 5, raise = -24, sweep = 8, ring = 2, turn = 0.25, wide = 1.34, color = CALM },
	PEACE = { beat = 1.3, swing = 17, raise = 7, sweep = 0, ring = 2, turn = 0.22, wide = 1.34, color = CALM },
}
local CUES: { [string]: string } = { NOTICE = "CREATURE_WAKES", GATHER = "CREATURE_GATHERS", LEAP = "CREATURE_LEAPS", OPEN = "CREATURE_OPEN", FALLEN = "CREATURE_FALLS", DIVE = "CREATURE_PULSE" }

type Look = {
	part: BasePart,
	folder: Folder,
	body: ArtRig.Rig,
	wings: { ArtRig.Rig }, -- P and N, each with its tip
	tail: { ArtRig.Rig },
	plates: { ArtRig.Rig },
	heart: Part,
	light: PointLight,
	sparks: ParticleEmitter,
	trails: { Trail },
	marks: FightMarks.Marks,
	bar: BillboardGui,
	fill: Frame,
	word: TextLabel,
	at: Vector3,
	turn: CFrame, -- how it lies in the air, without a place
	hold: Hold, -- of this moment, between two of them
	hoop: number, -- shares of the two ways in which the pieces stand together
	whole: number,
	beat: number,
	angle: number,
	color: Color3,
	state: string,
	since: number,
	hurtAt: number,
	hurtShown: number,
	waits: number,
}

local RayLook = {}

local looks: { [BasePart]: Look } = {}
local tagged: { [BasePart]: boolean } = {}
local shelf: Folder

local function number(part: Instance, name: string): number
	local value = part:GetAttribute(name)
	return if type(value) == "number" then value else 0
end

local function vector(part: BasePart, name: string): Vector3
	local value = part:GetAttribute(name)
	return if typeof(value) == "Vector3" then value else part.Position
end

-- Where its wings, its tail and the pieces of its ring are, for a body that lies like `frame` (the model looks along +Z). Pure.
function RayLook.pose(frame: CFrame, hold: Hold, beat: number, angle: number, hoop: number, whole: number, clock: number): ({ CFrame }, { CFrame }, { CFrame })
	local wings, tail, plates = {}, {}, {}
	for side = 1, -1, -2 do
		local lift = math.rad(hold.raise + hold.swing * math.sin(beat))
		local late = math.rad(hold.raise * 0.7 + hold.swing * 1.25 * math.sin(beat - 0.95)) -- the tip follows
		local sweep = math.rad(hold.sweep)
		local inner = frame * CFrame.new(side * ROOT, 0, 0) * CFrame.Angles(0, side * sweep * 0.55, side * lift)
		table.insert(wings, inner)
		table.insert(wings, inner * CFrame.new(side * JOINT, 0, 0) * CFrame.Angles(0, side * sweep * 0.75, side * late))
	end
	local at, size = frame * CFrame.new(0, 0.05, -4.1), 1
	for index = 1, SEGMENTS do
		local lag = clock * 1.7 - index * 0.62
		at *= CFrame.Angles(math.rad(3 + 5 * math.sin(lag)), math.rad(7 * math.sin(lag * 0.6)), 0)
		table.insert(tail, at)
		at *= CFrame.new(0, 0, -LONG * size)
		size *= SHRINK
	end
	local middle = frame * CFrame.new(0, 0.1, 0)
	for index = 1, PLATES do
		local even = (index - 1) * 2 * math.pi / PLATES
		local odd = index % 2 == 1
		-- broken: three and three of them on two rings that lean against each other, each at a pace of its own
		local broken = CFrame.Angles(if odd then math.rad(-31) else 0, 0, if odd then 0 else math.rad(25))
			* CFrame.Angles(0, even + 0.3 * math.sin(index * 2.4) + angle * (if odd then 1 else -0.72), 0)
			* CFrame.Angles(0, 0, 0.12 * math.sin(clock * 0.9 + index))
		local hoopAt = CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, even + angle, 0)
		local ringAt = CFrame.Angles(math.rad(9), 0, math.rad(-7)) * CFrame.Angles(0, even + angle, 0)
		table.insert(plates, middle * broken:Lerp(ringAt, whole):Lerp(hoopAt, hoop))
	end
	return wings, tail, plates
end

local function invisible(name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Transparency = 1
	part.Size = Vector3.one
	return part
end

local function newLook(part: BasePart): Look
	local folder = Instance.new("Folder")
	folder.Name = "OrbitalRay"
	folder.Parent = shelf
	local tail, plates = {}, {}
	for _ = 1, SEGMENTS do
		table.insert(tail, ArtRig.new("RayTail", folder))
	end
	for _ = 1, PLATES do
		table.insert(plates, ArtRig.new("RayPlate", folder))
	end
	local heart = invisible("Heart")
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Shadows = 20, 1.4, false
	light.Parent = heart
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	sparks.Lifetime = NumberRange.new(0.25, 0.7)
	sparks.Speed = NumberRange.new(10, 26)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag, sparks.LightEmission, sparks.Rate = 5, 1, 0
	sparks.Parent = heart
	local trails = {}
	for side = -1, 1, 2 do -- two thin lines that its wings leave in the air
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Name, b.Name = `A{side}`, `B{side}`
		a.Parent, b.Parent = heart, heart
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Lifetime, trail.LightEmission, trail.FaceCamera = 0.9, 0.3, true
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
		trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
		trail.Parent = heart
		table.insert(trails, trail)
	end
	heart.Parent = folder
	local bar, fill, word = CreatureLook.newBar(folder, heart, 150)
	bar.StudsOffsetWorldSpace = Vector3.new(0, -6.5, 0) -- over it, for whoever stands on the ceiling
	return {
		part = part, folder = folder, body = ArtRig.new("RayBody", folder),
		wings = { ArtRig.new("RayWingP", folder), ArtRig.new("RayTipP", folder), ArtRig.new("RayWingN", folder), ArtRig.new("RayTipN", folder) },
		tail = tail, plates = plates, heart = heart, light = light, sparks = sparks, trails = trails, marks = FightMarks.new(folder, false, true),
		bar = bar, fill = fill, word = word, at = part.Position, turn = CFrame.identity, hold = table.clone(HOLDS.CRUISE), hoop = 0, whole = 0, beat = 0, angle = 0,
		color = CALM, state = "", since = 0, hurtAt = number(part, "HurtAt"), hurtShown = -math.huge, waits = 0,
	}
end

local function dropLook(look: Look)
	FightMarks.drop(look.marks)
	for _, list in { { look.body }, look.wings, look.tail, look.plates } do
		for _, rig in list do
			ArtRig.drop(rig)
		end
	end
	look.folder:Destroy()
end

local function ease(from: number, to: number, share: number): number
	return from + (to - from) * share
end

local function drawMarks(look: Look, now: number)
	local part, kind = look.part, CreatureRules.Kinds.RAY
	local home = vector(part, "Home")
	local floor = home.Y + kind.hover
	if look.state ~= "GATHER" and look.state ~= "LEAP" then
		FightMarks.noLane(look.marks)
		return
	end
	local since, till = number(part, "Since"), number(part, "Till")
	local from, to, isSet = vector(part, "From"), vector(part, "To"), look.state == "LEAP" or part:GetAttribute("Locked") == true
	if not isSet then
		local target = Players:GetPlayerByUserId(number(part, "Target"))
		local root = if target and target.Character then target.Character:FindFirstChild("HumanoidRootPart") else nil
		to = CreatureRules.aim(kind, from, if root and root:IsA("BasePart") then root.Position else to, home)
	end
	local share = math.clamp((now - since) / math.max(till - since, 0.01), 0, 1)
	FightMarks.lane(look.marks, Vector3.new(from.X, floor, from.Z), Vector3.new(to.X, floor, to.Z), CreatureRules.lane(kind), share, isSet, if look.state == "LEAP" then 1 - share else math.min(share * 5, 1))
end

local function draw(look: Look, deltaTime: number, now: number, still: boolean, isClose: boolean)
	local part = look.part
	local state = tostring(part:GetAttribute("State"))
	local since, till = number(part, "Since"), number(part, "Till")
	local from, to = vector(part, "From"), vector(part, "To")
	if state ~= look.state or since ~= look.since then
		if state ~= look.state and look.state ~= "" and isClose and CUES[state] then
			Audio.at(CUES[state], look.at, false)
		end
		if state == "FALLEN" and look.state ~= "" then
			look.sparks:Emit(90)
		end
		look.state, look.since = state, since
	end
	local isCalm = part:GetAttribute("Calm") == true
	local hold = if isCalm and (state == "CRUISE" or state == "DIVE") then HOLDS.PEACE else HOLDS[state] or HOLDS.PATROL
	local quick = 1 - math.exp(-(if state == "LEAP" or state == "OPEN" then 13 elseif state == "GATHER" then 7 else 4) * deltaTime)
	local own = look.hold
	for _, name in { "beat", "swing", "raise", "sweep", "turn", "wide" } do
		(own :: any)[name] = ease((own :: any)[name], (hold :: any)[name], quick)
	end
	look.hoop = ease(look.hoop, if hold.ring == 1 then 1 else 0, quick)
	look.whole = ease(look.whole, if hold.ring == 2 then 1 else 0, 1 - math.exp(-1.6 * deltaTime))
	local speed = if still then 0.4 else 1
	look.beat += own.beat * speed * deltaTime
	look.angle += own.turn * speed * deltaTime

	local function placeAt(when: number): Vector3
		return CreatureRules.place(state :: any, from, to, since, till, when, true)
	end
	local wanted = placeAt(now)
	look.at = look.at:Lerp(wanted, 1 - math.exp(-(if state == "LEAP" then 60 elseif state == "CRUISE" or state == "DIVE" then 30 else 14) * deltaTime))
	if (look.at - wanted).Magnitude > 40 then
		look.at = wanted
	end

	-- How it lies: in the sky like a bird, leaning into its circle; under its ceiling turned over, like everybody there.
	local way = look.turn.LookVector
	local share = math.clamp((now - since) / math.max(till - since, 0.01), 0, 1)
	local isIn = state == "DIVE" and to.Y < from.Y
	local isOver = if state == "DIVE" then (isIn and share > 0.55) or (not isIn and share < 0.3) else state ~= "CRUISE"
	if state == "CRUISE" or state == "DIVE" then
		local ahead = placeAt(now + 0.1) - placeAt(now - 0.05)
		way = if ahead.Magnitude > 0.05 then ahead.Unit else way
	elseif state ~= "OPEN" and state ~= "FALLEN" then
		local target = Players:GetPlayerByUserId(number(part, "Target"))
		local root = if target and target.Character then target.Character:FindFirstChild("HumanoidRootPart") else nil
		local ahead = if state ~= "LEAP" and state ~= "PATROL" and root and root:IsA("BasePart") then root.Position - look.at else to - from
		ahead *= Vector3.new(1, 0, 1)
		way = if ahead.Magnitude > 0.5 then ahead.Unit else way * Vector3.new(1, 0, 1)
	else
		way *= Vector3.new(1, 0, 1)
	end
	if way.Magnitude < 0.05 then
		way = Vector3.zAxis
	end
	local lean = if state == "CRUISE" then CFrame.Angles(0, 0, math.rad(-15)) elseif state == "OPEN" then CFrame.Angles(math.rad(-20), 0, math.rad(8)) elseif state == "GATHER" then CFrame.Angles(math.rad(12), 0, 0) else CFrame.identity
	local lies = CFrame.lookAt(Vector3.zero, way, if isOver then -Vector3.yAxis else Vector3.yAxis) * lean
	look.turn = look.turn:Lerp(lies, 1 - math.exp(-(if state == "LEAP" then 16 elseif state == "DIVE" then 5 else 7) * deltaTime))

	local hurtAt = number(part, "HurtAt")
	if hurtAt ~= look.hurtAt then
		look.hurtAt, look.hurtShown = hurtAt, os.clock()
		look.sparks:Emit(16)
		Audio.at("CREATURE_HIT", look.at, false)
	end
	local flash = math.clamp(1 - (os.clock() - look.hurtShown) / FLASH_SECONDS, 0, 1)
	local throb = if state == "GATHER" and not still then 0.5 + 0.5 * math.sin(now * 14) else 0 -- under three times a second
	look.color = look.color:Lerp(hold.color, 1 - math.exp(-8 * deltaTime))
	local color = look.color:Lerp(FLASH, math.max(flash, throb * 0.3))
	local shake = if flash > 0 and not still then Vector3.new(math.sin(now * 90), math.cos(now * 77), math.sin(now * 61)) * 0.35 * flash else Vector3.zero
	local bob = if still or state == "LEAP" then 0 else math.sin(now * 1.8) * 0.3
	local frame = CFrame.new(look.at + Vector3.new(0, bob, 0) + shake) * look.turn
	local model = frame * BACK

	local wings, tail, plates = RayLook.pose(model, own, look.beat, look.angle, look.hoop, look.whole, now * speed)
	ArtRig.glow(look.body, color)
	ArtRig.place(look.body, model)
	for index, rig in look.wings do
		ArtRig.glow(rig, color)
		ArtRig.place(rig, wings[index])
	end
	local size = 1
	for index, rig in look.tail do
		ArtRig.glow(rig, color)
		ArtRig.place(rig, tail[index], size)
		size *= SHRINK
	end
	local wide = math.floor(own.wide * 50 + 0.5) / 50 -- a size of its own for every frame would cost more than it shows
	for index, rig in look.plates do
		ArtRig.glow(rig, color)
		ArtRig.place(rig, plates[index], wide)
	end
	look.heart.CFrame = frame
	for index, trail in look.trails do
		local side = if index == 1 then -1 else 1
		local tip = wings[if side > 0 then 2 else 4] * CFrame.new(side * 5, 0, 2);
		(trail.Attachment0 :: Attachment).WorldPosition = tip.Position;
		(trail.Attachment1 :: Attachment).WorldPosition = (tip * CFrame.new(0, 0, -0.7)).Position
		trail.Enabled = not still and (state == "CRUISE" or state == "DIVE" or state == "LEAP")
		trail.Color = ColorSequence.new(color)
	end
	look.light.Color, look.light.Enabled = color, isClose
	look.sparks.Color = ColorSequence.new(color)
	if isClose then
		drawMarks(look, now)
	else
		FightMarks.noLane(look.marks)
	end
	look.word.Text = if state == "GATHER" then "!" elseif state == "OPEN" then UptownStrings.get("fight.open") else ""
	look.word.TextColor3 = if state == "GATHER" then AWAKE else OPEN
	local health, most = number(part, "Health"), math.max(number(part, "MaxHealth"), 1)
	look.bar.Enabled = state ~= "FALLEN" and state ~= "CRUISE" and state ~= "DIVE" and (state ~= "PATROL" or health < most)
	look.fill.Size = UDim2.new(health / most, -4, 1, -4)
	look.fill.BackgroundColor3 = if state == "OPEN" then OPEN else CALM
end

-- Where it is and what it does, for the words on the screen: nil while there is none.
function RayLook.read(): (Vector3?, string, boolean)
	for part in tagged do
		return part.Position, tostring(part:GetAttribute("State")), part:GetAttribute("Calm") == true
	end
	return nil, "", false
end

function RayLook.start()
	shelf = Instance.new("Folder")
	shelf.Name = "RayLook"
	shelf.Parent = workspace
	local function add(part: Instance)
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) and part:GetAttribute("Kind") == "RAY" then
			tagged[part] = true
		end
	end
	for _, part in CollectionService:GetTagged(CreatureRules.TAG) do
		add(part)
	end
	CollectionService:GetInstanceAddedSignal(CreatureRules.TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(CreatureRules.TAG):Connect(function(part)
		tagged[part :: BasePart] = nil
		local look = looks[part :: BasePart]
		if look then
			looks[part :: BasePart] = nil
			dropLook(look)
		end
	end)
	table.insert(CreatureLook.also, function(position: Vector3): (Vector3?, number, string)
		for _, look in looks do
			if look.state ~= "FALLEN" and look.state ~= "CRUISE" and look.state ~= "DIVE" and RayRules.isInside(position) then
				return look.at, (look.at - position).Magnitude, look.state
			end
		end
		return nil, math.huge, ""
	end)
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		local now, still = DisplayClock.now(), GuiService.ReducedMotionEnabled
		for part in tagged do
			local look = looks[part]
			local away = (camera.CFrame.Position - (if look then look.at else part.Position)).Magnitude
			if away > SHOWN then
				if look then
					looks[part] = nil
					dropLook(look)
				end
				continue
			elseif look == nil then
				look = newLook(part)
				looks[part] = look
			end
			local own = look :: Look
			own.waits += deltaTime
			if away < 420 or own.waits >= 1 / 32 then -- from far every other picture is enough
				draw(own, own.waits, now, still, away < CLOSE)
				own.waits = 0
			end
		end
	end)
end

return RayLook
