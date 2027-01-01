--!strict
-- CourierHud: what a courier needs to know, at the edges of the screen (board GT-B01-HUD-03): the objective in the upper left
-- corner, the round map in the upper right one, the load in the lower left one, the action button of the counter in reach,
-- and short messages under the gauge. The gauge, Grip and Back to safety are the GravityHud's, which this never covers.
-- ScreenFit says how both share a screen. Credits and Reputation are in the menu, and here for a moment when they change.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityClock = require(GravityLab:WaitForChild("GravityClock"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AscensionRules = require(GravityTown:WaitForChild("AscensionRules"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local PlayerInput = require(GravityLab:WaitForChild("Simulation"):WaitForChild("PlayerInput"))
local Strings = require(GravityLab:WaitForChild("Strings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local ScreenFit = require(lab:WaitForChild("ScreenFit"))
local KeyTap = require(lab:WaitForChild("KeyTap"))
local SyncGate = require(lab:WaitForChild("SyncGate"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local AdventureHud = require(script.Parent.AdventureHud)
local AscensionGuide = require(script.Parent.AscensionGuide)
local Assist = require(script.Parent.Assist)
local CargoPlate = require(script.Parent.CargoPlate)
local Chimes = require(script.Parent.Chimes)
local CityPlan = require(script.Parent.CityPlan)
local ContractBoard = require(script.Parent.ContractBoard)
local Courier = require(script.Parent.Courier)
local Descent = require(script.Parent.Descent)
local Dialogue = require(script.Parent.Dialogue)
local Discoveries = require(script.Parent.Discoveries)
local FieldHud = require(script.Parent.FieldHud)
local GearPanel = require(script.Parent.GearPanel)
local LedgerPanel = require(script.Parent.LedgerPanel)
local SoundPanel = require(script.Parent.SoundPanel)
local MiniMap = require(script.Parent.MiniMap)
local ObjectiveCard = require(script.Parent.ObjectiveCard)
local ShiftGuide = require(script.Parent.ShiftGuide)
local Side = require(script.Parent.Side)
local Stride = require(script.Parent.Stride)
local Toasts = require(script.Parent.Toasts)
local TownMenu = require(script.Parent.TownMenu)
local TrialGuide = require(script.Parent.TrialGuide)
local PartyPanel = require(script.Parent.PartyPanel)
local TrialsPanel = require(script.Parent.TrialsPanel)
local TrialRules = require(GravityTown:WaitForChild("TrialRules"))
local UiKit = require(script.Parent.UiKit)
local Vista = require(script.Parent.Vista)
local Waypoint = require(script.Parent.Waypoint)

local C = UiKit.Colors
local TOUCH_WIDTH, TOUCH_GAP = 132, 14
local TOAST_WIDTH, TOAST_TOP = 440, ScreenFit.GAUGE_TOP + ScreenFit.GAUGE.Y + ScreenFit.ALERT + 4 -- under the gauge and its alert
local HINT_SECONDS = 6 -- a hint that only explains stays this long
local WALLET_SECONDS = 4 -- the purse, after it changed
local LOADING_NOTICE_SECONDS = 1.5 -- a profile that takes longer than this is worth a word
local UNSAVED_NOTICE_SECONDS = 3 -- a delivery that takes longer than this to be stored says so on the card
local GRIP_BOTTOM = 80 -- of Grip and its line, from the lower edge, without a thumb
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
	elseif SoundPanel.isOpen() then
		SoundPanel.close()
		return
	elseif TrialsPanel.isOpen() then
		TrialsPanel.close()
		return
	elseif PartyPanel.isOpen() then
		PartyPanel.close()
		return
	end
	if view.prompt then
		if view.prompt.action == "TRIALS" then
			TrialsPanel.open()
		elseif view.prompt.action == "GUARDIAN_GATE" then
			PartyPanel.open(true)
			return
		end
		Courier.request(view.prompt.action, view.prompt.id)
		return
	elseif view.trial then
		TrialGuide.act(view)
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
		return {
			hold = Strings.get("action.hold"),
			safe = Strings.get("action.recover"),
			hook = Strings.get("action.hook"),
			dash = Strings.get("action.dash"),
			strike = UptownStrings.get("control.strike"),
		}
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
	return {
		hold = `[{key(PlayerInput.ANCHOR_ACTION)}]`,
		safe = `[{key(PlayerInput.RECOVER_ACTION)}]`,
		hook = `[{key(PlayerInput.HOOK_ACTION)}]`,
		dash = `[{key(PlayerInput.DASH_ACTION)}]`,
		strike = UptownStrings.get(if gamepad then "control.strike.gamepad" else "control.strike.mouse"),
	}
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

	local card = ObjectiveCard.create(gui)
	local showMap = MiniMap.create(gui)
	local showCargo = CargoPlate.create(gui)
	local toasts = Toasts.create(gui)
	local say = toasts.say
	local showDialogue = Dialogue.create(gui)
	local menuButton, placeMenu = TownMenu.create(gui)
	menuButton.Activated:Connect(TownMenu.toggle)
	local placeSkip = TrialGuide.create(gui)
	local skipAt: Vector2? = nil

	ShiftGuide.onFinished = function()
		say(UptownStrings.get("shift.done"), UptownStrings.get("shift.done.about"), true, Toasts.SECONDS.long)
	end

	Discoveries.start(say, controlNames)

	Courier.onNotice(function(kind, data)
		if kind == "RECEIPT" then
			local contractKey = `contract.{data.templateId}`
			local about: { string } = {} -- what changed the pay comes first: a long name is cut off at the end
			if data.condition and data.condition < 100 then
				table.insert(about, UptownStrings.get("toast.condition", { condition = tostring(data.condition) }))
			end
			if data.bonus and data.bonus > 0 then
				table.insert(about, UptownStrings.get("toast.express", { bonus = tostring(data.bonus) }))
			end
			if UptownStrings.has(contractKey) then
				table.insert(about, UptownStrings.get(contractKey))
			end
			local reward = UptownStrings.get("reward", { credits = tostring(data.credits), reputation = tostring(data.reputation) })
			toasts.receipt(data.contractId, "+" .. reward, table.concat(about, "  ·  "), data.templateId)
		elseif kind == "BOUGHT" then
			say("", UptownStrings.get(if data.worn then "toast.bought" else "toast.bought.kept", { gear = UptownStrings.get(`gear.{data.gearId}`) }), true)
		elseif kind == "HURT" then
			CargoPlate.jolt()
			Stride.jolt()
			Chimes.play("THUD")
			say("", UptownStrings.get("toast.hurt", { condition = tostring(data.condition) }), false)
		elseif kind == "LICENSE" then
			say(UptownStrings.get("toast.license"), UptownStrings.get(`license.{data.licenseId}`), true)
		elseif kind == "QUEST" and data.done then
			local reward = UptownStrings.get("reward", { credits = tostring(data.credits), reputation = tostring(data.reputation) })
			say(UptownStrings.get("toast.quest.done", { quest = UptownStrings.get(`quest.{data.questId}`) }), "+" .. reward, true)
		elseif kind == "QUEST" and data.step == 0 then
			say(UptownStrings.get("toast.quest"), UptownStrings.get(`quest.{data.questId}`), true, Toasts.SECONDS.bad)
		elseif kind == "FIELD" then
			say("", UptownStrings.get(`toast.{data.key}`, { name = data.name or "" }), true, data.long and Toasts.SECONDS.long or Toasts.SECONDS.good)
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
	local placePanels: { (fit: ScreenFit.Fit, view: Courier.View?) -> () } = {}
	for index, key in { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine } do
		newAction(`BoardAction{index}`, { key }, function()
			ContractBoard.press(index)
		end)
	end

	newAction("MenuAction", { Enum.KeyCode.M, Enum.KeyCode.DPadUp }, TownMenu.toggle)
	newAction("PartyAction", { Enum.KeyCode.P }, function()
		if #placePanels > 0 then
			PartyPanel.toggle()
		end
	end)
	newAction("IndexAction", { Enum.KeyCode.J }, function()
		if #placePanels > 0 then
			TrialsPanel.toggle()
		end
	end)
	newAction("SkipTrialAction", { Enum.KeyCode.K, Enum.KeyCode.DPadDown }, TrialGuide.skip)

	local showField = FieldHud.create(gui, newAction)
	local showAdventure = AdventureHud.create(gui, say, toasts.found, newAction)

	ContractBoard.create(gui)
	local function toggleMap()
		if #placePanels > 0 then -- the large map belongs to a side of the city
			CityPlan.toggle()
		end
	end
	TownMenu.onMap = toggleMap
	MiniMap.onTap = toggleMap
	TownMenu.onGear = GearPanel.toggle
	TownMenu.onLedger = LedgerPanel.toggle
	TownMenu.onSound = SoundPanel.toggle
	TownMenu.onParty = PartyPanel.toggle
	TownMenu.onIndex = TrialsPanel.toggle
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
	local function makePanels(side: string)
		UptownStrings.setFaction(side)
		UiKit.setSide(side)
		wardShown = Regions.of(side).home -- everybody starts there and knows it
		placePanels = { CityPlan.create(gui), GearPanel.create(gui), LedgerPanel.create(gui), SoundPanel.create(gui), TrialsPanel.create(gui), PartyPanel.create(gui) }
	end
	local unsavedSince: number? = nil
	local purse: string?, purseUntil = nil, 0
	local hintKey, hintSince = "", 0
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
				hook = labHud and labHud:FindFirstChild("HookButton"),
				dash = labHud and labHud:FindFirstChild("DashButton"),
				jump = touchGui and touchGui:FindFirstChild("JumpButton", true),
			} :: { [string]: any }
		do
			if instance and instance:IsA("GuiObject") and instance.AbsoluteSize.X > 0 and ((name ~= "hook" and name ~= "dash") or instance.Visible) then
				local from = instance.AbsolutePosition - gui.AbsolutePosition
				found[name] = Rect.new(from, from + instance.AbsoluteSize)
			end
		end
		return found
	end

	local clear = false -- nothing lies over the city: as the last frame left it
	-- Returns how this screen is shared and what the waypoint must not cover.
	local function layout(): (ScreenFit.Fit, { Rect }, boolean)
		local fit = ScreenFit.of(gui)
		local size = fit.size
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		local thumbs = thumbButtons()
		local fist = showAdventure(thumbs, clear)
		-- The map ends above Back to safety, or above Grip where that stands lower.
		local buttonsTop = if thumbs.safe
			then thumbs.safe.Min.Y
			else size.Y - GRIP_BOTTOM - ScreenFit.grip(size, touch)
		local map = ScreenFit.map(size, fit.compact, buttonsTop)
		fit.map = map
		local at, width, under = ScreenFit.card(size, fit.compact, map)
		card.place(at, width, fit.compact)
		local side = if fit.compact or touch then ScreenFit.MENU else 36
		if fit.compact and fit.portrait then
			placeMenu(size.X - side - ScreenFit.GAP, map.Max.Y + 4, side, true)
			skipAt = Vector2.new(size.X - TrialGuide.SKIP_WIDTH - ScreenFit.GAP, map.Max.Y + 4)
		else
			skipAt = Vector2.new(at.X + card.width() + ScreenFit.GAP, at.Y + (if fit.compact then 1 else 11))
			placeMenu(at.X + card.width() + ScreenFit.GAP, at.Y + (if fit.compact then 1 else (58 - side) / 2), side, fit.compact)
		end

		local covered: { Rect } = {}
		local corner: Rect? = nil
		if touch then
			for _, area in thumbs do
				table.insert(covered, area)
			end
			if fist then
				table.insert(covered, fist)
			end
			-- Above the thumb's Grip button, which is always on the screen on a phone.
			local hold = thumbs.hold or Rect.new(size - Vector2.new(262, 92), size - Vector2.new(130, 20))
			local left, top = hold.Min.X, hold.Min.Y
			-- and clear of Back to safety, which ends the contract: a thumb must never hit it by mistake.
			if thumbs.safe then
				left = math.min(left, thumbs.safe.Min.X - TOUCH_GAP - TOUCH_WIDTH)
				top = math.min(top, thumbs.safe.Min.Y)
			end
			local bottom = hold.Min.Y - 34
			if size.X > size.Y and thumbs.dash then -- held across: beside the dash, or over the fist that is there in a fight
				left = math.min(left, thumbs.dash.Min.X - 10 - TOUCH_WIDTH)
				bottom = if fist then fist.Min.Y - 8 else bottom
			end
			corner = Rect.new(Vector2.new(if thumbs.hook then math.min(hold.Min.X, thumbs.hook.Min.X) else hold.Min.X, top), size)
			button.AnchorPoint = Vector2.new(0, 1)
			button.Position = UDim2.fromOffset(left, bottom)
			button.Size = UDim2.fromOffset(TOUCH_WIDTH, 60)
			button.TextSize, button.TextWrapped = 16, true
			if button.Visible then
				table.insert(covered, Rect.new(left, bottom - 60, left + TOUCH_WIDTH, bottom))
			end
		else
			button.AnchorPoint = Vector2.new(0.5, 1)
			button.Position = UDim2.new(0.5, 0, 1, -84)
			button.Size = UDim2.fromOffset(220, 48)
			button.TextSize, button.TextWrapped = 18, false
		end
		-- The board makes room for the thumb's buttons too.
		local boardShift
		boardScale.Scale, boardShift = ScreenFit.board(size, fit.compact, Vector2.new(ContractBoard.WIDTH, ContractBoard.TALLEST), if fit.compact then 0 else ContractBoard.OFFSET_Y, corner)
		ContractBoard.setShift(boardShift, fit.compact)
		return fit, covered, under
	end

	-- The name of a ward, when the courier walks into it.
	local function announceWard(view: Courier.View?)
		local now = if view then view.situation.ward else nil
		if now ~= ward then
			ward, wardSince = now, os.clock()
		elseif now and now ~= wardShown and os.clock() - wardSince > WARD_SETTLE_SECONDS then
			wardShown = now
			say(string.upper(UptownStrings.get(`ward.{now}`)), UptownStrings.get(`district.{CityMap.Wards[now].district}`), true, Toasts.SECONDS.bad)
		end
	end

	-- What is worth knowing about the load in hand, in a few words: nil when nothing is carried.
	local function cargoDetail(contract: any): (string?, boolean)
		if contract == nil or contract.status == "ACCEPTED" then
			return nil, false
		elseif contract.status ~= "IN_TRANSIT" then
			return UptownStrings.get("cargo.OPEN"), true
		end
		local kind = DeliveryConfig.Templates[contract.templateId].kind
		local parts: { string }, alarm = {}, false
		if contract.condition then
			table.insert(parts, UptownStrings.get("hud.cargo.condition", { condition = tostring(contract.condition) }))
			alarm = contract.condition <= 40
		elseif kind ~= "NORMAL" then
			table.insert(parts, UptownStrings.get(`cargo.kind.{kind}`))
		end
		if contract.expressUntil then
			local left = contract.expressUntil - workspace:GetServerTimeNow()
			if left > 0 then
				table.insert(parts, GravityClock.formatCountdown(left))
			elseif #parts == 0 then
				table.insert(parts, UptownStrings.get("hud.cargo.late"))
			end
		end
		return table.concat(parts, " · "), alarm
	end

	-- The same in full, as one line.
	local function cargoText(contract: any): string?
		if contract == nil then
			return nil
		end
		local locked = contract.status == "IN_TRANSIT"
		local key = if contract.status == "ACCEPTED" then "cargo.waiting" elseif locked then "cargo.LOCKED" else "cargo.OPEN"
		local text = (if locked then "■  " else "□  ") .. UptownStrings.get(key)
		local kind = DeliveryConfig.Templates[contract.templateId].kind
		if kind ~= "NORMAL" then
			text ..= "  ·  " .. UptownStrings.get(`cargo.kind.{kind}`)
		end
		if contract.condition then
			text ..= "  ·  " .. UptownStrings.get("cargo.condition", { condition = tostring(contract.condition) })
		end
		if contract.expressUntil then
			local left = contract.expressUntil - workspace:GetServerTimeNow()
			text ..= "  ·  " .. (if left > 0 then UptownStrings.get("cargo.express", { time = GravityClock.formatCountdown(left) }) else UptownStrings.get("cargo.express.late"))
		end
		return text
	end

	-- Everything the card says for this courier.
	local function describe(view: Courier.View): ObjectiveCard.Content
		local now = os.clock()
		-- Only trouble is worth room on the screen; the menu always says how it stands.
		-- A payment counts as kept only when the store said so: until then, after a moment, the card says it is not there yet.
		local save = Courier.getSave()
		unsavedSince = if save.status == "READY" and save.durable and not save.saved then unsavedSince or now else nil
		local pending = unsavedSince ~= nil and now - unsavedSince > UNSAVED_NOTICE_SECONDS
		local trouble = UptownStrings.has(`save.{save.status}.card`)
		local saving: string? = nil
		if trouble or pending then
			saving = UptownStrings.get(if trouble then `save.{save.status}.card` else "save.pending.card")
		end
		local shift: string? = nil
		local status, count, total = ShiftGuide.status()
		if view.trial then
			local before, whole = 0, 0
			for index, beat in TrialRules.Beats do
				if beat.act == view.trial.act then
					whole += 1
					before += if index < view.trial.beat then 1 else 0
				end
			end
			shift = UptownStrings.get("trial.progress", { act = tostring(view.trial.act), name = UptownStrings.get(`trial.{view.trial.act}`), marks = string.rep("●", before) .. string.rep("○", whole - before) })
		elseif status == "ACTIVE" and view.guidance ~= nil then
			shift = UptownStrings.get("shift.progress", { marks = string.rep("●", count) .. string.rep("○", total - count) })
		end
		local snapshot = view.snapshot
		local ascension = if snapshot.field then snapshot.field.ascension else nil
		if ascension and ascension.id ~= "DONE" and view.advice and view.advice.lead and not view.trial then
			shift = UptownStrings.get("asc.title", { marks = AscensionGuide.pips(ascension.step - 1, #AscensionRules.Steps) })
		end
		local wallet = UptownStrings.get("wallet.credits", { credits = tostring(snapshot.credits) })
			.. "   ·   "
			.. UptownStrings.get("wallet.reputation", { reputation = tostring(snapshot.reputation) })
		if view.trial then
			purse = nil
		elseif wallet ~= purse then
			purseUntil = if purse then now + WALLET_SECONDS else 0
			purse = wallet
		end
		local words = controlNames()
		words.time = GravityClock.formatCountdown(view.remaining)
		words.place = UptownStrings.get(view.pointKey)
		for name, value in view.words or {} do
			words[name] = value
		end
		if view.hintKey ~= hintKey then
			hintKey, hintSince = view.hintKey, now
		end
		-- "Deliver parcel ▸ Sorting Hall"; other work has a title of its own, and its hint says what to do.
		local job = string.match(view.titleKey, "^objective%.(%l+)%.")
		local waits = view.way ~= nil and (view.way.wait ~= nil or view.way.leap ~= nil)
		local explains = job ~= nil or view.titleKey == "map.lead"
		return {
			verb = if job then UptownStrings.get(`hud.{job}`) else nil,
			place = if job then words.place else nil,
			title = UptownStrings.get(view.titleKey, words),
			hint = UptownStrings.get(view.hintKey, words),
			parcel = job ~= nil,
			hintShown = not (snapshot and snapshot.field and snapshot.field.ascension and snapshot.field.ascension.lesson) -- its panel says it
				and (shift ~= nil or waits or not explains or Assist.isOn() or now - hintSince < HINT_SECONDS),
			wallet = wallet,
			walletShown = now < purseUntil,
			shift = shift,
			cargo = cargoText(snapshot.contract),
			saving = saving,
			trouble = trouble,
		}
	end

	local function render(deltaTime: number)
		local side = if #placePanels == 0 then Side.get() else nil
		if side then
			makePanels(side)
		end
		local view = Courier.view()
		local loading = Courier.getSnapshot() == nil and Side.get() ~= nil and os.clock() - startedAt > LOADING_NOTICE_SECONDS and SyncGate.isOpen()
		if view then
			card.set(describe(view))
		elseif loading then
			local key = if Courier.getSave().status == "WAITING" then "save.WAITING" else "save.LOADING"
			card.set({ title = UptownStrings.get(key), hint = UptownStrings.get(key .. ".hint"), hintShown = true, walletShown = false, trouble = false })
		end
		local fit, covered, under = layout()
		local map = fit.map :: Rect
		announceWard(view)
		for _, place in placePanels do
			place(fit, view)
		end
		local looking = Vista.isPlaying() or Descent.isPlaying()
		local pageOpen = CityPlan.isOpen() or GearPanel.isOpen() or LedgerPanel.isOpen() or SoundPanel.isOpen() or TrialsPanel.isOpen() or PartyPanel.isOpen()
		local boardOpen = ContractBoard.isOpen() or pageOpen or TrialGuide.isAsking()
		clear = not looking and not boardOpen and view ~= nil and view.trial == nil
		-- On a phone the board takes the place of the card and of the messages, and the menu that of the card.
		local roomForCard = not looking and not (fit.compact and boardOpen)
		local menuOver = fit.compact and TownMenu.isOpen()
		card.frame.Visible = (view ~= nil or loading) and roomForCard and not menuOver
		menuButton.Visible = view ~= nil and roomForCard and view.trial == nil
		if not menuButton.Visible then
			TownMenu.close()
		end
		showMap(deltaTime, view, map, roomForCard and not menuOver and not pageOpen)
		ContractBoard.update(view)
		local talk = if fit.compact then nil else Dialogue.area(gui) -- on a phone it hangs at the top, where nothing fits above it
		if talk then
			table.insert(covered, talk)
		end
		showWaypoint(if boardOpen or looking then nil else view, covered, if view and not pageOpen then map else nil)

		-- Under the card, one below the other: the load where the thumbs need the corner, the plate of the field on a phone,
		-- and a message where there is no better place.
		local bottom = card.frame.Position.Y.Offset + card.frame.Size.Y.Offset
		local contract = if view then view.snapshot.contract else nil
		local detail, alarm = cargoDetail(contract)
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		if looking or menuOver or (boardOpen and (fit.compact or touch)) then
			detail = nil
		end
		bottom = math.max(bottom, showCargo(detail, alarm, if touch then Vector2.new(card.frame.Position.X.Offset, bottom + 6) else nil))
		local fieldBottom = showField(view, fit, if card.frame.Visible then bottom else ScreenFit.CARD.Y, not looking and not boardOpen and not TownMenu.isOpen())
		local maySkip = view ~= nil and view.trial ~= nil and roomForCard and not TrialGuide.isAsking()
		if maySkip and fit.compact and not fit.portrait then -- beside the card people speak
			skipAt = Vector2.new(card.frame.Position.X.Offset + 24, bottom + 6)
			bottom += 6 + TrialGuide.SKIP_COMPACT
		end
		placeSkip(if maySkip then skipAt else nil, fit.compact)
		if fit.compact or under then
			bottom = math.max(bottom, fieldBottom)
		end
		if fit.compact then
			local area = ScreenFit.messageArea(fit, bottom)
			toasts.show(deltaTime, Vector2.new((area.Min.X + area.Max.X) / 2, area.Min.Y), area.Width, true)
		else
			local room = 2 * (map.Min.X - ScreenFit.GAP - fit.size.X / 2) -- between the card and the map, about the middle
			toasts.show(deltaTime, Vector2.new(fit.size.X / 2, if under then bottom + ScreenFit.GAP else TOAST_TOP), math.min(TOAST_WIDTH, room), false)
		end
		showDialogue(deltaTime, fit, bottom, toasts.isShown() or boardOpen or TownMenu.isOpen())
		if view == nil then
			button.Visible = false
			return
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
	AdventureHud.isBlocked = function()
		return not clear or not SyncGate.isOpen()
	end
	RunService.PreRender:Connect(render)
end

return CourierHud
