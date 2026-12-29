--!strict
-- Lift Exchange: the foot of the crossing, beside Dropgate: an engine house, a desk, and the shaft of the freight lift.

return {
	id = "LIFT_EXCHANGE",
	district = "THE_DIVIDE",
	counters = {
		EXCHANGE_DESK = { offers = { "RISING_POST" }, host = "Greta" },
		ENGINE_HOUSE = { offers = { "GREASE_AND_CHAIN" }, host = "Brannock" },
	},
	contracts = {
		RISING_POST = { -- the same window as Ballast Orders, the other way up
			origin = "EXCHANGE_DESK",
			destination = "PLAZA_POST",
			credits = 160,
			reputation = 2,
			oncePerPhase = true,
			levelHints = { DOWN = "hint.rising_post.down", UP = "hint.rising_post.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.plazapost" },
		},
		GREASE_AND_CHAIN = {
			origin = "ENGINE_HOUSE",
			destination = "SPAN_GAUGE",
			credits = 120,
			reputation = 1,
			oncePerPhase = true,
			levelHints = { DOWN = "hint.grease_and_chain.down", UP = "hint.grease_and_chain.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.gauge" },
		},
	},
	folk = { Loader = 2, Plimm = 2, Tansy = 3 },
	text = {
		["ward.LIFT_EXCHANGE"] = "Lift Exchange",
		["ward.LIFT_EXCHANGE.about"] = "Neutral ground: where the crossing touches the bottom",

		["terminal.EXCHANGE_DESK"] = "Exchange Desk",
		["terminal.ENGINE_HOUSE"] = "Engine House",

		["contract.RISING_POST"] = "Rising Post",
		["contract.RISING_POST.about"] = "To the Plaza Post at the top. Two shafts while gravity is UP, long stairs while it isn't.",
		["contract.GREASE_AND_CHAIN"] = "Grease and Chain",
		["contract.GREASE_AND_CHAIN.about"] = "To the Gauge House on the bridge. Thane greases on Tuesdays.",

		["hint.rising_post.down"] = "Gravity is DOWN: Exchange Stair, across the bridge, Span Stair. Covered all the way.",
		["hint.rising_post.up"] = "Gravity is UP: the Exchange Drop carries you to the bridge, the Span Drop to the market.",
		["hint.grease_and_chain.down"] = "Gravity is DOWN: the Exchange Stair, west side. Covered all the way up.",
		["hint.grease_and_chain.up"] = "Gravity is UP: step into the Exchange Drop, south side, and rise to the bridge.",

		["sign.exchange"] = "LIFT EXCHANGE  ·  NEUTRAL GROUND",
		["sign.exchangedesk"] = "EXCHANGE  ·  DISPATCH",
		["sign.enginehouse"] = "ENGINE HOUSE",
		["sign.lift.low"] = "FREIGHT LIFT",
		["sign.exchangedrop.up"] = "EXCHANGE DROP  ·  UP ONLY",
		["sign.to.span.up"] = "INSPECTION BRIDGE",
		["sign.to.salvage"] = "SALVAGE YARD",
		["sign.yard.safe"] = "SAFE HERE  ·  TOOLS ON LOAN",
		["sign.yard.limit"] = "RECLAIMER AT WORK  ·  IT TAKES CARGO, NOT COURIERS",
		["sign.to.downtown"] = "DOWNTOWN  ·  DROPGATE",

		["speaker.Greta"] = "GRETA",
		["speaker.Brannock"] = "BRANNOCK",
		["speaker.Tansy"] = "TANSY",
		["speaker.Loader"] = "BIG TOBY",
		["speaker.Plimm"] = "MR. PLIMM",

		["say.receive.BALLAST_ORDERS"] = "From the top desk, and still warm. You fell well, courier.",
		["say.receive.SPAN_LENSES"] = "Not a crack? Then you took the stairs. Nobody takes the stairs. I like you.",
		["say.receive.GREASE_AND_CHAIN"] = "Good grease, this. Uptown makes the tin and Downtown makes the grease. Don't tell either.",

		["say.greta.talk1"] = "I have a queue for up and a queue for down. They're the same people an hour later.",
		["say.greta.talk2"] = "Two cities, one stamp. They couldn't agree on a second one.",
		["say.greta.talk3"] = "If somebody shouts about sides in here I hand them a broom.",
		["say.brannock.talk1"] = "My father ran this engine, and his mother. We've never once agreed which end is the top.",
		["say.brannock.talk2"] = "A lift doesn't care who's on it. It cares how many.",
		["say.brannock.talk3"] = "Hear that? No? That's how it ought to sound.",
		["say.tansy.talk1"] = "It was built to bring lost things back. Nobody told it when to stop.",
		["say.tansy.talk2"] = "Shield when the lamp goes red. Or go up with everything else, it never looks up.",
		["say.tansy.talk3"] = "It took my hat once. Put it on a shelf, very neatly. Number and all.",
		["say.loader.talk1"] = "Lift with the knees. When it's UP, lift with the hat.",
		["say.loader.talk2"] = "Everything heavy in the city's been through these two hands. It says thank you in the morning, my back.",
		["say.plimm.talk1"] = "One up, one down. One up, one down. Don't talk to me. One up...",
		["say.plimm.talk2"] = "Eleven days with nothing in the column. It's in the old book. Nobody's allowed to ask.",
	},
}
