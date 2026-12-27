--!strict
-- CourierService: each player's contract, cargo, money, equipment and licences. The only writer of all of them.
--
-- A client can only ask, with the name of an action and one id. Who the courier is, where they stand, what they carry
-- and what a contract pays are read here. No request yields, so requests from one player can never overlap: a repeated
-- delivery finds the contract already closed.
--
-- The cargo is a state, not a physical object. The box on the avatar (CargoArt) only shows it.
--
-- The account comes from Profile/ and goes back there. A contract, the cargo, the place where somebody stood and the clock
-- are never saved: whoever leaves with a cargo has lost the contract, and everybody starts at the arrival of Old Uptown.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityMotion = require(GravityLab.GravityMotion)
local GravityState = require(GravityLab.GravityState)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ContractRules = require(GravityTown.ContractRules)
local DeliveryConfig = require(GravityTown.DeliveryConfig)
local FirstShift = require(GravityTown.FirstShift)
local Quests = require(GravityTown.Quests)
local Terminals = require(GravityTown.Terminals)
local UptownStrings = require(GravityTown.UptownStrings)
local CargoArt = require(script.Parent.CargoArt)
local Ledger = require(script.Parent.Ledger)
local ProfileService = require(script.Parent.Profile.ProfileService)

type Avatar = { character: Model, root: BasePart, humanoid: Humanoid }
type Session = {
	account: Ledger.Account?, -- nil until the profile is loaded
	contract: ContractRules.Contract?,
	avatar: Avatar?, -- the avatar that accepted the contract
	recoverCount: number, -- its recoveries at that moment
	rig: Model?,
	deliveredInPhase: { [string]: number }, -- template id -> gravity phase of its last delivery
	tokens: number,
	tokensAt: number,
}

local APPEARANCE_PATIENCE = 5
local MAX_ID_LENGTH = 64
local TALK_STUDS = 9.5 -- the client offers a talk from 6.5; it sees its own avatar a moment earlier

local CourierService = {}

local net = GravityTown:WaitForChild("Net")
local requestEvent = net:WaitForChild("Request") :: RemoteEvent
local stateEvent = net:WaitForChild("State") :: RemoteEvent
local noticeEvent = net:WaitForChild("Notice") :: RemoteEvent

local sessions: { [Player]: Session } = {}

-- The living avatar of a player, or nil.
local function avatarOf(player: Player): Avatar?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 and character.Parent then
		return { character = character, root = root, humanoid = humanoid }
	end
	return nil
end

local function recoveriesOf(avatar: Avatar): number
	local count = avatar.root:GetAttribute("GT_RecoverCount")
	return if type(count) == "number" then count else 0
end

local function currentPhase(): number
	local clock = GravityState.resolve(time())
	return if clock then clock.phaseId else 0
end

-- State for the owner ----------------------------------------------------------------------------------------

function CourierService.getSnapshot(player: Player): any
	local session = sessions[player]
	local account = session and session.account
	if session == nil or account == nil then
		return nil
	end
	local contract = session.contract
	return {
		credits = account.credits,
		reputation = account.reputation,
		deliveries = account.deliveries,
		upgrades = table.clone(account.upgrades),
		delivered = table.clone(account.delivered),
		licenses = table.clone(account.licenses),
		lessons = table.clone(account.lessons),
		flags = table.clone(account.flags),
		shiftSkipped = account.shiftSkipped,
		deliveredInPhase = table.clone(session.deliveredInPhase),
		contract = if contract
			then { id = contract.id, templateId = contract.template.id, status = contract.status }
			else nil,
	}
end

-- The snapshot, or nil while there is none, and how safe it is.
local function sendState(player: Player)
	stateEvent:FireClient(player, CourierService.getSnapshot(player), ProfileService.getState(player))
end

local function notify(player: Player, kind: string, data: { [string]: any })
	noticeEvent:FireClient(player, kind, data)
end

-- Cargo and equipment on the avatar --------------------------------------------------------------------------

local function dropRig(session: Session)
	if session.rig then
		session.rig:Destroy()
		session.rig = nil
	end
end

