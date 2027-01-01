--!strict
-- MiniMap: the round map in the upper right corner (board GT-B01-HUD-03): the real islands and streets round the courier
-- with north up, counters and gates, the dotted way of Wayfinder, the target in gold, beside it the level strip, because
-- the way may be up or down, and under it the name of the ward. A tap opens the large plan. It is read ten times a second
-- and laid out only when something changed.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local StreetPlan = require(GravityTown:WaitForChild("StreetPlan"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Wayfinder = require(GravityTown:WaitForChild("Wayfinder"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("WorldRegistry"))
local Courier = require(script.Parent.Courier)
local PlanView = require(script.Parent.PlanView)
local Quality = require(script.Parent.Quality)

local FEET = Vector3.new(0, 3, 0) -- from the floor to the centre of an avatar
local RADIUS = 110 -- studs from the middle to the ring
local SIGN_HEIGHT = 60 -- studs up or down: a counter further away than this belongs to another street
local PLATE = { height = 40, gap = 4, least = 150 } -- the name of the ward under the map; it needs a map this wide
local REFRESH = { LOW = 0.2, BALANCED = 0.125, HIGH = 0.1 } -- seconds
local LEVEL_SECONDS = 0.25 -- how often the floors around are looked up
local WALKED = 3 -- studs before the dots are counted again
local DOT_GAP = 9 -- studs
local MOST_DOTS = 30
local TURN_SECONDS = 9 -- this close to a flip the way of the coming phase is shown, as everywhere (Courier.luau)
local RING = 9 -- px

local MiniMap = {}

-- Replaced by the HUD: opens the large plan.
MiniMap.onTap = function() end

export type Reading = { level: number, target: number?, strip: StreetPlan.Strip, line: { Vector3 }, left: number, feet: Vector3, point: Vector3?, heading: number }

local way: Wayfinder.Way? = nil
local wayPoint: Vector3?, wayPhase = nil, ""

-- The way to a place, kept until the place or the phase changes: it is the only thing here that costs anything.
local function wayTo(point: Vector3, phase: string): Wayfinder.Way?
	if wayPoint ~= point or wayPhase ~= phase then
		wayPoint, wayPhase = point, phase
		way = Wayfinder.to(Atlas.map, point, phase)
	end
	return way
end

-- What both maps show: where the courier is, on which level, and how the way runs, as far as `reach` studs of it.
function MiniMap.read(view: Courier.View, reach: number): Reading
	local plan = PlanView.plan()
	local feet = view.position - FEET
	local level = StreetPlan.levelAt(plan, feet)
	local above, below = StreetPlan.neighbours(plan, feet.X, feet.Z, level)
	local point = view.point
	local reading: Reading = {
		level = level,
		target = nil,
		strip = StreetPlan.strip(level, if point then point.Y else nil, above, below),
		line = {},
		left = 0,
		feet = feet,
		point = point,
		heading = 0,
	}
	if point then
		reading.target = point.Y
		local now = view.situation.phase
		local phase = if view.remaining < TURN_SECONDS then (if now == "UP" then "DOWN" else "UP") else now
		local known = wayTo(point, phase)
		if known then
			reading.line, reading.left = Wayfinder.trace(Atlas.map, known, view.position, reach)
		end
	end
	return reading
end

-- The counters, the gates and the docks of the SkyLines round a place. A gate is closed while its licence is missing.
function MiniMap.signs(view: Courier.View, reach: number): { PlanView.Sign }
	local found: { PlanView.Sign } = {}
	local feet = view.position - FEET
	local function near(point: Vector3): boolean
		return math.abs(point.Y - feet.Y) < SIGN_HEIGHT and math.abs(point.X - feet.X) < reach and math.abs(point.Z - feet.Z) < reach
	end
	for id, part in Terminals.all() do
		if DeliveryConfig.Terminals[id] and near(part.Position) then
			table.insert(found, { at = part.Position, kind = "COUNTER" })
		end
	end
	local lines = WorldRegistry.getLines()
	for _, dock in if lines then lines.docks else {} do
		if near(dock.stand) then
			table.insert(found, { at = dock.stand, kind = "DOCK" })
		end
	end
	local held = view.snapshot.licenses
	for _, gate in Atlas.map.gates do
		local middle = (gate.a + gate.b) / 2
		if near(middle) then
			table.insert(found, { at = middle, kind = if gate.license and not (held and held[gate.license]) then "LOCKED" else "GATE" })
		end
	end
	return found
end

function MiniMap.heading(): number
	local root = LocalAvatar.getRoot()
	return if root then StreetPlan.heading(root.CFrame.LookVector) else 0
end

-- Returns the function that keeps the map in its square and up to date.
function MiniMap.create(gui: ScreenGui): (deltaTime: number, view: Courier.View?, area: Rect, visible: boolean) -> ()
	local button = Instance.new("TextButton")
	button.Name = "MiniMap"
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.Visible = false
	button.Parent = gui
	BrassKit.round(button)
	button.Activated:Connect(function()
		MiniMap.onTap()
	end)
	-- The engine's list of players stands exactly here and would take the taps.
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)

	local map = PlanView.new(button)
	map.root.AnchorPoint = Vector2.new(0.5, 0.5)
	map.root.Position = UDim2.fromScale(0.5, 0.5)

	-- The ring and its north, over the map.
	BrassKit.skin(button, function(layer, size, theme)
		local radius = size.X / 2
		local ring = if radius > 60 then RING else 6
		local function circle(inset: number, thickness: number, color: Color3?): Frame
			local frame = BrassKit.box(layer, inset, inset, size.X - 2 * inset, size.Y - 2 * inset, theme.line)
			frame.BackgroundTransparency = 1
			BrassKit.round(frame)
			if color then
				local stroke = Instance.new("UIStroke")
				stroke.Thickness, stroke.Color = thickness, color
				stroke.Parent = frame
			else
				BrassKit.edge(frame, theme, thickness)
			end
			return frame
		end
		circle(ring, ring, theme.line) -- the stroke lies outside its frame
		circle(ring - 1, ring - 2)
		circle(ring + 1, 1.2, theme.metalDark)
		for _, side in { 90, 180, 270 } do -- rivets
			local at = math.rad(side)
			local x, y = radius + math.sin(at) * (radius - ring / 2), radius - math.cos(at) * (radius - ring / 2)
			BrassKit.disc(layer, x, y, ring * 0.42, theme.metalDark, 2)
			BrassKit.disc(layer, x - 0.5, y - 0.5, ring * 0.26, theme.metalLight, 3)
		end
		local cap = if radius > 60 then 13 else 9
		BrassKit.disc(layer, radius, ring - 1, cap + 1, theme.line, 4)
		BrassKit.gradient(BrassKit.disc(layer, radius, ring - 1, cap, Color3.new(1, 1, 1), 5), BrassKit.metalOf(theme), 55)
		BrassKit.disc(layer, radius, ring - 1, cap - 2.5, theme.line, 6)
		local north = BrassKit.text(layer, "North", if radius > 60 then 14 else 10, theme.cream)
		north.Text = UptownStrings.get("map.north")
		north.AnchorPoint = Vector2.new(0.5, 0.5)
		north.Position, north.Size = UDim2.fromOffset(radius, ring - 1), UDim2.fromOffset(20, 18)
		north.ZIndex = 7
	end, 5)

	-- The level strip: up, here, down. Its field with the target is filled.
	local stripFrame = Instance.new("Frame")
	stripFrame.Name = "Level"
	stripFrame.BackgroundTransparency = 1
	stripFrame.AnchorPoint = Vector2.new(1, 0.5)
	stripFrame.ZIndex = 8
	stripFrame.Parent = button
	local shown: StreetPlan.Strip = { above = nil, below = nil, target = nil }
	local drawStrip = BrassKit.skin(stripFrame, function(layer, size, theme)
		local width, height = size.X, size.Y
		local small = width < 30
		BrassKit.plate(layer, 0, 0, width, height, theme.line, theme, { corner = if small then 4 else 6, thickness = if small then 1.5 else 2, plain = true })
		local edge = if small then 3 else 4
		local tall = (height - 2 * edge) / 3
		local function field(index: number, floors: number?, side: string)
			local top = edge + (index - 1) * tall
			local on = shown.target == side
			local box = BrassKit.box(layer, edge, math.round(top), width - 2 * edge, math.round(top + tall) - math.round(top), if on then theme.wine elseif index == 2 then theme.tealDeep else theme.line, 3)
			box.Name = side
			local color = if on or index == 2 then theme.cream else theme.muted:Lerp(theme.line, if floors then 0.35 else 0.65)
			if index ~= 2 then
				BrassKit.triangle(layer, math.round(width / 2), math.round(if index == 1 then top + tall * 0.27 else top + tall * 0.75), if small then 7 else 10, if index == 1 then "UP" else "DOWN", color, 4)
			end
			local label = BrassKit.text(layer, side .. "Text", if small then 10 else 13, color)
			label.Text = if floors then StreetPlan.floorName(floors) else ""
			label.Position = UDim2.fromOffset(0, math.round(top + (if index == 1 then tall * 0.46 elseif index == 2 then 0 else 0)))
			label.Size = UDim2.fromOffset(width, math.round(if index == 2 then tall else tall * 0.54))
			label.ZIndex = 4
			if index > 1 then
				BrassKit.box(layer, edge, math.round(top), width - 2 * edge, 1, theme.metal, 4)
			end
		end
		field(1, shown.above, "ABOVE")
		field(2, 0, "HERE")
		field(3, shown.below, "BELOW")
	end)

	-- Where one is, in words: the ward, and under it the district.
	local plate = Instance.new("Frame")
	plate.Name = "Place"
	plate.BackgroundTransparency = 1
	plate.AnchorPoint = Vector2.new(0.5, 0)
	plate.Visible = false
	plate.Parent = button
	BrassKit.skin(plate, function(layer, size, theme)
		BrassKit.plate(layer, 0, 0, size.X, size.Y, theme.stone, theme, { corner = 6, thickness = 1.5, plain = true })
	end)
	local wardText = BrassKit.text(plate, "Ward", 15, BrassKit.theme().cream)
	wardText.Position, wardText.Size, wardText.ZIndex = UDim2.fromOffset(6, 4), UDim2.new(1, -12, 0, 18), 4
	wardText.TextTruncate = Enum.TextTruncate.AtEnd
	local districtText = BrassKit.text(plate, "District", 12, BrassKit.theme().muted, true)
	districtText.Position, districtText.Size, districtText.ZIndex = UDim2.fromOffset(6, 21), UDim2.new(1, -12, 0, 14), 4
	BrassKit.onTheme(function(theme)
		wardText.TextColor3, districtText.TextColor3 = theme.cream, theme.muted
	end)
	local named: string? = nil

	local since, levelSince = math.huge, math.huge
	local reading: Reading? = nil
	local countedAt: Vector3?, countedPoint, countedWay = nil, nil :: Vector3?, nil :: Wayfinder.Way?
	local placed = Rect.new()

	return function(deltaTime, view, area, visible)
		button.Visible = visible and view ~= nil
		if view == nil or not visible then
			return
		end
		since += deltaTime
		levelSince += deltaTime
		if area.Min ~= placed.Min or area.Max ~= placed.Max then
			placed = area
			button.Position, button.Size = UDim2.fromOffset(area.Min.X, area.Min.Y), UDim2.fromOffset(area.Width, area.Height)
			local small = area.Width < 120
			stripFrame.Position = UDim2.new(1, if small then 14 else 18, 0.5, 0)
			stripFrame.Size = UDim2.fromOffset(if small then 28 else 38, math.round(area.Height * (if small then 0.7 else 0.62)))
			local inner = area.Width - 2 * (if small then 5 else RING - 1)
			map:resize(Vector2.new(inner, inner), inner / 2 / RADIUS, true)
			plate.Position = UDim2.new(0.5, 0, 1, PLATE.gap)
			plate.Size = UDim2.fromOffset(math.floor(area.Width * 0.94), PLATE.height)
			since = math.huge
		end
		if since < REFRESH[Quality.getLevel()] then
			return
		end
		since = 0
		local feet = view.position - FEET
		local old = reading
		if old == nil or levelSince >= LEVEL_SECONDS or old.point ~= view.point then
			levelSince = 0
			local new = MiniMap.read(view, RADIUS * 1.6)
			reading = new
			local strip = new.strip
			if strip.above ~= shown.above or strip.below ~= shown.below or strip.target ~= shown.target then
				shown = strip
				drawStrip()
			end
			if countedAt == nil or (feet - countedAt).Magnitude > WALKED or countedPoint ~= new.point or countedWay ~= way then
				countedAt, countedPoint, countedWay = feet, new.point, way
				map:route(StreetPlan.dots(new.line, new.left, DOT_GAP, RADIUS + 10, if Quality.getLevel() == "LOW" then MOST_DOTS // 2 else MOST_DOTS))
			end
			map:mark(new.point)
			map:signs(MiniMap.signs(view, RADIUS))
			local ward = view.situation.ward
			-- On a square its own name, and the ward under it; between the squares the ward and its district.
			local square = ExplorationRules.placeAt(feet)
			local name = if square then square.id else ward
			if ward and name ~= named then
				named = name
				wardText.Text = string.upper(UptownStrings.get(if square then `ex.{square.id}` else `ward.{ward}`))
				districtText.Text = UptownStrings.get(if square then `ward.{ward}` else `district.{CityMap.Wards[ward].district}`)
			end
			plate.Visible = named ~= nil and area.Width >= PLATE.least
		end
		map:look(feet, (reading :: Reading).level)
		map:me(feet, MiniMap.heading())
	end
end

return MiniMap
