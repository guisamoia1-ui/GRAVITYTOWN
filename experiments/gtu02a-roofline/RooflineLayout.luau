--!strict
-- RooflineLayout: the grey-box plan of the first crossing to the Upper District, as data (GT-U02.A preflight).
-- EXPERIMENT: it is loaded only by roofline-blockout.project.json and is never part of a build of the town.
--
-- Two frames. The crossing uses world coordinates, next to Clockgate. The ward has its own: u runs along Ridge Street,
-- away from the square; v runs across it (+v is north); y counts from the deck of Windlass Dock (world y 90).
-- The ward turns 18 degrees north, so from Roof 7 and the lookout the white capital stays in view beside it.
--
-- The rule of the town holds everywhere: what is covered is a stable zone, what is open ends in a net above and below.

export type Kind = "FLOOR" | "WALL" | "HOUSE" | "SHOP" | "ROOF" | "NET" | "RAIL" | "RAMP" | "PIER" | "LANDMARK" | "GATE" | "ZONE" | "CHECKPOINT" | "ANCHOR"
export type Piece = { kind: Kind, name: string, cframe: CFrame, size: Vector3 }

local TURN = math.rad(18)
local WARD_ORIGIN = Vector3.new(-146, 90, -24)
local along = Vector3.new(-math.cos(TURN), 0, -math.sin(TURN))
local WARD = CFrame.fromMatrix(WARD_ORIGIN, along, Vector3.yAxis, along:Cross(Vector3.yAxis))

local RAIL_HEIGHT, SLAB = 3.5, 1

local Layout = {}
Layout.WardFrame = WARD
Layout.DockHeight = 90

local pieces: { Piece } = {}
Layout.Pieces = pieces

local function add(kind: Kind, name: string, frame: CFrame, a: Vector3, b: Vector3)
	local low = Vector3.new(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z))
	local high = Vector3.new(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z))
	table.insert(pieces, { kind = kind, name = name, cframe = frame * CFrame.new((low + high) / 2), size = high - low })
end

-- A frame with shorthands: x (or u), then z (or v), always from-to.
local function builder(frame: CFrame)
	local b = {}
	function b.box(kind: Kind, name: string, x0: number, x1: number, y0: number, y1: number, z0: number, z1: number)
		add(kind, name, frame, Vector3.new(x0, y0, z0), Vector3.new(x1, y1, z1))
	end
	function b.floor(name: string, x0: number, x1: number, y: number, z0: number, z1: number)
		b.box("FLOOR", name, x0, x1, y - SLAB, y, z0, z1)
	end
	-- A roof and the stable zone under it.
	function b.cover(name: string, x0: number, x1: number, y: number, height: number, z0: number, z1: number)
		b.box("ROOF", name, x0, x1, y + height, y + height + SLAB, z0, z1)
		b.box("ZONE", name, x0, x1, y - 1, y + height, z0, z1)
	end
	function b.net(name: string, x0: number, x1: number, y: number, z0: number, z1: number)
		b.box("NET", name, x0, x1, y, y + 0.5, z0, z1)
	end
	-- A vertical net or a rail between two points of the plan.
	function b.curtain(kind: Kind, name: string, x0: number, z0: number, x1: number, z1: number, y0: number, y1: number)
		local thick = 0.4
		local wide = if x0 == x1 then thick / 2 else 0
		local deep = if z0 == z1 then thick / 2 else 0
		b.box(kind, name, math.min(x0, x1) - wide, math.max(x0, x1) + wide, y0, y1, math.min(z0, z1) - deep, math.max(z0, z1) + deep)
	end
	function b.rail(name: string, x0: number, z0: number, x1: number, z1: number, y: number)
		b.curtain("RAIL", name, x0, z0, x1, z1, y, y + RAIL_HEIGHT)
	end
	-- A walkable slope from (x0, y0, z0) to (x1, y1, z1), measured on its centre line.
	function b.ramp(name: string, x0: number, y0: number, z0: number, x1: number, y1: number, z1: number, width: number)
		local from, to = frame * Vector3.new(x0, y0, z0), frame * Vector3.new(x1, y1, z1)
		local cframe = CFrame.lookAt(from, to) * CFrame.new(0, -SLAB / 2, -(to - from).Magnitude / 2)
		table.insert(pieces, { kind = "RAMP", name = name, cframe = cframe, size = Vector3.new(width, SLAB, (to - from).Magnitude) })
	end
	function b.at(kind: Kind, name: string, x: number, y: number, z: number, size: Vector3)
		table.insert(pieces, { kind = kind, name = name, cframe = frame * CFrame.new(x, y, z), size = size })
	end
	return b