local function wearCargo(session: Session, contract: ContractRules.Contract, avatar: Avatar)
	dropRig(session)
	local torso = avatar.character:FindFirstChild("UpperTorso") or avatar.character:FindFirstChild("Torso")
	if not (torso and torso:IsA("BasePart")) then
		return -- an avatar without a torso still delivers: the box is only a picture of the cargo
	end
	local look = contract.template.cargo
	local label = if look.labelKey then UptownStrings.get(look.labelKey) else nil
	local rig = CargoArt.newCarry(look.asset, torso.Size, label)
	CargoArt.attach(torso, rig)
	session.rig = rig
end

-- The bonus itself: read by the predicted simulation on both sides.
local function applyAirControl(player: Player, session: Session)
	local avatar, account = avatarOf(player), session.account
	if avatar == nil or account == nil then
		return
	end
	local control = 1
	for id in account.upgrades do
		local upgrade = DeliveryConfig.Upgrades[id] -- a profile may hold something this version does not know
		control = if upgrade then math.max(control, upgrade.airControl) else control
	end
	avatar.root:SetAttribute(GravityMotion.AIR_CONTROL_ATTRIBUTE, control)
end

local function wearUpgrades(player: Player, session: Session)
	applyAirControl(player, session)
	local avatar, account = avatarOf(player), session.account
	if avatar == nil or account == nil then
		return
	end
	local arm = avatar.character:FindFirstChild("RightLowerArm") or avatar.character:FindFirstChild("Right Arm")
	if account.upgrades.MK2 and arm and arm:IsA("BasePart") and not avatar.character:FindFirstChild("GravityControllerMkII") then
		CargoArt.attach(arm, CargoArt.newWristController(arm.Size), CFrame.new(0, -arm.Size.Y * 0.2, 0))
	end
end

-- Contracts ----------------------------------------------------------------------------------------------------

local function endContract(player: Player, session: Session, status: "FAILED" | "CANCELLED", reason: string)
	local contract = session.contract
	if contract == nil or not ContractRules.close(contract, status, reason, time()) then
		return
	end
	session.contract, session.avatar = nil, nil
	dropRig(session)
	notify(player, "ENDED", { reason = reason, templateId = contract.template.id })
	sendState(player)
end

-- Brings a session up to date before anything reads it: a courier who recovered, died or was replaced has lost the
-- contract, whatever arrives next. Runs every step and again inside every request, so a delivery can never win a race
-- against Back to Safety.
local function reconcile(player: Player, session: Session)
	local contract, avatar = session.contract, session.avatar
	if contract == nil or avatar == nil then
		return
	end
	local current = avatarOf(player)
	if current == nil or current.character ~= avatar.character then
		endContract(player, session, "FAILED", "RESET")
	elseif recoveriesOf(current) ~= session.recoverCount or current.root:GetAttribute("GT_State") == "RECOVERING" then
		endContract(player, session, "FAILED", "RECOVERED")
	elseif ContractRules.settle(contract, time()) then
		if session.rig then
			CargoArt.setLockState(session.rig, "LOCKED")
		end
		sendState(player)
	end
end

-- Actions. Each returns the reason it was refused, or nil.
type Action = (player: Player, session: Session, avatar: Avatar, id: string, account: Ledger.Account) -> string?
local actions: { [string]: Action } = {}

function actions.ACCEPT(player, session, avatar, templateId, account)
	local template = DeliveryConfig.Templates[templateId]
	if template == nil then
		return "UNKNOWN"
	elseif session.contract then
		return "BUSY"
	end
	local terminalId = Terminals.at(avatar.root.Position, true)
	local terminal = if terminalId then DeliveryConfig.Terminals[terminalId] else nil
	if terminal == nil or terminalId ~= template.origin or table.find(terminal.offers, templateId) == nil then
		return "WRONG_PLACE"
	elseif template.license and account.licenses[template.license] == nil then
		return "NEEDS_LICENSE"
	elseif template.oncePerPhase and session.deliveredInPhase[templateId] == currentPhase() then
		return "NOT_YET"
	end
	session.contract = ContractRules.new(HttpService:GenerateGUID(false), template, time())
	session.avatar = avatar
	session.recoverCount = recoveriesOf(avatar)
	return nil
end

local function ownContract(session: Session, account: Ledger.Account, contractId: string): (ContractRules.Contract?, string?)
	local contract = session.contract
	if contract and contract.id == contractId then
		return contract, nil
	elseif account.receipts[contractId] then
		return nil, "ALREADY_DONE"
	end
	return nil, if contract then "WRONG_CONTRACT" else "NO_CONTRACT"
