--!strict
-- ObjectiveCard: what to do now, in the upper left corner (board GT-B01-HUD-03): the parcel in its oxblood diamond and one
-- cream plate, "Deliver parcel ▸ Sorting Hall". Under it, only while they matter: the hint, the first shift, the purse after
-- it changed, and trouble with the saved progress.
--
-- The whole sentences behind this are kept as labels of the card (Objective, Hint, Cargo, Wallet, Shift, Saving) that are not
-- drawn: the tests read the display through them, as they did when they were the display.

local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local UiKit = require(script.Parent.UiKit)

export type Content = {
	verb: string?, -- with `place`: the two halves of the line
	place: string?,
	title: string, -- the whole sentence: shown when it has no halves
	hint: string,
	hintShown: boolean,
	wallet: string?,
	walletShown: boolean,
	shift: string?,
	cargo: string?,
	saving: string?,
	trouble: boolean, -- the saving line is a warning
	parcel: boolean?, -- a delivery: a box on the emblem, not the orbit
}

export type Card = {
	frame: Frame,
	set: (content: Content) -> (),
	place: (at: Vector2, width: number, compact: boolean) -> (),
	width: () -> number, -- of what is drawn, for whoever stands beside it
}

local GRAIN = 4 -- px: the plate grows in steps, so a digit does not draw it again
local TITLE_ROOM = 160 -- px: height in which a long sentence may break into lines

local ObjectiveCard = {}

