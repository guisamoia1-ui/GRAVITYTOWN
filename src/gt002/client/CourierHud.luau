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
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local PlayerInput = require(GravityLab:WaitForChild("Simulation"):WaitForChild("PlayerInput"))
local Strings = require(GravityLab:WaitForChild("Strings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local KeyTap = require(lab:WaitForChild("KeyTap"))
local SyncGate = require(lab:WaitForChild("SyncGate"))
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local CityPlan = require(script.Parent.CityPlan)
local ContractBoard = require(script.Parent.ContractBoard)
local Courier = require(script.Parent.Courier)
local Dialogue = require(script.Parent.Dialogue)
local FieldHud = require(script.Parent.FieldHud)
local GearPanel = require(script.Parent.GearPanel)
local LedgerPanel = require(script.Parent.LedgerPanel)
local ShiftGuide = require(script.Parent.ShiftGuide)
local Side = require(script.Parent.Side)
local TownMenu = require(script.Parent.TownMenu)
local UiKit = require(script.Parent.UiKit)
local Vista = require(script.Parent.Vista)
local Waypoint = require(script.Parent.Waypoint)

local C = UiKit.Colors
local CLOCK_HALF_WIDTH = 150 -- the GT-001 clock plate, at the top centre
local CARD_WIDTH = 292
local TOUCH_WIDTH, TOUCH_GAP = 132, 14
local TOAST_SECONDS = { good = 3.5, bad = 2.5, long = 6 }
local TOAST_SHARED_SECONDS = 2.2 -- of a good message while another one waits behind it
local LOADING_NOTICE_SECONDS = 1.5 -- a profile that takes longer than this is worth a word
local UNSAVED_NOTICE_SECONDS = 3 -- a delivery that takes longer than this to be stored says so on the card
local WARD_SETTLE_SECONDS = 0.8 -- in a ward this long before its name is shown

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
	KeyTap.onPressed(action, handler)
	action.Parent = context
	return action
end

local lastContract = "" -- the one the board was last seen with

local function idOf(contract: any): string
	return if contract then contract.id else ""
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
	elseif CityPlan.isOpen() then
		CityPlan.close()
		return
	elseif GearPanel.isOpen() then
		GearPanel.close()
		return
	elseif LedgerPanel.isOpen() then
		LedgerPanel.close()
		return
	end
	if view.prompt then
		Courier.request(view.prompt.action, view.prompt.id)
		return
	elseif ShiftGuide.act(view.action :: any) then
		return
	end
	local contract = view.snapshot.contract
	if view.action == "OPEN_BOARD" and view.situation.terminalId then
		lastContract = idOf(contract) -- it may have ended in this very frame: that is no reason to close the board again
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
	local saving = UiKit.text(card, "Saving", 12, false, C.redText)
	for order, label in { shift, wallet, objective, hint, cargo, saving } do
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

	-- Good news queue up, because one delivery can bring a receipt, a licence and the end of the shift at once. A refusal
	-- answers what was just pressed, so it goes first.
	type Toast = { heading: string, text: string, good: boolean, left: number, shown: boolean }
	local toasts: { Toast } = {}

	local function showToast(deltaTime: number)
		local now = toasts[1]
		if now == nil then
			toast.Visible = false
			return
		end
		toast.Visible = true
		toastTitle.Text = now.heading
		toastTitle.Visible = now.heading ~= ""
		toastText.Text = now.text
		toastText.TextSize = if now.good then 22 else 16
		toastText.TextColor3 = if now.good then C.gold else C.cream
		toastTitle.TextColor3 = C.greenText
		toastEdge.Color = if now.good then C.green else C.red
		-- A receipt that a refusal pushed aside was already read: its time keeps running, so the two never add up and whoever
		-- received the box still gets to say thank you.
		local behind = toasts[2]
		if not now.good and behind and behind.shown then
			behind.left -= deltaTime
			if behind.left <= 0 then
				table.remove(toasts, 2)
			end
		end
		now.shown = true
		now.left = math.min(now.left - deltaTime, if toasts[2] then TOAST_SHARED_SECONDS else math.huge)
		if now.left <= 0 then
			table.remove(toasts, 1)
		end
	end

	local say: (heading: string, text: string, good: boolean, seconds: number?) -> ()
	local showDialogue = Dialogue.create(gui)
	local menuButton, placeMenu = TownMenu.create(gui)
	menuButton.Activated:Connect(TownMenu.toggle)

	function say(heading: string, text: string, good: boolean, seconds: number?)
		local entry = { heading = heading, text = text, good = good, left = seconds or (if good then TOAST_SECONDS.good else TOAST_SECONDS.bad), shown = false }
		if good then
			table.insert(toasts, entry)
			return
		end
		if toasts[1] and not toasts[1].good then
			table.remove(toasts, 1)
		end
		table.insert(toasts, 1, entry)
	end

	ShiftGuide.onFinished = function()
		say(UptownStrings.get("shift.done"), UptownStrings.get("shift.done.about"), true, TOAST_SECONDS.long)
	end

	Courier.onNotice(function(kind, data)
		if kind == "RECEIPT" then
			local reward = UptownStrings.get("reward", { credits = tostring(data.credits), reputation = tostring(data.reputation) })
			if data.condition and data.condition < 100 then
				reward ..= "  ·  " .. UptownStrings.get("toast.condition", { condition = tostring(data.condition) })
			end
			if data.bonus and data.bonus > 0 then
				reward ..= "  ·  " .. UptownStrings.get("toast.express", { bonus = tostring(data.bonus) })
			end
			say(UptownStrings.get("toast.receipt"), "+" .. reward, true)
		elseif kind == "BOUGHT" then
			say("", UptownStrings.get(if data.worn then "toast.bought" else "toast.bought.kept", { gear = UptownStrings.get(`gear.{data.gearId}`) }), true)
		elseif kind == "HURT" then
			say("", UptownStrings.get("toast.hurt", { condition = tostring(data.condition) }), false)
		elseif kind == "LICENSE" then
			say(UptownStrings.get("toast.license"), UptownStrings.get(`license.{data.licenseId}`), true)
		elseif kind == "QUEST" and data.done then
			local reward = UptownStrings.get("reward", { credits = tostring(data.credits), reputation = tostring(data.reputation) })
			say(UptownStrings.get("toast.quest.done", { quest = UptownStrings.get(`quest.{data.questId}`) }), "+" .. reward, true)
		elseif kind == "QUEST" and data.step == 0 then
			say(UptownStrings.get("toast.quest"), UptownStrings.get(`quest.{data.questId}`), true, TOAST_SECONDS.bad)
		elseif kind == "FIELD" then
			say("", UptownStrings.get(`toast.{data.key}`, { name = data.name or "" }), true, data.long and TOAST_SECONDS.long or TOAST_SECONDS.good)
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
	for index, key in { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine } do
		newAction(`BoardAction{index}`, { key }, function()
			ContractBoard.press(index)
		end)
	end

	newAction("MenuAction", { Enum.KeyCode.M, Enum.KeyCode.DPadUp }, TownMenu.toggle)

	local showField = FieldHud.create(gui, newAction)

	ContractBoard.create(gui)
	TownMenu.onMap = CityPlan.toggle
	TownMenu.onGear = GearPanel.toggle
	TownMenu.onLedger = LedgerPanel.toggle
	ContractBoard.onGear(function(gearId)
		ContractBoard.close()
		GearPanel.open(gearId)
	end)
	local boardScale = Instance.new("UIScale")
	boardScale.Parent = gui:FindFirstChild("ContractBoard")

	local playerGui = player:WaitForChild("PlayerGui")
	gui.Parent = playerGui
	-- Not under the Player: there, Server Authority sends every action to the server as simulation input and may run it
	-- again when it corrects the client, which would press F twice. These keys only work the interface.
	context.Parent = GravityTown

	local ward: string?, wardSince, wardShown = nil, 0, ""
	-- The map, the catalogue and the book show one side of the city, so they are made when this courier's side is known.
	local placePanels: { (fit: ScreenFit.Fit, view: Courier.View?) -> () } = {}
	local function makePanels(side: string)
		UptownStrings.setFaction(side)
		wardShown = Regions.of(side).home -- everybody starts there and knows it
		placePanels = { CityPlan.create(gui), GearPanel.create(gui), LedgerPanel.create(gui) }
	end
	local unsavedSince: number? = nil
	local startedAt = os.clock()

	-- The thumb's buttons of the GT-001 HUD, and jump, in this gui's coordinates. Empty without touch.
	local function thumbButtons(): { [string]: Rect }
		local found = {}
		if UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
			return found
		end
		local labHud = playerGui:FindFirstChild("GravityHud")
		local touchGui = playerGui:FindFirstChild("TouchGui")
		for name, instance in
			{
				hold = labHud and labHud:FindFirstChild("AnchorButton"),
				safe = labHud and labHud:FindFirstChild("RecoverButton"),
				jump = touchGui and touchGui:FindFirstChild("JumpButton", true),
			} :: { [string]: any }
		do
			if instance and instance:IsA("GuiObject") and instance.AbsoluteSize.X > 0 then
				local from = instance.AbsolutePosition - gui.AbsolutePosition
				found[name] = Rect.new(from, from + instance.AbsoluteSize)
			end
		end
		return found
	end

	-- Returns how this screen is shared and what the waypoint must not cover.
	local function layout(): (ScreenFit.Fit, { Rect })
		local fit = ScreenFit.of(gui)
		local size = fit.size
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		if fit.compact then
			card.Position = UDim2.fromOffset(ScreenFit.CARD.X, ScreenFit.CARD.Y)
			card.Size = UDim2.fromOffset(math.min(ScreenFit.CARD.WIDTH, size.X - ScreenFit.MENU - ScreenFit.GAP - 24), 0)
			wallet.TextSize, objective.TextSize, hint.TextSize, cargo.TextSize, shift.TextSize = 12, 14, 12, 12, 11
		else
			card.Position = UDim2.fromOffset(12, 8)
			-- Never under the clock, however narrow the window is.
			card.Size = UDim2.fromOffset(math.clamp(size.X / 2 - CLOCK_HALF_WIDTH - 24 - ScreenFit.MENU, 180, CARD_WIDTH), 0)
			wallet.TextSize, objective.TextSize, hint.TextSize, cargo.TextSize, shift.TextSize = 15, 17, 13, 13, 12
		end
		placeMenu(card.Position.X.Offset + card.Size.X.Offset + ScreenFit.GAP, card.Position.Y.Offset, if fit.compact or touch then ScreenFit.MENU else 36, fit.compact)

		local covered: { Rect } = {}
		local corner: Rect? = nil
		if touch then
			local thumbs = thumbButtons()
			for _, area in thumbs do
				table.insert(covered, area)
			end
			-- Above the thumb's HOLD ON button, which is always on the screen on a phone.
			local hold = thumbs.hold or Rect.new(size - Vector2.new(262, 92), size - Vector2.new(130, 20))
			local left, top = hold.Min.X, hold.Min.Y
			-- and clear of BACK TO SAFETY, which ends the contract: a thumb must never hit it by mistake.
			if thumbs.safe then
				left = math.min(left, thumbs.safe.Min.X - TOUCH_GAP - TOUCH_WIDTH)
				top = math.min(top, thumbs.safe.Min.Y)
			end
			corner = Rect.new(Vector2.new(hold.Min.X, top), size)
			button.AnchorPoint = Vector2.new(0, 1)
			button.Position = UDim2.fromOffset(left, hold.Min.Y - 34)
			button.Size = UDim2.fromOffset(TOUCH_WIDTH, 60)
			button.TextSize = 16
			if button.Visible then
				table.insert(covered, Rect.new(left, hold.Min.Y - 94, left + TOUCH_WIDTH, hold.Min.Y - 34))
			end
		else
			button.AnchorPoint = Vector2.new(0.5, 1)
			-- Above HOLD ON and its line when a ring is in reach too, or one would hide the other.
			local labHud = playerGui:FindFirstChild("GravityHud")
			local hold = labHud and labHud:FindFirstChild("AnchorButton")
			button.Position = UDim2.new(0.5, 0, 1, if hold and hold:IsA("GuiObject") and hold.Visible then -168 else -84)
			button.Size = UDim2.fromOffset(220, 48)
			button.TextSize = 18
		end
		-- The board makes room for the thumb's buttons too.
		local boardShift
		boardScale.Scale, boardShift = ScreenFit.board(size, fit.compact, Vector2.new(ContractBoard.WIDTH, ContractBoard.TALLEST), if fit.compact then 0 else ContractBoard.OFFSET_Y, corner)
		ContractBoard.setShift(boardShift, fit.compact)
		return fit, covered
	end

	-- The name of a ward, when the courier walks into it.
	local function announceWard(view: Courier.View?)
		local now = if view then view.situation.ward else nil
		if now ~= ward then
			ward, wardSince = now, os.clock()
		elseif now and now ~= wardShown and os.clock() - wardSince > WARD_SETTLE_SECONDS then
			wardShown = now
			say(string.upper(UptownStrings.get(`ward.{now}`)), UptownStrings.get(`district.{CityMap.Wards[now].district}`), true, TOAST_SECONDS.bad)
		end
	end

	local function render(deltaTime: number)
		local side = if #placePanels == 0 then Side.get() else nil
		if side then
			makePanels(side)
		end
		local fit, covered = layout()
		local view = Courier.view()
		announceWard(view)
		for _, place in placePanels do
			place(fit, view)
		end
		local save = Courier.getSave()
		local loading = Courier.getSnapshot() == nil and Side.get() ~= nil and os.clock() - startedAt > LOADING_NOTICE_SECONDS and SyncGate.isOpen()
		local looking, boardOpen = Vista.isPlaying(), ContractBoard.isOpen() or CityPlan.isOpen() or GearPanel.isOpen() or LedgerPanel.isOpen()
		-- On a phone the board takes the place of the card and of the messages, and the menu that of the card.
		local roomForCard = not looking and not (fit.compact and boardOpen)
		card.Visible = (view ~= nil or loading) and roomForCard and not (fit.compact and TownMenu.isOpen())
		menuButton.Visible = view ~= nil and roomForCard
		if not menuButton.Visible then
			TownMenu.close()
		end
		ContractBoard.update(view)
		showWaypoint(if boardOpen or looking then nil else view, covered)
		showToast(deltaTime)
		local cardBottom = card.AbsolutePosition.Y - gui.AbsolutePosition.Y + card.AbsoluteSize.Y
		-- On a phone the plate of the field stands under the card, and a message under that where it is held upright.
		local fieldBottom = showField(view, fit, if card.Visible then cardBottom else ScreenFit.CARD.Y, not looking and not boardOpen and not TownMenu.isOpen())
		if fit.compact and fit.portrait then
			cardBottom = math.max(cardBottom, fieldBottom)
		end
		if fit.compact then
			local area = ScreenFit.messageArea(fit, cardBottom)
			toast.Position = UDim2.fromOffset((area.Min.X + area.Max.X) / 2, area.Min.Y)
		else
			toast.Position = UDim2.new(0.5, 0, 0, 128)
		end
		showDialogue(deltaTime, fit, cardBottom, toast.Visible or boardOpen or TownMenu.isOpen())
		wallet.Visible = view ~= nil
		if view == nil then
			button.Visible, shift.Visible, cargo.Visible, saving.Visible = false, false, false, false
			if loading then
				local key = if save.status == "WAITING" then "save.WAITING" else "save.LOADING"
				objective.Text, hint.Text = UptownStrings.get(key), UptownStrings.get(key .. ".hint")
			end
			return
		end
		-- Only trouble is worth room on the screen; the menu always says how it stands.
		-- A payment counts as kept only when the store said so: until then, after a moment, the card says it is not there yet.
		unsavedSince = if save.status == "READY" and save.durable and not save.saved then unsavedSince or os.clock() else nil
		local pending = unsavedSince ~= nil and os.clock() - unsavedSince > UNSAVED_NOTICE_SECONDS
		local trouble = UptownStrings.has(`save.{save.status}.card`)
		saving.Visible = trouble or pending
		if saving.Visible then
			saving.Text = UptownStrings.get(if trouble then `save.{save.status}.card` else "save.pending.card")
			saving.TextColor3 = if trouble then C.redText else C.muted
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
		local words = controlNames()
		words.time = GravityClock.formatCountdown(view.remaining)
		words.place = UptownStrings.get(view.pointKey)
		for name, value in view.words or {} do
			words[name] = value
		end
		objective.Text = UptownStrings.get(view.titleKey, words)
		hint.Text = UptownStrings.get(view.hintKey, words)
		if contract == nil then
			cargo.Visible = false
		else
			cargo.Visible = true
			local locked = contract.status == "IN_TRANSIT"
			local key = if contract.status == "ACCEPTED" then "cargo.waiting" elseif locked then "cargo.LOCKED" else "cargo.OPEN"
			cargo.Text = (if locked then "■  " else "□  ") .. UptownStrings.get(key) -- shape as well as colour
			cargo.TextColor3 = if locked then C.greenText elseif contract.status == "ACCEPTED" then C.muted else C.redText
			local template = DeliveryConfig.Templates[contract.templateId]
			if template.kind ~= "NORMAL" then
				cargo.Text ..= "  ·  " .. UptownStrings.get(`cargo.kind.{template.kind}`)
			end
			if contract.condition then
				cargo.Text ..= "  ·  " .. UptownStrings.get("cargo.condition", { condition = tostring(contract.condition) })
				if contract.condition < 100 then
					cargo.TextColor3 = if contract.condition > 40 then C.gold else C.redText
				end
			end
			if contract.expressUntil then
				local left = contract.expressUntil - workspace:GetServerTimeNow()
				cargo.Text ..= "  ·  " .. (if left > 0 then UptownStrings.get("cargo.express", { time = GravityClock.formatCountdown(left) }) else UptownStrings.get("cargo.express.late"))
			end
		end
		-- A new contract closes the board: the next thing to press is PICK UP.
		if idOf(contract) ~= lastContract then
			lastContract = idOf(contract)
			ContractBoard.close()
		end

		local action = if SyncGate.isOpen() and not boardOpen and not looking then view.action else nil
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
