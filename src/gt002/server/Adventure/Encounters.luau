--!strict
-- Encounters: the training guardian of the Institute, for one or for a party (EncounterRules). It hangs over its terrace all
-- the time and fights nobody who has not said yes. Whoever faces it is held by a field of their own, so the city's clock
-- cannot decide the fight; twice the guardian turns gravity itself, announced, and hangs open above the floor after it.
-- Whoever has had enough is down and not dead: a friend helps them up sooner than they get up alone. A lost fight costs
-- nothing. What is won belongs to everybody who took part, by what they did and not by the last blow.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab").GravityState)
local LocalField = require(ReplicatedStorage:WaitForChild("GravityLab").LocalField)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local EncounterRules = require(GravityTown.EncounterRules)
local Preparation = require(GravityTown.Preparation)
local CourierService = require(script.Parent.Parent.CourierService)
local ProfileService = require(script.Parent.Parent.Profile.ProfileService)
local Creatures = require(script.Parent.Creatures)
local Fields = require(script.Parent.Fields)
local Party = require(script.Parent.Party)

local OWNER = "ENCOUNTER"
local ID = "GUARDIAN"
local FLAT = Vector3.new(1, 0, 1)
local GRACE = 1.5 -- seconds after somebody got up in which nothing hits them

type Member = EncounterRules.Part & {
	character: Model,
	upAt: number, -- when they get up by themselves; 0: they are up
	helped: number, -- seconds somebody has stood beside them
	awaySince: number, -- 0: they are there
}
type Fight = {
	id: string,
	members: { [Player]: Member },
	count: number, -- at the beginning: the size it was made for
	startedAt: number, -- Unix seconds
	begun: number,
	till: number,
	pulses: number, -- how many there were
	pulse: { at: number, up: boolean }?,
}
type Call = { leader: Player, answers: { [Player]: "ASKED" | "YES" | "NO" }, till: number }

local Encounters = {}

local encounter = EncounterRules.List[ID]
local rules = EncounterRules.Fight
local guardian: Creatures.Creature
local fight: Fight? = nil
local restsTill = 0
local calls: { [Player]: Call } = {} -- by leader
local calm: { [Player]: number } = {} -- whom the field still holds after a fight; when it lets go, or 0

local function rootOf(player: Player): BasePart?
	local avatar = CourierService.avatarOf(player)
	return if avatar then avatar.root else nil
end

local function isAtGate(player: Player, studs: number): boolean
	local root = rootOf(player)
	return root ~= nil and (root.Position - encounter.gate).Magnitude <= studs
end

local function tell(player: Player, event: string, more: { [string]: any }?)
	local data: { [string]: any } = { event = event, id = ID }
	for name, value in more or {} do
		data[name] = value
	end
	CourierService.tell(player, "ENCOUNTER", data)
end

local function everybody(running: Fight): { Player }
	local list = {}
	for player in running.members do
		table.insert(list, player)
	end
	return list
end

local function refresh(running: Fight)
	for player in running.members do
		CourierService.refresh(player)
	end
end

local function setDown(player: Player, isDown: boolean)
	player:SetAttribute("Down", if isDown then true else nil) -- for everybody who sees them
end

-- Lets one of them go, whatever the reason: no mark, nothing in the way of what comes next. The field stays a little, see
-- `settle`: nobody is thrown into the sky for having won.
local function release(running: Fight, player: Player)
	running.members[player] = nil
	if guardian.only then
		guardian.only[player] = nil
	end
	setDown(player, false)
	calm[player] = 0
end

-- After a fight the terrace stays calm until the town pulls down again. Whoever walks away before is told and let go.
local function settle(player: Player, letsGoAt: number, now: number)
	local root = rootOf(player)
	if root == nil or GravityState.resolve(now).phase == "DOWN" or (letsGoAt > 0 and now >= letsGoAt) then
		calm[player] = nil
		Fields.drop(player, OWNER)
	elseif letsGoAt == 0 and ((root.Position - encounter.arena) * FLAT).Magnitude > rules.CalmStuds then
		calm[player] = now + rules.CalmWarn
		Fields.turn(player, OWNER, "VERTICAL", LocalField.DOWN, LocalField.UP, now, now + rules.CalmWarn)
	end
end

