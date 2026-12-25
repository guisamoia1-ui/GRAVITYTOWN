--!strict
-- PropService: one-time setup of the loose test props. Records where each one returns to after leaving the
-- world, and ties the ones that have a TetherLength.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab.GravityConfig)

local PropService = {}

local function tether(body: BasePart, length: number)
	local floor = workspace:Raycast(body.Position, Vector3.new(0, -20, 0), RaycastParams.new())
	if floor == nil or not floor.Instance.Anchored then
		warn(`[GravityLab] {body.Name} has a TetherLength but no fixed floor under it`)
		return
	end
	local base = Instance.new("Attachment")
	base.Name = "TetherBase"
	base.Parent = floor.Instance
	base.WorldPosition = floor.Position

	local top = Instance.new("Attachment")
	top.Name = "TetherTop"
	top.Position = Vector3.new(0, -body.Size.Y / 2, 0)
	top.Parent = body

	local rope = Instance.new("RopeConstraint")
	rope.Name = "Tether"
	rope.Attachment0 = base
	rope.Attachment1 = top
	rope.Length = length
	rope.Visible = true
	rope.Thickness = 0.2
	rope.Parent = body
end

local function setUp(instance: Instance)
	if not instance:IsA("BasePart") or instance.Anchored or instance:GetAttribute("GT_Home") ~= nil then
		return
	end
	instance:SetAttribute("GT_Home", instance.CFrame)
	local length = instance:GetAttribute("TetherLength")
	if type(length) == "number" and length > 0 then
		tether(instance, length)
	end
end

function PropService.start()
	CollectionService:GetInstanceAddedSignal(GravityConfig.Tags.Body):Connect(setUp)
	for _, body in CollectionService:GetTagged(GravityConfig.Tags.Body) do
		setUp(body)
	end
end

return PropService
