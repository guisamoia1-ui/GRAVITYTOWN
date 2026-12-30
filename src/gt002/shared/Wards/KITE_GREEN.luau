--!strict
-- Kite Green: gardens, kites and the people who read the wind for the lifts.

return {
	id = "KITE_GREEN",
	district = "UPPER_DISTRICT",
	counters = {
		KITE_LOFT = { offers = { "KITE_PAPER" }, host = "Anselm" },
		WIND_HOUSE = { offers = { "WIND_REPORT" }, host = "Verity" },
	},
	extraOffers = { NET_LOFT = { "SILK_LINE" } },
	contracts = {
		SILK_LINE = {
			origin = "NET_LOFT",
			destination = "KITE_LOFT",
			credits = 130,
			reputation = 2,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.silk", UP = "hint.silk" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.kites" },
		},
		KITE_PAPER = {
			origin = "KITE_LOFT",
			destination = "WIND_HOUSE",
			credits = 70,
			reputation = 1,
			oncePerPhase = true,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.paper.down", UP = "hint.paper.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.wind" },
		},
		WIND_REPORT = {
			origin = "WIND_HOUSE",
			destination = "ROOFLIGHT",
			credits = 110,
			reputation = 1,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.report.down", UP = "hint.report.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.station" },
		},
	},
	folk = { Gardener = 2, KiteChild = 2 },
	text = {
		["ward.KITE_GREEN"] = "Kite Green",
		["ward.KITE_GREEN.about"] = "Gardens, kites and the readers of the wind",

		["terminal.KITE_LOFT"] = "Anselm's Kite Loft",
		["terminal.WIND_HOUSE"] = "The Wind House",

		["contract.SILK_LINE"] = "Silk Line",
		["contract.SILK_LINE.about"] = "Fine cord for the kite maker, over the viaduct.",
		["contract.KITE_PAPER"] = "Signal Kites",
		["contract.KITE_PAPER.about"] = "Up to the Wind House on Windmill Rise.",
		["contract.WIND_REPORT"] = "Wind Report",
		["contract.WIND_REPORT.about"] = "To Rooflight Station, before the drivers ask for it.",
		["cargo.kites"] = "KITE LOFT",
		["cargo.wind"] = "WIND HOUSE",
		["cargo.station"] = "ROOFLIGHT",

		["hint.silk"] = "Up to Ridge Street, the Ridge Ramp, through the station, then west over the kite viaduct.",
		["hint.paper.down"] = "Across the green and up the windmill steps.",
		["hint.paper.up"] = "Gravity is UP: the updraft at the end of the green carries you to the Rise.",
		["hint.report.down"] = "Gravity is DOWN: the updraft drops you to the green. Then east over the viaduct.",
		["hint.report.up"] = "Down the windmill steps, then back over the kite viaduct to the station.",

		["sign.to.kites"] = "KITE GREEN",
		["sign.kitegreen"] = "KITE GREEN",
		["sign.windmill"] = "WINDMILL RISE",
		["sign.kiteloft"] = "ANSELM  ·  KITES",
		["sign.windhouse"] = "THE WIND HOUSE",
		["sign.updraft.up"] = "UPDRAFT  ·  UP ONLY",
		["sign.updraft.down"] = "UPDRAFT  ·  DOWN ONLY",

		["speaker.Anselm"] = "ANSELM",
		["speaker.Verity"] = "VERITY",
		["speaker.Gardener"] = "OLLIE",
		["speaker.KiteChild"] = "PIPPA",

		["say.receive.SILK_LINE"] = "Feel that. Brannoch's finest. A kite on this line answers back.",
		["say.receive.KITE_PAPER"] = "Red for wait, yellow for wind, teal for go. Thank you, courier.",
		["say.receive.WIND_REPORT"] = "Steady from the west. I'll put it on the board.",

		["say.anselm.talk1"] = "A kite is an anchor that changed its mind.",
		["say.anselm.talk2"] = "On UP the tails hang the wrong way. The children love it.",
		["say.anselm.talk3"] = "The Gardens fly mine from the terraces. Look north from the viaduct.",
		["say.verity.talk1"] = "Wind first, then gravity. People always forget the wind.",
		["say.verity.talk2"] = "The clock tells you when. I tell you how hard.",
		["say.verity.talk3"] = "On a clear day I can read the harbor flags from here.",
		["say.gardener.talk1"] = "Roots down on DOWN, roots down on UP. Good soil and a deep bed.",
		["say.gardener.talk2"] = "The trees lean. You would too.",
		["say.kitechild.talk1"] = "Mine is the red one. It went up and stayed up.",
		["say.kitechild.talk2"] = "If you let go on UP, does the kite fly you?",
	},
}
