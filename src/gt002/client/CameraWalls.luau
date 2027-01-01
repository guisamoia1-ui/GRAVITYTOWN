--!strict
-- CameraWalls: keeps the camera in the street. The houses are drawn by meshes that collide with nothing, and the
-- engine's camera ignores invisible walls, so with your back to a shop it would end up behind the shelves. The solid
-- volumes of the houses, their awnings and the pillars carry a tag, and so do the floors and stairs of the wards; when one
-- is between the avatar and the camera, the camera stops in front of it. It only comes closer: the direction the player chose, and so the way they walk, never
-- changes.
-- A thin pillar between the two does not stop it, or a run along an arcade would jerk the camera at every pillar; but the
-- camera never stands inside one, where the only thing to see is the underside of its capital. And where one stays in the way
-- because the avatar has stopped behind it, the camera slides past it, slowly, and back again. Right behind one there is no
-- room for that: their outline is drawn through the stone, and the camera stays where it is.
-- The boxes are tested here with plain maths, not with a raycast, so no other system can ever hit them. Only those of the
-- columns around the avatar are tested: the city may grow without costing more per frame.
-- In a narrow stair the camera can end up right behind the avatar: it fades then, cargo and all, instead of filling the
-- screen with a back. Only this client sees that.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FightView = require(script.Parent.FightView)
local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))
local SpatialGrid = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("SpatialGrid"))

local TAG = "UptownWall"
local THIN = "UptownPillar"
local MARGIN = 2 -- studs kept in front of a wall: shop signs and lamps stand out this far
local SKIN = 0.7 -- studs around a thin pillar: its foot and its capital stand out, and the lens needs room
local CLOSEST = 0.5
local REACH = 32 -- studs around the avatar that the columns answer for; a camera farther away asks every box
local RETURN_SPEED = 24 -- studs per second; coming closer is immediate, going back is not
local PATIENCE = 0.6 -- seconds a pillar may hide the avatar
local PAST_SPEED = 16 -- studs per second on the way past it
local PILLAR_NEAR = 6.5 -- a pillar closer to the avatar than this stays in the way: the camera would end up in their neck
local OUTLINE_AFTER, OUTLINE_SPEED = 0.35, 5 -- seconds behind a pillar, and how fast the outline comes and goes
local GONE_STUDS, WHOLE_STUDS = 2.2, 6 -- from the camera to the avatar's head: not drawn below the first, solid above the second

local CEILING_STUDS = 14 -- a ceiling higher over the head than this is in nobody's way
local GRAZE = 0.35 -- studs from the side of a pillar: a line that only brushes it still shows most of the avatar

-- `core`: of a thin pillar the part that hides somebody, without the spare room around it
export type Box = { cframe: CFrame, half: Vector3, thin: boolean?, core: Box? }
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
			local core = { cframe = part.CFrame, half = (part.Size / 2 - Vector3.one * GRAZE):Max(Vector3.one * 0.1) }
			table.insert(boxes, { cframe = part.CFrame, half = part.Size / 2 + Vector3.one * SKIN, thin = true, core = core })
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

-- How far over this point the next ceiling is, or nil where there is none within `most` studs.
function CameraWalls.gap(focus: Vector3, boxes: { Box }, most: number): number?
	local nearest: number? = nil
	for _, box in boxes do
		if not box.thin then
			nearest = enter(box, focus, Vector3.yAxis, nearest or most) or nearest
		end
	end
	return nearest
end

-- How far from `focus` the nearest pillar stands that hides it from the camera, or nil where none does.
local function pillar(focus: Vector3, offset: Vector3, boxes: { Box }, core: boolean?): number?
	local wanted = offset.Magnitude
	if wanted < 1e-3 then
		return nil
	end
	local nearest = wanted
	for _, box in boxes do
		if box.thin then
			nearest = math.min(nearest, enter(if core then box.core or box else box, focus, offset.Unit, nearest) or nearest)
		end
	end
	return if nearest < wanted then nearest else nil
end

