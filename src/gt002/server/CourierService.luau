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
-- are never saved: whoever leaves with a cargo has lost the contract, and everybody starts at the arrival of their side.
--
-- A new courier has no side yet: no account and nothing to earn until one of the two was chosen and stored. Before the choice
-- they play the Courier's Trial (Trial), which only leads to it.
--
-- Work that is not a contract of a counter (server/Field) comes in through register, hook, addState, resume and award: it
-- goes through the same requests with the same checks, and what it pays is written here like everything else.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GearStats = require(GravityLab.GearStats)
local GravityState = require(GravityLab.GravityState)
local WorldRegistry = require(GravityLab.WorldRegistry)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CargoRules = require(GravityTown.CargoRules)
local ContractRules = require(GravityTown.ContractRules)
local DeliveryConfig = require(GravityTown.DeliveryConfig)
local FieldConfig = require(GravityTown.FieldConfig)
local FirstShift = require(GravityTown.FirstShift)
local Gear = require(GravityTown.Gear)
local Licenses = require(GravityTown.Licenses)
local Objective = require(GravityTown.Objective)
local Quests = require(GravityTown.Quests)
local Regions = require(GravityTown.Regions)
local StabilizerRules = require(GravityTown.StabilizerRules)
local Terminals = require(GravityTown.Terminals)
local UptownStrings = require(GravityTown.UptownStrings)
local Arrival = require(script.Parent.Arrival)
local CargoArt = require(script.Parent.CargoArt)
local GearArt = require(script.Parent.GearArt)
local LandingWatch = require(script.Parent.LandingWatch)
local Ledger = require(script.Parent.Ledger)
local ProfileService = require(script.Parent.Profile.ProfileService)
local Trial = require(script.Parent.Trial)
local TrialRules = require(GravityTown.TrialRules)

export type Avatar = { character: Model, root: BasePart, humanoid: Humanoid }
type Request = { action: string, id: string, giveUpAt: number }
type Session = {
	account: Ledger.Account?, -- nil until the profile is loaded and has a side
	choice: ("TRIAL" | "OPEN" | "SAVING" | "FAILED")?, -- while a new courier has not chosen one
	contract: ContractRules.Contract?,
	avatar: Avatar?, -- the avatar that accepted the contract
	recoverCount: number, -- its recoveries at that moment
	rig: Model?,
	watch: LandingWatch.Watch?, -- of a fragile cargo on the way
	deliveredInPhase: { [string]: number }, -- template id -> gravity phase of its last delivery
	tokens: number,
	tokensAt: number,
	early: { Request }, -- came before their avatar did, in the order they came
}

local APPEARANCE_PATIENCE = 5
local MAX_ID_LENGTH = 64
local TALK_STUDS = 9.5 -- the client offers a talk from 6.5; it sees its own avatar a moment earlier
local EARLY_SECONDS = 0.6 -- how long a request waits for an avatar that is on its way
local ON_THE_WAY = 2 -- studs a second

local CourierService = {}

local net = GravityTown:WaitForChild("Net")
local requestEvent = net:WaitForChild("Request") :: RemoteEvent
local stateEvent = net:WaitForChild("State") :: RemoteEvent
local noticeEvent = net:WaitForChild("Notice") :: RemoteEvent

local sessions: { [Player]: Session } = {}

-- What the work in the field adds (server/Field).
type Hooks = {
	busy: { (player: Player) -> string? }, -- why this courier can take no contract and change no gear now
	motion: { (player: Player) -> ("HEAVY" | "PLAIN")? }, -- what they carry in the field weighs; PLAIN: nobody's gear counts
	ended: { (player: Player, contract: ContractRules.Contract, status: string, reason: string) -> () },
	delivered: { (player: Player, contract: ContractRules.Contract) -> () },
	left: { (player: Player) -> () },
}
local hooks: Hooks = { busy = {}, motion = {}, ended = {}, delivered = {}, left = {} }
local fieldStates: { [string]: (player: Player) -> any } = {}

local function busyWith(player: Player): string?
	for _, ask in hooks.busy do
		local reason = ask(player)
		if reason then
			return reason
		end
	end
	return nil
