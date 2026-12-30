--!strict
-- Millrace: millers and wheelwrights below the market. Heavy work goes down fast and comes back by the steps.

return {
	id = "MILLRACE",
	district = "OLD_UPTOWN",
	counters = {
		MILL = { offers = { "MILL_FLOUR", "BROKEN_PADDLE" }, host = "Osric" },
		WHEELWRIGHT = { host = "Thea" },
	},
	extraOffers = { MARKET_PIP = { "GRAIN" } },
	contracts = {
		GRAIN = {
			origin = "MARKET_PIP",
			destination = "MILL",
			credits = 80,
			reputation = 1,
			oncePerPhase = true,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.grain", UP = "hint.grain" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.mill" },
		},
		BROKEN_PADDLE = {
			origin = "MILL",
			destination = "WHEELWRIGHT",
			credits = 80,
			reputation = 1,
			oncePerPhase = true,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.paddle.down", UP = "hint.paddle.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.wheelwright" },
		},
		-- The first work that crosses more than one ward: Millrace, the square, Tanner's Steps and Chimney Row.
		MILL_FLOUR = {
			origin = "MILL",
			destination = "BAKERY",
			credits = 260,
			reputation = 2,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.millflour", UP = "hint.millflour" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.bakery" },
		},
	},
	quests = {
		STUCK_WHEEL = {
			giver = "Angler",
			needs = { license = "CERTIFIED" },
			steps = { { talk = "Osric" }, { deliver = "BROKEN_PADDLE" }, { talk = "Angler" } },
			credits = 60,
			reputation = 1,
		},
	},
	folk = { Millhand = 2, Angler = 2 },
	text = {
		["ward.MILLRACE"] = "Millrace",
		["ward.MILLRACE.about"] = "Station Square, the mills on the quay and the foot of the Grand Ascent",

		["terminal.MILL"] = "Osric's Mill",
		["terminal.WHEELWRIGHT"] = "Thea, Wheelwright",

		["contract.GRAIN"] = "Grain for the Mill",
		["contract.GRAIN.about"] = "From Pip's stall to the mill on the quay, below Station Square.",
		["contract.BROKEN_PADDLE"] = "Broken Paddle",
		["contract.BROKEN_PADDLE.about"] = "To the wheelwright, along the quay.",
		["contract.MILL_FLOUR"] = "Flour Run",
		["contract.MILL_FLOUR.about"] = "Three wards: Station Square, the Grand Ascent and the bakery on Chimney Row.",
		["cargo.mill"] = "MILL",
		["cargo.wheelwright"] = "WHEELWRIGHT",

		["hint.grain"] = "Through the station arch to the square, then down the wide stair to the quay.",
		["hint.paddle.down"] = "Along the quay, past the great wheel.",
		["hint.paddle.up"] = "Along the quay, under the arcade all the way.",
		["hint.millflour"] = "Up to Station Square, up the Grand Ascent, then the stair marked Chimney Row.",

		["quest.STUCK_WHEEL"] = "The Quiet Wheel",
		["quest.STUCK_WHEEL.todo.1"] = "Ask Osric at the mill why the small wheel stands still.",
		["quest.STUCK_WHEEL.todo.2"] = "Take the Broken Paddle from the mill to the wheelwright.",
		["quest.STUCK_WHEEL.todo.3"] = "Tell Sissel on the lower race.",
		["quest.STUCK_WHEEL.say.0"] = "Hear that? No. That's the trouble. One wheel has gone quiet and the fish have gone with it.",
		["quest.STUCK_WHEEL.say.0.2"] = "Osric won't hear it from me. He might from somebody with a licence.",
		["quest.STUCK_WHEEL.say.1"] = "She noticed, did she? A paddle cracked at the last turn. Take it down to Thea, it's on the counter.",
		["quest.STUCK_WHEEL.say.3"] = "There. Listen to it. I'll save you the second fish. The first one's mine.",

		["sign.millrace"] = "MILLRACE",
		["sign.station.square"] = "STATION SQUARE",
		["sign.parcel.hall"] = "PARCEL HALL",
		["sign.grand.ascent"] = "THE GRAND ASCENT  ·  UPPER DISTRICT",
		["sign.quay"] = "MILL QUAY",
		["sign.lowrace"] = "LOWER RACE",
		["sign.to.race"] = "LOWER RACE",
		["sign.mill"] = "OSRIC  ·  MILLER",
		["sign.wheelwright"] = "THEA  ·  WHEELWRIGHT",

		["speaker.Osric"] = "OSRIC",
		["speaker.Thea"] = "THEA",
		["speaker.Millhand"] = "HOBB",
		["speaker.Angler"] = "SISSEL",

		["say.receive.GRAIN"] = "Set it by the stones. Smells of dry fields, wherever those are.",
		["say.receive.BROKEN_PADDLE"] = "Third one this month. The wheel wants to turn both ways and only one is right.",
		["say.receive.MILL_FLOUR"] = "All the way from the race! Sit. No, not there, that's hot.",

		["say.osric.talk1"] = "The water runs down on DOWN. On UP it thinks about it.",
		["say.osric.talk2"] = "Two stones, one river, and half the bread in Uptown.",
		["say.osric.talk3"] = "Heavy goes down easy here. It's the coming back that pays.",
		["say.thea.talk1"] = "A wheel is only a wheel if it comes back round.",
		["say.thea.talk2"] = "Oak for the rim, ash for the paddles, patience for the rest.",
		["say.thea.talk3"] = "I built the one at the end of the canal. It took two winters and one argument.",
		["say.millhand.talk1"] = "Mind the canal. It's shallow, but it's honest about being cold.",
		["say.millhand.talk2"] = "The Grain Hoist is faster. Osric says so. Osric never uses it.",
		["say.angler.talk1"] = "When it turns, the fish don't know. That's my hour.",
		["say.angler.talk2"] = "Past the west end there's nothing but sky and warehouses.",
	},
}
