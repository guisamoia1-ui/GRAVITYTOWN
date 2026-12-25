--!strict
-- LocalAvatar: read-only view of the local avatar for the displays. Looked up fresh every time, so a respawn
-- can never leave a display attached to the old character.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local TraversalState = require(GravityLab.Simulation.TraversalState)

local LocalAvatar = {}

function LocalAvatar.getRoot(): BasePart?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function LocalAvatar.getState(): TraversalState.State?
	local root = LocalAvatar.getRoot()
	return if root then TraversalState.read(root) else nil
end

return LocalAvatar
