--!strict
-- AdventureHud: what the screen adds for the adventure: the strike (mouse, shoulder button, or a button for the thumb while
-- something is near), the health while it is not whole, the edge of the screen after a hit, and the words for what the server
-- said was done. Also the bell of a training field: it rings for the one who stands in it, where the city's own stays silent.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local LocalField = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("LocalField"))
local Strings = require(ReplicatedStorage.GravityLab:WaitForChild("Strings"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CreatureRules = require(GravityTown:WaitForChild("CreatureRules"))
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local PulseRules = require(GravityTown:WaitForChild("PulseRules"))
local RayRules = require(GravityTown:WaitForChild("RayRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local DisplayClock = require(lab:WaitForChild("DisplayClock"))
local FieldGauge = require(lab:WaitForChild("FieldGauge"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local ArtRig = require(script.Parent.ArtRig)
local AscensionGuide = require(script.Parent.AscensionGuide)
local Audio = require(script.Parent.Audio)
local Courier = require(script.Parent.Courier)
local CreatureLook = require(script.Parent.CreatureLook)
local FightView = require(script.Parent.FightView)
local Nudge = require(script.Parent.Nudge)
local RayLook = require(script.Parent.RayLook)
local Reveal = require(script.Parent.Reveal)
local Stride = require(script.Parent.Stride)
local Toasts = require(script.Parent.Toasts)
local TrialMarks = require(script.Parent.TrialMarks)
local TurnWave = require(script.Parent.TurnWave)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local FIGHT_STUDS = 46 -- a creature this near is worth a request, and a button for the thumb
local PULSE_SECONDS = 0.42
local PULSE_RINGS = 4 -- a wide one before the palm, and three that run to the core and get smaller (board GT-P03-BOSS-01, panel 04)
local PALM = 2.5 -- studs before the body
local PULSE_STUDS = 760 -- from the deck of the Orbital Pulse: further away it is only seen in the sky
local RAY_AGAIN = 240 -- seconds until the same words about the ray may be said again
local WORD_SECONDS = 0.7
local EDGE_SECONDS = 0.55
local TEAL = Color3.fromRGB(95, 230, 212)

type NewAction = (name: string, keys: { Enum.KeyCode }, handler: () -> ()) -> InputAction
type Say = (heading: string, text: string, good: boolean, seconds: number?) -> ()
type Found = (id: string, group: string, name: string, tally: string) -> ()

local AdventureHud = {}

AdventureHud.isBlocked = function(): boolean -- replaced: is a page or a look open?
	return false
end

-- The strike ---------------------------------------------------------------------------------------------------------

local struckAt = -math.huge
local pulse: { ArtRig.Rig } = {}
local pulseFrom: CFrame = CFrame.identity
local pulseFar = 9 -- studs to what is struck

local function overButton(): boolean
	if UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse then
		return false
	end
	local gui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local at = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
	for _, item in if gui then gui:GetGuiObjectsAtPosition(at.X, at.Y) else {} do
		if item:IsA("GuiButton") and item.Active then
			return true
		end
	end
	return false
end

function AdventureHud.strike()
	local root = LocalAvatar.getRoot()
	local now = os.clock()
	if root == nil or now - struckAt < CreatureRules.Strike.Cooldown or AdventureHud.isBlocked() or root:GetAttribute("GT_State") == "RECOVERING" then
		return
	end
	struckAt = now
	Stride.strike()
	Audio.play("STRIKE")
	local way = root.CFrame.LookVector
	local at, far = CreatureLook.nearest(root.Position)
	if at and far < CreatureRules.Strike.Range + 6 then
		local to = at - root.Position
		way = if to.Magnitude > 0.5 then to.Unit else way
		pulseFar = math.clamp(to.Magnitude - 2, 5, 13)
	else
		pulseFar = 9
	end
	pulseFrom = CFrame.lookAt(root.Position + Vector3.new(0, 0.6, 0), root.Position + Vector3.new(0, 0.6, 0) + way)
	if far < FIGHT_STUDS then
		Courier.request("STRIKE", "")
	end
end

local function drawPulse()
	local age = (os.clock() - struckAt) / PULSE_SECONDS
	while age < 1 and #pulse < PULSE_RINGS do
		table.insert(pulse, ArtRig.new("TrialRing", workspace))
	end
	for index, ring in pulse do
		local isPalm = index == 1
		local share = if isPalm then math.clamp(age, 0, 1) else math.clamp(age * 1.45 - (index - 2) * 0.15, 0, 1)
		local isSeen = share > 0 and share < 1
		local opened = 1 - (1 - share) ^ 3
		ArtRig.fade(ring, if isSeen then 0.15 + 0.85 * share * share else 1)
		ArtRig.place(
			ring,
			if isSeen then pulseFrom * CFrame.new(0, 0, if isPalm then -PALM else -PALM - (pulseFar - PALM) * share) else CFrame.new(0, -4000, 0),
			if isPalm then 0.12 + 0.3 * opened else 0.26 - 0.13 * share
		)
	end
end

-- The bell of a training field -------------------------------------------------------------------------------------

local lastPull: Vector3?, announced, beats = nil, 0, 0

local function ringField(field: LocalField.Field?)
	if field == nil then
		lastPull, announced, beats = nil, 0, 0
		return
	end
	if lastPull and lastPull ~= field.pull then
		Audio.play(if field.kind == "VECTOR" then "FIELD_TURN" elseif field.pull.Y > 0 then "FIELD_UP" else "FIELD_DOWN")
		Audio.duck("MUSIC", 0.45, 1.6)
		TurnWave.turn(field.pull.Y > 0, false)
		beats = 0
	end
	lastPull = field.pull
	if field.remaining < math.huge then
		local left = math.ceil(field.remaining)
		if left <= 3 and left > 0 and left ~= beats then
			if beats == 0 and left == 3 then
				Audio.play("FIELD_WARN")
			else
				Audio.play("CLOCK_BEAT")
			end
			beats = left
		end
	else
		beats = 0
	end
end

-- What the server said ---------------------------------------------------------------------------------------------

local function seconds(value: number): string
	return string.format("%.1f", value)
end

-- The guardian: short words over the fight, and a line where something is over.
local function encounter(say: Say, word: (string, Color3) -> (), data: any)
	local event = data.event
	if event == "CALL" then
		Audio.play("PAGE")
	elseif event == "START" then
		Audio.play("CREATURE_WAKES")
		word(UptownStrings.get("encounter.START"), C.gold)
	elseif event == "PULSE" then
		word(UptownStrings.get("encounter.PULSE"), C.gold)
	elseif event == "DOWN" then
		word(UptownStrings.get("encounter.DOWN"), C.redText)
	elseif event == "UP" then
		word(UptownStrings.get("encounter.UP"), TEAL)
	elseif event == "HELPED" then
		Audio.play("STEP_DONE")
		word(UptownStrings.get("encounter.HELPED", { name = data.name or "" }), TEAL)
	elseif event == "COMES" or event == "STAYS" then
		say("", UptownStrings.get(`encounter.{event}`, { name = data.name or "" }), event == "COMES")
	elseif event == "WON" then
		Audio.play("MASTERY")
		say(UptownStrings.get("encounter.WON"), UptownStrings.get(if data.count > 1 then "encounter.WON.team" else "encounter.WON.solo", { seconds = seconds(data.seconds) }), true, Toasts.SECONDS.long)
	elseif event == "LOST" then
		say(UptownStrings.get("encounter.LOST"), UptownStrings.get("encounter.LOST.about"), false, Toasts.SECONDS.long)
	elseif event ~= "FRIEND_DOWN" then
		say("", UptownStrings.get(`encounter.{event}`), false)
	end
end

local function hear(say: Say, found: Found, word: (string, Color3) -> (), flash: () -> ())
	Courier.onNotice(function(kind, data)
		if kind == "ASCENSION" then
			if data.event == "STEP" then
				TrialMarks.take()
				Audio.play("STEP_DONE")
				say(UptownStrings.get(`asc.{data.id}.done`), UptownStrings.get(`asc.{data.id}.won`), true, Toasts.SECONDS.good)
				if data.id == "HOOK" and #Players:GetPlayers() > 1 then -- once, and only where there is somebody
					local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
					say("", UptownStrings.get("party.hint", { key = if touch then "☰" else "[P]" }), true, Toasts.SECONDS.good)
				end
			elseif data.event == "MARK" then
				TrialMarks.take()
			end
		elseif kind == "STABILIZER" then -- what is heard and seen of it, GearLook does
			local key = if data.on then "stabilizer.ON" else "stabilizer.OFF"
			say(UptownStrings.get(key), UptownStrings.get(`{key}.line`), true, Toasts.SECONDS.good)
		elseif kind == "REVEAL" then
			Reveal.play(data.id)
			if data.id == "ORBIT" then
				say(UptownStrings.get("orbit.won"), UptownStrings.get("orbit.won.about"), true, Toasts.SECONDS.long)
			end
		elseif kind == "TRAINING" then
			if data.event == "MARK" then
				TrialMarks.take()
			elseif data.event == "START" then
				Audio.play("TRIAL_GO")
			elseif data.event == "PREPARED" then
				Audio.play("PAGE")
				say(UptownStrings.get(`training.{data.trial}.name`), UptownStrings.get("session.prepared"), true, Toasts.SECONDS.good)
			elseif data.event == "DONE" then
				TrialMarks.take()
				Audio.play(if data.mastered then "MASTERY" else "STEP_DONE")
				local medal = UptownStrings.get(`medal.{data.medal}`)
				say(
					UptownStrings.get(if data.mastered then "training.mastered" else "training.done", { trial = UptownStrings.get(`training.{data.trial}.name`) }),
					UptownStrings.get(if data.best then "training.result.best" else "training.result", { medal = medal, seconds = seconds(data.seconds), marks = AscensionGuide.pips(data.clean, 3) }),
					true,
					Toasts.SECONDS.long
				)
			elseif data.event == "LATE" then
				say("", UptownStrings.get("training.late"), false)
			end
		elseif kind == "FOUND" then
			Audio.play("STEP_DONE")
			local words = { count = tostring(data.count), all = tostring(data.all) }
			found(data.id, data.group, UptownStrings.get(`ex.{data.id}`), UptownStrings.get(`explore.found.{data.group}`, words))
		elseif kind == "LOOKED" then
			Audio.play("PAGE")
			local key = if data.id == "STARMAP" then "starmap" else `ex.{data.id}`
			say(UptownStrings.get(`{key}.title`), UptownStrings.get(`{key}.line`), true, Toasts.SECONDS.long)
		elseif kind == "ROOF" then
			if data.event == "MARK" then
				TrialMarks.take()
			elseif data.event == "START" then
				TrialMarks.take()
				Audio.play("TRIAL_GO")
				word(UptownStrings.get("roof.START"), C.gold)
			elseif data.event == "DONE" then
				TrialMarks.take()
				Audio.play("MASTERY")
				word(UptownStrings.get("roof.DONE", { seconds = seconds(data.seconds) }), C.gold)
			else
				say("", UptownStrings.get("roof.LATE"), false)
			end
		elseif kind == "PULSE" then
			if data.event == "ANCHOR" then
				TrialMarks.take()
				word(UptownStrings.get("pulse.ANCHOR", { marks = AscensionGuide.pips(data.done, 3) }), TEAL)
			elseif data.event == "WON" then
				Audio.play("MASTERY")
				say(UptownStrings.get("pulse.WON"), UptownStrings.get(if data.together > 1 then "pulse.WON.team" else "pulse.WON.solo", { times = tostring(data.times) }), true, Toasts.SECONDS.long)
			elseif data.event == "JOINED" then
				Audio.play("TRIAL_GO")
			else
				say("", UptownStrings.get(`pulse.{data.event}`), false)
			end
		elseif kind == "RAY" then
			if data.event == "WON" then
				Audio.play("MASTERY")
				local words = { times = tostring(data.times), count = tostring(data.count), all = tostring(data.all) }
				say(UptownStrings.get("ray.WON"), UptownStrings.get(if data.first then "ray.WON.first" elseif data.together > 1 then "ray.WON.team" else "ray.WON.solo", words), true, Toasts.SECONDS.long)
			else
				say("", UptownStrings.get(`ray.{data.event}`), data.event == "WATCHED")
			end
		elseif kind == "ADRIFT" then
			if data.event == "TAKEN" then
				Audio.play("CARGO_TAKE")
				Stride.give(0.5)
			elseif data.event == "BACK" then
				TrialMarks.take()
				Audio.play("STEP_DONE")
				word(UptownStrings.get("adrift.BACK", { marks = AscensionGuide.pips(data.count, data.all) }), TEAL)
			elseif data.event == "DONE" then
				TrialMarks.take()
				Audio.play("MASTERY")
				say(UptownStrings.get("adrift.DONE"), UptownStrings.get("adrift.DONE.about"), true, Toasts.SECONDS.long)
			else
				say("", UptownStrings.get(`adrift.{data.event}`), false)
			end
		elseif kind == "RESCUE" then
			if data.event == "TAKEN" then
				Audio.play("CARGO_TAKE")
				Stride.give(0.5)
			elseif data.event == "SAVED" then
				Audio.play("STEP_DONE")
				say(UptownStrings.get("rescue.saved"), UptownStrings.get("rescue.saved.about"), true, Toasts.SECONDS.good)
			elseif data.event == "LOST" then
				say("", UptownStrings.get("rescue.apart"), false)
			end
		elseif kind == "PARTY" then
			if data.event == "ASKED" then
				Audio.play("PAGE")
			else
				say("", UptownStrings.get(`party.{data.event}`, { name = data.name or "" }), data.event == "JOINED")
			end
		elseif kind == "ENCOUNTER" then
			encounter(say, word, data)
		elseif kind == "FIGHT" then
			if data.event == "HURT" then
				flash()
				Audio.play("HURT")
				Nudge.dip(0.9)
			elseif data.event == "DODGED" then
				Audio.play("DODGE")
				word(UptownStrings.get("fight.dodged"), TEAL)
			elseif data.event == "HIT" and data.open then
				word(UptownStrings.get("fight.open"), C.gold)
			end
		end
	end)
end

-- The screen -------------------------------------------------------------------------------------------------------

-- Returns the function that keeps it up to date: `thumbs` are the round buttons that are already there (CourierHud).
function AdventureHud.create(gui: ScreenGui, say: Say, found: Found, newAction: NewAction): (thumbs: { [string]: Rect }, clear: boolean) -> Rect?
	local edges: { Frame } = {}
	for index, turn in { 0, 90, 180, 270 } do
		local edge = Instance.new("Frame")
		edge.Name = `Hurt{index}`
		edge.BorderSizePixel = 0
		edge.BackgroundColor3 = Color3.fromRGB(190, 32, 30)
		edge.BackgroundTransparency = 1
		edge.Active = false
		edge.ZIndex = 9
		local wide = index % 2 == 0
		edge.Size = if wide then UDim2.fromScale(0.16, 1) else UDim2.fromScale(1, 0.2)
		edge.Position = if index == 2 then UDim2.fromScale(0.84, 0) elseif index == 3 then UDim2.fromScale(0, 0.8) else UDim2.fromScale(0, 0)
		local fade = Instance.new("UIGradient")
		fade.Rotation = ({ 90, 180, 270, 0 })[index]
		fade.Transparency = NumberSequence.new(0, 1)
		fade.Parent = edge
		edge.Parent = gui
		table.insert(edges, edge)
	end
	local hurtAt = -math.huge

	local word = UiKit.text(gui, "FightWord", 24, true, TEAL)
	word.AnchorPoint = Vector2.new(0.5, 0.5)
	word.Position = UDim2.fromScale(0.5, 0.36)
	word.Size = UDim2.fromOffset(300, 30)
	word.TextXAlignment = Enum.TextXAlignment.Center
	word.TextStrokeTransparency = 0.5
	word.ZIndex = 5
	word.Visible = false
	local wordAt = -math.huge

	hear(say, found, function(text, color)
		word.Text, word.TextColor3, wordAt = text, color, os.clock()
	end, function()
		hurtAt = os.clock()
	end)

	-- Health: only while something is missing.
	local health = UiKit.plate(gui, "Health")
	health.AnchorPoint = Vector2.new(0.5, 1)
	health.Size = UDim2.fromOffset(210, 16)
	health.Visible = false
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Position = UDim2.fromOffset(4, 4)
	fill.BorderSizePixel = 0
	UiKit.round(fill, 4)
	fill.Parent = health
	task.spawn(function()
		for _ = 1, 20 do
			if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Health, false) then
				return
			end
			task.wait(0.5)
		end
	end)

	-- The strike under the thumb.
	local button = Instance.new("TextButton")
	button.Name = "StrikeButton"
	button.Text, button.AutoButtonColor, button.BackgroundTransparency = "", false, 1
	button.AnchorPoint = Vector2.new(1, 1)
	button.Visible = false
	button.Parent = gui
	BrassKit.round(button)
	BrassKit.skin(button, function(layer, size, theme)
		local radius = size.X / 2
		BrassKit.disc(layer, radius, radius, radius, theme.line, 1)
		BrassKit.gradient(BrassKit.disc(layer, radius, radius, radius - 1.5, Color3.new(1, 1, 1), 2), BrassKit.metalOf(theme), 55)
		BrassKit.gradient(BrassKit.disc(layer, radius, radius, radius - 8, Color3.new(1, 1, 1), 3), ColorSequence.new(theme.wineLight, theme.wineDeep), 70)
		BrassKit.impact(layer, radius, radius, size.Y * 0.58, theme, 4)
	end)
	local action = newAction("StrikeAction", { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR1 }, function()
		if not overButton() then
			AdventureHud.strike()
		end
	end)
	local press = Instance.new("InputBinding")
	press.Name = "ScreenButton"
	press.UIButton = button
	press.Parent = action

	RunService.PreRender:Connect(function()
		drawPulse()
		ringField(LocalField.of(Players.LocalPlayer, DisplayClock.now()))
		local snapshot = Courier.getSnapshot() :: any
		local fight = snapshot and snapshot.field and snapshot.field.encounter
		FightView.set(fight ~= nil and fight.state == "FIGHT")
		if FieldGauge.title then
			local ofPulse = snapshot ~= nil and snapshot.field ~= nil and snapshot.field.pulse ~= nil
			local character = Players.LocalPlayer.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
			FieldGauge.title.Text = if ofPulse
				then UptownStrings.get("pulse.near")
				elseif root and ExplorationRules.isUnder(root.Position) then UptownStrings.get("under.title")
				else Strings.get("field.title")
		end
		local hurt = math.clamp(1 - (os.clock() - hurtAt) / EDGE_SECONDS, 0, 1)
		for _, edge in edges do
			edge.BackgroundTransparency = 1 - 0.55 * hurt
			edge.Visible = hurt > 0
		end
		local age = (os.clock() - wordAt) / WORD_SECONDS
		word.Visible = age < 1
		word.TextTransparency = math.clamp((age - 0.5) * 2, 0, 1)
		word.TextStrokeTransparency = 0.5 + 0.5 * math.clamp((age - 0.5) * 2, 0, 1)
	end)

	-- The Orbital Pulse is said once for every event, to whoever knows the island and is near enough to go there.
	local toldSerial, lookedAt = 0, 0
	local function announcePulse(root: BasePart?)
		if os.clock() - lookedAt < 1 then
			return
		end
		lookedAt = os.clock()
		local board, snapshot = PulseRules.read(GravityTown), Courier.getSnapshot() :: any
		local ascension = if snapshot and snapshot.field then snapshot.field.ascension else nil
		if board and board.phase == "WARNING" and board.serial ~= toldSerial and root and ascension and ascension.id == "DONE" and not snapshot.field.training then
			if (root.Position - PulseRules.CENTRE).Magnitude < PULSE_STUDS then
				toldSerial = board.serial
				if not PulseRules.isInside(root.Position) then
					say(UptownStrings.get("pulse.near"), UptownStrings.get("pulse.near.line"), true, Toasts.SECONDS.good)
				end
			end
		end
	end

	-- Whoever comes to the refuge under the ray is told once how to meet it; and again when they come back much later.
	local saidAt, askedAt = -math.huge, 0
	local function announceRay(root: BasePart?)
		if os.clock() - askedAt < 1 then
			return
		end
		askedAt = os.clock()
		if root == nil or askedAt - saidAt < RAY_AGAIN or (root.Position - RayRules.REFUGE).Magnitude > RayRules.NEAR then
			return
		end
		local at, _, isCalm = RayLook.read()
		if at and root:GetAttribute("GT_State") == "GROUNDED" then
			saidAt = askedAt
			say(UptownStrings.get("ray.near"), UptownStrings.get(if isCalm then "ray.near.calm" else "ray.near.line"), true, Toasts.SECONDS.long)
		end
	end

	return function(thumbs, clear)
		local root = LocalAvatar.getRoot()
		announcePulse(root)
		announceRay(root)
		local humanoid = if root and root.Parent then root.Parent:FindFirstChildOfClass("Humanoid") else nil
		local share = if humanoid then math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1) else 1
		health.Visible = clear and share < 0.995
		fill.Size = UDim2.new(share, -8, 1, -8)
		fill.BackgroundColor3 = if share < 0.35 then Color3.fromRGB(232, 78, 62) else Color3.fromRGB(110, 214, 150)
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		health.Position = UDim2.new(0.5, 0, 1, if touch then -14 else -56)
		local _, far = if root then CreatureLook.nearest(root.Position) else nil, math.huge
		if root then
			local _, distance = CreatureLook.nearest(root.Position)
			far = distance
		end
		button.Visible = touch and clear and far < FIGHT_STUDS and thumbs.hold ~= nil
		if not button.Visible then
			return nil
		end
		local size = gui.AbsoluteSize
		local side = math.floor((thumbs.hold :: Rect).Width * 0.86)
		button.Size = UDim2.fromOffset(side, side)
		local right, bottom = size.X - 12, (thumbs.safe or thumbs.hold :: Rect).Min.Y - 10
		if size.Y > size.X then
			for _, name in { "hook", "dash" } do
				bottom = if thumbs[name] then math.min(bottom, thumbs[name].Min.Y - 10) else bottom
			end
		else -- held across, the map stands over the thumb: beside the dash, over the hook
			local beside = thumbs.dash or thumbs.hold :: Rect
			right, bottom = beside.Min.X - 10, if thumbs.dash then beside.Max.Y else beside.Min.Y - 26
		end
		button.Position = UDim2.fromOffset(right, bottom)
		return Rect.new(right - side, bottom - side, right, bottom)
	end
end

return AdventureHud