function ObjectiveCard.create(gui: ScreenGui): Card
	local theme = BrassKit.theme()
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.BackgroundTransparency = 1
	card.Parent = gui

	-- What the display says, in full.
	local said: { [string]: TextLabel } = {}
	for _, name in { "Shift", "Wallet", "Objective", "Hint", "Cargo", "Saving" } do
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency, label.TextTransparency = 1, 1
		label.Size = UDim2.fromOffset(1, 1)
		label.Visible = false
		label.Text = ""
		label.Parent = card
		said[name] = label
	end

	local plate = Instance.new("Frame")
	plate.Name = "Plate"
	plate.BackgroundTransparency = 1
	plate.Parent = card
	BrassKit.skin(plate, function(layer, size, now)
		BrassKit.plate(layer, 1, 1, size.X - 2, size.Y - 2, now.cream, now, { corner = if size.Y > 40 then 8 else 6, thickness = if size.Y > 40 then 2.5 else 2 })
	end)
	local verb = BrassKit.text(plate, "Verb", 18, theme.ink)
	local place = BrassKit.text(plate, "Place", 18, theme.ink)
	local title = BrassKit.text(plate, "Title", 17, theme.ink)
	title.TextWrapped = true
	for _, label in { verb, place, title } do
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.AnchorPoint = Vector2.new(0, 0.5)
		label.ZIndex = 3
	end
	-- A text that is cut or made smaller no longer says how wide it wants to be, so both are measured on labels of their own.
	local function measuring(name: string): TextLabel
		local label = BrassKit.text(plate, name, 18, theme.ink)
		label.TextTransparency = 1
		label.Size = UDim2.fromOffset(1, 1)
		return label
	end
	local verbWidth, placeWidth = measuring("VerbWidth"), measuring("PlaceWidth")
	local pointer = Instance.new("Frame")
	pointer.Name = "Pointer"
	pointer.BackgroundTransparency = 1
	pointer.AnchorPoint = Vector2.new(0, 0.5)
	pointer.ZIndex = 3
	pointer.Parent = plate
	BrassKit.skin(pointer, function(layer, size, now)
		BrassKit.triangle(layer, size.X / 2, size.Y / 2, size.X, "RIGHT", now.wineLight)
	end)

	local isParcel = false
	local emblem = Instance.new("Frame")
	emblem.Name = "Emblem"
	emblem.BackgroundTransparency = 1
	emblem.ZIndex = 4
	emblem.Parent = card
	BrassKit.skin(emblem, function(layer, size, now)
		local middle = size.X / 2
		local side = size.X / math.sqrt(2) - 2
		local under = BrassKit.bar(layer, middle, middle, side, side, 45, now.line, 1)
		BrassKit.round(under, 5)
		local metal = BrassKit.bar(layer, middle, middle, side - 2, side - 2, 45, Color3.new(1, 1, 1), 2)
		BrassKit.round(metal, 4)
		BrassKit.gradient(metal, BrassKit.metalOf(now), 15)
		local field = BrassKit.bar(layer, middle, middle, side - 8, side - 8, 45, Color3.new(1, 1, 1), 3)
		BrassKit.round(field, 2)
		BrassKit.gradient(field, ColorSequence.new(now.wineLight, now.wineDeep), 25)
		local box, orbit = BrassKit.layer(layer, "Box", 4), BrassKit.layer(layer, "Orbit", 4)
		BrassKit.parcel(box, middle, middle, size.X * 0.42, now, 4)
		-- The sign of the Institute: a body, and what circles it.
		local path = {}
		for step = 0, 24 do
			local angle = step / 24 * math.pi * 2
			local u, v = math.cos(angle) * size.X * 0.3, math.sin(angle) * size.X * 0.115
			table.insert(path, Vector2.new(middle + u * 0.86 + v * 0.5, middle - u * 0.5 + v * 0.86))
		end
		BrassKit.line(orbit, path, math.max(1.5, size.X * 0.045), now.gold, 5)
		BrassKit.disc(orbit, middle, middle, size.X * 0.12, now.cream, 6)
		BrassKit.disc(orbit, middle + size.X * 0.258, middle - size.X * 0.15, size.X * 0.055, now.cream, 7)
		box.Visible, orbit.Visible = isParcel, not isParcel
	end)

	local below = Instance.new("Frame")
	below.Name = "Below"
	below.BackgroundTransparency = 0.1
	below.BorderSizePixel = 0
	below.AutomaticSize = Enum.AutomaticSize.Y
	below.Visible = false
	below.Parent = card
	UiKit.round(below, 5)
	local belowEdge = UiKit.frame(below, 1.5)
	UiKit.pad(below, 10, 5)
	UiKit.stack(below, 2)
	local lines: { [string]: TextLabel } = {}
	for order, name in { "WalletLine", "ShiftLine", "HintLine", "SavingLine" } do
		local label = UiKit.text(below, name, 13, name ~= "HintLine")
		label.LayoutOrder = order
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.Visible = false
		lines[name] = label
	end

	BrassKit.onTheme(function(now)
		theme = now
		verb.TextColor3, place.TextColor3, title.TextColor3 = now.ink, now.ink, now.ink
		below.BackgroundColor3 = now.teal
		local shade = belowEdge:FindFirstChildOfClass("UIGradient")
		if shade then
			shade.Color = BrassKit.metalOf(now)
		end
		lines.WalletLine.TextColor3, lines.ShiftLine.TextColor3, lines.HintLine.TextColor3 = now.gold, now.gold, now.cream
	end)

	local halves = false
	local drawnWidth = 0

	local function show(name: string, text: string?, drawn: boolean)
		said[name].Visible = text ~= nil
		said[name].Text = text or ""
		local line = lines[name .. "Line"]
		if line then
			line.Visible = text ~= nil and text ~= "" and drawn
			line.Text = text or ""
		end
	end

	local function set(content: Content)
		if isParcel ~= (content.parcel == true) then
			isParcel = content.parcel == true
			for name, wanted in { Box = isParcel, Orbit = not isParcel } do
				local picture = emblem:FindFirstChild(name, true)
				if picture and picture:IsA("GuiObject") then
					picture.Visible = wanted
				end
			end
		end
		halves = content.verb ~= nil and content.place ~= nil
		verb.Text, place.Text = content.verb or "", content.place or ""
		verbWidth.Text, placeWidth.Text = verb.Text, place.Text
		title.Text = content.title
		said.Objective.Visible, said.Objective.Text = true, content.title
		show("Hint", content.hint, content.hintShown)
		show("Wallet", content.wallet, content.walletShown)
		show("Shift", content.shift, true)
		show("Cargo", content.cargo, false)
		show("Saving", content.saving, true)
		lines.SavingLine.TextColor3 = if content.trouble then UiKit.Colors.redText else UiKit.Colors.muted
	end

	local function put(at: Vector2, width: number, compact: boolean)
		local high, badge, text, inset = 48, 60, 20, 10
		if compact then
			high, badge, text, inset = 36, 46, 14, 8
		end
		local left = badge / 2 + 8 -- of the words, inside the plate
		local room = width - badge / 2 - left - inset - 2
		verb.Visible, place.Visible, pointer.Visible, title.Visible = halves, halves, halves, not halves
		local used: number
		if halves then
			local sign = math.round(text * 0.62)
			verb.TextSize, place.TextSize = text, text
			verbWidth.TextSize, placeWidth.TextSize = text, text
			local first, second = math.ceil(verbWidth.TextBounds.X), math.ceil(placeWidth.TextBounds.X)
			pointer.Size = UDim2.fromOffset(sign, sign)
			local whole = first + 2 * 9 + sign + second
			if whole <= room then
				place.TextTruncate = Enum.TextTruncate.None
				verb.Position, verb.Size = UDim2.new(0, left, 0.5, 0), UDim2.fromOffset(first + 2, text + 8)
				pointer.Position = UDim2.new(0, left + first + 9, 0.5, 1)
				place.Position, place.Size = UDim2.new(0, left + first + 18 + sign, 0.5, 0), UDim2.fromOffset(second + 2, text + 8)
				used = whole
			else -- two lines: the place keeps the larger share
				local small = text - 3
				place.TextTruncate = Enum.TextTruncate.AtEnd
				verb.TextSize = small
				high = 2 * text + 20
				verb.Position, verb.Size = UDim2.new(0, left, 0.5, -text * 0.62), UDim2.fromOffset(room, small + 6)
				pointer.Position = UDim2.new(0, left, 0.5, text * 0.6 + 1)
				place.Position, place.Size = UDim2.new(0, left + sign + 6, 0.5, text * 0.6), UDim2.fromOffset(room - sign - 6, text + 8)
				used = math.max(first, math.min(room, second + sign + 6))
			end
		else
			title.TextSize = text - 1
			title.Position, title.Size = UDim2.new(0, left, 0.5, 0), UDim2.fromOffset(room, TITLE_ROOM)
			used = math.min(room, math.ceil(title.TextBounds.X))
			high = math.max(high, math.ceil(title.TextBounds.Y) + 16)
		end
		local plateWidth = math.min(width - badge / 2, math.ceil((left + used + inset + 4) / GRAIN) * GRAIN)
		local top = math.max(0, (badge - high) / 2)
		plate.Position, plate.Size = UDim2.fromOffset(badge / 2, top), UDim2.fromOffset(plateWidth, high)
		emblem.Position, emblem.Size = UDim2.fromOffset(0, top + high / 2 - badge / 2), UDim2.fromOffset(badge, badge)
		drawnWidth = badge / 2 + plateWidth

		local anyLine = false
		for name, line in lines do
			line.TextSize = if compact then 12 else 15
			anyLine = anyLine or line.Visible
		end
		local bottom = top + high
		below.Visible = anyLine
		if anyLine then
			-- Beside the lower tip of the diamond, so the two never meet.
			below.Position = UDim2.fromOffset(badge / 2 + 6, bottom + 4)
			below.Size = UDim2.fromOffset(math.clamp(plateWidth - 12, math.min(260, width - badge / 2 - 8), 320), 0)
			bottom += 4 + below.AbsoluteSize.Y
		end
		card.Position = UDim2.fromOffset(at.X, at.Y)
		card.Size = UDim2.fromOffset(width, math.max(bottom, top + high / 2 + badge / 2))
	end

	return {
		frame = card,
		set = set,
		place = put,
		width = function()
			return drawnWidth
		end,
	}
end

return ObjectiveCard
