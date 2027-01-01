--!strict
-- ExplorationRules: what there is to find on Gravity Town, and what of it somebody has found (GT-RESET-03, GT-M03-S04). Pure.
--
-- It is a list of places and deeds, not a strength: nothing of it goes into the Gravity Index, pays credits or opens a door.
-- The server writes a place down when it sees the avatar there (server/Adventure/Discovery); trials and encounters are read
-- from what the profile keeps about them anyway. A title is a line of text for something that can be checked.

local AscensionRules = require(script.Parent.AscensionRules)
local Preparation = require(script.Parent.Preparation)
local TrainingRules = require(script.Parent.TrainingRules)

export type Flags = { [string]: number }
export type Place = { id: string, at: Vector3, radius: number }
export type Entry = { id: string, group: "PLACE" | "FIND" | "TRIAL" | "MEETING" | "STONE", at: Vector3? }
-- A stone that projects an orbit. `at`: where its foot stands; `up`: it hangs from a ceiling, and is read by who falls UP.
export type Stone = { id: string, at: Vector3, up: boolean, asks: "LOOK" | "HOOK" | "LEAP" | "TURN" }

local ExplorationRules = {}

ExplorationRules.VERSION = "EX-2"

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
	place("ARCH", -238, 182, -304, 34),
	place("GLASS", -540, 230, -330, 31),
	place("MEADOW", -404, 222, -452, 26),
	place("LAKE", -394, 265, -610, 25),
	place("KITE", -604, 268, -510, 27),
	place("CHIMNEY", -548, 312, -716, 26),
	place("ROOFLINE", -372, 343, -812, 35),
	place("PALACE", -252, 396, -930, 28),
	place("CROSSING", 92, 318, -1030, 31),
	place("PIER", 286, 290, -984, 40),
	place("OBS", 384, 304, -872, 34),
	place("BOND", 248, 166, -292, 34),
	place("TRAM", 240, 146, -122, 32),
	place("RIGGERS", 404, 174, -206, 26),
	place("MILL", -222, 145, -128, 26),
	place("TANNER", -392, 198, -190, 26),
}

-- What nobody shows on the way: an old map of the sky under the great square, and the run over the roofs of the west.
ExplorationRules.StarMap = { at = Vector3.new(0, 133.6, -402), reach = 9 }

-- Six stones of the same kind, each where another skill takes one (board GT-P03-POI-01, "secret observatory"). The old map
-- shows their orbits empty, and every stone that was read fills one. Where they are is told only to who has seen the map.
local function stone(id: string, x: number, y: number, z: number, asks: any, up: boolean?): Stone
	return { id = id, at = Vector3.new(x, y, z), up = up == true, asks = asks }
end

ExplorationRules.Stones = {
	stone("STONE_ARCH", -213, 181.7, -372, "LOOK"), -- a lookout over the Heart
	stone("STONE_TRAM", 300, 181.6, -92, "HOOK"), -- on the roof of the station hall
	stone("STONE_MAST", 404, 200, -163, "HOOK"), -- on the mast of the riggers
	stone("STONE_KITE", -740.5, 250.6, -498.5, "LEAP"), -- on an islet, a leap and a dash from the western rim
	stone("STONE_PIER", 286, 289.6, -1140, "LOOK"), -- where no ship sails yet
	stone("STONE_DEEP", -8, 145, -393, "TURN", true), -- on the ceiling under the great square, over the floor of the old map
} :: { Stone }
ExplorationRules.STONE_REACH = 7 -- studs around its middle

-- Where a ceiling is a floor while the town pulls UP (Undercroft): the gallery under the great square with the gaps between its
-- three pieces, over which only the ceiling goes on; the walk below it from one rift to the other; the two towers of stairs,
-- whose shaft carries one up; and the two roofs of the refuge in the north (art/isle.json, halls that hang).
local function room(x0: number, x1: number, y0: number, y1: number, z0: number, z1: number)
	return { from = Vector3.new(x0, y0, z0), to = Vector3.new(x1, y1, z1) }
end

