--!strict
-- GearPanel: all equipment of this courier's side of the city: what it looks like, what it changes, what it takes in return, what it costs, who
-- sells it and which licence it asks for. The same panel is the inventory: what is owned is put on and taken off here.
-- It only asks; what is owned and worn always comes from the last state of the server, which decides again.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Gear = require(GravityTown:WaitForChild("Gear"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Courier = require(script.Parent.Courier)
local GearPreview = require(script.Parent.GearPreview)
local GearText = require(script.Parent.GearText)
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local Side = require(script.Parent.Side)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local ROW, GAP = 44, 4
local LIST, PICTURE = 214, 196
local WIDTH = 28 + LIST + PICTURE + 230 + 24
local TOP = 46
local ROWS = 6 -- one side has no more pieces than this, and the words beside them need the room anyway
local HEIGHT = TOP + ROWS * ROW + (ROWS - 1) * GAP + 22
local TEXT_X = LIST + PICTURE + 24
-- On a phone held upright the list is two columns, the piece stands under it and its words under the piece.
local TALL = Vector2.new(344, 566)
local TALL_CELL, TALL_ROW, TALL_PICTURE = 156, 46, 148

type Offer = { text: string, enabled: boolean, color: Color3?, press: () -> () }

local GearPanel = {}

local panel: Frame
local fitScale: UIScale
local cells: { [string]: TextButton } = {}
local order: { string } = {}
local chosen = ""
local offer: Offer? = nil
local showPreview: (gearId: string?) -> ()

-- The ward in which a counter stands, or nil for the founding block.
local function wardOf(terminalId: string): string
	return DeliveryConfig.Terminals[terminalId].ward or "CLOCKGATE"
end

local function licenseName(id: string): string
	return UptownStrings.get(`license.{id}.short`)
end

-- What the one button does for this piece now.
local function offerFor(view: Courier.View, gearId: string): Offer
	local item, snapshot = Gear.List[gearId], view.snapshot
	local seller = DeliveryConfig.sellerOf(gearId)
	local function nothing() end
	if snapshot.upgrades[gearId] then
		local worn = Gear.isWorn(snapshot.loadout, gearId)
		local action = if worn then "UNEQUIP" else "EQUIP"
		return { text = UptownStrings.get(if worn then "gear.remove" else "gear.equip"), enabled = true, color = if worn then C.plateLight else C.green, press = function()
			Courier.request(action, gearId)
		end }
	elseif item.license and not (snapshot.licenses and snapshot.licenses[item.license]) then
		return { text = UptownStrings.get("menu.license", { license = licenseName(item.license) }), enabled = false, press = nothing }
	elseif seller and view.situation.terminalId == seller then
		local missing = item.price - snapshot.credits
		if missing > 0 then
			return { text = UptownStrings.get("menu.short", { missing = tostring(missing) }), enabled = false, press = nothing }
		end
		return { text = UptownStrings.get("menu.buy", { price = tostring(item.price) }), enabled = true, color = C.copper, press = function()
			Courier.request("BUY", gearId)
		end }
	elseif seller and view.situation.ward == wardOf(seller) then
		return { text = UptownStrings.get("gear.here"), enabled = false, press = nothing }
	elseif seller then
		return { text = UptownStrings.get("gear.lead"), enabled = true, color = C.plateLight, press = function()
			Courier.setLead(wardOf(seller))
			GearPanel.close()
		end }
	end
	return { text = "", enabled = false, press = nothing }
end

function GearPanel.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

function GearPanel.close()
	panel.Visible = false
	showPreview(nil)
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

function GearPanel.open(gearId: string?)
	chosen = if gearId and Gear.List[gearId] then gearId else chosen
	panel.Visible = true
	showPreview(chosen)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = cells[chosen]
	end
end

function GearPanel.toggle()
	if GearPanel.isOpen() then
		GearPanel.close()
	else
		GearPanel.open(nil)
	end
end

-- Returns the function that keeps the panel on the screen and up to date.
function GearPanel.create(gui: ScreenGui): (fit: ScreenFit.Fit, view: Courier.View?) -> ()
	order = Gear.orderOf(Side.get())
	chosen = order[1]
	panel = UiKit.plate(gui, "GearPanel")
	panel.BackgroundTransparency = 0.04
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	panel.Active = true
	panel.Visible = false
	panel.ZIndex = 6
	UiKit.pad(panel, 14, 10)
	fitScale = Instance.new("UIScale")
	fitScale.Parent = panel

	local title = UiKit.text(panel, "Title", 20, true, C.gold)
	title.Size = UDim2.new(1, -120, 0, 32)
	title.Text = UptownStrings.get("gear.title")
	local close = UiKit.button(panel, "Close", 13)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromScale(1, 0)
	close.Size = UDim2.fromOffset(104, 38)
	close.Text = UptownStrings.get("menu.close")
	close.Activated:Connect(GearPanel.close)

	for _, id in order do
		local cell = UiKit.button(panel, id, 13)
		cell.RichText = true
		cell.TextXAlignment = Enum.TextXAlignment.Left
		UiKit.pad(cell, 10, 0)
		local edge = Instance.new("UIStroke")
		edge.Name = "Chosen"
		edge.Color = C.gold
		edge.Thickness = 2
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Enabled = false
		edge.Parent = cell
		cell.Activated:Connect(function()
			chosen = id
			showPreview(id)
		end)
		cells[id] = cell
	end

	local picture = Instance.new("Frame")
	picture.Name = "Picture"
	picture.BackgroundColor3 = Color3.fromRGB(226, 214, 200) -- the paper of the board REF-K01
	picture.BorderSizePixel = 0
	UiKit.round(picture, 8)
	picture.Parent = panel
	showPreview = GearPreview.create(picture)
	local about = UiKit.text(panel, "About", 12, false)
	about.TextYAlignment = Enum.TextYAlignment.Top

	local name = UiKit.text(panel, "Name", 16, true, C.gold)
	name.TextYAlignment = Enum.TextYAlignment.Top
	local numbers = UiKit.text(panel, "Numbers", 13, false)
	numbers.RichText = true
	numbers.TextYAlignment = Enum.TextYAlignment.Top
	local trade = UiKit.text(panel, "Trade", 12, false, C.redText)
	trade.TextYAlignment = Enum.TextYAlignment.Top
	local terms = UiKit.text(panel, "Terms", 12, false, C.muted)
	terms.TextYAlignment = Enum.TextYAlignment.Top
	local button = UiKit.button(panel, "Button", 14)
	button.AnchorPoint = Vector2.new(0, 1)
	button.TextWrapped = true
	button.Activated:Connect(function()
		if offer and offer.enabled then
			offer.press()
		end
	end)

	local tall: boolean? = nil -- how it is laid out now
	local function lay(portrait: boolean)
		if tall == portrait then
			return
		end
		tall = portrait
		local function put(object: GuiObject, x: number, y: number, width: number, height: number)
			object.Position = UDim2.fromOffset(x, y)
			object.Size = UDim2.fromOffset(width, height)
		end
		if portrait then
			for index, id in order do
				put(cells[id], ((index - 1) % 2) * (TALL_CELL + GAP), TOP + ((index - 1) // 2) * (TALL_ROW + GAP), TALL_CELL, TALL_ROW)
			end
			local y = TOP + math.ceil(ROWS / 2) * (TALL_ROW + GAP) + 6
			local x = TALL_PICTURE + 12
			put(picture, 0, y, TALL_PICTURE, TALL_PICTURE)
			put(name, x, y, TALL.X - 28 - x, 40)
			put(numbers, x, y + 44, TALL.X - 28 - x, 104)
			put(about, 0, y + TALL_PICTURE + 8, TALL.X - 28, 32)
			put(trade, 0, y + TALL_PICTURE + 42, TALL.X - 28, 32)
			put(terms, 0, y + TALL_PICTURE + 78, TALL.X - 28, 46)
			panel.Size = UDim2.fromOffset(TALL.X, TALL.Y)
			button.Size = UDim2.new(1, 0, 0, 48)
			button.Position = UDim2.fromScale(0, 1)
		else
			for index, id in order do
				put(cells[id], 0, TOP + (index - 1) * (ROW + GAP), LIST, ROW)
			end
			put(picture, LIST + 12, TOP, PICTURE, PICTURE)
			put(about, LIST + 12, TOP + PICTURE + 8, PICTURE, HEIGHT - TOP - PICTURE - 30)
			put(name, TEXT_X, TOP, 230, 38)
			put(numbers, TEXT_X, TOP + 42, 230, 56)
			put(trade, TEXT_X, TOP + 100, 230, 44)
			put(terms, TEXT_X, TOP + 148, 230, 62)
			panel.Size = UDim2.fromOffset(WIDTH, HEIGHT)
			button.Size = UDim2.fromOffset(230, 52)
			button.Position = UDim2.new(0, TEXT_X, 1, 0)
		end
	end
	lay(false)

	return function(fit, view)
		if not panel.Visible then
			return
		elseif view == nil then
			GearPanel.close()
			return
		end
		local room = fit.size - Vector2.new(16, 16)
		local upright = fit.compact and fit.portrait
		lay(upright)
		fitScale.Scale = math.min(1, room.X / (if upright then TALL.X else WIDTH), room.Y / (if upright then TALL.Y else HEIGHT))
		local snapshot = view.snapshot
		local loadout = snapshot.loadout or {}
		for id, cell in cells do
			local item = Gear.List[id]
			local owned, worn = snapshot.upgrades[id], Gear.isWorn(loadout, id)
			local locked = item.license ~= nil and not (snapshot.licenses and snapshot.licenses[item.license])
			local state = if worn
				then UptownStrings.get("gear.state.worn")
				elseif owned then UptownStrings.get("gear.state.owned")
				elseif locked then UptownStrings.get("menu.license", { license = licenseName(item.license :: string) })
				else UptownStrings.get("gear.state.price", { price = tostring(item.price) })
			local slot = if upright then "" else UptownStrings.get(`gear.slot.{item.slot}`) .. "  ·  "
			cell.Text = `{UptownStrings.get(`gear.{id}`)}\n<font size="11">{slot}{state}</font>`
			cell.TextSize = if upright then 12 else 13
			cell.BackgroundColor3 = if worn then C.green elseif owned then C.plateLight else C.disabled
			cell.TextColor3 = if locked and not owned then C.muted else C.cream;
			(cell:FindFirstChild("Chosen") :: UIStroke).Enabled = id == chosen
		end
		local item = Gear.List[chosen]
		name.Text = UptownStrings.get(`gear.{chosen}`)
		about.Text = UptownStrings.get(`gear.{chosen}.about`)
		trade.Text = UptownStrings.get(`gear.{chosen}.trade`)
		local lines = {}
		for _, change in GearText.changes(loadout, chosen) do
			local color = if change.better then "rgb(140,226,158)" else "rgb(255,150,128)"
			table.insert(lines, `{change.label}  {change.before} → <font color="{color}"><b>{change.after}</b></font>`)
		end
		numbers.Text = if #lines > 0 then table.concat(lines, "\n") else UptownStrings.get("gear.same")
		local seller = DeliveryConfig.sellerOf(chosen)
		local words = {}
		if not snapshot.upgrades[chosen] then
			table.insert(words, UptownStrings.get("gear.price", { price = tostring(item.price), credits = tostring(snapshot.credits) }))
			if seller then
				table.insert(words, UptownStrings.get("gear.seller", { place = UptownStrings.get(`terminal.{seller}`) }))
			end
			if item.license then
				table.insert(words, UptownStrings.get(`license.{item.license}`))
			end
		end
		terms.Text = table.concat(words, "\n")
		local now = offerFor(view, chosen)
		offer = now
		button.Text = now.text
		button.Active, button.AutoButtonColor, button.Selectable = now.enabled, now.enabled, now.enabled
		button.BackgroundColor3 = if now.enabled then now.color or C.green else C.disabled
		button.TextColor3 = if now.enabled then C.cream else C.muted
	end
end

return GearPanel
