--!strict
-- StreetPlan: the ground plan of the city as the maps need it: which streets, stairs and houses are near a place, on which
-- level somebody stands, and how a place in the world becomes a place on a round map. Pure: the pieces come from the build
-- (CityStreets.luau, written from the same plans as the solid ground), nothing is drawn here.
--
-- North is -Z and up on the map, east is +X.

export type Piece = { kind: number, y: number, rise: number, x: number, z: number, halfX: number, halfZ: number, turn: number }
export type Plan = { pieces: { Piece }, cells: { [string]: { number } }, country: boolean? }

local StreetPlan = {}

StreetPlan.FLOOR, StreetPlan.HOUSE, StreetPlan.STAIR, StreetPlan.TRACK, StreetPlan.RAIL = 1, 2, 3, 4, 5
StreetPlan.LAWN, StreetPlan.WATER, StreetPlan.COVER = 6, 7, 8 -- a cover is a covered way: safe in both phases
StreetPlan.SPAN = 9 -- a bridge or a landing: a street with air under it
StreetPlan.GROUND = 10 -- open country: the grass and the rock of an island, whatever its height
StreetPlan.STOREY = 12 -- studs: what the level strip counts as one floor
StreetPlan.SAME_LEVEL = 7 -- studs: a street this much higher or lower is still the one underfoot

local FIELDS = 8 -- numbers of one piece in the list of the build
local CELL = 64 -- studs
local STEP_UP = 2.5 -- studs above the feet that still count as the floor under them
local LONG_DROP = 30 -- studs: further down than this is another level, not the one a courier is on
local BESIDE = 40 -- studs: how far to look for the streets above and below

local function key(cellX: number, cellZ: number): string
	return `{cellX}:{cellZ}`
end

-- `raw`: the numbers of every ward, FIELDS for each piece.
function StreetPlan.new(raw: { [string]: { number } }): Plan
	local plan: Plan = { pieces = {}, cells = {} }
	local wards = {}
	for ward in raw do
		table.insert(wards, ward)
	end
	table.sort(wards)
	for _, ward in wards do
		local row = raw[ward]
		for at = 1, #row - FIELDS + 1, FIELDS do
			local piece: Piece = {
				kind = row[at],
				y = row[at + 1],
				rise = row[at + 2],
				x = row[at + 3],
				z = row[at + 4],
				halfX = row[at + 5],
				halfZ = row[at + 6],
				turn = row[at + 7],
			}
			plan.country = plan.country or piece.kind == StreetPlan.GROUND
			table.insert(plan.pieces, piece)
			local index = #plan.pieces
			local reachX, reachZ = StreetPlan.reach(piece)
			for cellX = (piece.x - reachX) // CELL, (piece.x + reachX) // CELL do
				for cellZ = (piece.z - reachZ) // CELL, (piece.z + reachZ) // CELL do
					local name = key(cellX, cellZ)
					local cell = plan.cells[name]
					if cell == nil then
						cell = {}
						plan.cells[name] = cell
					end
					table.insert(cell, index)
				end
			end
		end
	end
	return plan
end

-- Half the sides of the upright box round a piece.
function StreetPlan.reach(piece: Piece): (number, number)
	local turn = math.rad(piece.turn)
	local along, across = math.abs(math.cos(turn)), math.abs(math.sin(turn))
	return piece.halfX * along + piece.halfZ * across, piece.halfX * across + piece.halfZ * along
end

-- The pieces that touch the square round a place, in the order in which they are drawn.
function StreetPlan.near(plan: Plan, x: number, z: number, half: number): { number }
	local seen: { [number]: boolean }, found = {}, {}
	for cellX = (x - half) // CELL, (x + half) // CELL do
		for cellZ = (z - half) // CELL, (z + half) // CELL do
			for _, index in plan.cells[key(cellX, cellZ)] or {} do
				if not seen[index] then
					seen[index] = true
					local piece = plan.pieces[index]
					local reachX, reachZ = StreetPlan.reach(piece)
					if math.abs(piece.x - x) < half + reachX and math.abs(piece.z - z) < half + reachZ then
						table.insert(found, index)
					end
				end
			end
		end
	end
	table.sort(found)
	return found
end

-- How far a place is outside a piece, seen from above; 0 on it.
function StreetPlan.gap(piece: Piece, x: number, z: number): number
	local turn = math.rad(piece.turn)
	local dx, dz = x - piece.x, z - piece.z
	local along = math.abs(dx * math.cos(turn) + dz * math.sin(turn)) - piece.halfX
	local across = math.abs(dz * math.cos(turn) - dx * math.sin(turn)) - piece.halfZ
	return Vector2.new(math.max(along, 0), math.max(across, 0)).Magnitude
end

-- Level ground that somebody can stand on.
local function flat(piece: Piece): boolean
	return piece.kind == StreetPlan.FLOOR or piece.kind == StreetPlan.LAWN or piece.kind == StreetPlan.SPAN
end

local function walked(piece: Piece): boolean
	return flat(piece) or piece.kind == StreetPlan.STAIR
end

-- What stands on the rock of an island, and so shows its outline from above.
function StreetPlan.isLand(piece: Piece): boolean
	return piece.kind == StreetPlan.FLOOR or piece.kind == StreetPlan.LAWN or piece.kind == StreetPlan.WATER or piece.kind == StreetPlan.HOUSE
end