end

-- The crossing, in world coordinates --------------------------------------------------------------------------------

local w = builder(CFrame.identity)
local DOCK = Layout.DockHeight

-- Clockgate's rail opens in two places, and the lookout's parapet in one.
w.rail("BelvedereRailNorth", -87.4, -44, -87.4, -22, 0)
w.rail("BelvedereRailMiddle", -87.4, -16, -87.4, 2, 0)
w.rail("BelvedereRailSouth", -87.4, 10, -87.4, 44, 0)
w.rail("LookoutParapetNorth", -79.2, -23.5, -79.2, -19, 60)
w.rail("LookoutParapetSouth", -79.2, -13, -79.2, -8.5, 60)

-- Windlass Tower: the covered stair. Three laps; level 60 meets the lookout, level 90 meets the dock.
local TX, TZ, HALF, LANE = -112, -24.5, 12, 5
local INNER = HALF - 1
do
	local x0, x1, z0, z1 = TX - HALF, TX + HALF, TZ - HALF, TZ + HALF
	w.floor("TowerGround", x0, x1, 0, z0, z1)
	w.box("ZONE", "WindlassTower", x0, x1, -1, DOCK + 12, z0, z1)
	w.box("ROOF", "WindlassTower", x0 - 2, x1 + 2, DOCK + 12, DOCK + 13, z0 - 2, z1 + 2)
	w.box("WALL", "TowerNorth", x0, x1, 0, DOCK + 12, z0, z0 + 1)
	w.box("WALL", "TowerSouth", x0, x1, 0, DOCK + 12, z1 - 1, z1)
	-- West wall, open at the dock.
	w.box("WALL", "TowerWestLow", x0, x0 + 1, 0, DOCK, z0, z1)
	w.box("WALL", "TowerWestHigh", x0, x0 + 1, DOCK + 9, DOCK + 12, z0, z1)
	w.box("WALL", "TowerWestSide", x0, x0 + 1, DOCK, DOCK + 9, z0, -30)
	w.box("WALL", "TowerWestSide2", x0, x0 + 1, DOCK, DOCK + 9, -18, z1)
	-- East wall, open at the footbridge (y 0) and at the gallery (y 60).
	local function eastWall(name: string, y0: number, y1: number, open0: number?, open1: number?)
		if open0 and open1 then
			w.box("WALL", name .. "A", x1 - 1, x1, y0, y1, z0, open0)
			w.box("WALL", name .. "B", x1 - 1, x1, y0, y1, open1, z1)
		else
			w.box("WALL", name, x1 - 1, x1, y0, y1, z0, z1)
		end
	end
	eastWall("TowerEastDoor", 0, 9, -22, -16)
	eastWall("TowerEastMiddle", 9, 60)
	eastWall("TowerEastGallery", 60, 69, -18.5, -13.5)
	eastWall("TowerEastHigh", 69, DOCK + 12)
	-- The shaft in the middle is the place of the cargo lift: walled now, a machine later.
	local shaft = INNER - LANE
	w.box("WALL", "LiftShaft", TX - shaft, TX + shaft, 0, DOCK - 1, TZ - shaft, TZ + shaft)
	local c = INNER - LANE / 2
	local corners = { { TX + c, TZ + c }, { TX - c, TZ + c }, { TX - c, TZ - c }, { TX + c, TZ - c } }
	local RISE = 7.5
	for step = 0, 11 do
		local from, to = corners[step % 4 + 1], corners[(step + 1) % 4 + 1]
		local y0, y1 = step * RISE, (step + 1) * RISE
		local direction = Vector3.new(to[1] - from[1], 0, to[2] - from[2]).Unit
		local a = Vector3.new(from[1], 0, from[2]) + direction * (LANE / 2)
		local b = Vector3.new(to[1], 0, to[2]) - direction * (LANE / 2)
		w.ramp(`Stair{step}`, a.X, y0, a.Z, b.X, y1, b.Z, LANE)
		if step < 11 then
			w.floor(`Landing{step}`, to[1] - LANE / 2, to[1] + LANE / 2, y1, to[2] - LANE / 2, to[2] + LANE / 2)
		end
	end
	-- The hall at the top: a floor with the last flight coming up through it, on the east side.
	w.floor("TowerHallWest", x0, x1 - 1 - LANE, DOCK, z0, z1)
	w.floor("TowerHallNorth", x1 - 1 - LANE, x1, DOCK, z0, TZ - shaft - LANE)
	w.floor("TowerHallSouth", x1 - 1 - LANE, x1, DOCK, TZ + shaft, z1)
	w.rail("TowerHallRail", x1 - 1 - LANE, TZ - shaft, x1 - 1 - LANE, TZ + shaft - 0.5, DOCK)
	for _, corner in { { x0 + 2, z0 + 2 }, { x1 - 2, z0 + 2 }, { x0 + 2, z1 - 2 }, { x1 - 2, z1 - 2 } } do
		w.box("PIER", "TowerLeg", corner[1] - 2, corner[1] + 2, -140, -1, corner[2] - 2, corner[2] + 2)
	end
	w.box("LANDMARK", "WindlassSpire", TX - 5, TX + 5, DOCK + 13, DOCK + 34, TZ - 5, TZ + 5)
