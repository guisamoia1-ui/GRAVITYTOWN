--!strict
-- Birds: the white doves of the squares, and the gulls that go round the core, the lake, the dome and the harbor. The
-- doves sit and peck. They are up and away when somebody walks into them, and always a few seconds before gravity turns: they
-- know it before the bell does. They come down again when "down" is down and nobody is near.
--
-- Decoration of this player alone: no colliders, no rules. Only flocks near the camera are moved.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local Realm = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Realm"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local Audio = require(script.Parent.Audio)
local Quality = require(script.Parent.Quality)

type Place = { at: Vector3, radius: number, high: number, count: number, doves: boolean }
type Bird = {
	parts: { BasePart },
	joints: { CFrame }, -- of body, head, tail, beak on the bird; the wings are worked out
	seat: CFrame, -- where a dove sits
	turn: number, -- where on the circle
	out: number,
	up: number,
	beat: number,
	air: number, -- 0 sitting .. 1 flying
	last: Vector3?,
}
type Flock = { place: Place, birds: { Bird }, folder: Folder, isUp: boolean, since: number, isShown: boolean }

local Birds = {}

Birds.NEAR, Birds.CALM = 11, 19 -- studs of somebody at which doves leave, and at which they would come back
Birds.AHEAD = 7.5 -- seconds before a turn at which they leave
Birds.ALOFT = 9 -- seconds they stay up at least

local SEEN, SEEN_FAR = 330, 760 -- studs from the camera to a flock of doves, of gulls
local PACE = 17 -- studs/s
local SPAN, CHORD = 1.4, 0.62
local WHITE, GREY, HORN = Color3.fromRGB(232, 228, 218), Color3.fromRGB(176, 188, 198), Color3.fromRGB(214, 146, 66)
local FOLDED = Color3.fromRGB(206, 205, 204) -- the wings of a dove, a shade under its breast

-- On the open floor of the squares, beside the ways; and in the sky.
Birds.Places = {
	{ at = Vector3.new(-36, 120, -30), radius = 21, high = 21, count = 7, doves = true },
	{ at = Vector3.new(26, 150, -318), radius = 22, high = 42, count = 7, doves = true },
	{ at = Vector3.new(454, 190, -380), radius = 18, high = 24, count = 6, doves = true },
	{ at = Vector3.new(-380, 276, -800), radius = 18, high = 22, count = 6, doves = true },
	{ at = Vector3.new(20, 214, -120), radius = 92, high = 0, count = 7, doves = false },
	{ at = Vector3.new(-40, 258, -560), radius = 118, high = 0, count = 7, doves = false },
	{ at = Vector3.new(-600, 322, -430), radius = 104, high = 0, count = 6, doves = false },
	{ at = Vector3.new(330, 318, -1120), radius = 96, high = 0, count = 6, doves = false },
} :: { Place }

-- Do sitting doves leave now? Pure.
function Birds.leaves(near: number, phase: string, remaining: number): boolean
	return near < Birds.NEAR or phase ~= "DOWN" or remaining < Birds.AHEAD
end

-- May they come down again? Pure.
function Birds.returns(near: number, phase: string, remaining: number, aloft: number): boolean
	return aloft >= Birds.ALOFT and near > Birds.CALM and phase == "DOWN" and remaining > Birds.AHEAD + 6
end

local function piece(class: string, size: Vector3, color: Color3): BasePart
	local part = Instance.new(class) :: BasePart
	part.Size, part.Color, part.Material = size, color, Enum.Material.SmoothPlastic
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return part
end

local function build(place: Place, index: number, random: Random): Bird
	local wing = if place.doves then FOLDED else GREY
	local body, head = piece("Part", Vector3.new(0.95, 0.46, 0.46), WHITE), piece("Part", Vector3.new(0.4, 0.4, 0.4), WHITE)
	;(body :: Part).Shape, (head :: Part).Shape = Enum.PartType.Cylinder, Enum.PartType.Ball
	local tail, beak = piece("WedgePart", Vector3.new(0.34, 0.3, 0.62), wing), piece("Part", Vector3.new(0.09, 0.09, 0.2), HORN)
	local parts = { body, head, tail, beak, piece("WedgePart", Vector3.new(0.07, SPAN, CHORD), wing), piece("WedgePart", Vector3.new(0.07, SPAN, CHORD), wing) }
	local away, turn = 1.6 + 3.8 * random:NextNumber(), random:NextNumber() * 2 * math.pi
	return {
		parts = parts,
		joints = {
			CFrame.Angles(0, math.rad(90), 0),
			CFrame.new(0, 0.2, -0.56),
			CFrame.new(0, 0.02, 0.72) * CFrame.Angles(math.rad(180), math.rad(180), 0),
			CFrame.new(0, 0.17, -0.82),
		},
		seat = CFrame.new(place.at + Vector3.new(math.cos(turn) * away, 0.42, math.sin(turn) * away)) * CFrame.Angles(0, random:NextNumber() * 6.3, 0),
		turn = if place.doves then index * 0.42 + random:NextNumber() * 0.3 else -math.floor(index / 2) * 0.055, -- gulls: a wedge
		out = if place.doves then random:NextNumber(-4, 4) else (if index % 2 == 0 then 1 else -1) * math.floor(index / 2) * 4.2,
		up = random:NextNumber(-1.5, 3),
		beat = random:NextNumber() * 6.3,
		air = if place.doves then 0 else 1,
	}
end

