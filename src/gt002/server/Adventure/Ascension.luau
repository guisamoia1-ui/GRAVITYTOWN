--!strict
-- Ascension: takes a newcomer through the First Ascension (AscensionRules). It watches the avatar the server simulates and
-- closes a step when it has really been done; a client asks for nothing here but the last look at the trials. What is won
-- (the dash, the hook) is written into the account first, then into the attributes the movement reads, and only then told.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab.GravityState)
local LocalField = require(GravityLab.LocalField)
local WorldRegistry = require(GravityLab.WorldRegistry)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AscensionRules = require(GravityTown.AscensionRules)
local CourierService = require(script.Parent.Parent.CourierService)
local ProfileService = require(script.Parent.Parent.Profile.ProfileService)
local Props = require(script.Parent.Parent.Field.Props)
local Carry = require(script.Parent.Carry)
local Creatures = require(script.Parent.Creatures)
local Fields = require(script.Parent.Fields)

local OWNER = "ASCENSION"
local HOOK_MEMORY = 1.1 -- seconds after the ledge in which a landing still counts as one off the hook
local CALM_SECONDS = 8 -- the city's pull comes back only this long before a turn
local STAND_STUDS = 11 -- from the lectern of the trials

type Lift = { state: "WARN" | "UP" | "FALL", at: number, stood: number }
type Run = { root: BasePart?, mark: number, ledgeAt: number, lift: Lift?, startedAt: number }

local Ascension = {}

local runs: { [Player]: Run } = {}

-- Studio only: the suites from before it have both tools and no lessons.
local function isOff(): boolean
	local dev = if RunService:IsStudio() then ServerStorage:FindFirstChild("GravityLabDev") else nil
	return dev ~= nil and dev:GetAttribute("Ascension") == false
end

local function runOf(player: Player): Run
	local run = runs[player]
	if run == nil then
		run = { root = nil, mark = 1, ledgeAt = -math.huge, lift = nil, startedAt = os.time() }
		runs[player] = run
	end
	return run :: Run
end

-- What the movement of this player may do, written only when it changes. `loan`: a hook to learn with.
local function unlock(player: Player, account: any, loan: boolean)
	local flags, deliveries = account.flags, account.deliveries
	local dash, hook = isOff() or AscensionRules.hasDash(flags, deliveries), isOff() or loan or AscensionRules.hasHook(flags, deliveries)
	if player:GetAttribute("CanDash") ~= dash then
		player:SetAttribute("CanDash", dash)
	end
	if player:GetAttribute("CanHook") ~= hook then
		player:SetAttribute("CanHook", hook)
	end
end