end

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
	local field: { [string]: any } = {}
	for name, ask in fieldStates do
		field[name] = ask(player)
	end
	return {
		field = field,
		faction = account.faction,
		credits = account.credits,
		reputation = account.reputation,
		deliveries = account.deliveries,
		upgrades = table.clone(account.upgrades),
		loadout = table.clone(account.loadout),
		delivered = table.clone(account.delivered),
		licenses = table.clone(account.licenses),
		lessons = table.clone(account.lessons),
		flags = table.clone(account.flags),
		shiftSkipped = account.shiftSkipped,
		deliveredInPhase = table.clone(session.deliveredInPhase),
		contract = if contract
			then {
				id = contract.id,
				templateId = contract.template.id,
				status = contract.status,
				condition = if contract.template.kind == "FRAGILE" then contract.condition else nil,
				expressUntil = if contract.expressUntil > 0 then contract.expressUntil - time() + workspace:GetServerTimeNow() else nil,
			}
			else nil,
	}
end

-- The snapshot, or nil while there is none, and how safe it is.
local function sendState(player: Player)
	local save: any = ProfileService.getState(player)
	save.choice = if sessions[player] then sessions[player].choice else nil
	save.trial = Trial.stateOf(player)
	local account = ProfileService.getAccount(player)
	if save.choice and account then
		save.leaning, save.picks = TrialRules.leaning(account.flags), TrialRules.picks(account.flags)
	end
	stateEvent:FireClient(player, CourierService.getSnapshot(player), save)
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
	local account = session.account
	local rig = CargoArt.newCarry(look.asset, torso.Size, label, contract.template.kind, if account then account.loadout.CARGO else nil)
	CargoArt.attach(torso, rig)
	session.rig = rig
end

-- What equipment and cargo do to the motion of the avatar: read by the predicted simulation on both sides (GearStats).
-- Called whenever the avatar, the loadout or the cargo changed; it always writes every number, so nothing can be left over.
local function applyMotion(player: Player, session: Session)
	local avatar, account, contract = avatarOf(player), session.account, session.contract
	if avatar == nil or account == nil then
		return
	end
	local heavy, plain, loose = contract ~= nil and contract.template.kind == "HEAVY" and ContractRules.hasCargo(contract), false, false
	for _, ask in hooks.motion do
		local motion = ask(player)
		heavy, plain, loose = heavy or motion == "HEAVY", plain or motion == "PLAIN", loose or motion == "LOOSE"
	end
	GearStats.write(avatar.root, Gear.stats(if plain then {} else account.loadout, if heavy then CargoRules.HEAVY_CONTROL else nil, if loose then StabilizerRules.LOOSE_CONTROL else nil))
end

local function wearGear(player: Player, session: Session)
	applyMotion(player, session)
	local avatar, account, contract = avatarOf(player), session.account, session.contract
	if avatar then -- the belt is everybody's, from the first step into the city
		GearArt.belt(avatar.character, account ~= nil and account.loadout.ANCHOR ~= nil, account ~= nil and StabilizerRules.owns(account.flags, account.deliveries))
	end
	if avatar and account then
		local carried = if contract and ContractRules.hasCargo(contract) then contract.template.kind else nil
		GearArt.dress(avatar.character, account.loadout, carried)
		GearArt.holster(avatar.character)
	end
end

-- Contracts ----------------------------------------------------------------------------------------------------

local function endContract(player: Player, session: Session, status: "FAILED" | "CANCELLED", reason: string)
	local contract = session.contract
	if contract == nil or not ContractRules.close(contract, status, reason, time()) then
		return
	end
	session.contract, session.avatar, session.watch = nil, nil, nil
	dropRig(session)
	wearGear(player, session)
	notify(player, "ENDED", { reason = reason, templateId = contract.template.id })
	for _, tell in hooks.ended do
		tell(player, contract, status, reason)
	end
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
local quietActions: { [string]: boolean? } = {}

function actions.ACCEPT(player, session, avatar, templateId, account)
	local template = DeliveryConfig.Templates[templateId]
	if template == nil or not Regions.mayVisit(account.faction, template.region) then
		return "UNKNOWN"
	elseif session.contract then
		return "BUSY"
	elseif busyWith(player) then
		return busyWith(player)
	end
	local terminalId = Terminals.at(avatar.root.Position, true)
	local terminal = if terminalId then DeliveryConfig.Terminals[terminalId] else nil
	if terminal == nil or terminalId ~= template.origin or table.find(terminal.offers, templateId) == nil then
		return "WRONG_PLACE"
	elseif template.license and account.licenses[template.license] == nil then
		return "NEEDS_LICENSE"
	elseif template.oncePerPhase and session.deliveredInPhase[templateId] == currentPhase() then
		return "NOT_YET"
	elseif template.region == Regions.NEUTRAL and Objective.neutralSpent(session.deliveredInPhase, currentPhase()) then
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

