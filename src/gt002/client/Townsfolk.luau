--!strict
-- Townsfolk: the people of the block breathe, look at the courier who comes close and raise a hand once. Decoration
-- only: no collision of their own, no dialogue, no state. They stand in covered places, where gravity never lifts them.
--
-- The meshes come from UptownArt, beside an origin part tagged UptownFolk. A character has a Head, Eyes and an Arm with
-- their own pivots; a simple townsperson is one piece and turns a little instead.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))

local TAG = "UptownFolk"
local ANIMATE_RANGE = 120 -- studs from the camera; beyond it they stand still
local LOOK_RANGE = 16
local GREET_RANGE = 11
local GREET_SECONDS = 2.2
local GREET_PAUSE_SECONDS = 25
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
	for _, part in origin.Parent:GetChildren() do
		add(part)
	end
end

-- 0 with the arm down, 1 with the hand up.
local function lift(since: number): number
	if since < 0 or since > GREET_SECONDS then
		return 0
	end
	local up = math.clamp(math.min(since, GREET_SECONDS - since) / 0.35, 0, 1)
	return up * up * (3 - 2 * up)
end

local function pose(person: Person, now: number, delta: number, avatar: Vector3?, parts: { BasePart }, frames: { CFrame })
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
	local ease = 1 - math.exp(-LOOK_SPEED * delta)
	person.yaw += (wantedYaw - person.yaw) * ease
	person.pitch += (wantedPitch - person.pitch) * ease

	local t = now + person.seed
	local breath = CFrame.new(0, 0.02 * math.sin(t * 1.9), 0) * CFrame.Angles(0, 0, 0.012 * math.sin(t * 1.1))
	local body = origin * breath * (if person.whole then CFrame.Angles(0, person.yaw, 0) else CFrame.identity)
	for _, limb in person.limbs do
		local turn = CFrame.identity
		local name = limb.part.Name
		if name == "Head" or name == "Eyes" then
			turn = CFrame.Angles(0, person.yaw, 0) * CFrame.Angles(person.pitch, 0, 0.02 * math.sin(t * 0.7))
		elseif name == "Arm" then
			local up = lift(now - person.greetedAt)
			turn = CFrame.Angles(0, 0, up * math.rad(150 + 14 * math.sin(now * 11)) + 0.02 * math.sin(t * 1.9))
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
	RunService.RenderStepped:Connect(function(delta)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		local root = LocalAvatar.getRoot()
		local avatar = if root then root.Position else nil
		local eye, now = camera.CFrame.Position, os.clock()
		local parts: { BasePart }, frames: { CFrame } = {}, {}
		for _, person in people do
			if (person.origin.Position - eye).Magnitude < ANIMATE_RANGE then
				pose(person, now, delta, avatar, parts, frames)
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return Townsfolk
