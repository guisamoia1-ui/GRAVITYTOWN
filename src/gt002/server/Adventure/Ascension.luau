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
local StabilizerRules = require(GravityTown.StabilizerRules)
local CourierService = require(script.Parent.Parent.CourierService)
local ProfileService = require(script.Parent.Parent.Profile.ProfileService)
local Props = require(script.Parent.Parent.Field.Props)
local Carry = require(script.Parent.Carry)
local Creatures = require(script.Parent.Creatures)
local Fields = require(script.Parent.Fields)
local Lesson = require(script.Parent.Lesson)
local Training = require(script.Parent.Training)

local OWNER = "ASCENSION"
local HOOK_MEMORY = 1.1 -- seconds after the ledge in which a landing still counts as one off the hook
local CALM_SECONDS = 8 -- the city's pull comes back only this long before a turn
local STAND_STUDS = 11 -- from the lectern of the trials

type Run = { root: BasePart?, mark: number, ledgeAt: number, lesson: Lesson.Run?, startedAt: number }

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
		run = { root = nil, mark = 1, ledgeAt = -math.huge, lesson = nil, startedAt = os.time() }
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

-- What the stabilizer of this player does now, for everybody who looks at them.
local function modeOf(account: any, run: Run): StabilizerRules.Mode
	local mode = StabilizerRules.mode(account.flags, account.deliveries)
	if run.lesson and StabilizerRules.isRaw(run.lesson.stage) then
		return "RAW"
	end
	return if isOff() and mode == "NONE" then "ON" else mode
end

local function showMode(player: Player, account: any, run: Run)
	local mode = modeOf(account, run)
	if player:GetAttribute(StabilizerRules.MODE) ~= mode then
		player:SetAttribute(StabilizerRules.MODE, mode)
	end
end

local function give(player: Player, account: any)
	if StabilizerRules.give(account.flags) then
		ProfileService.changed(player, true)
		CourierService.dress(player)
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
	run.mark, run.lesson = 1, nil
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

-- Tells the one player which part of the lesson has begun: said once, so nobody hears it again who joins late.
local function tellStage(player: Player, lesson: Lesson.Run)
	CourierService.tell(player, "LESSON", { stage = lesson.stage, replay = lesson.replay })
	CourierService.refresh(player)
end

-- The lesson over the plaza, for a newcomer on the first step and for whoever asks for it again.
local function teach(player: Player, account: any, run: Run, doing: AscensionRules.Doing, isFirst: boolean, now: number)
	local mark, lesson = AscensionRules.Steps[1].marks[1], run.lesson
	if lesson == nil then
		if isFirst and AscensionRules.takes(mark, doing) then
			run.lesson = Lesson.begin(player, OWNER, now, (account.flags[StabilizerRules.OWN] or 0) > 0, false)
			if run.lesson then
				tellStage(player, run.lesson)
			end
		end
		return
	end
	local event = Lesson.step(player, OWNER, lesson, doing.standing, (doing.position - mark.at).Magnitude <= StabilizerRules.Lesson.Near, now)
	if event == "GIVE" then
		give(player, account)
		tellStage(player, lesson)
	elseif event == "STAGE" then
		tellStage(player, lesson)
	elseif event == "DONE" then
		run.lesson = nil
		if isFirst then
			give(player, account) -- also whoever did not want the lesson has the module
			finish(player, account, run)
		else
			tellStage(player, lesson)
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
		run.root, run.mark, run.lesson, run.ledgeAt = root, 1, nil, -math.huge
		player:SetAttribute(StabilizerRules.RAW_AT, nil)
		Fields.drop(player, OWNER)
		CourierService.refresh(player)
	end
	showMode(player, account, run)
	local current = if isOff() then nil else (AscensionRules.current(account.flags))
	local id = if current then current.id else nil
	local position = root.Position
	unlock(player, account, id == "HOOK" and AscensionRules.isInAtrium(position))
	if run.lesson == nil then
		shelter(player, id, position, now)
	end
	if current == nil and run.lesson == nil then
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
	if id == "LIFT" or run.lesson then
		teach(player, account, run, doing, id == "LIFT", now)
		return
	elseif current == nil then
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

-- What a player may ask about the lesson: to skip it, to go through it once more beside the agent, or to end that.
local function askLesson(player: Player, avatar: CourierService.Avatar, id: string, account: any): string?
	local run, now = runOf(player), time()
	local current = AscensionRules.current(account.flags)
	local isFirst = current ~= nil and current.id == "LIFT"
	if isOff() then
		return "WRONG_PLACE"
	elseif id == "SKIP" or id == "STOP" then
		local lesson = run.lesson
		if (id == "SKIP") ~= isFirst or (lesson == nil and not isFirst) then
			return "NOT_READY"
		elseif lesson and lesson.stage == "LEAVE" then
			return nil
		end
		run.lesson = Lesson.leave(player, OWNER, lesson, now)
		tellStage(player, run.lesson)
		return nil
	elseif id ~= "REPLAY" then
		return "UNKNOWN"
	elseif isFirst or run.lesson or not CourierService.isFree(player) then
		return "NOT_READY"
	elseif (avatar.root.Position - AscensionRules.Steps[1].marks[1].at).Magnitude > StabilizerRules.Lesson.Near then
		return "WRONG_PLACE"
	elseif StabilizerRules.refusal(avatar.root:GetAttribute("GT_State"), false) then
		return "S0_AIR"
	end
	run.lesson = Lesson.begin(player, OWNER, now, true, true)
	if run.lesson == nil then
		return "NOT_READY"
	end
	tellStage(player, run.lesson)
	return nil
end

-- The switch on the belt. It is written into the account, so it is the same tomorrow.
local function askSwitch(player: Player, avatar: CourierService.Avatar, id: string, account: any): string?
	local root, run = avatar.root, runOf(player)
	local dashUntil = root:GetAttribute("GT_DashUntil")
	if id ~= "ON" and id ~= "OFF" then
		return "UNKNOWN"
	elseif not StabilizerRules.owns(account.flags, account.deliveries) then
		return "S0_NONE"
	elseif run.lesson or CourierService.busyWith(player) then
		return "S0_BUSY"
	end
	local refusal = StabilizerRules.refusal(root:GetAttribute("GT_State"), type(dashUntil) == "number" and dashUntil > time())
	if refusal then
		return refusal
	elseif StabilizerRules.switch(account.flags, account.deliveries, id == "ON") then
		ProfileService.changed(player)
		showMode(player, account, run)
		Training.equip(player)
		CourierService.dress(player)
		CourierService.tell(player, "STABILIZER", { on = id == "ON" })
	end
	return nil
end

function Ascension.start()
	CourierService.register("LESSON", askLesson)
	CourierService.register("STABILIZER", askSwitch)
	CourierService.hook("busy", function(player: Player): string?
		local run = runs[player]
		return if run and run.lesson then "IN_LESSON" else nil
	end)
	CourierService.hook("motion", function(player: Player): string?
		local account = CourierService.accountOf(player)
		return if account and StabilizerRules.mode(account.flags, account.deliveries) == "OFF" then "LOOSE" else nil
	end)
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
		local lesson = run.lesson
		local state: { [string]: any } = if current then { id = current.id, step = index, mark = run.mark } else { id = "DONE", step = index, mark = 1 }
		state.lifting = lesson ~= nil
		state.lesson = if lesson then { stage = lesson.stage, replay = lesson.replay, till = if lesson.at > 0 then lesson.at - time() + workspace:GetServerTimeNow() else nil } else nil
		state.stabilizer = StabilizerRules.mode(account.flags, account.deliveries)
		return state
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
