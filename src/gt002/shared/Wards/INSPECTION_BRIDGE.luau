--!strict
-- Inspection Bridge: half way down the crossing, between its counterweights. Everything that passes is weighed by Thane.

return {
	id = "INSPECTION_BRIDGE",
	district = "THE_DIVIDE",
	counters = {
		SPAN_GAUGE = { offers = { "SPAN_LENSES" }, host = "Thane" },
	},
	contracts = {
		SPAN_LENSES = { -- pays for the quiet way: a jump into the shaft costs condition
			origin = "SPAN_GAUGE",
			destination = "ENGINE_HOUSE",
			credits = 130,
			reputation = 1,
			oncePerPhase = true,
			kind = "FRAGILE",
			levelHints = { DOWN = "hint.span_lenses", UP = "hint.span_lenses" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.enginehouse" },
		},
	},
	folk = { Greaser = 2 },
	text = {
		["ward.INSPECTION_BRIDGE"] = "Inspection Bridge",
		["ward.INSPECTION_BRIDGE.about"] = "Neutral ground: a bridge that weighs whatever crosses it",

		["terminal.SPAN_GAUGE"] = "Gauge House",

		["contract.SPAN_LENSES"] = "Span Lenses",
		["contract.SPAN_LENSES.about"] = "Glass for the Engine House. The Exchange Stair is slow, covered and kind to glass.",
		["cargo.enginehouse"] = "ENGINE HOUSE",
		["hint.span_lenses"] = "The Exchange Stair, west end of the bridge. No falls, no cracks.",

		["sign.span"] = "INSPECTION BRIDGE",
		["sign.gauge"] = "GAUGE HOUSE  ·  WEIGHED BOTH WAYS",
		["sign.spandrop.up"] = "SPAN DROP  ·  UP ONLY",
		["sign.exchangedrop.down"] = "EXCHANGE DROP  ·  DOWN ONLY",
		["sign.to.exchange"] = "LIFT EXCHANGE  ·  DOWNTOWN",
		["sign.to.market"] = "BRIDGE MARKET  ·  UPTOWN",

		["speaker.Thane"] = "THANE",
		["speaker.Greaser"] = "NELL",

		["say.receive.WEIGHT_SLIPS"] = "Signed, dated, and dry. You came by the shaft, then. I can tell by the hair.",

		["say.thane.talk1"] = "Every parcel weighs the same both ways. People find that harder to believe than gravity.",
		["say.thane.talk2"] = "Those weights outside hold up two cities. I grease them on Tuesdays.",
		["say.thane.talk3"] = "I stand exactly in the middle. I measured. My chair is Uptown and my kettle is Downtown.",
		["say.greaser.talk1"] = "I start at one end, and when I get to the other the first end needs paint.",
		["say.greaser.talk2"] = "On UP it drips on the sky. Nobody's complained.",
	},
}
