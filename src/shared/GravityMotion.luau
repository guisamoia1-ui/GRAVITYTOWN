--!strict
-- GravityMotion: pure motion arithmetic shared by avatars and loose bodies.
--
-- Workspace.Gravity is never changed. Each affected assembly gets ONE impulse per simulation step, computed
-- from its current speed. No force object is left behind, so nothing can accumulate or need cleanup.

local GravityConfig = require(script.Parent.GravityConfig)

export type Pull = "DOWN" | "UP"

local GravityMotion = {}

GravityMotion.AIR_CONTROL_ATTRIBUTE = "GT_AirControl" -- on the HumanoidRootPart, written only by the server
GravityMotion.MAX_AIR_CONTROL = 1.5

-- 0 at the flip, 1 once the new pull is at full strength.
function GravityMotion.ramp(elapsed: number, rampSeconds: number): number
	if rampSeconds <= 0 then
		return 1
	end
	return math.clamp(elapsed / rampSeconds, 0, 1)
end

-- The vertical speed the assembly should have after this step.
function GravityMotion.nextVerticalSpeed(
	current: number,
	pull: Pull,
	ramp: number,
	deltaTime: number,
	engineGravity: number,
	config: GravityConfig.MotionConfig
): number
	if pull == "UP" then
		if current > config.RiseSpeedCap then
			return math.max(config.RiseSpeedCap, current - config.BrakeAcceleration * deltaTime)
		end
		return math.min(config.RiseSpeedCap, current + config.RiseAcceleration * ramp * deltaTime)
	end
	if current < -config.FallSpeedCap then
		return math.min(-config.FallSpeedCap, current + config.BrakeAcceleration * deltaTime)
	end
	return math.max(-config.FallSpeedCap, current - engineGravity * ramp * deltaTime)
end

-- Air acceleration with an equipment bonus. `control` is a multiplier the server put on the avatar; anything else, or
-- anything out of range, counts as no bonus or the largest allowed one.
function GravityMotion.airAcceleration(base: number, control: any): number
	if type(control) ~= "number" or control ~= control then
		return base
	end
	return base * math.clamp(control, 1, GravityMotion.MAX_AIR_CONTROL)
end

-- Moves a horizontal velocity towards `wanted` by at most `maxChange`.
function GravityMotion.approach(current: Vector3, wanted: Vector3, maxChange: number): Vector3
	local difference = wanted - current
	if difference.Magnitude <= maxChange then
		return wanted
	end
	return current + difference.Unit * maxChange
end

-- The upward impulse that turns `current` into `target` while the engine applies its own gravity.
function GravityMotion.verticalImpulse(
	mass: number,
	current: number,
	target: number,
	deltaTime: number,
	engineGravity: number
): number
	return mass * (target - current + engineGravity * deltaTime)
end

-- The velocity that moves an anchored avatar to its hold point and keeps it there. Speed is capped, so
-- grabbing an anchor is a pull and never a teleport.
function GravityMotion.holdVelocity(
	position: Vector3,
	holdPoint: Vector3,
	deltaTime: number,
	engineGravity: number,
	config: GravityConfig.AnchorConfig
): Vector3
	local velocity = (holdPoint - position) * config.PullGain
	if velocity.Magnitude > config.PullSpeedCap then
		velocity = velocity.Unit * config.PullSpeedCap
	end
	-- Gravity acts during the step: half of it is compensated up front, so the average drift is zero.
	return velocity + Vector3.new(0, engineGravity * deltaTime * 0.5, 0)
end

return GravityMotion
