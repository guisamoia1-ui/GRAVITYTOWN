--!strict
-- PartyPanel: the Gravity Party on the screen (GT-DPLAY11). One page, closed by default: four places with a portrait, the
-- Gravity Index and its three axes, and what may be done about each. Before the training guardian the same page also says
-- what the encounter asks for, on the axes themselves, and lets a player begin alone at any time. Beside it: small frames of
-- the others while a party lasts, and a sign over a friend who is down. All of it follows from the server's state (Party,
-- Encounters); nothing here decides a number.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local EncounterRules = require(GravityTown:WaitForChild("EncounterRules"))
local PartyRules = require(GravityTown:WaitForChild("PartyRules"))
local Preparation = require(GravityTown:WaitForChild("Preparation"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local BoardKit = require(script.Parent.BoardKit)
local Courier = require(script.Parent.Courier)
local TrialsPanel = require(script.Parent.TrialsPanel)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local ID = "GUARDIAN"
local MOST = PartyRules.MOST
local AXES = { "force", "control", "endurance" }
local CARD, HIGH, GAP, SIDE = 148, 288, 10, 184
local TALL_CARD, TALL_HIGH = Vector2.new(158, 216), 128 -- on a phone held upright: two rows of two, the encounter above them
local PORTRAIT = 76
local ROWS = 4 -- names in the list of an open place
local AWAY = 14 -- studs from where the page of an encounter was opened
local BANDS = { READY = Color3.fromHex("5fbf7a"), PREPARE = Color3.fromHex("e0a23c"), UNKNOWN = Color3.fromHex("8fa3a3") }

type Member = { id: number, name: string, index: number?, force: number?, control: number?, endurance: number?, till: number?, state: string? }
type Portrait = { frame: Frame, set: (id: number?, name: string, isLeader: boolean, ring: Color3?) -> () }

local PartyPanel = {}

local panel: Frame
local isEncounter = false
local openedAt: Vector3? = nil
local listAt: number? = nil -- the open place whose list is shown

function PartyPanel.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

function PartyPanel.close()
	panel.Visible = false
	listAt, openedAt = nil, nil
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

function PartyPanel.open(encounter: boolean?)
	if panel == nil then
		return
	end
	isEncounter, openedAt, listAt = encounter == true, nil, nil
	panel.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = panel:FindFirstChild(if isEncounter then "Train" else "Invite", true) :: GuiObject?
	end
end

function PartyPanel.toggle()
	if PartyPanel.isOpen() then
		PartyPanel.close()
	else
		PartyPanel.open(false)
	end
end

-- Parts ----------------------------------------------------------------------------------------------------------------

local function crown(layer: Frame, x: number, y: number, size: number, theme: BrassKit.Theme)
	for index = -1, 1 do
		BrassKit.triangle(layer, x + index * size * 0.3 - size * 0.17, y - size * (if index == 0 then 0.42 else 0.3), size * 0.34, "UP", theme.gold, 8)
	end
	BrassKit.bar(layer, x, y + size * 0.1, size * 0.92, size * 0.24, 0, theme.gold, 8)
end

-- A face in a brass ring; the first letter of the name where there is no picture of it.
local function newPortrait(parent: Instance, size: number): Portrait
	local frame = Instance.new("Frame")
	frame.Name = "Portrait"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(size, size)
	frame.Parent = parent
	local ringPart: GuiObject? = nil
	BrassKit.skin(frame, function(layer, area, theme)
		local m = area.X / 2
		BrassKit.disc(layer, m, m, m, theme.line, 1)
		BrassKit.gradient(BrassKit.disc(layer, m, m, m - 1, Color3.new(1, 1, 1), 2), BrassKit.metalOf(theme), 55)
		ringPart = BrassKit.disc(layer, m, m, m - area.X * 0.055, theme.teal, 3)
		BrassKit.disc(layer, m, m, m - area.X * 0.095, theme.tealDeep, 4)
	end)
	local letter = UiKit.text(frame, "Letter", math.floor(size * 0.42), true)
	letter.TextXAlignment, letter.Size, letter.ZIndex = Enum.TextXAlignment.Center, UDim2.fromScale(1, 1), 5
	local face = Instance.new("ImageLabel")
	face.Name = "Face"
	face.BackgroundTransparency = 1
	face.AnchorPoint = Vector2.new(0.5, 0.5)
	face.Position = UDim2.fromScale(0.5, 0.5)
	face.Size = UDim2.fromScale(0.8, 0.8)
	face.ZIndex = 6
	face.Parent = frame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = face
	local mark = Instance.new("Frame")
	mark.Name = "Leader"
	mark.BackgroundTransparency = 1
	mark.Size = UDim2.fromOffset(size * 0.42, size * 0.3)
	mark.AnchorPoint = Vector2.new(0.5, 0.62)
	mark.Position = UDim2.fromScale(0.5, 0)
	mark.ZIndex = 8
	mark.Visible = false
	mark.Parent = frame
	BrassKit.skin(mark, function(layer, area, theme)
		crown(layer, area.X / 2, area.Y * 0.62, area.X * 0.86, theme)
	end)
	local shown: number? = -1
	return {
		frame = frame,
		set = function(id, name, isLeader, ring)
			if shown ~= id then
				shown = id
				face.Image = if id and id > 0 then `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150` else ""
			end
			letter.Text = string.upper(utf8.char(utf8.codepoint(if name == "" then "?" else name, 1)))
			mark.Visible = isLeader
			if ringPart then
				(ringPart :: any).BackgroundColor3 = ring or C.plateLight
			end
		end,
	}
end

local function newChip(parent: Instance): TextLabel
	local chip = UiKit.text(parent, "Chip", 12, true)
	chip.TextXAlignment = Enum.TextXAlignment.Center
	chip.BackgroundTransparency = 0
	chip.TextWrapped = false
	chip.TextColor3 = Color3.fromHex("10272a")
	UiKit.round(chip, 6)
	return chip
end

local function request(action: string, id: any?)
	Courier.request(action, if id == nil then "" else tostring(id))
end

local function healthOf(player: Player?): number?
	local character = if player then player.Character else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return if humanoid then math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1) else nil
end

-- The state, read ------------------------------------------------------------------------------------------------------

local function axesOf(member: Member): Preparation.Axes | false
	if member.force == nil or member.control == nil or member.endurance == nil or member.index == nil then
		return false
	end
	return { force = member.force, control = member.control, endurance = member.endurance, index = member.index }
end

type Now = { members: { Member }, leader: number?, isLeader: boolean, sent: { Member }, call: any, answers: { [number]: string } }

local function read(snapshot: any): Now
	local field = snapshot.field or {}
	local party, encounter = field.party, field.encounter
	local me = Players.LocalPlayer
	local members: { Member } = if party then party.members or {} else {}
	if #members == 0 then
		local mine = TrialsPanel.axesOf(snapshot)
		members = { { id = me.UserId, name = me.DisplayName, index = mine.index, force = mine.force, control = mine.control, endurance = mine.endurance } }
	end
	local answers = {}
	local call = if encounter and encounter.state == "CALL" then encounter else nil
	for _, entry in if call then call.answers else {} do
		answers[entry.id] = entry.answer
	end
	local leader = if party then party.leader else nil
	return { members = members, leader = leader, isLeader = leader == nil or leader == me.UserId, sent = if party then party.sent or {} else {}, call = call, answers = answers }
end

-- Whom somebody could ask: everybody here who is neither in the party nor asked already.
local function candidates(now: Now): { Player }
	local taken = {}
	for _, list in { now.members, now.sent } do
		for _, member in list do
			taken[member.id] = true
		end
	end
	local list = {}
	for _, player in Players:GetPlayers() do
		if not taken[player.UserId] then
			table.insert(list, player)
		end
	end
	table.sort(list, function(a, b)
		return string.lower(a.DisplayName) < string.lower(b.DisplayName)
	end)
	return list
end

-- The page -------------------------------------------------------------------------------------------------------------

function PartyPanel.create(gui: ScreenGui): (fit: ScreenFit.Fit, view: Courier.View?) -> ()
	local inside
	panel, inside = BoardKit.page(gui, "PartyPanel", "PEOPLE")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.52)
	panel.Active, panel.Visible, panel.ZIndex = true, false, 6
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local heading, title = BoardKit.heading(inside, "Title", 17)
	heading.Position = UDim2.fromOffset(0, 6)
	local close = BoardKit.key(inside, "Close", 16)
	close.button.AnchorPoint = Vector2.new(1, 0)
	close.button.Position, close.button.Size, close.button.ZIndex = UDim2.new(1, 2, 0, -2), UDim2.fromOffset(34, 32), 8
	close.show("X", "DARK")
	close.button.Activated:Connect(PartyPanel.close)

	-- The encounter: what it is, and what is missing.
	local side = Instance.new("Frame")
	side.Name = "Encounter"
	side.BackgroundTransparency = 1
	side.Parent = inside
	local picture = Instance.new("Frame")
	picture.Name = "Picture"
	picture.BackgroundTransparency = 1
	picture.Parent = side
	BrassKit.skin(picture, function(layer, size, theme)
		TrialsPanel.picture(layer, ID, size.X, theme)
	end)
	local band = newChip(side)
	band.TextSize = 15
	local advice = UiKit.text(side, "Advice", 14, true)
	local note = UiKit.text(side, "Note", 12, false, C.muted)
	note.Text = UptownStrings.get("trials.guardian")
	for _, label in { advice, note } do
		label.TextXAlignment, label.TextYAlignment = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top
	end

	-- The places.
	type Card = {
		frame: Frame, portrait: Portrait, name: TextLabel, index: TextLabel, chip: TextLabel, act: BoardKit.Key, bars: Frame, state: BoardKit.State, redraw: () -> (),
		axes: { [string]: (number, number?) -> () }, list: Frame, rows: { TextButton }, empty: TextLabel, plus: TextLabel, member: Member?, people: { Player },
	}
	local cards: { Card } = {}
	for place = 1, MOST do
		local frame = Instance.new("Frame")
		frame.Name = `Place{place}`
		frame.BackgroundTransparency = 1
		frame.Parent = inside
		local portrait = newPortrait(frame, PORTRAIT)
		local name = UiKit.text(frame, "Name", 15, true)
		name.TextXAlignment, name.TextWrapped, name.TextTruncate = Enum.TextXAlignment.Center, false, Enum.TextTruncate.AtEnd
		local index = UiKit.text(frame, "Index", 13, true, C.gold)
		index.TextXAlignment = Enum.TextXAlignment.Center
		local bars = Instance.new("Frame")
		bars.Name = "Axes"
		bars.BackgroundTransparency = 1
		bars.Parent = frame
		UiKit.stack(bars, 2)
		local axes = {}
		for order, axis in AXES do
			axes[axis] = TrialsPanel.newAxis(bars, axis, 0, order, true)
		end
		local plus = UiKit.text(frame, "Plus", 44, true, C.muted)
		plus.TextXAlignment, plus.Text = Enum.TextXAlignment.Center, "+"
		local act = BoardKit.key(frame, "Invite", 13)
		local list = Instance.new("Frame")
		list.Name = "People"
		list.BackgroundTransparency = 1
		list.Position, list.Size = UDim2.fromOffset(8, 8), UDim2.new(1, -16, 1, -54)
		list.Parent = frame
		UiKit.stack(list, 5)
		local empty = UiKit.text(list, "Empty", 13, false, C.muted)
		empty.Text, empty.LayoutOrder = UptownStrings.get("party.nobody"), 99
		empty.AutomaticSize = Enum.AutomaticSize.Y
		local card: Card = { frame = frame, portrait = portrait, name = name, index = index, chip = newChip(frame), act = act, bars = bars, axes = axes, list = list, rows = {}, empty = empty, plus = plus, member = nil, people = {}, state = "CARD", redraw = function() end }
		card.redraw = BoardKit.card(frame, function()
			return card.state
		end)
		for row = 1, ROWS do
			local entry = UiKit.button(list, `Person{row}`, 13)
			entry.Size, entry.LayoutOrder, entry.TextTruncate = UDim2.new(1, 0, 0, 34), row, Enum.TextTruncate.AtEnd
			entry.Activated:Connect(function()
				local person = card.people[row]
				if person then
					request("PARTY_INVITE", person.UserId)
					listAt = nil
				end
			end)
			card.rows[row] = entry
		end
		act.button.Activated:Connect(function()
			local member = card.member
			if member == nil then
				listAt = if listAt == place then nil else place
			elseif member.till then
				request("PARTY_CANCEL", member.id)
			else
				request("PARTY_LEAD", member.id)
			end
		end)
		cards[place] = card
	end

	-- What the whole party does.
	local function key(name: string, handler: () -> ()): BoardKit.Key
		local new = BoardKit.key(inside, name, 15)
		new.button.Activated:Connect(handler)
		return new
	end
	local state: Now? = nil
	local solo = key("Solo", function()
		request(ID, "SOLO")
	end)
	local team = key("Team", function()
		request(ID, if state and state.call then "GO" else "TEAM")
	end)
	local leave = key("Leave", function()
		request("PARTY_LEAVE")
	end)
	local train = key("Train", function() -- the index, and what it recommends
		PartyPanel.close()
		TrialsPanel.open()
	end)

	local function arrange(tall: boolean): Vector2
		side.Visible = isEncounter
		local top = 36
		if tall then
			side.Position, side.Size = UDim2.fromOffset(0, top), UDim2.fromOffset(2 * TALL_CARD.X + GAP, TALL_HIGH - 8)
			picture.Position, picture.Size = UDim2.fromOffset(0, 4), UDim2.fromOffset(112, 112)
			band.Position, band.Size = UDim2.fromOffset(124, 8), UDim2.new(1, -124, 0, 26)
			advice.Position, advice.Size = UDim2.fromOffset(124, 40), UDim2.new(1, -124, 0, 52)
			note.Position, note.Size = UDim2.fromOffset(124, 96), UDim2.new(1, -124, 0, 18)
		else
			side.Position, side.Size = UDim2.fromOffset(0, top), UDim2.fromOffset(SIDE - 14, HIGH)
			picture.Position, picture.Size = UDim2.fromOffset((SIDE - 14 - 128) / 2, 0), UDim2.fromOffset(128, 128)
			band.Position, band.Size = UDim2.fromOffset(0, 138), UDim2.new(1, 0, 0, 28)
			advice.Position, advice.Size = UDim2.fromOffset(0, 174), UDim2.new(1, 0, 0, 54)
			note.Position, note.Size = UDim2.fromOffset(0, 236), UDim2.new(1, 0, 0, 48)
		end
		local first = if not isEncounter then Vector2.new(0, top) elseif tall then Vector2.new(0, top + TALL_HIGH) else Vector2.new(SIDE, top)
		local wide, high = if tall then TALL_CARD.X else CARD, if tall then TALL_CARD.Y else HIGH
		for place, card in cards do
			local column, row = if tall then (place - 1) % 2 else place - 1, if tall then (place - 1) // 2 else 0
			card.frame.Position = UDim2.fromOffset(first.X + column * (wide + GAP), first.Y + row * (high + GAP))
			card.frame.Size = UDim2.fromOffset(wide, high)
			local small = if tall then 46 else PORTRAIT
			card.portrait.frame.Size = UDim2.fromOffset(small, small)
			card.portrait.frame.Position = if tall then UDim2.fromOffset(10, 14) else UDim2.fromOffset((wide - small) / 2, 16)
			local left, middle = if tall then 62 else 8, if tall then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			card.name.TextXAlignment, card.index.TextXAlignment = middle, middle
			card.name.Position, card.name.Size = UDim2.fromOffset(left, if tall then 16 else 98), UDim2.new(1, -left - 8, 0, 19)
			card.index.Position, card.index.Size = UDim2.fromOffset(left, if tall then 38 else 117), UDim2.new(1, -left - 8, 0, 17)
			card.chip.Position, card.chip.Size = UDim2.fromOffset(8, if tall then 68 else 139), UDim2.new(1, -16, 0, 20)
			card.bars.Position, card.bars.Size = UDim2.fromOffset(10, if tall then 94 else 163), UDim2.new(1, -20, 0, 80)
			card.plus.Position, card.plus.Size = UDim2.new(0, 0, 0.5, -48), UDim2.new(1, 0, 0, 60)
			card.act.button.Position, card.act.button.Size = UDim2.new(0, 10, 1, -44), UDim2.new(1, -20, 0, 34)
		end
		local width = (if tall then 2 else MOST) * (wide + GAP) - GAP + (if isEncounter and not tall then SIDE else 0)
		local below = first.Y + (if tall then 2 * (high + GAP) else high + GAP) + 2
		local shown = {}
		for _, item in { leave.button, team.button, solo.button, train.button } do
			if item.Visible then
				table.insert(shown, item)
			end
		end
		local each = math.min(210, (width - (#shown - 1) * GAP) / math.max(#shown, 1))
		for index, item in shown do
			item.Size = UDim2.fromOffset(each, 42)
			item.Position = UDim2.fromOffset(width - (#shown - index + 1) * (each + GAP) + GAP, below)
		end
		return Vector2.new(width + 32, below + (if #shown > 0 then 42 else -GAP) + 28)
	end

	local function fill(now: Now, reading: EncounterRules.Reading?)
		local alone = candidates(now)
		local places: { Member } = table.clone(now.members)
		for _, invite in now.sent do
			table.insert(places, invite)
		end
		for place, card in cards do
			local member = places[place]
			card.member = member
			local isOpen = member == nil
			local choosing = isOpen and listAt == place
			for _, item in { card.portrait.frame, card.name, card.index, card.chip, card.bars } :: { GuiObject } do
				item.Visible = not isOpen
			end
			card.plus.Visible = isOpen and not choosing
			card.list.Visible = choosing
			if choosing then
				card.people = alone
				for row, entry in card.rows do
					entry.Visible = alone[row] ~= nil
					entry.Text = if alone[row] then alone[row].DisplayName else ""
				end
				card.empty.Visible = #alone == 0
			end
			local look: BoardKit.State = if isOpen and place > #places + 1 then "EMPTY" elseif member and member.id == Players.LocalPlayer.UserId then "LIT" else "CARD"
			if look ~= card.state then
				card.state = look
				card.redraw()
			end
			if member == nil then
				card.act.button.Visible = now.isLeader and place == #places + 1
				card.act.show(UptownStrings.get(if choosing then "party.back" else "party.invite"), "DARK")
				continue
			end
			card.portrait.set(member.id, member.name, member.id == now.leader, nil)
			card.name.Text = member.name
			card.bars.Visible = member.index ~= nil
			card.index.Text = if member.index then UptownStrings.get("party.index", { index = tostring(member.index) }) else ""
			for _, axis in AXES do
				card.axes[axis]((member :: any)[axis] or 0, if reading then (reading.needs.each :: any)[axis] else nil)
			end
			local word, color = nil :: string?, BANDS.UNKNOWN
			local answered = now.answers[member.id]
			if member.till then
				word = UptownStrings.get("party.asked", { seconds = tostring(math.max(0, math.ceil(member.till - workspace:GetServerTimeNow()))) })
			elseif answered == "ASKED" then
				word = UptownStrings.get("party.waiting")
			elseif answered == "NO" then
				word = UptownStrings.get("party.stays")
			elseif reading and reading.members[place] then
				local mine = reading.members[place]
				word, color = UptownStrings.get(`ready.{mine.band}`), (BANDS :: any)[mine.band]
			end
			card.chip.Visible = word ~= nil
			card.chip.Text, card.chip.BackgroundColor3 = word or "", color
			local isMe = member.id == Players.LocalPlayer.UserId
			card.act.button.Visible = member.till ~= nil or (now.isLeader and now.leader ~= nil and not isMe)
			card.act.show(UptownStrings.get(if member.till then "party.cancel" else "party.lead"), "DARK")
		end
	end

	local frames = PartyPanel.frames(gui)

	return function(fit, view)
		local snapshot = if view then view.snapshot :: any else nil
		if snapshot == nil then
			panel.Visible = false
			return
		end
		local now = read(snapshot)
		state = now
		frames(fit, now, panel.Visible)
		if not panel.Visible then
			return
		end
		local fight = snapshot.field and snapshot.field.encounter
		if fight and fight.state == "FIGHT" then
			PartyPanel.close()
			return
		end
		local root = LocalAvatar.getRoot()
		if root and isEncounter then
			openedAt = openedAt or root.Position
			if (root.Position - (openedAt :: Vector3)).Magnitude > AWAY then
				PartyPanel.close()
				return
			end
		end
		local reading: EncounterRules.Reading? = nil
		if isEncounter then
			local team = {}
			for _, member in now.members do
				table.insert(team, axesOf(member))
			end
			reading = EncounterRules.read(ID, team)
			local known = reading :: EncounterRules.Reading
			band.Text, band.BackgroundColor3 = UptownStrings.get(`ready.{known.band}`), (BANDS :: any)[known.band]
			advice.Text = UptownStrings.get(if known.advice then `advice.{known.advice}` else `advice.{known.band}`)
		end
		title.Text = if isEncounter then UptownStrings.get("training.GUARDIAN.name") else UptownStrings.get("party.title")
		local together = #now.members > 1
		-- The next step is the cream one: to train while something is missing, to begin when nothing is. Neither is ever shut.
		local ready = reading ~= nil and reading.band == "READY"
		solo.button.Visible, train.button.Visible = isEncounter, isEncounter
		solo.show(UptownStrings.get(if ready or together then "party.solo" else "party.anyway"), if ready and not together then "CREAM" else "DARK", "NEXT")
		train.show(UptownStrings.get(if ready then "party.train.small" else "party.train"), if ready then "DARK" else "CREAM", "NEXT")
		leave.show(UptownStrings.get("party.leave"), "DARK")
		team.button.Visible = isEncounter and together and now.isLeader
		if team.button.Visible then
			local yes = 0
			for _, word in now.answers do
				yes += if word == "YES" then 1 else 0
			end
			team.show(if now.call then UptownStrings.get("party.go", { count = tostring(yes), all = tostring(#now.members) }) else UptownStrings.get("party.call"), if ready then "CREAM" else "DARK", "NEXT")
		end
		leave.button.Visible = together
		local tall = fit.compact and fit.portrait
		local wanted = arrange(tall)
		panel.Size = UDim2.fromOffset(wanted.X, wanted.Y)
		scale.Scale = math.min((fit.size.X - 12) / wanted.X, (fit.size.Y - (if fit.compact then 8 else 150)) / (wanted.Y + BoardKit.CREST), if fit.compact then 1 else 1.2)
		panel.Position = UDim2.new(0.5, 0, 0.5, math.round((BoardKit.CREST / 2) * scale.Scale) + (if fit.compact then 0 else 14))
		fill(now, reading)
	end
end

-- The others, small, while the party lasts: under the card on a wide screen, a row of faces on a phone.
function PartyPanel.frames(gui: ScreenGui): (fit: ScreenFit.Fit, now: Now, hidden: boolean) -> ()
	type Small = { frame: Frame, portrait: Portrait, name: TextLabel, index: TextLabel, health: Frame, fill: Frame }
	local list: { Small } = {}
	for place = 1, MOST - 1 do
		local frame = UiKit.plate(gui, `Party{place}`)
		frame.Visible = false
		local portrait = newPortrait(frame, 38)
		local name = UiKit.text(frame, "Name", 13, true)
		name.TextWrapped, name.TextTruncate = false, Enum.TextTruncate.AtEnd
		local index = UiKit.text(frame, "Index", 12, true, C.gold)
		index.TextXAlignment = Enum.TextXAlignment.Right
		local health = Instance.new("Frame")
		health.Name = "Health"
		health.BorderSizePixel = 0
		health.BackgroundColor3 = Color3.fromHex("0a2526")
		health.Parent = frame
		UiKit.round(health, 3)
		local fill = Instance.new("Frame")
		fill.BorderSizePixel = 0
		fill.Parent = health
		UiKit.round(fill, 3)
		list[place] = { frame = frame, portrait = portrait, name = name, index = index, health = health, fill = fill }
	end
	-- Over a friend who is down.
	local signs: { [number]: BillboardGui } = {}
	local function sign(id: number, player: Player?)
		local character = if player then player.Character else nil
		local head = if character then character:FindFirstChild("Head") else nil
		local isDown = player ~= nil and player:GetAttribute("Down") == true and head ~= nil
		local board = signs[id]
		if isDown and board == nil then
			board = Instance.new("BillboardGui")
			board.Name = "HelpSign"
			board.Size = UDim2.fromOffset(120, 34)
			board.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
			board.AlwaysOnTop = true
			board.ResetOnSpawn = false
			local chip = newChip(board)
			chip.Size, chip.TextSize, chip.Text, chip.BackgroundColor3 = UDim2.fromScale(1, 1), 16, UptownStrings.get("party.help"), BANDS.PREPARE
			board.Parent = gui.Parent
			signs[id] = board
		end
		if board then
			board.Enabled = isDown
			board.Adornee = head :: BasePart?
		end
	end

	return function(fit, now, hidden)
		local others = {}
		local seen = {}
		for _, member in now.members do
			if member.id ~= Players.LocalPlayer.UserId then
				table.insert(others, member)
				seen[member.id] = true
			end
		end
		for id, board in signs do
			if not seen[id] then
				board:Destroy()
				signs[id] = nil
			end
		end
		for place, small in list do
			local member = others[place]
			small.frame.Visible = member ~= nil and not hidden and not (fit.compact and fit.portrait == false and fit.map == nil)
			if member == nil then
				continue
			end
			local player = Players:GetPlayerByUserId(member.id)
			sign(member.id, player)
			local share, isDown = healthOf(player), player ~= nil and player:GetAttribute("Down") == true
			small.portrait.set(member.id, member.name, member.id == now.leader, if isDown then BANDS.PREPARE else nil)
			small.name.Text = if isDown then UptownStrings.get("party.down") else member.name
			small.name.TextColor3 = if isDown then BANDS.PREPARE else C.cream
			small.index.Text = if member.index then tostring(member.index) else ""
			small.fill.Size = UDim2.fromScale(share or 0, 1)
			small.fill.BackgroundColor3 = if (share or 1) < 0.35 then Color3.fromRGB(232, 78, 62) else Color3.fromRGB(110, 214, 150)
			if fit.compact then
				small.frame.BackgroundTransparency = 1
				for _, stroke in small.frame:GetChildren() do
					if stroke:IsA("UIStroke") then
						stroke.Enabled = false
					end
				end
				small.frame.Size = UDim2.fromOffset(34, 42)
				small.portrait.frame.Size, small.portrait.frame.Position = UDim2.fromOffset(32, 32), UDim2.fromOffset(1, 0)
				small.name.Visible, small.index.Visible = false, false
				small.health.Position, small.health.Size = UDim2.fromOffset(2, 35), UDim2.fromOffset(30, 5)
				local map = fit.map
				local right = if map then map.Min.X - 8 else fit.size.X - 12
				if fit.portrait and map then -- the card and the map share the first row, the menu hangs under the map: under that
					small.frame.Position = UDim2.fromOffset(fit.size.X - ScreenFit.GAP - 38, map.Max.Y + ScreenFit.MENU + 14 + (place - 1) * 48)
				else
					small.frame.Position = UDim2.fromOffset(right - place * 38, if map then map.Min.Y + 4 else 8)
				end
			else
				small.frame.Size = UDim2.fromOffset(190, 46)
				small.portrait.frame.Position = UDim2.fromOffset(4, 4)
				small.name.Position, small.name.Size = UDim2.fromOffset(50, 6), UDim2.new(1, -84, 0, 17)
				small.index.Position, small.index.Size = UDim2.new(1, -36, 0, 6), UDim2.fromOffset(26, 17)
				small.health.Position, small.health.Size = UDim2.fromOffset(50, 29), UDim2.new(1, -60, 0, 8)
				small.frame.Position = UDim2.new(0, 18, 0.5, -120 + (place - 1) * 54)
			end
		end
	end
end

return PartyPanel