-- Closes the step this player is on. Everything is in the account before anybody hears of it.
local function finish(player: Player, account: any, run: Run)
	local step, index = AscensionRules.current(account.flags)
	if step == nil then
		return
	end
	account.flags[AscensionRules.KEY] = index
	if step.id == "LIFT" then
		account.flags[AscensionRules.DASH] = 1
	elseif step.id == "HOOK" then
		account.flags[AscensionRules.HOOK] = 1
	end
	run.mark, run.lift = 1, nil
	ProfileService.changed(player, true)
	unlock(player, account, false)
	CourierService.tell(player, "ASCENSION", { event = "STEP", id = step.id, step = index, total = #AscensionRules.Steps })
	if step.id == "HOOK" then
		CourierService.tell(player, "REVEAL", { id = "HOOK" })
	end
	if AscensionRules.isOver(account.flags) then
		CourierService.award(player, "ASCENSION", "1", run.startedAt)
	end
	CourierService.refresh(player)
end

-- The personal turn over the plaza: announced, up, and down again.
local function lift(player: Player, account: any, run: Run, doing: AscensionRules.Doing, now: number)
	local rule, going = AscensionRules.Lift, run.lift
	if going == nil then
		if AscensionRules.takes(AscensionRules.Steps[1].marks[1], doing) and Fields.turn(player, OWNER, "VERTICAL", LocalField.DOWN, LocalField.UP, now, now + rule.Warn) then
			run.lift = { state = "WARN", at = now + rule.Warn, stood = 0 }
			CourierService.tell(player, "ASCENSION", { event = "LIFT", id = "LIFT", step = 1, total = #AscensionRules.Steps })
		end
	elseif going.state == "WARN" and now >= going.at then
		Fields.turn(player, OWNER, "VERTICAL", LocalField.UP, LocalField.DOWN, going.at, going.at + rule.Up)
		run.lift = { state = "UP", at = going.at + rule.Up, stood = 0 }
	elseif going.state == "UP" and now >= going.at then
		Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, going.at)
		run.lift = { state = "FALL", at = going.at, stood = 0 }
	elseif going.state == "FALL" then
		going.stood = if doing.standing then (if going.stood == 0 then now else going.stood) else 0
		if going.stood > 0 and now - going.stood >= rule.Settle then
			finish(player, account, run)
		end
	end
end

-- A newcomer who has not been lifted yet, and somebody who learns the hook, are held by a field of their own: the city's
-- turn must not surprise them. It ends when the pull of the city is the same and stays so for a moment.
local function shelter(player: Player, id: string?, position: Vector3, now: number)
	local wanted = (id == "LIFT" or id == "DASH") and AscensionRules.isOnPlaza(position) or (id == "HOOK" and AscensionRules.isInAtrium(position))
	local owner = Fields.ownerOf(player)
	if wanted then
		if owner == nil then
			Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, now)
		end
	elseif owner == OWNER then
		local clock = GravityState.resolve(now)
		if clock == nil or WorldRegistry.isStable(position) or (clock.phase == "DOWN" and clock.remaining > CALM_SECONDS) then
			Fields.drop(player, OWNER)
		end
	end
end

local function step(player: Player, now: number)
	local account, avatar = CourierService.accountOf(player), CourierService.avatarOf(player)
	if account == nil or avatar == nil then
		return
	end
	local run, root = runOf(player), avatar.root
	if run.root ~= root then
		run.root, run.mark, run.lift, run.ledgeAt = root, 1, nil, -math.huge
		Fields.drop(player, OWNER)
	end
	local current = if isOff() then nil else (AscensionRules.current(account.flags))
	local id = if current then current.id else nil
	local position = root.Position
	unlock(player, account, id == "HOOK" and AscensionRules.isInAtrium(position))
	if run.lift == nil then
		shelter(player, id, position, now)
	end
	if current == nil then
		return
	end
	local state = root:GetAttribute("GT_State")
	if state == "LEDGE" then
		run.ledgeAt = now
	end
	local dashUntil = root:GetAttribute("GT_DashUntil")
	local doing: AscensionRules.Doing = {
		position = position,
		dashing = type(dashUntil) == "number" and dashUntil > 0 and now <= dashUntil + 0.12,
		standing = state == "GROUNDED",
		hooked = now - run.ledgeAt <= HOOK_MEMORY,
	}
	if id == "LIFT" then
		lift(player, account, run, doing, now)
		return
	end
	local mark = current.marks[run.mark]
	if mark and AscensionRules.takes(mark, doing) then
		run.mark += 1
		if run.mark > #current.marks then
			finish(player, account, run)
		else
			CourierService.tell(player, "ASCENSION", { event = "MARK", id = id, step = run.mark - 1, total = #current.marks })
			CourierService.refresh(player)
		end
	end
end

-- Something that is not a mark was done: a creature has fallen, somebody is safe.
local function closes(player: Player, id: string)
	local account = CourierService.accountOf(player)
	local current = if account and not isOff() then (AscensionRules.current(account.flags)) else nil
	if account and current and current.id == id then
		finish(player, account, runOf(player))
	end
end

function Ascension.start()
	Creatures.onFallen(function(_, kind: string, players: { Player })
		for _, player in players do
			if kind == "DRIFTLING" then
				closes(player, "CREATURE")
			end
		end
	end)
	Carry.onSaved(function(player: Player)
		closes(player, "RESCUE")
	end)
	local lectern = Props.new("TrialsLectern", AscensionRules.Lectern, Vector3.new(3, 5, 2), Color3.fromRGB(236, 228, 208), { Beacon = true })
	lectern.CanCollide = true
	lectern.Parent = Props.home()
	CourierService.register("TRIALS", function(player, avatar)
		local at = AscensionRules.Steps[#AscensionRules.Steps].at :: Vector3
		if (avatar.root.Position - at).Magnitude > STAND_STUDS then
			return "WRONG_PLACE"
		end
		closes(player, "TRIALS")
		return nil
	end)
	CourierService.addState("ascension", function(player)
		local account = CourierService.accountOf(player)
		if account == nil or isOff() then
			return nil
		end
		local current, index = AscensionRules.current(account.flags)
		local run = runOf(player)
		return if current then { id = current.id, step = index, mark = run.mark, lifting = run.lift ~= nil } else { id = "DONE", step = index, mark = 1, lifting = false }
	end)
	Players.PlayerRemoving:Connect(function(player)
		runs[player] = nil
	end)
	RunService.PostSimulation:Connect(function()
		local now = time()
		for _, player in Players:GetPlayers() do
			step(player, now)
		end
	end)
end

return Ascension
