--!strict
-- Preparation: how ready somebody is, from what they have really won: the Gravity Index and its three axes (GT-DPLAY09,
-- GT-DPLAY11). Pure and the same on both sides, but only what the server works out from its own copy of an account counts.
--
--   Force      creatures and guardians that were beaten   makes a strike stronger (`strike`)
--   Control    the Ascension, proofs and clean runs       opens tools: dash, hook, stabilizer
--   Endurance  equipment, and people who were brought home   takes something off every hit (`guard`)
--
-- Nothing here grows with time, with clicks, with looks or with company. The numbers are a first setting to be tuned with
-- real play (VERSION goes up with every change), and no number is a promise: it recommends, it never locks a door.

local AscensionRules = require(script.Parent.AscensionRules)
local TrainingRules = require(script.Parent.TrainingRules)

export type Axes = { force: number, control: number, endurance: number, index: number }
type Record = { flags: { [string]: number }, upgrades: { [string]: any }, deliveries: number }

local Preparation = {}

Preparation.VERSION = "GI-0.1"
Preparation.Weights = { force = 0.35, control = 0.4, endurance = 0.25 }
Preparation.MOST = 100

local BEATEN, SOLO, TEAM = "fight.driftling", "fight.guardian.solo", "fight.guardian.team"
Preparation.Flags = { Driftling = BEATEN, GuardianSolo = SOLO, GuardianTeam = TEAM }

local function upTo(value: number?, most: number): number
	return math.clamp(value or 0, 0, most)
end

local function count(list: { [string]: any }): number
	local n = 0
	for _, has in list do
		n += if has then 1 else 0
	end
	return n
end

function Preparation.of(record: Record): Axes
	local flags = record.flags
	local flight, vectors = TrainingRules.record(flags, "FLIGHT"), TrainingRules.record(flags, "VECTORS")
	local force = 20 + 6 * upTo(flags[BEATEN], 5) + (if (flags[SOLO] or 0) > 0 then 30 else 0) + (if (flags[TEAM] or 0) > 0 then 20 else 0)
	local control = (if AscensionRules.hasDash(flags, record.deliveries) then 10 else 0)
		+ (if AscensionRules.hasHook(flags, record.deliveries) then 15 else 0)
		+ (if flight.proven then 10 else 0)
		+ (if vectors.proven then 10 else 0)
		+ 5 * (flight.clean + vectors.clean)
		+ (if (flags["orbit.mk1"] or 0) > 0 then 15 else 0)
		+ (if AscensionRules.isOver(flags) then 10 else 0)
	local endurance = 20 + 8 * math.min(count(record.upgrades), 5) + 6 * upTo(flags["asc.saved"], 5) + (if AscensionRules.isOver(flags) then 10 else 0)
	force, control, endurance = math.min(force, Preparation.MOST), math.min(control, Preparation.MOST), math.min(endurance, Preparation.MOST)
	local weights = Preparation.Weights
	return { force = force, control = control, endurance = endurance, index = math.floor(force * weights.force + control * weights.control + endurance * weights.endurance + 0.5) }
end

-- What a strike is multiplied with, and what is left of a hit.
function Preparation.strike(axes: Axes): number
	return 1 + 0.4 * axes.force / Preparation.MOST
end

function Preparation.guard(axes: Axes): number
	return 1 - 0.35 * axes.endurance / Preparation.MOST
end

return Preparation
