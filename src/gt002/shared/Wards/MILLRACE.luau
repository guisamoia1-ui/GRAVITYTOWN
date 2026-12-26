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
	folk = { Millhand = 2, Angler = 2 },
	text = {
		["ward.MILLRACE"] = "Millrace",
		["ward.MILLRACE.about"] = "Mills and wheelwrights on the canals below the market",

		["terminal.MILL"] = "Osric's Mill",
		["terminal.WHEELWRIGHT"] = "Thea, Wheelwright",

		["contract.GRAIN"] = "Grain for the Mill",
		["contract.GRAIN.about"] = "From Pip's stall, down the stair at the end of the market.",
		["contract.BROKEN_PADDLE"] = "Broken Paddle",
		["contract.BROKEN_PADDLE.about"] = "To the wheelwright on the lower race.",
		["contract.MILL_FLOUR"] = "Flour Run",
		["contract.MILL_FLOUR.about"] = "Four wards: up to the square, Tanner's Steps and the bakery on Chimney Row.",
		["cargo.mill"] = "MILL",
		["cargo.wheelwright"] = "WHEELWRIGHT",

		["hint.grain"] = "Behind the stalls, at the west end of the market, the stair goes down.",
		["hint.paddle.down"] = "Gravity is DOWN: the Sluice beside the mill drops you to the lower race.",
		["hint.paddle.up"] = "By the covered steps at the east end of the quay.",
		["hint.millflour"] = "Up to the market, the glass arcade, Tanner's Steps, then the stair to the chimneys.",

		["sign.millrace"] = "MILLRACE",
		["sign.quay"] = "MILL QUAY",
		["sign.lowrace"] = "LOWER RACE",
		["sign.to.race"] = "LOWER RACE",
		["sign.mill"] = "OSRIC  ·  MILLER",
		["sign.wheelwright"] = "THEA  ·  WHEELWRIGHT",
		["sign.sluice.down"] = "THE SLUICE  ·  DOWN ONLY",
		["sign.sluice.up"] = "THE SLUICE  ·  UP ONLY",

		["speaker.Osric"] = "OSRIC",
		["speaker.Thea"] = "THEA",
		["speaker.Millhand"] = "BRAM",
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
		["say.millhand.talk2"] = "The Sluice is faster. Osric says so. Osric never uses it.",
		["say.angler.talk1"] = "When it turns, the fish don't know. That's my hour.",
		["say.angler.talk2"] = "Past the west end there's nothing but sky and warehouses.",
	},
}
