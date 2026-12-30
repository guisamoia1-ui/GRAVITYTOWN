--!strict
-- Citizens: the people who live in the city (D-ART-04). They stroll along the ways of WalkNet, carry boxes, stop and look
-- around. When gravity is about to turn they look up, hurry to the nearest roof or take hold of a brass ring; while it
-- pulls UP those under cover walk on and those outside hang from their rings, feet to the sky; afterwards they let go and
-- take up their walk again. Everything follows the replicated clock and is drawn on this client alone: nothing collides,
-- nothing can be asked by a ray, no cargo, pay or physics knows of them. Who has something to say to a courier is one of
-- the residents who stand under cover (Townsfolk).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState"))
local CityMap = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("CityMap"))
local WalkNet = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("WalkNet"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local DisplayClock = require(lab:WaitForChild("DisplayClock"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local Quality = require(script.Parent.Quality)
local UptownArt = require(script.Parent.UptownArt)

local COUNT = { LOW = 8, BALANCED = 16, HIGH = 24 } :: { [string]: number }
local NEAR, FAR, GONE = 26, 130, 175 -- studs from the eye: they appear between the first two and leave at the last
local TALL = 60 -- and no farther than this above or below
local WALK, HURRY, HURRY_MOST = 6.6, 12.5, 18 -- studs a second
local ALARM_SECONDS = 10
local REACH = 95 -- nobody strolls farther than this from cover
local RING_SHARE = 0.5 -- of those outside, so many hold a ring although a roof would be in reach
local OUTSIDE_SHARE = 0.65 -- while gravity points down, so many of those who appear are out under the sky if there is room
local RING_STUDS = 34
local CLEAR, SOLID = 4.5, 7.5 -- studs from the eye: closer than the first nobody is drawn, beyond the second in full
local ARM, SHOULDER = 1.86, 3.8
local SWING_SECONDS = 1.3
local KINDS = 8 -- roles; every role has two sets of colours

-- Who walks where, by role: 0 porter, 1 lady, 2 gentleman, 3 grocer, 4 messenger, 5 docker, 6 clerk, 7 gardener.
local CROWDS = {
	OLD_UPTOWN = { 0, 1, 2, 3, 4, 0, 1, 2 },
	UPPER_DISTRICT = { 1, 2, 3, 4, 0, 1, 2, 7 },
	HANGING_GARDENS = { 7, 1, 7, 2, 3, 1, 7, 4 },
	CLOUD_HARBOR = { 5, 0, 5, 4, 5, 3, 1, 0 },
	SKY_CAPITAL = { 6, 2, 1, 6, 4, 6, 1, 2 },
	THE_DIVIDE = { 4, 0, 3, 5, 2, 1, 4, 5 },
} :: { [string]: { number } }

type Figure = { kind: number, limbs: { [string]: BasePart }, rests: { [string]: CFrame }, pivots: { [string]: CFrame }, load: BasePart?, loadKind: string? }
type Mode = "WALK" | "PAUSE" | "ALARM" | "HURRY" | "GRIP" | "HOLD"
type Citizen = {
	figure: Figure?,
	mode: Mode,
	at: number, -- the point last reached
	way: { number },
	position: Vector3,
	facing: number,
	speed: number,
	pace: number, -- of this person: 0.88 to 1.14
	side: number, -- studs to the right of the middle of the way
	size: number,
	step: number, -- of the walk, in radians
	until_: number,
	ring: Vector3?,
	swing: number, -- 0 standing at a ring, 1 hanging from it upside down
	turnedAt: number,
	look: number,
	waved: number,
	floor: number?,
	loads: boolean,
	building: boolean,
	veil: number, -- 0 drawn in full, 1 not at all
}

local Citizens = {}

local net = WalkNet.new()
local people: { Citizen } = {}
local spare: { [number]: { Figure } } = {}
local taken: { [Vector3]: Citizen } = {} -- the rings that somebody holds
local folder: Folder
local random = Random.new()
local warned = false
local rayParams = RaycastParams.new()

local function dice(): number
	return random:NextNumber()
end

-- 0 standing, 1 upside down, with a little too much way at the end, like somebody who hangs from their hands. Pure.
function Citizens.swing(seconds: number): number
	local t = math.clamp(seconds / SWING_SECONDS, 0, 1)
	local way = t * t * (3 - 2 * t)
	return way + math.sin(math.clamp(seconds - SWING_SECONDS * 0.7, 0, 3) * 4.2) * 0.05 * math.exp(-math.max(0, seconds - SWING_SECONDS * 0.7) * 1.4)
end

-- Where the feet of somebody are who holds a ring, and how far the arms are raised. Pure.
function Citizens.holding(ring: Vector3, facing: number, swing: number, size: number): (CFrame, number)
	local raised = math.rad(108) + (math.rad(178) - math.rad(108)) * math.clamp(swing, 0, 1)
	local high = (SHOULDER - ARM * math.cos(raised)) * size
	local ahead = ARM * math.sin(raised) * size
	return CFrame.new(ring) * CFrame.Angles(0, facing, 0) * CFrame.Angles(-math.pi * swing, 0, 0) * CFrame.new(0, -high, ahead), raised
end

local function figureOf(kind: number): Figure?
	local free = spare[kind]
	if free and #free > 0 then
		return table.remove(free)
	end
	local ok, meshes = pcall(UptownArt.getMeshes, `Citizen{kind}`)
	if not ok then
		if not warned then
			warned = true
			warn("[Citizens] " .. tostring(meshes))
		end
		return nil
	end
	local figure: Figure = { kind = kind, limbs = {}, rests = {}, pivots = {} }
	for _, mesh in meshes do
		local part = mesh:Clone()
		part.CastShadow = true
		figure.limbs[part.Name] = part
		figure.rests[part.Name] = mesh.CFrame
		figure.pivots[part.Name] = mesh.CFrame * mesh.PivotOffset
		part.Parent = folder
	end
	return figure
end

local function loadOf(figure: Figure, kind: string)
	if figure.loadKind == kind then
		return
	end
	if figure.load then
		figure.load:Destroy()
		figure.load = nil
	end
	figure.loadKind = kind
	local ok, meshes = pcall(UptownArt.getMeshes, "CitizenLoad")
	for _, mesh in if ok then meshes else {} do
		if mesh.Name == kind then
			local part = mesh:Clone()
			part.Parent = folder
			figure.load = part
		end
	end
end

-- How much of somebody standing at `feet` to leave out, so that nobody fills the picture by stopping in front of the camera.
function Citizens.veiled(eye: Vector3, feet: Vector3, tall: number): number
	local nearest = Vector3.new(feet.X, math.clamp(eye.Y, feet.Y, feet.Y + tall), feet.Z)
	return 1 - math.clamp(((eye - nearest).Magnitude - CLEAR) / (SOLID - CLEAR), 0, 1)
end

local function draw(person: Citizen, veil: number)
	local figure = person.figure
	if figure == nil or math.abs(veil - person.veil) < 0.02 and not (veil == 0 and person.veil > 0) then
		return
	end
	person.veil = veil
	for _, part in figure.limbs do
		part.LocalTransparencyModifier = veil
	end
	if figure.load then
		figure.load.LocalTransparencyModifier = veil
	end
end

local AWAY = CFrame.new(0, -1500, 0)
local function putAway(person: Citizen)
	draw(person, 0)
	local figure = person.figure
	person.figure = nil
	if person.ring then
		taken[person.ring] = nil
		person.ring = nil
	end
	if figure then
		for _, part in figure.limbs do
			part.CFrame = AWAY
		end
		if figure.load then
			figure.load.CFrame = AWAY
		end
		spare[figure.kind] = spare[figure.kind] or {}
		table.insert(spare[figure.kind], figure)
	end
end

local function nextStroll(person: Citizen, dry: boolean)
	person.way = WalkNet.stroll(net, person.at, 55 + dice() * 90, dry, REACH, dice) or {}
	person.mode = if #person.way > 0 then "WALK" else "PAUSE"
	person.until_ = os.clock() + 3 + dice() * 5
	person.ring = nil
end

-- A free ring near a person, with its height above the floor they stand on.
local function ringNear(person: Citizen): Vector3?
	local found: Vector3?, best = nil, RING_STUDS
	for _, anchor in CollectionService:GetTagged("GravityAnchor") do
		if anchor:IsA("BasePart") then
			local offset = anchor.Position - person.position
			local flat = math.sqrt(offset.X * offset.X + offset.Z * offset.Z)
			if flat < best and offset.Y > 3.4 and offset.Y < 5.6 and taken[anchor.Position] == nil then
				found, best = anchor.Position, flat
			end
		end
	end
	return found
end

-- Straight to a ring only where nothing stands in between.
local function clearTo(from: Vector3, to: Vector3): boolean
	local eye = from + Vector3.new(0, 2.4, 0)
	local way = Vector3.new(to.X, eye.Y, to.Z) - eye
	if way.Magnitude < 3 then
		return true
	end
	return workspace:Raycast(eye, way.Unit * (way.Magnitude - 2.4), rayParams) == nil
end

local function alarm(person: Citizen, remaining: number, now: number)
	if net.covered[person.at] and (#person.way == 0 or net.covered[person.way[1]]) then
		-- under a roof already: a look at the sky, then on, but not out
		person.look = now
		for _, index in person.way do
			if not net.covered[index] then
				nextStroll(person, true)
				break
			end
		end
		return
	end
	local ring = if not person.loads and dice() < RING_SHARE or net.shelterStuds[person.at] > remaining * HURRY then ringNear(person) else nil
	if ring and clearTo(person.position, ring) then
		person.ring = ring
		taken[ring] = person
	else
		person.way = WalkNet.toShelter(net, person.at)
	end
	person.look = now
	person.mode = "ALARM"
	person.until_ = now + 0.7 + dice() * 0.9
end

-- Where new people may appear: not in front of the eye, or far enough away to go unnoticed.
local function appear(person: Citizen, eye: CFrame, dry: boolean): boolean
	local spots = WalkNet.around(net, eye.Position, FAR)
	if #spots == 0 then
		return false
	end
	local outside = not dry and dice() < OUTSIDE_SHARE
	for try = 1, 16 do
		local index = spots[random:NextInteger(1, #spots)]
		if outside and try < 12 and net.covered[index] then
			continue
		end
		local offset = net.at[index] - eye.Position
		local far = offset.Magnitude
		local seen = far > 1 and eye.LookVector:Dot(offset.Unit) > 0.5
		if far > NEAR and math.abs(offset.Y) < TALL and (math.abs(offset.Y) < 16 or dice() < 0.3) and (not seen or far > 80) and (if dry then net.covered[index] else net.shelterStuds[index] <= REACH) then
			local crowded = false
			for _, other in people do
				crowded = crowded or other ~= person and other.figure ~= nil and (other.position - net.at[index]).Magnitude < 9
			end
			if not crowded then
				local ward = net.ward[index]
				local crowd = CROWDS[if CityMap.Wards[ward] then CityMap.Wards[ward].district else ""] or CROWDS.OLD_UPTOWN
				local kind = crowd[random:NextInteger(1, #crowd)] + (if dice() < 0.5 then KINDS else 0)
				person.building = true
				person.at, person.position = index, net.at[index]
				person.floor = nil
				person.pace, person.side = 0.88 + dice() * 0.26, 0.4 + dice() * 1.1
				person.size = 0.94 + dice() * 0.12
				person.step, person.speed, person.swing = dice() * 6, 0, 0
				person.loads = kind % KINDS ~= 1 and kind % KINDS ~= 2 and dice() < (if kind % KINDS == 0 or kind % KINDS == 5 then 0.55 else 0.3)
				person.facing = dice() * math.pi * 2
				nextStroll(person, dry)
				task.spawn(function()
					local figure = figureOf(kind)
					if figure then
						loadOf(figure, if kind % KINDS == 5 or kind % KINDS == 0 then "Crate" else "Parcel")
						if person.figure then -- meanwhile given another one
							putAway(person)
						end
						person.figure = figure
					end
					person.building = false
				end)
				return true
			end
		end
	end
	return false
end

local function turnTo(person: Citizen, direction: Vector3, delta: number)
	local wanted = math.atan2(-direction.X, -direction.Z)
	local off = (wanted - person.facing + math.pi) % (2 * math.pi) - math.pi
	person.facing += off * (1 - math.exp(-7 * delta))
end

-- One step of the walk along the way; true at its end.
local function walk(person: Citizen, speed: number, delta: number, avatar: Vector3?): boolean
	local nextPoint = person.way[1]
	if nextPoint == nil then
		return true
	end
	local from, to = net.at[person.at], net.at[nextPoint]
	local after = person.way[2]
	local along = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	along = if along.Magnitude > 0.1 then along.Unit else Vector3.zAxis
	local right = Vector3.new(-along.Z, 0, along.X)
	local side = person.side
	local goal = to + right * side
	if after then -- round the corner, not through it
		goal = goal:Lerp(net.at[after] + right * side, 0.12)
	end
	local offset = Vector3.new(goal.X - person.position.X, 0, goal.Z - person.position.Z)
	local far = offset.Magnitude
	local direction = if far > 0.05 then offset / far else along
	if avatar then -- past a courier, not through one
		local apart = Vector3.new(person.position.X - avatar.X, 0, person.position.Z - avatar.Z)
		if apart.Magnitude < 4 and apart.Magnitude > 0.05 and math.abs(person.position.Y + 3 - avatar.Y) < 4 then
			direction = (direction + apart.Unit * (4 - apart.Magnitude) * 0.5).Unit
		end
	end
	person.speed += (speed - person.speed) * (1 - math.exp(-5 * delta))
	turnTo(person, direction, delta)
	local move = math.min(person.speed * delta, far)
	person.position += direction * move
	person.step += move * (if speed > 9 then 0.62 else 0.78) / person.size
	-- up and down a slope with the way
	local whole = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Magnitude
	local share = if whole > 0.1 then math.clamp(1 - far / whole, 0, 1) else 1
	local height = from.Y + (to.Y - from.Y) * share
	person.position = Vector3.new(person.position.X, if person.floor then person.floor else height, person.position.Z)
	if far < 1.4 then
		person.at = nextPoint
		table.remove(person.way, 1)
	end
	return #person.way == 0
end

local function think(person: Citizen, clock: any, now: number, delta: number, avatar: Vector3?)
	local up = clock ~= nil and clock.phase == "UP"
	local soon = clock ~= nil and not up and clock.remaining < ALARM_SECONDS
	if soon and (person.mode == "WALK" or person.mode == "PAUSE") and person.turnedAt ~= clock.phaseId and clock.remaining < ALARM_SECONDS - person.pace * 2 + 1.6 then
		person.turnedAt = clock.phaseId
		alarm(person, clock.remaining, now)
	end
	local mode = person.mode
	if mode == "WALK" then
		if up and not net.covered[person.at] and not (person.way[1] and net.covered[person.way[1]]) then
			putAway(person) -- the world turned while nobody looked: elsewhere again
			return
		end
		if walk(person, WALK * person.pace, delta, avatar) then
			person.mode = "PAUSE"
			person.until_ = now + 2 + dice() * 6
		end
	elseif mode == "PAUSE" then
		person.speed = 0
		if now > person.until_ then
			nextStroll(person, up or soon)
		end
	elseif mode == "ALARM" then
		person.speed = 0
		if now > person.until_ or up then
			person.mode = "HURRY"
		end
	elseif mode == "HURRY" then
		local remaining = if soon then math.max(0.4, clock.remaining - 0.6) else 0.4
		local ring = person.ring
		if ring then
			local offset = Vector3.new(ring.X - person.position.X, 0, ring.Z - person.position.Z)
			local stand = ARM * math.sin(math.rad(108)) * person.size
			local far = offset.Magnitude - stand
			if far < 0.25 then
				person.mode, person.speed = "GRIP", 0
			else
				local speed = math.clamp(far / remaining, HURRY * 0.8, HURRY_MOST)
				person.speed += (speed - person.speed) * (1 - math.exp(-6 * delta))
				turnTo(person, offset.Unit, delta)
				local move = math.min(person.speed * delta, far)
				person.position += offset.Unit * move
				person.step += move * 0.62
			end
		else
			local far = net.shelterStuds[person.at]
			local speed = math.clamp((if far == math.huge then 0 else far) / remaining, HURRY * person.pace, HURRY_MOST)
			if walk(person, speed, delta, avatar) then
				person.mode, person.until_ = "PAUSE", now + 1 + dice() * 3
			end
		end
	elseif mode == "GRIP" then
		if person.ring then
			turnTo(person, person.ring - person.position, delta)
		end
		if up then
			person.mode = "HOLD"
		elseif not soon then
			nextStroll(person, false)
		end
	elseif mode == "HOLD" then
		if up then
			person.swing = Citizens.swing(clock.elapsed)
		else
			person.swing = 1 - Citizens.swing(clock and clock.elapsed or 9)
			if clock == nil or clock.elapsed > SWING_SECONDS + 0.5 + person.pace then
				if person.ring then
					taken[person.ring] = nil
				end
				person.swing = 0
				nextStroll(person, false)
			end
		end
	end
end

local function pose(person: Citizen, figure: Figure, now: number, avatar: Vector3?, parts: { BasePart }, frames: { CFrame })
	local size = person.size
	local root: CFrame
	local raised: number? = nil
	local moving = math.clamp(person.speed / WALK, 0, 2)
	local swing = math.sin(person.step) * math.min(1, moving) * (if person.speed > 9 then 0.85 else 0.58)
	if (person.mode == "GRIP" or person.mode == "HOLD") and person.ring then
		root, raised = Citizens.holding(person.ring, person.facing, person.swing, size)
		swing = 0.12 * math.sin(now * 2.1 + person.pace * 9) * person.swing
	else
		local bob = math.abs(math.cos(person.step)) * 0.12 * math.min(1, moving)
		root = CFrame.new(person.position + Vector3.new(0, bob, 0)) * CFrame.Angles(0, person.facing, 0) * CFrame.Angles(-0.05 * moving * (if person.speed > 9 then 2 else 1), 0, 0)
	end
	local breath = 0.015 * math.sin(now * 1.8 + person.pace * 20)
	local head, nod = 0, breath
	local since = now - person.look
	if since < 2.6 then -- a look at the sky
		nod = 0.5 * math.sin(math.clamp(since / 2.6, 0, 1) * math.pi)
	elseif person.mode == "PAUSE" then
		head = math.sin(now * 0.7 + person.pace * 30) * 0.7
	end
	local wave = 0
	if avatar and person.mode ~= "HOLD" then
		local toAvatar = root:PointToObjectSpace(avatar)
		local flat = Vector3.new(toAvatar.X, 0, toAvatar.Z).Magnitude
		if flat < 13 and math.abs(toAvatar.Y - 3) < 5 then
			local yaw = math.atan2(-toAvatar.X, -toAvatar.Z)
			if math.abs(yaw) < 1.7 then
				head = math.clamp(yaw, -1, 1)
				if person.mode == "PAUSE" and now - person.waved > 25 then
					person.waved = now
				end
			end
		end
		local waving = now - person.waved
		if waving < 1.8 and not person.loads then
			wave = math.clamp(math.min(waving, 1.8 - waving) / 0.3, 0, 1)
		end
	end
	for name, part in figure.limbs do
		local turn = CFrame.identity
		if name == "Head" then
			turn = CFrame.Angles(0, head, 0) * CFrame.Angles(nod, 0, 0)
		elseif name == "LegL" then
			turn = CFrame.Angles(swing, 0, 0)
		elseif name == "LegR" then
			turn = CFrame.Angles(-swing, 0, 0)
		elseif raised then
			turn = CFrame.Angles(raised, 0, if name == "ArmL" then -0.2 else 0.2)
		elseif name == "ArmL" then
			turn = if person.loads then CFrame.Angles(math.rad(68), 0, -0.12) else CFrame.Angles(-swing * 0.8, 0, -0.04 - breath)
		elseif name == "ArmR" then
			if person.loads then
				turn = CFrame.Angles(math.rad(68), 0, 0.12)
			elseif wave > 0 then
				turn = CFrame.Angles(0, 0, wave * (2.6 + 0.25 * math.sin(now * 11)))
			elseif since < 1.6 and person.mode == "ALARM" then
				turn = CFrame.Angles(2.5 * math.clamp(since / 0.3, 0, 1), 0, 0) -- there, the sky
			else
				turn = CFrame.Angles(swing * 0.8, 0, 0.04 + breath)
			end
		end
		local pivot, rest = figure.pivots[name], figure.rests[name]
		local place = pivot * turn * pivot:ToObjectSpace(rest)
		table.insert(parts, part)
		table.insert(frames, root * CFrame.new(place.Position * size) * place.Rotation)
	end
	if figure.load then
		table.insert(parts, figure.load)
		table.insert(frames, if person.loads and not raised then root * CFrame.new(0, 3.1 * size + 0.02 * math.sin(person.step * 2), -1.75 * size) else AWAY)
	end
end

-- For tests and for the notes of a build: how many walk, hurry, hold a ring or stand under cover right now.
function Citizens.census(): { [string]: number }
	local count: { [string]: number } = { shown = 0, covered = 0 }
	for _, person in people do
		if person.figure then
			count.shown += 1
			count.covered += if net.covered[person.at] then 1 else 0
			count[person.mode] = (count[person.mode] or 0) + 1
		end
	end
	return count
end

function Citizens.start()
	folder = Instance.new("Folder")
	folder.Name = "Citizens"
	folder.Parent = workspace
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local shown = true
	task.spawn(function()
		while not UptownArt.isReady() do -- the city first, then those who live in it
			task.wait(0.5)
		end
		local data = ReplicatedStorage:WaitForChild("GT002ArtData")
		for _, value in data:GetChildren() do
			local ward = string.match(value.Name, "^Walk%.([%u_]+)$")
			if ward and value:IsA("StringValue") then
				WalkNet.add(net, ward, value.Value)
				task.wait()
			end
		end
		local names = { "CitizenLoad" }
		for kind = 0, KINDS * 2 - 1 do
			table.insert(names, `Citizen{kind}`)
		end
		UptownArt.bring(names)
		local turn = 0
		RunService.Heartbeat:Connect(function(delta) -- people come and go: one a step
			local camera = workspace.CurrentCamera
			if camera == nil then
				return
			end
			local wanted = COUNT[Quality.getLevel()] or 16
			turn = turn % math.max(#people, wanted) + 1
			if turn == 1 then -- what they are doing, for whoever measures it
				local words = {}
				for name, count in Citizens.census() do
					table.insert(words, `{name} {count}`)
				end
				table.sort(words)
				folder:SetAttribute("Census", table.concat(words, ", "))
			end
			if turn == 1 then -- nobody climbs on a courier
				local others: { Instance } = { folder }
				for _, player in Players:GetPlayers() do
					if player.Character then
						table.insert(others, player.Character)
					end
				end
				rayParams.FilterDescendantsInstances = others
			end
			if turn > #people and #people < wanted then
				table.insert(people, { figure = nil, mode = "PAUSE", at = 0, way = {}, position = Vector3.zero, facing = 0, speed = 0, pace = 1, side = 0, size = 1, step = 0, until_ = 0, ring = nil, swing = 0, turnedAt = 0, look = -9, waved = -99, floor = nil, loads = false, building = false, veil = 0 })
			end
			local person = people[turn]
			if person == nil or person.building then
				return
			end
			local eye = camera.CFrame
			if person.figure then
				local offset = person.position - eye.Position
				if turn > wanted or offset.Magnitude > GONE or math.abs(offset.Y) > TALL * 1.6 then
					putAway(person)
				end
			elseif turn <= wanted then
				local clock = GravityState.resolve(DisplayClock.now())
				appear(person, eye, clock ~= nil and (clock.phase == "UP" or clock.remaining < ALARM_SECONDS + 2))
			end
		end)
		local frame = 0
		local parts: { BasePart }, frames: { CFrame } = {}, {}
		RunService.PreRender:Connect(function(delta)
			local camera = workspace.CurrentCamera
			if camera == nil or not shown then
				return
			end
			frame += 1
			local root = LocalAvatar.getRoot()
			local avatar = if root then root.Position else nil
			local clock, now = GravityState.resolve(DisplayClock.now()), os.clock()
			local eye = camera.CFrame.Position
			table.clear(parts)
			table.clear(frames)
			for index, person in people do
				local figure = person.figure
				if figure and person.at > 0 then
					think(person, clock, now, math.min(delta, 0.1), avatar)
					local far = (person.position - eye).Magnitude
					if person.figure and (far < 90 or (frame + index) % 3 == 0) then
						if (person.mode == "WALK" or person.mode == "HURRY") and far < 90 and (frame + index) % 4 == 0 then -- feet on the steps of a stair
							local hit = workspace:Raycast(person.position + Vector3.new(0, 3, 0), Vector3.new(0, -6, 0), rayParams)
							person.floor = if hit then (person.floor or hit.Position.Y) + (hit.Position.Y - (person.floor or hit.Position.Y)) * 0.6 else nil
						end
						pose(person, figure, now, avatar, parts, frames)
						draw(person, Citizens.veiled(eye, person.position, if person.ring then 9 else 5.5))
					end
				end
			end
			if #parts > 0 then
				workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
			end
		end)
	end)
end

return Citizens
