--!strict
-- CreatureRules: the creatures that gravity has woken in the stone. A driftling is a few shards that turn around a small
-- light; nothing about it is a surprise: it notices, it gathers itself with a glow, it leaps in one straight line, and when it
-- has missed it hangs in the air, open. The guardian of the Institute is made by people, of ivory and brass, and fights by
-- the same grammar with more of it (Encounters).
--
-- Pure. The server moves a creature from one state to the next and writes each as { State, Since, Till, From, To }; where it
-- is in between follows from the shared time on both sides, so nothing about its movement is sent.

export type State = "PATROL" | "NOTICE" | "CHASE" | "GATHER" | "LEAP" | "REST" | "OPEN" | "PULSE" | "FALLEN"
export type Kind = {
	asset: string,
	health: number,
	hover: number, -- studs of its middle above the floor
	body: number, -- radius
	notice: number, -- studs
	leash: number, -- studs from its home that somebody it minds may be
	stay: number, -- and that it ever goes itself
	patrol: number,
	pace: number, -- studs/s
	chase: number,
	near: number, -- it gathers itself from this close
	alert: number, -- seconds of each state
	gather: number,
	lock: number, -- the last seconds of it, in which the leap follows nobody any more
	leap: number,
	rest: number,
	open: number,
	reach: number, -- of its leap, from middle to middle
	beyond: number, -- studs the leap goes past its mark
	damage: number,
	respawn: number,
}

local CreatureRules = {}

CreatureRules.TAG = "GravityCreature"
CreatureRules.TUNING = "CR-0.2" -- CR-0.1 followed its target until it leapt, along a line narrower than what it hit
CreatureRules.BODY = 3 -- studs of the middle of somebody who stands, above the floor

CreatureRules.Kinds = {
	DRIFTLING = {
		asset = "Driftling", health = 70, hover = 3.1, body = 1.7, notice = 19, leash = 34, stay = 32, patrol = 8, pace = 5, chase = 13, near = 13,
		alert = 0.7, gather = 0.95, lock = 0.25, leap = 0.36, rest = 0.7, open = 1.9, reach = 3.4, beyond = 4, damage = 18, respawn = 40,
	},
	GUARDIAN = {
		asset = "Guardian", health = 260, hover = 4.6, body = 3.2, notice = 60, leash = 40, stay = 23, patrol = 5, pace = 4, chase = 15, near = 17,
		alert = 1.2, gather = 1.05, lock = 0.28, leap = 0.42, rest = 0.6, open = 2.4, reach = 5.2, beyond = 5, damage = 24, respawn = 0,
	},
} :: { [string]: Kind }

-- Where the wild ones live, on the floor.
CreatureRules.Homes = {
	{ id = "RUIN", kind = "DRIFTLING", at = Vector3.new(596, 188, -334) },
	{ id = "KITE", kind = "DRIFTLING", at = Vector3.new(-604, 268, -510) },
	{ id = "LAKESIDE", kind = "DRIFTLING", at = Vector3.new(-262, 265.2, -652) },
}

-- The short pulse of the harness, the first way to answer: no weapon, a push of gravity from both hands.
CreatureRules.Strike = { Range = 10.5, Close = 4.5, Facing = 0.25, Cooldown = 0.42, Damage = 14, Open = 2, Air = 1.5, Seconds = 0.3 }
CreatureRules.RISES = 8 -- studs a guardian climbs while it turns gravity
CreatureRules.LEAST = 12 -- health a creature leaves somebody: it breaks off instead

local function smooth(share: number): number
	return share * share * (3 - 2 * share)
end

-- Where the middle of a creature is in this moment of its state.
function CreatureRules.place(state: State, from: Vector3, to: Vector3, since: number, till: number, now: number): Vector3
	local share = if till > since then math.clamp((now - since) / (till - since), 0, 1) else 1
	if state == "PATROL" then
		return from:Lerp(to, smooth(share))
	elseif state == "CHASE" then
		return from:Lerp(to, share)
	elseif state == "LEAP" then
		return from:Lerp(to, 1 - (1 - share) ^ 1.6)
	elseif state == "GATHER" then -- it draws back a little before it leaps, and comes down to the height it leaps on
		local away = (from - to) * Vector3.new(1, 0, 1)
		return from + (if away.Magnitude > 0.1 then away.Unit else Vector3.zero) * 1.6 * smooth(share) + Vector3.new(0, (to.Y - from.Y) * smooth(share), 0)
	elseif state == "PULSE" then -- it hums first, then it goes up with everybody
		return from + Vector3.new(0, CreatureRules.RISES * smooth(math.clamp((share - 0.5) / 0.5, 0, 1)), 0)
	elseif state == "OPEN" then
		return from + Vector3.new(0, -0.8 * math.min(share * 5, 1), 0)
	end
	return from
end

-- The nearest point to this one that is still its own ground, on the height it hovers at.
function CreatureRules.within(kind: Kind, home: Vector3, point: Vector3): Vector3
	local offset = (point - home) * Vector3.new(1, 0, 1)
	return home + (if offset.Magnitude > kind.stay then offset.Unit * kind.stay else offset)
end

-- The end of a leap at `target`: past it, but never off its own ground.
function CreatureRules.aim(kind: Kind, from: Vector3, target: Vector3, home: Vector3): Vector3
	local way = (target - from) * Vector3.new(1, 0, 1)
	local reach = if way.Magnitude < 0.1 then Vector3.zero else way.Unit * (math.min(way.Magnitude, kind.near + 4) + kind.beyond)
	return CreatureRules.within(kind, home, from + reach)
end

-- How far to each side of its line a leap hits somebody who stands on the floor: the lane that is drawn is this wide.
function CreatureRules.lane(kind: Kind): number
	local above = kind.hover - CreatureRules.BODY
	return math.sqrt(math.max(kind.reach * kind.reach - above * above, 0))
end

-- Whoever strikes from where it never comes is not in this fight: neither of them can touch the other.
function CreatureRules.isInFight(kind: Kind, home: Vector3, position: Vector3): boolean
	return ((position - home) * Vector3.new(1, 0, 1)).Magnitude <= kind.stay + kind.reach + 1
end

-- Does a strike from here reach it? `look` is where the avatar faces.
function CreatureRules.hits(position: Vector3, look: Vector3, creature: Vector3, body: number): boolean
	local rule = CreatureRules.Strike
	local way = creature - position
	local gap = way.Magnitude - body
	if gap > rule.Range then
		return false
	end
	local flat, ahead = way * Vector3.new(1, 0, 1), look * Vector3.new(1, 0, 1)
	return gap <= rule.Close or flat.Magnitude < 0.1 or ahead.Magnitude < 0.1 or flat.Unit:Dot(ahead.Unit) >= rule.Facing
end

function CreatureRules.damage(state: State, airborne: boolean, force: number): number
	local rule = CreatureRules.Strike
	return math.floor(rule.Damage * (if state == "OPEN" then rule.Open else 1) * (if airborne then rule.Air else 1) * force + 0.5)
end

return CreatureRules
