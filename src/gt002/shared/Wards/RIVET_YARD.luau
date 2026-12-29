--!strict
-- Rivet Yard: belts, flywheels and the people who keep them turning, over the square of the bell.

return {
	id = "RIVET_YARD",
	district = "SCRAPMARKET",
	counters = {
		BELT_WORKSHOP = { offers = { "BELT_BUCKLES" }, shop = { "RIVETLINE" }, host = "Dov" },
		RIVET_PANTRY = { offers = { "RIVET_BUCKETS" } },
	},
	contracts = {
		BELT_BUCKLES = {
			origin = "BELT_WORKSHOP",
			destination = "UNDERCOUNTER",
			credits = 100,
			reputation = 1,
			levelHints = { DOWN = "hint.belt_buckles.down", UP = "hint.belt_buckles.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.undercounter" },
		},
		RIVET_BUCKETS = {
			origin = "RIVET_PANTRY",
			destination = "THE_SCALES",
			credits = 110,
			reputation = 1,
			license = "SMUGGLER",
			levelHints = { DOWN = "hint.rivet_buckets.down", UP = "hint.rivet_buckets.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.scales" },
		},
	},
	quests = {
		THE_LONG_BELT = {
			giver = "Dov",
			needs = { license = "SMUGGLER" },
			steps = { { deliver = "BELT_BUCKLES" }, { talk = "Sallow" }, { talk = "Dov" } },
			credits = 100,
			reputation = 1,
		},
	},
	folk = { Smith = 2, Riveter = 2, Beltboy = 2 },
	text = {
		["ward.RIVET_YARD"] = "Rivet Yard",
		["ward.RIVET_YARD.about"] = "Belts, flywheels and hot soup, over the square of the bell",

		["terminal.BELT_WORKSHOP"] = "Belt Workshop",
		["terminal.RIVET_PANTRY"] = "Smiths' Pantry",

		["contract.BELT_BUCKLES"] = "Belt Buckles",
		["contract.BELT_BUCKLES.about"] = "Down to the Undercounter. Forty of them. She counts.",
		["contract.RIVET_BUCKETS"] = "Rivet Buckets",
		["contract.RIVET_BUCKETS.about"] = "Down to The Scales, to be weighed honestly.",

		["hint.belt_buckles.down"] = "Gravity is DOWN: step into the Strap Hoist, at the west landing.",
		["hint.belt_buckles.up"] = "Gravity is UP: take the Strap Stair, covered all the way down.",
		["hint.rivet_buckets.down"] = "Gravity is DOWN: the Awning Drop, over the long bridge, falls to the bazaar.",
		["hint.rivet_buckets.up"] = "Gravity is UP: take the Cloth Walk, covered all the way down.",

		["quest.THE_LONG_BELT"] = "The Long Belt",
		["quest.THE_LONG_BELT.todo.1"] = "Take the Belt Buckles to Bettany once more.",
		["quest.THE_LONG_BELT.todo.2"] = "Ask Old Sallow how old the bell's belt is.",
		["quest.THE_LONG_BELT.todo.3"] = "Tell Dov.",
		["quest.THE_LONG_BELT.say.0"] = "I've made a belt that won't wear out. It'll ruin me. I want to see one that already didn't.",
		["quest.THE_LONG_BELT.say.0.2"] = "Take Bettany her buckles, then ask Sallow how old the strap on the bell is.",
		["quest.THE_LONG_BELT.say.2"] = "That strap? It was old when I came. Never a stitch replaced. Dov's grandmother cut it.",
		["quest.THE_LONG_BELT.say.3"] = "My grandmother! And she never went hungry. Well then. I'll hang the good one in the window.",

		["sign.straphoist.down"] = "STRAP HOIST  ·  DOWN ONLY",
		["sign.awningdrop.down"] = "AWNING DROP  ·  DOWN ONLY",
		["sign.rivetyard"] = "RIVET YARD",
		["sign.beltworkshop"] = "DOV HASK  ·  BELTS",
		["sign.pantry"] = "SMITHS' PANTRY",
		["sign.belt.soon"] = "BELT BRIDGE  ·  CLOSED",

		["speaker.Dov"] = "DOV",
		["speaker.Smith"] = "HOLLIS",
		["speaker.Riveter"] = "GRETA",
		["speaker.Beltboy"] = "NAT",

		["say.dov.pickup"] = "Buckles for Bettany. If it's DOWN, the Hoist drops you at her door.",
		["say.receive.TIN_RECEIPTS"] = "Ah, the lens box. And a lot of old tin. Leave it with me a minute.",

		["say.receive.PATCHED_CANVAS"] = "Hang it over the door. The last one went up with somebody's hat.",

		["say.dov.talk1"] = "It'll outlive you. Bad for business.",
		["say.dov.talk2"] = "A belt's just a road that comes back.",
		["say.dov.talk3"] = "Everything in this yard turns. Best not to lean on anything.",
		["say.smith.talk1"] = "Soup's on. Mind the spoon, it's a rivet.",
		["say.smith.talk2"] = "In here nobody shouts. That's the only rule. Shut the door.",
		["say.riveter.talk1"] = "Four hundred rivets a shift. I hear them in my sleep. They're cheerful.",
		["say.riveter.talk2"] = "On UP we work on the underside. Same yard, different boots.",
		["say.beltboy.talk1"] = "I race the big wheel. The wheel's winning.",
		["say.beltboy.talk2"] = "The bridge east is shut. Dov says soon. Dov always says soon.",
	},
}
