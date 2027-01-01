--!strict
-- TownMenu: the small button beside the courier's card. What is in the purse, the licence and what is missing for the next
-- one, whether the progress is saved, and three choices: skip or resume the first shift, how much the town draws, and Assist
-- Mode. Skipping asks once more, because a thumb may hit it by mistake; nothing is lost by it.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Chapter = require(GravityTown:WaitForChild("Chapter"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Licenses = require(GravityTown:WaitForChild("Licenses"))
local Language = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Language"))
local Realm = require(GravityTown:WaitForChild("Realm"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Assist = require(script.Parent.Assist)
local Audio = require(script.Parent.Audio)
local Courier = require(script.Parent.Courier)
local Quality = require(script.Parent.Quality)
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local ShiftGuide = require(script.Parent.ShiftGuide)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local WIDTH, ROW = 250, 42
local CLOCK = Vector2.new(ScreenFit.GAUGE.X / 2, ScreenFit.GAUGE_TOP + ScreenFit.GAUGE.Y) -- half the width of the gauge at the top centre, and its lower edge
local SURE_SECONDS = 3
local OPEN_NAMES = 4

local TownMenu = {}

-- Replaced by the HUD: opens the map of the city.
TownMenu.onMap = function() end
-- Replaced by the HUD: opens the equipment.
TownMenu.onGear = function() end
-- Replaced by the HUD: opens the courier's ledger.
TownMenu.onLedger = function() end
TownMenu.onParty = function() end
TownMenu.onIndex = function() end
-- Replaced by the HUD: opens the sliders of the sound.
TownMenu.onSound = function() end

local panel: Frame
local askedAt = -math.huge

local function toggleShift()
	local status = ShiftGuide.status()
	if status == "SKIPPED" then
		ShiftGuide.setSkipped(false)
	elseif status == "ACTIVE" then
		if os.clock() - askedAt < SURE_SECONDS then
			askedAt = -math.huge
			ShiftGuide.setSkipped(true)
		else
			askedAt = os.clock()
		end
	end
end

-- The licence this courier holds, and below it the next one or what this one is waiting for.
local function licenseLines(): (string, string)
	local snapshot = Courier.getSnapshot()
	if snapshot == nil then
		return "", ""
	end
	local licenses, delivered = snapshot.licenses or {}, snapshot.delivered or {}
	local ladder = Licenses.of(snapshot.faction)
	local held = Licenses.current(licenses, ladder)
	local title = UptownStrings.get(`license.{held}`)
	if Chapter.isComplete(snapshot) then
		title = UptownStrings.get("menu.courier", { license = title, title = UptownStrings.get(Chapter.TITLE) })
	end
	local progress = Licenses.progress({ faction = snapshot.faction, reputation = snapshot.reputation, delivered = delivered, licenses = licenses })
	if progress then
		local parts = { UptownStrings.get("license.reputation", { have = tostring(progress.reputation), need = tostring(progress.needed) }) }
		local function mark(entry: { id: string, done: boolean }): string
			return (if entry.done then "■ " else "□ ") .. UptownStrings.get(`contract.{entry.id}`)
		end
		for _, contract in progress.contracts do
			table.insert(parts, mark(contract))
		end
		local choice, including = progress.choice, progress.including
		if choice and choice.have < choice.count then
			-- What is still open, nearest first in the list; a few names are enough to know where to look.
			local heading = UptownStrings.get("license.choice", { have = tostring(choice.have), count = tostring(choice.count) })
			local open = {}
			for _, contract in choice.contracts do
				if not contract.done then
					table.insert(open, UptownStrings.get(`contract.{contract.id}`))
				end
			end
			local names = table.concat(open, ", ", 1, math.min(#open, OPEN_NAMES))
			if #open > OPEN_NAMES then
				names ..= UptownStrings.get("license.more", { count = tostring(#open - OPEN_NAMES) })
			end
			table.insert(parts, "□ " .. heading .. " " .. names)
		end
		if including and not including.done then
			local kind = DeliveryConfig.Templates[including.contracts[1].id].kind
			local names = {}
			for _, contract in including.contracts do
				table.insert(names, UptownStrings.get(`contract.{contract.id}`))
			end
			local heading = UptownStrings.get("license.including", { kind = UptownStrings.get(`cargo.kind.{kind}`) })
			table.insert(parts, "□ " .. heading .. " " .. table.concat(names, UptownStrings.get("license.or")))
		end
		return title, UptownStrings.get("license.next", { license = UptownStrings.get(`license.{progress.id}`) }) .. "\n" .. table.concat(parts, "\n")
	end
	local ward = ladder.List[held].opens
	return title, if ward then UptownStrings.get(`license.{held}.{if CityMap.isOpen(ward) then "open" else "soon"}`) else ""
end

-- Whether the stabilizer S0 on the belt is on, or nil where the city knows none.
local function stabilizerMode(): string?
	local snapshot = Courier.getSnapshot() :: any
	local ascension = if snapshot and snapshot.field then snapshot.field.ascension else nil
	return if ascension then ascension.stabilizer else nil
end

local function saveLine(): string
	local save = Courier.getSave()
	if save.status ~= "READY" then
		return UptownStrings.get(`save.{save.status}.menu`)
	elseif not save.durable then
		return UptownStrings.get("save.memory")
	end
	return UptownStrings.get(if save.saved then "save.saved" else "save.saving")
end

function TownMenu.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

function TownMenu.toggle()
	panel.Visible = not panel.Visible
	askedAt = -math.huge
	if panel.Visible and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = panel:FindFirstChild("Shift", true) :: GuiObject
	elseif GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

function TownMenu.close()
	if TownMenu.isOpen() then
		TownMenu.toggle()
	end
end

-- Returns the button and the function that keeps it beside the card.
function TownMenu.create(gui: ScreenGui): (TextButton, (left: number, top: number, side: number, compact: boolean) -> ())
	local button = UiKit.button(gui, "MenuButton", 20)
	button.BackgroundTransparency = 1 -- a thumb needs the room, the eye does not: only the small plate in it is drawn
	(button:FindFirstChildOfClass("UIStroke") :: UIStroke).Enabled = false
	BrassKit.skin(button, function(layer, size, theme)
		local middle, half = size / 2, 16
		BrassKit.plate(layer, middle.X - half, middle.Y - half, half * 2, half * 2, theme.teal, theme, { corner = 4, thickness = 1.5, plain = true })
		for line = -1, 1 do
			BrassKit.round(BrassKit.bar(layer, middle.X, middle.Y + line * 6, 16, 2, 0, theme.cream, 3), 1)
		end
	end)

	panel = UiKit.plate(gui, "TownMenu")
	panel.BackgroundTransparency = 0.04
	panel.Active = true
	panel.Visible = false
	panel.ZIndex = 5
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Size = UDim2.fromOffset(WIDTH, 0)
	UiKit.pad(panel, 8, 7)
	local squeeze = Instance.new("UIScale") -- a low screen shows all of it, a little smaller
	squeeze.Parent = panel
	UiKit.stack(panel, 4)
	local purse = UiKit.text(panel, "Purse", 14, true, C.gold)
	local license = UiKit.text(panel, "License", 14, true, C.gold)
	local nextLicense = UiKit.text(panel, "NextLicense", 12, false)
	local saving = UiKit.text(panel, "Saving", 12, false, C.muted)
	for order, label in { purse, license, nextLicense, saving } do
		label.LayoutOrder = order
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
	end
	local places = Instance.new("Frame") -- four pages in one row: on a phone every row counts
	places.Name = "Places"
	places.BackgroundTransparency = 1
	places.Parent = panel
	local map = UiKit.button(places, "Map", 12)
	map.Text = UptownStrings.get("menu.map.short")
	local gear = UiKit.button(places, "Gear", 12)
	gear.Text = UptownStrings.get("menu.equipment")
	local ledger = UiKit.button(places, "Ledger", 12)
	ledger.Text = UptownStrings.get("menu.ledger")
	local party = UiKit.button(places, "Party", 12)
	party.Text = UptownStrings.get("menu.party")
	for _, entry in { { map, 0, 0.19 }, { party, 0.19, 0.22 }, { gear, 0.41, 0.33 }, { ledger, 0.74, 0.26 } } :: { any } do
		entry[1].Position = UDim2.fromScale(entry[2], 0)
		entry[1].Size = UDim2.new(entry[3], if entry[2] + entry[3] < 1 then -4 else 0, 1, 0)
	end
	local shift = UiKit.button(panel, "Shift", 14)
	local errand = UiKit.button(panel, "Errand", 13)
	local stabilizer = UiKit.button(panel, "Stabilizer", 13)
	local fast = UiKit.button(panel, "FastMode", 13)
	local display = Instance.new("Frame") -- what is shown and what is heard
	display.Name = "Display"
	display.BackgroundTransparency = 1
	display.Parent = panel
	local visuals = UiKit.button(display, "Visuals", 12)
	local assist = UiKit.button(display, "Assist", 12)
	local sound = UiKit.button(display, "Sound", 12)
	for index, choice in { visuals, assist, sound } do
		choice.Position = UDim2.new((index - 1) / 3, (index - 1) * 2, 0, 0)
		choice.Size = UDim2.new(1 / 3, -4, 1, 0)
		choice.TextWrapped = true
	end
	local self = Instance.new("Frame") -- how ready one is, and the words one reads
	self.Name = "Self"
	self.BackgroundTransparency = 1
	self.Parent = panel
	local index = UiKit.button(self, "Index", 12)
	index.Text = UptownStrings.get("menu.index")
	index.Size = UDim2.new(0.5, -2, 1, 0)
	local language = UiKit.button(self, "Language", 12)
	language.Position, language.Size = UDim2.new(0.5, 2, 0, 0), UDim2.new(0.5, -2, 1, 0)
	for order, row in { places, self, errand, shift, stabilizer, fast, display } :: { GuiObject } do
		row.LayoutOrder = 10 + order
		row.Size = UDim2.new(1, 0, 0, ROW)
	end
	language.Activated:Connect(Language.toggle)
	index.Activated:Connect(function()
		TownMenu.close()
		TownMenu.onIndex()
	end)
	map.Activated:Connect(function()
		TownMenu.close()
		TownMenu.onMap()
	end)
	gear.Activated:Connect(function()
		TownMenu.close()
		TownMenu.onGear()
	end)
	party.Activated:Connect(function()
		TownMenu.close()
		TownMenu.onParty()
	end)
	ledger.Activated:Connect(function()
		TownMenu.close()
		TownMenu.onLedger()
	end)
	shift.Activated:Connect(toggleShift)
	errand.Activated:Connect(function()
		local _, paused = Courier.getErrand()
		Courier.pauseErrand(not paused)
	end)
	stabilizer.Activated:Connect(function()
		Courier.request("STABILIZER", if stabilizerMode() == "OFF" then "ON" else "OFF")
	end)
	visuals.Activated:Connect(Quality.nextChoice)
	fast.Activated:Connect(Quality.toggleFast)
	assist.Activated:Connect(Assist.toggle)
	sound.Activated:Connect(function()
		TownMenu.close()
		TownMenu.onSound()
	end)

	return button, function(left, top, side, compact)
		button.Position = UDim2.fromOffset(left, top)
		button.Size = UDim2.fromOffset(side, side)
		if not panel.Visible then
			return
		end
		local at, width = ScreenFit.menu(gui.AbsoluteSize, compact, WIDTH, Vector2.new(left, top), side, CLOCK)
		panel.Position = UDim2.fromOffset(at.X, at.Y)
		panel.Size = UDim2.fromOffset(width, 0)
		local natural = panel.AbsoluteSize.Y / squeeze.Scale
		squeeze.Scale = math.clamp((gui.AbsoluteSize.Y - at.Y - 4) / math.max(1, natural), 0.7, 1)
		local right = at.X + width * squeeze.Scale
		if compact and left < right and top + side > at.Y then -- what opened it has to close it: it moves out from under it
			button.Position = UDim2.fromOffset(right, top)
		end
		local snapshot = Courier.getSnapshot()
		purse.Visible = snapshot ~= nil
		if snapshot then
			purse.Text = UptownStrings.get("wallet.credits", { credits = tostring(snapshot.credits) }) .. "   ·   " .. UptownStrings.get("wallet.reputation", { reputation = tostring(snapshot.reputation) })
		end
		license.Text, nextLicense.Text = licenseLines()
		nextLicense.Visible = nextLicense.Text ~= ""
		saving.Text = saveLine()
		local questId, paused = Courier.getErrand()
		errand.Visible = questId ~= nil
		if questId then
			errand.Text = UptownStrings.get(if paused then "menu.errand.paused" else "menu.errand", { quest = UptownStrings.get(`quest.{questId}`) })
		end
		local status, count, total = ShiftGuide.status()
		local key = if status == "ACTIVE" and os.clock() - askedAt < SURE_SECONDS then "menu.shift.sure" else `menu.shift.{status}`
		shift.Text = UptownStrings.get(key, { count = tostring(count), total = tostring(total) })
		local offered = Realm.FirstShift and status ~= "DONE"
		shift.Visible = offered
		shift.Active, shift.AutoButtonColor = offered, offered
		local mode = stabilizerMode()
		stabilizer.Visible = mode == "ON" or mode == "OFF"
		if stabilizer.Visible then
			stabilizer.Text = UptownStrings.get(`menu.stabilizer.{mode}`)
		end
		language.Text = UptownStrings.get("menu.language")
		index.Text = UptownStrings.get(if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then "menu.index" else "menu.index.touch")
		visuals.Text = UptownStrings.get("menu.visuals", { level = UptownStrings.get(`quality.{Quality.getChoice()}`) })
		fast.Text = UptownStrings.get(if Quality.isFast() then "menu.fast.on" else "menu.fast.off")
		assist.Text = UptownStrings.get(if Assist.isOn() then "menu.assist.on" else "menu.assist.off")
		sound.Text = UptownStrings.get("menu.sound", {
			level = if Audio.isMuted() then UptownStrings.get("menu.sound.off") else `{math.floor(Audio.getVolume("MASTER") * 10 + 0.5) * 10}%`,
		})
	end
end

return TownMenu
