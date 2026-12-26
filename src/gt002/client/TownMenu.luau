--!strict
-- TownMenu: the small button beside the courier's card. The licence and what is missing for the next one, whether the
-- progress is saved, and two choices: skip or resume the first shift, and how much the town draws. Skipping asks once
-- more, because a thumb may hit it by mistake; nothing is lost by it.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Licenses = require(GravityTown:WaitForChild("Licenses"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Courier = require(script.Parent.Courier)
local Quality = require(script.Parent.Quality)
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local ShiftGuide = require(script.Parent.ShiftGuide)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local WIDTH, ROW = 250, 44
local CLOCK = Vector2.new(150, 72) -- half the width of the clock plate at the top centre, and its lower edge
local SURE_SECONDS = 3

local TownMenu = {}

-- Replaced by the HUD: opens the map of the city.
TownMenu.onMap = function() end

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
	local held = Licenses.current(licenses)
	local title = UptownStrings.get(`license.{held}`)
	local progress = Licenses.progress({ reputation = snapshot.reputation, delivered = delivered, licenses = licenses })
	if progress then
		local parts = { UptownStrings.get("license.reputation", { have = tostring(progress.reputation), need = tostring(progress.needed) }) }
		for _, contract in progress.contracts do
			table.insert(parts, (if contract.done then "■ " else "□ ") .. UptownStrings.get(`contract.{contract.id}`))
		end
		return title, UptownStrings.get("license.next", { license = UptownStrings.get(`license.{progress.id}`) }) .. "\n" .. table.concat(parts, "\n")
	end
	local ward = Licenses.List[held].opens
	return title, if ward then UptownStrings.get(`license.{held}.{if CityMap.isOpen(ward) then "open" else "soon"}`) else ""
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
	button.Text = "≡"
	button.BackgroundColor3 = C.plate
	button.BackgroundTransparency = 0.1
	local edge = Instance.new("UIStroke")
	edge.Color = C.copper
	edge.Thickness = 2
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = button

	panel = UiKit.plate(gui, "TownMenu")
	panel.BackgroundTransparency = 0.04
	panel.Active = true
	panel.Visible = false
	panel.ZIndex = 5
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Size = UDim2.fromOffset(WIDTH, 0)
	UiKit.pad(panel, 8, 8)
	UiKit.stack(panel, 6)
	local license = UiKit.text(panel, "License", 14, true, C.gold)
	local nextLicense = UiKit.text(panel, "NextLicense", 12, false)
	local saving = UiKit.text(panel, "Saving", 12, false, C.muted)
	for order, label in { license, nextLicense, saving } do
		label.LayoutOrder = order
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
	end
	local map = UiKit.button(panel, "Map", 14)
	map.Text = UptownStrings.get("menu.map")
	local shift = UiKit.button(panel, "Shift", 14)
	local errand = UiKit.button(panel, "Errand", 13)
	local visuals = UiKit.button(panel, "Visuals", 14)
	for order, row in { map, errand, shift, visuals } do
		row.LayoutOrder = 10 + order
		row.Size = UDim2.new(1, 0, 0, ROW)
	end
	map.Activated:Connect(function()
		TownMenu.close()
		TownMenu.onMap()
	end)
	shift.Activated:Connect(toggleShift)
	errand.Activated:Connect(function()
		local _, paused = Courier.getErrand()
		Courier.pauseErrand(not paused)
	end)
	visuals.Activated:Connect(Quality.nextChoice)

	return button, function(left, top, side, compact)
		button.Position = UDim2.fromOffset(left, top)
		button.Size = UDim2.fromOffset(side, side)
		if not panel.Visible then
			return
		end
		local at, width = ScreenFit.menu(gui.AbsoluteSize, compact, WIDTH, Vector2.new(left, top), side, CLOCK)
		panel.Position = UDim2.fromOffset(at.X, at.Y)
		panel.Size = UDim2.fromOffset(width, 0)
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
		shift.Active, shift.AutoButtonColor = status ~= "DONE", status ~= "DONE"
		visuals.Text = UptownStrings.get("menu.visuals", { level = UptownStrings.get(`quality.{Quality.getChoice()}`) })
	end
end

return TownMenu
