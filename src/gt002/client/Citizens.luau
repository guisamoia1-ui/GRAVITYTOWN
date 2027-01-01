--!strict
-- Citizens: the people who live in the city (D-ART-04). They stroll along the ways of WalkNet, carry boxes, stop and look
-- around. When gravity is about to turn they look up, hurry to the nearest roof or take hold of a brass ring; while it
-- pulls UP those under cover walk on and those outside hang from their rings, feet to the sky; afterwards they let go and
-- take up their walk again. Two of five have work or company in one of the sets of a square (a "FolkSpot" of the place):
-- they serve, hammer, count, read, tend or talk there, leave it for cover like everybody else, and come back to it.
-- Everything follows the replicated clock and is drawn on this client alone: nothing collides,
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

local COUNT = { LOW = 10, BALANCED = 22, HIGH = 34 } :: { [string]: number }
local SPOT = "FolkSpot"
local SPOT_FAR = 110 -- a spot farther from the eye than this waits for somebody nearer
local WAY_STUDS = 34 -- from a spot to the nearest point of the way
local NEAR, FAR, GONE = 26, 130, 175 -- studs from the eye: they appear between the first two and leave at the last
local TALL = 60 -- and no farther than this above or below
local WALK, HURRY, HURRY_MOST = 6.6, 12.5, 18 -- studs a second
local ALARM_SECONDS = 10
local REACH = 95 -- nobody strolls farther than this from cover
local RING_SHARE = 0.5 -- of those outside, so many hold a ring although a roof would be in reach
local OUTSIDE_SHARE = 0.65 -- while gravity points down, so many of those who appear are out under the sky if there is room
local RING_STUDS = 34
local SHADE_STUDS = { LOW = 0, BALANCED = 45, HIGH = 65 } -- only those near the eye cast a shadow: each is six moving meshes
local CLEAR, SOLID = 4.5, 7.5 -- studs from the eye: closer than the first nobody is drawn, beyond the second in full
local KEPT_TALL = 8 -- above and below a place that is left free
local ARM, SHOULDER = 1.86, 3.8
local SWING_SECONDS = 1.3
local KINDS = 8 -- roles; every role has two sets of colours
-- People with a trade (board GT-R03-NPC-01): their kind is the place in this list behind the sixteen citizens. In a ward
-- that has some, TRADE_SHARE of those who walk there are of it: agents at the Institute, crews in the harbour.
local CAST = { "AgentA", "AgentB", "AgentC", "CadetA", "CadetB", "NavigatorA", "NavigatorB", "ResearcherA", "ResearcherB", "MerchantA", "MerchantB", "MerchantC", "GardenerA", "GardenerB" }
local TRADE_SHARE = 0.55
local TRADES = {
	GRAVITY_INSTITUTE = { 1, 2, 3, 4, 5, 4, 5 },
	WHITE_STAIRS = { 1, 3, 4 },
	CLOCKGATE = { 10, 11, 12 },
	OBSERVATORY_QUAY = { 8, 9 },
	LONG_PIER = { 6, 7 },
	TRAMSHED = { 6, 12 },
	BONDED_STORES = { 10, 7 },
	RIGGERS_REST = { 6, 7 },
	GLASSHOUSE_TERRACES = { 13, 14 },
	APOTHECARY_WALK = { 13, 14, 9 },
	KITE_GREEN = { 13, 14 },
	WATERSTAIR = { 14, 12 },
	ROOFLINE = { 10, 11 },
	CHIMNEY_ROW = { 11, 12 },
	MILLRACE = { 10, 12 },
} :: { [string]: { number } }

-- Who walks where, by role: 0 porter, 1 lady, 2 gentleman, 3 grocer, 4 messenger, 5 docker, 6 clerk, 7 gardener.
local CROWDS = {
	OLD_UPTOWN = { 0, 1, 2, 3, 4, 0, 1, 2 },
	UPPER_DISTRICT = { 1, 2, 3, 4, 0, 1, 2, 7 },
	HANGING_GARDENS = { 7, 1, 7, 2, 3, 1, 7, 4 },
	CLOUD_HARBOR = { 5, 0, 5, 4, 5, 3, 1, 0 },
	SKY_CAPITAL = { 6, 2, 1, 6, 4, 6, 1, 2 },
	THE_DIVIDE = { 4, 0, 3, 5, 2, 1, 4, 5 },
} :: { [string]: { number } }

type Figure = { shade: boolean?, kind: number, limbs: { [string]: BasePart }, rests: { [string]: CFrame }, pivots: { [string]: CFrame }, load: BasePart?, loadKind: string? }
type Mode = "WALK" | "PAUSE" | "ALARM" | "HURRY" | "GRIP" | "HOLD" | "WORK" | "BACK"
type Spot = { place: Vector3, facing: number, act: string, trade: number, ward: string, id: string }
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
	spot: Spot?, -- where they belong
	back: { number }, -- the way to it from the roof they fled to
}