end

-- Footbridge from the garden walk to the tower, and the gallery from the lookout.
w.floor("Footbridge", -100, -87.9, 0, -22, -16)
w.cover("Footbridge", -100, -87.4, 0, 9.5, -22, -16)
w.rail("FootbridgeNorth", -100, -22, -87.4, -22, 0)
w.rail("FootbridgeSouth", -100, -16, -87.4, -16, 0)
w.floor("Gallery", -100, -79.4, 60, -19, -13)
w.cover("Gallery", -100, -79.0, 60, 9, -19, -13)
w.rail("GalleryNorth", -100, -19, -79.4, -19, 60)
w.rail("GallerySouth", -100, -13, -79.4, -13, 60)

-- The Drop: one column for both directions. Up from the garden walk to the dock, down from the dock to the net.
local WEST, EAST, NORTH, SOUTH = -124, -88, -12.5, 22
w.net("DropFloor", WEST, EAST + 0.1, -0.5, NORTH, SOUTH)
w.net("DropCeiling", WEST, EAST + 0.1, DOCK + 12, NORTH, SOUTH)
w.curtain("NET", "DropSouth", WEST, SOUTH, EAST, SOUTH, 0, DOCK + 12)
w.curtain("NET", "DropWest", WEST, NORTH, WEST, SOUTH, 0, DOCK - 1)
w.curtain("NET", "DropEast", EAST, NORTH, EAST, SOUTH, 10.7, DOCK + 12)
w.curtain("NET", "DropNorth", -100, NORTH, EAST, NORTH, 0, DOCK + 12)
for index, z in { -2, 6, 14 } do
	w.at("ANCHOR", `DROP_LOW_{index}`, -90.5, 4.5, z, Vector3.one)
	w.at("ANCHOR", `DROP_DOCK_{index}`, WEST + 0.6, DOCK + 4.5, z, Vector3.one)
end

-- Windlass Dock.
w.floor("Dock", -146, WEST, DOCK, -36.5, SOUTH)
w.cover("Dock", -146, WEST, DOCK, 12, -36.5, SOUTH)
w.rail("DockSouth", -146, SOUTH, WEST, SOUTH, DOCK)
w.rail("DockNorth", -146, -36.5, WEST, -36.5, DOCK)
w.rail("DockWest", -146, -12, -146, SOUTH, DOCK)
w.rail("DockEastNorth", WEST, NORTH, WEST, 2, DOCK)
w.rail("DockEastSouth", WEST, 10, WEST, SOUTH, DOCK)
-- A covered place next to the void needs a net from the rail to the roof. Without it, whoever flies in under the roof goes
-- on over the rail and out into the sky (found by the probe).
local function closeToRoof(name: string, x0: number, z0: number, x1: number, z1: number, y: number, height: number)
	w.curtain("NET", name, x0, z0, x1, z1, y + RAIL_HEIGHT, y + height)
end
closeToRoof("DockNetSouth", -146, SOUTH, WEST, SOUTH, DOCK, 12)
closeToRoof("DockNetNorth", -146, -36.5, WEST, -36.5, DOCK, 12)
closeToRoof("DockNetWest", -146, -12, -146, SOUTH, DOCK, 12)
for side, z in { -22, -16 } do
	closeToRoof(`FootbridgeNet{side}`, -100, z, -87.4, z, 0, 9.5)
end
for side, z in { -19, -13 } do
	closeToRoof(`GalleryNet{side}`, -100, z, -79.4, z, 60, 9)
