--!strict
-- CourierHud: shift, wallet, objective and cargo in one small plate, the action button of the counter in reach, and short
-- messages. The clock, the anchor button and Back to Safety stay in the GT-001 HUD, which this never covers. ScreenFit
-- says how both share a phone.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityClock = require(GravityLab:WaitForChild("GravityClock"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local PlayerInput = require(GravityLab:WaitForChild("Simulation"):WaitForChild("PlayerInput"))
local Strings = require(GravityLab:WaitForChild("Strings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local SyncGate = require(lab:WaitForChild("SyncGate"))
local ContractBoard = require(script.Parent.ContractBoard)
local Courier = require(script.Parent.Courier)
local Dialogue = require(script.Parent.Dialogue)
local ShiftGuide = require(script.Parent.ShiftGuide)
local TownMenu = require(script.Parent.TownMenu)
local UiKit = require(script.Parent.UiKit)
local Vista = require(script.Parent.Vista)
local Waypoint = require(script.Parent.Waypoint)

local C = UiKit.Colors
local CLOCK_HALF_WIDTH = 150 -- the GT-001 clock plate, at the top centre
local CARD_WIDTH = 292
local TOUCH_WIDTH, TOUCH_GAP = 132, 14
local TOAST_SECONDS = { good = 3.5, bad = 2.5, shift = 6 }

local CourierHud = {}

CourierHud.ACTION = "InteractAction"

local context: InputContext

local function newAction(name: string, keys: { Enum.KeyCode }, handler: () -> ()): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Pressed:Connect(handler)
	action.Parent = context
	return action
end

-- What the action button does now. The key, the button on the screen and a gamepad all end up here.
function CourierHud.interact()
	local view = Courier.view()
	if view == nil or not SyncGate.isOpen() then
		return
	end
	if Vista.isPlaying() then
		Vista.cancel()
		return
	end
	if ContractBoard.isOpen() then
		ContractBoard.close()
		return
	end
	if ShiftGuide.act(view.action) then
		return
	end
	local contract = view.snapshot.contract
	if view.action == "OPEN_BOARD" and view.situation.terminalId then
		ContractBoard.open(view.situation.terminalId)
	elseif contract and (view.action == "PICK_UP" or view.action == "DELIVER") then
		Courier.request(view.action, contract.id)
	end
end

-- The name of a control as this player sees it: the button on the screen, or the key.
local function controlNames(): { [string]: string }
	local input = UserInputService.PreferredInput
	if input == Enum.PreferredInput.Touch then
		return { hold = Strings.get("action.hold"), safe = Strings.get("action.recover") }
	end
	local gamepad = input == Enum.PreferredInput.Gamepad
	local function key(actionName: string): string
		local action = PlayerInput.getAction(Players.LocalPlayer, actionName)
		for _, binding in if action then action:GetChildren() else {} do
			if binding:IsA("InputBinding") and binding.KeyCode ~= Enum.KeyCode.None then
				local name = binding.KeyCode.Name
				local ofGamepad = string.find(name, "^Button") ~= nil or string.find(name, "^DPad") ~= nil
				if ofGamepad == gamepad then
					local text = UserInputService:GetStringForKeyCode(binding.KeyCode)
					return if text ~= "" then text else string.gsub(name, "^Button", "")
				end
			end
		end
		return "?"
	end
	return { hold = `[{key(PlayerInput.ANCHOR_ACTION)}]`, safe = `[{key(PlayerInput.RECOVER_ACTION)}]` }
end

function CourierHud.start()
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "CourierHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 1

	local showWaypoint = Waypoint.create(gui)

	-- Plate: wallet, objective, hint, cargo
	local card = UiKit.plate(gui, "Card")
	card.Position = UDim2.fromOffset(12, 8)
	card.AutomaticSize = Enum.AutomaticSize.Y
	UiKit.pad(card, 12, 8)
	UiKit.stack(card, 3)
	local shift = UiKit.text(card, "Shift", 12, true, C.greenText)
	local wallet = UiKit.text(card, "Wallet", 15, true, C.gold)
	local objective = UiKit.text(card, "Objective", 17, true)
	local hint = UiKit.text(card, "Hint", 13, false, C.muted)
	local cargo = UiKit.text(card, "Cargo", 13, true)
	for order, label in { shift, wallet, objective, hint, cargo } do
		label.LayoutOrder = order
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
	end

	-- Message under the clock, below the GT-001 warning
	local toast = UiKit.plate(gui, "Toast")
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.Position = UDim2.new(0.5, 0, 0, 128)
	toast.AutomaticSize = Enum.AutomaticSize.XY
	toast.Visible = false
	UiKit.pad(toast, 18, 8)
	UiKit.stack(toast, 2).HorizontalAlignment = Enum.HorizontalAlignment.Center
	local toastTitle = UiKit.text(toast, "Title", 15, true)
	local toastText = UiKit.text(toast, "Text", 22, true, C.gold)
	for order, label in { toastTitle, toastText } do
		label.LayoutOrder = order
		label.TextWrapped = false
		label.Size = UDim2.fromOffset(0, 0)
		label.AutomaticSize = Enum.AutomaticSize.XY
	end
	local toastEdge = toast:FindFirstChildOfClass("UIStroke") :: UIStroke
	local toastUntil = 0

	local showDialogue = Dialogue.create(gui)
	local menuButton, placeMenu = TownMenu.create(gui)
	menuButton.Activated:Connect(TownMenu.toggle)

	local function say(heading: string, text: string, good: boolean)
		toastTitle.Text = heading
		toastTitle.Visible = heading ~= ""
		toastText.Text = text
		toastText.TextSize = if good then 22 else 16
		toastText.TextColor3 = if good then C.gold else C.cream
		toastTitle.TextColor3 = C.greenText
		toastEdge.Color = if good then C.green else C.red
		toastUntil = os.clock() + (if good then TOAST_SECONDS.good else TOAST_SECONDS.bad)
	end

	ShiftGuide.onFinished = function()
		say(UptownStrings.get("shift.done"), UptownStrings.get("shift.done.about"), true)
		toastUntil = os.clock() + TOAST_SECONDS.shift
		Dialogue.sayOnce("Clerk", "say.receive.RETURN")
		local snapshot = Courier.getSnapshot()
		if snapshot and not snapshot.upgrades.MK2 then
			Dialogue.sayOnce("Clerk", "say.clerk.after")
		end
	end

	Courier.onNotice(function(kind, data)
		if kind == "RECEIPT" then
			local reward = UptownStrings.get("reward", { credits = tostring(data.credits), reputation = tostring(data.reputation) })
			say(UptownStrings.get("toast.receipt"), "+" .. reward, true)
		elseif kind == "BOUGHT" then
			say("", UptownStrings.get("toast.bought", { upgrade = UptownStrings.get(`upgrade.{data.upgradeId}`) }), true)
		elseif kind == "ENDED" then
			say("", UptownStrings.get(`ended.{data.reason}`), false)
		elseif kind == "REFUSED" then
			say("", UptownStrings.get(`refused.{data.reason}`), false)
		end
	end)

	-- Action button
	local button = UiKit.button(gui, "InteractButton", 18)
	button.Visible = false
	context = Instance.new("InputContext")
	context.Name = "CourierContext"
	local interact = newAction(CourierHud.ACTION, { Enum.KeyCode.F, Enum.KeyCode.ButtonY }, CourierHud.interact)
	local press = Instance.new("InputBinding")
	press.Name = "ScreenButton"
	press.UIButton = button
	press.Parent = interact
	for index, key in { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four } do
		newAction(`BoardAction{index}`, { key }, function()
			ContractBoard.press(index)
		end)
	end

	newAction("MenuAction", { Enum.KeyCode.M, Enum.KeyCode.DPadUp }, TownMenu.toggle)

	ContractBoard.create(gui)
	local boardScale = Instance.new("UIScale")
	boardScale.Parent = gui:FindFirstChild("ContractBoard")

	local playerGui = player:WaitForChild("PlayerGui")
	gui.Parent = playerGui
	-- Not under the Player: there, Server Authority sends every action to the server as simulation input and may run it
	-- again when it corrects the client, which would press F twice. These keys only work the interface.
	context.Parent = GravityTown

	local lastContract = ""

	local function layout(): ScreenFit.Fit
		local fit = ScreenFit.of(gui)
		local size = fit.size
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		if fit.compact then
			card.Position = UDim2.fromOffset(ScreenFit.CARD.X, ScreenFit.CARD.Y)
			card.Size = UDim2.fromOffset(math.min(ScreenFit.CARD.WIDTH, size.X - ScreenFit.MENU - ScreenFit.GAP - 24), 0)
			wallet.TextSize, objective.TextSize, hint.TextSize, cargo.TextSize, shift.TextSize = 12, 14, 12, 12, 11
			boardScale.Scale = math.clamp(math.min((size.Y - 8) / ContractBoard.TALLEST, (size.X - 16) / ContractBoard.WIDTH), 0.5, 1)
		else
			card.Position = UDim2.fromOffset(12, 8)
			-- Never under the clock, however narrow the window is.
			card.Size = UDim2.fromOffset(math.clamp(size.X / 2 - CLOCK_HALF_WIDTH - 24 - ScreenFit.MENU, 180, CARD_WIDTH), 0)
			wallet.TextSize, objective.TextSize, hint.TextSize, cargo.TextSize, shift.TextSize = 15, 17, 13, 13, 12
			boardScale.Scale = math.clamp((size.Y - 72) / ContractBoard.TALLEST, 0.64, 1) -- between the clock and the lower edge
		end
		placeMenu(card.Position.X.Offset + card.Size.X.Offset + ScreenFit.GAP, card.Position.Y.Offset, if fit.compact or touch then ScreenFit.MENU else 36)
		local boardShift = 0
		if touch then
			-- Above the thumb's HOLD ON button, which is always on the screen on a phone.
			local lab = playerGui:FindFirstChild("GravityHud")
			local anchor = lab and lab:FindFirstChild("AnchorButton")
			local corner = if anchor and anchor:IsA("GuiObject") then anchor.AbsolutePosition - gui.AbsolutePosition else size - Vector2.new(262, 92)
			local left = corner.X
			-- and clear of BACK TO SAFETY, which ends the contract: a thumb must never hit it by mistake.
			local recover = lab and lab:FindFirstChild("RecoverButton")
			if recover and recover:IsA("GuiObject") then
				left = math.min(left, recover.AbsolutePosition.X - gui.AbsolutePosition.X - TOUCH_GAP - TOUCH_WIDTH)
			end
			button.AnchorPoint = Vector2.new(0, 1)
			button.Position = UDim2.fromOffset(left, corner.Y - 34)
			button.Size = UDim2.fromOffset(TOUCH_WIDTH, 60)
			button.TextSize = 16
			-- The board makes room for the thumb's buttons too.
			local boardRight = size.X / 2 + ContractBoard.WIDTH * boardScale.Scale / 2
			boardShift = math.min(0, corner.X - TOUCH_GAP - boardRight)
		else
			button.AnchorPoint = Vector2.new(0.5, 1)
			button.Position = UDim2.new(0.5, 0, 1, -84)
			button.Size = UDim2.fromOffset(220, 48)
			button.TextSize = 18
		end
		ContractBoard.setShift(if fit.compact then math.max(boardShift, ContractBoard.WIDTH * boardScale.Scale / 2 + 8 - size.X / 2) else boardShift, fit.compact)
		return fit
	end

	local function render(deltaTime: number)
		local fit = layout()
		local view = Courier.view()
		local looking, boardOpen = Vista.isPlaying(), ContractBoard.isOpen()
		-- On a phone the board takes the place of the card and of the messages.
		card.Visible = view ~= nil and not looking and not (fit.compact and boardOpen)
		menuButton.Visible = card.Visible
		if not card.Visible then
			TownMenu.close()
		end
		ContractBoard.update(view)
		showWaypoint(if boardOpen or looking then nil else view)
		toast.Visible = os.clock() < toastUntil
		local cardBottom = card.AbsolutePosition.Y - gui.AbsolutePosition.Y + card.AbsoluteSize.Y
		if fit.compact then
			local area = ScreenFit.messageArea(fit, cardBottom)
			toast.Position = UDim2.fromOffset((area.Min.X + area.Max.X) / 2, area.Min.Y)
		else
			toast.Position = UDim2.new(0.5, 0, 0, 128)
		end
		showDialogue(deltaTime, fit, cardBottom, toast.Visible or boardOpen or TownMenu.isOpen())
		if view == nil then
			button.Visible = false
			return
		end
		local status, count, total = ShiftGuide.status()
		shift.Visible = status == "ACTIVE" and view.guidance ~= nil
		if shift.Visible then
			shift.Text = UptownStrings.get("shift.progress", { marks = string.rep("■", count) .. string.rep("□", total - count) })
		end
		local snapshot = view.snapshot
		local contract = snapshot.contract
		wallet.Text = UptownStrings.get("wallet.credits", { credits = tostring(snapshot.credits) })
			.. "   ·   "
			.. UptownStrings.get("wallet.reputation", { reputation = tostring(snapshot.reputation) })
		objective.Text = UptownStrings.get(view.titleKey)
		local words = controlNames()
		words.time = GravityClock.formatCountdown(view.remaining)
		hint.Text = UptownStrings.get(view.hintKey, words)
		if contract == nil then
			cargo.Visible = false
		else
			cargo.Visible = true
			local locked = contract.status == "IN_TRANSIT"
			local key = if contract.status == "ACCEPTED" then "cargo.waiting" elseif locked then "cargo.LOCKED" else "cargo.OPEN"
			cargo.Text = (if locked then "■  " else "□  ") .. UptownStrings.get(key) -- shape as well as colour
			cargo.TextColor3 = if locked then C.greenText elseif contract.status == "ACCEPTED" then C.muted else C.redText
		end
		-- A new contract closes the board: the next thing to press is PICK UP.
		local id = if contract then contract.id else ""
		if id ~= lastContract then
			lastContract = id
			ContractBoard.close()
		end

		local action = if SyncGate.isOpen() and not ContractBoard.isOpen() and not looking then view.action else nil
		button.Visible = action ~= nil
		if action then
			local keyboard = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
			local gamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			button.Text = (if keyboard then "[F]  " elseif gamepad then "[Y]  " else "") .. UptownStrings.get(`action.{action}`)
			local ready = action ~= "DELIVER" or (contract ~= nil and contract.status == "IN_TRANSIT")
			button.BackgroundColor3 = if not ready then C.disabled elseif action == "OPEN_BOARD" or action == "TALK" then C.plateLight elseif action == "LOOK" then C.copper else C.green
		end
		local pulse = action == "DELIVER" and not GuiService.ReducedMotionEnabled
		button.BackgroundTransparency = if pulse then 0.1 + 0.1 * math.sin(os.clock() * 5) else 0.05
	end
	RunService.PreRender:Connect(render)
end

return CourierHud
