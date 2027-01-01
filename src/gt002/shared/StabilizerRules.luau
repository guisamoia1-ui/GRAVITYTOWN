--!strict
-- StabilizerRules: the orientation stabilizer S0, the free module on everybody's belt, and the lesson in which it is given
-- (GT-M03 S01). Pure: who has one, what it changes, how long every part of the lesson takes, and how a body without it turns
-- over once. The server runs the lesson (server/Adventure/Lesson), each client draws what it says (client/Stride).
--
-- The S0 keeps a body the right way up and nothing else: no seconds in the air, no speed, no pay. It is not the Orbit
-- stabilizer MK I of whoever masters the flight trial (Training), which keeps its own flag and its own effect; that one rests
-- while the S0 is off, because it is a part of the same belt.

export type Flags = { [string]: number }
export type Mode = "NONE" | "ON" | "OFF" | "RAW" -- RAW: the one part of the lesson that is done without it
export type Stage =
	"RAW_WARN" -- the personal bell, without the module
	| "RAW_RISE" -- up, and over once
	| "RECOVER" -- down again, and on the feet
	| "RETURN" -- drifted away: back to the agent
	| "EQUIP" -- the agent holds the module out
	| "FIT" -- it has clicked in
	| "STABLE_WARN"
	| "STABLE_RISE" -- the same pull, with it
	| "LAND"
	| "LEAVE" -- skipped or broken off: down, and out
type Times = { Warn: number, RawUp: number, Settle: number, Give: number, Fit: number, StableUp: number, Pace: number, Near: number, Patience: number }
export type Tumble = { turn: number, tuck: number, reach: number, over: boolean }

local StabilizerRules = {}

StabilizerRules.OWN, StabilizerRules.OFF = "s0.own", "s0.off" -- flags of the account
StabilizerRules.MODE, StabilizerRules.RAW_AT = "GT_S0", "GT_RawAt" -- attributes of the player, written by the server alone

-- Steering in the air with the module switched off, as a share of the usual (GearStats.AirControl). 1 takes the difference
-- away. It changes neither the pull nor any speed. To be found by playing.
StabilizerRules.LOOSE_CONTROL = 0.85

-- Seconds, and studs: `Pace` is the most that the lesson lifts and lowers in a second, both times the same.
StabilizerRules.Lesson = {
	Warn = 3.2,
	RawUp = 2.9,
	Settle = 0.6,
	Give = 0.95,
	Fit = 1.9,
	StableUp = 3.5,
	Pace = 13,
	Near = 13, -- from the mark: as far as the agent reaches
	Patience = 25, -- a voluntary lesson ends when nobody comes back to it
} :: Times

-- The one turn of a body without the module: after the lift, forwards, all the way round and never more.
StabilizerRules.Tumble = { After = 0.28, Seconds = 1.2, Recover = 0.9 }

local NEXT: { [string]: Stage } = {
	RAW_WARN = "RAW_RISE",
	RAW_RISE = "RECOVER",
	RECOVER = "EQUIP",
	RETURN = "EQUIP",
	EQUIP = "FIT",
	FIT = "STABLE_WARN",
	STABLE_WARN = "STABLE_RISE",
	STABLE_RISE = "LAND",
}

-- The stage after this one; nil: the lesson is over.
function StabilizerRules.next(stage: Stage): Stage?
	return NEXT[stage]
end

-- Is this a part that is done without the module?
function StabilizerRules.isRaw(stage: Stage?): boolean
	return stage == "RAW_WARN" or stage == "RAW_RISE" or stage == "RECOVER" or stage == "RETURN" or stage == "EQUIP"
end

-- Everybody who has been lifted before there was a module has one, and so has whoever worked here before that.
function StabilizerRules.owns(flags: Flags, deliveries: number): boolean
	return (flags[StabilizerRules.OWN] or 0) > 0 or (flags["asc.step"] or 0) >= 1 or (flags["asc.step"] == nil and deliveries > 0)
end

function StabilizerRules.mode(flags: Flags, deliveries: number): Mode
	return if not StabilizerRules.owns(flags, deliveries) then "NONE" elseif (flags[StabilizerRules.OFF] or 0) > 0 then "OFF" else "ON"
end

-- Switches it. Returns whether anything changed.
function StabilizerRules.switch(flags: Flags, deliveries: number, on: boolean): boolean
	local was = StabilizerRules.mode(flags, deliveries)
	if was == "NONE" or (was == "ON") == on then
		return false
	end
	flags[StabilizerRules.OFF] = if on then nil :: any else 1
	return true
end

-- Gives it, once for good. Returns whether it is new.
function StabilizerRules.give(flags: Flags): boolean
	local isNew = (flags[StabilizerRules.OWN] or 0) == 0
	flags[StabilizerRules.OWN] = 1
	return isNew
end

-- May it be switched now? Only with something that holds: a floor or an anchor, and nothing going on.
function StabilizerRules.refusal(state: any, dashing: boolean): string?
	return if (state ~= "GROUNDED" and state ~= "ANCHORED") or dashing then "S0_AIR" else nil
end

local function smooth(share: number): number
	local x = math.clamp(share, 0, 1)
	return x * x * (3 - 2 * x)
end

-- The body of somebody without the module, `since` seconds after the pull turned: `turn` is how far it has gone over, 0 to
-- one whole turn and continuous all the way; `tuck` how far the knees are drawn up; `reach` how far the arms are out.
function StabilizerRules.tumble(since: number): Tumble
	local rule = StabilizerRules.Tumble
	local share = math.clamp((since - rule.After) / rule.Seconds, 0, 1)
	-- Starts and ends at rest, and is quickest upside down.
	local turn = 2 * math.pi * (share - math.sin(2 * math.pi * share) / (2 * math.pi))
	local after = since - rule.After - rule.Seconds
	return {
		turn = turn,
		tuck = math.sin(math.pi * share) ^ 0.8,
		reach = if since < 0 then 0 elseif after <= 0 then 0.35 * smooth(since / rule.After) + 0.65 * smooth((share - 0.55) / 0.45) else 1 - 0.75 * smooth(after / rule.Recover),
		over = after > 0,
	}
end

return StabilizerRules