end
w.at("CHECKPOINT", "CP_WINDLASS_DOCK", -135, DOCK + 0.1, -4, Vector3.new(8, 0.2, 8))
for _, z in { -30, 16 } do
	w.box("PIER", "DockPier", -139, -131, -140, DOCK - 1, z - 4, z + 4)
end

-- The ward, in its own frame ----------------------------------------------------------------------------------------

local r = builder(WARD)
local B0, B1 = 0, 104 -- Chandlers' Bridge
local S0, S1, STREET = 118, 246, 6 -- Ridge Street
local EAVES = 22

-- Chandlers' Bridge: covered lane in the middle, open balconies with rings at both sides, shops on brackets.
r.floor("Bridge", B0 - 5, B1, 0, -11, 11)
r.cover("Bridge", B0 - 2, B1, 0, 11, -5, 5)
r.net("BridgeNetNorth", B0 + 3, B1, 14, 5, 11)
r.net("BridgeNetSouth", B0 - 4, B1, 14, -11, -5)
for side = -1, 1, 2 do
	local first = if side == 1 then B0 + 3 else B0 - 4 -- the dock ends at an angle to the bridge
	r.curtain("NET", `BridgeSide{side}`, first, 11 * side, B1, 11 * side, RAIL_HEIGHT, 14)
	r.rail(`BridgeRail{side}`, first, 11 * side, if side == 1 then 29 else B1, 11 * side, 0)
	for u = 12, 96, 21 do
		r.at("ANCHOR", `BRIDGE_{u}_{side}`, u, 4.5, 10.2 * side, Vector3.one)
	end
end
r.rail("BridgeRailNorthB", 35, 11, B1, 11, 0)
-- Halyard & Daughter, rope makers: the first interior and the first address of the ward.
r.floor("HalyardFloor", 20, 44, 0, 11, 25)
r.cover("HalyardPorch", 29, 35, 0, 10, 5, 11)
r.cover("Halyard", 20, 44, 0, 13, 11, 25)
r.box("SHOP", "HalyardBack", 20, 44, 0, 13, 24, 25)
r.box("SHOP", "HalyardEast", 20, 21, 0, 13, 11, 25)
r.box("SHOP", "HalyardWest", 43, 44, 0, 13, 11, 25)
r.box("SHOP", "HalyardFrontA", 21, 29, 0, 13, 11.4, 12)
r.box("SHOP", "HalyardFrontB", 35, 43, 0, 13, 11.4, 12)
r.box("SHOP", "HalyardCounter", 26, 38, 0, 3, 19, 21)
r.box("HOUSE", "BridgeHouseSouth", 50, 72, -2, 18, -23, -11.4)
r.box("HOUSE", "BridgeHouseNorth", 72, 92, -2, 15, 11.4, 22)
for u = 14, 98, 28 do
	r.box("PIER", "BridgePier", u - 4, u + 4, -230, -1, -8, 8)
end

-- Up the last slope into the street.
r.ramp("RidgeSlope", B1, 0, 0, S0, STREET, 0, 22)
r.cover("RidgeSlope", B1, S0 + 6, 0, 17, -12, 12)
r.curtain("RAIL", "SlopeNorth", B1, 11, S0, 11, 0, 17)
r.curtain("RAIL", "SlopeSouth", B1, -11, S0, -11, 0, 17)

-- Ridge Street: open in the middle, covered arcades at both sides, houses behind them.
r.floor("Street", S0, 276, STREET, -28, 28)
local gaps = { [1] = { 160, 168 }, [-1] = { 200, 208 } } -- Cooper's Cut (north) and the way into Laundry Court (south)
for side = -1, 1, 2 do
	r.cover(`Arcade{side}`, S0 + 6, S1, STREET, 10, math.min(7 * side, 12 * side), math.max(7 * side, 12 * side))
	local gap = gaps[side]
	local v0, v1 = math.min(12 * side, 28 * side), math.max(12 * side, 28 * side)
	local function row(from: number, to: number, heights: { number })
		local step = (to - from) / #heights
		for index, height in heights do
			r.box("HOUSE", `House{side}_{from}_{index}`, from + step * (index - 1), from + step * index, STREET, STREET + height, v0, v1)
		end
	end
	if side == 1 then
		row(S0, gap[1], { 24, 30, 26 })
		row(gap[2], S1, { 32, 25, 28, 24 })
	else
		row(S0, gap[1], { 28, 24, 32, 26, 25 })
		row(gap[2], S1, { 27, 30 })
	end
	r.cover(`Lane{side}`, gap[1], gap[2], STREET, 11, v0, v1)
	r.box("HOUSE", `LaneOver{side}`, gap[1], gap[2], STREET + 12, STREET + 24, v0, v1)
