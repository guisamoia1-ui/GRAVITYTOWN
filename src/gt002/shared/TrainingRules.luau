--!strict
-- TrainingRules: the two chambers of the Gravity Institute (tools/art/Institute.cs draws them). Pure.
--
--   FLIGHT   the west tower. A field that turns every few seconds: up through the openings of the shelves, over the top one,
--            and down again on to the mark. Rings in one order; whoever misses one gets it with the next turn.
--   VECTORS  the east cube. Six faces, a pad on each: standing on a pad announces the next face, then that one is the floor.
--
-- Both can be done again and again and only the way it was done counts: finishing once is the proof, mastery takes several
-- clean runs. Time spent in a chamber earns nothing.

export type Medal = "BRONZE" | "SILVER" | "GOLD"
export type Trial = "FLIGHT" | "VECTORS"
export type Pad = { at: Vector3, pull: Vector3, right: Vector3, up: Vector3, half: Vector2 }

local TrainingRules = {}

TrainingRules.MASTERY = 3 -- clean runs
TrainingRules.PATIENCE = 120 -- seconds after which a run that goes nowhere ends

-- The tower -------------------------------------------------------------------------------------------------------

local TOWER = Vector3.new(-524, 184, -204)

-- By the angle and the distance from its middle, as the builder of the shelves counts them.
local function inTower(angle: number, away: number, high: number): Vector3
	return TOWER + Vector3.new(math.sin(math.rad(angle)) * away, high, math.cos(math.rad(angle)) * away)
end

TrainingRules.Flight = {
	centre = TOWER,
	radius = 27.5,
	high = 90,
	start = inTower(330, 9, 0),
	warn = 3,
	phase = 6.2, -- seconds of every pull
	ring = 4.6,
	rings = { inTower(150, 8, 22), inTower(188, 14, 49), inTower(130, 13, 78), inTower(188, 12, 59) },
	landing = inTower(200, 18.5, 18),
	landingRadius = 5.5,
	seconds = { GOLD = 13.5, SILVER = 26 },
}

function TrainingRules.isInTower(position: Vector3): boolean
	local offset = position - TOWER
	return Vector3.new(offset.X, 0, offset.Z).Magnitude < TrainingRules.Flight.radius and offset.Y > -2 and offset.Y < TrainingRules.Flight.high
end

-- The cube --------------------------------------------------------------------------------------------------------

local CUBE = CFrame.new(-392, 207, -204) * CFrame.Angles(0, math.rad(45), 0)
local HALF = 23
-- Of the six faces: which way is out of the wall, and which way is up on it.
local FACES = {
	{ out = Vector3.new(0, 1, 0), up = Vector3.new(0, 0, -1) },
	{ out = Vector3.new(0, -1, 0), up = Vector3.new(0, 0, 1) },
	{ out = Vector3.new(1, 0, 0), up = Vector3.new(0, 1, 0) },
	{ out = Vector3.new(-1, 0, 0), up = Vector3.new(0, 1, 0) },
	{ out = Vector3.new(0, 0, 1), up = Vector3.new(0, 1, 0) },
	{ out = Vector3.new(0, 0, -1), up = Vector3.new(0, 1, 0) },
}
-- face, across, up, half sizes: InstituteShape.Pads
local PADS = { { 1, 0, 15, 6, 5 }, { 4, -4, 6, 7, 6 }, { 2, 8, 0, 7, 7 }, { 3, 4, -8, 7, 6 }, { 5, 0, 2, 7, 7 }, { 1, 8, -12, 6, 6 } }

local function padOf(entry: { number }): Pad
	local face = FACES[entry[1]]
	local right = face.up:Cross(face.out)
	local at = face.out * -HALF + right * entry[2] + face.up * entry[3]
	return {
		at = CUBE:PointToWorldSpace(at),
		pull = CUBE:VectorToWorldSpace(-face.out),
		right = CUBE:VectorToWorldSpace(right),
		up = CUBE:VectorToWorldSpace(face.up),
		half = Vector2.new(entry[4], entry[5]),
	}
end

TrainingRules.Vectors = {
	frame = CUBE,
	half = HALF,
	pads = {} :: { Pad },
	warn = 3, -- seconds between standing on a pad and the turn
	seconds = { GOLD = 32, SILVER = 46 },
}
for _, entry in PADS do
	table.insert(TrainingRules.Vectors.pads, padOf(entry))
end

function TrainingRules.isInCube(position: Vector3): boolean
	local offset = CUBE:PointToObjectSpace(position)
	return math.max(math.abs(offset.X), math.abs(offset.Y), math.abs(offset.Z)) < HALF + 0.5
end

-- Standing on this pad, with half a stud to spare? `position` is the middle of the avatar.
function TrainingRules.isOnPad(pad: Pad, position: Vector3): boolean
	local offset = position - pad.at
	return math.abs(offset:Dot(pad.right)) <= pad.half.X + 0.8 and math.abs(offset:Dot(pad.up)) <= pad.half.Y + 0.8 and -offset:Dot(pad.pull) < 4.5
end

-- Results ---------------------------------------------------------------------------------------------------------

-- `slips`: landings beside a pad, or turns that were needed again. Gold is only for a run without any.
function TrainingRules.medal(trial: Trial, seconds: number, slips: number): Medal
	local limits = if trial == "FLIGHT" then TrainingRules.Flight.seconds else TrainingRules.Vectors.seconds
	return if seconds <= limits.GOLD and slips == 0 then "GOLD" elseif seconds <= limits.SILVER then "SILVER" else "BRONZE"
end

export type Record = { proven: boolean, clean: number, mastered: boolean, best: number? }

local function key(trial: Trial, what: string): string
	return `tr.{string.lower(trial)}.{what}`
end

function TrainingRules.record(flags: { [string]: number }, trial: Trial): Record
	local clean = flags[key(trial, "clean")] or 0
	local best = flags[key(trial, "best")]
	return { proven = (flags[key(trial, "runs")] or 0) > 0, clean = math.min(clean, TrainingRules.MASTERY), mastered = clean >= TrainingRules.MASTERY, best = if best then best / 10 else nil }
end

-- Writes a finished run into the flags. Returns whether it was a new best, and whether it completed the mastery.
function TrainingRules.note(flags: { [string]: number }, trial: Trial, seconds: number, medal: Medal): (boolean, boolean)
	local tenths = math.clamp(math.floor(seconds * 10 + 0.5), 1, 9999)
	local best = flags[key(trial, "best")]
	local before = TrainingRules.record(flags, trial).mastered
	flags[key(trial, "runs")] = math.min((flags[key(trial, "runs")] or 0) + 1, 9999)
	if medal ~= "BRONZE" then
		flags[key(trial, "clean")] = math.min((flags[key(trial, "clean")] or 0) + 1, 9999)
	end
	if best == nil or tenths < best then
		flags[key(trial, "best")] = tenths
	end
	return best == nil or tenths < best, not before and TrainingRules.record(flags, trial).mastered
end

return TrainingRules
