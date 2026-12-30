--!strict
-- Footsteps: one sound for every step that Stride draws, by what the foot comes down on. The floors of the wards say it in
-- an attribute (Walk: WOOD, METAL, GRASS; nothing means stone), the rock in its material. No floor, no sound.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HookWorld = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Simulation"):WaitForChild("HookWorld"))
local SoundBook = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("SoundBook"))
local Audio = require(script.Parent.Audio)
local Quality = require(script.Parent.Quality)

local DOWN = Vector3.new(0, -5.2, 0)
local OTHERS_FROM, OTHERS_LOW = 34, 14 -- studs from the camera

local Footsteps = {}

-- The cue for the floor under a place, or nil over nothing.
function Footsteps.under(place: Vector3): string?
	local hit = workspace:Raycast(place, DOWN, HookWorld.withoutAvatars())
	if hit == nil then
		return nil
	end
	local walk = hit.Instance:GetAttribute("Walk")
	return SoundBook.footOn(if type(walk) == "string" then walk else nil, if hit.Instance:IsA("Terrain") then hit.Material else nil)
end

local function near(root: BasePart): boolean
	local camera = workspace.CurrentCamera
	local reach = if Quality.getLevel() == "LOW" then OTHERS_LOW else OTHERS_FROM
	return camera ~= nil and (camera.CFrame.Position - root.Position).Magnitude < reach
end

function Footsteps.step(root: BasePart, isSelf: boolean, sprint: number)
	if not isSelf and not near(root) then
		return
	end
	local cue = Footsteps.under(root.Position)
	if cue then
		Audio.at(cue, root.Position - Vector3.new(0, 2.8, 0), isSelf, 0.62 + 0.38 * sprint)
	end
end

-- `depth`: 0.9 is where an ordinary jump ends; past that it was a fall.
function Footsteps.land(root: BasePart, isSelf: boolean, depth: number)
	if not isSelf and not near(root) then
		return
	end
	local place = root.Position - Vector3.new(0, 2.8, 0)
	Audio.at(if depth > 0.95 then "LAND_HARD" else "LAND_SOFT", place, isSelf, 0.6 + 0.4 * math.clamp(depth, 0, 1))
	local cue = Footsteps.under(root.Position)
	if cue and cue ~= "FOOT_STONE" then
		Audio.at(cue, place, isSelf, 0.8)
	end
end

return Footsteps
