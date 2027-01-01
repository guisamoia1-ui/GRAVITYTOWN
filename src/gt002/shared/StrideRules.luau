--!strict
-- StrideRules: how a body carries itself while it runs, leaps, flies, hangs on a cable, vaults and lands. Pure: from what the
-- avatar does to a few angles; Stride puts them on the joints of the avatar, on each client's own screen only. The steps of a
-- run are in RunCycle.
--
-- Angles are radians. Turning a limb by a positive angle about X swings it forward; a negative one leans a body forward.

export type Motion = {
	velocity: Vector3, -- seen from the avatar: -Z is ahead of it, X to its right
	pull: Vector3, -- its change, studs/s^2, seen the same way
	run: number, -- 0 to 1, how much it is in a run
	sprint: number, -- 0 to 1
	flying: number, -- 0 to 1, how much it is in free flight
	rising: number?, -- 0 to 1, how much the sky carries it: its pose is StrideRules.rise
	leaping: number, -- 0 to 1, a jump or a fall with gravity DOWN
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
-- What differs between left and right in the air: the leg that leads and the one that follows.
export type Leap = { lead: number, leadKnee: number, follow: number, followKnee: number, armPitch: number, armSpread: number, elbow: number }
-- Carried up by gravity: upright, one foot a little behind, and leaning only to where it really goes.
export type Rise = {
	pitch: number, roll: number, chest: number,
	lead: number, leadKnee: number, follow: number, followKnee: number, ankle: number,
	armPitch: number, armSpread: number, elbow: number,
}
-- On a cable: the body turns to it, leans along it, and one arm points where it goes.
export type Hang = { yaw: number, pitch: number, aim: Vector3 }
-- Under the trolley of a SkyLine: both hands on its bar, the legs drawn up in front, the body swinging with the speed.
export type Glide = { yaw: number, pitch: number, roll: number, left: Vector3, right: Vector3, tuck: number }

local StrideRules = {}

StrideRules.MAX_LEAN = math.rad(24)
StrideRules.MAX_ROLL = math.rad(17)
StrideRules.MAX_DIP = 0.55

local LEAN_OF_PULL = math.rad(11) / 80 -- for each stud/s^2
local PULL_LEAN = math.rad(15)
local ROLL_OF_PULL = math.rad(15) / 85
local RUN_LEAN, SPRINT_LEAN = math.rad(11), math.rad(6)
local THIGH = 0.95 -- studs, about as long as the shin
local SOFT, HARD = 12, 55 -- studs/s of a landing that is not felt, and of one that bends the knees all the way
local FLAT = Vector3.new(1, 0, 1)
local SEAT = Vector3.new(0, -1, 0) -- where the body turns, from the middle of the avatar
local SHOULDER = Vector2.new(1.1, 1.85) -- from there
local GRIP_WIDE = 0.68

function StrideRules.pose(motion: Motion): Pose
	local ground = 1 - math.max(motion.flying, motion.vaulting, motion.leaping * 0.6, motion.rising or 0)
	local ahead, aside = -motion.velocity.Z, motion.velocity.X
	local lean = motion.run * RUN_LEAN + motion.sprint * SPRINT_LEAN + math.clamp(-motion.pull.Z * LEAN_OF_PULL, -PULL_LEAN, PULL_LEAN)
	local pitch = -math.clamp(lean, -StrideRules.MAX_LEAN * 0.6, StrideRules.MAX_LEAN) * ground
	local roll = -math.clamp(motion.pull.X * ROLL_OF_PULL, -StrideRules.MAX_ROLL, StrideRules.MAX_ROLL) * ground
	local glide = math.clamp(ahead / 24, -0.5, 1)
	local stance, stanceRoll = -pitch, -roll * 0.35 -- in a corner the legs lean with the body
	pitch -= motion.flying * glide * math.rad(24) + motion.vaulting * math.rad(12)
	roll -= motion.flying * math.clamp(aside / 24, -1, 1) * math.rad(12) + motion.vaulting * math.rad(10)
	local drop = math.clamp(motion.dip, 0, StrideRules.MAX_DIP)
	return {
		pitch = pitch,
		roll = roll,
		chest = pitch * 0.35 - drop * math.rad(22) - motion.giving * math.rad(6),
		drop = drop,
		knees = math.acos(math.clamp(1 - drop / (2 * THIGH), -1, 1)),
		armPitch = motion.giving * math.rad(78) + motion.vaulting * math.rad(35) + motion.loaded * (1 - motion.giving) * (1 - motion.run) * ground * math.rad(20),
		armSpread = motion.flying * math.rad(26) * (1 - motion.giving),
		elbow = motion.giving * math.rad(12) + motion.loaded * (1 - motion.giving) * (1 - motion.run) * ground * math.rad(62),
		tuck = motion.vaulting * math.rad(62),
		trail = motion.flying * math.max(0, glide) * math.rad(20),
		stance = stance,
		stanceRoll = stanceRoll,
		calm = math.clamp(math.max(motion.giving, motion.loaded * 0.6 * ground), 0, 1),
	}
end

-- A jump with gravity DOWN: up with one knee, over, and both feet out for the floor. `rise` is the speed upwards, `ahead`
-- the one over the ground.
function StrideRules.leap(rise: number, ahead: number): Leap
	local up = math.clamp(rise / 26, -1, 1)
	local climb, fall = math.max(up, 0), math.max(-up, 0)
	local run = math.clamp(ahead / 20, 0, 1)
	return {
		lead = math.rad(34 + 34 * climb * (0.4 + 0.6 * run) - 10 * fall),
		leadKnee = -math.rad(58 + 26 * climb - 30 * fall),
		follow = math.rad(-8 - 26 * run * (1 - fall) + 14 * fall),
		followKnee = -math.rad(30 + 22 * run * (1 - fall)),
		armPitch = math.rad(18 * climb - 12 * fall),
		armSpread = math.rad(24 + 34 * fall),
		elbow = math.rad(38 - 14 * fall),
	}
end

StrideRules.STEER_LEAN, StrideRules.LOOSE_LEAN = math.rad(18), math.rad(27)
StrideRules.RELEASE_SECONDS = 0.45 -- the feet have just left the floor

local function smooth(share: number): number
	local x = math.clamp(share, 0, 1)
	return x * x * (3 - 2 * x)
end

-- `velocity`: seen from the avatar, without what goes along the pull. `since`: seconds since the floor let go. `loose`: 0
-- with the stabilizer, 1 without it or with it switched off. `time`: for the slow breath of a body in the air; 0 stands still.
-- `sink`: studs/s it goes down instead: the same body, the arms a little wider and the knees ready for the floor.
function StrideRules.rise(velocity: Vector3, since: number, loose: number, time: number, sink: number?): Rise
	local down = math.clamp((sink or 0) / 45, 0, 1)
	down = if down > 0 then 0.35 + 0.65 * down else 0
	local flat = velocity * FLAT
	local speed = math.clamp(flat.Magnitude / 20, 0, 1)
	local way = if flat.Magnitude > 0.5 then flat.Unit else Vector3.zero
	local lean = speed * (StrideRules.STEER_LEAN + (StrideRules.LOOSE_LEAN - StrideRules.STEER_LEAN) * loose)
	local release = 1 - smooth(since / StrideRules.RELEASE_SECONDS) -- the knees are still soft
	local breath, drift = math.sin(time * 1.7) * math.rad(1.4), loose * math.sin(time * 2.3) * math.rad(8)
	local ahead = math.max(-way.Z, 0) * speed
	return {
		pitch = way.Z * lean + breath * 0.5 + loose * math.rad(-5) + loose * math.sin(time * 1.55) * math.rad(5),
		roll = -way.X * lean * 0.85 + drift,
		chest = -release * math.rad(7) + way.Z * lean * 0.15,
		lead = math.rad(3) + release * math.rad(20) + loose * math.rad(26) - ahead * math.rad(6) + down * math.rad(20) * (1 - loose),
		leadKnee = -(math.rad(6) + release * math.rad(34) + loose * math.rad(40) + down * math.rad(26) * (1 - loose)),
		follow = -math.rad(11) + release * math.rad(12) - ahead * math.rad(9) - loose * math.rad(4),
		followKnee = -(math.rad(24) + release * math.rad(14) + loose * math.rad(22)),
		ankle = -math.rad(24) * (1 - release),
		armPitch = -math.rad(5) - ahead * math.rad(20) + loose * math.rad(18) + breath,
		armSpread = math.rad(12) + release * math.rad(12) + loose * math.rad(30) + speed * math.rad(4) + down * math.rad(30) * (1 - loose * 0.5),
		elbow = math.rad(13) + release * math.rad(12) + loose * math.rad(7),
	}
end

-- `cable`: the way to the claw, seen from the avatar.
function StrideRules.hang(cable: Vector3): Hang
	if cable.Magnitude < 1e-3 then
		return { yaw = 0, pitch = 0, aim = Vector3.new(0, 1, 0) }
	end
	local way, flat = cable.Unit, cable.Unit * FLAT
	local yaw = if flat.Magnitude > 0.08 then math.atan2(-flat.X, -flat.Z) else 0
	-- Along the cable, but never flat on it: the legs hang.
	local pitch = -math.min(math.atan2(flat.Magnitude, math.max(way.Y, 0)) * 0.55, math.rad(38))
	local body = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
	return { yaw = yaw, pitch = pitch, aim = body:VectorToObjectSpace(way) }
end

-- `way`: where the trolley goes, flat and unit, and `pull`: how its speed changes, studs/s^2, both seen from the avatar; `bar`:
-- how high above the middle of the avatar the hands hold on; `speed`: 0 to 1.
function StrideRules.glide(way: Vector3, pull: Vector3, bar: number, speed: number): Glide
	local yaw = math.atan2(-way.X, -way.Z)
	local along, aside = pull:Dot(way), pull:Dot(way:Cross(Vector3.yAxis))
	-- A weight on a hook: it stays behind what picks up speed and swings ahead of what brakes.
	local pitch = math.clamp(-along * LEAN_OF_PULL * 1.6 - speed * math.rad(7), -math.rad(24), math.rad(26))
	local roll = -math.clamp(aside * ROLL_OF_PULL * 1.2, -StrideRules.MAX_ROLL, StrideRules.MAX_ROLL)
	local body = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, roll)
	local turned = CFrame.Angles(0, yaw, 0)
	local function arm(side: number): Vector3
		local shoulder = SEAT + body * Vector3.new(side * SHOULDER.X, SHOULDER.Y, 0)
		return body:VectorToObjectSpace((turned * Vector3.new(side * GRIP_WIDE, bar, 0) - shoulder).Unit)
	end
	return { yaw = yaw, pitch = pitch, roll = roll, left = arm(-1), right = arm(1), tuck = 0.75 + 0.25 * speed }
end

-- The turn that brings an arm which hangs down to this direction.
function StrideRules.pointAt(aim: Vector3): CFrame
	local down = Vector3.new(0, -1, 0)
	local axis, share = down:Cross(aim), math.clamp(down:Dot(aim), -1, 1)
	if axis.Magnitude < 1e-3 then
		return if share > 0 then CFrame.identity else CFrame.Angles(math.pi, 0, 0)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(share))
end

-- How far the knees give after a landing at this speed downwards. `heavy` is 1 under a heavy cargo.
function StrideRules.dip(speed: number, heavy: number): number
	return math.clamp((speed - SOFT) / (HARD - SOFT), 0, 1) * StrideRules.MAX_DIP * (1 + 0.25 * heavy)
end

-- Degrees added to the field of view: nothing at a run, a little at a sprint, in a fast flight or on the cable.
function StrideRules.field(speed: number, sprint: number, flying: number): number
	return math.clamp(math.max(sprint, flying * math.clamp((speed - 14) / 40, 0, 1)), 0, 1) * 6
end

return StrideRules