ExplorationRules.Under = {
	room(-47, 47, 128, 146, -417, -384), -- the gallery
	room(-112, 112, 110, 130.6, -417, -384), -- the walk below it
	room(-97.5, -70, 128, 147, -403.5, -384), -- the pavilions over its two stairs
	room(70, 97.5, 128, 147, -403.5, -384),
	room(-161, -111, 110, 130.6, -403, -386), -- the bridges over the rifts
	room(111, 159, 110, 130.6, -403, -386),
	room(-185, -159, 110, 196, -407.5, -381.5), -- the towers of stairs
	room(155, 181, 110, 176, -407.5, -381.5),
	room(9, 63, 318, 334, -850, -796), -- the refuge
}

function ExplorationRules.isUnder(position: Vector3): boolean
	for _, box in ExplorationRules.Under do
		local from, to = box.from, box.to
		if position.X > from.X and position.X < to.X and position.Y > from.Y and position.Y < to.Y and position.Z > from.Z and position.Z < to.Z then
			return true
		end
	end
	return false
end

ExplorationRules.Roof = {
	id = "ROOF",
	seconds = 90, -- from the first mark to the last
	seen = 90, -- studs from which the first mark shows itself
	marks = {
		{ at = Vector3.new(-353, 355.6, -831), kind = "DISC", need = "HOOK", radius = 7 }, -- the walk around the square
		{ at = Vector3.new(-308, 371, -814), kind = "DISC", need = "HOOK", radius = 5 }, -- the glass hall
		{ at = Vector3.new(-296, 379, -814), kind = "DISC", need = "HOOK", radius = 8 }, -- its lantern
		{ at = Vector3.new(-343, 355.6, -819), kind = "DISC", need = "LAND", radius = 6 }, -- a leap with a dash, back over the lane
		{ at = Vector3.new(-358.5, 364.3, -777.5), kind = "DISC", need = "HOOK", radius = 5 }, -- the roof walk over the Heart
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
	for _, entry in ExplorationRules.Stones do
		table.insert(list, { id = entry.id, group = "STONE", at = entry.at })
	end
	for _, trial in TrainingRules.Modes do
		table.insert(list, { id = trial, group = "TRIAL", at = TrainingRules.startOf(trial) })
	end
	table.insert(list, { id = "DRIFTLING", group = "MEETING", at = Vector3.new(594, 188, -333) })
	table.insert(list, { id = "GUARDIAN", group = "MEETING", at = Vector3.new(441.8, 224.2, -769.7) })
	table.insert(list, { id = "PULSE", group = "MEETING", at = Vector3.new(256, 314, -852) })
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

-- Where the page leads to for an entry: nowhere for what one has to look for; to a stone only with the old map in mind.
function ExplorationRules.leadOf(flags: Flags, entry: Entry): Vector3?
	if entry.group == "STONE" and (flags[key("STARMAP")] or 0) <= 0 then
		return nil
	end
	return entry.at
end

-- The stone somebody can read from here. Position: of the root, three studs off the floor they stand on, or off the ceiling.
-- That they stand, and do not fall past it, is for the server to see.
function ExplorationRules.stoneAt(position: Vector3): Stone?
	for _, entry in ExplorationRules.Stones do
		local offset = position - entry.at
		local off = if entry.up then -offset.Y else offset.Y
		if off > 1 and off < 5.5 and Vector3.new(offset.X, 0, offset.Z).Magnitude <= ExplorationRules.STONE_REACH then
			return entry
		end
	end
	return nil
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

-- The best title somebody has earned; nil for whoever has just begun. Only text. The stones came later (EX-2) and have a title
-- of their own: nobody who was one with the island loses that word because there is more to find now.
function ExplorationRules.title(flags: Flags): string?
	local places, allPlaces = ExplorationRules.count(flags, "PLACE")
	local stones, allStones = ExplorationRules.count(flags, "STONE")
	local found, all = ExplorationRules.count(flags)
	if found - stones == all - allStones then
		return "title.ISLAND"
	elseif stones == allStones then
		return "title.ORBITS"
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
