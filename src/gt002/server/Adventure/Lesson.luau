--!strict
-- Lesson: the two lifts in which a newcomer learns what the stabilizer S0 is for (StabilizerRules, board GT-R03-FEEL-02):
-- once without it, over the head and back on the feet; the agent fits it; once more with it, the same pull, upright. Every
-- turn is a field of the one player (Fields) and is announced; nobody else feels any of it. Whoever calls it says what the
-- avatar is doing and writes what was won: this only keeps the order and the times.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalField = require(ReplicatedStorage:WaitForChild("GravityLab").LocalField)
local StabilizerRules = require(ReplicatedStorage:WaitForChild("GravityTown").StabilizerRules)
local Fields = require(script.Parent.Fields)

export type Run = {
	stage: StabilizerRules.Stage,
	at: number, -- simulation time at which this stage ends by itself; 0: it waits for the avatar
	since: number,
	stood: number, -- since when on the feet, 0 while not
	replay: boolean, -- asked for by somebody who has it all: it wins nothing
}
export type Event = "STAGE" | "GIVE" | "DONE"

local RULE = StabilizerRules.Lesson

local Lesson = {}

local function enter(run: Run, stage: StabilizerRules.Stage, now: number, seconds: number?)
	run.stage, run.since, run.at, run.stood = stage, now, if seconds then now + seconds else 0, 0
end

local function announce(player: Player, owner: string, now: number): boolean
	return Fields.turn(player, owner, "VERTICAL", LocalField.DOWN, LocalField.UP, now, now + RULE.Warn, RULE.Pace)
end

-- Begins it, or returns nil while another part of the city holds this player. `owns`: the first half is behind them.
function Lesson.begin(player: Player, owner: string, now: number, owns: boolean, replay: boolean): Run?
	if not announce(player, owner, now) then
		return nil
	end
	local run: Run = { stage = "RAW_WARN", at = 0, since = now, stood = 0, replay = replay }
	enter(run, if owns and not replay then "STABLE_WARN" else "RAW_WARN", now, RULE.Warn)
	return run
end

-- Breaks it off: down, whatever it was doing, and over as soon as the feet are on something.
function Lesson.leave(player: Player, owner: string, run: Run?, now: number): Run
	local left: Run = run or { stage = "LEAVE", at = 0, since = now, stood = 0, replay = false }
	enter(left, "LEAVE", now)
	Fields.steady(player, owner, "VERTICAL", LocalField.DOWN, now, RULE.Pace)
	player:SetAttribute(StabilizerRules.RAW_AT, nil)
	return left
end

-- One step of the simulation. `standing`: on a floor; `near`: within reach of the agent.
function Lesson.step(player: Player, owner: string, run: Run, standing: boolean, near: boolean, now: number): Event?
	local stage = run.stage
	run.stood = if standing then (if run.stood == 0 then now else run.stood) else 0
	local settled = run.stood > 0 and now - run.stood >= RULE.Settle
	if stage == "RAW_WARN" or stage == "STABLE_WARN" then
		if now < run.at then
			return nil
		end
		local raw, at = stage == "RAW_WARN", run.at
		local up = if raw then RULE.RawUp else RULE.StableUp
		Fields.turn(player, owner, "VERTICAL", LocalField.UP, LocalField.DOWN, at, at + up, RULE.Pace)
		player:SetAttribute(StabilizerRules.RAW_AT, if raw then at else nil)
		enter(run, if raw then "RAW_RISE" else "STABLE_RISE", at, up)
	elseif stage == "RAW_RISE" or stage == "STABLE_RISE" then
		if now < run.at then
			return nil
		end
		Fields.steady(player, owner, "VERTICAL", LocalField.DOWN, run.at, RULE.Pace)
		enter(run, if stage == "RAW_RISE" then "RECOVER" else "LAND", run.at)
	elseif stage == "RECOVER" then
		if not settled then
			return nil
		end
		player:SetAttribute(StabilizerRules.RAW_AT, nil)
		if near then
			enter(run, "EQUIP", now, RULE.Give)
		else
			enter(run, "RETURN", now, if run.replay then RULE.Patience else nil)
		end
	elseif stage == "RETURN" then
		if near and settled then
			enter(run, "EQUIP", now, RULE.Give)
		elseif run.at > 0 and now >= run.at then
			return "DONE"
		else
			return nil
		end
	elseif stage == "EQUIP" then
		if now < run.at then
			return nil
		end
		enter(run, "FIT", now, RULE.Fit)
		return "GIVE"
	elseif stage == "FIT" then
		if now < run.at or not standing then
			return nil
		end
		announce(player, owner, now)
		enter(run, "STABLE_WARN", now, RULE.Warn)
	else -- LAND, LEAVE
		return if settled then "DONE" else nil
	end
	return "STAGE"
end

return Lesson