-- Returns whether there was one to grant.
local function grantLicenses(player: Player, account: Ledger.Account): boolean
	local granted = Ledger.license(account)
	for _, id in granted do
		notify(player, "LICENSE", { licenseId = id })
	end
	return granted[1] ~= nil
end

-- Opens a quest or closes the step it is on, with the answer if it asks for one, and tells its owner.
local function advanceQuest(player: Player, account: Ledger.Account, questId: string, answer: number?)
	local quest = Quests.List[questId]
	local done = if answer then Ledger.decide(account, questId, answer) else Ledger.advance(account, questId)
	notify(player, "QUEST", {
		questId = questId,
		step = account.flags[quest.key] - 1, -- the one that was closed; 0 is the start
		done = done,
		answer = Quests.answerOf(account, questId),
		credits = if done then quest.credits else 0,
		reputation = if done then quest.reputation else 0,
	})
end

local function isWith(avatar: Avatar, person: string): boolean
	local place, terminalId = Quests.whereIs(person), Terminals.at(avatar.root.Position, true)
	local near = place ~= nil and (place + Vector3.new(0, 3, 0) - avatar.root.Position).Magnitude <= TALK_STUDS
	return near or (terminalId ~= nil and DeliveryConfig.Terminals[terminalId].host == person)
end

function actions.TALK(player, _, avatar, person, account)
	local questId = Quests.matterOf(account, person)
	if questId == nil then
		return "UNKNOWN"
	elseif not isWith(avatar, person) then
		return "WRONG_PLACE"
	end
	local step = Quests.step(account, questId)
	if step and step.decide then
		return "DECIDE" -- it waits for an answer, not for a word
	end
	advanceQuest(player, account, questId)
	grantLicenses(player, account)
	ProfileService.changed(player, true)
	return nil
end

function actions.DECIDE(player, _, avatar, answer, account)
	local questId, index = Quests.asking(account, answer)
	if questId == nil then
		return "UNKNOWN"
	end
	local step = Quests.step(account, questId) :: { talk: string? }
	if not isWith(avatar, step.talk :: string) then
		return "WRONG_PLACE"
	end
	advanceQuest(player, account, questId, index)
	grantLicenses(player, account)
	ProfileService.changed(player, true)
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
		wearGear(player, session)
		if contract.template.kind == "FRAGILE" then
			session.watch = LandingWatch.new()
		end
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
	session.contract, session.avatar, session.watch = nil, nil, nil
	session.deliveredInPhase[contract.template.id] = currentPhase()
	dropRig(session)
	wearGear(player, session)
	if receipt then
		notify(player, "RECEIPT", receipt :: any)
		for _, questId in Quests.waitingFor(account, receipt.templateId) do
			advanceQuest(player, account, questId)
		end
	end
	grantLicenses(player, account)
	ProfileService.changed(player, true)
	for _, tell in hooks.delivered do
		tell(player, contract)
	end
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

-- May this courier change what they wear? Only standing on a floor, without a contract, at a counter or where gravity
-- never turns: nobody changes a harness in the air, and nobody makes a cargo lighter on the way.
local function fittingRefusal(player: Player, session: Session, avatar: Avatar): string?
	if session.contract or busyWith(player) then
		return "GEAR_BUSY"
	elseif avatar.root:GetAttribute("GT_State") ~= "GROUNDED" then
		return "GEAR_AIR"
	elseif not WorldRegistry.isStable(avatar.root.Position) and Terminals.at(avatar.root.Position, true) == nil then
		return "GEAR_PLACE"
	end
	return nil
end

function actions.BUY(player, session, avatar, gearId, account)
	local terminalId = Terminals.at(avatar.root.Position, true)
	local item = Gear.List[gearId]
	if item == nil or not Gear.isOf(item, account.faction) then
		return "UNKNOWN"
	elseif terminalId == nil or table.find(DeliveryConfig.Terminals[terminalId].shop, gearId) == nil then
		return "WRONG_PLACE"
	end
	local reason = Ledger.buy(account, gearId)
	if reason == nil then
		-- Into an empty slot it goes at once, as the Mk II always did. A slot that is taken is the courier's choice.
		local worn = account.loadout[item.slot] == nil and fittingRefusal(player, session, avatar) == nil and Ledger.equip(account, gearId) == nil
		ProfileService.changed(player, true)
		wearGear(player, session)
		notify(player, "BOUGHT", { gearId = gearId, worn = worn })
	end
	return reason
