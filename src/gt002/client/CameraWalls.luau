--!strict
-- CameraWalls: keeps the camera in the street. The houses are drawn by meshes that collide with nothing, and the
-- engine's camera ignores invisible walls, so with your back to a shop it would end up behind the shelves. The solid
-- volumes of the houses, their awnings and the pillars carry a tag, and so do the floors and stairs of the wards; when one
-- is between the avatar and the camera, the camera stops in front of it. It only comes closer: the direction the player chose, and so the way they walk, never
-- changes.
-- A thin pillar between the two does not stop it, or a run along an arcade would jerk the camera at every pillar; but the
-- camera never stands inside one, where the only thing to see is the underside of its capital.
-- The boxes are tested here with plain maths, not with a raycast, so no other system can ever hit them. Only those of the
-- columns around the avatar are tested: the city may grow without costing more per frame.
-- In a narrow stair the camera can end up right behind the avatar: it fades then, cargo and all, instead of filling the
-- screen with a back. Only this client sees that.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))
local SpatialGrid = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("SpatialGrid"))

local TAG = "UptownWall"
local THIN = "UptownPillar"
local MARGIN = 2 -- studs kept in front of a wall: shop signs and lamps stand out this far
local SKIN = 0.7 -- studs around a thin pillar: its foot and its capital stand out, and the lens needs room
local CLOSEST = 0.5
local REACH = 32 -- studs around the avatar that the columns answer for; a camera farther away asks every box
local RETURN_SPEED = 24 -- studs per second; coming closer is immediate, going back is not
local GONE_STUDS, WHOLE_STUDS = 2.2, 6 -- from the camera to the avatar's head: not drawn below the first, solid above the second

export type Box = { cframe: CFrame, half: Vector3, thin: boolean? }
export type City = { all: { Box }, near: SpatialGrid.Grid<Box> }

local CameraWalls = {}

-- Where a ray enters a box, in studs, or nil. A ray that starts inside does not count.
local function enter(box: Box, origin: Vector3, direction: Vector3, length: number): number?
	local from, along = box.cframe:PointToObjectSpace(origin), box.cframe:VectorToObjectSpace(direction)
	local first, last = 0, length
	local inside = true
	for _, axis in { "X", "Y", "Z" } do
		local p, d, h = (from :: any)[axis], (along :: any)[axis], (box.half :: any)[axis]
		inside = inside and math.abs(p) <= h
		if math.abs(d) < 1e-6 then
			if math.abs(p) > h then
				return nil
			end
		else
			local a, b = (-h - p) / d, (h - p) / d
			first, last = math.max(first, math.min(a, b)), math.min(last, math.max(a, b))
			if first > last then
				return nil
			end
		end
	end
	return if inside then nil else first
end

function CameraWalls.boxes(): { Box }
	local boxes = {}
	for _, part in CollectionService:GetTagged(TAG) do
		if part:IsA("BasePart") then
			table.insert(boxes, { cframe = part.CFrame, half = part.Size / 2 })
		end
	end
	for _, part in CollectionService:GetTagged(THIN) do
		if part:IsA("BasePart") then
			table.insert(boxes, { cframe = part.CFrame, half = part.Size / 2 + Vector3.one * SKIN, thin = true })
		end
	end
	return boxes
end

local function within(box: Box, point: Vector3): boolean
	local at, half = box.cframe:PointToObjectSpace(point), box.half
	return math.abs(at.X) < half.X and math.abs(at.Y) < half.Y and math.abs(at.Z) < half.Z
end

function CameraWalls.city(boxes: { Box }): City
	return {
		all = boxes,
		near = SpatialGrid.build(boxes, function(box)
			return box.cframe.Position, SpatialGrid.halfOf(box.cframe, box.half * 2) + Vector3.one * REACH
		end),
	}
end

-- The boxes that can stand between `focus` and a camera `wanted` studs away.
function CameraWalls.around(city: City, focus: Vector3, wanted: number): { Box }
	return if wanted + MARGIN <= REACH then SpatialGrid.at(city.near, focus) else city.all
end

-- How far from `focus` a camera that wants to be at `focus + offset` may be.
function CameraWalls.distance(focus: Vector3, offset: Vector3, boxes: { Box }): number
	local wanted = offset.Magnitude
	if wanted <= CLOSEST then
		return wanted
	end
	local nearest = wanted + MARGIN
	for _, box in boxes do
		if not box.thin then
			nearest = math.min(nearest, enter(box, focus, offset.Unit, nearest) or nearest)
		end
	end
	local held = math.clamp(nearest - MARGIN, CLOSEST, wanted)
	for _, box in boxes do
		if box.thin and within(box, focus + offset.Unit * held) then
			held = math.max(CLOSEST, enter(box, focus, offset.Unit, held) or held)
		end
	end
	return held
end

-- How much of the avatar is left out when a wall holds the camera this close: 0 is solid, 1 is not drawn.
function CameraWalls.fade(distance: number): number
	return math.clamp((WHOLE_STUDS - distance) / (WHOLE_STUDS - GONE_STUDS), 0, 1)
end

local faded = 0 -- what the avatar shows now

local function fadeAvatar(amount: number)
	if amount == 0 and faded == 0 then
		return -- the engine's own rule for the first person stays in charge
	end
	faded = amount
	local root = LocalAvatar.getRoot()
	local character = root and root.Parent
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = amount
			end
		end
	end
end

function CameraWalls.start()
	local city: City? = nil
	local function forget() -- built again on the next frame, once, however many boxes arrive in this one
		city = nil
	end
	for _, tag in { TAG, THIN } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(forget)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(forget)
	end
	local held = math.huge -- the distance on the last frame
	RunService:BindToRenderStep("UptownCameraWalls", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
			fadeAvatar(0)
			return
		end
		local focus = camera.Focus.Position
		local offset = camera.CFrame.Position - focus
		local wanted = offset.Magnitude
		local known = city or CameraWalls.city(CameraWalls.boxes())
		city = known
		held = math.min(CameraWalls.distance(focus, offset, CameraWalls.around(known, focus, wanted)), held + RETURN_SPEED * deltaTime)
		if held < wanted - 1e-3 then
			camera.CFrame -= offset.Unit * (wanted - held)
			fadeAvatar(CameraWalls.fade(held))
		else
			held = math.huge
			fadeAvatar(0)
		end
	end)
end

return CameraWalls
