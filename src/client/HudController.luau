--!strict
-- HudController: the gravity instrument at the top and the round Grip and Hook buttons in the lower right corner (boards
-- GT-B01-HUD-03 and GT-B01-T2A-WORLD-04). The instrument answers three questions at a glance: which way things fall now
-- (medallion, words, colour), what comes next, and how long until then (figures and bar). Direction is never told by
-- colour alone. It reads the replicated clock and the avatar's state every frame, so it is right from the first frame
-- after joining or respawning. BrassKit draws the instruments, ScreenFit says where they stand.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityClock = require(GravityLab.GravityClock)
local GravityConfig = require(GravityLab.GravityConfig)
local GravityState = require(GravityLab.GravityState)
local LocalField = require(GravityLab.LocalField)
local PlayerInput = require(GravityLab.Simulation.PlayerInput)
local PlayerTraversal = require(GravityLab.Simulation.PlayerTraversal)
local Strings = require(GravityLab.Strings)
local WorldRegistry = require(GravityLab.WorldRegistry)
local AnchorHighlight = require(script.Parent.AnchorHighlight)
local BrassKit = require(script.Parent.BrassKit)
local DisplayClock = require(script.Parent.DisplayClock)
local FieldGauge = require(script.Parent.FieldGauge)
local HookSight = require(script.Parent.HookSight)
local LocalAvatar = require(script.Parent.LocalAvatar)
local ScreenFit = require(script.Parent.ScreenFit)
local SyncGate = require(script.Parent.SyncGate)

local REJECT_SECONDS = 1.5
local PULSE = 2 * math.pi -- once a second
local TURNED_SECONDS = 2.5 -- how long the instrument says that gravity has just turned
local SHELTER_SECONDS = 0.2 -- how often the ground under the courier is asked for
-- Only what a courier can act on. Standing on the floor and falling need no words.
local TOLD_STATES = { ANCHORED = true, RECOVERING = true, RIDING = true }
local HOOK_SHARE = 0.84 -- the Hook button is a little smaller than Grip

local HudController = {}

-- Presses on the button go through the same InputAction as the key, so the server treats them the same way.
local function bindButton(actionName: string, target: GuiButton)
	local player = Players.LocalPlayer
	local context = player:WaitForChild(PlayerInput.CONTEXT_NAME)
	local action = context:WaitForChild(actionName)
	local binding = Instance.new("InputBinding")
	binding.Name = "ScreenButton"
	binding.UIButton = target
	binding.Parent = action
end

-- The key or the gamepad button of an action as this player sees it, "" on a touch screen.
local function keyName(actionName: string): string
	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		return ""
	end
	local action = PlayerInput.getAction(Players.LocalPlayer, actionName)
	local wanted = if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then 2 else 1
	if action then
		local keys = {}
		for _, binding in action:GetChildren() do
			if binding:IsA("InputBinding") and binding.KeyCode ~= Enum.KeyCode.None then
				local isGamepad = string.find(binding.KeyCode.Name, "^Button") ~= nil
					or string.find(binding.KeyCode.Name, "^DPad") ~= nil
				keys[if isGamepad then 2 else 1] = binding.KeyCode
			end
		end
		local key = keys[wanted]
		if key then
			local text = UserInputService:GetStringForKeyCode(key)
			return if text ~= "" then text else (string.gsub(key.Name, "^Button", ""))
		end
	end
	return ""
end

-- Whether the courier stands where both phases hold them: the same rule as in the simulation.
local shelterAt, sheltered = 0, false
local function isSheltered(): boolean
	local now = os.clock()
	if now - shelterAt >= SHELTER_SECONDS then
		shelterAt = now
		local root = LocalAvatar.getRoot()
		sheltered = root ~= nil and WorldRegistry.isStable(root.Position)
	end
	return sheltered
end

-- The parts of the instrument that change with the clock. They are drawn again with the rest when the screen changes.
type Gauge = { up: Frame?, down: Frame?, fill: Frame?, zone: Frame?, alarm: Frame?, length: number, shown: string }

