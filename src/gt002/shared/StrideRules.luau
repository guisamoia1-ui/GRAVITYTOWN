--!strict
-- StrideRules: how a body carries itself while it runs, flies, vaults and lands. Pure: from what the avatar does to a few
-- angles; Stride puts them on the joints of the avatar, on each client's own screen only.
--
-- Angles are radians. Turning a limb by a positive angle about X swings it forward; a negative one leans a body forward.

export type Motion = {
	velocity: Vector3, -- seen from the avatar: -Z is ahead of it, X to its right
	pull: Vector3, -- its change, studs/s^2, seen the same way
	sprint: number, -- 0 to 1
	flying: number, -- 0 to 1, how much it is in free flight
	vaulting: number, -- 0 to 1
	dip: number, -- studs the body is lower after a landing
	giving: number, -- 0 to 1, how far the hands are held out
	loaded: number, -- 0 to 1, a cargo on the back: the hands go to the straps
}
export type Pose = {
	pitch: number, -- of the whole body
	roll: number,
	chest: number, -- of the upper body, on top of the first
	drop: number, -- studs
	knees: number, -- how far the knees are bent for it
	armPitch: number,
	armSpread: number,
	elbow: number,
	tuck: number, -- both legs pulled up in front
	trail: number, -- both legs swept back
	stance: number, -- what the legs take back of the pitch: a runner leans over feet that stay under them
	stanceRoll: number,
	calm: number, -- how much of the arm swing of the animation is taken away
}

local StrideRules = {}

StrideRules.MAX_LEAN = math.rad(15)
StrideRules.MAX_ROLL = math.rad(9)
StrideRules.MAX_DIP = 0.55
StrideRules.STEP_STUDS = 4.8 -- between two footfalls of a run

local LEAN_OF_PULL = math.rad(7) / 60 -- for each stud/s^2
local ROLL_OF_PULL = math.rad(9) / 70
local SPRINT_LEAN = math.rad(8)
local THIGH = 0.95 -- studs, about as long as the shin
local SOFT, HARD = 12, 55 -- studs/s of a landing that is not felt, and of one that bends the knees all the way

function StrideRules.pose(motion: Motion): Pose
	local ground = 1 - math.max(motion.flying, motion.vaulting)
	local ahead, aside = -motion.velocity.Z, motion.velocity.X
	local lean = motion.sprint * SPRINT_LEAN + math.clamp(-motion.pull.Z * LEAN_OF_PULL, -SPRINT_LEAN, SPRINT_LEAN)
	local pitch = -math.clamp(lean, -StrideRules.MAX_LEAN * 0.6, StrideRules.MAX_LEAN) * ground
	local roll = -math.clamp(motion.pull.X * ROLL_OF_PULL, -StrideRules.MAX_ROLL, StrideRules.MAX_ROLL) * ground
	local glide = math.clamp(ahead / 24, -0.5, 1)
	local stance, stanceRoll = -pitch, -roll
	pitch -= motion.flying * glide * math.rad(24) + motion.vaulting * math.rad(12)
	roll -= motion.flying * math.clamp(aside / 24, -1, 1) * math.rad(12) + motion.vaulting * math.rad(10)
	local drop = math.clamp(motion.dip, 0, StrideRules.MAX_DIP)
	return {
		pitch = pitch,
		roll = roll,
		chest = pitch * 0.45 - drop * math.rad(22) - motion.giving * math.rad(6),
		drop = drop,
		knees = math.acos(math.clamp(1 - drop / (2 * THIGH), -1, 1)),
		armPitch = motion.giving * math.rad(78) + motion.vaulting * math.rad(35) + motion.loaded * (1 - motion.giving) * ground * math.rad(20),
		armSpread = motion.flying * math.rad(26) * (1 - motion.giving),
		elbow = motion.giving * math.rad(12) + motion.loaded * (1 - motion.giving) * ground * math.rad(62),
		tuck = motion.vaulting * math.rad(62),
		trail = motion.flying * math.max(0, glide) * math.rad(20),
		stance = stance,
		stanceRoll = stanceRoll,
		calm = math.clamp(math.max(motion.giving, motion.loaded * 0.6 * ground), 0, 1),
	}
end

-- How far the knees give after a landing at this speed downwards. `heavy` is 1 under a heavy cargo.
function StrideRules.dip(speed: number, heavy: number): number
	return math.clamp((speed - SOFT) / (HARD - SOFT), 0, 1) * StrideRules.MAX_DIP * (1 + 0.25 * heavy)
end

-- Degrees added to the field of view: nothing at a run, a little at a sprint or in a fast flight.
function StrideRules.field(speed: number, sprint: number, flying: number): number
	return math.clamp(math.max(sprint, flying * math.clamp((speed - 14) / 40, 0, 1)), 0, 1) * 6
end

-- Whether a foot came down while the avatar went from `before` to `after` studs, and which one: -1 left, 1 right.
function StrideRules.footfall(before: number, after: number): number?
	local step = after // StrideRules.STEP_STUDS
	if step == before // StrideRules.STEP_STUDS then
		return nil
	end
	return if step % 2 == 0 then -1 else 1
end

return StrideRules