end

function actions.EQUIP(player, session, avatar, gearId, account)
	local reason: string? = fittingRefusal(player, session, avatar) or Ledger.equip(account, gearId)
	if reason == nil then
		ProfileService.changed(player)
		wearGear(player, session)
	end
	return reason
end

function actions.UNEQUIP(player, session, avatar, gearId, account)
	local reason: string? = fittingRefusal(player, session, avatar) or Ledger.unequip(account, gearId)
	if reason == nil then
		ProfileService.changed(player)
		wearGear(player, session)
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

-- Carries out a request, or refuses it, and tells its player. False when it has to wait.
--
-- The server sees an avatar later than its owner does, by some studs on a slow network. Whoever runs up to a counter and
-- presses at once would be refused there (GT-U07-N2). So a request that comes from an avatar on the move, and is only
-- refused for its place, waits for it a moment. Nothing is taken on trust: it is decided by the same rules, once the
-- server itself sees the avatar at the counter.
local function answer(player: Player, session: Session, request: Request): boolean
	reconcile(player, session)
	local avatar, account = avatarOf(player), session.account
	local refusal: string?
	if account == nil then
		refusal = "LOADING"
	elseif request.action ~= "CANCEL" and ProfileService.getState(player).status == "LOST" then
		refusal = "ELSEWHERE" -- another server has this courier's profile: nothing may be earned twice
	elseif avatar and avatar.root:GetAttribute("GT_State") ~= "RECOVERING" then
		refusal = actions[request.action](player, session, avatar, request.id, account)
		if refusal == "WRONG_PLACE" and os.clock() < request.giveUpAt and avatar.root.AssemblyLinearVelocity.Magnitude > ON_THE_WAY then
			return false
		end
	else
		refusal = "NOT_READY"
	end
	if refusal then
		notify(player, "REFUSED", { action = request.action, reason = refusal })
	end
	if refusal or not quietActions[request.action] then
		sendState(player)
	end
	return true
end

local settle: (player: Player) -> ()

-- A step of the trial was made: it is kept, and after the last one the choice is open.
local function trialMoved(player: Player, session: Session)
	local account = ProfileService.getAccount(player)
	ProfileService.changed(player, true)
	if account and TrialRules.isOver(account.flags) then
		Trial.close(player)
		session.choice = "OPEN"
	end
	sendState(player)
end

local function askTrial(player: Player, session: Session, step: string)
	if session.choice ~= "TRIAL" then
		return
	end
	local beat = Trial.stateOf(player)
	local reason = Trial.step(player, avatarOf(player), step)
	if reason then
		notify(player, "REFUSED", { action = "TRIAL", reason = reason })
	else
		notify(player, "TRIAL", { beat = if beat then beat.beat + 1 else 0, step = step })
		trialMoved(player, session)
	end
end

local function watchTrial(player: Player, session: Session)
	if session.choice ~= "TRIAL" then
		return
	end
	local seen = Trial.watch(player, avatarOf(player))
	if seen then
		local state = Trial.stateOf(player)
		notify(player, "TRIAL", { beat = if state then state.beat else 0, step = seen })
		if seen == "GRIP" then
			trialMoved(player, session)
		end
	end
end

-- Runs every step.
local function answerEarly(player: Player, session: Session)
	while session.early[1] and answer(player, session, session.early[1]) do
		table.remove(session.early, 1)
	end
end

-- A new courier chooses a side: one of two names, once. Everything else waits until the store has it.
local function choose(player: Player, session: Session, faction: string)
	if session.account or (session.choice ~= "OPEN" and session.choice ~= "FAILED") then
		return
	end
	session.choice = "SAVING"
	sendState(player)
	task.spawn(function()
		local chosen = ProfileService.choose(player, faction)
		if sessions[player] ~= session then
			return
		elseif chosen then
			settle(player)
		else
			session.choice = "FAILED"
			sendState(player)
		end
	end)
end

