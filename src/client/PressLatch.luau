--!strict
-- PressLatch: the server reads each button once per step, so a short tap can fall into a stall and never be read. The
-- player is then shown holding on, and a moment later the server undoes it (GT-001-B1). So every press also raises
-- the action's latch, which stays up until the server confirms that it saw the press. The simulation reads the two
-- together. This only lengthens what the player did: it never presses by itself, and the movement rules do not change.
--
-- The latch is an action of its own because an action takes the state of its last event: a second binding on the same
-- action would be let go together with the finger.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local PlayerInput = require(GravityLab.Simulation.PlayerInput)
local KeyTap = require(script.Parent.KeyTap)

local SHORTEST = 0.1 -- even when the answer is quicker than this
local LONGEST = 0.6 -- a press the server has not seen by now is given up, so it never acts long after the tap

local PressLatch = {}

local function attach(player: Player, context: Instance, name: string)
	local action = context:WaitForChild(name) :: InputAction
	local binding = Instance.new("InputBinding")
	binding.Name = "Latch"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = context:WaitForChild(PlayerInput.latchName(name))
	local up = false
	KeyTap.onPressed(action, function()
		if up then
			return
		end
		up = true
		local seen, startedAt = PlayerInput.getSeen(player, name), os.clock()
		binding:Fire(true)
		repeat
			task.wait()
			local elapsed = os.clock() - startedAt
		until elapsed >= LONGEST or (elapsed >= SHORTEST and PlayerInput.getSeen(player, name) ~= seen)
		binding:Fire(false)
		up = false
	end)
end

function PressLatch.start()
	local player = Players.LocalPlayer
	local context = player:WaitForChild(PlayerInput.CONTEXT_NAME)
	attach(player, context, PlayerInput.ANCHOR_ACTION)
	attach(player, context, PlayerInput.RECOVER_ACTION)
end

return PressLatch
