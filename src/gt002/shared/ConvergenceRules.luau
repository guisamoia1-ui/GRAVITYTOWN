--!strict
-- ConvergenceRules: what is done in a Gravity Convergence, as pure functions. An old counterweight has broken loose over the
-- salvage yard. The Union steadies its regulators, the Undertow leads its force away before it is wasted; both work at the
-- same six stations. Nothing is carried, nobody can be hurt, held or robbed, and no side can shut the other one out.
--
--   REGULATOR  on the open ground: easy while gravity is DOWN; while it is UP one holds on to the ring beside it
--   TURBINE    on the gantries under the net: gravity carries one there while it is UP, the hook while it is DOWN
--   VALVE      under the roof, in both: slow alone, quick with somebody of one's own side at the same valve
--
-- The phases of a round, who is in it and what it pays are those of every operation: OperationRules.

local FieldConfig = require(script.Parent.FieldConfig)

local CV = FieldConfig.Convergence

export type State = {
	per: number, -- pieces of work asked of each courier
	need: { [string]: number }, -- side -> pieces of work; together: one number under BOTH
	done: { [string]: { [string]: number } }, -- member -> station -> the phase of gravity in which they worked there last
	restTill: { [string]: { [string]: number } }, -- side -> station -> until when it cools down for that side
	since: number, -- when the round began
}

local ConvergenceRules = {}

function ConvergenceRules.new(members: { [string]: string }, both: boolean, now: number): State
	local state: State = { per = if both then CV.Need else CV.NeedTogether, need = {}, done = {}, restTill = { UPTOWN = {}, DOWNTOWN = {} }, since = now }
	for _, side in members do
		local key = if both then side else "BOTH"
		state.need[key] = (state.need[key] or 0) + state.per
	end
	return state
end

-- Who leaves takes along what they still owed, so that nobody has to work for two; what they did stays.
function ConvergenceRules.leave(state: State, side: string, did: number)
	local key = if state.need.BOTH then "BOTH" else side
	if state.need[key] then
		state.need[key] = math.max(1, state.need[key] - math.max(0, state.per - did))
	end
end

-- Whether this courier may work at a station now. `turn` is the number of the phase of gravity.
function ConvergenceRules.isOpen(state: State, member: string, side: string, station: string, turn: number, now: number): boolean
	local mine = state.done[member]
	return CV.Stations[station] ~= nil and not (mine and mine[station] == turn) and now >= (state.restTill[side][station] or 0)
end

-- A piece of work was finished by `workers`, all of one side: it counts once for the side and once for each of them.
function ConvergenceRules.finish(state: State, workers: { string }, side: string, station: string, turn: number, now: number)
	for _, member in workers do
		state.done[member] = state.done[member] or {}
		state.done[member][station] = turn
	end
	state.restTill[side][station] = now + CV.RestSeconds
end

-- How long a piece of work takes: `hands` is how many of one side are at it.
function ConvergenceRules.seconds(station: string, hands: number): number
	local work = CV.Work[CV.Stations[station].work]
	return if hands > 1 and work.together then work.together else work.seconds
end

-- How much of its work a side has done, from 0 to 1: teams of different sizes are measured by the head.
function ConvergenceRules.share(state: State, score: { [string]: number }, side: string): number
	if state.need.BOTH then
		return math.min(1, ((score.UPTOWN or 0) + (score.DOWNTOWN or 0)) / state.need.BOTH)
	end
	local need = state.need[side]
	return if need then math.min(1, (score[side] or 0) / need) else 0
end

-- Whoever has done nothing for a long time holds up their side.
function ConvergenceRules.sleeps(state: State, did: number, now: number): boolean
	return did == 0 and now - state.since > CV.IdleSeconds
end

return ConvergenceRules
