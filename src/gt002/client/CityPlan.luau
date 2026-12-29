--!strict
-- CityPlan: the map of this courier's side of the city. Every ward by district, and honestly which ones exist: a ward is OPEN only when one can
-- walk there, work there and come back. Choosing an open ward leads there, when no contract is in hand.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Courier = require(script.Parent.Courier)
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local Side = require(script.Parent.Side)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local COLUMN, GAP, CELL, HEAD = 124, 6, 44, 34
local region = Regions.of(nil)
local width = 0
local HEIGHT = 46 + HEAD + 4 * (CELL + GAP) + 34

local CityPlan = {}

local panel: Frame
local fitScale: UIScale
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

-- Returns the function that keeps the map on the screen and up to date.
function CityPlan.create(gui: ScreenGui): (fit: ScreenFit.Fit, view: Courier.View?) -> ()
	region = Regions.of(Side.get())
	local districts = Regions.districtsOf(region.id)
	width = #districts * (COLUMN + GAP) - GAP + 28
	panel = UiKit.plate(gui, "CityPlan")
	panel.BackgroundTransparency = 0.04
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(width, HEIGHT)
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

	local ids = {}
	for id in CityMap.Wards do
		table.insert(ids, id)
	end
	table.sort(ids)
	for column, district in districts do
		local x = (column - 1) * (COLUMN + GAP)
		local head = UiKit.text(panel, district, 13, true, C.gold)
		head.Position = UDim2.fromOffset(x, 46)
		head.Size = UDim2.fromOffset(COLUMN, HEAD - 8)
		head.Text = UptownStrings.get(`district.{district}`)
		local row = 0
		for _, id in ids do
			if CityMap.Wards[id].district == district then
				local cell = UiKit.button(panel, id, 12)
				cell.RichText = true
				cell.TextWrapped = true
				cell.Position = UDim2.fromOffset(x, 46 + HEAD + row * (CELL + GAP))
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
	foot.Text = UptownStrings.get("map.count", { open = tostring(open + between), all = tostring(all + betweenAll) })

	return function(fit, view)
		if not panel.Visible then
			return
		end
		fitScale.Scale = math.min(1, (fit.size.X - 16) / width, (fit.size.Y - 16) / HEIGHT)
		render(view)
	end
end

return CityPlan
