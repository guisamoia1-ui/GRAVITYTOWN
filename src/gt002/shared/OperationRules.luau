--!strict
-- OperationRules: one round of a Gravity Operation, as pure functions. Two sides look for the same manifest and bring its
-- pages to their own stand. Nobody can hurt, hold or rob anybody: a round is won by carrying.
--
--   IDLE -> SIGNUP -> ACTIVE -> RESULT -> RESET -> IDLE
--
-- With couriers of one side only it becomes a job together against the clock and the machine: a quota instead of a rival.

local ConvergenceRules = require(script.Parent.ConvergenceRules)
local FieldConfig = require(script.Parent.FieldConfig)

local OP = FieldConfig.Operation

export type Phase = "IDLE" | "SIGNUP" | "ACTIVE" | "RESULT" | "RESET"
export type Kind = "MANIFEST" | "CONVERGENCE" -- pages that are carried, or a machine that is tamed (ConvergenceRules)
export type Round = {
	id: string,
	kind: Kind,
	phase: Phase,
	till: number, -- when this phase ends; 0 in IDLE
	startedAt: number, -- Unix seconds of the sign-up
	members: { [string]: string }, -- member -> side
	pages: { [string]: number }, -- member -> pages brought, or pieces of work done
	work: ConvergenceRules.State?, -- of a CONVERGENCE that is ACTIVE
	score: { [string]: number }, -- side -> pages
	mode: "CONTEST" | "TOGETHER",
	target: number,
	winner: string?, -- a side, "BOTH" for a tie or a quota that was met, "NOBODY"
}

local OperationRules = {}

function OperationRules.idle(): Round
	return { id = "", kind = "MANIFEST", phase = "IDLE", till = 0, startedAt = 0, members = {}, pages = {}, work = nil, score = {}, mode = "TOGETHER", target = 0, winner = nil }
end

function OperationRules.open(id: string, now: number, unix: number, kind: Kind?): Round
	local round = OperationRules.idle()
	round.id, round.phase, round.till, round.startedAt = id, "SIGNUP", now + OP.SignUp, unix
	round.kind = kind or "MANIFEST"
	return round
end

function OperationRules.count(round: Round): number
	local count = 0
	for _ in round.members do
		count += 1
	end
	return count
end

-- Only while a round gathers. A side is the courier's own and cannot be chosen here.
function OperationRules.join(round: Round, member: string, side: string): boolean
	if round.phase ~= "SIGNUP" or round.members[member] or OP.Stands[side] == nil then
		return false
	end
	round.members[member] = side
	return true
end

-- At any time, at once. What they brought stays with their side.
function OperationRules.leave(round: Round, member: string): boolean
	local side = round.members[member]
	if side == nil then
		return false
	end
	if round.work then
		ConvergenceRules.leave(round.work, side, round.pages[member] or 0)
	end
	round.members[member] = nil
	round.pages[member] = nil
	return true
end

local function begin(round: Round, now: number)
	local sides: { [string]: number } = {}
	for _, side in round.members do
		sides[side] = (sides[side] or 0) + 1
	end
	local both = sides.UPTOWN ~= nil and sides.DOWNTOWN ~= nil
	round.phase, round.till = "ACTIVE", now + OP.Active
	round.mode = if both then "CONTEST" else "TOGETHER"
	round.target = if both then OP.Target else math.min(OP.QuotaMax, OP.Quota * OperationRules.count(round))
	round.score = { UPTOWN = 0, DOWNTOWN = 0 }
	if round.kind == "CONVERGENCE" then
		round.work = ConvergenceRules.new(round.members, both, now)
	end
end

-- How far a side is, from 0 to 1.
function OperationRules.share(round: Round, side: string): number
	if round.work then
		return ConvergenceRules.share(round.work, round.score, side)
	end
	local count = if round.mode == "CONTEST" then round.score[side] or 0 else (round.score.UPTOWN or 0) + (round.score.DOWNTOWN or 0)
	return if round.target > 0 then math.min(1, count / round.target) else 0
end

local function finish(round: Round, now: number)
	local up, down = OperationRules.share(round, "UPTOWN"), OperationRules.share(round, "DOWNTOWN")
	round.phase, round.till = "RESULT", now + OP.Result
	if round.mode == "TOGETHER" then
		round.winner = if up >= 1 then "BOTH" else "NOBODY"
	elseif up == down then
		round.winner = if up > 0 then "BOTH" else "NOBODY"
	else
		round.winner = if up > down then "UPTOWN" else "DOWNTOWN"
	end
end

-- A page reached a stand. False when it does not count.
function OperationRules.bring(round: Round, member: string, now: number): boolean
	local side = round.members[member]
	if round.phase ~= "ACTIVE" or round.kind ~= "MANIFEST" or side == nil then
		return false
	end
	round.pages[member] = (round.pages[member] or 0) + 1
	round.score[side] += 1
	if OperationRules.share(round, side) >= 1 then
		finish(round, now)
	end
	return true
end

-- A station of a CONVERGENCE was worked by these members of one side. False when it does not count for the first of them;
-- whoever else has been there in this phase of gravity helps, but it is not counted for them again.
function OperationRules.work(round: Round, workers: { string }, station: string, turn: number, now: number): boolean
	local state, side = round.work, round.members[workers[1]]
	if round.phase ~= "ACTIVE" or state == nil or side == nil or not ConvergenceRules.isOpen(state, workers[1], side, station, turn, now) then
		return false
	end
	local counted = {}
	for _, member in workers do
		if round.members[member] == side and ConvergenceRules.isOpen(state, member, side, station, turn, now) then
			table.insert(counted, member)
			round.pages[member] = (round.pages[member] or 0) + 1
		end
	end
	ConvergenceRules.finish(state, counted, side, station, turn, now)
	round.score[side] += 1
	if OperationRules.share(round, side) >= 1 then
		finish(round, now)
	end
	return true
end

-- Runs all the time. Returns the phase that began, if one did.
function OperationRules.step(round: Round, now: number): Phase?
	if round.phase == "IDLE" then
		return nil
	end
	local empty = next(round.members) == nil
	if round.phase == "ACTIVE" and (empty or OperationRules.share(round, "UPTOWN") >= 1 or OperationRules.share(round, "DOWNTOWN") >= 1) then -- nobody is left, or whoever left owed the rest
		finish(round, now)
		return "RESULT"
	elseif now < round.till then
		return nil
	elseif round.phase == "SIGNUP" then
		if empty then
			round.phase, round.till = "RESET", now + OP.Reset
		else
			begin(round, now)
		end
	elseif round.phase == "ACTIVE" then
		finish(round, now)
	elseif round.phase == "RESULT" then
		round.phase, round.till = "RESET", now + OP.Reset
	else
		local fresh = OperationRules.idle()
		for key, value in fresh :: any do
			(round :: any)[key] = value
		end
		round.winner, round.work = nil, nil
	end
	return round.phase
end

-- What a member earned, once the round has a result: the name of the award, or nil. Whoever brought nothing gets nothing.
function OperationRules.earned(round: Round, member: string): string?
	local side = round.members[member]
	local least = if round.kind == "CONVERGENCE" then FieldConfig.Convergence.MinWork else 1
	if round.phase ~= "RESULT" or side == nil or (round.pages[member] or 0) < least then
		return nil
	end
	local name = if round.kind == "CONVERGENCE" then "CONVERGENCE" else "OPERATION"
	return if round.winner == side then `{name}_WON` else name
end

return OperationRules
