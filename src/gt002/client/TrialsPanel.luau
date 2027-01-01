--!strict
-- TrialsPanel: the lectern of the Institute as a page: on the left the Gravity Index of this player with its three axes and
-- what it recommends, on the right either the trials as pictures, with what each needs, what was won in it and a button that
-- prepares the chamber for it (or leads there), or the list of what there is to find on the island. Everything on it follows
-- from the last state of the server (Preparation, TrainingRules, SessionPlan, ExplorationRules); closed by default.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local EncounterRules = require(GravityTown:WaitForChild("EncounterRules"))
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local Preparation = require(GravityTown:WaitForChild("Preparation"))
local PulseRules = require(GravityTown:WaitForChild("PulseRules"))
local SessionPlan = require(GravityTown:WaitForChild("SessionPlan"))
local TrainingRules = require(GravityTown:WaitForChild("TrainingRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local AscensionGuide = require(script.Parent.AscensionGuide)
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local SIDE, CARD, GAP = 190, 158, 10
local WIDTH, HEIGHT = 28 + SIDE + 4 * (CARD + GAP), 408
local TALL = Vector2.new(350, 640) -- a phone held upright: the cards are rows
local TOP = 40 -- under the two tabs
local ROW = 98
local AWAY = 9 -- studs
local TRIALS = { "FLIGHT", "VECTORS", "HOOK", "GUARDIAN" }
local PAGES = { "TRIALS", "EXPLORE" }
local AXES = { "force", "control", "endurance" }
local AXIS_COLORS = { force = Color3.fromHex("e2714a"), control = Color3.fromHex("5fe6d4"), endurance = Color3.fromHex("8fd08a") }

local TrialsPanel = {}

TrialsPanel.AXIS_COLORS = AXIS_COLORS

local panel: Frame
local fitScale: UIScale

local function ellipse(x: number, y: number, wide: number, high: number, turn: number?): { Vector2 }
	local points, angle = {}, math.rad(turn or 0)
	for step = 0, 24 do
		local a = step / 24 * math.pi * 2
		local u, v = math.cos(a) * wide, math.sin(a) * high
		table.insert(points, Vector2.new(x + u * math.cos(angle) - v * math.sin(angle), y + u * math.sin(angle) + v * math.cos(angle)))
	end
	return points
end

-- What a trial is, without a word: rings above each other, a room with an arrow on every wall, an eye in its orbits.
function TrialsPanel.picture(layer: Frame, trial: string, size: number, theme: BrassKit.Theme)
	local m = size / 2
	BrassKit.disc(layer, m, m, m, theme.line, 1)
	BrassKit.disc(layer, m, m, m - 2, theme.tealDeep, 2)
	if trial == "FLIGHT" then
		for index, high in { 0.78, 0.54, 0.3 } do
			BrassKit.line(layer, ellipse(m, size * high, size * (0.3 - index * 0.03), size * 0.085), size * 0.035, if index == 3 then theme.gold else AXIS_COLORS.control, 4)
		end
		BrassKit.arrow(layer, m, size * 0.52, size * 0.5, true, theme.cream, 5)
	elseif trial == "VECTORS" then
		local a, b = size * 0.25, size * 0.75
		local s = size * 0.09
		local front = { Vector2.new(a - s, a + s), Vector2.new(b - s, a + s), Vector2.new(b - s, b + s), Vector2.new(a - s, b + s), Vector2.new(a - s, a + s) }
		local back = { Vector2.new(a + s, a - s), Vector2.new(b + s, a - s), Vector2.new(b + s, b - s), Vector2.new(a + s, b - s), Vector2.new(a + s, a - s) }
		BrassKit.line(layer, back, size * 0.022, theme.metalDark, 3)
		BrassKit.line(layer, front, size * 0.032, theme.gold, 4)
		for index = 1, 4 do
			BrassKit.line(layer, { front[index], back[index] }, size * 0.022, theme.metalDark, 3)
		end
		for _, entry in { { m - s, b + s * 0.1, "DOWN" }, { b - s * 1.9, m + s, "RIGHT" }, { a + s * 0.0, m + s, "LEFT" }, { m - s, a + s * 1.9, "UP" } } do
			BrassKit.triangle(layer, entry[1] :: number, entry[2] :: number, size * 0.12, entry[3] :: string, AXIS_COLORS.control, 5)
		end
	elseif trial == "HOOK" then
		for index, at in { { 0.3, 0.74 }, { 0.68, 0.52 }, { 0.36, 0.3 } } do -- three ledges above each other, and the cable to the next
			BrassKit.line(layer, { Vector2.new(size * (at[1] - 0.13), size * at[2]), Vector2.new(size * (at[1] + 0.13), size * at[2]) }, size * 0.055, if index == 3 then theme.gold else AXIS_COLORS.control, 4)
		end
		BrassKit.line(layer, { Vector2.new(size * 0.32, size * 0.7), Vector2.new(size * 0.64, size * 0.54) }, size * 0.02, theme.cream, 3)
		BrassKit.line(layer, { Vector2.new(size * 0.66, size * 0.48), Vector2.new(size * 0.42, size * 0.33) }, size * 0.02, theme.cream, 3)
		BrassKit.hook(layer, m, size * 0.5, size * 0.3, theme, 6)
	else
		BrassKit.line(layer, ellipse(m, m, size * 0.4, size * 0.13, 24), size * 0.032, theme.gold, 3)
		BrassKit.line(layer, ellipse(m, m, size * 0.4, size * 0.13, -40), size * 0.026, theme.metalDark, 3)
		BrassKit.disc(layer, m, m, size * 0.21, theme.cream, 4)
		BrassKit.disc(layer, m, m, size * 0.14, theme.gold, 5)
		BrassKit.disc(layer, m, m, size * 0.105, AXIS_COLORS.control, 6)
		BrassKit.disc(layer, m, m, size * 0.045, theme.line, 7)
	end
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
		GuiService.SelectedObject = panel:FindFirstChild("Go", true) :: GuiObject?
	end
end

function TrialsPanel.toggle()
	if TrialsPanel.isOpen() then
		TrialsPanel.close()
	else
		TrialsPanel.open()
	end
end

-- One axis: its name, a bar, its number. Also used on the cards of a party.
function TrialsPanel.newAxis(parent: Instance, axis: string, width: number, order: number, small: boolean?): (value: number, needed: number?) -> ()
	local row = Instance.new("Frame")
	row.Name = axis
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, if small then 25 else 38)
	row.LayoutOrder = order
	row.Parent = parent
	local name = UiKit.text(row, "Name", 14, true, C.muted)
	name.Text = UptownStrings.get(`axis.{axis}`)
	name.Size = UDim2.new(1, -26, 0, if small then 16 else 17)
	name.TextWrapped = false
	local value = UiKit.text(row, "Value", 15, true)
	value.TextXAlignment = Enum.TextXAlignment.Right
	value.Size = UDim2.new(1, 0, 0, if small then 16 else 17)
	local track = Instance.new("Frame")
	track.BackgroundColor3 = Color3.fromHex("0a2526")
	track.BorderSizePixel = 0
	track.Position = UDim2.fromOffset(0, if small then 18 else 21)
	track.Size = UDim2.new(1, 0, 0, if small then 6 else 10)
	track.Parent = row
	UiKit.round(track, 5)
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = (AXIS_COLORS :: any)[axis]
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
	panel = UiKit.plate(gui, "TrialsPanel")
	panel.BackgroundTransparency = 0.08
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.52)
	panel.Active, panel.Visible, panel.ZIndex = true, false, 6
	UiKit.pad(panel, 14, 12)
	fitScale = Instance.new("UIScale")
	fitScale.Parent = panel

	local close = UiKit.button(panel, "Close", 16)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position, close.Size, close.Text, close.ZIndex = UDim2.new(1, 4, 0, -4), UDim2.fromOffset(34, 34), "X", 8
	close.Activated:Connect(TrialsPanel.close)

	-- The index: a dial, and what it is made of.
	local side = Instance.new("Frame")
	side.Name = "Index"
	side.BackgroundTransparency = 1
	side.Parent = panel
	local title = UiKit.text(side, "Title", 15, true, C.gold)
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
		BrassKit.disc(layer, middle, middle, middle - 7, theme.tealDeep, 3)
		BrassKit.line(layer, BrassKit.arcPoints(middle, middle, middle - 15, -135, 135), 7, theme.teal, 4)
		arc = BrassKit.line(layer, BrassKit.arcPoints(middle, middle, middle - 15, -135, -134), 7, AXIS_COLORS.control, 5)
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

	local advice = UiKit.text(side, "Advice", 13, true, C.gold)
	advice.TextWrapped = true
	advice.TextYAlignment = Enum.TextYAlignment.Top

	-- Two pages: the trials, and what there is to find.
	local page, tabs = "TRIALS", {} :: { [string]: TextButton }
	for index, id in PAGES do
		local tab = UiKit.button(panel, `Tab{id}`, 14)
		tab.Text = UptownStrings.get(`tab.{id}`)
		tab.ZIndex = 7
		tab.LayoutOrder = index
		tab.Activated:Connect(function()
			page = id
		end)
		tabs[id] = tab
	end

	-- What there is to find: a line for each, and those one has not been to lead there.
	local explore = Instance.new("Frame")
	explore.Name = "Explore"
	explore.BackgroundTransparency = 1
	explore.Visible = false
	explore.Parent = panel
	local rank = UiKit.text(explore, "Rank", 15, true, C.gold)
	local pulseLine = UiKit.text(explore, "Pulse", 13, false, C.muted)
	local entries: { TextButton } = {}
	local leads: { [string]: boolean } = {} -- where a click leads to, as the page was last drawn
	for order, entry in ExplorationRules.Entries do
		local row = UiKit.button(explore, entry.id, 13)
		row.BackgroundTransparency = 1
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextTruncate = Enum.TextTruncate.AtEnd
		row.Activated:Connect(function()
			if leads[entry.id] then
				AscensionGuide.wants = entry.id
				Courier.setLead(nil)
				TrialsPanel.close()
			end
		end)
		entries[order] = row
	end

	-- The trials.
	type Card = { frame: Frame, picture: Frame, name: TextLabel, marks: TextLabel, best: TextLabel, needs: TextLabel, go: TextButton }
	local cards: { [string]: Card } = {}
	local atLectern, prepared = false, nil :: string?
	for _, trial in TRIALS do
		local frame = UiKit.plate(panel, trial)
		frame.BackgroundColor3 = C.plateLight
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
		local best = UiKit.text(frame, "Best", 13, false, C.muted)
		local needs = UiKit.text(frame, "Needs", 12, false, C.muted)
		local go = UiKit.button(frame, "Go", 15)
		go.BackgroundColor3 = C.green
		go.Text = UptownStrings.get("trials.go")
		go.Activated:Connect(function()
			if trial ~= "GUARDIAN" and atLectern then -- in the chamber: it is set up, or put away again
				AscensionGuide.wants = nil
				Courier.request("TRAIN", if prepared == trial then "CLEAR" else `SET_{trial}`)
			else
				AscensionGuide.wants = trial
				Courier.setLead(nil)
			end
			TrialsPanel.close()
		end)
		cards[trial] = { frame = frame, picture = picture, name = name, marks = marks, best = best, needs = needs, go = go }
	end

	local openedAt: Vector3? = nil
	local wasTall: boolean? = nil
	local function arrange(tall: boolean): boolean
		if tall == wasTall then
			return false
		end
		wasTall = tall
		local compact = tall
		panel.Size = if tall then UDim2.fromOffset(TALL.X, TALL.Y) else UDim2.fromOffset(WIDTH, HEIGHT)
		side.Position = UDim2.fromOffset(0, 0)
		side.Size = if tall then UDim2.fromOffset(TALL.X - 28, 164) else UDim2.fromOffset(SIDE - 12, HEIGHT - 24)
		dial.Size = if tall then UDim2.fromOffset(112, 112) else UDim2.fromOffset(142, 142)
		dial.Position = if tall then UDim2.fromOffset(0, 24) else UDim2.fromOffset((SIDE - 12 - 142) / 2, 28)
		axes.Position = if tall then UDim2.fromOffset(128, 26) else UDim2.fromOffset(0, 184)
		axes.Size = if tall then UDim2.fromOffset(TALL.X - 28 - 128, 130) else UDim2.fromOffset(SIDE - 12, 130)
		advice.Position = if tall then UDim2.fromOffset(0, 146) else UDim2.fromOffset(0, 322)
		advice.Size = if tall then UDim2.fromOffset(TALL.X - 28, 18) else UDim2.fromOffset(SIDE - 12, 60)
		for order, id in PAGES do
			tabs[id].Size = UDim2.fromOffset(if tall then 150 else 150, 30)
			tabs[id].Position = if tall then UDim2.fromOffset((order - 1) * 156, 166) else UDim2.fromOffset(SIDE + 6 + (order - 1) * 158, 0)
		end
		explore.Position = if tall then UDim2.fromOffset(0, 200) else UDim2.fromOffset(SIDE + 6, TOP)
		explore.Size = if tall then UDim2.fromOffset(TALL.X - 28, TALL.Y - 224) else UDim2.fromOffset(4 * (CARD + GAP) - GAP, HEIGHT - 24 - TOP)
		rank.Position, rank.Size = UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 20)
		pulseLine.Position, pulseLine.Size = UDim2.new(0, 4, 1, -20), UDim2.new(1, -8, 0, 18)
		local columns = if tall then 2 else 3
		local rows = math.ceil(#entries / columns)
		local high = math.min(28, math.floor((explore.Size.Y.Offset - 48) / rows))
		for order, row in entries do
			row.Position = UDim2.new(((order - 1) // rows) / columns, 0, 0, 24 + ((order - 1) % rows) * high)
			row.Size = UDim2.new(1 / columns, -6, 0, high - 4)
		end
		for index, trial in TRIALS do
			local card = cards[trial]
			local middle = if compact then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			card.name.TextXAlignment, card.marks.TextXAlignment, card.best.TextXAlignment = middle, middle, middle
			card.needs.TextXAlignment = middle
			if tall then
				card.frame.Position, card.frame.Size = UDim2.fromOffset(0, 202 + (index - 1) * (ROW + 6)), UDim2.fromOffset(TALL.X - 28, ROW)
				card.picture.Position, card.picture.Size = UDim2.fromOffset(8, 6), UDim2.fromOffset(56, 56)
				card.name.Position, card.name.Size = UDim2.fromOffset(72, 4), UDim2.new(1, -78, 0, 18)
				card.marks.Position, card.marks.Size = UDim2.fromOffset(72, 21), UDim2.new(1, -78, 0, 20)
				card.best.Position, card.best.Size = UDim2.fromOffset(72, 41), UDim2.new(1, -78, 0, 15)
				card.needs.Position, card.needs.Size = UDim2.fromOffset(10, 63), UDim2.new(1, -132, 0, 31)
				card.go.Position, card.go.Size = UDim2.new(1, -116, 1, -42), UDim2.fromOffset(108, 36)
			else
				card.frame.Position, card.frame.Size = UDim2.fromOffset(SIDE + 6 + (index - 1) * (CARD + GAP), TOP), UDim2.fromOffset(CARD, HEIGHT - 24 - TOP)
				card.picture.Position, card.picture.Size = UDim2.fromOffset((CARD - 112) / 2, 12), UDim2.fromOffset(112, 112)
				card.name.Position, card.name.Size = UDim2.fromOffset(8, 130), UDim2.new(1, -16, 0, 38)
				card.marks.Position, card.marks.Size = UDim2.fromOffset(8, 168), UDim2.new(1, -16, 0, 24)
				card.best.Position, card.best.Size = UDim2.fromOffset(8, 194), UDim2.new(1, -16, 0, 32)
				card.needs.Position, card.needs.Size = UDim2.fromOffset(8, 228), UDim2.new(1, -16, 0, 56)
				card.go.Position, card.go.Size = UDim2.new(0, 14, 1, -48), UDim2.new(1, -28, 0, 38)
			end
		end
		return true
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
		local wanted = if tall then TALL else Vector2.new(WIDTH, HEIGHT)
		fitScale.Scale = math.min((fit.size.X - 16) / wanted.X, (fit.size.Y - (if fit.compact then 12 else 150)) / wanted.Y, if fit.compact then 1 else 1.25)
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
			for _, point in BrassKit.arcPoints(dialSize / 2, dialSize / 2, dialSize / 2 - 15, -135, -135 + 270 * math.max(mine.index, 1) / Preparation.MOST) do
				table.insert(points, Path2DControlPoint.new(UDim2.fromOffset(point.X, point.Y)))
			end
			arc:SetControlPoints(points)
		end
		local flags = snapshot.flags or {}
		atLectern = root ~= nil and TrainingRules.isInChamber(root.Position, TrainingRules.WALK)
		local field = snapshot.field
		prepared = if field and field.session then field.session.mode else nil
		local best, axis = SessionPlan.recommend(flags, mine)
		advice.Text = UptownStrings.get("trials.recommend", { trial = UptownStrings.get(`training.{best}.name`), reason = UptownStrings.get(`recommend.{axis}`) })
		for id, tab in tabs do
			tab.BackgroundColor3 = if id == page then C.green else C.plateLight
		end
		explore.Visible = page == "EXPLORE"
		for _, card in cards do
			card.frame.Visible = page == "TRIALS"
		end
		if page == "EXPLORE" then
			local found, all = ExplorationRules.count(flags)
			local title = ExplorationRules.title(flags)
			rank.Text = UptownStrings.get("explore.count", { count = tostring(found), all = tostring(all) }) .. (if title then "  ·  " .. UptownStrings.get(title) else "")
			for order, entry in ExplorationRules.Entries do
				local has, row = ExplorationRules.has(flags, entry), entries[order]
				local hidden = not has and (entry.group == "FIND" or entry.group == "STONE")
				row.Text = (if has then "  ●  " else "  ○  ") .. UptownStrings.get(if hidden then `ex.{entry.id}.hint` else `ex.{entry.id}`)
				leads[entry.id] = ExplorationRules.leadOf(flags, entry) ~= nil
				row.TextColor3 = if has then C.gold elseif leads[entry.id] then C.cream else C.muted
			end
			local board = PulseRules.read(GravityTown)
			if board then
				local left = math.max(0, math.ceil(board.till - workspace:GetServerTimeNow()))
				pulseLine.Text = UptownStrings.get(`pulse.board.{board.phase}`, { time = string.format("%d:%02d", left // 60, left % 60) })
			end
			return
		end
		local canHook = LocalAvatar.getRoot() ~= nil and game:GetService("Players").LocalPlayer:GetAttribute("CanHook") == true
		for _, trial in TrainingRules.Modes do
			local record, card = TrainingRules.record(flags, trial), cards[trial]
			card.marks.Text = if record.mastered then UptownStrings.get("trials.mastered") else AscensionGuide.pips(record.clean, TrainingRules.MASTERY)
			card.best.Text = if record.best then UptownStrings.get("trials.best", { seconds = string.format("%.1f", record.best) }) else UptownStrings.get("trials.new")
			local needs, has = SessionPlan.needs(trial, canHook)
			card.needs.Text = UptownStrings.get(if needs and not has then needs else `session.skill.{trial}`)
			card.needs.TextColor3 = if has then C.muted else C.redText
			card.go.Text = UptownStrings.get(if not atLectern then "trials.go" elseif prepared == trial then "session.clear" else "session.prepare")
			card.go.BackgroundColor3 = if not has or (atLectern and prepared == trial) then C.plateLight else C.green
		end
		for trial, card in cards do
			card.name.TextColor3 = if trial == best then C.gold else C.cream
		end
		local ready, guardian = EncounterRules.read("GUARDIAN", { mine }), cards.GUARDIAN
		guardian.needs.Text = UptownStrings.get(if ready.advice then `advice.{ready.advice}` else "advice.READY")
		guardian.marks.Text = UptownStrings.get(`ready.{ready.band}`)
		guardian.best.Text = UptownStrings.get("trials.guardian")
	end
end

return TrialsPanel