local function finish(running: Fight, event: string, now: number)
	fight = nil
	restsTill = now + (if event == "WON" then rules.Rest else 3)
	local players = everybody(running)
	for _, player in players do
		release(running, player)
	end
	for _, player in players do
		if player.Parent == Players then
			if event ~= "WON" then
				tell(player, event)
			end
			CourierService.refresh(player)
		end
	end
	if event ~= "WON" then
		Creatures.rest(guardian, now, nil, {})
	end
end

-- Everybody who took part, once, by themselves: in their own account, with a receipt that can only be written once.
local function win(running: Fight, now: number)
	local flag = if running.count == 1 then Preparation.Flags.GuardianSolo else Preparation.Flags.GuardianTeam
	local won: { [Player]: Member } = table.clone(running.members)
	local most = guardian.most
	finish(running, "WON", now)
	for player, member in won do
		local account = CourierService.accountOf(player)
		if account == nil then
			continue
		elseif not EncounterRules.tookPart(member, most, running.count) then
			tell(player, "WATCHED")
			continue
		end
		account.flags[flag] = (account.flags[flag] or 0) + 1
		ProfileService.changed(player, true)
		local paid = CourierService.award(player, ID, running.id, running.startedAt)
		tell(player, "WON", { seconds = now - running.begun, count = running.count, paid = paid, helps = member.helps, dodges = member.dodges })
		Party.refresh(player)
	end
end

local function begin(players: { Player }, now: number): string?
	if fight or now < restsTill then
		return "GUARDIAN_BUSY"
	end
	local members: { [Player]: Member } = {}
	local only: { [Player]: boolean } = {}
	local count = 0
	for _, player in players do
		local avatar = CourierService.avatarOf(player)
		if avatar and Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, now) then
			calm[player] = nil
			members[player] = { character = avatar.character, dealt = 0, dodges = 0, helps = 0, downs = 0, upAt = 0, helped = 0, awaySince = 0 }
			only[player] = true
			count += 1
		end
	end
	if count == 0 then
		return "NOT_READY"
	end
	local running: Fight = { id = HttpService:GenerateGUID(false), members = members, count = count, startedAt = os.time(), begun = now, till = now + encounter.seconds, pulses = 0, pulse = nil }
	fight = running
	Creatures.rest(guardian, now, EncounterRules.versionFor(ID, count).health, only)
	guardian.target = players[1]
	Creatures.set(guardian, "NOTICE", now, rules.Wake)
	for player in members do
		tell(player, "START", { count = count })
	end
	refresh(running)
	return nil
end

local function getUp(player: Player, member: Member, health: number, now: number)
	member.upAt, member.helped = 0, 0
	setDown(player, false)
	Creatures.forgive(player, now + GRACE)
	local avatar = CourierService.avatarOf(player)
	if avatar then
		avatar.humanoid.Health = math.max(avatar.humanoid.Health, health)
	end
	tell(player, "UP")
end

local function falls(running: Fight, player: Player, member: Member, now: number)
	member.downs += 1
	member.upAt, member.helped = now + rules.Down, 0
	setDown(player, true)
	Creatures.forgive(player, member.upAt + GRACE)
	tell(player, "DOWN", { seconds = rules.Down, alone = running.count == 1 })
	for other in running.members do
		if other ~= player then
			tell(other, "FRIEND_DOWN", { name = player.DisplayName })
		end
	end
	refresh(running)
	local up, all = 0, 0
	for _, one in running.members do
		all += 1
		up += if one.upAt == 0 then 1 else 0
	end
	if EncounterRules.isLost(all, up, member.downs) then
		finish(running, "LOST", now)
	end
end

-- The turn of the guardian: everybody rises with it and falls again, and it is told before.
local function pulse(running: Fight, now: number)
	local going = running.pulse
	if going == nil then
		local due = rules.Pulses[running.pulses + 1]
		if due and guardian.health > 0 and guardian.health <= guardian.most * due and Creatures.mayPulse(guardian) then
			running.pulses += 1
			running.pulse = { at = now + rules.PulseWarn, up = false }
			Creatures.set(guardian, "PULSE", now, rules.PulseWarn + rules.PulseUp)
			for player in running.members do
				Fields.turn(player, OWNER, "VERTICAL", LocalField.DOWN, LocalField.UP, now, now + rules.PulseWarn)
				tell(player, "PULSE")
			end
		end
	elseif now >= going.at then
		for player in running.members do
			if going.up then
				Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, going.at)
			else
				Fields.turn(player, OWNER, "VERTICAL", LocalField.UP, LocalField.DOWN, going.at, going.at + rules.PulseUp)
			end
		end
		running.pulse = if going.up then nil else { at = going.at + rules.PulseUp, up = true }
	end
