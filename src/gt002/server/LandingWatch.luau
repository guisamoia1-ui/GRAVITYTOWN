--!strict
-- LandingWatch: how hard an avatar came down, as the server saw it. Only for couriers with a fragile cargo.
--
-- A landing is the step in which the server's own simulation puts an avatar from the air onto a floor, with the speed it
-- had just before, against that floor. No Touched event and nothing a client says takes part in it, so brushing past a
-- wall, the turn of gravity by itself, a ring, a net and the pads of Back to Safety can never hurt a cargo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local WorldRegistry = require(GravityLab.WorldRegistry)
local ZoneRules = require(GravityLab.ZoneRules)

export type Watch = { inAir: boolean, speeds: { number } } -- downwards, of the last steps in the air

local MEMORY = 4 -- steps; the avatar's own legs begin to brake a moment before it stands
local REACH = 8 -- studs below the middle of an avatar

local LandingWatch = {}

function LandingWatch.new(): Watch
	return { inAir = false, speeds = {} }
end

-- What nobody gets hurt on: every net of the city, and the pads where Back to Safety puts people down.
function LandingWatch.isSoft(floor: Instance, position: Vector3): boolean
	local holder = floor.Parent
	if floor.Name == "NET" or string.find(floor.Name, "Net$") or (holder and string.find(holder.Name, "Net$")) then
		return true
	end
	for _, checkpoint in WorldRegistry.getCheckpointsNear(position) do
		if ZoneRules.contains(checkpoint.zone, position) then
			return true
		end
	end
	return false
end

-- Call it once a frame. Returns the speed of a landing in the frame it happened, or nil.
function LandingWatch.step(watch: Watch, root: BasePart): number?
	local state = root:GetAttribute("GT_State")
	if state == "FREE" then
		watch.inAir = true
		table.insert(watch.speeds, math.max(0, -root.AssemblyLinearVelocity.Y))
		if #watch.speeds > MEMORY then
			table.remove(watch.speeds, 1)
		end
		return nil
	end
	local landed = state == "GROUNDED" and watch.inAir
	local fastest = 0
	for _, speed in watch.speeds do
		fastest = math.max(fastest, speed)
	end
	watch.inAir = false
	table.clear(watch.speeds)
	if not landed then
		return nil
	end
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = characters
	params.RespectCanCollide = true
	local floor = workspace:Raycast(root.Position, Vector3.new(0, -REACH, 0), params)
	if floor == nil or LandingWatch.isSoft(floor.Instance, root.Position) then
		return nil
	end
	return fastest + floor.Instance.AssemblyLinearVelocity.Y
end

return LandingWatch
