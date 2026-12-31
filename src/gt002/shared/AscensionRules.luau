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

local AscensionRules = {}

AscensionRules.KEY = "asc.step" -- how many steps are behind this player
AscensionRules.DASH, AscensionRules.HOOK = "asc.dash", "asc.hook"

local RING, DISC = 4.8, 5.5

local function ring(x: number, y: number, z: number, need: "PASS" | "DASH"): Mark
	return { at = Vector3.new(x, y, z), kind = "RING", need = need, radius = RING }
end

local function disc(x: number, y: number, z: number, need: "LAND" | "HOOK", from: Vector3?): Mark
	return { at = Vector3.new(x, y, z), kind = "DISC", need = need, radius = DISC, from = from }
end

AscensionRules.Steps = {
	-- The first lift: a personal turn of gravity over the plaza, announced like the city's own.
	{ id = "LIFT", marks = { disc(0, 120, 0, "LAND") } },
	{ id = "DASH", marks = { ring(-20, 127.8, -10, "DASH"), ring(-4, 128.6, -30, "DASH"), ring(22, 128.6, -20, "DASH") } },
	-- The proof in the atrium: floor, first gallery, second gallery, gallery of the sky. Every one off the hook.
	{
		id = "HOOK",
		marks = {
			disc(-458, 204, -189, "HOOK", Vector3.new(-458, 184, -167)),
			disc(-419.8, 228, -104.2, "HOOK", Vector3.new(-409, 204, -123.9)),
			disc(-439.5, 250, -112.5, "HOOK", Vector3.new(-425.7, 228, -96.6)),
		},
	},
	-- Everything together: up on the pergola of the cliff walk, along it, through the air and down among the columns.
	{
		id = "ROUTE",
		marks = {
			disc(-491, 197.2, -25, "HOOK", Vector3.new(-477, 184, -25)),
			ring(-535, 202.8, -27, "PASS"),
			ring(-580, 204.6, -14.5, "DASH"),
			ring(-632, 199.5, 19, "PASS"),
			disc(-643, 188, 24, "LAND"),
		},
	},
	{ id = "CREATURE", marks = {}, at = Vector3.new(-646, 188, 8) },
	{ id = "RESCUE", marks = {} },
	{ id = "TRIALS", marks = {}, at = Vector3.new(-474, 184, -190.5) }, -- in front of the lectern
} :: { Step }

-- The lectern of the trials, under the gallery beside the way to the terrace: it looks at whoever comes from the hall.
AscensionRules.Lectern = CFrame.lookAt(Vector3.new(-475.4, 184, -195.2), Vector3.new(-458, 184, -138)) -- at the wall, clear of the walk around the hall

-- The hall of the hook proof: whoever is on that step has a hook to learn with in here.
AscensionRules.Atrium = { centre = Vector3.new(-458, 184, -138), radius = 63, low = -4, high = 118 }
-- The square on which the city's pull waits for a newcomer who has not been lifted yet.
AscensionRules.Plaza = { centre = Vector3.new(0, 120, 10), radius = 84 }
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

function AscensionRules.isInAtrium(position: Vector3): boolean
	local hall = AscensionRules.Atrium
	local offset = position - hall.centre
	return offset.Y > hall.low and offset.Y < hall.high and Vector3.new(offset.X, 0, offset.Z).Magnitude < hall.radius
end

function AscensionRules.isOnPlaza(position: Vector3): boolean
	local offset = position - AscensionRules.Plaza.centre
	return Vector3.new(offset.X, 0, offset.Z).Magnitude < AscensionRules.Plaza.radius and offset.Y > -20
end

return AscensionRules
