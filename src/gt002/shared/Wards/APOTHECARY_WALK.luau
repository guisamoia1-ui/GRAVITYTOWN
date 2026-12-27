--!strict
-- Apothecary Walk: remedies made of things from everywhere. Its work leads into other wards.

return {
	id = "APOTHECARY_WALK",
	district = "HANGING_GARDENS",
	counters = {
		APOTHECARY = { offers = { "TINCTURE" }, host = "Quillon" },
		STILLHOUSE = { offers = { "WIND_CURE" }, host = "Rosalind" },
	},
	contracts = {
		TINCTURE = {
			origin = "APOTHECARY",
			destination = "STILLHOUSE",
			credits = 70,
			reputation = 1,
			oncePerPhase = true,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.tincture", UP = "hint.tincture" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.stillhouse" },
		},
		WIND_CURE = {
			origin = "STILLHOUSE",
			destination = "WIND_HOUSE",
			credits = 170,
			reputation = 2,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.cure.down", UP = "hint.cure.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.wind" },
		},
	},
	quests = {
		-- Three simples from three wards, as every remedy of the Walk begins.
		THREE_SIMPLES = {
			giver = "Quillon",
			needs = { license = "CERTIFIED" },
			steps = { { talk = "Basil" }, { talk = "Marlow" }, { talk = "Gardener" }, { talk = "Quillon" } },
			credits = 220,
			reputation = 2,
		},
	},
	folk = { Pestle = 2, Convalescent = 2 },
	text = {
		["ward.APOTHECARY_WALK"] = "Apothecary Walk",
		["ward.APOTHECARY_WALK.about"] = "Remedies, and the physic garden they grow in",

		["terminal.APOTHECARY"] = "Quillon's Apothecary",
		["terminal.STILLHOUSE"] = "The Stillhouse",

		["contract.TINCTURE"] = "Tincture",
		["contract.TINCTURE.about"] = "To the still, across the physic garden.",
		["contract.WIND_CURE"] = "Cure for Wind",
		["contract.WIND_CURE.about"] = "Down the Herb Lift, to the Wind House.",

		["hint.tincture"] = "Under the glass crossing, then down the cloister on the right.",
		["hint.cure.down"] = "Gravity is DOWN: the open shaft beside the Herb Lift drops you to Kite Green.",
		["hint.cure.up"] = "The stair inside the Herb Lift, at the end of the garden.",

		["quest.THREE_SIMPLES"] = "Three Simples",
		["quest.THREE_SIMPLES.todo.1"] = "Ask Basil, in the Nursery, for feverfew.",
		["quest.THREE_SIMPLES.todo.2"] = "Ask Marlow, on Waterstair, for still water.",
		["quest.THREE_SIMPLES.todo.3"] = "Ask Ollie, on Kite Green, for a leaning leaf.",
		["quest.THREE_SIMPLES.todo.4"] = "Bring them to Quillon.",
		["quest.THREE_SIMPLES.say.0"] = "Half the Walk has flip-sickness and I'm out of everything. I need three simples.",
		["quest.THREE_SIMPLES.say.0.2"] = "Feverfew from Basil, still water from Marlow, and a leaf that leans, from the green.",
		["quest.THREE_SIMPLES.say.1"] = "Feverfew, drawer forty. Take a handful. Quillon always counts wrong.",
		["quest.THREE_SIMPLES.say.2"] = "Still water? Take it from the shady side, right before the flip. There. Don't shake it.",
		["quest.THREE_SIMPLES.say.3"] = "A leaf that leans? They all lean. This one leans the most.",
		["quest.THREE_SIMPLES.say.4"] = "Feverfew, water, leaf. It tastes of nothing and works by lunch. The Walk owes you one.",

		["sign.apothecary"] = "QUILLON  ·  APOTHECARY",
		["sign.stillhouse"] = "THE STILLHOUSE",
		["sign.physic"] = "PHYSIC GARDEN",
		["sign.to.glasshouse"] = "GLASSHOUSE TERRACES",
		["sign.herb.up"] = "HERB LIFT  ·  UP ONLY",
		["sign.herb.down"] = "HERB LIFT  ·  DOWN ONLY",
		["sign.gate.capital"] = "SKY CAPITAL  ·  CLOSED",
		["sign.gate.highline"] = "HIGH LINE  ·  CLOSED",

		["speaker.Quillon"] = "QUILLON",
		["speaker.Rosalind"] = "ROSALIND",
		["speaker.Pestle"] = "WICK",
		["speaker.Convalescent"] = "MISS ORDE",

		["say.receive.POTTED_HERBS"] = "Thyme, rue, and something that bites. Perfect.",
		["say.receive.TINCTURE"] = "Another forty drops of patience. That's what we distil here, mostly.",
		["say.receive.WIND_CURE"] = "For my ears. You'd need it too, if you listened to weather all day.",
		["say.receive.SPRING_WATER"] = "Clear as a promise. It goes in tonight.",

		["say.quillon.talk1"] = "A remedy is three ingredients and a long walk. The walk does most of it.",
		["say.quillon.talk2"] = "Flip-sick? Look at something far away and breathe out when it turns.",
		["say.quillon.talk3"] = "The Capital sends its prescriptions down in verse. I charge extra for those.",
		["say.rosalind.talk1"] = "The still runs both ways. On UP we collect it from the ceiling.",
		["say.rosalind.talk2"] = "Don't lean on the copper.",
		["say.rosalind.talk3"] = "Lavender for sleep, mint for morning, and the brown bottle for couriers.",
		["say.pestle.talk1"] = "I grind. That's the job. You carry. That's yours.",
		["say.pestle.talk2"] = "The High Line used to bring the salts from the harbor. One day it will again.",
		["say.convalescent.talk1"] = "The doctor said fresh air. I said which way is it coming from.",
		["say.convalescent.talk2"] = "I count the flips. It passes the time, and then it passes it back.",
	},
}
