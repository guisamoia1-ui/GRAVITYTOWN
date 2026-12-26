--!strict
-- HomeWard: the ways through the founding block, for Wayfinder. That ward was built before wards had plans, so its ways
-- are written here by hand; the other wards get theirs from the build (WardAtlas).
-- An edge with a phase is a way through the open: the street belongs to DOWN, the covered walks to both.

local HomeWard = { id = "CLOCKGATE" }

local P = Vector3.new

local places = {
	arrival = P(22, 0, 6),
	dispatch = P(0.5, 0, -6.8),
	mara = P(0, 0, 6.8),
	street = P(-10, 0, 0),
	launch = P(-34, 0, 0),
	corner = P(-52, 0, 0),
	square = P(-72, 0, -3),
	garden = P(-84, 0, -4),
	gardenDrop = P(-84, 0, 6),
	gardenTower = P(-84, 0, -18),
	gardenMarket = P(-84, 0, 24),
	shelter = P(4, 0, 0),
	passage = P(8.3, 0, -16),
	arcadeEast = P(5.5, 0, -25.4),
	laneCorner = P(11, 0, -25.8),
	laneEntry = P(11, 0, -30),
	laneFoot = P(8, 0, -34),
	shaftCorner = P(20, 0, -27),
	shaftWest = P(21, 0, -21),
	shaftEast = P(47, 0, -21),
	arcadeWest = P(-50, 0, -28),
	towerNorth = P(-72, 0, -27),
	tower = P(-72, 0, -16),
	clock = P(-72, 0, -10),
	market = P(-70, 0, 31.4),
	marketEnd = P(-85.4, 0, 31),
	roof7 = P(-1, 60, 6.8),
	deck = P(-16, 60, 0),
	deckWest = P(-22, 60, -14),
	upper = P(-47, 60, -16),
	bridge = P(-57, 60, -16),
	lookout = P(-75, 60, -16),
}

HomeWard.places = places :: { [string]: Vector3 }

HomeWard.ways = {
	{ "dispatch", "shelter" },
	{ "shelter", "mara" },
	{ "dispatch", "passage" },
	{ "passage", "laneCorner" }, -- round the post of the upper street
	{ "laneCorner", "arcadeEast" },
	{ "laneCorner", "laneEntry" },
	{ "laneEntry", "laneFoot" },
	{ "arcadeEast", "arcadeWest" },
	{ "arcadeWest", "towerNorth" },
	{ "towerNorth", "tower" },
	{ "tower", "clock" },
	{ "tower", "gardenTower" },
	{ "gardenTower", "garden" },
	{ "garden", "gardenDrop" },
	{ "gardenDrop", "gardenMarket" },
	{ "gardenMarket", "market" },
	{ "gardenMarket", "marketEnd" },
	{ "marketEnd", "market" },
	{ "laneCorner", "shaftCorner" },
	{ "shaftCorner", "shaftWest" },
	{ "shaftWest", "shaftEast" },
	{ "arrival", "shaftWest", "DOWN" },
	{ "upper", "bridge" },
	{ "bridge", "lookout" },
	{ "arrival", "street", "DOWN" },
	{ "dispatch", "street", "DOWN" },
	{ "mara", "street", "DOWN" },
	{ "street", "launch", "DOWN" },
	{ "launch", "corner", "DOWN" },
	{ "corner", "square", "DOWN" },
	{ "square", "garden", "DOWN" },
	{ "square", "clock", "DOWN" },
	{ "square", "market", "DOWN" },
	{ "roof7", "deck", "DOWN" },
	{ "deck", "deckWest", "DOWN" },
	{ "deckWest", "upper", "DOWN" },
} :: { { string } }

-- Quick ways that gravity itself makes, one direction each.
HomeWard.shortcuts = {
	{ phase = "UP", a = places.launch, b = places.deck },
	{ phase = "DOWN", a = places.deck, b = places.launch },
}

return HomeWard
