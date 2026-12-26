--!strict
-- HudController: phase and countdown at the top, contextual anchor button at the bottom. Reads the replicated
-- clock and the avatar's state every frame, so it is right from the first frame after joining or respawning.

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
local DisplayClock = require(script.Parent.DisplayClock)
local LocalAvatar = require(script.Parent.LocalAvatar)
local ScreenFit = require(script.Parent.ScreenFit)
local SyncGate = require(script.Parent.SyncGate)

local COLORS = {
	panel = Color3.fromRGB(38, 33, 30),
	text = Color3.fromRGB(250, 240, 220),
	muted = Color3.fromRGB(205, 190, 168),
	down = Color3.fromRGB(226, 150, 70),
	up = Color3.fromRGB(110, 190, 225),
	urgent = Color3.fromRGB(240, 100, 80),
	hold = Color3.fromRGB(190, 120, 55),
	release = Color3.fromRGB(70, 135, 90),
}

local REJECT_SECONDS = 1.5

local HudController = {}

local function round(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function label(parent: Instance, name: string, size: number, bold: boolean): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.FontFace = Font.fromEnum(if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium)
	text.TextSize = size
	text.TextColor3 = COLORS.text
	text.Text = ""
	text.Parent = parent
	return text
end

local function button(parent: Instance, name: string): TextButton
	local instance = Instance.new("TextButton")
	instance.Name = name
	instance.AutoButtonColor = true
	instance.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	instance.TextColor3 = COLORS.text
	instance.Text = ""
	instance.BorderSizePixel = 0
	instance.Parent = parent
	round(instance, 12)
	return instance
end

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

local function keyHint(actionName: string): string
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
			return if text ~= "" then `[{text}]  ` else `[{key.Name}]  `
		end
	end
	return ""
end

function HudController.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "GravityHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- Clock panel
	local panel = Instance.new("Frame")
	panel.Name = "ClockPanel"
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, 8)
	panel.Size = UDim2.fromOffset(300, 64)
	panel.BackgroundColor3 = COLORS.panel
	panel.BackgroundTransparency = 0.15
	panel.BorderSizePixel = 0
	panel.Parent = gui
	round(panel, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Parent = panel

	local arrow = label(panel, "Arrow", 90, true) -- this glyph fills under half of its line
	arrow.Size = UDim2.new(0, 56, 1, 0)

	local phaseText = label(panel, "Phase", 14, true)
	phaseText.Position = UDim2.fromOffset(60, 9)
	phaseText.Size = UDim2.new(1, -68, 0, 18)
	phaseText.TextXAlignment = Enum.TextXAlignment.Left

	local nextText = label(panel, "Next", 20, true)
	nextText.Position = UDim2.fromOffset(60, 29)
	nextText.Size = UDim2.new(1, -68, 0, 26)
	nextText.TextXAlignment = Enum.TextXAlignment.Left

	-- Warning banner
	local warning = label(gui, "Warning", 18, true)
	warning.AnchorPoint = Vector2.new(0.5, 0)
	warning.Position = UDim2.new(0.5, 0, 0, 78)
	warning.Size = UDim2.new(0.9, 0, 0, 40)
	warning.AutomaticSize = Enum.AutomaticSize.Y
	warning.TextWrapped = true
	warning.BackgroundColor3 = COLORS.panel
	warning.BackgroundTransparency = 0.15 -- readable over signs and sky alike
	round(warning, 10)
	local warningPadding = Instance.new("UIPadding")
	warningPadding.PaddingLeft, warningPadding.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	warningPadding.PaddingTop, warningPadding.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
	warningPadding.Parent = warning
	warning.Visible = false
	local warningLimit = Instance.new("UISizeConstraint")
	warningLimit.MaxSize = Vector2.new(560, 80)
	warningLimit.Parent = warning

	-- Anchor button and the short message above it
	local anchorButton = button(gui, "AnchorButton")
	local message = label(gui, "Message", 16, false)
	message.TextStrokeTransparency = 0.4
	message.Size = UDim2.fromOffset(260, 22)

	local recoverButton = button(gui, "RecoverButton")
	recoverButton.BackgroundColor3 = COLORS.panel
	recoverButton.BackgroundTransparency = 0.25
	recoverButton.TextColor3 = COLORS.muted
	recoverButton.TextSize = 13

	local anchorHint, recoverHint = "", ""

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local jumpButton: GuiObject? = nil

	local compact = false

	-- On a phone the clock lives in the free part of the top bar and says the warning itself.
	local function layoutClock()
		local fit = ScreenFit.of(gui)
		compact = fit.compact
		if compact then
			local bar = fit.bar
			local height = if bar then math.min(bar.Height - 4, 44) else 40
			local width = if bar then math.min(bar.Width - 8, 214) else 214
			panel.AnchorPoint = Vector2.new(0.5, 0.5)
			panel.Size = UDim2.fromOffset(width, height)
			panel.Position = if bar
				then UDim2.fromOffset((bar.Min.X + bar.Max.X) / 2, (bar.Min.Y + bar.Max.Y) / 2)
				else UDim2.new(1, -width / 2 - 12, 0, 4 + height / 2)
			local text = ScreenFit.CLOCK_ICON
			arrow.TextSize, arrow.Size = 54, UDim2.new(0, text, 1, 0)
			phaseText.TextSize, phaseText.Position, phaseText.Size = 11, UDim2.new(0, text, 0.5, -17), UDim2.new(1, -text - 4, 0, 13)
			nextText.TextSize, nextText.Position, nextText.Size = ScreenFit.clockText(width), UDim2.new(0, text, 0.5, -3), UDim2.new(1, -text - 4, 0, 18)
		else
			panel.AnchorPoint = Vector2.new(0.5, 0)
			panel.Size = UDim2.fromOffset(300, 64)
			panel.Position = UDim2.new(0.5, 0, 0, 8)
			arrow.TextSize, arrow.Size = 90, UDim2.new(0, 56, 1, 0)
			phaseText.TextSize, phaseText.Position, phaseText.Size = 14, UDim2.fromOffset(60, 9), UDim2.new(1, -68, 0, 18)
			nextText.TextSize, nextText.Position, nextText.Size = 20, UDim2.fromOffset(60, 29), UDim2.new(1, -68, 0, 26)
		end
	end

	local function layout()
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		if touch then
			-- Around the jump button, inside the right thumb's reach. The engine places that button by screen size,
			-- so follow the real one. The numbers are a phone's, for the moment before it exists.
			local fromRight, fromBottom, height = 95, 20, 70
			if jumpButton then
				local corner = gui.AbsoluteSize - jumpButton.AbsolutePosition
				fromRight, height = corner.X, jumpButton.AbsoluteSize.Y
				fromBottom = corner.Y - height
			end
			anchorButton.AnchorPoint = Vector2.new(1, 1)
			anchorButton.Position = UDim2.new(1, -fromRight - 35, 1, -fromBottom)
			anchorButton.Size = UDim2.fromOffset(132, 72)
			anchorButton.TextSize = 20
			message.AnchorPoint = Vector2.new(0.5, 1)
			message.Position = UDim2.new(1, -fromRight - 101, 1, -fromBottom - 78)
			recoverButton.Position = UDim2.new(1, -12, 1, -fromBottom - height - 38)
		else
			anchorButton.AnchorPoint = Vector2.new(0.5, 1)
			anchorButton.Position = UDim2.new(0.5, 0, 1, -84)
			anchorButton.Size = UDim2.fromOffset(200, 48)
			anchorButton.TextSize = 18
			message.AnchorPoint = Vector2.new(0.5, 1)
			message.Position = UDim2.new(0.5, 0, 1, -138)
			recoverButton.Position = UDim2.new(1, -12, 1, -24)
		end
		-- Never in the top right corner: the engine's player list is there and takes the clicks.
		recoverButton.AnchorPoint = Vector2.new(1, 1)
		recoverButton.Size = UDim2.fromOffset(if touch then 140 else 170, if touch then 44 else 32)
		anchorHint = keyHint(PlayerInput.ANCHOR_ACTION)
		recoverHint = keyHint(PlayerInput.RECOVER_ACTION)
		recoverButton.Text = recoverHint .. Strings.get("action.recover")
		layoutClock()
	end

	gui.Parent = playerGui
	bindButton(PlayerInput.ANCHOR_ACTION, anchorButton)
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

	local function renderClock()
		local clock = GravityState.resolve(DisplayClock.now())
		panel.Visible = clock ~= nil
		if clock == nil then
			warning.Visible = false
			return
		end
		local isDown = clock.phase == "DOWN"
		local countdown = GravityClock.formatCountdown(clock.remaining)
		local level = GravityClock.warningFor(
			clock.remaining,
			GravityConfig.Cycle.WarningSeconds,
			GravityConfig.Cycle.UrgentSeconds
		)
		local color = if isDown then COLORS.down else COLORS.up
		arrow.Text = if isDown then "▼" else "▲"
		arrow.TextColor3 = color
		phaseText.Text = Strings.get(if isDown then "hud.phase.down" else "hud.phase.up")
		phaseText.TextColor3 = color
		nextText.Text = Strings.get(if isDown then "hud.next.up" else "hud.next.down", { time = countdown })
		nextText.TextColor3 = if level == "URGENT" then COLORS.urgent else COLORS.text
		stroke.Color = if level == "URGENT" then COLORS.urgent else color

		if compact and level ~= "NONE" then
			phaseText.Text = Strings.get(if isDown then "hud.short.up" else "hud.short.down")
			phaseText.TextColor3 = COLORS.urgent
		end
		warning.Visible = level ~= "NONE" and not compact
		if warning.Visible then
			warning.Text = Strings.get(if isDown then "hud.warning.up" else "hud.warning.down")
			warning.TextColor3 = if level == "URGENT" then COLORS.urgent else COLORS.text
		end
		-- A gentle size pulse in the last seconds only, and none at all with reduced motion.
		local pulse = level == "URGENT" and not GuiService.ReducedMotionEnabled
		stroke.Thickness = if pulse then 3 + math.sin(clock.remaining * math.pi * 2) else 2
	end

	local function renderAction()
		local state = LocalAvatar.getState()
		if not SyncGate.isOpen() then
			anchorButton.Visible = false
			message.Text = Strings.get("state.syncing")
			message.TextColor3 = COLORS.muted
			return
		end
		if state == nil then
			anchorButton.Visible = false
			message.Text = ""
			return
		end
		local anchored = state.State == "ANCHORED"
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		-- Touch players keep the button on screen (dimmed), so it can be pressed early and never jumps around.
		local hasTarget = AnchorHighlight.getTargetId() ~= nil
		anchorButton.Visible = anchored or hasTarget or touch
		anchorButton.BackgroundTransparency = if anchored or hasTarget then 0 else 0.55
		anchorButton.BackgroundColor3 = if anchored then COLORS.release else COLORS.hold
		anchorButton.Text = anchorHint .. Strings.get(if anchored then "action.release" else "action.hold")

		local sinceReject = time() - state.RejectAt
		if state.RejectReason ~= "" and sinceReject >= 0 and sinceReject < REJECT_SECONDS then
			message.Text = Strings.get("reject." .. state.RejectReason)
			message.TextColor3 = COLORS.urgent
		else
			message.Text = Strings.get("state." .. string.lower(state.State))
			message.TextColor3 = COLORS.muted
		end
	end

	RunService.PreRender:Connect(function()
		renderClock()
		renderAction()
	end)
end

return HudController