-- The height of the street that somebody with their feet here is on. In the open air, between two floors, it is the nearest
-- one around; far from every street it is simply where they are.
function StreetPlan.levelAt(plan: Plan, feet: Vector3): number
	local under, beside, least = -math.huge, feet.Y, math.huge
	for _, index in StreetPlan.near(plan, feet.X, feet.Z, BESIDE) do
		local piece = plan.pieces[index]
		if not walked(piece) then
			continue
		end
		local top = piece.y + piece.rise
		if StreetPlan.gap(piece, feet.X, feet.Z) < 1 then
			if piece.kind == StreetPlan.STAIR then
				if feet.Y > piece.y - STEP_UP and feet.Y < top + STEP_UP then
					under = math.max(under, math.clamp(feet.Y, piece.y, top))
				end
			elseif piece.y <= feet.Y + STEP_UP then
				under = math.max(under, piece.y)
			end
		end
		local gap = math.abs(piece.y - feet.Y)
		if flat(piece) and gap < least then
			beside, least = piece.y, gap
		end
	end
	if feet.Y - under < LONG_DROP then
		return under
	end
	return if least < LONG_DROP then beside else feet.Y
end

-- Which floors lie above and below this level round a place: the nearest of each, or nil.
function StreetPlan.neighbours(plan: Plan, x: number, z: number, level: number): (number?, number?)
	local above: number?, below: number? = nil, nil
	for _, index in StreetPlan.near(plan, x, z, BESIDE) do
		local piece = plan.pieces[index]
		if flat(piece) then
			if piece.y > level + StreetPlan.SAME_LEVEL and (above == nil or piece.y < above) then
				above = piece.y
			elseif piece.y < level - StreetPlan.SAME_LEVEL and (below == nil or piece.y > below) then
				below = piece.y
			end
		end
	end
	return above, below
end

-- Floors from one level to another: 0 on the same one, positive upwards.
function StreetPlan.floors(from: number, to: number): number
	local gap = to - from
	if math.abs(gap) <= StreetPlan.SAME_LEVEL then
		return 0
	end
	return math.sign(gap) * math.max(1, math.round(math.abs(gap) / StreetPlan.STOREY))
end

export type Strip = { above: number?, below: number?, target: "ABOVE" | "BELOW" | "HERE" | nil }

-- The three fields of the level strip. The target fills its own side; the other one says which street is nearest there.
function StreetPlan.strip(level: number, target: number?, above: number?, below: number?): Strip
	local strip: Strip = {
		above = if above then StreetPlan.floors(level, above) else nil,
		below = if below then StreetPlan.floors(level, below) else nil,
		target = nil,
	}
	if target then
		local floors = StreetPlan.floors(level, target)
		if floors > 0 then
			strip.above, strip.target = floors, "ABOVE"
		elseif floors < 0 then
			strip.below, strip.target = floors, "BELOW"
		else
			strip.target = "HERE"
		end
	end
	return strip
end

-- "L0", "L+3", "L−2".
function StreetPlan.floorName(floors: number): string
	return if floors > 0 then `L+{floors}` elseif floors < 0 then `L−{-floors}` else "L0"
end

-- How a piece looks from a level: "HERE" on it, "BELOW" under it, nil when it is not drawn (it would hide the street).
function StreetPlan.shade(piece: Piece, level: number): ("HERE" | "BELOW")?
	if piece.kind == StreetPlan.HOUSE then
		return if level > piece.y - StreetPlan.SAME_LEVEL and level < piece.y + piece.rise - 1 then "HERE" else nil
	end
	if piece.y - StreetPlan.SAME_LEVEL <= level and level <= piece.y + piece.rise + StreetPlan.SAME_LEVEL then
		return "HERE"
	end
	return if piece.y + piece.rise < level then "BELOW" else nil
end

-- A place in the world on a map with this one in its middle, in pixels from there.
function StreetPlan.project(point: Vector3, middle: Vector3, scale: number): Vector2
	return Vector2.new(point.X - middle.X, point.Z - middle.Z) * scale
end

-- The same place, or the nearest one inside a circle, and whether it had to be moved.
function StreetPlan.clip(at: Vector2, radius: number): (Vector2, boolean)
	local far = at.Magnitude
	if far <= radius then
		return at, false
	end
	return at * (radius / far), true
end

-- The angle of a direction on the map, in degrees clockwise from north.
function StreetPlan.heading(direction: Vector3): number
	return math.deg(math.atan2(direction.X, -direction.Z))
end

-- Dots along a line on the ground, `gap` studs apart, not further than `reach` from its start as the crow flies. They are
-- counted from the far end (`left` studs of way ahead), so they stay where they are while the courier walks along them.
function StreetPlan.dots(line: { Vector3 }, left: number, gap: number, reach: number, most: number): { Vector3 }
	local found: { Vector3 } = {}
	local start = line[1]
	if start == nil then
		return found
	end
	local due, done = left % gap, 0
	for index = 2, #line do
		local from, to = line[index - 1], line[index]
		local long = (to - from).Magnitude
		while due <= done + long and long > 0 do
			local at = from:Lerp(to, (due - done) / long)
			if Vector2.new(at.X - start.X, at.Z - start.Z).Magnitude <= reach then
				table.insert(found, at)
				if #found >= most then
					return found
				end
			end
			due += gap
		end
		done += long
	end
	return found
end

return StreetPlan
