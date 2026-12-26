--!strict
-- UptownLife: small signs that somebody lives here. Steam leaves the chimneys and Mara's coffee machine, and it obeys
-- the city's gravity: it always climbs away from the ground that is "down" right now, so it rises in DOWN and sinks in
-- UP. Decoration only: it reads the same clock as the HUD and changes nothing.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))

local TAG = "UptownVent"
local CHECK_SECONDS = 0.5
local LIFT = { DOWN = Vector3.new(0.5, 1.2, 0.2), UP = Vector3.new(0.5, -3.2, 0.2) }

local UptownLife = {}

local emitters: { [Instance]: ParticleEmitter } = {}

local function addSteam(vent: Instance)
	if not vent:IsA("BasePart") or emitters[vent] then
		return
	end
	local scale = vent:GetAttribute("Scale")
	local size = if type(scale) == "number" then scale else 1
	local steam = Instance.new("ParticleEmitter")
	steam.Name = "Steam"
	steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	steam.Color = ColorSequence.new(Color3.fromRGB(244, 226, 208))
	steam.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * size), NumberSequenceKeypoint.new(1, 4.5 * size) })
	steam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, 0.72),
		NumberSequenceKeypoint.new(1, 1),
	})
	steam.Lifetime = NumberRange.new(3.5 * math.sqrt(size), 5 * math.sqrt(size))
	steam.Speed = NumberRange.new(1.6 * size, 2.4 * size)
	steam.SpreadAngle = Vector2.new(10, 10)
	steam.Rotation = NumberRange.new(0, 360)
	steam.RotSpeed = NumberRange.new(-12, 12)
	steam.Rate = 3
	steam.LightInfluence = 0.8
	steam.Acceleration = LIFT.DOWN * size
	steam.Parent = vent
	emitters[vent] = steam
end

function UptownLife.start()
	CollectionService:GetInstanceAddedSignal(TAG):Connect(addSteam)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(vent)
		emitters[vent] = nil
	end)
	for _, vent in CollectionService:GetTagged(TAG) do
		addSteam(vent)
	end
	task.spawn(function()
		while true do
			local clock = GravityState.resolve(DisplayClock.now())
			local lift = if clock and clock.phase == "UP" then LIFT.UP else LIFT.DOWN
			for vent, steam in emitters do
				local scale = vent:GetAttribute("Scale")
				steam.Acceleration = lift * (if type(scale) == "number" then scale else 1)
			end
			task.wait(CHECK_SECONDS)
		end
	end)
end

return UptownLife
