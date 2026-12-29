--!strict
-- HomeWard: the ways through the founding block, for Wayfinder. That ward was built before wards had plans, so its ways
-- are written here by hand; the other wards get theirs from the build (WardAtlas).
-- An edge with a phase is a way through the open: the street belongs to DOWN, the covered walks to both.

local HomeWard = { id = "CLOCKGATE" }

local P = Vector3.new

local places = {
	arrival = P(20, 0, 1.5),
	dispatch = P(-6, 0, 6.8),
	mara = P(-6, 0, -6.8),
	street = P(-10, 0, 0),
	launch = P(-34, 0, 0),
	corner = P(-52, 0, 0),
	square = P(-72, 0, -3),
	garden = P(-83.1, 0, -1),
	gardenDrop = P(-84, 0, 6),
	gardenTower = P(-83.1, 0, -18),
	gardenMarket = P(-84, 0, 24),
	shelter = P(4, 0, 0),
	shelterEast = P(8, 0, -7),
	passage = P(8, 0, -16),
	arcadeDoor = P(5.4, 0, -25.4), -- past the column of the upper street
	arcadeEast = P(3.4, 0, -28.9),
	arcadeIn = P(-44, 0, -28.9),
	arcadeTurn = P(-45, 0, -25.7), -- and past the other one
	arcadeWest = P(-51, 0, -25.7),
	laneCorner = P(11, 0, -25.8),
	laneEntry = P(10.4, 0, -29.2), -- between that column and the first post of the lane
	laneFoot = P(8, 0, -34),
	shaftCorner = P(20, 0, -27),
	shaftWest = P(21, 0, -21),
	shaftEast = P(47, 0, -21),
	towerNorth = P(-72, 0, -27),
	tower = P(-72, 0, -16),
	towerSide = P(-69.8, 0, -14.5), -- beside the counter, not through it
	towerFront = P(-69.8, 0, -8.8),
	clock = P(-72, 0, -8.8),
	marketWest = P(-82, 0, 29.4),
	marketFront = P(-74.2, 0, 29.4),
	market = P(-70, 0, 31.4),
	marketEnd = P(-85.4, 0, 31),
	concourse = P(-15, 0, 18), -- the Grand Dispatch Terminal, all of it covered
	hall = P(-15, 0, 36),
	hallWest = P(-30, 0, 34),
	porch = P(-49, 0, 31),
	hallMid = P(-4, 0, 60),
	platform = P(11, 0, 48),
	hallSouth = P(-4, 0, 86),
	bridgeFoot = P(-18, 0, 108),
	stairFoot = P(-10, 0, 44),
	stairHead = P(-41, 22, 44),
	galleryWest = P(-42, 22, 80),
	galleryBridge = P(-42, 22, 110),
	galleryEast = P(20, 22, 110),
	galleryEnd = P(20, 22, 64),
	roof7 = P(-1, 60, 6.8),
	roofEdge = P(-9, 60, 3.2), -- as far as the cafe's own gravity reaches (GT-U07-R1)
	deck = P(-16, 60, 0),
	deckWest = P(-18.6, 60, -12),
	deckNorth = P(-19.5, 60, -17),
	upper = P(-52.5, 60, -16), -- under the bridge's awning, which begins at -49.8: one waits for the turn here (GT-U07-R1)
	bridge = P(-57, 60, -16),
	lookout = P(-75, 60, -16),
}

HomeWard.places = places :: { [string]: Vector3 }

HomeWard.ways = {
	{ "dispatch", "shelter" },
	{ "dispatch", "concourse" },
	{ "shelter", "concourse" },
	{ "concourse", "hall" },
	{ "hall", "hallWest" },
	{ "hallWest", "porch" },
	{ "hall", "stairFoot" },
	{ "stairFoot", "platform" },
	{ "stairFoot", "hallMid" },
	{ "platform", "hallMid" },
	{ "hallMid", "hallSouth" },
	{ "hallSouth", "bridgeFoot" },
	{ "stairFoot", "stairHead" },
	{ "stairHead", "galleryWest" },
	{ "galleryWest", "galleryBridge" },
	{ "galleryBridge", "galleryEast" },
	{ "galleryEast", "galleryEnd" },
	{ "shelter", "mara" },
	{ "dispatch", "shelterEast" },
	{ "shelterEast", "passage" },
	{ "passage", "arcadeDoor" },
	{ "passage", "laneCorner" },
	{ "arcadeDoor", "laneCorner" },
	{ "laneCorner", "laneEntry" },
	{ "laneEntry", "laneFoot" },
	{ "arcadeDoor", "arcadeEast" },
	{ "arcadeEast", "arcadeIn" },
	{ "arcadeIn", "arcadeTurn" },
	{ "arcadeTurn", "arcadeWest" },
	{ "arcadeWest", "towerNorth" },
	{ "towerNorth", "tower" },
	{ "tower", "towerSide" },
	{ "towerSide", "towerFront" },
	{ "towerFront", "clock" },
	{ "tower", "gardenTower" },
	{ "gardenTower", "garden" },
	{ "garden", "gardenDrop" },
	{ "gardenDrop", "gardenMarket" },
	{ "gardenMarket", "marketWest" },
	{ "marketWest", "marketFront" },
	{ "marketFront", "market" },
	{ "marketWest", "marketEnd" },
	{ "laneCorner", "shaftCorner" },
	{ "shaftCorner", "shaftWest" },
	{ "shaftWest", "shaftEast" },
	{ "roof7", "roofEdge" },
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
	{ "square", "marketFront", "DOWN" },
	{ "corner", "porch", "DOWN" },
	{ "porch", "marketFront", "DOWN" },
	{ "roofEdge", "deck", "DOWN" },
	{ "deck", "deckWest", "DOWN" },
	{ "deckWest", "deckNorth", "DOWN" },
	{ "deckNorth", "upper", "DOWN" },
} :: { { string } }

-- Quick ways that gravity itself makes, one direction each.
HomeWard.shortcuts = {
	{ phase = "UP", a = places.launch, b = places.roofEdge },
	{ phase = "DOWN", a = places.deck, b = places.launch },
}

return HomeWard