-- The middle of a bird that flies, at this moment.
local function onCircle(place: Place, bird: Bird, now: number): Vector3
	local radius = place.radius + bird.out
	local angle = bird.turn + now * PACE / place.radius
	local high = place.high + bird.up + 1.6 * math.sin(now * 0.5 + bird.beat * 0.3)
	return place.at + Vector3.new(math.cos(angle) * radius, high, math.sin(angle) * radius)
end

-- A wing from its shoulder: which way its tip points, and which way its back edge lies.
local function wingAt(shoulder: Vector3, out: Vector3, back: Vector3): CFrame
	local y = out.Unit
	local z = (back - y * back:Dot(y)).Unit
	return CFrame.fromMatrix(shoulder + y * SPAN / 2, y:Cross(z), y, z)
end
local SHUT = { -- folded along the sides
	wingAt(Vector3.new(-0.25, 0.06, -0.36), Vector3.new(0.06, -0.06, 1), Vector3.new(-0.22, -1, 0)),
	wingAt(Vector3.new(0.25, 0.06, -0.36), Vector3.new(-0.06, -0.06, 1), Vector3.new(0.22, -1, 0)),
}

local function pose(place: Place, bird: Bird, now: number, parts: { BasePart }, frames: { CFrame })
	local air = bird.air * bird.air * (3 - 2 * bird.air)
	local seat = bird.seat
	local at = seat.Position:Lerp(onCircle(place, bird, now), air)
	local way = if bird.last then at - bird.last else Vector3.zero
	bird.last = at
	local frame: CFrame
	if air > 0.001 and way.Magnitude > 1e-3 then
		local flat = Vector3.new(way.X, math.clamp(way.Y, -way.Magnitude * 0.55, way.Magnitude * 0.55), way.Z)
		frame = CFrame.lookAlong(at, flat.Unit) * CFrame.Angles(0, 0, 0.28 * air) -- leans into the circle
	else
		local peck = math.max(0, math.sin(now * 1.3 + bird.beat)) ^ 6 * math.abs(math.sin(now * 7 + bird.beat))
		frame = seat * CFrame.Angles(-0.75 * peck, 0.5 * math.sin(now * 0.31 + bird.beat * 2), 0)
	end
	-- Wings: hard work while they climb, long glides on the circle, folded on the ground.
	local climbing = if place.doves then 1 - bird.air else 0
	local works = math.clamp(math.sin(now * 0.7 + bird.beat) * 1.4, 0, 1)
	local beat = 0.12 + math.sin(now * (if climbing > 0 then 24 else 11) + bird.beat * 3) * (0.12 + 0.5 * works + 0.7 * climbing)
	for index, joint in bird.joints do
		table.insert(parts, bird.parts[index])
		table.insert(frames, frame * joint)
	end
	for side = -1, 1, 2 do
		local which = if side < 0 then 1 else 2
		local open = wingAt(Vector3.new(side * 0.16, 0.12, -0.05), Vector3.new(side * math.cos(beat), math.sin(beat), 0), Vector3.zAxis)
		table.insert(parts, bird.parts[4 + which])
		table.insert(frames, frame * SHUT[which]:Lerp(open, math.min(1, bird.air * 6)))
	end
end

-- How far the nearest player is from this point.
local function nearest(point: Vector3): number
	local least = math.huge
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			least = math.min(least, (root.Position - point).Magnitude)
		end
	end
	return least
end

function Birds.start()
	if not Realm.Institute then
		return
	end
	local home = Instance.new("Folder")
	home.Name = "Birds"
	home.Parent = workspace
	local flocks: { Flock } = {}
	for index, place in Birds.Places do
		local random, folder = Random.new(700 + index), Instance.new("Folder")
		local flock: Flock = { place = place, birds = {}, folder = folder, isUp = not place.doves, since = -math.huge, isShown = false }
		for number = 1, place.count do
			local bird = build(place, number, random)
			for _, part in bird.parts do
				part.Parent = folder
			end
			table.insert(flock.birds, bird)
		end
		table.insert(flocks, flock)
	end

	RunService.PreRender:Connect(function(delta: number)
		local camera, clock = workspace.CurrentCamera, GravityState.resolve(DisplayClock.now())
		if camera == nil or clock == nil then
			return
		end
		local now, eye = os.clock(), camera.CFrame.Position
		local isPlain = Quality.getLevel() == "LOW"
		local parts, frames = {}, {}
		for _, flock in flocks do
			local place = flock.place
			local isShown = (eye - place.at).Magnitude < (if place.doves then SEEN else SEEN_FAR) and not (isPlain and not place.doves)
			if isShown ~= flock.isShown then
				flock.isShown = isShown
				flock.folder.Parent = if isShown then home else nil
			end
			if not isShown then
				continue
			end
			if place.doves then
				local near = nearest(place.at)
				if not flock.isUp and Birds.leaves(near, clock.phase, clock.remaining) then
					flock.isUp, flock.since = true, now
					Audio.at("WINGS", place.at, false)
				elseif flock.isUp and Birds.returns(near, clock.phase, clock.remaining, now - flock.since) then
					flock.isUp, flock.since = false, now
				end
			end
			for index, bird in flock.birds do
				if place.doves and now - flock.since > index * 0.07 then -- not all at once
					bird.air = math.clamp(bird.air + (if flock.isUp then delta / 1.9 else -delta / 3.4), 0, 1)
				end
				pose(place, bird, now, parts, frames)
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return Birds
