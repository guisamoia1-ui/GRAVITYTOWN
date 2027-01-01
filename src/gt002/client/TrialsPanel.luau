--!strict
-- TrialsPanel: the lectern of the Institute as a page: on the left the Gravity Index of this player with its three axes and
-- what it recommends, on the right either the trials as pictures, with what each needs, what was won in it and a button that
-- prepares the chamber for it (or leads there), or what there is to find on the island, in its groups. It looks like board
-- GT-P03-UI-01 (BoardKit). Everything on it follows from the last state of the server (Preparation, TrainingRules,
-- SessionPlan, ExplorationRules); closed by default.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local EncounterRules = require(GravityTown:WaitForChild("EncounterRules"))
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local Preparation = require(GravityTown:WaitForChild("Preparation"))
local RayRules = require(GravityTown:WaitForChild("RayRules"))
local PulseRules = require(GravityTown:WaitForChild("PulseRules"))
local SessionPlan = require(GravityTown:WaitForChild("SessionPlan"))
local TrainingRules = require(GravityTown:WaitForChild("TrainingRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local AscensionGuide = require(script.Parent.AscensionGuide)
local BoardKit = require(script.Parent.BoardKit)
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local SIDE, CARD, GAP = 190, 158, 10
local IN = Vector2.new(SIDE + 6 + 4 * (CARD + GAP) - GAP, 408) -- what is inside the frame of the page
local TALL = Vector2.new(322, 612) -- on a phone held upright: the cards are rows
local TOP = 42 -- under the two tabs
local ROW = 92
local AWAY = 9 -- studs
local TRIALS = { "FLIGHT", "VECTORS", "HOOK", "GUARDIAN" }
local PAGES = { "TRIALS", "EXPLORE" }
local AXES = { "force", "control", "endurance" }
local AXIS_SIGNS = { force = "FORCE", control = "CONTROL", endurance = "ENDURANCE" }
local GROUPS = { "PLACE", "FIND", "STONE", "TRIAL", "MEETING" } -- of what there is to find, each under its own sign
local DIAL = 15 -- px: its arc, from its edge

local TrialsPanel = {}

local panel: Frame
local page = "TRIALS" -- the one that is turned up, of PAGES
local fitScale: UIScale

-- What a trial is, without a word: a wing, four ways, a hook; and the guardian with its four shells round an orb.
function TrialsPanel.picture(layer: Frame, trial: string, size: number, theme: BrassKit.Theme)
	local m = size / 2
	if trial ~= "GUARDIAN" then
		BoardKit.badge(layer, trial, m, m, m, theme.cream, theme, 1)
		return
	end
	BrassKit.disc(layer, m, m, m, theme.line, 1)
	BrassKit.gradient(BrassKit.disc(layer, m, m, m - 0.5, Color3.new(1, 1, 1), 1), BrassKit.metalOf(theme), 55)
	BrassKit.disc(layer, m, m, m * 0.92, BoardKit.NAVY, 1)
	for quarter = 0, 3 do -- the shells, and the ring they turn in
		local from = quarter * 90 + 12
		BrassKit.line(layer, BrassKit.arcPoints(m, m, size * 0.33, from, from + 66), size * 0.1, theme.metalDark, 2)
		BrassKit.line(layer, BrassKit.arcPoints(m, m, size * 0.33, from + 2, from + 64), size * 0.065, theme.metalLight, 2)
	end
	BrassKit.line(layer, BoardKit.ring(m, m, size * 0.42, size * 0.12, -24), math.max(1, size * 0.016), theme.gold, 2)
	BrassKit.disc(layer, m, m, size * 0.2, theme.cream, 3)
	BrassKit.disc(layer, m, m, size * 0.15, theme.metal, 3)
	BrassKit.disc(layer, m, m, size * 0.115, BoardKit.GLOW, 4)
	BrassKit.disc(layer, m, m, size * 0.045, theme.line, 5)
end

-- Turns to one of the two pages: TRIALS or EXPLORE.
function TrialsPanel.turnTo(id: string)
	page = id
end

function TrialsPanel.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

function TrialsPanel.close()
	panel.Visible = false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

function TrialsPanel.open()
	if panel == nil or panel.Visible then
		return
	end
	panel.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = panel:FindFirstChild("Train", true) :: GuiObject?
	end
end

function TrialsPanel.toggle()
	if TrialsPanel.isOpen() then
		TrialsPanel.close()
	else
		TrialsPanel.open()
	end
end

-- One axis: its sign, its name, a bar, its number, and a mark where the bar should reach. Also used on the cards of a party.
function TrialsPanel.newAxis(parent: Instance, axis: string, width: number, order: number, small: boolean?): (value: number, needed: number?) -> ()
	local high, left = if small then 25 else 36, if small then 25 else 42
	local row = Instance.new("Frame")
	row.Name = axis
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, high)
	row.LayoutOrder = order
	row.Parent = parent
	local mark = Instance.new("Frame")
	mark.Name = "Sign"
	mark.BackgroundTransparency = 1
	mark.Position, mark.Size = UDim2.fromOffset(0, if small then 2 else 1), UDim2.fromOffset(high - (if small then 5 else 2), high - (if small then 5 else 2))
	mark.Parent = row
	BrassKit.skin(mark, function(layer, size, theme)
		BoardKit.badge(layer, (AXIS_SIGNS :: any)[axis], size.X / 2, size.Y / 2, size.X / 2, theme.cream, theme, 1)
	end)
	local name = UiKit.text(row, "Name", if small then 12 else 14, true)
	name.Text = UptownStrings.get(`axis.{axis}`)
	name.Position, name.Size = UDim2.fromOffset(left, 0), UDim2.new(1, -left - 24, 0, if small then 15 else 18)
	name.TextWrapped = false
	local value = UiKit.text(row, "Value", if small then 13 else 15, true)
	value.TextXAlignment = Enum.TextXAlignment.Right
	value.Size = UDim2.new(1, 0, 0, if small then 15 else 18)
	local track = Instance.new("Frame")
	track.BackgroundColor3 = Color3.fromHex("071922")
	track.BorderSizePixel = 0
	track.Position = UDim2.fromOffset(left, if small then 17 else 22)
	track.Size = UDim2.new(1, -left, 0, if small then 6 else 10)
	track.Parent = row
	UiKit.round(track, 5)
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = BoardKit.GLOW
	fill.Parent = track
	UiKit.round(fill, 5)
	local need = Instance.new("Frame")
	need.Name = "Needed"
	need.BorderSizePixel = 0
	need.BackgroundColor3 = C.gold
	need.AnchorPoint = Vector2.new(0.5, 0.5)
	need.Size = UDim2.new(0, 3, 1, 6)
	need.Visible = false
	need.ZIndex = 3
	need.Parent = track
	return function(now, needed)
		value.Text = tostring(now)
		fill.Size = UDim2.fromScale(math.clamp(now / Preparation.MOST, 0.02, 1), 1)
		fill.BackgroundColor3 = if needed and now < needed then C.redText else BoardKit.GLOW
		need.Visible = needed ~= nil
		if needed then
			need.Position = UDim2.fromScale(math.clamp(needed / Preparation.MOST, 0, 1), 0.5)
		end
	end
end

local function recordOf(snapshot: any): any
	return { flags = snapshot.flags or {}, upgrades = snapshot.upgrades or {}, deliveries = snapshot.deliveries or 0 }
end

function TrialsPanel.axesOf(snapshot: any): Preparation.Axes
	return Preparation.of(recordOf(snapshot))
end

function TrialsPanel.create(gui: ScreenGui): (fit: ScreenFit.Fit, view: Courier.View?) -> ()
	local inside
	panel, inside = BoardKit.page(gui, "TrialsPanel", "COMPASS")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.52)
	panel.Active, panel.Visible, panel.ZIndex = true, false, 6
	fitScale = Instance.new("UIScale")
	fitScale.Parent = panel

	local close = BoardKit.key(inside, "Close", 16)
	close.button.AnchorPoint = Vector2.new(1, 0)
	close.button.Position, close.button.Size, close.button.ZIndex = UDim2.new(1, 2, 0, -2), UDim2.fromOffset(34, 32), 8
	close.show("X", "DARK")
	close.button.Activated:Connect(TrialsPanel.close)

	local atLectern, prepared = false, nil :: string?
	local best = "FLIGHT" -- what would help most
	-- In the chamber a trial is set up, or put away again; anywhere else the way to it is shown.
	local function choose(trial: string)
		if trial ~= "GUARDIAN" and atLectern then
			AscensionGuide.wants = nil
			Courier.request("TRAIN", if prepared == trial then "CLEAR" else `SET_{trial}`)
		else
			AscensionGuide.wants = trial
			Courier.setLead(nil)
		end
		TrialsPanel.close()
	end

	-- The index: a dial, what it is made of, and the next step.
	local side = Instance.new("Frame")
	side.Name = "Index"
	side.BackgroundTransparency = 1
	side.Parent = inside
	local _, title = BoardKit.heading(side, "Title", 15)
	title.Text = UptownStrings.get("index.title")
	local dial = Instance.new("Frame")
	dial.Name = "Dial"
	dial.BackgroundTransparency = 1
	dial.Parent = side
	local arc: Path2D? = nil
	local shownIndex, dialSize = -1, 0
	local redraw = BrassKit.skin(dial, function(layer, size, theme)
		local middle = size.X / 2
		BrassKit.disc(layer, middle, middle, middle, theme.line, 1)
		BrassKit.gradient(BrassKit.disc(layer, middle, middle, middle - 1, Color3.new(1, 1, 1), 2), BrassKit.metalOf(theme), 55)
		BrassKit.disc(layer, middle, middle, middle - 7, BoardKit.NAVY, 3)
		for step = 0, 10 do -- a stroke for every ten
			local a, b = BrassKit.arcPoints(middle, middle, middle - 25, -135 + 27 * step, -135 + 27 * step)[1], BrassKit.arcPoints(middle, middle, middle - 30, -135 + 27 * step, -135 + 27 * step)[1]
			BrassKit.line(layer, { a, b }, if step % 5 == 0 then 2 else 1, theme.metal, 4)
		end
		BrassKit.line(layer, BrassKit.arcPoints(middle, middle, middle - DIAL, -135, 135), 7, BoardKit.NAVY_LIGHT, 4)
		arc = BrassKit.line(layer, BrassKit.arcPoints(middle, middle, middle - DIAL, -135, -134), 7, BoardKit.GLOW, 5)
		dialSize, shownIndex = size.X, -1
	end)
	local number = UiKit.text(dial, "Number", 38, true)
	number.TextXAlignment, number.Size, number.ZIndex = Enum.TextXAlignment.Center, UDim2.fromScale(1, 1), 8
	local axes = Instance.new("Frame")
	axes.Name = "Axes"
	axes.BackgroundTransparency = 1
	axes.Parent = side
	UiKit.stack(axes, 5)
	local setAxis: { [string]: (number, number?) -> () } = {}
	for order, axis in AXES do
		setAxis[axis] = TrialsPanel.newAxis(axes, axis, SIDE, order)
	end
	local train = BoardKit.key(side, "Train", 14)
	train.button.Activated:Connect(function()
		if not (atLectern and prepared == best) then -- what it asks for stands there already
			choose(best)
		else
			TrialsPanel.close()
		end
	end)
	local advice = UiKit.text(side, "Advice", 13, false, C.muted)
	advice.TextWrapped = true
	advice.TextXAlignment, advice.TextYAlignment = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top

	-- Two pages: the trials, and what there is to find.
	local tabs = {} :: { [string]: BoardKit.Key }
	for index, id in PAGES do
		local tab = BoardKit.key(inside, `Tab{id}`, 14)
		tab.button.ZIndex = 7
		tab.button.LayoutOrder = index
		tab.button.Activated:Connect(function()
			TrialsPanel.turnTo(id)
		end)
		tabs[id] = tab
	end

	-- What there is to find, in its groups: a line for each, and those one has not been to lead there.
	local explore = Instance.new("Frame")
	explore.Name = "Explore"
	explore.BackgroundTransparency = 1
	explore.Visible = false
	explore.Parent = inside
	local rank = UiKit.text(explore, "Rank", 15, true, C.gold)
	local pulseLine = UiKit.text(explore, "Pulse", 13, false, C.muted)
	local tip = UiKit.text(explore, "Tip", 13, false, C.muted)
	tip.TextXAlignment = Enum.TextXAlignment.Right
	tip.Text = UptownStrings.get("explore.tip")
	local list = Instance.new("ScrollingFrame") -- on a phone held upright it is longer than the page
	list.Name = "List"
	list.BackgroundTransparency, list.BorderSizePixel = 1, 0
	list.ScrollBarThickness, list.ScrollBarImageColor3 = 4, C.gold
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = explore
	local leads: { [string]: boolean } = {} -- where a click leads to, as the page was last drawn
	local rows: { [string]: TextButton } = {}
	local heads: { [string]: { frame: Frame, tally: TextLabel } } = {}
	for _, group in GROUPS do
		local head = Instance.new("Frame")
		head.Name = group
		head.BackgroundTransparency = 1
		head.Parent = list
		local mark = Instance.new("Frame")
		mark.Name = "Sign"
		mark.BackgroundTransparency = 1
		mark.Size = UDim2.fromOffset(20, 20)
		mark.Parent = head
		BrassKit.skin(mark, function(layer, size, theme)
			BoardKit.sign(layer, group, size.X / 2, size.Y / 2, size.X * 0.9, theme.gold, 1)
		end)
		local word = UiKit.text(head, "Word", 13, true, C.gold)
		word.Text = UptownStrings.get(`explore.group.{group}`)
		word.Position, word.Size, word.TextWrapped = UDim2.fromOffset(25, 0), UDim2.new(1, -70, 0, 20), false
		local tally = UiKit.text(head, "Tally", 12, false, C.muted)
		tally.TextXAlignment, tally.Size = Enum.TextXAlignment.Right, UDim2.new(1, -4, 0, 20)
		local under = Instance.new("Frame")
		under.BorderSizePixel, under.BackgroundColor3, under.BackgroundTransparency = 0, C.gold, 0.55
		under.Position, under.Size = UDim2.fromOffset(0, 21), UDim2.new(1, -4, 0, 1)
		under.Parent = head
		heads[group] = { frame = head, tally = tally }
	end
	for _, entry in ExplorationRules.Entries do
		local row = Instance.new("TextButton")
		row.Name = entry.id
		row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel = BoardKit.NAVY_LIGHT, 1, 0
		row.FontFace, row.TextSize = UiKit.Medium, 13
		row.TextXAlignment, row.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Center
		row.TextWrapped, row.LineHeight, row.AutoButtonColor = true, 0.95, false
		row.Parent = list
		row:GetPropertyChangedSignal("GuiState"):Connect(function()
			row.BackgroundTransparency = if leads[entry.id] and row.GuiState ~= Enum.GuiState.Idle then 0.2 else 1
		end)
		row.Activated:Connect(function()
			if leads[entry.id] then
				AscensionGuide.wants = entry.id
				Courier.setLead(nil)
				TrialsPanel.close()
			end
		end)
		rows[entry.id] = row
	end
	local home = UiKit.text(list, "Home", 13, false, C.muted)

	-- One group below the other from `y` on, in this many columns. Returns where it ends.
	local function putGroup(group: string, x: number, y: number, width: number, columns: number, high: number): number
		local head = heads[group].frame
		head.Position, head.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(width, 24)
		local ids = {}
		for _, entry in ExplorationRules.Entries do
			if entry.group == group then
				table.insert(ids, entry.id)
			end
		end
		local deep, each = math.ceil(#ids / columns), width / columns
		for index, id in ids do
			rows[id].Position = UDim2.fromOffset(x + ((index - 1) // deep) * each, y + 26 + ((index - 1) % deep) * high)
			rows[id].Size = UDim2.fromOffset(each - 4, high - 1)
		end
		return y + 26 + deep * high
	end

	-- The trials.
	type Card = { frame: Frame, picture: Frame, name: TextLabel, marks: TextLabel, best: TextLabel, needs: TextLabel, go: BoardKit.Key, redraw: () -> () }
	local cards: { [string]: Card } = {}
	local lit: string? = nil -- the card that glows: what stands in the chamber, or what would help most
	for _, trial in TRIALS do
		local frame = Instance.new("Frame")
		frame.Name = trial
		frame.BackgroundTransparency = 1
		frame.Parent = inside
		local redrawCard = BoardKit.card(frame, function()
			return if lit == trial then "LIT" else "CARD"
		end)
		local picture = Instance.new("Frame")
		picture.Name = "Picture"
		picture.BackgroundTransparency = 1
		picture.Parent = frame
		BrassKit.skin(picture, function(layer, size, theme)
			TrialsPanel.picture(layer, trial, size.X, theme)
		end)
		local name = UiKit.text(frame, "Name", 16, true)
		name.Text = UptownStrings.get(`training.{trial}.name`)
		local marks = UiKit.text(frame, "Marks", 20, true, C.gold)
		local record = UiKit.text(frame, "Best", 13, false, C.muted)
		local needs = UiKit.text(frame, "Needs", 12, false, C.muted)
		local go = BoardKit.key(frame, "Go", 13)
		go.button.Activated:Connect(function()
			choose(trial)
		end)
		cards[trial] = { frame = frame, picture = picture, name = name, marks = marks, best = record, needs = needs, go = go, redraw = redrawCard }
	end

	local openedAt: Vector3? = nil
	local wasTall: boolean? = nil
	local function arrange(tall: boolean): boolean
		if tall == wasTall then
			return false
		end
		wasTall = tall
		local size = if tall then TALL else IN
		panel.Size = UDim2.fromOffset(size.X + 32, size.Y + 28)
		local wide = if tall then TALL.X else SIDE - 12
		side.Size = UDim2.fromOffset(wide, if tall then 184 else IN.Y)
		dial.Size = if tall then UDim2.fromOffset(112, 112) else UDim2.fromOffset(134, 134)
		dial.Position = if tall then UDim2.fromOffset(0, 28) else UDim2.fromOffset((wide - 134) / 2, 28)
		axes.Position = if tall then UDim2.fromOffset(126, 26) else UDim2.fromOffset(0, 172)
		axes.Size = if tall then UDim2.fromOffset(wide - 126, 118) else UDim2.fromOffset(wide, 118)
		train.button.Position, train.button.Size = UDim2.fromOffset(0, if tall then 148 else 304), UDim2.fromOffset(wide, if tall then 36 else 44)
		advice.Visible = not tall
		advice.Position, advice.Size = UDim2.fromOffset(0, 356), UDim2.fromOffset(wide, 52)
		for order, id in PAGES do
			tabs[id].button.Size = UDim2.fromOffset(if tall then 138 else 170, 32)
			tabs[id].button.Position = if tall then UDim2.fromOffset((order - 1) * 144, 190) else UDim2.fromOffset(SIDE + 6 + (order - 1) * 178, 0)
		end
		close.button.Position = if tall then UDim2.new(1, 2, 0, 190) else UDim2.new(1, 2, 0, 0)
		explore.Position = if tall then UDim2.fromOffset(0, 228) else UDim2.fromOffset(SIDE + 6, TOP)
		explore.Size = if tall then UDim2.fromOffset(TALL.X, TALL.Y - 228) else UDim2.fromOffset(IN.X - SIDE - 6, IN.Y - TOP)
		rank.Position, rank.Size = UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 22)
		pulseLine.Position, pulseLine.Size = UDim2.new(0, 4, 1, -20), UDim2.new(if tall then 1 else 0.5, -8, 0, 18)
		tip.Visible = not tall
		tip.Position, tip.Size = UDim2.new(0.5, 0, 1, -20), UDim2.new(0.5, -4, 0, 18)
		list.Position, list.Size = UDim2.fromOffset(0, 26), UDim2.new(1, 0, 1, -48)
		if tall then
			local y, across = 0, TALL.X - 10
			for _, group in GROUPS do
				y = putGroup(group, 0, y, across, if group == "PLACE" then 2 else 1, 32) + 8
			end
			home.Position, home.Size = UDim2.fromOffset(0, y - 8), UDim2.fromOffset(across, 26)
			list.CanvasSize = UDim2.fromOffset(0, y + 20)
		else
			local y = putGroup("PLACE", 0, 0, 286, 2, 26)
			y = putGroup("STONE", 0, y + 8, 286, 2, 30)
			local deep = putGroup("FIND", 296, 0, 206, 1, 32)
			local last = putGroup("MEETING", 512, putGroup("TRIAL", 512, 0, 140, 1, 32) + 8, 140, 1, 26) -- clear of the bar
			home.Position, home.Size = UDim2.fromOffset(512, last), UDim2.fromOffset(140, 26)
			list.CanvasSize = UDim2.fromOffset(0, math.max(y, deep, last + 26))
		end
		for index, trial in TRIALS do
			local card = cards[trial]
			local middle = if tall then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			card.name.TextXAlignment, card.marks.TextXAlignment, card.best.TextXAlignment = middle, middle, middle
			card.needs.TextXAlignment = middle
			local go = card.go.button
			if tall then
				card.frame.Position, card.frame.Size = UDim2.fromOffset(0, 228 + (index - 1) * (ROW + 5)), UDim2.fromOffset(TALL.X, ROW)
				card.picture.Position, card.picture.Size = UDim2.fromOffset(9, 7), UDim2.fromOffset(52, 52)
				card.name.Position, card.name.Size = UDim2.fromOffset(72, 4), UDim2.new(1, -78, 0, 18)
				card.marks.Position, card.marks.Size = UDim2.fromOffset(72, 21), UDim2.new(1, -78, 0, 20)
				card.best.Position, card.best.Size = UDim2.fromOffset(72, 41), UDim2.new(1, -196, 0, 15)
				card.needs.Position, card.needs.Size = UDim2.fromOffset(10, 60), UDim2.new(1, -136, 0, 30)
				go.Position, go.Size = UDim2.new(1, -120, 1, -43), UDim2.fromOffset(112, 36)
			else
				card.frame.Position, card.frame.Size = UDim2.fromOffset(SIDE + 6 + (index - 1) * (CARD + GAP), TOP), UDim2.fromOffset(CARD, IN.Y - TOP)
				card.picture.Position, card.picture.Size = UDim2.fromOffset((CARD - 112) / 2, 16), UDim2.fromOffset(112, 112)
				card.name.Position, card.name.Size = UDim2.fromOffset(8, 136), UDim2.new(1, -16, 0, 38)
				card.marks.Position, card.marks.Size = UDim2.fromOffset(8, 176), UDim2.new(1, -16, 0, 24)
				card.best.Position, card.best.Size = UDim2.fromOffset(8, 202), UDim2.new(1, -16, 0, 32)
				card.needs.Position, card.needs.Size = UDim2.fromOffset(8, 238), UDim2.new(1, -16, 0, 66)
				go.Position, go.Size = UDim2.new(0, 12, 1, -52), UDim2.new(1, -24, 0, 40)
			end
		end
		return true
	end

	local function showExplore(flags: any)
		local found, all = ExplorationRules.count(flags)
		local own = ExplorationRules.title(flags)
		rank.Text = UptownStrings.get("explore.count", { count = tostring(found), all = tostring(all) }) .. (if own then "  ·  " .. UptownStrings.get(own) else "")
		for _, group in GROUPS do
			local some, most = ExplorationRules.count(flags, group)
			heads[group].tally.Text = UptownStrings.get("explore.tally", { count = tostring(some), all = tostring(most) })
		end
		for _, entry in ExplorationRules.Entries do
			local has, row = ExplorationRules.has(flags, entry), rows[entry.id]
			local hidden = not has and (entry.group == "FIND" or entry.group == "STONE")
			local text = (if has then " ●  " else " ○  ") .. UptownStrings.get(if hidden then `ex.{entry.id}.hint` else `ex.{entry.id}`)
			if entry.group == "TRIAL" then
				local record = TrainingRules.record(flags, entry.id :: any).best
				text ..= if record then "\n       " .. UptownStrings.get("explore.best", { seconds = string.format("%.1f", record) }) else ""
			elseif entry.id == "PULSE" and has then
				text ..= `  ×{flags[ExplorationRules.PULSE]}`
			elseif entry.id == "RAY" and has then
				text ..= `  ×{flags[RayRules.FLAG]}`
			end
			row.Text = text
			leads[entry.id] = ExplorationRules.leadOf(flags, entry) ~= nil
			row.TextColor3 = if has then C.gold elseif leads[entry.id] then C.cream else C.muted
		end
		home.Text = " ♥  " .. UptownStrings.get("explore.home", { count = tostring(flags["asc.saved"] or 0) })
		local board = PulseRules.read(GravityTown)
		if board then
			local left = math.max(0, math.ceil(board.till - workspace:GetServerTimeNow()))
			pulseLine.Text = UptownStrings.get(`pulse.board.{board.phase}`, { time = string.format("%d:%02d", left // 60, left % 60) })
		end
	end

	return function(fit, view)
		if not panel.Visible or view == nil then
			openedAt = nil
			return
		end
		local root = LocalAvatar.getRoot()
		if root then
			openedAt = openedAt or root.Position
			if (root.Position - openedAt).Magnitude > AWAY then -- whoever walks on has read enough
				TrialsPanel.close()
				return
			end
		end
		local tall = fit.compact and fit.portrait
		local turned = arrange(tall)
		local wanted = (if tall then TALL else IN) + Vector2.new(32, 28 + BoardKit.CREST)
		fitScale.Scale = math.min((fit.size.X - 12) / wanted.X, (fit.size.Y - (if fit.compact then 8 else 150)) / wanted.Y, if fit.compact then 1 else 1.25)
		panel.Position = UDim2.new(0.5, 0, 0.5, math.round((BoardKit.CREST / 2) * fitScale.Scale) + (if fit.compact then 0 else 14))
		if turned then
			redraw() -- a phone that is turned may keep the size of the dial by chance, and not its scale
		end
		local snapshot = view.snapshot :: any
		local mine = TrialsPanel.axesOf(snapshot)
		for _, axis in AXES do
			setAxis[axis]((mine :: any)[axis])
		end
		if mine.index ~= shownIndex and arc then
			shownIndex = mine.index
			number.Text = tostring(mine.index)
			local points = {}
			for _, point in BrassKit.arcPoints(dialSize / 2, dialSize / 2, dialSize / 2 - DIAL, -135, -135 + 270 * math.max(mine.index, 1) / Preparation.MOST) do
				table.insert(points, Path2DControlPoint.new(UDim2.fromOffset(point.X, point.Y)))
			end
			arc:SetControlPoints(points)
		end
		local flags = snapshot.flags or {}
		atLectern = root ~= nil and TrainingRules.isInChamber(root.Position, TrainingRules.WALK)
		local field = snapshot.field
		prepared = if field and field.session then field.session.mode else nil
		local axis
		best, axis = SessionPlan.recommend(flags, mine)
		train.show(UptownStrings.get(`trials.train.{axis}`), "CREAM", "NEXT")
		advice.Text = UptownStrings.get("trials.recommend", { trial = UptownStrings.get(`training.{best}.name`), reason = UptownStrings.get(`recommend.{axis}`) })
		for id, tab in tabs do
			tab.show(UptownStrings.get(`tab.{id}`), if id == page then "LIT" else "DARK")
		end
		explore.Visible = page == "EXPLORE"
		for _, card in cards do
			card.frame.Visible = page == "TRIALS"
		end
		if page == "EXPLORE" then
			showExplore(flags)
			return
		end
		local now = prepared or best
		if now ~= lit then
			local before = lit
			lit = now
			for _, trial in { before or now, now } do
				cards[trial].redraw()
			end
		end
		local canHook = Players.LocalPlayer:GetAttribute("CanHook") == true
		for _, trial in TrainingRules.Modes do
			local record, card = TrainingRules.record(flags, trial), cards[trial]
			card.marks.Text = if record.mastered then UptownStrings.get("trials.mastered") else AscensionGuide.pips(record.clean, TrainingRules.MASTERY)
			card.best.Text = if record.best then UptownStrings.get("trials.best", { seconds = string.format("%.1f", record.best) }) else UptownStrings.get("trials.new")
			local needs, has = SessionPlan.needs(trial, canHook)
			card.needs.Text = UptownStrings.get(if needs and not has then needs else `session.skill.{trial}`)
			card.needs.TextColor3 = if has then C.muted else C.redText
			if atLectern and prepared == trial then
				card.go.show(UptownStrings.get("session.clear"), "DARK", "RESET")
			else
				card.go.show(UptownStrings.get(if atLectern then "session.prepare" else "trials.go"), if trial == lit then "CREAM" else "DARK", "NEXT")
			end
		end
		local ready, guardian = EncounterRules.read("GUARDIAN", { mine }), cards.GUARDIAN
		guardian.needs.Text = UptownStrings.get(if ready.advice then `advice.{ready.advice}` else "advice.READY")
		guardian.marks.Text = UptownStrings.get(`ready.{ready.band}`)
		guardian.best.Text = UptownStrings.get("trials.guardian")
		guardian.go.show(UptownStrings.get("trials.go"), if lit == "GUARDIAN" then "CREAM" else "DARK", "NEXT")
	end
end

return TrialsPanel