-- The medallion: a brass rim round an enamel with the arrow of one direction. Two of them lie in the same place, and the
-- one of this phase is shown.
local function drawMedallion(layer: Frame, x: number, y: number, radius: number, up: boolean, theme: BrassKit.Theme): Frame
	local seat = BrassKit.layer(layer, if up then "Up" else "Down", 4)
	local thin = radius < 26
	local rim = if thin then 3 else 6
	local accent = if up then theme.rise else theme.fall
	BrassKit.disc(seat, x, y, radius, theme.line, 1)
	BrassKit.gradient(BrassKit.disc(seat, x, y, radius - 1, Color3.new(1, 1, 1), 2), BrassKit.metalOf(theme), 55)
	BrassKit.disc(seat, x, y, radius - rim, theme.line, 3)
	local enamel = BrassKit.disc(seat, x, y, radius - rim - 1.2, Color3.new(1, 1, 1), 4)
	BrassKit.gradient(enamel, ColorSequence.new(accent:Lerp(theme.line, 0.42), accent:Lerp(theme.line, 0.74)), 70)
	if not thin then
		for index = 1, 8 do -- rivets
			local at = math.rad(index * 45 - 22.5)
			BrassKit.disc(seat, x + math.sin(at) * (radius - rim / 2 - 0.5), y - math.cos(at) * (radius - rim / 2 - 0.5), 1.4, theme.metalDark, 5)
		end
		BrassKit.line(seat, BrassKit.arcPoints(x, y, radius - rim - 4, 0, 360), 1, accent, 5)
	end
	BrassKit.arrow(seat, math.round(x), y, (radius - rim) * 1.24, up, theme.cream, 6)
	seat.Visible = false
	return seat
end

