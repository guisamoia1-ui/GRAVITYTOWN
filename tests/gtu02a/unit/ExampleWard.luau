--!strict
-- A ward that exists only in Wards_Test: the same kind of module as src/gt002/shared/Wards/<ID>.luau. The test gives it
-- streets and expects the whole game to know its counters, work, licence, words and place on the map, with no other
-- file changed.
return {
	id = "OBSERVATORY_QUAY",
	district = "SKY_CAPITAL",
	counters = {
		EXAMPLE_DOOR = { offers = { "EXAMPLE_HOME" }, host = "Example" },
		EXAMPLE_LOFT = {},
	},
	extraOffers = { DISPATCH_GROUND = { "EXAMPLE_OUT" } },
	contracts = {
		EXAMPLE_OUT = { origin = "DISPATCH_GROUND", destination = "EXAMPLE_LOFT", credits = 50, reputation = 1, license = "CERTIFIED", cargo = { asset = "CrateMedium" } },
		EXAMPLE_HOME = { origin = "EXAMPLE_DOOR", destination = "DISPATCH_GROUND", credits = 60, reputation = 1, oncePerPhase = true, cargo = { asset = "CrateMedium" } },
	},
	folk = { Example = 1 },
	text = {
		["ward.OBSERVATORY_QUAY"] = "Example Quay",
		["terminal.EXAMPLE_LOFT"] = "Example Loft",
		["terminal.EXAMPLE_DOOR"] = "Example Door",
	},
}