local function onRequest(player: Player, action: unknown, id: unknown)
	local session = sessions[player]
	if session == nil or not takeToken(session) or type(action) ~= "string" then
		return
	end
	if action == "SYNC" then
		sendState(player)
		return
	elseif action == "CHOOSE" then
		if Regions.isFaction(id) then
			choose(player, session, id :: string)
		end
		return
	elseif action == "TRIAL" then
		if type(id) == "string" and #id <= MAX_ID_LENGTH then
			askTrial(player, session, id)
		end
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
	if actions[action] == nil or type(id) ~= "string" or #id > MAX_ID_LENGTH then
		return
	end
	local request = { action = action, id = id, giveUpAt = os.clock() + EARLY_SECONDS }
	if session.early[1] or not answer(player, session, request) then
		table.insert(session.early, request)
	end
end

-- The one lesson of the first shift that the server can see for itself: holding a ring through the turn, or in good time
-- before it. The same condition as FirstShift.observe, on the server's own clock and avatar.
local function watchLessons(player: Player, session: Session)
	local account = session.account
	if account == nil or account.lessons.CLIP or not account.delivered[FirstShift.of(account.faction).LessonAfter] then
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

-- A fragile cargo feels hard landings, as the server saw them (LandingWatch).
local function watchLanding(player: Player, session: Session)
	local contract, watch, avatar, account = session.contract, session.watch, session.avatar, session.account
	if contract == nil or watch == nil or avatar == nil or account == nil then
		return
	end
	local speed = LandingWatch.step(watch, avatar.root)
	local lost = if speed then ContractRules.land(contract, speed, Gear.impact(account.loadout), time()) else nil
	if lost then
		notify(player, "HURT", { lost = lost, condition = contract.condition })
		if session.rig then
			CargoArt.setCondition(session.rig, contract.condition)
		end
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
	applyMotion(player, session)
	-- The avatar's own body arrives a moment later and changes the size of its limbs.
	local deadline = os.clock() + APPEARANCE_PATIENCE
	while not player:HasAppearanceLoaded() and os.clock() < deadline and player.Character == character do
		task.wait(0.1)
	end
	if sessions[player] == session and player.Character == character then
		wearGear(player, session)
		local avatar = avatarOf(player)
		if avatar then
			Trial.dress(player, avatar)
		end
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

-- Studio only: the suites have no use for the question. A test says which side it plays on.
local function sideOfTest(): string?
	local dev = if RunService:IsStudio() then ServerStorage:FindFirstChild("GravityLabDev") else nil
	local side = if dev then dev:GetAttribute("Faction") else nil
	return if Regions.isFaction(side) then side :: string else nil
end

-- Studio only, and only while nothing is saved: AllLicences = true lets the creators try every contract at once.
local function licensedForTest(account: Ledger.Account)
	local dev = if RunService:IsStudio() then ServerStorage:FindFirstChild("GravityLabDev") else nil
	if dev and dev:GetAttribute("AllLicences") == true and dev:GetAttribute("SaveBackend") ~= "DATASTORE" then
		for _, id in Licenses.of(account.faction :: string).Order do
			account.licenses[id] = account.licenses[id] or os.time()
		end
	end
end

