--!strict
-- CityPlan: the large plan. On one side the streets round the courier, drawn from the same pieces as the round map, with the
-- way and the target; on the other every ward of this side of the city by district, and honestly which ones exist: a ward is
-- OPEN only when one can walk there, work there and come back. Choosing an open ward leads there, when no contract is in hand.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local StreetPlan = require(GravityTown:WaitForChild("StreetPlan"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local Courier = require(script.Parent.Courier)
local MiniMap = require(script.Parent.MiniMap)
local PlanView = require(script.Parent.PlanView)
local Side = require(script.Parent.Side)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local COLUMN, GAP, CELL, HEAD = 124, 6, 44, 34
local region = Regions.of(nil)
local TOP = 46
local LIST_HEIGHT = HEAD + 4 * (CELL + GAP)
local FOOT = 34
local BESIDE = 330 -- width of the streets beside the wards
local ABOVE = 300 -- and their height over them, on a screen held upright
local CAPTION = 38 -- the two lines under the streets
local ZOOMS = { 0.42, 0.75, 1.3 } -- px for a stud
local REFRESH = 0.12 -- seconds
local DOT_PIXELS, MOST_DOTS = 9, 90

local CityPlan = {}

local panel: Frame
local fitScale: UIScale
local zoom = 2
local cells: { [string]: TextButton } = {}

function CityPlan.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

function CityPlan.close()
	panel.Visible = false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

function CityPlan.toggle()
	if CityPlan.isOpen() then
		CityPlan.close()
		return
	end
	panel.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = cells[region.home]
	end
end

local function choose(wardId: string)
	if CityMap.isOpen(wardId) then
		Courier.setLead(if Courier.getLead() == wardId then nil else wardId)
		CityPlan.close()
	end
end

local function render(view: Courier.View?)
	local here, lead = if view then view.situation.ward else nil, Courier.getLead()
	for id, cell in cells do
		local open = CityMap.isOpen(id)
		local state = if id == here then "map.here" elseif open then "map.open" else "map.closed"
		cell.Text = `{UptownStrings.get(`ward.{id}`)}\n<font size="10">{if open then "■ " else "□ "}{UptownStrings.get(state)}</font>`
		cell.BackgroundColor3 = if id == here then C.copper elseif id == lead then C.gold elseif open then C.green else C.disabled
		cell.TextColor3 = if open then C.cream else C.muted
		cell.AutoButtonColor = open
	end
end

-- "L+3 · 3 up": the floor of the strip, and in words which way that is.
local function floorText(floors: number): string
	local words = if floors > 0
		then UptownStrings.get("map.level.up", { floors = tostring(floors) })
		elseif floors < 0 then UptownStrings.get("map.level.down", { floors = tostring(-floors) })
		else UptownStrings.get("map.level.here")
	return `{StreetPlan.floorName(floors)} · {words}`
end

-- Returns the function that keeps the map on the screen and up to date.
function CityPlan.create(gui: ScreenGui): (fit: ScreenFit.Fit, view: Courier.View?) -> ()
	region = Regions.of(Side.get())
	local districts = Regions.districtsOf(region.id)
	local listWidth = #districts * (COLUMN + GAP) - GAP
	panel = UiKit.plate(gui, "CityPlan")
	panel.BackgroundTransparency = 0.04
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Active = true
	panel.Visible = false
	panel.ZIndex = 6
	UiKit.pad(panel, 14, 10)
	fitScale = Instance.new("UIScale")
	fitScale.Parent = panel

	local title = UiKit.text(panel, "Title", 20, true, C.gold)
	title.Size = UDim2.new(1, -120, 0, 32)
	title.Text = UptownStrings.get("map.title")
	local close = UiKit.button(panel, "Close", 13)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromScale(1, 0)
	close.Size = UDim2.fromOffset(104, 38)
	close.Text = UptownStrings.get("menu.close")
	close.Activated:Connect(CityPlan.close)

	-- The streets
	local window = Instance.new("Frame")
	window.Name = "Streets"
	window.BackgroundTransparency = 1
	window.Parent = panel
	UiKit.round(window, 4)
	UiKit.frame(window, 2.5)
	local map = PlanView.new(window)
	local function zoomButton(name: string, text: string, step: number, right: number)
		local button = UiKit.button(window, name, 20)
		button.AnchorPoint = Vector2.new(1, 1)
		button.Position = UDim2.new(1, -right, 1, -6)
		button.Size = UDim2.fromOffset(40, 40)
		button.Text = text
		button.ZIndex = 3
		button.Activated:Connect(function()
			zoom = math.clamp(zoom + step, 1, #ZOOMS)
		end)
	end
	zoomButton("ZoomOut", "−", -1, 52)
	zoomButton("ZoomIn", "+", 1, 6)
	local me = UiKit.text(panel, "Me", 13, true)
	local goal = UiKit.text(panel, "Goal", 13, true, C.gold)
	me.TextTruncate, goal.TextTruncate = Enum.TextTruncate.AtEnd, Enum.TextTruncate.AtEnd
	me.TextWrapped, goal.TextWrapped = false, false

	-- The wards
	local list = Instance.new("Frame")
	list.Name = "Wards"
	list.BackgroundTransparency = 1
	list.Size = UDim2.fromOffset(listWidth, LIST_HEIGHT)
	list.Parent = panel
	local ids = {}
	for id in CityMap.Wards do
		table.insert(ids, id)
	end
	table.sort(ids)
	for column, district in districts do
		local x = (column - 1) * (COLUMN + GAP)
		local head = UiKit.text(list, district, 13, true, C.gold)
		head.Position = UDim2.fromOffset(x, 0)
		head.Size = UDim2.fromOffset(COLUMN, HEAD - 8)
		head.Text = UptownStrings.get(`district.{district}`)
		local row = 0
		for _, id in ids do
			if CityMap.Wards[id].district == district then
				local cell = UiKit.button(list, id, 12)
				cell.RichText = true
				cell.TextWrapped = true
				cell.Position = UDim2.fromOffset(x, HEAD + row * (CELL + GAP))
				cell.Size = UDim2.fromOffset(COLUMN, CELL)
				cell.Activated:Connect(function()
					choose(id)
				end)
				cells[id] = cell
				row += 1
			end
		end
	end
	local open, all = CityMap.countOpen(region.id)
	local between, betweenAll = CityMap.countOpen(Regions.NEUTRAL)
	local foot = UiKit.text(panel, "Foot", 12, false, C.muted)
	foot.AnchorPoint = Vector2.new(0, 1)
	foot.Position = UDim2.fromScale(0, 1)
	foot.Size = UDim2.new(1, 0, 0, 20)

	local upright: boolean? = nil -- how it is laid out now
	local size, streets = Vector2.zero, Vector2.zero
	local function lay(portrait: boolean)
		if upright == portrait then
			return
		end
		upright = portrait
		if portrait then
			streets = Vector2.new(listWidth, ABOVE)
			size = Vector2.new(listWidth + 28, TOP + ABOVE + CAPTION + 6 + LIST_HEIGHT + FOOT)
			list.Position = UDim2.fromOffset(0, TOP + ABOVE + CAPTION + 6)
		else
			streets = Vector2.new(BESIDE, LIST_HEIGHT - CAPTION)
			size = Vector2.new(BESIDE + 14 + listWidth + 28, TOP + LIST_HEIGHT + FOOT)
			list.Position = UDim2.fromOffset(BESIDE + 14, TOP)
		end
		panel.Size = UDim2.fromOffset(size.X, size.Y)
		window.Position, window.Size = UDim2.fromOffset(0, TOP), UDim2.fromOffset(streets.X, streets.Y)
		me.Position, me.Size = UDim2.fromOffset(0, TOP + streets.Y + 4), UDim2.fromOffset(streets.X, 17)
		goal.Position, goal.Size = UDim2.fromOffset(0, TOP + streets.Y + 21), UDim2.fromOffset(streets.X, 17)
	end
	lay(false)

	local readAt = 0
	return function(fit, view)
		if not panel.Visible then
			readAt = 0
			return
		end
		lay(fit.portrait)
		fitScale.Scale = math.min(1, (fit.size.X - 16) / size.X, (fit.size.Y - 16) / size.Y)
		render(view)
		if view == nil or os.clock() - readAt < REFRESH then
			return
		end
		readAt = os.clock()
		local scale = ZOOMS[zoom]
		local reach = streets.Magnitude / 2 / scale
		local reading = MiniMap.read(view, reach * 1.5)
		map:resize(streets, scale, false)
		map:look(reading.feet, reading.level)
		map:me(reading.feet, MiniMap.heading())
		map:mark(reading.point)
		map:signs(MiniMap.signs(view, reach))
		map:route(StreetPlan.dots(reading.line, reading.left, DOT_PIXELS / scale, reach, MOST_DOTS))
		local ward = view.situation.ward
		foot.Text = UptownStrings.get("map.count", { open = tostring(open + between), all = tostring(all + betweenAll) })
		me.Text = if ward then UptownStrings.get("map.me", { ward = UptownStrings.get(`ward.{ward}`), level = StreetPlan.floorName(0) }) else ""
		goal.Text = if reading.target
			then UptownStrings.get("map.goal", { place = UptownStrings.get(view.pointKey), level = floorText(StreetPlan.floors(reading.level, reading.target)) })
			else ""
	end
end

return CityPlan
