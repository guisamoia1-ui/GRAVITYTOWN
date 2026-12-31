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
export type Encounter = { kind: string, gate: Vector3, arena: Vector3, radius: number, versions: { Version }, seconds: number }
export type Reading = {
	band: Band,
	members: { { band: Band, short: { string } } }, -- `short`: the axes below what is recommended
	together: number, -- share of the strength the fight is made for
	advice: string?, -- what helps most: "force" | "control" | "endurance" | "team"
	needs: Version,
}

local EncounterRules = {}

EncounterRules.VERSION = "ER-0.1"

EncounterRules.List = {
	GUARDIAN = {
		kind = "GUARDIAN",
		gate = Vector3.new(-458, 184.2, -204),
		arena = Vector3.new(-458, 184.2, -216),
		radius = 24,
		seconds = 240, -- then the guardian goes back to sleep
		versions = {
			{ health = 260, each = { force = 38, control = 45, endurance = 28 }, strikes = 1, index = 38 },
			{ health = 430, each = { force = 30, control = 38, endurance = 24 }, strikes = 1.7, index = 32 },
			{ health = 590, each = { force = 28, control = 36, endurance = 22 }, strikes = 2.3, index = 30 },
			{ health = 740, each = { force = 26, control = 34, endurance = 22 }, strikes = 2.9, index = 28 },
		},
	},
} :: { [string]: Encounter }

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
