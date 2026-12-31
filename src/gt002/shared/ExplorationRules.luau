--!strict
-- ExplorationRules: what there is to find on Gravity Town, and what of it somebody has found (GT-RESET-03). Pure.
--
-- It is a list of places and deeds, not a strength: nothing of it goes into the Gravity Index, pays credits or opens a door.
-- The server writes a place down when it sees the avatar there (server/Adventure/Discovery); trials and encounters are read
-- from what the profile keeps about them anyway. A title is a line of text for something that can be checked.

local AscensionRules = require(script.Parent.AscensionRules)
local Preparation = require(script.Parent.Preparation)
local TrainingRules = require(script.Parent.TrainingRules)

export type Flags = { [string]: number }
export type Place = { id: string, at: Vector3, radius: number }
export type Entry = { id: string, group: "PLACE" | "FIND" | "TRIAL" | "MEETING", at: Vector3? }

local ExplorationRules = {}

ExplorationRules.VERSION = "EX-1"

-- The squares of the plan (art/isle.json, `nodes`).
local function place(id: string, x: number, y: number, z: number, radius: number): Place
	return { id = id, at = Vector3.new(x, y, z), radius = radius }
end

ExplorationRules.Places = {
	place("ARRIVAL", 0, 120, 0, 74),
	place("ORBIT", 0, 150, -296, 64),
	place("INST", 440, 190, -357, 46),
	place("RUIN", 592, 188, -330, 34),
	place("ARENA", 446, 224, -742, 30),
	place("ARCH", -238, 170, -304, 34),
	place("GLASS", -540, 206, -330, 31),
	place("MEADOW", -404, 198, -452, 26),
	place("LAKE", -394, 226, -610, 25),
	place("KITE", -604, 228, -510, 27),
	place("CHIMNEY", -548, 262, -716, 26),
	place("ROOFLINE", -372, 276, -812, 35),
	place("PALACE", -252, 308, -930, 28),
	place("CROSSING", 92, 284, -1030, 31),
	place("PIER", 286, 262, -990, 34),
	place("OBS", 396, 240, -872, 31),
	place("BOND", 248, 166, -292, 34),
	place("TRAM", 240, 146, -122, 32),
	place("RIGGERS", 404, 170, -206, 26),
	place("MILL", -222, 142, -128, 26),
	place("TANNER", -392, 182, -190, 26),
}

-- What nobody shows on the way: an old map of the sky under the great square, and the run over the roofs of the west.
ExplorationRules.StarMap = { at = Vector3.new(0, 133.6, -402), reach = 9 }

ExplorationRules.Roof = {
	id = "ROOF",
	seconds = 90, -- from the first mark to the last
	seen = 90, -- studs from which the first mark shows itself
	marks = {
		{ at = Vector3.new(-343.5, 288.6, -811), kind = "DISC", need = "HOOK", radius = 7 }, -- the walk around the square
		{ at = Vector3.new(-316.5, 304, -799), kind = "DISC", need = "HOOK", radius = 5 }, -- the hall
		{ at = Vector3.new(-308, 312, -797), kind = "DISC", need = "HOOK", radius = 8 }, -- its lantern
		{ at = Vector3.new(-321, 295.7, -832.5), kind = "DISC", need = "LAND", radius = 6 }, -- a leap with a dash, over the lane
		{ at = Vector3.new(-302, 309.9, -853.5), kind = "DISC", need = "HOOK", radius = 5 }, -- the look-out
	} :: { AscensionRules.Mark },
}

ExplorationRules.PULSE = "ev1.pulse" -- how often somebody helped to steady it

local function key(id: string): string
	return `ex1.{id}`
end
ExplorationRules.key = key

-- Everything on the page, in its order.
local function build(): { Entry }
	local list: { Entry } = {}
	for _, entry in ExplorationRules.Places do
		table.insert(list, { id = entry.id, group = "PLACE", at = entry.at })
	end
	table.insert(list, { id = "STARMAP", group = "FIND", at = nil }) -- one has to look for these two
	table.insert(list, { id = "ROOF", group = "FIND", at = nil })
	for _, trial in TrainingRules.Modes do
		table.insert(list, { id = trial, group = "TRIAL", at = TrainingRules.startOf(trial) })
	end
	table.insert(list, { id = "DRIFTLING", group = "MEETING", at = Vector3.new(594, 188, -333) })
	table.insert(list, { id = "GUARDIAN", group = "MEETING", at = Vector3.new(441.8, 224.2, -769.7) })
	table.insert(list, { id = "PULSE", group = "MEETING", at = Vector3.new(256, 250, -852) })
	return list
end
ExplorationRules.Entries = build()

function ExplorationRules.has(flags: Flags, entry: Entry): boolean
	local id = entry.id
	if entry.group == "TRIAL" then
		return TrainingRules.record(flags, id :: TrainingRules.Trial).proven
	elseif id == "DRIFTLING" then
		return (flags[Preparation.Flags.Driftling] or 0) > 0 or AscensionRules.count(flags) >= 5
	elseif id == "GUARDIAN" then
		return (flags[Preparation.Flags.GuardianSolo] or 0) + (flags[Preparation.Flags.GuardianTeam] or 0) > 0
	elseif id == "PULSE" then
		return (flags[ExplorationRules.PULSE] or 0) > 0
	end
	return (flags[key(id)] or 0) > 0
end

-- How much was found, of how much; of one group, or of everything.
function ExplorationRules.count(flags: Flags, group: string?): (number, number)
	local found, all = 0, 0
	for _, entry in ExplorationRules.Entries do
		if group == nil or entry.group == group then
			all += 1
			found += if ExplorationRules.has(flags, entry) then 1 else 0
		end
	end
	return found, all
end

-- The square somebody stands on.
function ExplorationRules.placeAt(position: Vector3): Place?
	for _, entry in ExplorationRules.Places do
		local offset = position - entry.at
		if offset.Y > -6 and offset.Y < 30 and Vector3.new(offset.X, 0, offset.Z).Magnitude <= entry.radius then
			return entry
		end
	end
	return nil
end

-- Writes something down. False when it was there already.
function ExplorationRules.note(flags: Flags, id: string): boolean
	if (flags[key(id)] or 0) > 0 then
		return false
	end
	flags[key(id)] = 1
	return true
end

-- The best title somebody has earned; nil for whoever has just begun. Only text.
function ExplorationRules.title(flags: Flags): string?
	local places, allPlaces = ExplorationRules.count(flags, "PLACE")
	local found, all = ExplorationRules.count(flags)
	if found == all then
		return "title.ISLAND"
	elseif places == allPlaces then
		return "title.PLACES"
	elseif (flags[key("ROOF")] or 0) > 0 and (flags[key("STARMAP")] or 0) > 0 then
		return "title.SECRETS"
	elseif (flags[ExplorationRules.PULSE] or 0) >= 3 then
		return "title.PULSE"
	elseif places >= 7 then
		return "title.WALKER"
	end
	return nil
end

return ExplorationRules
