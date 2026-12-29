--!strict
-- Crowd: couriers walk through each other. A counter, a door or a stair works when somebody already stands in it, nobody
-- arrives on top of somebody else, and nobody can hold a street shut or push a courier off it.
-- Everything else is solid to them as before: they only leave each other out.
--
-- And the borders of the neutral ground: a part tagged SideBorder is solid for couriers who are not of its Side, and air
-- for everybody and everything else. Each side has its own group of parts, so the engine itself keeps them apart, on the
-- server and in the prediction of every client alike. Whoever gets past one by some fault is outside the world there and
-- is brought back (WorldRegistry.setLimits).

local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Regions = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Regions"))

local GROUP = "Couriers" -- of a courier without a side: no border is open to them
local BORDER = "Border"
local TAG = "SideBorder"

local Crowd = {}

-- The group of the avatars of a side. Pure.
function Crowd.groupOf(side: any): string
	return if Regions.isFaction(side) then GROUP .. side else GROUP
end

local function onCharacter(player: Player, character: Model)
	local function join(part: Instance)
		if part:IsA("BasePart") then
			part.CollisionGroup = Crowd.groupOf(player:GetAttribute("Side"))
		end
	end
	character.DescendantAdded:Connect(join) -- clothes and rigs arrive later
	for _, part in character:GetDescendants() do
		join(part)
	end
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		onCharacter(player, player.Character)
	end
end

local function onBorder(part: Instance)
	local side = part:GetAttribute("Side")
	assert(part:IsA("BasePart") and Regions.isFaction(side), `{part:GetFullName()} is a border of no side`)
	part.CollisionGroup = BORDER .. side
end

function Crowd.start()
	local couriers = { GROUP }
	for _, side in Regions.Order do
		table.insert(couriers, GROUP .. side)
	end
	for _, name in couriers do
		PhysicsService:RegisterCollisionGroup(name)
	end
	for i, name in couriers do
		for j = i, #couriers do
			PhysicsService:CollisionGroupSetCollidable(name, couriers[j], false)
		end
	end
	for _, side in Regions.Order do
		local border = BORDER .. side
		PhysicsService:RegisterCollisionGroup(border)
		PhysicsService:CollisionGroupSetCollidable(border, "Default", false)
		PhysicsService:CollisionGroupSetCollidable(border, GROUP .. side, false)
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(onBorder)
	for _, part in CollectionService:GetTagged(TAG) do
		onBorder(part)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
end

return Crowd