-- How far from `focus` the camera gets past the pillars that hide it, or nil where none does or the nearest is too close.
function CameraWalls.past(focus: Vector3, offset: Vector3, boxes: { Box }): number?
	local nearest = pillar(focus, offset, boxes)
	return if nearest and nearest >= PILLAR_NEAR then nearest - 0.3 else nil
end

-- Whether a pillar that is too close for the camera to come past it stands right before them; one that only brushes them does not
-- count.
function CameraWalls.covered(focus: Vector3, offset: Vector3, boxes: { Box }): boolean
	local nearest = pillar(focus, offset, boxes, true)
	return nearest ~= nil and nearest < PILLAR_NEAR
end

-- How many studs the camera is drawn in, one frame later. `hidden`: seconds since a pillar has been in the way.
function CameraWalls.slide(drawn: number, hidden: number, target: number, deltaTime: number): number
	local wish = if hidden > PATIENCE then target else 0
	return if wish > drawn then math.min(wish, drawn + PAST_SPEED * deltaTime) else math.max(wish, drawn - PAST_SPEED * deltaTime)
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

local outline: Highlight? = nil
local outlined = 0 -- how much of it is drawn

-- The own avatar, seen through the pillar that covers it: a quiet shape, and only for the one who stands there.
local function drawOutline(wish: number, deltaTime: number)
	if wish == 0 and outlined == 0 then
		return
	end
	outlined += math.clamp(wish - outlined, -OUTLINE_SPEED * deltaTime, OUTLINE_SPEED * deltaTime)
	local root = LocalAvatar.getRoot()
	local shape = outline
	if shape == nil then
		shape = Instance.new("Highlight")
		shape.Name = "BehindPillar"
		shape.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		shape.FillColor = Color3.fromRGB(20, 70, 76)
		shape.OutlineColor = Color3.fromRGB(244, 232, 205)
		shape.Parent = workspace
		outline = shape
	end
	shape.Adornee = if root then root.Parent else nil
	shape.Enabled = outlined > 0
	shape.FillTransparency = 1 - 0.55 * outlined
	shape.OutlineTransparency = 1 - 0.85 * outlined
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
	local hidden, drawn = 0, 0 -- behind a pillar: for how long, and how far in the camera has come because of it
	local covered = 0 -- right behind one: for how long
	RunService:BindToRenderStep("UptownCameraWalls", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
			fadeAvatar(0)
			covered = 0
			drawOutline(0, deltaTime)
			return
		end
		local focus = camera.Focus.Position
		local offset = camera.CFrame.Position - focus
		local wanted = offset.Magnitude
		local aside = FightView.step(camera.CFrame, wanted, deltaTime)
		if aside ~= Vector3.zero then
			camera.CFrame += aside
			focus += aside
		end
		local known = city or CameraWalls.city(CameraWalls.boxes())
		city = known
		local near = CameraWalls.around(known, focus, wanted)
		local head, root = focus, LocalAvatar.getRoot()
		local lower = FightView.lower(if root and root.CFrame.UpVector.Y < -0.5 then CameraWalls.gap(focus, near, CEILING_STUDS) else nil, offset.Y, deltaTime)
		if lower > 0 then
			camera.CFrame -= Vector3.yAxis * lower
			focus -= Vector3.yAxis * lower
		end
		local past = CameraWalls.past(focus, offset, near)
		hidden = if past then hidden + deltaTime else 0
		drawn = CameraWalls.slide(drawn, hidden, if past then wanted - past else 0, deltaTime)
		covered = if CameraWalls.covered(focus, offset, near) then covered + deltaTime else 0
		drawOutline(if covered > OUTLINE_AFTER then 1 else 0, deltaTime)
		held = math.min(CameraWalls.distance(focus, offset, near), held + RETURN_SPEED * deltaTime, math.max(CLOSEST, wanted - drawn))
		if held < wanted - 1e-3 then
			camera.CFrame -= offset.Unit * (wanted - held)
			fadeAvatar(CameraWalls.fade(math.min(held, (camera.CFrame.Position - head).Magnitude)))
		else
			held = math.huge
			fadeAvatar(if lower > 0 then CameraWalls.fade((camera.CFrame.Position - head).Magnitude) else 0)
		end
	end)
end

return CameraWalls
