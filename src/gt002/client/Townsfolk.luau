--!strict
-- Townsfolk: the people of the block breathe, look at the courier who comes close and raise a hand once. Decoration
-- only: no collision of their own and no state; what they say is in ShiftGuide and Dialogue. They stand in covered
-- places, where gravity never lifts them.
--
-- The meshes come from UptownArt, beside an origin part tagged UptownFolk. A character has a Head, Eyes and an Arm with
-- their own pivots; a simple townsperson is one piece and turns a little instead.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local GravityState = require(game:GetService("ReplicatedStorage"):WaitForChild("GravityLab"):WaitForChild("GravityState"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local DisplayClock = require(lab:WaitForChild("DisplayClock"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))

local TAG = "UptownFolk"
local HELD_TAG = "UptownHeld" -- a model in somebody's hand; the attribute Holder of its origin names the person
local HELD_OFFSET = CFrame.new(1.25, 1.42, -0.1) * CFrame.Angles(0, math.rad(90), 0)
local ANIMATE_RANGE = 120 -- studs from the camera; beyond it they stand still
local LOOK_RANGE = 16
local GREET_RANGE = 11
local GREET_SECONDS = 2.2
local GREET_PAUSE_SECONDS = 25
local NOD_SECONDS, NOD_ANGLE = 1.1, math.rad(9)
local TAKE_SECONDS, TAKE_ANGLE = 0.95, math.rad(82) -- a hand held out for a parcel
local HANDS_HEIGHT, HANDS_AHEAD = 2.7, 1.3 -- studs above the feet, and towards whoever hands it over
local LOOK_UP_SECONDS, LOOK_UP_PITCH = 3, math.rad(20) -- before the turn, everybody looks at the sky for a moment
local HEAD_YAW, HEAD_PITCH = math.rad(62), math.rad(22)
local BODY_YAW = math.rad(28)
local LOOK_SPEED = 5 -- higher turns faster
local EYE_HEIGHT = 4.3

type Limb = { part: BasePart, rest: CFrame, pivot: CFrame }
type Person = {
	origin: BasePart,
	limbs: { Limb },
	seed: number,
	yaw: number,
	pitch: number,
	greetedAt: number,
	noddedAt: number,
	takesAt: number,
	whole: boolean, -- one piece: the body turns, because there is no head to turn
}

local Townsfolk = {}

local people: { [Instance]: Person } = {}

local function adopt(origin: Instance)
	if not origin:IsA("BasePart") or people[origin] or origin.Parent == nil then
		return
	end
	local place = origin.CFrame.Position
	local person: Person = {
		origin = origin,
		limbs = {},
		seed = (place.X * 7.3 + place.Z * 3.1) % 10,
		yaw = 0,
		pitch = 0,
		greetedAt = -GREET_PAUSE_SECONDS,
		noddedAt = -NOD_SECONDS,
		takesAt = -TAKE_SECONDS,
		whole = true,
	}
	people[origin] = person
	local function add(part: Instance)
		if part:IsA("MeshPart") then
			local rest = origin.CFrame:ToObjectSpace(part.CFrame)
			table.insert(person.limbs, { part = part, rest = rest, pivot = rest * part.PivotOffset })
			person.whole = person.whole and part.Name ~= "Head"
		end
	end
	origin.Parent.ChildAdded:Connect(add)
	origin.Parent.ChildRemoved:Connect(function(part) -- the drawing of a ward goes when everybody has left it
		for i = #person.limbs, 1, -1 do
			if person.limbs[i].part == part then
				table.remove(person.limbs, i)
			end
		end
		person.whole = person.whole or #person.limbs == 0
	end)
	for _, part in origin.Parent:GetChildren() do
		add(part)
	end
end

-- What somebody holds moves with the body.
local function hold(held: Instance)
	for origin, person in people do
		if origin.Parent and held.Parent and origin.Parent.Name == held:GetAttribute("Holder") then
			local function add(part: Instance)
				if part:IsA("MeshPart") then
					local rest = HELD_OFFSET * (held :: BasePart).CFrame:ToObjectSpace(part.CFrame)
					table.insert(person.limbs, { part = part, rest = rest, pivot = rest })
				end
			end
			held.Parent.ChildAdded:Connect(add)
			for _, part in held.Parent:GetChildren() do
				add(part)
			end
		end
	end
end

-- A person of the town moves because something was said or handed over. `name` is the name of the placement.
function Townsfolk.gesture(name: string)
	for origin, person in people do
		if origin.Parent and origin.Parent.Name == name then
			person.greetedAt = os.clock()
			person.noddedAt = os.clock()
		end
	end
end

-- Somebody speaks with their hands full: only a nod.
function Townsfolk.nod(name: string)
	for origin, person in people do
		if origin.Parent and origin.Parent.Name == name then
			person.noddedAt = os.clock()
		end
	end
end

-- Somebody holds out a hand for what is handed over, and nods.
function Townsfolk.receive(name: string)
	for origin, person in people do
		if origin.Parent and origin.Parent.Name == name then
			person.takesAt = os.clock()
			person.noddedAt = os.clock()
		end
	end
end

-- Where the hands of this person are for somebody at `position`, or nil. Of two with the same name the nearer one counts.
function Townsfolk.handsOf(name: string, position: Vector3): Vector3?
	local hands: Vector3?, best = nil, math.huge
	for origin in people do
		if origin.Parent and origin.Parent.Name == name then
			local feet = (origin :: BasePart).Position
			local offset = (position - feet) * Vector3.new(1, 0, 1)
			local gap = (position - feet).Magnitude
			if gap < best then
				best = gap
				hands = feet + Vector3.new(0, HANDS_HEIGHT, 0) + (if offset.Magnitude > 0.1 then offset.Unit * HANDS_AHEAD else Vector3.zero)
			end
		end
	end
	return hands
end

-- The name of whoever stands closest, within `reach` studs, or nil.
function Townsfolk.nearest(position: Vector3, reach: number): string?
	local name: string?, best = nil, reach
	for origin in people do
		if origin.Parent then
			local gap = ((origin :: BasePart).Position + Vector3.new(0, 3, 0) - position).Magnitude
			if gap < best then
				name, best = origin.Parent.Name, gap
			end
		end
	end
	return name
end

-- 0 with the arm down, 1 with the hand up: `ramp` seconds to get there, and as many back.
local function lift(since: number, seconds: number, ramp: number): number
	if since < 0 or since > seconds then
		return 0
	end
	local up = math.clamp(math.min(since, seconds - since) / ramp, 0, 1)
	return up * up * (3 - 2 * up)
end

local function pose(person: Person, now: number, delta: number, avatar: Vector3?, alert: boolean, parts: { BasePart }, frames: { CFrame })
	local origin = person.origin.CFrame
	local wantedYaw, wantedPitch = 0, 0
	if avatar then
		local toAvatar = origin:PointToObjectSpace(avatar)
		local flat = Vector3.new(toAvatar.X, 0, toAvatar.Z).Magnitude
		if flat < LOOK_RANGE and flat > 0.5 and math.abs(toAvatar.Y) < 12 then
			local yaw = math.atan2(-toAvatar.X, -toAvatar.Z)
			if math.abs(yaw) < math.rad(110) then -- nobody turns the head right round
				local limit = if person.whole then BODY_YAW else HEAD_YAW
				wantedYaw = math.clamp(yaw, -limit, limit)
				wantedPitch = math.clamp(math.atan2(toAvatar.Y - EYE_HEIGHT, flat), -HEAD_PITCH, HEAD_PITCH)
				if flat < GREET_RANGE and now - person.greetedAt > GREET_PAUSE_SECONDS then
					person.greetedAt = now
				end
			end
		end
	end
	if alert then
		wantedPitch = LOOK_UP_PITCH
	end
	local ease = 1 - math.exp(-LOOK_SPEED * delta)
	person.yaw += (wantedYaw - person.yaw) * ease
	person.pitch += (wantedPitch - person.pitch) * ease

	local t = now + person.seed
	local breath = CFrame.new(0, 0.02 * math.sin(t * 1.9), 0) * CFrame.Angles(0, 0, 0.012 * math.sin(t * 1.1))
	local sinceNod = now - person.noddedAt
	local nod = if sinceNod < NOD_SECONDS then math.sin(sinceNod / NOD_SECONDS * 2 * math.pi) ^ 2 * NOD_ANGLE else 0
	local body = origin * breath
		* (if person.whole then CFrame.Angles(0, person.yaw, 0) * CFrame.Angles(person.pitch * 0.35 - nod, 0, 0) else CFrame.identity)
	for _, limb in person.limbs do
		local turn = CFrame.identity
		local name = limb.part.Name
		if name == "Head" or name == "Eyes" then
			turn = CFrame.Angles(0, person.yaw, 0) * CFrame.Angles(person.pitch - nod, 0, 0.02 * math.sin(t * 0.7))
		elseif name == "Arm" or name == "ArmR" then -- people with a trade have six limbs, like those who walk (Citizens)
			local take = lift(now - person.takesAt, TAKE_SECONDS, 0.16)
			local up = lift(now - person.greetedAt, GREET_SECONDS, 0.35) * (1 - take)
			turn = CFrame.Angles(take * TAKE_ANGLE, 0, up * math.rad(150 + 14 * math.sin(now * 11)) + 0.02 * math.sin(t * 1.9))
		elseif name == "Tail" then
			local happy = wantedYaw ~= 0
			turn = CFrame.Angles(0, (if happy then 0.6 else 0.2) * math.sin(now * (if happy then 16 else 5)), 0)
		end
		table.insert(parts, limb.part)
		table.insert(frames, body * limb.pivot * turn * limb.pivot:ToObjectSpace(limb.rest))
	end
end

function Townsfolk.start()
	CollectionService:GetInstanceAddedSignal(TAG):Connect(adopt)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(origin)
		people[origin] = nil
	end)
	for _, origin in CollectionService:GetTagged(TAG) do
		adopt(origin)
	end
	for _, held in CollectionService:GetTagged(HELD_TAG) do
		hold(held)
	end
	RunService.RenderStepped:Connect(function(delta)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		local root = LocalAvatar.getRoot()
		local avatar = if root then root.Position else nil
		local eye, now = camera.CFrame.Position, os.clock()
		local clock = GravityState.resolve(DisplayClock.now())
		local alert = clock ~= nil and clock.remaining < LOOK_UP_SECONDS
		local parts: { BasePart }, frames: { CFrame } = {}, {}
		for _, person in people do
			if (person.origin.Position - eye).Magnitude < ANIMATE_RANGE then
				pose(person, now, delta, avatar, alert, parts, frames)
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return Townsfolk
