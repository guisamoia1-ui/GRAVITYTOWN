--!strict
-- RunCycle: the legs, arms and shoulders of a runner, drawn from the ground that has been covered. Pure.
--
-- One whole cycle is two steps. Its phase grows with the distance and not with time, and while a foot is down it moves back
-- under the body exactly as fast as the body moves over it: a foot never slides, at any speed. In between it swings through
-- behind, folds, and reaches out for the next step. The two bones of a leg follow the foot.
--
-- Angles are radians, seen from the front of the body: positive swings a limb forward, a negative knee folds the shin back.

export type Leg = { thigh: number, knee: number, ankle: number }
export type Arm = { pitch: number, spread: number, elbow: number }
export type Cycle = {
	left: Leg,
	right: Leg,
	leftArm: Arm,
	rightArm: Arm,
	drop: number, -- studs the hips are lower than those of somebody who stands
	hips: number, -- turn about the upright axis, positive to the left
	chest: number, -- on top of the hips
}

local RunCycle = {}

RunCycle.THIGH, RunCycle.SHIN = 0.95, 1.05 -- studs; the shin with the foot
RunCycle.LEG = RunCycle.THIGH + RunCycle.SHIN
local REACH = 0.98 -- studs before and behind the hips at which a foot of a runner comes down and leaves
local SHORT, LONG = 2.6, 6.8 -- studs of one step, walking pace and full sprint
local LOW, BOUNCE = 0.27, 0.1 -- studs
local KICK = 1.16 -- studs a heel comes up behind
local OVERSWING = 0.55 -- how much of the backward speed a foot keeps as it leaves the floor
local TAU = 2 * math.pi

-- Studs between one foot coming down and the other one.
function RunCycle.stepLength(speed: number): number
	return math.clamp(1.9 + 0.175 * speed, SHORT, LONG)
end

-- How large the movements are: 1 for a run.
local function sizeOf(speed: number): number
	return math.clamp(speed / 20, 0.35, 1.1)
end

-- Studs before and behind the hips at which a foot comes down and leaves. Somebody slow stands taller, so the leg reaches less far.
function RunCycle.span(speed: number): number
	return REACH * math.min(sizeOf(speed), 1) ^ 0.6
end

-- The part of a cycle that a foot is down.
function RunCycle.contact(speed: number): number
	return RunCycle.span(speed) / RunCycle.stepLength(speed)
end

-- The phase after covering `distance` more. One cycle is 1.
function RunCycle.advance(phase: number, distance: number, speed: number): number
	return (phase + distance / (2 * RunCycle.stepLength(speed))) % 1
end

-- Which foot came down between two phases: 1 the right one (at 0), -1 the left one (at 0.5), or nil.
function RunCycle.footfall(before: number, after: number): number?
	if after < before then
		return 1
	end
	return if before < 0.5 and after >= 0.5 then -1 else nil
end

-- Where a foot is at `phase` of its own cycle (0: it comes down): studs ahead of the hips and above the floor.
function RunCycle.foot(phase: number, speed: number, kick: number): (number, number)
	local reach, down = RunCycle.span(speed), RunCycle.contact(speed)
	if phase < down then
		return reach * (1 - 2 * phase / down), 0
	end
	local swing = 1 - down
	local s = (phase - down) / swing
	local slope = -2 * reach / down * swing * OVERSWING
	local s2, s3 = s * s, s * s * s
	local ahead = (2 * s3 - 3 * s2 + 1) * -reach + (s3 - 2 * s2 + s) * slope + (3 * s2 - 2 * s3) * reach + (s3 - s2) * slope
	return ahead, kick * 6.75 * s * (1 - s) * (1 - s)
end

-- The joints that bring a foot there; `below` is how far under the hips.
function RunCycle.reach(ahead: number, below: number, flat: number): Leg
	local a, b = RunCycle.THIGH, RunCycle.SHIN
	local r = math.clamp(math.sqrt(ahead * ahead + below * below), 0.5, (a + b) * 0.995)
	local way = math.atan2(ahead, below)
	local fold = math.pi - math.acos(math.clamp((a * a + b * b - r * r) / (2 * a * b), -1, 1))
	local lead = math.acos(math.clamp((a * a + r * r - b * b) / (2 * a * r), -1, 1))
	local thigh = way + lead
	return { thigh = thigh, knee = -fold, ankle = math.clamp(-(thigh - fold) * flat, -0.7, 0.7) }
end

-- `drive`: 0 an easy run, 1 a sprint. `loaded`: 1 with something on the back, the hands stay near its straps.
-- `calm`: 1 for less of everything that swings (reduced motion).
function RunCycle.pose(phase: number, speed: number, drive: number, loaded: number, calm: number): Cycle
	local size = sizeOf(speed)
	local kick = KICK * size * (1 + 0.12 * drive)
	local down = RunCycle.contact(speed)
	local drop = LOW * math.min(size, 1) + BOUNCE * size * (1 - 0.7 * calm) * math.cos(2 * TAU * (phase - down / 2))
	local function leg(own: number): Leg
		local ahead, up = RunCycle.foot(own, speed, kick)
		return RunCycle.reach(ahead, RunCycle.LEG - drop - up, if own < down then 1 else 0.35)
	end
	-- 1 when the right foot is out in front, -1 when the left one is.
	local swing = math.cos(TAU * (phase + 0.06))
	local wide = math.rad(46 + 14 * drive) * size * (1 - 0.55 * loaded) * (1 - 0.4 * calm)
	local bent = math.rad(58 + 16 * drive) * math.min(size, 1)
	local function arm(forward: number): Arm
		return {
			pitch = math.rad(-5) + wide * forward + loaded * math.rad(22),
			spread = math.rad(13 + 5 * drive) * size * (1 - 0.4 * loaded),
			elbow = bent + math.rad(16) * math.max(forward, -0.4) * size + loaded * math.rad(12),
		}
	end
	local twist = size * (1 - 0.35 * loaded) * (1 - 0.6 * calm)
	return {
		right = leg(phase % 1),
		left = leg((phase + 0.5) % 1),
		rightArm = arm(-swing),
		leftArm = arm(swing),
		drop = drop,
		hips = math.rad(8) * swing * twist,
		chest = -math.rad(8 + 13 + 3 * drive) * swing * twist,
	}
end

return RunCycle
