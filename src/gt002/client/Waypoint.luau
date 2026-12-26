--!strict
-- Waypoint: a marker on the screen over the terminal to go to. It stays at the edge of the screen, with an arrow, while
-- the terminal is out of view, and says the height difference, because the way there may be up or down. It never covers a
-- button of the thumb.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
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

function Waypoint.create(gui: ScreenGui): (view: Courier.View?, buttons: { Rect }) -> ()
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

	return function(view, buttons)
		local place = if view then view.point else nil
		local camera = workspace.CurrentCamera
		if view == nil or place == nil or camera == nil then
			marker.Visible = false
			return
		end
		-- On a longer way the marker stands at the next corner and says how far the whole way is.
		local way = view.way
		local target = place
		place = if way then way.point else place
		local offset = place - view.position
		if (target - view.position).Magnitude < HIDE_WITHIN then
			marker.Visible = false
			return
		end
		marker.Visible = true
		name.Text = UptownStrings.get(view.pointKey)
		local width = math.max(NARROWEST, math.ceil(name.TextBounds.X) + NAME_ROOM)
		marker.Size = UDim2.fromOffset(width, HEIGHT)
		local vertical = if offset.Y > LEVEL_DIFFERENCE then "  ▲" elseif offset.Y < -LEVEL_DIFFERENCE then "  ▼" else ""
		distance.Text = `{math.round(if way then way.left else offset.Magnitude)} studs{vertical}`

		local size = gui.AbsoluteSize
		local margin = if not ScreenFit.isCompact(size) then MARGIN elseif size.Y > size.X then TALL_MARGIN else SMALL_MARGIN
		local centre = size / 2
		local point, visible = camera:WorldToViewportPoint(place + LIFT)
		local inset = gui.AbsolutePosition
		local at = Vector2.new(point.X, point.Y) - inset
		local side = margin.side + (width - NARROWEST) / 2
		local low = Vector2.new(side, margin.top)
		local high = size - Vector2.new(side, margin.bottom)
		local inside = visible and at.X >= low.X and at.X <= high.X and at.Y >= low.Y and at.Y <= high.Y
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
		at = ScreenFit.clearOf(at, Vector2.new(width, HEIGHT) / 2 + ARROW_ROOM, buttons)
		marker.Position = UDim2.fromOffset(math.round(at.X), math.round(at.Y))
		local reach = Vector2.new(width, HEIGHT) / 2 + Vector2.new(12, 12)
		arrow.Position = UDim2.new(0.5, direction.X * reach.X, 0.5, direction.Y * reach.Y)
		arrow.Rotation = math.deg(math.atan2(direction.Y, direction.X)) - 90
	end
end

return Waypoint
