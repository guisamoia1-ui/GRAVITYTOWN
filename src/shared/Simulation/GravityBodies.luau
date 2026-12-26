--!strict
-- GravityBodies: loose props that follow the gravity phase. Only parts tagged GravityBody and not anchored are
-- touched; buildings are anchored and never tagged. One loop handles every body.

local RunService = game:GetService("RunService")

local GravityClock = require(script.Parent.Parent.GravityClock)
local GravityConfig = require(script.Parent.Parent.GravityConfig)
local GravityMotion = require(script.Parent.Parent.GravityMotion)
local WorldRegistry = require(script.Parent.Parent.WorldRegistry)
local ZoneRules = require(script.Parent.Parent.ZoneRules)

local MOTION = GravityConfig.Motion

local GravityBodies = {}

GravityBodies.HOME_ATTRIBUTE = "GT_Home"

function GravityBodies.step(clock: GravityClock.Resolved, deltaTime: number)
	local ramp = GravityMotion.ramp(clock.elapsed, MOTION.TransitionRampSeconds)
	local zones = WorldRegistry.getStableZones()

	for _, body in WorldRegistry.getBodies() do
		if body.Anchored or RunService:GetPredictionStatus(body) == Enum.PredictionStatus.None then
			continue
		end

		local home = body:GetAttribute(GravityBodies.HOME_ATTRIBUTE)
		if typeof(home) == "CFrame" and ZoneRules.outOfBounds(body.Position, GravityConfig.Bounds) then
			body.CFrame = home
			body.AssemblyLinearVelocity = Vector3.zero
			body.AssemblyAngularVelocity = Vector3.zero
			continue
		end

		local speed = body.AssemblyLinearVelocity.Y
		local pulledUp = clock.phase == "UP" and not ZoneRules.containsAny(zones, body.Position)
		-- In DOWN the engine's gravity is already right: correct only the fade-in and the speed cap. This also
		-- lets resting bodies sleep.
		if not pulledUp and ramp >= 1 and speed > -MOTION.FallSpeedCap then
			continue
		end
		local target = GravityMotion.nextVerticalSpeed(
			speed,
			if pulledUp then "UP" else "DOWN",
			ramp,
			deltaTime,
			workspace.Gravity,
			MOTION
		)
		local impulse =
			GravityMotion.verticalImpulse(body.AssemblyMass, speed, target, deltaTime, workspace.Gravity)
		body:ApplyImpulse(Vector3.new(0, impulse, 0))
	end
end

return GravityBodies
