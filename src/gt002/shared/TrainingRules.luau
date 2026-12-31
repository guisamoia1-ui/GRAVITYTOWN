--!strict
-- TrainingRules: the three trials of the Gravity Institute, all in its great open chamber (tools/blender/institute_shape.py
-- says where everything in it is). Pure. What stands in the chamber for a trial is no part of it: SessionPlan says it.
--
--   FLIGHT   from the launch pad on the western rim through five suspended rings to the landing deck across the void. While
--            it runs, the pull on whoever flies breathes slowly: up, down, up. A ring that was missed comes back with the
--            next breath.
--   VECTORS  the whole chamber as one room: deck, inverted deck, the track on the western wall, both training wings, the
--            walk. Standing on a mark announces the next face, then that one is the floor and everybody falls towards it.
--   HOOK     from the walk around the void to three ledges above each other, every one off the hook, and down again onto the
--            landing deck. Gravity stays where it is.
--
-- All can be done again and again and only the way it was done counts: finishing once is the proof, mastery takes several
-- clean runs. Time spent in a trial earns nothing.

export type Medal = "BRONZE" | "SILVER" | "GOLD"
export type Trial = "FLIGHT" | "VECTORS" | "HOOK"
export type Ledge = { at: Vector3, kind: "DISC", need: "HOOK", radius: number, from: Vector3 } -- an AscensionRules.Mark
export type Pad = { at: Vector3, pull: Vector3, right: Vector3, up: Vector3, half: Vector2 }

local TrainingRules = {}

TrainingRules.MASTERY = 3 -- clean runs
TrainingRules.PATIENCE = 120 -- seconds after which a run that goes nowhere ends
TrainingRules.Modes = { "FLIGHT", "VECTORS", "HOOK" } :: { Trial }
TrainingRules.NEAR = 40 -- studs around the void in which the chamber stays prepared for somebody
TrainingRules.WALK = 13 -- the walk under the arches belongs to the chamber too, for whoever hooks up from it

-- The chamber -----------------------------------------------------------------------------------------------------

local CHAMBER = Vector3.new(440, 204, -560) -- its middle, at the level of the entry (art/isle.json)

local function at(x: number, y: number, z: number): Vector3
	return CHAMBER + Vector3.new(x, y, z)
end

TrainingRules.Chamber = {
	centre = CHAMBER,
	half = Vector2.new(124, 98), -- of the clear ellipse: x, z
	low = -34, -- under the lower arcade there is only sky
	high = 126,
	entry = at(0, 0, 84), -- on the landing behind the portal
	gate = at(0, -14, 150), -- before the great stairs
}

-- `around`: that many studs beyond the void: 2 by itself, 13 with the walk under the arches.
function TrainingRules.isInChamber(position: Vector3, around: number?): boolean
	local offset, hall, more = position - CHAMBER, TrainingRules.Chamber, around or 2
	return offset.Y > hall.low and offset.Y < hall.high and (offset.X / (hall.half.X + more)) ^ 2 + (offset.Z / (hall.half.Y + more)) ^ 2 < 1
end

-- The flight ------------------------------------------------------------------------------------------------------

TrainingRules.Flight = {
	start = at(-72, 0, 60),
	startRadius = 12,
	warn = 3,
	phase = 6.2, -- seconds of every pull
	pace = 8.5, -- studs a second, up as well as down
	last = 0.8, -- behind the last ring the pull turns down for good, after this warning
	ring = 9, -- so near the middle of a ring counts: its opening
	rings = { at(-50, 16, 42), at(-29, 27, 20), at(-4, 38, 0), at(24, 47, -16), at(52, 50, -24) },
	landing = at(84, 26, -12),
	landingRadius = 12,
	seconds = { GOLD = 10, SILVER = 26 },
}

-- The vectors -----------------------------------------------------------------------------------------------------

local function face(place: Vector3, pull: Vector3, up: Vector3, half: Vector2): Pad
	return { at = place, pull = pull, right = up:Cross(-pull), up = up, half = half }
end

local DOWN, UP, NORTH = Vector3.new(0, -1, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, -1)