end

local function grantLicenses(player: Player, account: Ledger.Account)
	for _, id in Ledger.license(account) do
		notify(player, "LICENSE", { licenseId = id })
	end
end

-- Opens a quest or closes the step it is on, and tells its owner.
local function advanceQuest(player: Player, account: Ledger.Account, questId: string)
	local quest = Quests.List[questId]
	local done = Ledger.advance(account, questId)
	notify(player, "QUEST", {
		questId = questId,
		step = account.flags[quest.key] - 1, -- the one that was closed; 0 is the start
		done = done,
		credits = if done then quest.credits else 0,
		reputation = if done then quest.reputation else 0,
	})
end

function actions.TALK(player, _, avatar, person, account)
	local questId = Quests.matterOf(account, person)
	if questId == nil then
		return "UNKNOWN"
	end
	local place, terminalId = Quests.whereIs(person), Terminals.at(avatar.root.Position, true)
	local near = place ~= nil and (place + Vector3.new(0, 3, 0) - avatar.root.Position).Magnitude <= TALK_STUDS
	if not near and not (terminalId and DeliveryConfig.Terminals[terminalId].host == person) then
		return "WRONG_PLACE"
	end
	advanceQuest(player, account, questId)
	grantLicenses(player, account)
	ProfileService.changed(player)
	return nil
end

function actions.PICK_UP(player, session, avatar, contractId, account)
	local contract, refusal = ownContract(session, account, contractId)
	if contract == nil then
		return refusal
	end
	local reason = ContractRules.pickUp(contract, Terminals.at(avatar.root.Position, true), time())
	if reason == nil then
		wearCargo(session, contract, avatar)
	end
	return reason
end

function actions.DELIVER(player, session, avatar, contractId, account)
	local contract, refusal = ownContract(session, account, contractId)
	if contract == nil then
		return refusal
	end
	local reason = ContractRules.deliver(contract, Terminals.at(avatar.root.Position, true), time())
	if reason then
		return reason
	end
	local receipt = Ledger.pay(account, contract)
	session.contract, session.avatar = nil, nil
	session.deliveredInPhase[contract.template.id] = currentPhase()
	dropRig(session)
	if receipt then
		notify(player, "RECEIPT", receipt :: any)
		for _, questId in Quests.waitingFor(account, receipt.templateId) do
			advanceQuest(player, account, questId)
		end
	end
	grantLicenses(player, account)
	ProfileService.changed(player)
	return nil
end

function actions.CANCEL(player, session, _, contractId, account)
	local contract, refusal = ownContract(session, account, contractId)
	if contract == nil then
		return refusal
	end
	endContract(player, session, "CANCELLED", "CANCELLED")
	return nil
end

function actions.BUY(player, session, avatar, upgradeId, account)
	local terminalId = Terminals.at(avatar.root.Position, true)
	if DeliveryConfig.Upgrades[upgradeId] == nil then
		return "UNKNOWN"
	elseif terminalId == nil or table.find(DeliveryConfig.Terminals[terminalId].shop, upgradeId) == nil then
		return "WRONG_PLACE"
	end
	local reason = Ledger.buy(account, upgradeId)
	if reason == nil then
		ProfileService.changed(player)
		wearUpgrades(player, session)
		notify(player, "BOUGHT", { upgradeId = upgradeId })
	end
	return reason
end

local function takeToken(session: Session): boolean
	local limit, now = DeliveryConfig.RateLimit, os.clock()
	session.tokens = math.min(limit.Burst, session.tokens + (now - session.tokensAt) * limit.PerSecond)
	session.tokensAt = now
	if session.tokens < 1 then
		return false
	end
	session.tokens -= 1
	return true
end