local Citizens = {}

local net = WalkNet.new()
local people: { Citizen } = {}
local spare: { [number]: { Figure } } = {}
local taken: { [Vector3]: Citizen } = {} -- the rings that somebody holds
local manned: { [Vector3]: Citizen } = {} -- the spots that are somebody's
local spots: { Spot } = {}
local kept: { centre: Vector3, radius: number }? = nil -- a round place that is left free for now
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
	local ok, meshes = pcall(UptownArt.getMeshes, CAST[kind - KINDS * 2 + 1] or `Citizen{kind}`)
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
		part.CastShadow = false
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

-- Leaves a round place free, or no place any more: who walks goes round it, and who stood in it is not drawn.
function Citizens.keep(centre: Vector3?, radius: number)
	kept = if centre then { centre = centre, radius = radius } else nil
end

local function inTheWay(feet: Vector3): number
	local place = kept
	if place == nil or math.abs(feet.Y - place.centre.Y) > KEPT_TALL then
		return 0
	end
	local flat = Vector3.new(feet.X - place.centre.X, 0, feet.Z - place.centre.Z).Magnitude
	return 1 - math.clamp((flat - place.radius + 3) / 2, 0, 1)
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
	if person.spot then
		manned[person.spot.place] = nil
		person.spot = nil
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