-- Runs whenever the profile was loaded, saved or lost, and when a side was chosen.
function settle(player: Player)
	local session = sessions[player]
	if session == nil then
		return
	end
	local account, side = ProfileService.getAccount(player), ProfileService.getSide(player)
	if side then
		Arrival.enter(player, Regions.of(side).id) -- also while another server still closes the profile: one may look around
	end
	if session.account == nil and account and account.faction == nil then
		if session.choice == nil then
			session.choice = "OPEN"
			-- With one island there is nothing to choose: whoever is new is simply here. The profile still needs a side to be complete,
			-- so it gets the first one, without a word about it (GT-RESET-01).
			local given = sideOfTest() or (if #Regions.Order == 1 then Regions.Order[1] else nil)
			if given then
				choose(player, session, given)
				return
			elseif Trial.isNeeded(account.flags) then
				session.choice = "TRIAL"
				Trial.open(player, account.flags)
				Arrival.trial(player)
			end
		end
	elseif session.account == nil and account then
		session.choice = nil
		session.account = account
		session.deliveredInPhase = deliveredSinceFlip(account)
		licensedForTest(account)
		wearGear(player, session)
		if grantLicenses(player, account) then -- the requirements may have changed since the last visit
			ProfileService.changed(player, true)
		end
	end
	sendState(player)
end

local function open(player: Player)
	if sessions[player] then
		return
	end
	sessions[player] = {
		account = nil,
		choice = nil,
		contract = nil,
		avatar = nil,
		recoverCount = 0,
		rig = nil,
		watch = nil,
		deliveredInPhase = {},
		tokens = DeliveryConfig.RateLimit.Burst,
		tokensAt = os.clock(),
		early = {},
	}
	ProfileService.open(player, function()
		settle(player)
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
		Trial.close(player)
		for _, tell in hooks.left do
			tell(player)
		end
		Arrival.forget(player)
		ProfileService.close(player)
	end
end

-- The work in the field ---------------------------------------------------------------------------------------

-- A request of the field. It is answered like any other: living avatar, known account, rate limit, one at a time.
-- `quiet`: something done many times a minute that changes nothing in the state of its player; it is answered by what it does.
function CourierService.register(name: string, action: (player: Player, avatar: Avatar, id: string, account: Ledger.Account) -> string?, quiet: boolean?)
	assert(actions[name] == nil, `the action {name} exists twice`)
	quietActions[name] = quiet
	actions[name] = function(player, _, avatar, id, account)
		return action(player, avatar, id, account)
	end
end

function CourierService.hook(name: string, handler: any)
	table.insert((hooks :: any)[name], handler)
end

-- `ask` says what the snapshot of a courier tells about this part of the field; nil is nothing.
function CourierService.addState(name: string, ask: (player: Player) -> any)
	fieldStates[name] = ask
end

CourierService.avatarOf = avatarOf
CourierService.busyWith = busyWith
CourierService.tell = notify
CourierService.refresh = sendState

function CourierService.accountOf(player: Player): Ledger.Account?
	local session = sessions[player]
	return if session and session.account and ProfileService.getState(player).status ~= "LOST" then session.account else nil
end

-- Could this courier take on something now? With an account and an avatar, and nothing in hand.
function CourierService.isFree(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and CourierService.accountOf(player) ~= nil and session.contract == nil and avatarOf(player) ~= nil and busyWith(player) == nil
end

-- Has this courier the cargo of a contract with them?
function CourierService.carries(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and session.contract ~= nil and ContractRules.hasCargo(session.contract)
end

-- Dresses an avatar and sets its motion again, after something of the field changed them.
function CourierService.dress(player: Player)
	local session = sessions[player]
	if session then
		wearGear(player, session)
	end
end

-- Gives a contract that was lost on the way back to its owner, on the way again. It is a new contract with its own id, so
-- the old one stays closed for good; it pays its share and no bonus. Returns the id.
function CourierService.resume(player: Player, templateId: string, condition: number, share: number): string?
	local session, avatar = sessions[player], avatarOf(player)
	local template = DeliveryConfig.Templates[templateId]
	if session == nil or avatar == nil or template == nil or not CourierService.isFree(player) then
		return nil
	end
	local contract = ContractRules.resumed(HttpService:GenerateGUID(false), template, condition, share, time())
	session.contract, session.avatar, session.recoverCount = contract, avatar, recoveriesOf(avatar)
	session.watch = if template.kind == "FRAGILE" then LandingWatch.new() else nil
	wearCargo(session, contract, avatar)
	if session.rig then
		CargoArt.setLockState(session.rig, "LOCKED")
		CargoArt.setCondition(session.rig, contract.condition)
	end
	wearGear(player, session)
	sendState(player)
	return contract.id
end

-- Is this courier paid for this kind of work again?
function CourierService.mayEarn(player: Player, kind: string): boolean
	local account = CourierService.accountOf(player)
	return account ~= nil and Ledger.mayEarn(account, FieldConfig.Awards[kind], os.time())
end

-- A piece of field work is done: pays it, one occurrence once, whoever asks and however often. `startedAt` is when it
-- began, in Unix seconds. Returns whether it was paid. A quest that waits for it goes on either way: it pays by itself.
function CourierService.award(player: Player, kind: string, occurrence: string, startedAt: number): boolean
	local account = CourierService.accountOf(player)
	local receipt = if account then Ledger.award(account, FieldConfig.Awards[kind], kind, occurrence, startedAt, os.time()) else nil
	if account == nil then
		return false
	elseif receipt then
		notify(player, "RECEIPT", receipt :: any)
	end
	for _, name in FieldConfig.Awards[kind].counts do
		for _, questId in Quests.waitingFor(account, name) do
			advanceQuest(player, account, questId)
		end
	end
	grantLicenses(player, account)
	ProfileService.changed(player, true)
	sendState(player)
	return receipt ~= nil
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
			answerEarly(player, session)
			watchLessons(player, session)
			watchLanding(player, session)
			watchTrial(player, session)
		end
	end)
end

return CourierService
