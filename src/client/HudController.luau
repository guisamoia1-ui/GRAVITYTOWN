--!strict
-- HudController: the gravity gauge at the top and the round Grip and Hook buttons in the lower right corner (board GT-B01-HUD-03).
-- Reads the replicated clock and the avatar's state every frame, so it is right from the first frame after joining or
-- respawning. BrassKit draws the instruments, ScreenFit says where they stand.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityClock = require(GravityLab.GravityClock)
local GravityConfig = require(GravityLab.GravityConfig)
local GravityState = require(GravityLab.GravityState)
local PlayerInput = require(GravityLab.Simulation.PlayerInput)
local Strings = require(GravityLab.Strings)
local AnchorHighlight = require(script.Parent.AnchorHighlight)
local BrassKit = require(script.Parent.BrassKit)
local DisplayClock = require(script.Parent.DisplayClock)
local HookSight = require(script.Parent.HookSight)
local LocalAvatar = require(script.Parent.LocalAvatar)
local ScreenFit = require(script.Parent.ScreenFit)
local SyncGate = require(script.Parent.SyncGate)

local REJECT_SECONDS = 1.5
local SWEEP = 84 -- degrees from the middle of the dial to the start and to the end of a phase
local NEEDLE_STEP = 0.25 -- degrees: finer than this nobody sees
local TICK_SECONDS, MAJOR_SECONDS = 2, 10
local PULSE = 2 * math.pi -- once a second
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

local function angleAt(share: number): number
	return (math.clamp(share, 0, 1) * 2 - 1) * SWEEP
end

-- The parts of the gauge that move. They are drawn again with the rest when the screen changes.
type Gauge = { needle: Frame?, up: Frame?, down: Frame?, alarm: Frame? }

-- The dial: a round face cut off a little under its middle, in a thick brass rim. Returns the layer that turns.
local function drawDial(layer: Frame, x: number, y: number, radius: number, foot: number, full: boolean, theme: BrassKit.Theme): Frame
	local rim = if full then 5 else 2.5
	local function cut(name: string, reach: number, bottom: number, order: number): Frame
		local window = BrassKit.box(layer, x - reach, y - reach, reach * 2, reach + bottom, theme.cream, order)
		window.Name = name
		window.BackgroundTransparency = 1
		window.ClipsDescendants = true
		return window
	end
	local outer = radius + rim + 1
	BrassKit.disc(cut("Edge", outer, foot + rim + 1, 4), outer, outer, outer, theme.line)
	local metal = BrassKit.disc(cut("Rim", radius + rim, foot + rim, 5), radius + rim, radius + rim, radius + rim, Color3.new(1, 1, 1))
	BrassKit.gradient(metal, BrassKit.metalOf(theme), 50)
	local face = cut("Face", radius, foot, 6)
	BrassKit.disc(face, radius, radius, radius, theme.creamShade)
	BrassKit.disc(face, radius, radius, radius - (if full then 1.5 else 1), theme.cream, 2)

	local marks = BrassKit.layer(layer, "Marks", 7)
	local phase = math.max(GravityConfig.Cycle.DownSeconds, 1)
	local redFrom = angleAt(1 - GravityConfig.Cycle.WarningSeconds / phase)
	local band = if full then 9 else 4
	BrassKit.line(marks, BrassKit.arcPoints(x, y, radius - band / 2 - 1, redFrom, SWEEP), band, theme.alarm)
	for second = 0, phase, if full then TICK_SECONDS else MAJOR_SECONDS do
		local major = second % MAJOR_SECONDS == 0
		local long = if full then (if major then 9 else 5) else 4
		local turn = angleAt(second / phase)
		local at = math.rad(turn)
		local middle = radius - 2 - long / 2
		local color = if turn > redFrom + 0.1 then theme.cream else theme.ink
		BrassKit.bar(marks, x + math.sin(at) * middle, y - math.cos(at) * middle, if major and full then 2.4 else 1.2, long, turn, color, 2)
	end

	local needle = BrassKit.box(layer, x, y, radius * 2, radius * 2, theme.wine, 8)
	needle.Name = "Needle"
	needle.AnchorPoint = Vector2.new(0.5, 0.5)
	needle.BackgroundTransparency = 1
	local tip = radius - (if full then 8 else 3)
	for _, part in { { 0.42, 5 }, { 0.72, 3.4 }, { 1, 1.8 } } do -- thinner towards the tip
		BrassKit.bar(needle, radius, radius - tip * part[1] / 2, if full then part[2] else math.max(1, part[2] * 0.6), tip * part[1], 0, theme.wine)
	end
	local hub = if full then 6 else 3
	local cap = BrassKit.disc(layer, x, y, hub, theme.ink, 9)
	BrassKit.gradient(BrassKit.disc(cap, hub, hub, hub - 1.6, Color3.new(1, 1, 1)), BrassKit.metalOf(theme), 50)
	if full then
		for _, side in { -1, 1 } do
			local bolt = BrassKit.disc(layer, x + side * (radius - 2), y + foot + 1, 4.5, theme.line, 9)
			BrassKit.gradient(BrassKit.disc(bolt, 4.5, 4.5, 3.6, Color3.new(1, 1, 1)), BrassKit.metalOf(theme), 50)
			BrassKit.bar(bolt, 4.5, 4.5, 5, 1, 35, theme.metalDark, 2)
		end
	end
	return needle
