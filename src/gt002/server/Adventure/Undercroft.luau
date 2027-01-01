--!strict
-- Undercroft: in the gallery under the great square the ceiling is a floor while the town pulls UP. Elsewhere somebody who
-- falls UP against a ceiling hangs there; in here the pull of the town is given to them as that of a chamber (LocalField
-- VECTOR, as on the ring of the Orbital Pulse), so that they stand, walk and dash on it. The direction and the moment of the
-- turn are those of the town's own clock, which is only read.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab.GravityState)
local LocalField = require(GravityLab.LocalField)
local ExplorationRules = require(ReplicatedStorage:WaitForChild("GravityTown").ExplorationRules)

local CourierService = require(script.Parent.Parent.CourierService)
local Fields = require(script.Parent.Fields)

local OWNER = "UNDERCROFT"
local LOOK_SECONDS = 0.1
-- Whoever holds on to something, rides or is being brought back is left alone.
local LOOSE = { GROUNDED = true, FREE = true }

local Undercroft = {}

local function look(player: Player, isUp: boolean, turnsAt: number, now: number)
	local holds = Fields.ownerOf(player) == OWNER
	if not isUp and not holds then
		return
	end
	local avatar = CourierService.avatarOf(player)
	local root = if avatar then avatar.root else nil
	local state = if root then root:GetAttribute("GT_State") else nil
	local inside = root ~= nil and isUp and state ~= nil and LOOSE[state] == true and ExplorationRules.isUnder(root.Position)
	if inside and not holds then
		Fields.turn(player, OWNER, "VECTOR", LocalField.UP, LocalField.DOWN, now, turnsAt)
	elseif holds and not inside then
		Fields.drop(player, OWNER)
	end
end

function Undercroft.start()
	local waits = 0
	RunService.Heartbeat:Connect(function(deltaTime)
		waits += deltaTime
		if waits < LOOK_SECONDS then
			return
		end
		waits = 0
		local now = time()
		local clock = GravityState.resolve(now)
		if clock then
			for _, player in Players:GetPlayers() do
				look(player, clock.phase == "UP", now + clock.remaining, now)
			end
		end
	end)
end

return Undercroft
