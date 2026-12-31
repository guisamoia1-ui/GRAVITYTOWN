--!strict
-- AscensionRules: the First Ascension, what a newcomer goes through on Gravity Town (GT-DPLAY07 to 10): lifted once, taught
-- to burst through the air, proven on the hook, and only then sent out to fight and to carry somebody home. Pure data and a
-- few questions; the server decides with it (server/Adventure/Ascension), the client shows it (AscensionGuide, TrialMarks).
--
-- How far somebody is lives in one number of the flags of their account (Ledger.Account.flags), like the quests. What is
-- won for good has a flag of its own, so a later change of the steps can never take it away.

export type Mark = {
	at: Vector3, -- of a ring its middle, of a disc the floor under it
	kind: "RING" | "DISC",
	need: "PASS" | "DASH" | "LAND" | "HOOK", -- DASH: through it during a dash; HOOK: landed on it off the hook
	radius: number,
	from: Vector3?, -- where to stand for it: the edge of this mark is seen from here and within the cable
}
export type Step = {
	id: string,
	marks: { Mark }, -- in this order; a step without marks is closed by something else
	at: Vector3?, -- where the guide leads when there is no mark
}
export type Flags = { [string]: number }

local TrainingRules = require(script.Parent.TrainingRules)

local AscensionRules = {}

AscensionRules.KEY = "asc.step" -- how many steps are behind this player
AscensionRules.DASH, AscensionRules.HOOK = "asc.dash", "asc.hook"

local RING, DISC = 4.8, 5.5
local HALL = TrainingRules.Chamber.centre -- the middle of the great chamber, at the level of the entry

local function ring(x: number, y: number, z: number, need: "PASS" | "DASH"): Mark
	return { at = Vector3.new(x, y, z), kind = "RING", need = need, radius = RING }
end

local function disc(x: number, y: number, z: number, need: "LAND" | "HOOK", from: Vector3?): Mark
	return { at = Vector3.new(x, y, z), kind = "DISC", need = need, radius = DISC, from = from }
end

AscensionRules.Steps = {
	-- The first lift: a personal turn of gravity over the plaza, announced like the city's own.
	-- Right before whoever arrives; then the rings lead past the fountain to the foot of the Grand Ascent, towards the Heart.
	{ id = "LIFT", marks = { disc(36, 120, 21, "LAND") } },
	{ id = "DASH", marks = { ring(30, 127.8, -12, "DASH"), ring(20, 128.6, -38, "DASH"), ring(-2, 128.6, -54, "DASH") } },
	-- The proof in the chamber: from the walk around the void up to the landing, to the gallery, to the crescent above. Every one
	-- off the hook.
	{
		id = "HOOK",
		marks = {
			disc(HALL.X + 114.5, HALL.Y + 26, HALL.Z + 32, "HOOK", HALL + Vector3.new(119, 0, 40)),
			disc(HALL.X + 77.5, HALL.Y + 44, HALL.Z - 65.5, "HOOK", HALL + Vector3.new(80, 26, -34)),
			disc(HALL.X + 57, HALL.Y + 74, HALL.Z - 85, "HOOK", HALL + Vector3.new(62, 44, -78)),
		},
	},
	-- Everything together: up on the arcade of the Institute's court, along the roof of the cliff walk, through the air and down
	-- among the columns.
	{
		id = "ROUTE",
		marks = {
			disc(436, 202.6, -317, "HOOK", Vector3.new(438, 190, -340)),
			ring(484, 208.2, -333, "PASS"),
			ring(526, 209.4, -324, "DASH"),
			ring(575, 203.6, -328.5, "PASS"),
			disc(588, 188, -329, "LAND"),
		},
	},
	{ id = "CREATURE", marks = {}, at = Vector3.new(594, 188, -333) },
	{ id = "RESCUE", marks = {} },
	{ id = "TRIALS", marks = {}, at = HALL + Vector3.new(-14.5, 0, 82.5) }, -- in front of the lectern
} :: { Step }

-- The lectern of the trials, on the balcony where one comes in: it looks at whoever stands before the great void.
AscensionRules.Lectern = CFrame.lookAt(HALL + Vector3.new(-19, 0, 86), HALL + Vector3.new(0, 0, 68))

-- The square on which the city's pull waits for a newcomer who has not been lifted yet.
AscensionRules.Plaza = { centre = Vector3.new(0, 120, 0), radius = 78 }
AscensionRules.Lift = { Warn = 3.2, Up = 4.3, Settle = 0.7 } -- seconds

function AscensionRules.count(flags: Flags): number
	return math.clamp(flags[AscensionRules.KEY] or 0, 0, #AscensionRules.Steps)
end

function AscensionRules.current(flags: Flags): (Step?, number)
	local index = AscensionRules.count(flags) + 1
	return AscensionRules.Steps[index], index
end

function AscensionRules.isOver(flags: Flags): boolean
	return AscensionRules.count(flags) == #AscensionRules.Steps
end

-- Somebody who worked here before there was an Ascension: they had both tools, and keep them.
function AscensionRules.isVeteran(flags: Flags, deliveries: number): boolean
	return flags[AscensionRules.KEY] == nil and deliveries > 0
end

function AscensionRules.hasDash(flags: Flags, deliveries: number): boolean
	return (flags[AscensionRules.DASH] or 0) > 0 or AscensionRules.count(flags) >= 1 or AscensionRules.isVeteran(flags, deliveries)
end

function AscensionRules.hasHook(flags: Flags, deliveries: number): boolean
	return (flags[AscensionRules.HOOK] or 0) > 0 or AscensionRules.isVeteran(flags, deliveries)
end

-- What an avatar is doing in this step, as the server saw it.
export type Doing = { position: Vector3, dashing: boolean, standing: boolean, hooked: boolean } -- hooked: came here off the hook

-- Is this mark taken now?
function AscensionRules.takes(mark: Mark, doing: Doing): boolean
	local offset = doing.position - mark.at
	if mark.kind == "RING" then
		return offset.Magnitude <= mark.radius and (mark.need ~= "DASH" or doing.dashing)
	end
	local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
	return flat <= mark.radius and offset.Y > 0.5 and offset.Y < 6 and (doing.standing or doing.hooked) and (mark.need ~= "HOOK" or doing.hooked)
end

-- The chamber of the hook proof: whoever is on that step has a hook to learn with in here.
function AscensionRules.isInAtrium(position: Vector3): boolean
	return TrainingRules.isInChamber(position, 13)
end

function AscensionRules.isOnPlaza(position: Vector3): boolean
	local offset = position - AscensionRules.Plaza.centre
	return Vector3.new(offset.X, 0, offset.Z).Magnitude < AscensionRules.Plaza.radius and offset.Y > -20
end

return AscensionRules
