--!strict
-- OrbitalPulse: lets the Orbital Pulse (PulseRules) happen on its deck at the edge of the northern crescent: one event for
-- the island, again and again, whoever is there. Its state is written on an instance that everybody reads
-- (ReplicatedStorage.GravityTown.OrbitalPulse); gravity beats only for those who joined, by a field of their own (Fields),
-- and only while they are on the deck. Who really held an anchor has it written into their account, once for every event.
-- Coming late, leaving and failing cost nothing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab").GravityState)
local LocalField = require(ReplicatedStorage:WaitForChild("GravityLab").LocalField)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ExplorationRules = require(GravityTown.ExplorationRules)
local PulseRules = require(GravityTown.PulseRules)
local CourierService = require(script.Parent.Parent.CourierService)
local ProfileService = require(script.Parent.Parent.Profile.ProfileService)
local Fields = require(script.Parent.Fields)

local OWNER = "PULSE"
local LATE_WARN = 1.6 -- seconds between joining and rising, for whoever comes while everything falls up
local CALM_WARN = 3 -- before the city's pull is back for somebody who walks off the deck
local WRITE_SECONDS = 0.2

type Member = { character: Model, holding: number }

local OrbitalPulse = {}

local board: Configuration
local state: PulseRules.State
local members: { [Player]: Member } = {}
local calm: { [Player]: number } = {} -- whom the field still holds afterwards; when it lets go, or 0
local paid: { [number]: boolean } = {} -- UserIds, of the event that runs

local function tell(player: Player, event: string, more: { [string]: any }?)
	local data: { [string]: any } = { event = event }
	for name, value in more or {} do
		data[name] = value
	end
	CourierService.tell(player, "PULSE", data)
end

-- What every client may see, in the server's time.
local function write()
	local shift = workspace:GetServerTimeNow() - time()
	board:SetAttribute("Phase", state.phase)
	board:SetAttribute("Till", state.till + shift)
	board:SetAttribute("Serial", state.serial)
	board:SetAttribute("Up", state.up)
	board:SetAttribute("FlipAt", if state.flipAt > 0 then state.flipAt + shift else 0)
	local count = 0
	for _ in members do
		count += 1
	end
	board:SetAttribute("Count", count)
	for index, charge in state.charges do
		board:SetAttribute(`Charge{index}`, math.floor(charge * 100 + 0.5) / 100)
	end
end

-- The pull of this moment for one of them. While it beats it is the pull of a chamber (VECTOR): one stands on the ring above
-- as on a floor, instead of floating under it.
local function pull(player: Player, now: number)
	local since = math.min(now, state.flipAt - PulseRules.FLIP)
	if state.phase ~= "ACTIVE" then
		Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, now)
	elseif state.up then
		Fields.turn(player, OWNER, "VECTOR", LocalField.UP, LocalField.DOWN, since, state.flipAt)
	else
		Fields.turn(player, OWNER, "VECTOR", LocalField.DOWN, LocalField.UP, since, state.flipAt)
	end
end

local function release(player: Player)
	members[player] = nil
	calm[player] = 0
end

-- The deck stays calm for whoever was in it until the town pulls down again, or they walk off and have been warned.
local function settle(player: Player, letsGoAt: number, now: number)
	local avatar = CourierService.avatarOf(player)
	local clock = GravityState.resolve(now)
	if avatar == nil or (clock and clock.phase == "DOWN") or (letsGoAt > 0 and now >= letsGoAt) then
		calm[player] = nil
		Fields.drop(player, OWNER)
	elseif letsGoAt == 0 then
		Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, now)
		calm[player] = -1
	elseif letsGoAt < 0 and not PulseRules.isInside(avatar.root.Position) then
		calm[player] = now + CALM_WARN
		Fields.turn(player, OWNER, "VERTICAL", LocalField.DOWN, LocalField.UP, now, now + CALM_WARN)
	end
end

