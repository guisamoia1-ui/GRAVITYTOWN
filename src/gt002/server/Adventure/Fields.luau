--!strict
-- Fields: who may put a training field around an avatar (LocalField). One owner at a time, so two parts of the adventure
-- can never pull at the same player; whoever holds it takes it away again. The clock of the city is never touched.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalField = require(ReplicatedStorage:WaitForChild("GravityLab").LocalField)

local Fields = {}

local owners: { [Player]: string } = {}

Players.PlayerRemoving:Connect(function(player)
	owners[player] = nil
end)

function Fields.ownerOf(player: Player): string?
	return owners[player]
end

local function take(player: Player, owner: string): boolean
	if owners[player] ~= nil and owners[player] ~= owner then
		return false
	end
	owners[player] = owner
	return true
end

-- This pull from `since` on, and `coming` from `at` on, no faster than `pace`. Everything in simulation time.
function Fields.turn(player: Player, owner: string, kind: LocalField.Kind, pull: Vector3, coming: Vector3, since: number, at: number, pace: number?): boolean
	if not take(player, owner) then
		return false
	end
	LocalField.write(player, kind, pull, coming, since, at, pace)
	return true
end

-- This pull until further notice.
function Fields.steady(player: Player, owner: string, kind: LocalField.Kind, pull: Vector3, since: number, pace: number?): boolean
	return Fields.turn(player, owner, kind, pull, pull, since, 0, pace)
end

function Fields.drop(player: Player, owner: string)
	if owners[player] == owner then
		owners[player] = nil
		LocalField.clear(player)
	end
end

return Fields