end

function HudController.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "GravityHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- The gauge: which way things fall, how far this phase has run, and how long until it turns.
	local panel = Instance.new("Frame")
	panel.Name = "ClockPanel"
	panel.BackgroundTransparency = 1
	panel.Size = UDim2.fromOffset(ScreenFit.GAUGE.X, ScreenFit.GAUGE.Y)
	panel.Parent = gui

	local theme = BrassKit.theme()
	local gravityText = BrassKit.text(panel, "Gravity", 10, theme.ink)
	gravityText.ZIndex = 9
	gravityText.Text = Strings.get("hud.gravity")
	local shiftText = BrassKit.text(panel, "Shift", 11, theme.cream)
	shiftText.ZIndex = 9
	shiftText.Text = Strings.get("hud.shift")
	local countdownText = BrassKit.text(panel, "Countdown", 26, theme.cream)
	countdownText.ZIndex = 9

	local gauge: Gauge = {}
	local function put(label: TextLabel, x: number, y: number, width: number, height: number, size: number)
		label.Position, label.Size, label.TextSize = UDim2.fromOffset(x, y), UDim2.fromOffset(width, height), size
	end
	BrassKit.skin(panel, function(layer, size, now)
		local full = size.Y >= 60
		local left, dialX, dialY, radius, foot, top, tall
		if full then
			left, dialX, dialY, radius, foot, top, tall = 102, 152, 52, 45, 17, 11, 54
		else
			radius = math.floor(size.Y / 2) - 3
			left = 32
			dialX, dialY, foot, top, tall = left + radius + 2, radius + 4, size.Y - radius - 7, 2, size.Y - 4
		end
		local corner, thickness = if full then 8 else 5, if full then 2.5 else 1.5
		BrassKit.plate(layer, 1, top, dialX, tall, now.cream, now, { corner = corner, thickness = thickness, plain = not full })
		BrassKit.plate(layer, dialX, top, size.X - dialX - 1, tall, now.wine, now, { corner = corner, thickness = thickness, plain = not full })
		-- Lights up in the last seconds.
		local textLeft = dialX + radius + (if full then 8 else 5)
		local alarm = BrassKit.box(layer, textLeft - 4, top + 4, size.X - textLeft - 2, tall - 8, now.alarm, 3)
		alarm.Name = "Alarm"
		alarm.BackgroundTransparency = 1
		BrassKit.round(alarm, 4)
		gauge.alarm = alarm
		for _, way in { "Up", "Down" } do
			local arrow = BrassKit.layer(layer, "Arrow" .. way, 4)
			BrassKit.arrow(arrow, math.round((left - (if full then 0 else 1)) / 2) + 1, top + tall / 2, tall * (if full then 0.68 else 0.6), way == "Up", now.ink)
			if way == "Up" then
				gauge.up = arrow
			else
				gauge.down = arrow
			end
		end
		gauge.needle = drawDial(layer, dialX, dialY, radius, foot, full, now)
		gravityText.Visible = full
		gravityText.TextColor3, shiftText.TextColor3 = now.ink, now.cream
		put(gravityText, dialX - 40, dialY + 5, 80, 12, 10)
		local room = size.X - textLeft - 6
		shiftText.Visible = full or size.Y >= 42
		if full then
			put(shiftText, textLeft, top + 6, room, 14, 12)
			put(countdownText, textLeft, top + 19, room, 30, 27)
		else
			local head = if shiftText.Visible then 10 else 0
			put(shiftText, textLeft, 5, room, 10, 8)
			put(countdownText, textLeft, 3 + head, room, size.Y - 6 - head, math.floor(math.min(room / 3.1, (size.Y - 8 - head) * 0.86)))
		end
	end)

	-- The alert, right under the gauge: the middle of the screen stays free.
	local warning = BrassKit.text(gui, "Warning", 14, theme.cream)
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
	local anchorButton, hookButton = gripRound.button, hookRound.button

	local message = BrassKit.text(gui, "Message", 14, theme.cream)
	message.TextStrokeTransparency = 0.35
	message.AnchorPoint = Vector2.new(0.5, 1)
	message.Size = UDim2.fromOffset(320, 20)

	local recoverButton = Instance.new("TextButton")
	recoverButton.Name = "RecoverButton"
	recoverButton.FontFace = BrassKit.Bold
	recoverButton.TextSize = 13
	recoverButton.Text = ""
	recoverButton.BorderSizePixel = 0
	recoverButton.BackgroundTransparency = 0.12
	recoverButton.Parent = gui
	BrassKit.round(recoverButton, 6)
	local recoverEdge = BrassKit.edge(recoverButton, theme, 1.5)

	BrassKit.onTheme(function(now)
		theme = now
		warning.TextColor3, countdownText.TextColor3, message.TextColor3 = now.cream, now.cream, now.cream
		for _, round in { gripRound, hookRound } do
			round.text.TextColor3 = now.cream
			round.key.BackgroundColor3, round.key.TextColor3 = now.cream, now.ink
			round.shade.BackgroundColor3 = now.line
		end
		recoverButton.BackgroundColor3, recoverButton.TextColor3 = now.teal, now.cream
		for _, edge in { warningEdge, gripRound.keyEdge, hookRound.keyEdge, recoverEdge } do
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
			recoverButton.Size = UDim2.fromOffset(140, 44)
			-- Held across, the hook is beside Grip; held upright the other thumb's stick is there, so it goes above.
			hookButton.Position = if size.Y > size.X
				then UDim2.new(1, -12, 1, -fromBottom - height - 38 - 44 - 10)
				else UDim2.new(1, -fromRight - 35 - grip - 12, 1, -fromBottom)
		else
			anchorButton.Position = UDim2.new(1, -22, 1, -56)
			message.Position = UDim2.new(1, -22, 1, -60 - grip)
			message.AnchorPoint, message.TextXAlignment = Vector2.new(1, 1), Enum.TextXAlignment.Right
			recoverButton.Position = UDim2.new(1, -12, 1, -12)
			recoverButton.Size = UDim2.fromOffset(170, 30)
			hookButton.Position = UDim2.new(1, -22 - grip - 14, 1, -56)
		end
		hookButton.AnchorPoint = Vector2.new(1, 1)
		hookButton.Size = UDim2.fromOffset(hook, hook)
		anchorButton.AnchorPoint = Vector2.new(1, 1)
		anchorButton.Size = UDim2.fromOffset(grip, grip)
		recoverButton.AnchorPoint = Vector2.new(1, 1)
		local recoverKey = keyName(PlayerInput.RECOVER_ACTION)
		placeKey(gripRound, keyName(PlayerInput.ANCHOR_ACTION))
		placeKey(hookRound, keyName(PlayerInput.HOOK_ACTION))
		recoverButton.Text = (if recoverKey ~= "" then `[{recoverKey}]  ` else "") .. Strings.get("action.recover")
		layoutClock()
	end

	gui.Parent = playerGui
	bindButton(PlayerInput.ANCHOR_ACTION, anchorButton)
	bindButton(PlayerInput.HOOK_ACTION, hookButton)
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

	local function renderClock()
		local clock = GravityState.resolve(DisplayClock.now())
		panel.Visible = clock ~= nil
		if clock == nil then
			warning.Visible = false
			alert = nil
			return
		end
		local isDown = clock.phase == "DOWN"
		local level = GravityClock.warningFor(
			clock.remaining,
			GravityConfig.Cycle.WarningSeconds,
			GravityConfig.Cycle.UrgentSeconds
		)
		if gauge.up and gauge.down then
			gauge.up.Visible, gauge.down.Visible = not isDown, isDown
		end
		if gauge.needle then
			local share = clock.elapsed / math.max(clock.elapsed + clock.remaining, 1e-3)
			gauge.needle.Rotation = math.round(angleAt(share) / NEEDLE_STEP) * NEEDLE_STEP
		end
		countdownText.Text = GravityClock.formatCountdown(clock.remaining)
		-- A gentle pulse in the last seconds only, and a steady light with reduced motion.
		local pulse = if GuiService.ReducedMotionEnabled then 1 else 0.5 + 0.5 * math.cos(clock.remaining * PULSE)
		if gauge.alarm then
			gauge.alarm.BackgroundTransparency = if level == "URGENT" then 0.7 - 0.55 * pulse elseif level == "WARNING" then 0.6 else 1
		end
		alert = if level == "NONE" then nil else Strings.get(if isDown then "hud.short.up" else "hud.short.down")
		warning.Visible = level ~= "NONE" and not compact
		if warning.Visible then
			warning.Text = Strings.get(if isDown then "hud.warning.up" else "hud.warning.down")
			warning.BackgroundColor3 = if level == "URGENT" then theme.alarm:Lerp(theme.wine, 0.6 - 0.6 * pulse) else theme.wine
		end
	end

	local function renderAction()
		local state = LocalAvatar.getState()
		if not SyncGate.isOpen() then
			anchorButton.Visible, hookButton.Visible = false, false
			message.Text = Strings.get("state.syncing")
			return
		end
		if state == nil then
			anchorButton.Visible, hookButton.Visible = false, false
			message.Text = ""
			return
		end
		local anchored = state.State == "ANCHORED"
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		-- Touch players keep the button on screen (dimmed), so it can be pressed early and never jumps around.
		local ready = anchored or AnchorHighlight.getTargetId() ~= nil
		anchorButton.Visible = ready or touch
		local pressed = anchorButton.GuiState == Enum.GuiState.Press
		gripRound.shade.BackgroundTransparency = if pressed then 0.75 elseif ready then 1 else 0.45
		gripRound.text.Text = Strings.get(if anchored then "action.release" else "action.hold")

		local hanging = state.State == "HOOKED" or state.State == "LEDGE"
		local another = state.State == "LEDGE" and HookSight.getTarget() ~= nil -- in UP the next edge may be taken from this one
		local sees = hanging or HookSight.getTarget() ~= nil
		hookButton.Visible = sees or (touch and HookSight.isNear())
		hookRound.shade.BackgroundTransparency = if hookButton.GuiState == Enum.GuiState.Press then 0.75 elseif sees then 1 else 0.45
		hookRound.text.Text = Strings.get(if hanging and not another then "action.release" else "action.hook")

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