end
r.cover("CrossingMiddle", 186, 192, STREET, 10, -7, 7)
r.net("StreetNetEast", S0 + 6, 174, STREET + EAVES, -12, 12)
r.net("StreetNetWest", 192, S1 + 6, STREET + EAVES, -12, 12)
-- Nets have to touch each other and the houses: the probe got out through every gap that was left between two of them.
r.curtain("NET", "StreetNetEnd", S0 + 6, -12, S0 + 6, 12, 17, STREET + EAVES)
for index, u in { 130, 150, 170, 214, 236 } do
	r.at("ANCHOR", `RIDGE_{index}`, u, STREET + 4.5, if index % 2 == 0 then -5.6 else 5.6, Vector3.one)
end

-- Weathervane Walk: the raised link over the street, reached by stairs from both courts, or through the skylight.
local WALK = STREET + 26
r.floor("Walk", 186, 192, WALK, -34, 34)
r.cover("Walk", 186, 192, WALK, 10, -34, 34)
r.rail("WalkWestA", 192, -30, 192, 30, WALK)
r.rail("WalkEastA", 186, -34, 186, -5, WALK)
r.rail("WalkEastB", 186, 5, 186, 34, WALK)
-- Covered and next to the void, like the dock: closed from the rail to the roof, but for the way in from the skylight.
r.curtain("NET", "WalkWestNet", 192, -28, 192, 28, STREET + EAVES, WALK + 10)
r.curtain("NET", "WalkEastNetA", 186, -34, 186, -5, WALK + RAIL_HEIGHT, WALK + 10)
r.curtain("NET", "WalkEastNetB", 186, 5, 186, 34, WALK + RAIL_HEIGHT, WALK + 10)
for side = -1, 1, 2 do
	r.curtain("NET", `WalkEnd{side}`, 186, 34 * side, 192, 34 * side, WALK, WALK + 10)
	r.curtain("NET", `StairInside{side}`, 192, 28 * side, 236, 28 * side, STREET + 24, WALK + 10)
end
r.net("SkylightNet", 172, 186, WALK + 10, -12, 12)
r.curtain("NET", "SkylightEast", 174, -12, 174, 12, STREET + EAVES, WALK + 10)
r.curtain("NET", "SkylightNorth", 174, 12, 186, 12, STREET + EAVES, WALK + 10)
r.curtain("NET", "SkylightSouth", 174, -12, 186, -12, STREET + EAVES, WALK + 10)

-- Two courts behind the houses. Both have a covered side, a net above and a client.
local function court(name: string, side: number, u0: number, u1: number, stairFrom: number)
	local v0, v1 = math.min(28 * side, 62 * side), math.max(28 * side, 62 * side)
	r.floor(name, u0, u1, STREET, v0, v1)
	-- Two lanes against the houses: the stair in the inner one, the covered pavement beside it, never under it.
	local a, b = math.min(28 * side, 34 * side), math.max(28 * side, 34 * side)
	local c, d = math.min(34 * side, 40 * side), math.max(34 * side, 40 * side)
	r.cover(`{name}Pavement`, u0, u1, STREET, 10, c, d)
	r.cover(`{name}LaneEnd`, u0, 186, STREET, 10, a, b)
	r.cover(`{name}StairFoot`, stairFrom, u1, STREET, 10, a, b)
	r.net(`{name}Net`, u0, u1, STREET + EAVES, math.min(34 * side, 62 * side), math.max(34 * side, 62 * side))
	r.net(`{name}NetEast`, u0, 186, STREET + EAVES, a, b)
	r.net(`{name}NetWest`, stairFrom, u1, STREET + EAVES, a, b)
	r.curtain("NET", `{name}Back`, u0, 62 * side, u1, 62 * side, STREET, STREET + EAVES)
	r.curtain("NET", `{name}SideA`, u0, v0, u0, v1, STREET, STREET + EAVES)
	r.curtain("NET", `{name}SideB`, u1, v0, u1, v1, STREET, STREET + EAVES)
	-- The covered stair to Weathervane Walk.
	r.ramp(`{name}Stair`, stairFrom, STREET, 31 * side, 192, WALK, 31 * side, 5)
	r.box("ZONE", `{name}Stair`, 186, stairFrom, STREET - 1, WALK + 10, a, b)
	r.box("ROOF", `{name}Stair`, 192, stairFrom, WALK + 10, WALK + 11, a, b)
	r.curtain("RAIL", `{name}StairWall`, 192, 34 * side, stairFrom, 34 * side, STREET + 11, WALK + 10)