-- The point of the way that is nearest to a place on the same floor.
local function nearestPoint(place: Vector3): number?
	local found: number?, best = nil, WAY_STUDS
	for _, index in WalkNet.around(net, place, WAY_STUDS) do
		local offset = net.at[index] - place
		local far = offset.Magnitude + math.abs(offset.Y) * 3
		if far < best then
			found, best = index, far
		end
	end
	return found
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
	if person.spot then -- the way they were on is still the way back
		local rest = if person.mode == "BACK" then person.way else {}
		person.back = { person.at }
		table.move(rest, 1, #rest, 2, person.back)
	elseif net.covered[person.at] and (#person.way == 0 or net.covered[person.way[1]]) then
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
		if person.spot then
			for _, index in person.way do
				table.insert(person.back, 1, index)
			end
			table.insert(person.way, 1, person.at) -- from the set to the way first
		end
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
				local trades = TRADES[ward]
				local kind = if trades and dice() < TRADE_SHARE then KINDS * 2 - 1 + trades[random:NextInteger(1, #trades)] else crowd[random:NextInteger(1, #crowd)] + (if dice() < 0.5 then KINDS else 0)
				local plain = kind < KINDS * 2
				person.building = true
				person.at, person.position = index, net.at[index]
				person.floor = nil
				person.pace, person.side = 0.88 + dice() * 0.26, 0.4 + dice() * 1.1
				person.size = 0.94 + dice() * 0.12
				person.step, person.speed, person.swing = dice() * 6, 0, 0
				person.loads = plain and kind % KINDS ~= 1 and kind % KINDS ~= 2 and dice() < (if kind % KINDS == 0 or kind % KINDS == 5 then 0.55 else 0.3)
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

-- Gives somebody the nearest free spot; false if there is none around.
local function appearAtSpot(person: Citizen, eye: CFrame): boolean
	local best: Spot?, nearest = nil, SPOT_FAR
	for _, spot in spots do
		local offset = spot.place - eye.Position
		local far = offset.Magnitude
		if far < nearest and math.abs(offset.Y) < TALL * 0.6 and manned[spot.place] == nil then
			local seen = far > 1 and eye.LookVector:Dot(offset.Unit) > 0.5
			if not seen or far > 48 then
				best, nearest = spot, far
			end
		end
	end
	local point = if best then nearestPoint(best.place) else nil
	if best == nil or point == nil then
		return false
	end
	local kind = best.trade + (if dice() < 0.5 then KINDS else 0)
	manned[best.place] = person
	person.spot, person.building = best, true
	person.at, person.way, person.position = point, {}, best.place
	table.clear(person.back)
	person.floor = nil
	person.pace, person.side = 0.88 + dice() * 0.26, 0.4 + dice() * 1.1
	person.size = 0.94 + dice() * 0.12
	person.step, person.speed, person.swing, person.loads = dice() * 6, 0, 0, false
	person.facing = best.facing
	person.mode = "WORK"
	task.spawn(function()
		local figure = figureOf(kind)
		if figure then
			loadOf(figure, "Parcel")
			person.figure = figure
		end
		person.building = false
	end)
	return true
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
	local head, place = goal, kept
	if place and math.abs(person.position.Y - place.centre.Y) < KEPT_TALL then
		goal, head = WalkNet.skirt(person.position, goal, place.centre, place.radius)
	end
	local far = Vector3.new(goal.X - person.position.X, 0, goal.Z - person.position.Z).Magnitude
	local offset = Vector3.new(head.X - person.position.X, 0, head.Z - person.position.Z)
	local direction = if offset.Magnitude > 0.05 then offset.Unit else along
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
	if soon and (person.mode == "WALK" or person.mode == "PAUSE" or person.mode == "WORK" or person.mode == "BACK") and person.turnedAt ~= clock.phaseId and clock.remaining < ALARM_SECONDS - person.pace * 2 + 1.6 then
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
			if person.spot and not up and not soon then
				person.mode, person.way = "BACK", table.clone(person.back)
			elseif person.spot == nil then
				nextStroll(person, up or soon)
			end
		end
	elseif mode == "BACK" then
		local spot = person.spot
		if spot == nil then
			nextStroll(person, up or soon)
		elseif #person.way > 0 then
			walk(person, WALK * person.pace, delta, avatar)
		else
			local offset = Vector3.new(spot.place.X - person.position.X, 0, spot.place.Z - person.position.Z)
			local far = offset.Magnitude
			if far < 0.3 then
				person.mode, person.speed, person.position = "WORK", 0, spot.place
				person.at = nearestPoint(spot.place) or person.at
			else
				person.speed += (WALK * person.pace - person.speed) * (1 - math.exp(-5 * delta))
				turnTo(person, offset.Unit, delta)
				local move = math.min(person.speed * delta, far)
				person.position = Vector3.new(person.position.X + offset.X / far * move, person.position.Y + (spot.place.Y - person.position.Y) * math.min(1, move / far), person.position.Z + offset.Z / far * move)
				person.step += move * 0.78 / person.size
			end
		end
	elseif mode == "WORK" then
		person.speed = 0
		if up then
			putAway(person) -- the world turned while nobody looked
			return
		end
		if person.spot then
			local facing = person.spot.facing
			turnTo(person, Vector3.new(-math.sin(facing), 0, -math.cos(facing)), delta)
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
			if person.spot then
				person.mode, person.way = "BACK", {}
			else
				nextStroll(person, false)
			end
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
				if person.spot then
					person.ring = nil
					person.mode, person.way = "BACK", {}
				else
					nextStroll(person, false)
				end
			end
		end
	end
end

-- What the hands and the back do at work: lean of the body, left arm, right arm, nod and turn of the head. `t` is the time
-- of this person. Pure.
function Citizens.work(act: string, t: number): (number, CFrame, CFrame, number, number)
	if act == "HAMMER" then
		local beat = t * 1.1 % 1
		local lift = if beat < 0.62 then math.sin(beat / 0.62 * math.pi * 0.5) else math.cos((beat - 0.62) / 0.12 * math.pi * 0.5)
		return -0.1, CFrame.Angles(0.95, 0, 0.12), CFrame.Angles(0.85 + 1.25 * math.clamp(lift, 0, 1), 0, -0.1), -0.35, 0
	elseif act == "SERVE" then
		local wipe = math.sin(t * 1.7)
		return -0.06, CFrame.Angles(0.8 + 0.12 * math.sin(t * 0.9), 0, 0.15), CFrame.Angles(0.95, wipe * 0.35, 0.05), -0.12 + 0.08 * math.sin(t * 0.5), 0.45 * math.sin(t * 0.37)
	elseif act == "TEND" then
		local reach = math.sin(t * 1.3)
		return -0.42, CFrame.Angles(1.0 + 0.2 * reach, 0, 0.1), CFrame.Angles(1.05 - 0.22 * reach, 0, -0.1), -0.25, 0.15 * math.sin(t * 0.6)
	elseif act == "COUNT" then
		return -0.04, CFrame.Angles(1.25, 0, 0.35), CFrame.Angles(1.15 + 0.07 * math.sin(t * 9) * math.clamp(math.sin(t * 0.9) * 3, 0, 1), 0, -0.3), -0.35 + 0.3 * math.clamp(math.sin(t * 0.45) * 4 - 2.6, 0, 1), 0.25 * math.clamp(math.sin(t * 0.45) * 4 - 2.6, 0, 1)
	elseif act == "WIND" then
		local turn = t * 2.6
		return -0.12 + 0.05 * math.sin(turn), CFrame.Angles(1.05 + 0.32 * math.sin(turn), 0, 0.05), CFrame.Angles(1.05 + 0.32 * math.sin(turn + 0.5), 0, -0.05), -0.15, 0
	elseif act == "READ" then
		return 0, CFrame.Angles(1.15, 0, 0.28), CFrame.Angles(1.15 + 0.35 * math.clamp(math.sin(t * 0.4) * 12 - 11, 0, 1), 0, -0.28), -0.42, 0.06 * math.sin(t * 0.8)
	elseif act == "LOOK" then
		local shade = math.clamp(math.sin(t * 0.31) * 5 - 1.5, 0, 1)
		return 0.02, CFrame.Angles(-0.1, 0, -0.06), CFrame.Angles(2.45 * shade, 0, -0.35 * shade + 0.05), 0.08, 0.5 * math.sin(t * 0.33)
	end
	-- TALK: now one speaks with the hands, now the other nods
	local mine = math.clamp(math.sin(t * 0.8) * 2.5, 0, 1)
	return 0.01, CFrame.Angles((0.75 + 0.22 * math.sin(t * 3.1)) * mine, 0, -0.05 - 0.15 * mine), CFrame.Angles((0.9 + 0.28 * math.sin(t * 2.3 + 1)) * mine, 0, 0.05 + 0.18 * mine), 0.05 * math.sin(t * 2.4) * (1 - mine) + 0.03, 0.12 * math.sin(t * 0.9)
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
	local workLeft: CFrame?, workRight: CFrame? = nil, nil
	if person.mode == "WORK" and person.spot then
		local talks = person.spot.act == "TALK" -- of a pair one begins while the other listens
		local lean
		lean, workLeft, workRight, nod, head = Citizens.work(person.spot.act, now + (if talks then (if string.sub(person.spot.id, -1) == "1" then 0 else math.pi / 0.8) else person.pace * 90))
		root *= CFrame.Angles(lean, 0, 0)
	end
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
				if person.mode ~= "WORK" or flat < 7 then
					head = math.clamp(yaw, -1, 1)
				end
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
		elseif workLeft and name == "ArmL" then
			turn = workLeft
		elseif workRight and name == "ArmR" and wave == 0 then
			turn = workRight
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

-- Those who could say something near this place, for whoever gives them a voice: first the ones whose place is a talk, then
-- whoever stands still at a trade or for a moment.
function Citizens.talkers(from: Vector3, reach: number): { { place: Vector3, id: string, trade: number } }
	local found, others = {}, {}
	for index, person in people do
		if person.figure and (person.mode == "WORK" or person.mode == "PAUSE") and (person.position - from).Magnitude < reach then
			local spot = person.spot
			if person.mode == "WORK" and spot then
				table.insert(if spot.act == "TALK" then found else others, { place = person.position, id = spot.id, trade = spot.trade })
			else
				table.insert(others, { place = person.position, id = `passer{index}`, trade = 0 })
			end
		end
	end
	return table.move(others, 1, #others, #found + 1, found)
end

-- Those who do this work near this place, the nearest first.
function Citizens.workers(from: Vector3, reach: number, act: string): { { place: Vector3, id: string } }
	local found = {}
	for _, person in people do
		if person.figure and person.mode == "WORK" and person.spot and person.spot.act == act and (person.position - from).Magnitude < reach then
			table.insert(found, { place = person.position, id = person.spot.id })
		end
	end
	table.sort(found, function(a, b)
		return (a.place - from).Magnitude < (b.place - from).Magnitude
	end)
	return found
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
		local function learn(spot: Instance)
			if spot:IsA("BasePart") then
				local look = spot.CFrame.LookVector
				table.insert(spots, {
					place = spot.Position,
					facing = math.atan2(look.X, look.Z), -- the front of a set is +z, that of a figure -z
					act = tostring(spot:GetAttribute("Act")),
					trade = tonumber(spot:GetAttribute("Trade")) or 0,
					ward = tostring(spot:GetAttribute("Ward")),
					id = spot.Name,
				})
			end
		end
		CollectionService:GetInstanceAddedSignal(SPOT):Connect(learn)
		for _, spot in CollectionService:GetTagged(SPOT) do
			learn(spot)
		end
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
				table.insert(people, { figure = nil, mode = "PAUSE", at = 0, way = {}, position = Vector3.zero, facing = 0, speed = 0, pace = 1, side = 0, size = 1, step = 0, until_ = 0, ring = nil, swing = 0, turnedAt = 0, look = -9, waved = -99, floor = nil, loads = false, building = false, veil = 0, spot = nil, back = {} })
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
				local dry = clock ~= nil and (clock.phase == "UP" or clock.remaining < ALARM_SECONDS + 2)
				if turn % 5 > 1 or not dry and not appearAtSpot(person, eye) and turn % 5 == 1 then -- one of five waits for the next square
					appear(person, eye, dry)
				end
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
						local shade = far < SHADE_STUDS[Quality.getLevel()] + (if figure.shade then 6 else 0)
						if shade ~= figure.shade then
							figure.shade = shade
							for _, limb in figure.limbs do
								limb.CastShadow = shade
							end
						end
						pose(person, figure, now, avatar, parts, frames)
						draw(person, math.max(inTheWay(person.position), Citizens.veiled(eye, person.position, if person.ring then 9 else 5.5)))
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