function HudController.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "GravityHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- The instrument: which way things fall, what comes next and when.
	local panel = Instance.new("Frame")
	panel.Name = "ClockPanel"
	panel.BackgroundTransparency = 1
	panel.Size = UDim2.fromOffset(ScreenFit.GAUGE.X, ScreenFit.GAUGE.Y)
	panel.Parent = gui

	local theme = BrassKit.theme()
	local phaseText = BrassKit.text(panel, "Phase", 15, theme.cream)
	local nextText = BrassKit.text(panel, "Next", 13, theme.muted)
	local countdownText = BrassKit.text(panel, "Countdown", 26, theme.cream)
	local shelterText = BrassKit.text(panel, "Shelter", 10, theme.line)
	shelterText.Text = Strings.get("hud.sheltered")
	shelterText.BackgroundTransparency = 0
	shelterText.Visible = false
	BrassKit.round(shelterText, 4)
	for _, label in { phaseText, nextText, countdownText, shelterText } do
		label.ZIndex = 9
		label.TextXAlignment = Enum.TextXAlignment.Left
	end
	shelterText.TextXAlignment = Enum.TextXAlignment.Center

	local gauge: Gauge = { length = 0, shown = "" }
	local function put(label: TextLabel, x: number, y: number, width: number, height: number, size: number)
		label.Position, label.Size, label.TextSize = UDim2.fromOffset(x, y), UDim2.fromOffset(width, height), size
	end
	BrassKit.skin(panel, function(layer, size, now)
		local full = size.Y >= 60
		local radius = if full then 38 else math.floor(size.Y / 2) - 1
		local x, y = radius + 1, size.Y / 2
		local top, tall = if full then 9 else 2, if full then size.Y - 18 else size.Y - 4
		local corner = if full then 8 else 5
		BrassKit.plate(layer, x, top, size.X - x - 1, tall, now.stone, now, { corner = corner, thickness = if full then 2.5 else 1.5, plain = not full })
		-- Lights up in the last seconds.
		local left = x + radius + (if full then 10 else 6)
		local right = size.X - (if full then 13 else 8)
		local alarm = BrassKit.box(layer, left - 6, top + 4, right - left + 10, tall - 8, now.alarm, 3)
		alarm.Name = "Alarm"
		alarm.BackgroundTransparency = 1
		BrassKit.round(alarm, 4)
		-- The bar runs full until gravity turns; its last part is that of the warning.
		local thick = if full then 6 else 3
		local barTop = top + tall - (if full then 14 else 6)
		local length = right - left
		local track = BrassKit.box(layer, left, barTop, length, thick, now.line, 4)
		track.Name = "Track"
		track.ClipsDescendants = true
		BrassKit.round(track, 3)
		local cycle = GravityConfig.Cycle
		local share = cycle.WarningSeconds / math.max(cycle.DownSeconds, 1)
		gauge.zone = BrassKit.box(track, length * (1 - share), 0, length * share, thick, now.rise, 1)
		gauge.fill = BrassKit.box(track, 0, 0, 0, thick, now.fall, 2)
		gauge.length, gauge.alarm, gauge.shown = length, alarm, ""
		gauge.up = drawMedallion(layer, x, y, radius, true, now)
		gauge.down = drawMedallion(layer, x, y, radius, false, now)

		if full then
			put(phaseText, left, top + 4, length, 18, 17)
			put(nextText, left, top + 23, 70, 20, 14)
			put(countdownText, left + 71, top + 19, 80, 27, 27)
			put(shelterText, right - 84, top + 24, 84, 18, 12)
		else
			local words = size.Y >= 38 -- the smallest bars have room for the figures only
			local figures = math.floor(math.min(length / 5.2, if words then size.Y * 0.42 else size.Y * 0.58))
			phaseText.Visible = words
			put(phaseText, left, top + 3, length, 12, math.min(11, math.floor(length / 9.4)))
			local row = if words then top + 14 else top + 1
			local deep = barTop - row
			put(nextText, left, row, length * 0.42, deep, math.min(10, math.floor(length / 11)))
			put(countdownText, left + length * 0.42, row, length * 0.58, deep, figures)
		end
		if full then
			phaseText.Visible = true
		end
	end)

	-- The alert, right under the gauge: the middle of the screen stays free.
	local warning = BrassKit.text(gui, "Warning", 17, theme.cream)
	warning.AnchorPoint = Vector2.new(0.5, 0)
	warning.Position = UDim2.new(0.5, 0, 0, ScreenFit.GAUGE_TOP + ScreenFit.GAUGE.Y + 5)
	warning.AutomaticSize = Enum.AutomaticSize.XY
	warning.BackgroundTransparency = 0
	warning.Visible = false
	BrassKit.round(warning, 5)
	local warningPadding = Instance.new("UIPadding")
	warningPadding.PaddingLeft, warningPadding.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	warningPadding.PaddingTop, warningPadding.PaddingBottom = UDim.new(0, 4), UDim.new(0, 5)
	warningPadding.Parent = warning
	local warningEdge = BrassKit.edge(warning, theme, 2)

	-- A round button in a brass rim, with its key at the upper left. `teal`: which of the two enamels.
	type Round = { button: TextButton, text: TextLabel, key: TextLabel, keyEdge: UIStroke, shade: Frame }
	local function newRound(name: string, teal: boolean, draw: typeof(BrassKit.fist)): Round
		local button = Instance.new("TextButton")
		button.Name = name
		button.Text = ""
		button.AutoButtonColor = false
		button.BackgroundTransparency = 1
		button.Parent = gui
		BrassKit.round(button)
		local text = BrassKit.text(button, "Label", 17, theme.cream)
		text.ZIndex = 5
		local key = BrassKit.text(button, "Key", 14, theme.ink)
		key.ZIndex = 6
		key.BackgroundTransparency = 0
		BrassKit.round(key, 5)
		local keyEdge = BrassKit.edge(key, theme, 2)
		local shade = BrassKit.box(button, 0, 0, 0, 0, theme.line, 7)
		shade.Name = "Shade"
		shade.Size = UDim2.fromScale(1, 1)
		BrassKit.round(shade)
		BrassKit.skin(button, function(layer, size, now)
			local radius = size.X / 2
			local enamel = if teal then ColorSequence.new(now.teal:Lerp(Color3.new(1, 1, 1), 0.12), now.teal:Lerp(Color3.new(), 0.35)) else ColorSequence.new(now.wineLight, now.wineDeep)
			BrassKit.disc(layer, radius, radius, radius, now.line, 1)
			BrassKit.gradient(BrassKit.disc(layer, radius, radius, radius - 1.5, Color3.new(1, 1, 1), 2), BrassKit.metalOf(now), 55)
			BrassKit.disc(layer, radius, radius, radius - 8, now.line, 3)
			BrassKit.gradient(BrassKit.disc(layer, radius, radius, radius - 9.5, Color3.new(1, 1, 1), 4), enamel, 70)
			for index = 1, 8 do -- rivets
				local at = math.rad(index * 45 - 22.5)
				BrassKit.disc(layer, radius + math.sin(at) * (radius - 5), radius - math.cos(at) * (radius - 5), 1.7, now.metalDark, 5)
			end
			draw(layer, radius, radius - size.Y * 0.09, size.Y * 0.46, now, 6)
			text.Position, text.Size = UDim2.fromScale(0, 0.68), UDim2.fromScale(1, 0.2)
			text.TextSize = math.floor(size.Y * 0.165)
		end)
		return { button = button, text = text, key = key, keyEdge = keyEdge, shade = shade }
	end
	local function placeKey(round: Round, name: string)
		round.key.Visible = name ~= ""
		round.key.Text = name
		round.key.Size = UDim2.fromOffset(math.max(24, 12 + 9 * #name), 24)
		round.key.Position = UDim2.fromOffset(-2, 2)
	end

	-- Grip and Hook: contextual with a keyboard, always there (dark while nothing is in reach) under a thumb; the hook only
	-- where it is in use.
	local gripRound = newRound("AnchorButton", false, BrassKit.fist)
	local hookRound = newRound("HookButton", true, BrassKit.hook)
	local dashRound = newRound("DashButton", true, BrassKit.dash)
	local anchorButton, hookButton, dashButton = gripRound.button, hookRound.button, dashRound.button
	-- How much of the wait after a dash is over: the shade goes up from the button like a blind.
	dashRound.shade.AnchorPoint = Vector2.new(0, 0)
	dashRound.text.Text = Strings.get("action.dash")
	local showField = FieldGauge.new(gui, panel)

	local message = BrassKit.text(gui, "Message", 16, theme.cream)
	message.TextStrokeTransparency = 0.35
	message.AnchorPoint = Vector2.new(0.5, 1)
	message.Size = UDim2.fromOffset(320, 20)

	local recoverButton = Instance.new("TextButton")
	recoverButton.Name = "RecoverButton"
	recoverButton.FontFace = BrassKit.Bold
	recoverButton.TextSize = 14
	recoverButton.Text = ""
	recoverButton.BorderSizePixel = 0
	recoverButton.BackgroundTransparency = 0.12
	recoverButton.Parent = gui
	BrassKit.round(recoverButton, 6)
	local recoverEdge = BrassKit.edge(recoverButton, theme, 1.5)

	BrassKit.onTheme(function(now)
		theme = now
		warning.TextColor3, countdownText.TextColor3, message.TextColor3 = now.cream, now.cream, now.cream
		phaseText.TextColor3, nextText.TextColor3 = now.cream, now.cream
		shelterText.TextColor3, shelterText.BackgroundColor3 = now.line, now.good:Lerp(now.cream, 0.55)
		gauge.shown = ""
		for _, round in { gripRound, hookRound, dashRound } do
			round.text.TextColor3 = now.cream
			round.key.BackgroundColor3, round.key.TextColor3 = now.cream, now.ink
			round.shade.BackgroundColor3 = now.line
		end
		recoverButton.BackgroundColor3, recoverButton.TextColor3 = now.teal, now.cream
		for _, edge in { warningEdge, gripRound.keyEdge, hookRound.keyEdge, dashRound.keyEdge, recoverEdge } do
			local shade = edge:FindFirstChildOfClass("UIGradient")
			if shade then
				shade.Color = BrassKit.metalOf(now)
			end
		end
	end)

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local jumpButton: GuiObject? = nil

	local compact = false

	-- On a phone the gauge lives in the free part of the top bar, and the line above Grip says the warning.
	local function layoutClock()
		local fit = ScreenFit.of(gui)
		compact = fit.compact
		if compact then
			local bar = fit.bar
			local height = if bar then math.min(bar.Height - 2, 46) else 42
			local width = if bar then math.min(bar.Width - 8, 214) else 200
			panel.AnchorPoint = Vector2.new(0.5, 0.5)
			panel.Size = UDim2.fromOffset(math.floor(width), math.floor(height))
			panel.Position = if bar
				then UDim2.fromOffset((bar.Min.X + bar.Max.X) / 2, (bar.Min.Y + bar.Max.Y) / 2)
				else UDim2.new(0.5, 0, 0, 4 + height / 2)
		else
			panel.AnchorPoint = Vector2.new(0.5, 0)
			panel.Size = UDim2.fromOffset(ScreenFit.GAUGE.X, ScreenFit.GAUGE.Y)
			panel.Position = UDim2.new(0.5, 0, 0, ScreenFit.GAUGE_TOP)
		end
	end

	local function layout()
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		local size = gui.AbsoluteSize
		local grip = ScreenFit.grip(size, touch)
		local hook = math.floor(grip * HOOK_SHARE)
		if touch then
			-- Around the jump button, inside the right thumb's reach. The engine places that button by screen size,
			-- so follow the real one. The numbers are a phone's, for the moment before it exists.
			local fromRight, fromBottom, height = 95, 20, 70
			if jumpButton then
				local corner = size - jumpButton.AbsolutePosition
				fromRight, height = corner.X, jumpButton.AbsoluteSize.Y
				fromBottom = corner.Y - height
			end
			anchorButton.Position = UDim2.new(1, -fromRight - 35, 1, -fromBottom)
			message.Position = UDim2.new(1, -fromRight - 35 - grip / 2, 1, -fromBottom - grip - 4)
			message.AnchorPoint, message.TextXAlignment = Vector2.new(0.5, 1), Enum.TextXAlignment.Center
			recoverButton.Position = UDim2.new(1, -12, 1, -fromBottom - height - 38)
			recoverButton.Size = UDim2.fromOffset(120, 44) -- its left edge stays clear of the dash
			-- Held across, the hook is beside Grip; held upright the other thumb's stick is there, so it goes above.
			hookButton.Position = if size.Y > size.X
				then UDim2.new(1, -12, 1, -fromBottom - height - 38 - 44 - 10)
				else UDim2.new(1, -fromRight - 35 - grip - 12, 1, -fromBottom)
			-- The dash is pressed most, and in the air: over the grip, a short way for the thumb.
			dashButton.Position = if size.Y > size.X
				then UDim2.new(1, -12 - hook - 10, 1, -fromBottom - height - 38 - 44 - 10)
				else UDim2.new(1, -fromRight - 35 - (grip - hook) / 2, 1, -fromBottom - grip - 26)
		else
			anchorButton.Position = UDim2.new(1, -22, 1, -56)
			message.Position = UDim2.new(1, -22, 1, -60 - grip)
			message.AnchorPoint, message.TextXAlignment = Vector2.new(1, 1), Enum.TextXAlignment.Right
			recoverButton.Position = UDim2.new(1, -12, 1, -12)
			recoverButton.Size = UDim2.fromOffset(170, 30)
			hookButton.Position = UDim2.new(1, -22 - grip - 14, 1, -56)
			dashButton.Position = UDim2.new(1, -22 - grip - 14 - hook - 14, 1, -56)
		end
		dashButton.AnchorPoint = Vector2.new(1, 1)
		dashButton.Size = UDim2.fromOffset(hook, hook)
		hookButton.AnchorPoint = Vector2.new(1, 1)
		hookButton.Size = UDim2.fromOffset(hook, hook)
		anchorButton.AnchorPoint = Vector2.new(1, 1)
		anchorButton.Size = UDim2.fromOffset(grip, grip)
		recoverButton.AnchorPoint = Vector2.new(1, 1)
		local recoverKey = keyName(PlayerInput.RECOVER_ACTION)
		placeKey(gripRound, keyName(PlayerInput.ANCHOR_ACTION))
		placeKey(hookRound, keyName(PlayerInput.HOOK_ACTION))
		placeKey(dashRound, keyName(PlayerInput.DASH_ACTION))
		recoverButton.Text = (if recoverKey ~= "" then `[{recoverKey}]  ` else "") .. Strings.get("action.recover")
		layoutClock()
	end

	gui.Parent = playerGui
	bindButton(PlayerInput.ANCHOR_ACTION, anchorButton)
	bindButton(PlayerInput.HOOK_ACTION, hookButton)
	bindButton(PlayerInput.DASH_ACTION, dashButton)
	bindButton(PlayerInput.RECOVER_ACTION, recoverButton)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(layout)

	local function followJumpButton(instance: Instance)
		if instance.Name ~= "JumpButton" or not instance:IsA("GuiObject") then
			return
		end
		jumpButton = instance
		instance:GetPropertyChangedSignal("AbsolutePosition"):Connect(layout)
		instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
		instance.Destroying:Connect(function()
			if jumpButton == instance then
				jumpButton = nil
			end
		end)
		layout()
	end
	playerGui.DescendantAdded:Connect(followJumpButton)
	for _, instance in playerGui:GetDescendants() do
		followJumpButton(instance)
	end
	layout()

	local alert: string? = nil -- what the last seconds of a phase ask for
	local lastPhase: string?, turnedAt = nil, -math.huge

	-- What only changes with the phase: the medallion, the words and the colours. `phase` is "" before the clock is known.
	local function showPhase(phase: string)
		if gauge.shown == phase or gauge.fill == nil then
			return
		end
		gauge.shown = phase
		local isDown = phase == "DOWN"
		if gauge.up and gauge.down then
			gauge.up.Visible, gauge.down.Visible = phase == "UP", isDown
		end
		local now, coming = if isDown then theme.fall else theme.rise, if isDown then theme.rise else theme.fall
		gauge.fill.BackgroundColor3 = now
		if gauge.zone then
			gauge.zone.BackgroundColor3 = coming:Lerp(theme.line, 0.35)
		end
		phaseText.TextColor3 = now
		phaseText.Text = if phase == "" then Strings.get("hud.syncing") else Strings.get(if isDown then "hud.phase.down" else "hud.phase.up")
		nextText.Text = if phase == "" then "" else Strings.get(if isDown then "hud.next.up" else "hud.next.down")
	end

	local function renderClock()
		local field = LocalField.of(Players.LocalPlayer, DisplayClock.now())
		showField(field)
		if field then
			warning.Visible, alert = false, nil
			return
		end
		local clock = GravityState.resolve(DisplayClock.now())
		if clock == nil then
			showPhase("")
			countdownText.Text, shelterText.Visible, warning.Visible = "", false, false
			if gauge.fill then
				gauge.fill.Size = UDim2.new(0, 0, 1, 0)
			end
			alert, lastPhase = nil, nil
			return
		end
		local isDown = clock.phase == "DOWN"
		if lastPhase ~= clock.phase then
			if lastPhase then
				turnedAt = os.clock()
			end
			lastPhase = clock.phase
		end
		showPhase(clock.phase)
		local covered = isSheltered()
		local level = GravityClock.warningFor(
			clock.remaining,
			GravityConfig.Cycle.WarningSeconds,
			GravityConfig.Cycle.UrgentSeconds
		)
		if gauge.fill then
			local share = clock.elapsed / math.max(clock.elapsed + clock.remaining, 1e-3)
			gauge.fill.Size = UDim2.new(0, math.round(gauge.length * share), 1, 0)
		end
		countdownText.Text = GravityClock.formatCountdown(clock.remaining)
		shelterText.Visible = covered and not compact
		-- A gentle pulse in the last seconds only, and a steady light with reduced motion.
		local pulse = if GuiService.ReducedMotionEnabled then 1 else 0.5 + 0.5 * math.cos(clock.remaining * PULSE)
		if gauge.alarm then
			gauge.alarm.BackgroundTransparency = if level == "URGENT" then 0.7 - 0.55 * pulse elseif level == "WARNING" then 0.6 else 1
		end
		alert = if level == "NONE" then nil else Strings.get(if isDown then "hud.short.up" else "hud.short.down")
		local turned = os.clock() - turnedAt < TURNED_SECONDS
		if compact and turned then
			alert = Strings.get(if isDown then "hud.now.down" else "hud.now.up")
		end
		warning.Visible = (level ~= "NONE" or turned) and not compact
		if warning.Visible and level == "NONE" then
			warning.Text = Strings.get(if isDown then "hud.now.down" else "hud.now.up")
			warning.BackgroundColor3 = (if isDown then theme.fall else theme.rise):Lerp(theme.line, 0.62)
		elseif warning.Visible then
			local seconds = { seconds = tostring(math.max(1, math.ceil(clock.remaining))) }
			warning.Text = Strings.get(if not isDown then "hud.warning.down" elseif covered then "hud.warning.sheltered" else "hud.warning.up", seconds)
			warning.BackgroundColor3 = if level == "URGENT" then theme.alarm:Lerp(theme.wine, 0.6 - 0.6 * pulse) else theme.wine
		end
	end

	local function renderAction()
		local state = LocalAvatar.getState()
		if not SyncGate.isOpen() then
			anchorButton.Visible, hookButton.Visible, dashButton.Visible = false, false, false
			message.Text = Strings.get("state.syncing")
			return
		end
		if state == nil then
			anchorButton.Visible, hookButton.Visible, dashButton.Visible = false, false, false
			message.Text = ""
			return
		end
		local anchored = state.State == "ANCHORED"
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		-- Touch players keep the button on screen (dimmed), so it can be pressed early and never jumps around.
		local root, glides = LocalAvatar.getRoot(), state.State == "GLIDING"
		local dock = not anchored and not glides and root ~= nil and (PlayerTraversal.findDock(root.Position, PlayerTraversal.sight(Players.LocalPlayer, root))) ~= nil -- of a SkyLine
		local ready = anchored or glides or dock or AnchorHighlight.getTargetId() ~= nil
		anchorButton.Visible = ready or touch
		local pressed = anchorButton.GuiState == Enum.GuiState.Press
		gripRound.shade.BackgroundTransparency = if pressed then 0.75 elseif ready then 1 else 0.45
		gripRound.text.Text = Strings.get(if anchored then "action.unlatch" elseif glides then "action.release" elseif dock then "action.ride" else "action.hold")

		local hanging = state.State == "HOOKED" or state.State == "LEDGE"
		local another = state.State == "LEDGE" and HookSight.getTarget() ~= nil -- in UP the next edge may be taken from this one
		local sees = hanging or HookSight.getTarget() ~= nil
		local mayHook = PlayerInput.isAllowed(Players.LocalPlayer, PlayerInput.HOOK_ACTION)
		hookButton.Visible = mayHook and (sees or (touch and HookSight.isNear()))
		hookRound.shade.BackgroundTransparency = if hookButton.GuiState == Enum.GuiState.Press then 0.75 elseif sees then 1 else 0.45
		hookRound.text.Text = Strings.get(if hanging and not another then "action.release" else "action.hook")

		local dashConfig = GravityConfig.dash()
		dashButton.Visible = dashConfig ~= nil and state.State ~= "RIDING" and state.State ~= "RECOVERING" and PlayerInput.isAllowed(Players.LocalPlayer, PlayerInput.DASH_ACTION)
		if dashConfig then
			local waits = if state.DashSpent == 1 then 1 else math.clamp((state.DashReadyAt - time()) / dashConfig.CooldownSeconds, 0, 1)
			dashRound.shade.BackgroundTransparency = if waits > 0 then 0.45 elseif dashButton.GuiState == Enum.GuiState.Press then 0.75 else 1
		end

		local sinceReject = time() - state.RejectAt
		if state.RejectReason ~= "" and sinceReject >= 0 and sinceReject < REJECT_SECONDS then
			message.Text = Strings.get("reject." .. state.RejectReason)
			message.TextColor3 = theme.gold
		elseif compact and alert and not anchored then
			message.Text = alert
			message.TextColor3 = theme.gold
		else
			message.Text = if TOLD_STATES[state.State] then Strings.get("state." .. string.lower(state.State)) else ""
			message.TextColor3 = theme.cream
		end
	end

	RunService.PreRender:Connect(function()
		renderClock()
		renderAction()
	end)
end

return HudController
