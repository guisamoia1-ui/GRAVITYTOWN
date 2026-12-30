--!strict
-- Chimney Row: bakers and smiths, and the second way between the square and the Roofline.

return {
	id = "CHIMNEY_ROW",
	district = "UPPER_DISTRICT",
	counters = {
		BAKERY = { offers = { "MORNING_ROLLS" }, host = "Ignace" },
		SMITHY = { offers = { "HOOPS" }, host = "Petra" },
	},
	extraOffers = { MARKET_PIP = { "FLOUR" } },
	contracts = {
		FLOUR = {
			origin = "MARKET_PIP",
			destination = "BAKERY",
			credits = 190,
			reputation = 2,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.flour", UP = "hint.flour" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.bakery" },
		},
		MORNING_ROLLS = {
			origin = "BAKERY",
			destination = "NUMBER_THREE",
			credits = 100,
			reputation = 1,
			oncePerPhase = true,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.rolls", UP = "hint.rolls" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.number3" },
		},
		HOOPS = {
			origin = "SMITHY",
			destination = "HALYARD",
			credits = 160,
			reputation = 2,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.hoops.down", UP = "hint.hoops.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.halyard" },
		},
	},
	folk = { Sweep = 2, RowWalker = 2 },
	text = {
		["ward.CHIMNEY_ROW"] = "Chimney Row",
		["ward.CHIMNEY_ROW.about"] = "Bakers and smiths under the tall chimneys",

		["terminal.BAKERY"] = "Ignace's Bakery",
		["terminal.SMITHY"] = "Petra's Smithy",

		["contract.FLOUR"] = "Flour for the Row",
		["contract.FLOUR.about"] = "From Pip's stall to the bakery, past Tanner's Steps.",
		["contract.MORNING_ROLLS"] = "Morning Rolls",
		["contract.MORNING_ROLLS.about"] = "Warm, to a front door in Laundry Court.",
		["contract.HOOPS"] = "Hoops for Halyard",
		["contract.HOOPS.about"] = "Iron rings for the rope makers on Ridge Street.",
		["cargo.bakery"] = "BAKERY",
		["cargo.halyard"] = "HALYARD",

		["hint.flour"] = "Glass arcade, Tanner's Steps, then the long ramp to the chimneys.",
		["hint.rolls"] = "Down the stair to Ridge Street, east to the dock, then the covered steps to Laundry Court.",
		["hint.hoops.down"] = "Gravity is DOWN: the flue drops you onto the Row. Then the stair to Ridge Street.",
		["hint.hoops.up"] = "Down the covered steps to the Row, then the stair to Ridge Street.",

		["sign.to.chimney"] = "CHIMNEY ROW",
		["sign.chimney"] = "CHIMNEY ROW",
		["sign.stack"] = "STACK WALK",
		["sign.ignace"] = "IGNACE  ·  BAKER",
		["sign.smithy"] = "PETRA  ·  SMITH",
		["sign.flue.up"] = "THE FLUE  ·  UP ONLY",
		["sign.flue.down"] = "THE FLUE  ·  DOWN ONLY",

		["speaker.Ignace"] = "IGNACE",
		["speaker.Petra"] = "PETRA",
		["speaker.Sweep"] = "CORIN",
		["speaker.RowWalker"] = "HETTY",

		["say.receive.FLOUR"] = "On the scale. Good weight. Pip never cheats on flour, only on pears.",
		["say.receive.MORNING_ROLLS"] = "Still warm! You came over the stair, not round it.",
		["say.receive.HOOPS"] = "Petra's hoops. You could hang the bridge from one of these.",

		["say.ignace.talk1"] = "Bread rises twice. Once in the bowl, once when it turns.",
		["say.ignace.talk2"] = "The ovens never go out. The street would lose its way.",
		["say.ignace.talk3"] = "Three streets eat from these two ovens. Four, on Sundays.",
		["say.petra.talk1"] = "Every ring you hold on to was somebody's evening in here.",
		["say.petra.talk2"] = "The anvil is bolted down. The hammer isn't. I learned.",
		["say.petra.talk3"] = "Iron doesn't care which way is down. I like that about iron.",
		["say.sweep.talk1"] = "I sweep them from the top on DOWN and from the bottom on UP.",
		["say.sweep.talk2"] = "The old flue behind the houses is cold. Couriers ride it. I pretend not to see.",
		["say.rowwalker.talk1"] = "Follow the smell of bread and you can't get lost up here.",
		["say.rowwalker.talk2"] = "Before the stairs, we lowered the bread to the Steps in a basket.",
	},
}
