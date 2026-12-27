--!strict
-- Crowd: couriers walk through each other. A counter, a door or a stair works when somebody already stands in it, nobody
-- arrives on top of somebody else, and nobody can hold a street shut or push a courier off it.
-- Everything else is solid to them as before: they only leave each other out.

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

local GROUP = "Couriers"

local Crowd = {}

local function join(part: Instance)
	if part:IsA("BasePart") then
		part.CollisionGroup = GROUP
	end
end

local function onCharacter(character: Model)
	character.DescendantAdded:Connect(join) -- clothes and rigs arrive later
	for _, part in character:GetDescendants() do
		join(part)
	end
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter(player.Character)
	end
end

function Crowd.start()
	PhysicsService:RegisterCollisionGroup(GROUP)
	PhysicsService:CollisionGroupSetCollidable(GROUP, GROUP, false)
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
end

return Crowd
