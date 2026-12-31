--!strict
-- EncounterRules: what a guardian asks for, and whether the ones who want to face it are ready (GT-DPLAY11). Pure.
--
-- The needs are those of the encounter as it is really fought (server/Adventure/Encounters), for every size of a team. A
-- team is never the sum of its indices: every member is held against the least that each of them must bring, the team
-- together against what its strikes and its hands have to do, and the band is the worse of the two. It recommends and never
-- shuts a door, and it says so while the numbers are young.

local Preparation = require(script.Parent.Preparation)

export type Band = "READY" | "PREPARE" | "UNKNOWN"
export type Version = {
	health: number, -- of the guardian
	each: { force: number, control: number, endurance: number }, -- what every member should bring
	strikes: number, -- strikes a second in the open window that the fight is made for, by all of them
	index: number, -- the index that goes with it, for the card
}
export type Part = { dealt: number, dodges: number, helps: number, downs: number } -- what one of them did in a fight
export type Encounter = { kind: string, gate: Vector3, arena: Vector3, radius: number, versions: { Version }, seconds: number }
export type Reading = {
	band: Band,
	members: { { band: Band, short: { string } } }, -- `short`: the axes below what is recommended
	together: number, -- share of the strength the fight is made for
	advice: string?, -- what helps most: "force" | "control" | "endurance" | "team"
	needs: Version,
}

local EncounterRules = {}

EncounterRules.VERSION = "ER-0.2"

-- How the fight goes, whatever its size. Studs and seconds.
EncounterRules.Fight = {
	Wake = 2.4, -- from the word go until it moves
	Pulses = { 0.68, 0.34 }, -- shares of its health at which it turns gravity
	PulseWarn = 1.6,
	PulseUp = 1.35,
	Least = 12, -- health at which somebody is down (CreatureRules.LEAST)
	Down = 8, -- until they get up by themselves
	HealthAlone = 55,
	HelpStuds = 7,
	HelpSeconds = 1.4, -- beside them
	HealthHelped = 80,
	Downs = 2, -- more than this alone, and it is lost
	CalmStuds = 38, CalmWarn = 3, -- how far from the middle the terrace stays calm after it, and the warning beyond
	Away = 40, -- from the middle of the terrace
	AwaySeconds = 5,
	GateStuds = 15,
	ComeStuds = 60,
	CallSeconds = 45,
	Rest = 14, -- after it was beaten
	Share = 0.25, -- of an equal part of the work, for whoever only strikes
	Dodges = 2, -- or so many leaps let past
}

EncounterRules.List = {
	GUARDIAN = {
		kind = "GUARDIAN",
		gate = Vector3.new(441.8, 224.2, -769.7), -- where the way over the ridge comes in
		arena = Vector3.new(446, 224.2, -742),
		radius = 24,
		seconds = 240, -- then the guardian goes back to sleep
		versions = {
			{ health = 900, each = { force = 38, control = 45, endurance = 28 }, strikes = 1, index = 38 },
			{ health = 1550, each = { force = 30, control = 38, endurance = 24 }, strikes = 1.7, index = 32 },
			{ health = 2150, each = { force = 28, control = 36, endurance = 22 }, strikes = 2.3, index = 30 },
			{ health = 2700, each = { force = 26, control = 34, endurance = 22 }, strikes = 2.9, index = 28 },
		},
	},
} :: { [string]: Encounter }

-- Did somebody take part? By striking, by drawing its leaps, or by helping a friend up: never by standing there. Pure.
function EncounterRules.tookPart(part: Part, health: number, count: number): boolean
	local rule = EncounterRules.Fight
	return part.dealt >= health / math.max(count, 1) * rule.Share or part.dodges >= rule.Dodges or part.helps > 0
end

-- `all` are there, `up` of them stand, and the last one to fall has fallen `downs` times. Pure.
function EncounterRules.isLost(all: number, up: number, downs: number): boolean
	return if all <= 1 then downs > EncounterRules.Fight.Downs else up == 0
end

local AXES = { "force", "control", "endurance" }
local NEARLY = 0.8 -- of a need that is still taken for enough by a member

function EncounterRules.versionFor(id: string, count: number): Version
	local versions = EncounterRules.List[id].versions
	return versions[math.clamp(count, 1, #versions)]
end

-- `team`: the axes of everybody, as the server worked them out; false where they are not known.
function EncounterRules.read(id: string, team: { Preparation.Axes | false }): Reading
	local needs = EncounterRules.versionFor(id, #team)
	local reading: Reading = { band = "READY", members = {}, together = 0, advice = nil, needs = needs }
	local worst, gap = nil :: string?, 0
	local strength, wanted = 0, needs.strikes * (1 + 0.4 * needs.each.force / Preparation.MOST)
	local unknown, short = false, 0
	for index, axes in team do
		if axes == false then
			unknown = true
			reading.members[index] = { band = "UNKNOWN", short = {} }
			continue
		end
		local missing: { string } = {}
		for _, axis in AXES do
			local has, need = (axes :: any)[axis] :: number, (needs.each :: any)[axis] :: number
			if has < need * NEARLY then
				table.insert(missing, axis)
				if 1 - has / need > gap then
					worst, gap = axis, 1 - has / need
				end
			end
		end
		short += if #missing > 0 then 1 else 0
		reading.members[index] = { band = if #missing > 0 then "PREPARE" else "READY", short = missing }
		strength += (needs.strikes / #team) * Preparation.strike(axes)
	end
	reading.together = if wanted > 0 then strength / wanted else 0
	-- One member who still learns is what a team is for; two, or a team without strength, are not.
	local carried = if #team >= 2 then 1 else 0
	if unknown then
		reading.band = "UNKNOWN"
	elseif short > carried or reading.together < NEARLY then
		reading.band = "PREPARE"
	end
	reading.advice = if reading.band == "READY" then nil elseif worst then worst else "team"
	return reading
end

return EncounterRules
