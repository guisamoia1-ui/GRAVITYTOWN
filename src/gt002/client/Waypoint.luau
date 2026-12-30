--!strict
-- Waypoint: the way to go, on the screen. Usually only a small brass arrow at the edge while the next corner is out of view:
-- the round map says the rest. With Assist Mode it is a marker over the corner with the name of the place, the studs along the
-- way and the height, because the way may be up or down. It never covers a button of the thumb or the map.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local Assist = require(script.Parent.Assist)
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local LIFT = Vector3.new(0, 6.5, 0) -- above the counter
local HIDE_WITHIN = 7
local LEVEL_DIFFERENCE = 10
local MARGIN = { side = 80, top = 150, bottom = 170 } -- clear of the clock and of the thumbs
local SMALL_MARGIN = { side = 66, top = 116, bottom = 92 } -- landscape phone
local TALL_MARGIN = { side = 66, top = 200, bottom = 190 } -- portrait phone

local Waypoint = {}

local HEIGHT, NARROWEST = 40, 112 -- of the plate: a long name makes it wider
local NAME_ROOM = 20 -- left and right of the name together
local ARROW_ROOM = Vector2.new(18, 20) -- around the plate
local EDGE = 30 -- side of the arrow at the edge

function Waypoint.create(gui: ScreenGui): (view: Courier.View?, buttons: { Rect }, map: Rect?) -> ()
	local marker = UiKit.plate(gui, "Waypoint")
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Size = UDim2.fromOffset(NARROWEST, HEIGHT)
	marker.Visible = false
	local name = UiKit.text(marker, "Name", 14, true)
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.Position = UDim2.fromOffset(0, 3)
	name.TextWrapped = false
	local distance = UiKit.text(marker, "Distance", 12, false, UiKit.Colors.gold)
	distance.TextXAlignment = Enum.TextXAlignment.Center
	distance.Position = UDim2.fromOffset(0, 20)
	local arrow = UiKit.text(marker, "Arrow", 20, true, UiKit.Colors.copper)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Size = UDim2.fromOffset(24, 24)
	arrow.TextXAlignment = Enum.TextXAlignment.Center
	arrow.TextWrapped = false
	arrow.Text = "▼"

	local edge = Instance.new("Frame")
	edge.Name = "EdgeArrow"
	edge.AnchorPoint = Vector2.new(0.5, 0.5)
	edge.Size = UDim2.fromOffset(EDGE, EDGE)
	edge.BackgroundTransparency = 1
	edge.Visible = false
	edge.Parent = gui
	BrassKit.skin(edge, function(layer, size, theme)
		local middle = size.X / 2
		BrassKit.disc(layer, middle, middle, middle, theme.line)
		BrassKit.gradient(BrassKit.disc(layer, middle, middle, middle - 1, Color3.new(1, 1, 1), 2), BrassKit.metalOf(theme), 55)
		BrassKit.disc(layer, middle, middle, middle - 3.5, theme.wine, 3)
		for _, side in { -1, 1 } do -- points up; the frame turns
			BrassKit.round(BrassKit.bar(layer, middle + side * 3.2, middle, 4, 13, -side * 38, theme.cream, 4), 1)
		end
	end)

	return function(view, buttons, map)
		local place = if view then view.point else nil
		local camera = workspace.CurrentCamera
		if view == nil or place == nil or camera == nil then
			marker.Visible, edge.Visible = false, false
			return
		end
		-- On a longer way the marker stands at the next corner and says how far the whole way is.
		local way = view.way
		local target = place
		place = if way then way.point else place
		local offset = place - view.position
		if (target - view.position).Magnitude < HIDE_WITHIN then
			marker.Visible, edge.Visible = false, false
			return
		end
		local full = Assist.isOn() or view.trial ~= nil -- a first way through a city is shown in full
		local width, height = EDGE, EDGE
		if full then
			name.Text = UptownStrings.get(view.pointKey)
			local large = not ScreenFit.isCompact(gui.AbsoluteSize)
			name.TextSize, distance.TextSize = if large then 17 else 14, if large then 15 else 12
			name.Size, distance.Size = UDim2.new(1, 0, 0, name.TextSize + 4), UDim2.new(1, 0, 0, distance.TextSize + 4)
			distance.Position = UDim2.fromOffset(0, name.TextSize + 6)
			local HEIGHT = if large then HEIGHT + 6 else HEIGHT
			width, height = math.max(NARROWEST, math.ceil(name.TextBounds.X) + NAME_ROOM), HEIGHT
			marker.Size = UDim2.fromOffset(width, height)
			local vertical = if offset.Y > LEVEL_DIFFERENCE then "  ▲" elseif offset.Y < -LEVEL_DIFFERENCE then "  ▼" else ""
			distance.Text = `{math.round(if way then way.left else offset.Magnitude)} studs{vertical}`
		end

		local size = gui.AbsoluteSize
		local margin = if not ScreenFit.isCompact(size) then MARGIN elseif size.Y > size.X then TALL_MARGIN else SMALL_MARGIN
		local centre = size / 2
		local point, visible = camera:WorldToViewportPoint(place + LIFT)
		local inset = gui.AbsolutePosition
		local at = Vector2.new(point.X, point.Y) - inset
		local side = math.max(margin.side + (width - NARROWEST) / 2, 30)
		local low = Vector2.new(side, margin.top)
		local high = size - Vector2.new(side, margin.bottom)
		local inside = visible and at.X >= low.X and at.X <= high.X and at.Y >= low.Y and at.Y <= high.Y
		marker.Visible = full
		-- Only what is really out of view needs an arrow; what is beside the margins can be seen.
		edge.Visible = not full and not (visible and at.X >= 0 and at.X <= size.X and at.Y >= 0 and at.Y <= size.Y)
		if not full and not edge.Visible then
			return
		end
		local direction = Vector2.new(0, 1)
		if not inside then
			direction = at - centre
			if point.Z < 0 then
				direction = -direction -- behind the camera the projection is mirrored
			end
			direction = if direction.Magnitude > 1 then direction.Unit else Vector2.new(0, 1)
			local room = (high - low) / 2
			local middle = (high + low) / 2
			local scale = math.min(
				if math.abs(direction.X) > 1e-3 then room.X / math.abs(direction.X) else math.huge,
				if math.abs(direction.Y) > 1e-3 then room.Y / math.abs(direction.Y) else math.huge
			)
			at = middle + direction * scale
		end
		local half = Vector2.new(width, height) / 2 + (if full then ARROW_ROOM else Vector2.zero)
		at = ScreenFit.clearOf(at, half, buttons)
		if map and at.X + half.X > map.Min.X - ScreenFit.GAP and at.Y - half.Y < map.Max.Y + ScreenFit.GAP then
			at = Vector2.new(map.Min.X - ScreenFit.GAP - half.X, at.Y)
		end
		local turn = math.deg(math.atan2(direction.Y, direction.X))
		if not full then
			edge.Position = UDim2.fromOffset(math.round(at.X), math.round(at.Y))
			edge.Rotation = turn + 90
			return
		end
		marker.Position = UDim2.fromOffset(math.round(at.X), math.round(at.Y))
		local reach = Vector2.new(width, height) / 2 + Vector2.new(12, 12)
		arrow.Position = UDim2.new(0.5, direction.X * reach.X, 0.5, direction.Y * reach.Y)
		arrow.Rotation = turn - 90
	end
end

return Waypoint
