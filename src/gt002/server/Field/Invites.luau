--!strict
-- Invites: one courier asks others for help, and each of them says yes or no, or nothing. Nobody is ever put into anything
-- without having said yes. An invitation runs out, can be taken back, and is gone with whoever sent or got it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FieldConfig = require(ReplicatedStorage:WaitForChild("GravityTown").FieldConfig)
local CourierService = require(script.Parent.Parent.CourierService)

type Invite = { id: string, kind: string, from: Player, to: { [Player]: boolean }, till: number, words: { [string]: string }, accept: (player: Player) -> string? }

local Invites = {}

local list: { [string]: Invite } = {}

-- `accept` runs for the first one who says yes and may still refuse; it returns the reason.
function Invites.send(id: string, kind: string, from: Player, to: { Player }, seconds: number, words: { [string]: string }, accept: (player: Player) -> string?)
	local invite: Invite = { id = id, kind = kind, from = from, to = {}, till = time() + seconds, words = words, accept = accept }
	for index, player in to do
		if index <= FieldConfig.MAX_INVITED then
			invite.to[player] = true
		end
	end
	list[id] = invite
	for player in invite.to do
		CourierService.refresh(player)
	end
end

function Invites.close(id: string)
	local invite = list[id]
	if invite then
		list[id] = nil
		for player in invite.to do
			if player.Parent == Players then
				CourierService.refresh(player)
			end
		end
	end
end

function Invites.forget(player: Player)
	for id, invite in table.clone(list) do
		if invite.from == player then
			Invites.close(id)
		end
		invite.to[player] = nil
	end
end

function Invites.step(now: number)
	for id, invite in table.clone(list) do
		if now >= invite.till then
			Invites.close(id)
		end
	end
end

-- Everybody else who could help: free, on ground they may walk on, nearest first.
function Invites.candidates(from: Player, may: (player: Player, position: Vector3) -> boolean): { Player }
	local avatar = CourierService.avatarOf(from)
	local found: { { player: Player, far: number } } = {}
	for _, player in Players:GetPlayers() do
		local other = CourierService.avatarOf(player)
		if player ~= from and avatar and other and CourierService.isFree(player) and may(player, other.root.Position) then
			table.insert(found, { player = player, far = (other.root.Position - avatar.root.Position).Magnitude })
		end
	end
	table.sort(found, function(a, b)
		return a.far < b.far
	end)
	local players = {}
	for _, entry in found do
		table.insert(players, entry.player)
	end
	return players
end

function Invites.start()
	CourierService.addState("invite", function(player)
		local first: Invite? = nil
		for _, invite in list do
			if invite.to[player] and (first == nil or invite.till < first.till) then
				first = invite
			end
		end
		return if first
			then { id = first.id, kind = first.kind, from = first.from.DisplayName, till = first.till - time() + workspace:GetServerTimeNow(), words = first.words }
			else nil
	end)
	CourierService.register("INVITE_YES", function(player, _, id)
		local invite = list[id]
		if invite == nil or not invite.to[player] then
			return "GONE"
		elseif not CourierService.isFree(player) then
			return "BUSY"
		end
		local reason = invite.accept(player)
		if reason == nil then
			Invites.close(id)
		end
		return reason
	end)
	CourierService.register("INVITE_NO", function(player, _, id)
		local invite = list[id]
		if invite then
			invite.to[player] = nil
		end
		return nil
	end)
end

return Invites