end
court("CoopersCut", 1, 140, 250, 236)
court("LaundryCourt", -1, 140, 250, 236)
r.box("SHOP", "NumberThree", 144, 160, STREET, STREET + 18, 48, 61) -- a home: the door is the address
r.cover("NumberThreePorch", 148, 156, STREET, 9, 40, 48)
r.box("LANDMARK", "Cistern", 206, 222, STREET, STREET + 34, -58, -42)
r.box("SHOP", "NetLoft", 150, 176, STREET, STREET + 16, -61, -50)
r.cover("NetLoftPorch", 160, 168, STREET, 9, -50, -40)

-- Rooflight Station: the end of the street, the second interior, and the two roads that are not built yet.
r.net("StationNet", S1, 276, STREET + EAVES, -28, -12)
r.net("StationNet2", S1, 276, STREET + EAVES, 12, 28)
r.cover("Station", S1, 276, STREET, 18, -16, 16)
r.box("SHOP", "StationBack", 275, 276, STREET, STREET + 18, -16, 16)
r.box("SHOP", "StationCounter", 266, 269, STREET, STREET + 3, -7, 7)
r.box("LANDMARK", "RooflightSpire", 262, 274, STREET + 19, STREET + 52, -6, 6)
r.box("GATE", "ToHangingGardens", 256, 268, STREET, STREET + 12, 27, 28)
r.box("GATE", "ToCloudHarbor", 256, 268, STREET, STREET + 12, -28, -27)
for side = -1, 1, 2 do
	r.curtain("NET", `StationSide{side}`, S1, 28 * side, 276, 28 * side, STREET, STREET + EAVES)
	r.curtain("NET", `StationEnd{side}`, 276, math.min(16 * side, 28 * side), 276, math.max(16 * side, 28 * side), STREET, STREET + EAVES)
end
r.at("CHECKPOINT", "CP_ROOFLIGHT_STATION", 256, STREET + 0.1, 0, Vector3.new(8, 0.2, 8))
r.at("CHECKPOINT", "CP_RIDGE_STREET", 121, STREET + 0.1, 0, Vector3.new(5, 0.2, 10))
for u = 128, 268, 28 do
	for side = -1, 1, 2 do
		r.box("PIER", "StreetPier", u - 5, u + 5, -230, STREET - 1, 18 * side - 5, 18 * side + 5)
	end
end
for _, u in { 150, 190, 228 } do
	for side = -1, 1, 2 do
		r.box("PIER", "CourtPier", u - 4, u + 4, -230, STREET - 1, 52 * side - 4, 52 * side + 4)
	end
end

-- Points of the route, for the probe and the maps. World coordinates, on the floor.
local function ward(u: number, y: number, v: number): Vector3
	return WARD * Vector3.new(u, y, v)
end
Layout.Points = {
	DISPATCH = Vector3.new(0.5, 0, -5),
	GARDEN_WALK = Vector3.new(-84, 0, -19),
	DROP_LOW = Vector3.new(-93, 0, 6),
	TOWER_DOOR = Vector3.new(-102.5, 0, -19),
	LOOKOUT = Vector3.new(-76, 60, -16),
	DOCK_GATE = Vector3.new(-127, 90, 6),
	DOCK = Vector3.new(-135, 90, -20),
	BRIDGE_START = ward(4, 0, 0),
	HALYARD = ward(32, 0, 16),
	BRIDGE_END = ward(102, 0, 0),
	STREET_START = ward(121, STREET, 0),
	NUMBER_THREE = ward(152, STREET, 45),
	NET_LOFT = ward(164, STREET, -47),
	SKYLIGHT = ward(179, STREET, 0),
	WALK = ward(189, WALK, 0),
	STATION = ward(260, STREET, 0),
}

-- What the world's limits would have to allow. Proposal: one box per ward instead of one box for everything.
Layout.Bounds = {
	CLOCKGATE = { min = Vector3.new(-90, -100, -90), max = Vector3.new(90, 120, 90) },
	ROOFLINE = { min = Vector3.new(-450, -10, -190), max = Vector3.new(-86, 160, 60) },
}

return Layout
