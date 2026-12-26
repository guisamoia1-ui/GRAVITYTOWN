--!strict
-- ContractBoard: the menu of a counter. Contracts on offer, the active contract with its cancel button, and equipment.
-- It only sends requests; what a row says always comes from the last state of the server.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Objective = require(GravityTown:WaitForChild("Objective"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local WIDTH, OFFSET_Y = 460, 33 -- the clock above stays in view
local ROW, GAP, FRAME = 74, 8, 66
local SURE_SECONDS = 3
local VISIBLE_ROWS = 4 -- a longer board scrolls, so its buttons stay big enough for a thumb

type Row = {
	frame: Frame,
	button: TextButton,
	press: () -> (),
	refresh: (view: Courier.View) -> (),
}

-- The height of the longest board there is, before it is scaled to the screen.
local mostRows = 1
for _, terminal in DeliveryConfig.Terminals do
	mostRows = math.clamp(#terminal.offers + #terminal.shop, mostRows, VISIBLE_ROWS)
end

local ContractBoard = { WIDTH = WIDTH, OFFSET_Y = OFFSET_Y, TALLEST = FRAME + mostRows * ROW + (mostRows - 1) * GAP }

local panel: Frame
local title: TextLabel
local list: ScrollingFrame
local rows: { Row } = {}
local edges: { [string]: UIStroke } = {} -- of the contracts on offer, by template
local openTerminal: string? = nil

local function setButton(button: TextButton, text: string, enabled: boolean, color: Color3?)
	button.Text = text
	button.Active = enabled
	button.AutoButtonColor = enabled
	button.Selectable = enabled
	button.BackgroundColor3 = if enabled then color or C.green else C.disabled
	button.TextColor3 = if enabled then C.cream else C.muted
end

local function newRow(order: number, name: string, about: string, value: string): (Frame, TextButton)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.Size = UDim2.new(1, 0, 0, ROW)
	frame.BackgroundColor3 = C.plateLight
	frame.BackgroundTransparency = 0.45
	frame.BorderSizePixel = 0
	UiKit.round(frame, 8)
	local heading = UiKit.text(frame, "Heading", 17, true)
	heading.Position = UDim2.fromOffset(12, 7)
	heading.Size = UDim2.new(1, -164, 0, 20)
	heading.Text = name
	local detail = UiKit.text(frame, "About", 13, false, C.muted)
	detail.Position = UDim2.fromOffset(12, 28)
	detail.Size = UDim2.new(1, -164, 0, 18)
	detail.Text = about
	local price = UiKit.text(frame, "Value", 14, true, C.gold)
	price.Position = UDim2.fromOffset(12, 48)
	price.Size = UDim2.new(1, -164, 0, 18)
	price.Text = value
	local button = UiKit.button(frame, "Button", 14)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -10, 0.5, 0)
	button.Size = UDim2.fromOffset(134, 60) -- 44 px on a phone 360 px high
	frame.Parent = list
	return frame, button
end

local function addRow(frame: Frame, button: TextButton, press: () -> (), refresh: (Courier.View) -> ())
	button.Activated:Connect(press)
	table.insert(rows, { frame = frame, button = button, press = press, refresh = refresh })
end

local function hint(index: number): string
	return if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then `[{index}]  ` else ""
end

local function addContract(index: number, templateId: string)
	local template = DeliveryConfig.Templates[templateId]
	local reward = UptownStrings.get("reward", { credits = tostring(template.credits), reputation = tostring(template.reputation) })
	local frame, button = newRow(index, UptownStrings.get(`contract.{templateId}`), UptownStrings.get(`contract.{templateId}.about`), reward)
	local edge = Instance.new("UIStroke")
	edge.Color = C.gold
	edge.Thickness = 2
	edge.Enabled = false
	edge.Parent = frame
	edges[templateId] = edge
	addRow(frame, button, function()
		if button.Active then
			Courier.request("ACCEPT", templateId)
		end
	end, function(view)
		local state = Objective.offerState(view.snapshot, templateId, view.situation.phaseId)
		if state == "OPEN" then
			setButton(button, hint(index) .. UptownStrings.get("menu.accept"), true)
		elseif state == "NEEDS_LICENSE" then
			setButton(button, UptownStrings.get("menu.license"), false)
		elseif state == "NOT_YET" then
			setButton(button, UptownStrings.get("menu.not_yet"), false)
		else
			setButton(button, UptownStrings.get("menu.busy"), false)
		end
	end)
end

-- The contract in hand can be cancelled here. The first press only asks.
local function addActive(index: number, contractId: string, templateId: string)
	local frame, button = newRow(0, UptownStrings.get(`contract.{templateId}`), UptownStrings.get(`contract.{templateId}.about`), UptownStrings.get("menu.active"))
	local askedAt = -math.huge
	addRow(frame, button, function()
		if os.clock() - askedAt < SURE_SECONDS then
			Courier.request("CANCEL", contractId)
		else
			askedAt = os.clock()
		end
	end, function()
		local sure = os.clock() - askedAt < SURE_SECONDS
		setButton(button, hint(index) .. UptownStrings.get(if sure then "menu.cancel.sure" else "menu.cancel"), true, C.red)
	end)
end

local function addUpgrade(index: number, upgradeId: string)
	local upgrade = DeliveryConfig.Upgrades[upgradeId]
	local price = UptownStrings.get("wallet.credits", { credits = tostring(upgrade.price) })
	local frame, button = newRow(50 + index, UptownStrings.get(`upgrade.{upgradeId}`), UptownStrings.get(`upgrade.{upgradeId}.about`), price)
	addRow(frame, button, function()
		if button.Active then
			Courier.request("BUY", upgradeId)
		end
	end, function(view)
		local missing = upgrade.price - view.snapshot.credits
		if view.snapshot.upgrades[upgradeId] then
			setButton(button, UptownStrings.get("menu.owned"), false)
		elseif missing > 0 then
			setButton(button, UptownStrings.get("menu.short", { missing = tostring(missing) }), false)
		else
			setButton(button, hint(index) .. UptownStrings.get("menu.buy", { price = tostring(upgrade.price) }), true, C.copper)
		end
	end)
end

local shownFor = ""

local function fill(view: Courier.View, terminalId: string)
	local contract = view.snapshot.contract
	local key = `{terminalId}/{if contract then contract.id else ""}`
	if key == shownFor then
		return
	end
	shownFor = key
	for _, row in rows do
		row.frame:Destroy()
	end
	table.clear(rows)
	table.clear(edges)
	local terminal = DeliveryConfig.Terminals[terminalId]
	if contract then
		addActive(1, contract.id, contract.templateId)
	else
		-- The work of the block, the shop, and then the work that needs a licence, however many wards add to it.
		for _, templateId in terminal.offers do
			if DeliveryConfig.Templates[templateId].license == nil then
				addContract(#rows + 1, templateId)
			end
		end
	end
	for _, upgradeId in terminal.shop do
		addUpgrade(#rows + 1, upgradeId)
	end
	for _, templateId in if contract then {} else terminal.offers do
		if DeliveryConfig.Templates[templateId].license then
			addContract(#rows + 1, templateId)
		end
	end
	local shown = math.min(#rows, VISIBLE_ROWS)
	list.Size = UDim2.new(1, 0, 0, shown * ROW + (shown - 1) * GAP + 4)
	list.ScrollBarThickness = if #rows > shown then 6 else 0
	list.CanvasPosition = Vector2.zero
	title.Text = UptownStrings.get("menu.title", { terminal = UptownStrings.get(`terminal.{terminalId}`) })
end

function ContractBoard.isOpen(): boolean
	return openTerminal ~= nil
end

function ContractBoard.open(terminalId: string)
	openTerminal = terminalId
	shownFor = ""
end

function ContractBoard.close()
	openTerminal = nil
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

-- Presses a row by its number, as the number keys do.
function ContractBoard.press(index: number)
	local row = rows[index]
	if openTerminal and row then
		row.press()
	end
end

-- Closes by itself when the courier leaves the counter.
function ContractBoard.update(view: Courier.View?)
	if openTerminal and (view == nil or view.situation.terminalId ~= openTerminal) then
		ContractBoard.close()
	end
	panel.Visible = openTerminal ~= nil
	if openTerminal == nil or view == nil then
		return
	end
	fill(view, openTerminal)
	for _, row in rows do
		row.refresh(view)
	end
	for templateId, edge in edges do
		edge.Enabled = templateId == view.recommend -- the next step of the first shift
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and GuiService.SelectedObject == nil then
		for _, row in rows do
			if row.button.Selectable then
				GuiService.SelectedObject = row.button
				break
			end
		end
	end
end

-- Moves the board from the centre, in pixels. On a phone the clock is not above it, so it stands in the middle.
function ContractBoard.setShift(shift: Vector2, compact: boolean?)
	panel.Position = UDim2.new(0.5, shift.X, 0.5, shift.Y + (if compact then 0 else OFFSET_Y))
end

function ContractBoard.create(gui: ScreenGui)
	panel = UiKit.plate(gui, "ContractBoard")
	panel.BackgroundTransparency = 0.04
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, OFFSET_Y)
	panel.Size = UDim2.fromOffset(WIDTH, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Active = true -- clicks on the panel do not reach the world
	panel.Visible = false
	UiKit.pad(panel, 12, 10)

	title = UiKit.text(panel, "Title", 20, true, C.gold)
	title.Size = UDim2.new(1, -110, 0, 32)
	local closeButton = UiKit.button(panel, "Close", 13)
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.fromScale(1, 0)
	closeButton.Size = UDim2.fromOffset(104, 38)
	closeButton.Text = UptownStrings.get("menu.close")
	closeButton.Activated:Connect(ContractBoard.close)

	list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(0, 40)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarImageColor3 = C.copper
	list.Selectable = false
	list.Parent = panel
	UiKit.pad(list, 3, 2) -- room for the edge of the recommended contract
	UiKit.stack(list, GAP)
end

return ContractBoard
