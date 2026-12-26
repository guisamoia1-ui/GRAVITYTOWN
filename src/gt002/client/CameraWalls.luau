--!strict
-- CameraWalls: keeps the camera in the street. The houses are drawn by meshes that collide with nothing, and the
-- engine's camera ignores invisible walls, so with your back to a shop it would end up behind the shelves. The solid
-- volumes of the houses, their awnings and the pillars carry a tag; when one is between the avatar and the camera, the
-- camera stops in front of it. It only comes closer: the direction the player chose, and so the way they walk, never
-- changes.
-- The boxes are tested here with plain maths, not with a raycast, so no other system can ever hit them.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "UptownWall"
local MARGIN = 2 -- studs kept in front of a wall: shop signs and lamps stand out this far
local CLOSEST = 0.5
local RETURN_SPEED = 24 -- studs per second; coming closer is immediate, going back is not

export type Box = { cframe: CFrame, half: Vector3 }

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
	return boxes
end

-- How far from `focus` a camera that wants to be at `focus + offset` may be.
function CameraWalls.distance(focus: Vector3, offset: Vector3, boxes: { Box }): number
	local wanted = offset.Magnitude
	if wanted <= CLOSEST then
		return wanted
	end
	local nearest = wanted + MARGIN
	for _, box in boxes do
		nearest = math.min(nearest, enter(box, focus, offset.Unit, nearest) or nearest)
	end
	return math.clamp(nearest - MARGIN, CLOSEST, wanted)
end

function CameraWalls.start()
	local boxes = CameraWalls.boxes()
	local function refresh()
		boxes = CameraWalls.boxes()
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(refresh)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(refresh)
	local held = math.huge -- the distance on the last frame
	RunService:BindToRenderStep("UptownCameraWalls", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
			return
		end
		local focus = camera.Focus.Position
		local offset = camera.CFrame.Position - focus
		local wanted = offset.Magnitude
		held = math.min(CameraWalls.distance(focus, offset, boxes), held + RETURN_SPEED * deltaTime)
		if held < wanted - 1e-3 then
			camera.CFrame -= offset.Unit * (wanted - held)
		else
			held = math.huge
		end
	end)
end

return CameraWalls
