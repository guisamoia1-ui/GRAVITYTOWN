--!strict
-- Arrival: gives every player their avatar, on their own side of the city. The engine does not do it by itself in the town
-- (Players.CharacterAutoLoads is off), because where a courier starts depends on the profile, and a new courier has to
-- choose a side first. It decides nothing: CourierService says which side.
--
-- The side is also written on the player (attribute Side), for every display and for the server's ArtShelf. Only the server
-- writes it; what a client writes there reaches nobody.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab").WorldRegistry)
local Regions = require(ReplicatedStorage:WaitForChild("GravityTown").Regions)

local Arrival = {}

type Place = { region: string, life: number } -- `life` counts the avatars, so that the end of an old one starts nothing new
local places: { [Player]: Place } = {}

local function padOf(region: string): BasePart?
	local checkpoint = WorldRegistry.resolveCheckpoint(Regions.List[region].checkpoint)
	return if checkpoint then checkpoint.part else nil
end

local function load(player: Player)
	local place = places[player]
	if place == nil or player.Parent ~= Players then
		return
	end
	place.life += 1
	local pad = padOf(place.region)
	player.RespawnLocation = if pad and pad:IsA("SpawnLocation") then pad else nil
	local ok, message = pcall(function()
		player:LoadCharacterAsync()
	end)
	if not ok then
		warn(`[Arrival] an avatar did not load: {message}`)
	end
end

local function onCharacter(player: Player, character: Model)
	local place = places[player]
	if place == nil then
		return
	end
	local life = place.life
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if places[player] ~= place or place.life ~= life then
		return
	end
	if root then
		-- Back to Safety before the first step on a pad still leads home.
		root:SetAttribute("GT_CheckpointId", Regions.List[place.region].checkpoint)
	end
	local ended = false
	local function again()
		if ended then
			return
		end
		ended = true
		task.wait(Players.RespawnTime)
		if places[player] == place and place.life == life and (player.Character == nil or player.Character == character) then
			load(player)
		end
	end
	if humanoid then
		humanoid.Died:Once(again)
	end
	character.AncestryChanged:Connect(function() -- an avatar that fell out of the world does not always die first
		if not character:IsDescendantOf(workspace) then
			again()
		end
	end)
end

-- Gives this player a first avatar on their side of the city. A second call changes nothing: a side is for good.
function Arrival.enter(player: Player, region: string)
	if places[player] then
		return
	end
	places[player] = { region = region, life = 0 }
	player:SetAttribute("Side", region)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	task.spawn(load, player)
end

-- The side a player is on and where they start, or nil before that is known.
function Arrival.regionOf(player: Player): string?
	local place = places[player]
	return if place then place.region else nil
end

function Arrival.startOf(player: Player): Vector3?
	local place = places[player]
	local pad = if place then padOf(place.region) else nil
	return if pad then pad.Position else nil
end

function Arrival.forget(player: Player)
	places[player] = nil
end

return Arrival
