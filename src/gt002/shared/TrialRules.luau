--!strict
-- TrialRules: the Courier's Trial, which a new courier plays before they belong to a side of the city. Three short jobs on one
-- way, from the dispatch desk of the Grand Terminal up to the Grand Ascent, each of them with a question that has two good
-- answers. The answers are what counts: neither time, nor falls, nor the route taken say anything about anybody.
--
-- Pure rules, without instances: the server decides with them, the client shows them. How far a courier is lives in the flags
-- of the profile, so that whoever leaves goes on where they were: TRIAL is the number of beats behind them, TRIAL_1 to TRIAL_3
-- their answers (1 for the Union, 2 for the Undertow), and TRIAL_SKIPPED says that they went straight to the choice.

export type Kind = "TAKE" | "GIVE" | "GRIP" | "ASK"
export type Beat = {
	act: number,
	kind: Kind,
	at: Vector3?, -- on the floor; nil where any place will do
	person: string?, -- who is spoken with there
	cargo: string?, -- what is carried from the end of this beat on; "" is nothing any more
}
export type Flags = { [string]: number }

local Realm = require(script.Parent.Realm)

local TrialRules = {}

TrialRules.ENABLED = Realm.Downtown -- it asks which side of the old city somebody leans to; the first island has none (GT-RESET-01)
TrialRules.KEY, TrialRules.SKIPPED = "TRIAL", "TRIAL_SKIPPED"
TrialRules.ACTS = 3
TrialRules.Answers = { "UNION", "UNDERTOW" } -- by the number that is kept
TrialRules.SideOf = { UNION = "UPTOWN", UNDERTOW = "DOWNTOWN" } :: { [string]: string }
TrialRules.REACH, TrialRules.HEIGHT = 9, 7 -- studs around a place; the server's reach is a little wider
TrialRules.SERVER_SLACK = 3
local STANDING_HEIGHT = 3

-- What is carried: how it looks on the harness (CargoArt) and the name on its plate.
TrialRules.Cargo = {
	POUCH = { asset = "CargoBoxRoof7", kind = "NORMAL", labelKey = "trial.cargo.POUCH" },
	CRATE = { asset = "CrateMedium", kind = "NORMAL", labelKey = "trial.cargo.CRATE" },
	SEAL = { asset = "CrateHeavy", kind = "HEAVY", labelKey = "trial.cargo.SEAL" }, -- it looks heavy and does not weigh
} :: { [string]: { asset: string, kind: string, labelKey: string } }

local function beat(act: number, kind: Kind, at: Vector3?, person: string?, cargo: string?): Beat
	return { act = act, kind = kind, at = at, person = person, cargo = cargo }
end

TrialRules.Beats = {
	-- First Dispatch: a sealed pouch, by hand, from the desk to the head porter deep in the hall.
	beat(1, "TAKE", Vector3.new(-6, 0, 6.8), "Clerk", "POUCH"),
	beat(1, "GIVE", Vector3.new(-33.4, 0, 73.4), "Hand10", ""),
	beat(1, "ASK", Vector3.new(-33.4, 0, 73.4), "Hand10"),
	-- The Loose Parcel: up on the footbridge, by the hook or by the stair and the gallery.
	beat(2, "TAKE", Vector3.new(-20, 22, 109.6), nil, "CRATE"),
	beat(2, "GIVE", Vector3.new(-36, 0, 93), "Inspector", ""),
	beat(2, "ASK", Vector3.new(-36, 0, 93), "Inspector"),
	-- The Lost Seal: it sets while somebody holds a ring, and goes up the Grand Ascent.
	beat(3, "TAKE", Vector3.new(-55.5, 0, 132), "Warden", "SEAL"),
	beat(3, "GRIP", nil, "Warden"),
	beat(3, "GIVE", Vector3.new(-221, 40, 25), "Sealkeeper", ""),
	beat(3, "ASK", Vector3.new(-221, 40, 25), "Sealkeeper"),
} :: { Beat }

-- How many beats are behind this courier.
function TrialRules.count(flags: Flags): number
	return math.clamp(flags[TrialRules.KEY] or 0, 0, #TrialRules.Beats)
end

-- The beat this courier is on, and its number; nil when there is none left.
function TrialRules.current(flags: Flags): (Beat?, number)
	local index = TrialRules.count(flags) + 1
	return TrialRules.Beats[index], index
end

function TrialRules.isOver(flags: Flags): boolean
	return flags[TrialRules.SKIPPED] ~= nil or TrialRules.count(flags) == #TrialRules.Beats
end

-- What this courier carries now, or nil.
function TrialRules.cargoOf(flags: Flags): string?
	local held: string? = nil
	for index = 1, TrialRules.count(flags) do
		held = TrialRules.Beats[index].cargo or held
	end
	return if held == "" then nil else held
end

-- Is somebody whose middle is at `position` where this beat happens?
function TrialRules.isThere(of: Beat, position: Vector3, asServer: boolean?): boolean
	if of.at == nil then
		return true
	end
	local slack = if asServer then TrialRules.SERVER_SLACK else 0
	local offset = position - of.at
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= TrialRules.REACH + slack and math.abs(offset.Y - STANDING_HEIGHT) <= TrialRules.HEIGHT + slack
end

-- One beat further, by the action `step` ("STEP", "GRIP", or one of the Answers). Returns why not, or nil. Nothing changes when
-- it is refused, and the same action a second time finds the next beat, so it can never count twice.
function TrialRules.advance(flags: Flags, step: string, position: Vector3, asServer: boolean?): string?
	local now, index = TrialRules.current(flags)
	local answer = table.find(TrialRules.Answers, step)
	if now == nil or TrialRules.isOver(flags) then
		return "UNKNOWN"
	elseif answer ~= nil ~= (now.kind == "ASK") or (step == "GRIP") ~= (now.kind == "GRIP") or (answer == nil and step ~= "STEP" and step ~= "GRIP") then
		return "UNKNOWN"
	elseif not TrialRules.isThere(now, position, asServer) then
		return "WRONG_PLACE"
	end
	if answer then
		flags[`{TrialRules.KEY}_{now.act}`] = answer
	end
	flags[TrialRules.KEY] = index
	return nil
end

function TrialRules.skip(flags: Flags)
	flags[TrialRules.SKIPPED] = 1
end

-- The answers so far, by act: "UNION", "UNDERTOW" or "" for one that was not asked.
function TrialRules.picks(flags: Flags): { string }
	local list = {}
	for act = 1, TrialRules.ACTS do
		list[act] = TrialRules.Answers[flags[`{TrialRules.KEY}_{act}`] or 0] or ""
	end
	return list
end

-- The side the answers lean to: UPTOWN or DOWNTOWN; nil after a skip or when they weigh the same. Advice, never a decision.
function TrialRules.leaning(flags: Flags): string?
	if flags[TrialRules.SKIPPED] ~= nil or not TrialRules.isOver(flags) then
		return nil
	end
	local weight = 0
	for _, pick in TrialRules.picks(flags) do
		weight += if pick == "UNION" then 1 elseif pick == "UNDERTOW" then -1 else 0
	end
	return if weight > 0 then "UPTOWN" elseif weight < 0 then "DOWNTOWN" else nil
end

return TrialRules