TrainingRules.Vectors = {
	pads = {
		face(at(86, 26, -10), DOWN, NORTH, Vector2.new(6, 6)), -- the landing deck
		face(at(82, 102, -4), UP, NORTH, Vector2.new(8, 8)), -- the inverted deck above it
		face(at(-124, 27, 0), Vector3.new(-1, 0, 0), UP, Vector2.new(10, 7)), -- the track on the western wall
		face(at(-98, 28, -46), Vector3.new(0, 0, -1), UP, Vector2.new(7, 7)), -- the northern wing
		face(at(-98, 28, 46), Vector3.new(0, 0, 1), UP, Vector2.new(7, 7)), -- the southern wing
		face(at(-105.5, 0, 42), DOWN, NORTH, Vector2.new(5, 6)), -- the walk
	} :: { Pad },
	warn = 3, -- seconds between standing on a pad and the turn
	seconds = { GOLD = 40, SILVER = 56 },
}

-- The hook --------------------------------------------------------------------------------------------------------

local function ledge(x: number, y: number, z: number, from: Vector3): Ledge
	return { at = at(x, y, z), kind = "DISC", need = "HOOK", radius = 5.5, from = from }
end

TrainingRules.Hook = {
	start = at(119, 0, 40),
	startRadius = 6,
	marks = {
		ledge(114.5, 26, 32, at(119, 0, 40)), -- the landing of the stair
		ledge(77.5, 44, -65.5, at(80, 26, -34)), -- the gallery
		ledge(57, 74, -85, at(62, 44, -78)), -- the crescent above it
	},
	landing = at(84, 26, -12),
	landingRadius = 12,
	low = 5, -- standing this far below what was reached already is a slip
	seconds = { GOLD = 22, SILVER = 38 },
}

-- Standing on this pad, with half a stud to spare? `position` is the middle of the avatar.
function TrainingRules.isOnPad(pad: Pad, position: Vector3): boolean
	local offset = position - pad.at
	return math.abs(offset:Dot(pad.right)) <= pad.half.X + 0.8 and math.abs(offset:Dot(pad.up)) <= pad.half.Y + 0.8 and -offset:Dot(pad.pull) < 4.5
end

-- Where a trial begins, to be led there.
function TrainingRules.startOf(trial: Trial): Vector3
	return if trial == "FLIGHT" then TrainingRules.Flight.start elseif trial == "VECTORS" then TrainingRules.Vectors.pads[1].at else TrainingRules.Hook.start
end

-- Where a trial can be begun: three calm places, which hold whoever stands there while the minute of the city turns.
function TrainingRules.startAt(position: Vector3): Trial?
	local pads, flight = TrainingRules.Vectors.pads, TrainingRules.Flight
	local offset = position - flight.start
	if offset.Y > -1 and offset.Y < 9 and Vector2.new(offset.X, offset.Z).Magnitude < flight.startRadius then
		return "FLIGHT"
	end
	offset = position - pads[1].at
	if offset.Y > -1 and offset.Y < 9 and Vector2.new(offset.X, offset.Z).Magnitude < flight.landingRadius then
		return "VECTORS"
	end
	offset = position - TrainingRules.Hook.start
	return if offset.Y > -1 and offset.Y < 9 and Vector2.new(offset.X, offset.Z).Magnitude < TrainingRules.Hook.startRadius then "HOOK" else nil
end

-- Is somebody who does this trial still in its room? The hook is learned from the walk around the void.
function TrainingRules.isInTrial(trial: Trial, position: Vector3): boolean
	return TrainingRules.isInChamber(position, if trial == "HOOK" then TrainingRules.WALK else nil)
end

-- Results ---------------------------------------------------------------------------------------------------------

-- `slips`: landings beside a pad, or turns that were needed again. Gold is only for a run without any.
function TrainingRules.limitsOf(trial: Trial): { GOLD: number, SILVER: number }
	return if trial == "FLIGHT" then TrainingRules.Flight.seconds elseif trial == "VECTORS" then TrainingRules.Vectors.seconds else TrainingRules.Hook.seconds
end

function TrainingRules.medal(trial: Trial, seconds: number, slips: number): Medal
	local limits = TrainingRules.limitsOf(trial)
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
