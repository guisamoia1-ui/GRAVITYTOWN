--!strict
-- Latch: which ring an avatar really hangs on, said by the server alone.
--
-- GT_State on an avatar is also written ahead of time by the client that plays it. The hand may move on that guess; the
-- cable and the sound of the Gravity Lock Harness may not. So the server repeats what it knows on the player itself, where
-- no prediction writes: LatchedTo is the id of the ring, or nothing. It decides nothing; PlayerTraversal does.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Latch = {}

local ATTRIBUTE = "LatchedTo"

function Latch.of(player: Player): string?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or root:GetAttribute("GT_State") ~= "ANCHORED" then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health <= 0 then
		return nil -- the state of the dead is never written again
	end
	local id = root:GetAttribute("GT_AnchorId")
	return if type(id) == "string" and id ~= "" then id else nil
end

function Latch.start()
	RunService.Heartbeat:Connect(function()
		for _, player in Players:GetPlayers() do
			local id = Latch.of(player)
			if player:GetAttribute(ATTRIBUTE) ~= id then
				player:SetAttribute(ATTRIBUTE, id)
			end
		end
	end)
end

return Latch
