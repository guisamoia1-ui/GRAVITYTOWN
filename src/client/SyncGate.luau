--!strict
-- SyncGate: keeps the player's controls off for the first moments after joining, until this client's clock has
-- caught up with the server's (measured: up to 1.4 s behind, for about 2.5 s; longer on a busy machine). Until then the
-- server applies every press late, so the avatar ends up somewhere else and a grab can be shown and then undone.
-- The avatar waits in the shelter, a stable zone. The server's rules do not depend on this gate.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab.GravityState)
local PlayerInput = require(GravityLab.Simulation.PlayerInput)

local STEADY_SECONDS = 0.5 -- the clock must stay in sync this long
local TIMEOUT_SECONDS = 8 -- never keep a player waiting longer: corrected controls are better than none

local SyncGate = {}

local open = false
local waited = 0

function SyncGate.isOpen(): boolean
	return open
end

-- Seconds the player waited. TIMEOUT_SECONDS or more means the clock never settled.
function SyncGate.getWait(): number
	return waited
end

function SyncGate.start()
	local player = Players.LocalPlayer
	local contexts: { InputContext } = {}
	local function hold(context: Instance?)
		if context and context:IsA("InputContext") and not open then
			context.Enabled = false
			table.insert(contexts, context)
		end
	end
	task.spawn(function()
		hold(player:WaitForChild(PlayerInput.CONTEXT_NAME, TIMEOUT_SECONDS))
	end)
	task.spawn(function()
		local standard = player:WaitForChild("InputContexts", TIMEOUT_SECONDS)
		hold(standard and standard:WaitForChild("CharacterContext", TIMEOUT_SECONDS))
	end)

	local startedAt = os.clock()
	local steadySince: number? = nil
	local connection: RBXScriptConnection
	connection = RunService.PreRender:Connect(function()
		local now = os.clock()
		waited = now - startedAt
		local lead = GravityState.getLead()
		steadySince = if lead == nil or lead < 0 then nil else steadySince or now
		if (steadySince and now - steadySince >= STEADY_SECONDS) or waited >= TIMEOUT_SECONDS then
			connection:Disconnect()
			open = true
			for _, context in contexts do
				context.Enabled = true
			end
		end
	end)
end

return SyncGate
