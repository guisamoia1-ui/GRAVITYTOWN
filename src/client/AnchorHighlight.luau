--!strict
-- AnchorHighlight: shows which anchor a press would grab. It asks the same rule the simulation uses, so the
-- outline never promises an anchor that the server would refuse.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GearStats = require(GravityLab.GearStats)
local PlayerTraversal = require(GravityLab.Simulation.PlayerTraversal)
local WorldRegistry = require(GravityLab.WorldRegistry)
local LocalAvatar = require(script.Parent.LocalAvatar)

local INTERVAL = 0.1

local AnchorHighlight = {}

local currentId: string? = nil

function AnchorHighlight.getTargetId(): string?
	return currentId
end

function AnchorHighlight.start()
	local highlight = Instance.new("Highlight")
	highlight.Name = "AnchorHighlight"
	highlight.FillTransparency = 0.88 -- the ring itself has to stay a ring of brass; the outline says that it is in reach
	highlight.OutlineTransparency = 0.15
	highlight.OutlineColor = Color3.fromRGB(255, 226, 150)
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Enabled = false
	highlight.Parent = script

	local elapsed = 0
	RunService.PreRender:Connect(function(deltaTime)
		elapsed += deltaTime
		if elapsed < INTERVAL then
			return
		end
		elapsed = 0

		local root = LocalAvatar.getRoot()
		local state = LocalAvatar.getState()
		local part: BasePart? = nil
		currentId = nil
		if root and state then
			if state.State == "ANCHORED" then
				local anchor = WorldRegistry.getAnchor(state.AnchorId)
				part = if anchor then anchor.part else nil
				highlight.FillColor = Color3.fromRGB(120, 230, 140)
				highlight.OutlineColor = Color3.fromRGB(150, 226, 178)
			elseif state.State ~= "RECOVERING" then
				local anchor = PlayerTraversal.findAnchor(root.Position, GearStats.read(root).AnchorRange)
				if anchor then
					part = anchor.part
					currentId = anchor.id
				end
				highlight.FillColor = Color3.fromRGB(255, 200, 90)
				highlight.OutlineColor = Color3.fromRGB(255, 226, 150)
			end
		end
		highlight.Adornee = part
		highlight.Enabled = part ~= nil
	end)
end

return AnchorHighlight
