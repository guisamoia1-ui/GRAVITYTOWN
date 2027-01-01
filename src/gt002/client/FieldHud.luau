--!strict
-- FieldHud: one small plate for the work in the field, under the round map: what is going on, how long, and at most two
-- answers; under it the tools of the salvage yard while one is there. The plate is a view of FieldGuide's panel and sends
-- requests, nothing else.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityClock = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityClock"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local WIDTH = 240
local UNDER_MAP = 52 -- px: the name of the quarter stands between the two

local FieldHud = {}

type NewAction = (name: string, keys: { Enum.KeyCode }, handler: () -> ()) -> InputAction

local function keyName(keyboard: string, gamepad: string): string
	local input = UserInputService.PreferredInput
	return if input == Enum.PreferredInput.KeyboardAndMouse then `[{keyboard}]  ` elseif input == Enum.PreferredInput.Gamepad then `[{gamepad}]  ` else ""
end

-- Returns a function that shows the plate for this frame and says where it ends (its lower edge), or 0 when it is hidden.
function FieldHud.create(gui: ScreenGui, newAction: NewAction): (view: Courier.View?, fit: ScreenFit.Fit, cardBottom: number, allowed: boolean) -> number
	local plate = UiKit.plate(gui, "Field")
	plate.AutomaticSize = Enum.AutomaticSize.Y
	plate.Visible = false
	UiKit.pad(plate, 11, 7)
	UiKit.stack(plate, 3)
	local title = UiKit.text(plate, "Title", 15, true, C.gold)
	local line = UiKit.text(plate, "Line", 13, false)
	local clock = UiKit.text(plate, "Clock", 13, true, C.muted)
	for order, label in { title, line, clock } do
		label.LayoutOrder = order
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
	end
	local function row(name: string, order: number): Frame
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, 0, 0, 38)
		frame.LayoutOrder = order
		UiKit.stack(frame, 8, Enum.FillDirection.Horizontal)
		frame.Parent = plate
		return frame
	end
	local answers, tools = row("Answers", 4), row("Tools", 5)
	local function button(parent: Frame, name: string, order: number, color: Color3): TextButton
		local new = UiKit.button(parent, name, 13)
		new.LayoutOrder = order
		new.Size = UDim2.new(0.5, -4, 1, 0)
		new.TextWrapped = true
		new.BackgroundColor3 = color
		return new
	end
	local yes, no = button(answers, "Yes", 1, C.green), button(answers, "No", 2, C.plateLight)
	local shield, tether = button(tools, "Shield", 1, C.plateLight), button(tools, "Tether", 2, C.plateLight)

	local shown: Courier.View? = nil -- what the plate says now; nil while it is hidden
	local function answer(which: "yes" | "no")
		local panel = if shown and shown.advice then shown.advice.panel else nil
		local chosen = if panel then (panel :: any)[which] else nil
		if chosen then
			Courier.request(chosen.action, chosen.id)
		end
	end
	local function use(tool: string)
		if shown and shown.advice and shown.advice.tools then
			Courier.request(tool, "")
		end
	end
	local function bind(name: string, keys: { Enum.KeyCode }, screen: TextButton, handler: () -> ())
		local press = Instance.new("InputBinding")
		press.Name = "ScreenButton"
		press.UIButton = screen
		press.Parent = newAction(name, keys, handler)
	end
	bind("FieldYesAction", { Enum.KeyCode.Y, Enum.KeyCode.DPadRight }, yes, function()
		answer("yes")
	end)
	bind("FieldNoAction", { Enum.KeyCode.N, Enum.KeyCode.DPadLeft }, no, function()
		answer("no")
	end)
	bind("ShieldAction", { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 }, shield, function()
		use("SHIELD")
	end)
	bind("TetherAction", { Enum.KeyCode.T, Enum.KeyCode.ButtonR1 }, tether, function()
		use("TETHER")
	end)

	return function(view, fit, cardBottom, allowed)
		local advice = if view and allowed then view.advice else nil
		local panel, kit = if advice then advice.panel else nil, if advice then advice.tools else nil
		plate.Visible = panel ~= nil or kit ~= nil
		shown = if plate.Visible then view else nil
		if not plate.Visible then
			return 0
		end
		if fit.compact then
			plate.AnchorPoint = Vector2.zero
			local above = if fit.portrait and fit.map then math.max(cardBottom, fit.map.Max.Y) else cardBottom
			plate.Position = UDim2.fromOffset(ScreenFit.CARD.X, above + ScreenFit.GAP)
			plate.Size = UDim2.fromOffset(ScreenFit.CARD.WIDTH, 0)
			title.TextSize, line.TextSize = 13, 12
		else
			plate.AnchorPoint = Vector2.new(1, 0)
			plate.Position = UDim2.new(1, -12, 0, (if fit.map then fit.map.Max.Y else 136) + UNDER_MAP)
			plate.Size = UDim2.fromOffset(WIDTH, 0)
			title.TextSize, line.TextSize = 16, 15
		end
		local now = workspace:GetServerTimeNow()
		title.Text = if panel then panel.title else UptownStrings.get("yard.title")
		line.Visible = panel ~= nil and panel.line ~= ""
		clock.Visible = panel ~= nil and panel.till ~= nil
		answers.Visible = panel ~= nil and (panel.yes ~= nil or panel.no ~= nil)
		if panel then
			line.Text = panel.line
			clock.Text = if panel.till then GravityClock.formatCountdown(math.max(0, panel.till - now)) else ""
			yes.Visible, no.Visible = panel.yes ~= nil, panel.no ~= nil
			yes.Text = if panel.yes then keyName("Y", "▶") .. UptownStrings.get(panel.yes.key) else ""
			no.Text = if panel.no then keyName("N", "◀") .. UptownStrings.get(panel.no.key) else ""
		end
		tools.Visible = kit ~= nil
		if kit then
			for screen, entry in { [shield] = { "Q", "LB", "tool.shield", kit.shieldReadyAt }, [tether] = { "T", "RB", "tool.tether", kit.tetherReadyAt } } :: { [TextButton]: { any } } do
				local wait = entry[4] - now
				screen.Text = keyName(entry[1], entry[2]) .. UptownStrings.get(entry[3]) .. (if wait > 0 then `  {math.ceil(wait)}` else "")
				screen.BackgroundColor3 = if wait > 0 then C.disabled else C.plateLight
			end
		end
		return plate.AbsolutePosition.Y - gui.AbsolutePosition.Y + plate.AbsoluteSize.Y
	end
end

return FieldHud