end

local function step(now: number, deltaTime: number)
	for leader, call in table.clone(calls) do
		if now >= call.till then
			Encounters.cancel(leader, "CALL_OVER")
		end
	end
	for player, letsGoAt in table.clone(calm) do
		settle(player, letsGoAt, now)
	end
	local running = fight
	if running == nil then
		if guardian.state == "FALLEN" and now >= restsTill then
			Creatures.rest(guardian, now, nil, {})
		end
		return
	end
	for player, member in table.clone(running.members) do
		local avatar = CourierService.avatarOf(player)
		if avatar == nil or avatar.character ~= member.character then
			release(running, player) -- gone, or a new avatar: that one has not said yes
			if player.Parent == Players then
				tell(player, "OUT")
				CourierService.refresh(player)
			end
			continue
		end
		local offset = avatar.root.Position - encounter.arena
		if (offset * FLAT).Magnitude > rules.Away or avatar.root:GetAttribute("GT_State") == "RECOVERING" then
			member.awaySince = if member.awaySince == 0 then now else member.awaySince
			if now - member.awaySince > rules.AwaySeconds then
				release(running, player)
				tell(player, "OUT")
				CourierService.refresh(player)
				continue
			end
		else
			member.awaySince = 0
		end
		if member.upAt > 0 then
			local helper: Player? = nil
			for other, theirs in running.members do
				local root = if other ~= player and theirs.upAt == 0 then rootOf(other) else nil
				if root and (root.Position - avatar.root.Position).Magnitude <= rules.HelpStuds then
					helper = other
				end
			end
			member.helped = if helper then member.helped + deltaTime else 0
			if helper and member.helped >= rules.HelpSeconds then
				running.members[helper].helps += 1
				tell(helper, "HELPED", { name = player.DisplayName })
				getUp(player, member, rules.HealthHelped, now)
				refresh(running)
			elseif now >= member.upAt then
				getUp(player, member, rules.HealthAlone, now)
				refresh(running)
			end
		end
	end
	if next(running.members) == nil then
		finish(running, "LOST", now)
	elseif now >= running.till then
		finish(running, "LATE", now)
	else
		pulse(running, now)
	end
end

-- A call to a party -----------------------------------------------------------------------------------------------------

function Encounters.cancel(leader: Player, event: string?)
	local call = calls[leader]
	if call == nil then
		return
	end
	calls[leader] = nil
	for player in call.answers do
		if player.Parent == Players then
			if event then
				tell(player, event)
			end
			CourierService.refresh(player)
		end
	end
end

local function callOf(player: Player): Call?
	return calls[Party.leaderOf(player)]
end

local function share(call: Call)
	for player in call.answers do
		CourierService.refresh(player)
	end
end

local function answer(player: Player, word: "YES" | "NO"): string?
	local call = callOf(player)
	if call == nil or call.answers[player] == nil or call.leader == player then
		return "GONE"
	end
	call.answers[player] = word
	tell(call.leader, if word == "YES" then "COMES" else "STAYS", { name = player.DisplayName })
	share(call)
	return nil
end

function Encounters.isFighting(player: Player): boolean
	return fight ~= nil and (fight :: Fight).members[player] ~= nil
end

