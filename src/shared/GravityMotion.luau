--!strict
-- GravityMotion: pure motion arithmetic shared by avatars and loose bodies.
--
-- Workspace.Gravity is never changed. Each affected assembly gets ONE impulse per simulation step, computed
-- from its current speed. No force object is left behind, so nothing can accumulate or need cleanup.

local GravityConfig = require(script.Parent.GravityConfig)

export type Pull = "DOWN" | "UP"

local GravityMotion = {}

GravityMotion.MAX_AIR_CONTROL = 1.5
GravityMotion.MIN_AIR_CONTROL = 0.8 -- what is lower than this is no equipment of ours and counts as none
GravityMotion.MIN_CARGO_CONTROL = 0.5

-- 0 at the flip, 1 once the new pull is at full strength.
function GravityMotion.ramp(elapsed: number, rampSeconds: number): number
	if rampSeconds <= 0 then
		return 1
	end
	return math.clamp(elapsed / rampSeconds, 0, 1)
end

-- The vertical speed the assembly should have after this step. `riseSpeedCap` is one avatar's own cap in UP (GearStats).
function GravityMotion.nextVerticalSpeed(
	current: number,
	pull: Pull,
	ramp: number,
	deltaTime: number,
	engineGravity: number,
	config: GravityConfig.MotionConfig,
	riseSpeedCap: number?
): number
	if pull == "UP" then
		local cap = riseSpeedCap or config.RiseSpeedCap
		if current > cap then
			return math.max(cap, current - config.BrakeAcceleration * deltaTime)
		end
		return math.min(cap, current + config.RiseAcceleration * ramp * deltaTime)
	end
	if current < -config.FallSpeedCap then
		return math.min(-config.FallSpeedCap, current + config.BrakeAcceleration * deltaTime)
	end
	return math.max(-config.FallSpeedCap, current - engineGravity * ramp * deltaTime)
end

-- Air acceleration with an equipment bonus and a cargo. `control` and `cargo` are multipliers the server put on the
-- avatar; anything else, or anything out of range, counts as none or as the largest allowed one. The cargo comes after the
-- clamp of the bonus: otherwise a strong controller would swallow it. Below 1 is only who switched the stabilizer off.
function GravityMotion.airAcceleration(base: number, control: any, cargo: any): number
	local bonus = if type(control) == "number" and control >= GravityMotion.MIN_AIR_CONTROL then math.min(control, GravityMotion.MAX_AIR_CONTROL) else 1
	local load = if type(cargo) == "number" and cargo == cargo then math.clamp(cargo, GravityMotion.MIN_CARGO_CONTROL, 1) else 1
	return base * bonus * load
end

-- The horizontal velocity the air steering aims at. The stick alone never brings more than `airSpeed`. Whoever took off faster
-- and still pushes the same way keeps that speed and loses `bleed` studs/s each second; without `bleed` it is braked like any
-- other difference.
function GravityMotion.airWanted(current: Vector3, stick: Vector3, airSpeed: number, bleed: number?, deltaTime: number): Vector3
	local wanted = stick * airSpeed
	if bleed and stick.Magnitude > 0.5 then
		local ahead = current:Dot(stick.Unit)
		if ahead > wanted.Magnitude then
			return stick.Unit * math.max(wanted.Magnitude, ahead - bleed * deltaTime)
		end
	end
	return wanted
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