local function onRequest(player: Player, action: unknown, id: unknown)
	local session = sessions[player]
	if session == nil or not takeToken(session) or type(action) ~= "string" then
		return
	end
	if action == "SYNC" then
		sendState(player)
		return
	end
	local account = session.account
	if action == "SHIFT" then
		-- Only a preference: whether the guide leads. It pays nothing and finishes no step.
		if account and (id == "SKIP" or id == "RESUME") and account.shiftSkipped ~= (id == "SKIP") then
			account.shiftSkipped = id == "SKIP"
			ProfileService.changed(player)
			sendState(player)
		end
		return
	end
	local handler = actions[action]
	if handler == nil or type(id) ~= "string" or #id > MAX_ID_LENGTH then
		return
	end
	reconcile(player, session)
	local avatar = avatarOf(player)
	local refusal: string?
	if account == nil then
		refusal = "LOADING"
	elseif action ~= "CANCEL" and ProfileService.getState(player).status == "LOST" then
		refusal = "ELSEWHERE" -- another server has this courier's profile: nothing may be earned twice
	elseif avatar and avatar.root:GetAttribute("GT_State") ~= "RECOVERING" then
		refusal = handler(player, session, avatar, id, account)
	else
		refusal = "NOT_READY"
	end
	if refusal then
		notify(player, "REFUSED", { action = action, reason = refusal })
	end
	sendState(player)
end

-- The one lesson of the first shift that the server can see for itself: holding a ring through the turn, or in good time
-- before it. The same condition as FirstShift.observe, on the server's own clock and avatar.
local function watchLessons(player: Player, session: Session)
	local account = session.account
	if account == nil or account.lessons.CLIP or not account.delivered.TOWER then
		return
	end
	local avatar, clock = avatarOf(player), GravityState.resolve(time())
	if avatar == nil or clock == nil or avatar.root:GetAttribute("GT_State") ~= "ANCHORED" then
		return
	end
	if clock.phase == "UP" or clock.remaining > FirstShift.RING_PATIENCE_SECONDS then
		account.lessons.CLIP = true
		ProfileService.changed(player)
		sendState(player)
	end
end

-- Lifecycle ----------------------------------------------------------------------------------------------------

local function onCharacter(player: Player, character: Model)
	local session = sessions[player]
	if session == nil then
		return
	end
	character:WaitForChild("HumanoidRootPart", 10)
	applyAirControl(player, session)
	-- The avatar's own body arrives a moment later and changes the size of its limbs.
	local deadline = os.clock() + APPEARANCE_PATIENCE
	while not player:HasAppearanceLoaded() and os.clock() < deadline and player.Character == character do
		task.wait(0.1)
	end
	if sessions[player] == session and player.Character == character then
		wearUpgrades(player, session)
	end
end

-- What was delivered since the last flip stays delivered for whoever leaves and comes back before the next one.
local function deliveredSinceFlip(account: Ledger.Account): { [string]: number }
	local list = {}
	local clock = GravityState.resolve(time())
	for templateId, at in account.lastPaid do
		if clock and at >= os.time() - clock.elapsed then
			list[templateId] = clock.phaseId
		end
	end
	return list
end

-- Runs whenever the profile was loaded, saved or lost.
local function onProfile(player: Player)
	local session = sessions[player]
	if session == nil then
		return
	end
	local account = ProfileService.getAccount(player)
	if session.account == nil and account then
		session.account = account
		session.deliveredInPhase = deliveredSinceFlip(account)
		wearUpgrades(player, session)
		grantLicenses(player, account) -- the requirements may have changed since the last visit
	end
	sendState(player)
end

local function open(player: Player)
	if sessions[player] then
		return
	end
	sessions[player] = {
		account = nil,
		contract = nil,
		avatar = nil,
		recoverCount = 0,
		rig = nil,
		deliveredInPhase = {},
		tokens = DeliveryConfig.RateLimit.Burst,
		tokensAt = os.clock(),
	}
	ProfileService.open(player, function()
		onProfile(player)
	end)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
end

local function close(player: Player)
	local session = sessions[player]
	if session then
		sessions[player] = nil -- first, so nothing can be paid to someone who left
		if session.contract then
			ContractRules.close(session.contract, "CANCELLED", "LEFT", time())
		end
		dropRig(session)
		ProfileService.close(player)
	end
end

function CourierService.start()
	ProfileService.start()
	Players.PlayerAdded:Connect(open)
	Players.PlayerRemoving:Connect(close)
	for _, player in Players:GetPlayers() do
		open(player)
	end
	requestEvent.OnServerEvent:Connect(onRequest)
	RunService.PostSimulation:Connect(function()
		for player, session in sessions do
			reconcile(player, session)
			watchLessons(player, session)
		end
	end)
end

return CourierService
