--!strict
-- GroundRun: how fast an avatar runs on a floor. Pure.
--
-- The run is remembered as one horizontal velocity, the same one the air steering continues from (TraversalState.AirVelocity),
-- so a take-off, a landing and a vault keep their momentum. It moves towards the stick by a limited acceleration. Above the
-- running speed it only grows slowly, and only while the run goes on in about the same direction: whoever runs straight for a
-- moment sprints, without a key, and a sharp corner, a wall or a pause ends it. That is all there is: no timer, no stamina
-- and nothing more to replicate.

local GravityConfig = require(script.Parent.GravityConfig)
local GravityMotion = require(script.Parent.GravityMotion)

local GroundRun = {}

local IDLE_STICK = 0.05
local SPRINT_MARGIN = 0.5 -- studs/s: at the running speed, but for rounding
local MAX_WALK_SPEED = 60 -- what the Humanoid may be told at the most, when a stick is suddenly let go halfway

-- What a cargo leaves of the speed: all of it, or less under a heavy one. `control` is GearStats.CargoControl.
function GroundRun.loadShare(control: number, run: GravityConfig.RunConfig): number
	return 1 - (1 - control) * run.LoadShare
end

-- The velocity to remember after this step. `remembered` is the one before it, `actual` what the avatar really does,
-- `stick` the Humanoid's MoveDirection.
function GroundRun.step(remembered: Vector3, actual: Vector3, stick: Vector3, control: number, deltaTime: number, run: GravityConfig.RunConfig): Vector3
	local flat = Vector3.new(1, 0, 1)
	local current, push = remembered * flat, stick * flat
	local limit = (actual * flat).Magnitude + run.ResyncSpeed
	if current.Magnitude > limit then
		current = current.Unit * limit
	end
	if push.Magnitude < IDLE_STICK then
		return GravityMotion.approach(current, Vector3.zero, run.Braking * deltaTime)
	end
	local direction, share = push.Unit, GroundRun.loadShare(control, run)
	local top = run.Speed * share
	local goal, change = top, if current:Dot(direction) < 0 then run.Braking else run.Acceleration
	if push.Magnitude < run.FullStick then
		goal = top * push.Magnitude / run.FullStick
	else
		local speed = current.Magnitude
		if speed > top - SPRINT_MARGIN and current:Dot(direction) > speed * math.cos(math.rad(run.StraightDegrees)) then
			local growth = (run.SprintSpeed - run.Speed) * share / run.SprintSeconds
			goal = math.min(run.SprintSpeed * share, math.max(speed, top) + growth * deltaTime)
		end
	end
	return GravityMotion.approach(current, direction * goal, change * control * control * deltaTime)
end

-- What the Humanoid is told: it walks at WalkSpeed times the share of the stick, and always towards the stick. Whoever turns
-- back therefore has to lose the old speed first; up to a right angle the speed goes round the corner.
function GroundRun.walkSpeed(velocity: Vector3, stick: Vector3, run: GravityConfig.RunConfig): number
	local push = stick * Vector3.new(1, 0, 1)
	if push.Magnitude < IDLE_STICK then
		return run.Speed
	elseif velocity.Magnitude < 1e-3 then
		return 0
	end
	local round = math.clamp(1 + velocity.Unit:Dot(push.Unit), 0, 1)
	return math.min(MAX_WALK_SPEED, velocity.Magnitude * round / math.min(push.Magnitude, 1))
end

-- 0 at the running speed or below, 1 at a full sprint. For the displays.
function GroundRun.sprintShare(speed: number, control: number, run: GravityConfig.RunConfig): number
	local share = GroundRun.loadShare(control, run)
	return math.clamp((speed - run.Speed * share) / ((run.SprintSpeed - run.Speed) * share), 0, 1)
end

return GroundRun