function Encounters.start()
	guardian = Creatures.new(ID, encounter.arena, time(), nil, {})

	-- What preparation is worth in every fight.
	Creatures.forceOf = function(player)
		local axes = Party.axesOf(player)
		return if axes then Preparation.strike(axes) else 1
	end
	Creatures.guardOf = function(player)
		local axes = Party.axesOf(player)
		return if axes then Preparation.guard(axes) else 1
	end
	Creatures.isOut = function(player)
		local member = if fight then (fight :: Fight).members[player] else nil
		return member ~= nil and member.upAt > 0
	end

	Creatures.onHit(function(creature, player, damage)
		local member = if fight and creature == guardian then (fight :: Fight).members[player] else nil
		if member then
			member.dealt += damage
		end
	end)
	Creatures.onLeap(function(creature, player, dodged)
		local running = fight
		local member = if running and creature == guardian then running.members[player] else nil
		if running == nil or member == nil then
			return
		elseif dodged then
			member.dodges += 1
			return
		end
		local avatar = CourierService.avatarOf(player)
		if avatar and avatar.humanoid.Health <= rules.Least and member.upAt == 0 then
			falls(running, player, member, time())
		end
	end)
	Creatures.onFallen(function(creature, kind, players)
		if creature == guardian then
			if fight then
				win(fight, time())
			end
			return
		end
		for _, player in players do -- the first five of them teach something (Preparation)
			local account = CourierService.accountOf(player)
			if account and kind == "DRIFTLING" then
				account.flags[Preparation.Flags.Driftling] = (account.flags[Preparation.Flags.Driftling] or 0) + 1
				ProfileService.changed(player, true)
				Party.refresh(player)
			end
		end
	end)

	CourierService.hook("busy", function(player: Player): string?
		return if Encounters.isFighting(player) then "IN_FIGHT" else nil
	end)
	CourierService.addState("encounter", function(player)
		local shift = workspace:GetServerTimeNow() - time()
		local running = fight
		if running and running.members[player] then
			local down = {}
			for member, state in running.members do
				if state.upAt > 0 then
					table.insert(down, member.UserId)
				end
			end
			return { id = ID, state = "FIGHT", count = running.count, till = running.till + shift, down = down }
		end
		local call = callOf(player)
		if call and call.answers[player] then
			local answers = {}
			for member, word in call.answers do
				table.insert(answers, { id = member.UserId, answer = word })
			end
			return { id = ID, state = "CALL", leader = call.leader.UserId, name = call.leader.DisplayName, till = call.till + shift, answers = answers }
		end
		return nil
	end)

	-- SOLO: at once, also for somebody with a party. TEAM: the leader asks the others. GO: with everybody who has said yes.
	CourierService.register("GUARDIAN", function(player, _, id)
		local now = time()
		if id == "YES" or id == "NO" then
			return answer(player, id)
		elseif id == "STOP" then
			if calls[player] then
				Encounters.cancel(player, "CALL_OVER")
			elseif fight and (fight :: Fight).members[player] then
				release(fight :: Fight, player)
				tell(player, "OUT")
				CourierService.refresh(player)
			end
			return nil
		elseif id ~= "SOLO" and id ~= "TEAM" and id ~= "GO" then
			return "UNKNOWN"
		elseif not CourierService.isFree(player) then
			return "BUSY"
		elseif not isAtGate(player, rules.GateStuds) then
			return "WRONG_PLACE"
		elseif fight or now < restsTill then
			return "GUARDIAN_BUSY"
		end
		if id == "SOLO" then
			Encounters.cancel(player, "CALL_OVER")
			return begin({ player }, now)
		end
		local party = Party.membersOf(player)
		if #party < 2 or Party.leaderOf(player) ~= player then
			return "NOT_LEADER"
		elseif id == "TEAM" then
			local call: Call = { leader = player, answers = {}, till = now + rules.CallSeconds }
			for _, member in party do
				call.answers[member] = if member == player then "YES" else "ASKED"
				if member ~= player then
					tell(member, "CALL", { name = player.DisplayName })
				end
			end
			calls[player] = call
			share(call)
			return nil
		end
		local call = calls[player]
		if call == nil then
			return "GONE"
		end
		local ready = { player }
		for _, member in party do
			if member ~= player and call.answers[member] == "YES" then
				if not isAtGate(member, rules.ComeStuds) or not CourierService.isFree(member) then
					return "FRIEND_FAR"
				end
				table.insert(ready, member)
			end
		end
		calls[player] = nil
		local refusal = begin(ready, now)
		share(call)
		return refusal
	end)

	Players.PlayerRemoving:Connect(function(player)
		Encounters.cancel(player, "CALL_OVER")
		for _, call in calls do
			call.answers[player] = nil
		end
		if fight then
			release(fight, player)
		end
		calm[player] = nil
		Fields.drop(player, OWNER)
	end)
	RunService.PostSimulation:Connect(function(deltaTime)
		step(time(), deltaTime)
	end)
end

return Encounters
