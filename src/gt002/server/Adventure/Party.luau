--!strict
-- Party: who goes together (PartyRules), as the server knows it. Members see each other's preparation, worked out here from
-- the accounts (Preparation); nobody else is told a number. A party survives a fall, a respawn and a lost fight; it ends
-- when one is left. It is a matter of this visit: nothing of it is saved, and nothing is won by asking somebody.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local PartyRules = require(GravityTown.PartyRules)
local Preparation = require(GravityTown.Preparation)
local CourierService = require(script.Parent.Parent.CourierService)

local LOOK_EVERY = 1 -- seconds between two looks at what the members have learned meanwhile

local Party = {}

local book = PartyRules.newBook()
local indices: { [Player]: string } = {} -- what the party was last told about a member
local lookedAt = 0

local function keyOf(player: Player): string
	return tostring(player.UserId)
end

local function playerOf(key: string): Player?
	local id = tonumber(key)
	return if id then Players:GetPlayerByUserId(id) else nil
end

-- The preparation of a player, from the account the server keeps. False while there is none.
function Party.axesOf(player: Player): Preparation.Axes | false
	local account = CourierService.accountOf(player)
	return if account then Preparation.of({ flags = account.flags, upgrades = account.upgrades, deliveries = account.deliveries }) else false
end

-- Everybody who goes with this player, this player included; the leader first.
function Party.membersOf(player: Player): { Player }
	local party = PartyRules.partyOf(book, keyOf(player))
	if party == nil then
		return { player }
	end
	local list = {}
	for _, key in party.members do
		local member = playerOf(key)
		if member then
			table.insert(list, if key == party.leader then 1 else #list + 1, member)
		end
	end
	return list
end

function Party.leaderOf(player: Player): Player
	local party = PartyRules.partyOf(book, keyOf(player))
	return if party then playerOf(party.leader) or player else player
end

function Party.refresh(player: Player)
	for _, member in Party.membersOf(player) do
		CourierService.refresh(member)
	end
end

-- `about` is whom it is about; everybody else in `to` hears it.
local function tell(to: { Player }, event: string, about: Player?, name: string?)
	for _, player in to do
		if player ~= about and player.Parent == Players then
			CourierService.tell(player, "PARTY", { event = event, name = name or if about then about.DisplayName else "" })
		end
	end
end

local function signOf(axes: Preparation.Axes | false): string
	return if axes then `{axes.force}/{axes.control}/{axes.endurance}` else "-"
end

local function described(player: Player): { [string]: any }
	local axes = Party.axesOf(player)
	indices[player] = signOf(axes)
	return {
		id = player.UserId,
		name = player.DisplayName,
		index = if axes then axes.index else nil,
		force = if axes then axes.force else nil,
		control = if axes then axes.control else nil,
		endurance = if axes then axes.endurance else nil,
	}
end

local function stateOf(player: Player): any
	local key = keyOf(player)
	local party, asked, shift = PartyRules.partyOf(book, key), book.asked[key], workspace:GetServerTimeNow() - time()
	local sent = {}
	for _, invite in PartyRules.invitesOf(book, key) do
		local other = playerOf(invite.to)
		if other then
			table.insert(sent, { id = other.UserId, name = other.DisplayName, till = invite.till + shift })
		end
	end
	local from = if asked then playerOf(asked.from) else nil
	if party == nil and from == nil and #sent == 0 then
		return nil
	end
	local members = {}
	if party then
		for _, member in Party.membersOf(player) do
			table.insert(members, described(member))
		end
	end
	return {
		leader = if party then tonumber(party.leader) else nil,
		members = members,
		sent = sent,
		asked = if from and asked then { id = from.UserId, name = from.DisplayName, till = asked.till + shift } else nil,
	}
end

local function gone(player: Player, party: PartyRules.Party?, ended: boolean)
	if party == nil then
		return
	end
	local rest = {}
	for _, key in party.members do
		local member = playerOf(key)
		if member then
			table.insert(rest, member)
		end
	end
	tell(rest, if ended then "ENDED" else "LEFT", player)
	for _, member in rest do
		CourierService.refresh(member)
	end
end

local function step(now: number)
	for _, invite in PartyRules.expire(book, now) do
		local from, to = playerOf(invite.from), playerOf(invite.to)
		if from and to then
			tell({ from }, "EXPIRED", to)
		end
		for _, player in { from :: any, to :: any } do
			if player then
				CourierService.refresh(player)
			end
		end
	end
	if now - lookedAt < LOOK_EVERY then
		return
	end
	lookedAt = now
	for _, party in book.parties do -- what somebody has learned, the others see too, and only then a message goes out
		local changed: Player? = nil
		for _, key in party.members do
			local member = playerOf(key)
			if member and signOf(Party.axesOf(member)) ~= indices[member] then
				changed = member
			end
		end
		if changed then
			Party.refresh(changed)
		end
	end
end

function Party.start()
	CourierService.addState("party", stateOf)
	CourierService.register("PARTY_INVITE", function(player, _, id)
		local other = playerOf(id)
		if other == nil or CourierService.accountOf(other) == nil then
			return "UNKNOWN"
		elseif not CourierService.isFree(other) then
			return "THEY_BUSY" -- nobody is asked in the middle of something
		end
		local refusal = PartyRules.invite(book, keyOf(player), keyOf(other), time())
		if refusal == nil then
			tell({ other }, "ASKED", player)
			CourierService.refresh(other)
		end
		return refusal
	end)
	CourierService.register("PARTY_CANCEL", function(player, _, id)
		local other = playerOf(id)
		if other == nil or not PartyRules.cancel(book, keyOf(player), keyOf(other)) then
			return "GONE"
		end
		CourierService.refresh(other)
		return nil
	end)
	CourierService.register("PARTY_YES", function(player)
		local party, refusal = PartyRules.accept(book, keyOf(player), time())
		if party then
			tell(Party.membersOf(player), "JOINED", player)
			Party.refresh(player)
		end
		return refusal
	end)
	CourierService.register("PARTY_NO", function(player)
		local from = PartyRules.decline(book, keyOf(player), time())
		local asker = if from then playerOf(from) else nil
		if asker then
			tell({ asker }, "DECLINED", player)
			CourierService.refresh(asker)
		end
		return nil
	end)
	CourierService.register("PARTY_LEAVE", function(player)
		local party, ended = PartyRules.leave(book, keyOf(player))
		gone(player, party, ended)
		return if party then nil else "GONE"
	end)
	CourierService.register("PARTY_LEAD", function(player, _, id)
		local other = playerOf(id)
		local refusal = if other then PartyRules.lead(book, keyOf(player), keyOf(other)) else "UNKNOWN"
		if other and refusal == nil then
			tell(Party.membersOf(player), "LEADER", nil, other.DisplayName)
			Party.refresh(player)
		end
		return refusal
	end)
	Players.PlayerRemoving:Connect(function(player)
		local askers = {}
		local asked = book.asked[keyOf(player)]
		local asker = if asked then playerOf(asked.from) else nil
		for _, invite in PartyRules.invitesOf(book, keyOf(player)) do
			table.insert(askers, playerOf(invite.to))
		end
		local party, ended = PartyRules.forget(book, keyOf(player))
		indices[player] = nil
		gone(player, party, ended)
		if asker then
			table.insert(askers, asker)
		end
		for _, other in askers do
			CourierService.refresh(other)
		end
	end)
	RunService.PostSimulation:Connect(function()
		step(time())
	end)
end

return Party