local function join(player: Player, character: Model, now: number): string?
	if members[player] then
		return nil
	elseif state.phase ~= "WARNING" and state.phase ~= "ACTIVE" then
		return "PULSE_IDLE"
	end
	local count = 0
	for _ in members do
		count += 1
	end
	if count >= PulseRules.MOST then
		return "PULSE_FULL"
	elseif not Fields.steady(player, OWNER, "VERTICAL", LocalField.DOWN, now) then
		return "NOT_READY"
	end
	calm[player] = nil
	members[player] = { character = character, holding = 0 }
	if state.phase == "ACTIVE" then
		if not state.up then
			pull(player, now)
		elseif state.flipAt - now > LATE_WARN * 2 then
			Fields.turn(player, OWNER, "VECTOR", LocalField.DOWN, LocalField.UP, now, now + LATE_WARN)
		end
	end
	tell(player, "JOINED", {})
	return nil
end

-- It is over: who has held an anchor long enough has it in their account, before anybody hears of it.
local function close(event: string)
	for player in table.clone(members) do
		local account = CourierService.accountOf(player)
		if event == "SUCCESS" and account and not paid[player.UserId] and PulseRules.tookPart(state, player.UserId) then
			paid[player.UserId] = true
			local before = ExplorationRules.count(account.flags, "MEETING")
			account.flags[ExplorationRules.PULSE] = math.min((account.flags[ExplorationRules.PULSE] or 0) + 1, 9999)
			local after, all = ExplorationRules.count(account.flags, "MEETING")
			ProfileService.changed(player, true)
			tell(player, "WON", { times = account.flags[ExplorationRules.PULSE], first = after > before, count = after, all = all, together = state.most })
		else
			tell(player, if event == "SUCCESS" then "WATCHED" else "LOST")
		end
		release(player)
		CourierService.refresh(player)
	end
end

local function step(now: number, deltaTime: number)
	local holding: { [any]: number } = {}
	for player, member in table.clone(members) do
		local avatar = CourierService.avatarOf(player)
		if avatar == nil or avatar.character ~= member.character then
			members[player] = nil
			Fields.drop(player, OWNER)
			continue
		end
		local root = avatar.root
		if not PulseRules.isInside(root.Position) or root:GetAttribute("GT_State") == "RECOVERING" then
			release(player)
			tell(player, "LEFT")
			CourierService.refresh(player)
			continue
		end
		local index = if root:GetAttribute("GT_State") == "GROUNDED" then PulseRules.anchorAt(root.Position, state.up) else nil
		member.holding = index or 0
		holding[player.UserId] = member.holding
	end
	local event = PulseRules.advance(state, now, deltaTime, holding)
	if event == "WARNING" then
		table.clear(paid)
	elseif event == "FLIP" or event == "ACTIVE" then
		for player in members do
			pull(player, now)
		end
	elseif event == "SUCCESS" or event == "FAILURE" then
		close(event)
	elseif event == "ANCHOR" then
		for player in members do
			tell(player, "ANCHOR", { done = PulseRules.done(state) })
		end
	end
	if event then
		write()
	end
	for player, letsGoAt in table.clone(calm) do
		settle(player, letsGoAt, now)
	end
end

function OrbitalPulse.stateOf(): PulseRules.State
	return state
end

-- For the tests: the phase that runs ends now.
function OrbitalPulse.hasten()
	state.till = math.min(state.till, time())
end

function OrbitalPulse.start()
	state = PulseRules.new(time())
	board = Instance.new("Configuration")
	board.Name = PulseRules.BOARD
	write()
	board.Parent = GravityTown
	CourierService.register("PULSE", function(player, avatar, id)
		if id == "LEAVE" then
			if members[player] then
				release(player)
				tell(player, "LEFT")
			end
			return nil
		elseif id ~= "JOIN" then
			return "UNKNOWN"
		elseif not PulseRules.isInside(avatar.root.Position) then
			return "WRONG_PLACE"
		elseif not members[player] and not CourierService.isFree(player) then
			return "BUSY"
		end
		return join(player, avatar.character, time())
	end)
	CourierService.hook("busy", function(player: Player): string?
		return if members[player] then "IN_PULSE" else nil
	end)
	CourierService.addState("pulse", function(player)
		return if members[player] then { taking = true } else nil
	end)
	Players.PlayerRemoving:Connect(function(player)
		members[player], calm[player] = nil, nil
	end)
	local due = 0
	RunService.PostSimulation:Connect(function(deltaTime)
		step(time(), deltaTime)
		due -= deltaTime
		if due <= 0 then
			due = WRITE_SECONDS
			write()
		end
	end)
end

return OrbitalPulse
