--!strict
-- LedgerPanel: the courier's own book. LICENCES says in full what the next one still takes, job by job; STORY holds the
-- pages of the chapter (Chapter) and what to do for the next, and THE DIVIDE those that both sides may write. It only reads the last state of the server.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Chapter = require(GravityTown:WaitForChild("Chapter"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Licenses = require(GravityTown:WaitForChild("Licenses"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Courier = require(script.Parent.Courier)
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local Side = require(script.Parent.Side)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local ROW, GAP = 34, 4
local LIST, DETAIL = 216, 396
local WIDTH = 28 + LIST + 12 + DETAIL
local TOP = 46
local ROWS = 8 -- pages of the longest chapter
local HEIGHT = TOP + ROWS * (ROW + GAP) + 20
-- On a phone held upright the list is two columns and the text stands under it.
local TALL = Vector2.new(344, 548)
local TALL_CELL = 156

local LedgerPanel = {}

local ladder: Licenses.Catalog = Licenses.of(nil) -- of this courier's side
local pages: { Chapter.Page } = {}
local TABS = { "LICENCES", "STORY", "DIVIDE" }
local panel: Frame
local fitScale: UIScale
local tab: "LICENCES" | "STORY" | "DIVIDE" = "LICENCES"
local rows: { [string]: { [string]: TextButton } } = { LICENCES = {}, STORY = {}, DIVIDE = {} }
local chosen: { [string]: string? } = {} -- nil follows the courier: the next licence, the next page
local lead: string? = nil -- where the button leads

local function recordOf(view: Courier.View): any
	local snapshot = view.snapshot
	return { faction = snapshot.faction, reputation = snapshot.reputation, delivered = snapshot.delivered or {}, licenses = snapshot.licenses or {}, flags = snapshot.flags or {} }
end

local function mark(done: boolean, text: string): string
	return if done then `<font color="rgb(140,226,158)">■\u{A0}{text}</font>` else `□\u{A0}{text}`
end

local function names(marks: { { id: string, done: boolean } }): string
	local list = {}
	for _, entry in marks do
		table.insert(list, mark(entry.done, UptownStrings.get(`contract.{entry.id}`)))
	end
	return table.concat(list, "   ")
end

-- Everything about one licence: what it opens, and for the next one what it still takes.
local function licenseText(record: any, id: string): (string, string)
	local title = UptownStrings.get(`license.{id}`)
	if id == ladder.Order[1] then
		return title, UptownStrings.get("ledger.rookie")
	end
	local lines = { UptownStrings.get(`license.{id}.open`), "" }
	if record.licenses[id] then
		table.insert(lines, mark(true, UptownStrings.get("ledger.held")))
		return title, table.concat(lines, "\n")
	end
	-- The same reading for any rung: the ones below it are taken as held.
	local below = table.clone(record.licenses)
	for _, other in ladder.Order do
		if other == id then
			break
		end
		if other ~= ladder.Order[1] and below[other] == nil then
			below[other] = 0
			lines[#lines] = mark(false, UptownStrings.get("ledger.first", { license = UptownStrings.get(`license.{other}`) }))
		end
	end
	local progress = Licenses.progress({ faction = record.faction, reputation = record.reputation, delivered = record.delivered, licenses = below })
	if progress then
		table.insert(lines, mark(progress.reputation >= progress.needed, UptownStrings.get("license.reputation", { have = tostring(progress.reputation), need = tostring(progress.needed) })))
		if #progress.contracts > 0 then
			table.insert(lines, names(progress.contracts))
		end
		if progress.choice then
			local choice = progress.choice
			table.insert(lines, mark(choice.have >= choice.count, UptownStrings.get("license.choice", { have = tostring(choice.have), count = tostring(choice.count) })))
			table.insert(lines, `<font size="11">{names(choice.contracts)}</font>`)
		end
		if progress.including then
			local including = progress.including
			local kind = UptownStrings.get(`cargo.kind.{DeliveryConfig.Templates[including.contracts[1].id].kind}`)
			table.insert(lines, mark(including.done, UptownStrings.get("license.including", { kind = kind })))
			table.insert(lines, `<font size="11">{names(including.contracts)}</font>`)
		end
	end
	return title, table.concat(lines, "\n")
end

local function pageText(record: any, page: Chapter.Page): (string, string, string?)
	local title = UptownStrings.get(`ledger.{page.id}`)
	local need = Chapter.need(record, page)
	if need == nil then
		return title, UptownStrings.get(`ledger.{page.id}.page`), nil
	end
	local values = {
		LICENSE = { license = if need.kind == "LICENSE" then UptownStrings.get(`license.{need.id}`) else "" },
		DELIVER = { contract = if need.kind == "DELIVER" then UptownStrings.get(`contract.{need.id}`) else "", ward = if need.ward then UptownStrings.get(`ward.{need.ward}`) else "" },
		TALK = { person = if need.person then UptownStrings.get(`speaker.{need.person}`) else "", ward = if need.ward then UptownStrings.get(`ward.{need.ward}`) else "" },
		GO_ON = { quest = if need.kind == "GO_ON" then UptownStrings.get(`quest.{need.id}`) else "" },
	}
	return title, UptownStrings.get("ledger.blank") .. "\n\n□ " .. UptownStrings.get(`ledger.need.{need.kind}`, (values :: any)[need.kind]), need.ward
end

function LedgerPanel.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

-- Opens the book at one of its parts.
function LedgerPanel.show(name: "LICENCES" | "STORY" | "DIVIDE")
	if not LedgerPanel.isOpen() then
		LedgerPanel.toggle()
	end
	tab = name
end

function LedgerPanel.close()
	panel.Visible = false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

function LedgerPanel.toggle()
	if LedgerPanel.isOpen() then
		LedgerPanel.close()
		return
	end
	table.clear(chosen)
	panel.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = panel:FindFirstChild("LICENCES") :: GuiObject?
	end
end

-- Returns the function that keeps the book on the screen and up to date.
function LedgerPanel.create(gui: ScreenGui): (fit: ScreenFit.Fit, view: Courier.View?) -> ()
	ladder, pages = Licenses.of(Side.get()), Chapter.pagesOf(Side.get())
	panel = UiKit.plate(gui, "LedgerPanel")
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

	local tabs: { [string]: TextButton } = {}
	for _, name in TABS do
		local button = UiKit.button(panel, name, 14)
		button.Text = UptownStrings.get(`ledger.tab.{name}`)
		button.Activated:Connect(function()
			tab = name :: any
		end)
		tabs[name] = button
	end
	local close = UiKit.button(panel, "Close", 13)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromScale(1, 0)
	close.Text = UptownStrings.get("menu.close")
	close.Activated:Connect(LedgerPanel.close)

	local function addRow(name: string, id: string)
		local row = UiKit.button(panel, `{name}_{id}`, 13)
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextTruncate = Enum.TextTruncate.AtEnd
		UiKit.pad(row, 10, 0)
		row.Activated:Connect(function()
			chosen[name] = id
		end)
		rows[name][id] = row
	end
	for _, id in ladder.Order do
		addRow("LICENCES", id)
	end
	for _, page in pages do
		addRow("STORY", page.id)
	end
	for _, page in Chapter.Shared do
		addRow("DIVIDE", page.id)
	end

	local heading = UiKit.text(panel, "Heading", 17, true, C.gold)
	local body = UiKit.text(panel, "Body", 13, false)
	body.RichText = true
	body.LineHeight = 1.1 -- this face stands a little taller than its size
	body.TextYAlignment = Enum.TextYAlignment.Top
	local button = UiKit.button(panel, "Lead", 13)
	button.AnchorPoint = Vector2.new(0, 1)
	button.Size = UDim2.fromOffset(220, 44)
	button.Text = UptownStrings.get("gear.lead")
	button.Activated:Connect(function()
		if lead then
			Courier.setLead(lead)
			LedgerPanel.close()
		end
	end)

	local tall: boolean? = nil -- how it is laid out now
	local function lay(portrait: boolean)
		if tall == portrait then
			return
		end
		tall = portrait
		local columns, wide = if portrait then 2 else 1, if portrait then TALL_CELL else LIST
		local function place(name: string, index: number, id: string)
			local row = rows[name][id]
			row.Position = UDim2.fromOffset(((index - 1) % columns) * (wide + GAP), TOP + ((index - 1) // columns) * (ROW + GAP))
			row.Size = UDim2.fromOffset(wide, ROW)
			row.TextSize = if portrait then 12 else 13
		end
		for index, id in ladder.Order do
			place("LICENCES", index, id)
		end
		for index, page in pages do
			place("STORY", index, page.id)
		end
		for index, page in Chapter.Shared do
			place("DIVIDE", index, page.id)
		end
		for index, name in TABS do
			tabs[name].Position = UDim2.fromOffset((index - 1) * (if portrait then 74 else 150), 0)
			tabs[name].Size = UDim2.fromOffset(if portrait then 70 else 144, 38)
			tabs[name].TextSize = if portrait then 11 else 14
		end
		close.Size = UDim2.fromOffset(if portrait then 92 else 104, 38)
		local left = if portrait then 0 else LIST + 12
		local top = if portrait then TOP + math.ceil(ROWS / 2) * (ROW + GAP) + 6 else TOP
		local size = if portrait then TALL else Vector2.new(WIDTH, HEIGHT)
		heading.Position = UDim2.fromOffset(left, top)
		heading.Size = UDim2.new(1, -left, 0, 26)
		body.Position = UDim2.fromOffset(left, top + 30)
		body.Size = UDim2.new(1, -left, 0, size.Y - 20 - top - 30 - 52)
		button.Position = UDim2.new(0, left, 1, 0)
		panel.Size = UDim2.fromOffset(size.X, size.Y)
	end
	lay(false)

	return function(fit, view)
		if not panel.Visible then
			return
		elseif view == nil then
			LedgerPanel.close()
			return
		end
		lay(fit.compact and fit.portrait)
		local size = if tall then TALL else Vector2.new(WIDTH, HEIGHT)
		fitScale.Scale = math.min(1, (fit.size.X - 16) / size.X, (fit.size.Y - 16) / size.Y)
		local record = recordOf(view)
		for name, tabButton in tabs do
			tabButton.BackgroundColor3 = if name == tab then C.copper else C.plateLight
		end
		local progress = Licenses.progress(record)
		local _, open = Chapter.progress(record)
		local last = pages[#pages]
		local shared = Chapter.Shared[#Chapter.Shared]
		for index = #Chapter.Shared, 1, -1 do
			shared = if Chapter.isDone(record, Chapter.Shared[index]) then shared else Chapter.Shared[index]
		end
		local current: { [string]: string } = {
			DIVIDE = chosen.DIVIDE or shared.id,
			LICENCES = chosen.LICENCES or (if progress then progress.id else ladder.Order[#ladder.Order]),
			STORY = chosen.STORY or (open or last).id,
		}
		for name, list in rows do
			for id, row in list do
				row.Visible = name == tab
			end
		end
		for index, id in ladder.Order do
			local held = index == 1 or record.licenses[id] ~= nil
			local row = rows.LICENCES[id]
			row.Text = (if held then "■ " else "□ ") .. UptownStrings.get(`license.{id}`)
			row.BackgroundColor3 = if id == current.LICENCES then C.copper elseif held then C.green else C.disabled
		end
		local shown = last
		for name, list in { STORY = pages, DIVIDE = Chapter.Shared } :: { [string]: { Chapter.Page } } do
			for _, page in list do
				local done, chosenNow = Chapter.isDone(record, page), page.id == current[name]
				local row = rows[name][page.id]
				row.Text = (if done then "■ " else "□ ") .. UptownStrings.get(`ledger.{page.id}`)
				row.BackgroundColor3 = if chosenNow then C.copper elseif done then C.green else C.disabled
				shown = if chosenNow and name == tab then page else shown
			end
		end
		lead = nil
		if tab == "LICENCES" then
			heading.Text, body.Text = licenseText(record, current.LICENCES)
			if progress and progress.id == current.LICENCES then
				lead = ladder.List[Licenses.current(record.licenses, ladder)].opens
			end
		else
			heading.Text, body.Text, lead = pageText(record, shown)
			if open == nil and shown == last then
				heading.Text = UptownStrings.get(Chapter.TITLE)
			end
		end
		button.Visible = lead ~= nil
	end
end

return LedgerPanel
