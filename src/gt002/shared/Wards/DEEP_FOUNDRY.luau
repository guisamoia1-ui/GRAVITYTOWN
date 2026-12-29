--!strict
-- Deep Foundry: a bell cast eleven times by a man who knows that nothing is wrong with the old one.

return {
	id = "DEEP_FOUNDRY",
	district = "THE_HOLLOWS",
	counters = {
		BELL_FLOOR = { offers = { "BELL_METAL" }, host = "Garrick" },
		PATTERN_LOFT = { offers = {} },
	},
	extraOffers = { PUMP_HOUSE = { "CASTING_SAND" } },
	contracts = {
		BELL_METAL = {
			origin = "BELL_FLOOR",
			destination = "OLD_SALLOW",
			credits = 340,
			reputation = 3,
			license = "UNDERLORD",
			levelHints = { DOWN = "hint.bell_metal.down", UP = "hint.bell_metal.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.sallow" },
		},
		CASTING_SAND = {
			origin = "PUMP_HOUSE",
			destination = "PATTERN_LOFT",
			credits = 170,
			reputation = 2,
			license = "UNDERLORD",
			levelHints = { DOWN = "hint.casting_sand.down", UP = "hint.casting_sand.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.patternloft" },
		},
		MOULD_FRAMES = {
			origin = "WICK_SHOP",
			destination = "PATTERN_LOFT",
			credits = 100,
			reputation = 1,
			license = "UNDERLORD",
			levelHints = { DOWN = "hint.mould_frames.down", UP = "hint.mould_frames.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.patternloft" },
		},
	},
	folk = { Pourer = 2, Sandboy = 2, Tuner = 2 },
	text = {
		["ward.DEEP_FOUNDRY"] = "Deep Foundry",
		["ward.DEEP_FOUNDRY.about"] = "A hall where one new bell has been cast eleven times",

		["terminal.BELL_FLOOR"] = "Bell Floor",
		["terminal.PATTERN_LOFT"] = "Pattern Loft",

		["contract.BELL_METAL"] = "Bell Metal",
		["contract.BELL_METAL.about"] = "All the way up to Old Sallow, for the rope end. He'll weigh it in his hand and say nothing.",
		["contract.CASTING_SAND"] = "Casting Sand",
		["contract.CASTING_SAND.about"] = "Down to the Pattern Loft. Washed by the sump, dried by the furnace, argued over by everybody.",
		["contract.MOULD_FRAMES"] = "Mould Frames",
		["contract.MOULD_FRAMES.about"] = "Down to the Pattern Loft. For bell number twelve.",
		["cargo.patternloft"] = "PATTERN LOFT",

		["hint.bell_metal.down"] = "Copper Deep, the Sump Stair, the Slag Stair, the Bell Stair. Covered all the way up. Bring a song.",
		["hint.bell_metal.up"] = "Gravity is UP: the Drain, the Overflow, the Slag Chute, the Bell Drop. Four shafts and you are home.",
		["hint.casting_sand.down"] = "Gravity is DOWN: the Drain, east side of the cistern.",
		["hint.casting_sand.up"] = "Gravity is UP: Copper Deep, covered all the way down.",
		["hint.mould_frames.down"] = "Gravity is DOWN: the Ember Flue, west side of the square.",
		["hint.mould_frames.up"] = "Gravity is UP: the Foundry Arch, covered all the way down.",

		["sign.emberflue.up"] = "EMBER FLUE  ·  UP ONLY",
		["sign.drain.up"] = "THE DRAIN  ·  UP ONLY",
		["sign.drain.down"] = "THE DRAIN  ·  DOWN ONLY",
		["sign.foundry.to.lanterns"] = "LANTERN WARD",
		["sign.foundry.to.sump"] = "COPPER SUMP",
		["sign.sump.to.foundry"] = "DEEP FOUNDRY",
		["sign.deepfoundry"] = "DEEP FOUNDRY",
		["sign.bellfloor"] = "BELL FLOOR  ·  G. OUM",
		["sign.patternloft"] = "PATTERN LOFT",

		["speaker.Garrick"] = "GARRICK",
		["speaker.Pourer"] = "BIG ANSEL",
		["speaker.Sandboy"] = "NIB",
		["speaker.Tuner"] = "MISS ORRIN",

		["say.garrick.pickup"] = "It rings if you drop it. So I'll know.",
		["say.receive.BELL_METAL"] = "Hm. Garrick's? ... Hm. The old rope will hold. Leave it there.",
		["say.receive.CASTING_SAND"] = "Fine as flour. If it holds a thumbprint, it holds a bell.",
		["say.receive.MOULD_FRAMES"] = "Straight as a Sunday. Number twelve gets the good ones.",

		["say.garrick.talk1"] = "Perfect bell. Shame about the note.",
		["say.garrick.talk2"] = "Folk say the old one's cracked. I've had my hand on it. I'd rather not say.",
		["say.garrick.talk3"] = "Eleven bells. Every one of them right. None of them is that one.",
		["say.pourer.talk1"] = "You pour in DOWN. We tried it the other way. That's why the ceiling shines.",
		["say.pourer.talk2"] = "The heat's not the hard part. It's waiting to hear it.",
		["say.sandboy.talk1"] = "I sieve it, he looks at it, I sieve it again.",
		["say.sandboy.talk2"] = "If you put your ear to the mould you hear the sea. There isn't one. I checked.",
		["say.tuner.talk1"] = "The old bell's note isn't on my forks. I've stopped asking for a bigger box.",
		["say.tuner.talk2"] = "It sounds a moment before the turn. I've timed it. I don't tell people. They'd want to know what else does.",
	},
}
