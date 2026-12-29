--!strict
-- Freight Vaults: where the railway kept what nobody came for, and a keeper who has found the key and left it where it was.

return {
	id = "FREIGHT_VAULTS",
	district = "BLACK_RAIL",
	counters = {
		KEY_DESK = { offers = { "SAFE_DOOR", "VAULT_LEDGER" }, host = "Imke" },
		TALLY_CAGE = { offers = {} },
	},
	contracts = {
		NIGHT_WAYBILL = {
			origin = "YARD_OFFICE",
			destination = "KEY_DESK",
			credits = 110,
			reputation = 1,
			oncePerPhase = true,
			license = "ENFORCER",
			levelHints = { DOWN = "hint.night_waybill", UP = "hint.night_waybill" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.keydesk" },
		},
		VAULT_LEDGER = {
			origin = "KEY_DESK",
			destination = "UNDERCOUNTER",
			credits = 280,
			reputation = 3,
			license = "ENFORCER",
			levelHints = { DOWN = "hint.vault_ledger.down", UP = "hint.vault_ledger.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.undercounter" },
		},
		CRANE_CHAIN = {
			origin = "BOLT_STORE",
			destination = "TALLY_CAGE",
			credits = 110,
			reputation = 2,
			license = "ENFORCER",
			kind = "HEAVY",
			levelHints = { DOWN = "hint.crane_chain.down", UP = "hint.crane_chain.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.tallycage" },
		},
	},
	folk = { Cagehand = 2, Filer = 2 },
	text = {
		["ward.FREIGHT_VAULTS"] = "Freight Vaults",
		["ward.FREIGHT_VAULTS.about"] = "Everything the railway kept, and one door it keeps from itself",

		["terminal.KEY_DESK"] = "Key Desk",
		["terminal.TALLY_CAGE"] = "Tally Cage",

		["contract.NIGHT_WAYBILL"] = "Night Waybill",
		["contract.NIGHT_WAYBILL.about"] = "Down to the Key Desk. It lists everything that didn't arrive tonight.",
		["contract.VAULT_LEDGER"] = "Vault Ledger",
		["contract.VAULT_LEDGER.about"] = "All the way up to the Undercounter. Bettany will say she never reads them.",
		["contract.CRANE_CHAIN"] = "Crane Chain",
		["contract.CRANE_CHAIN.about"] = "Heavy. Down to the Tally Cage. Count the links; they do.",
		["cargo.keydesk"] = "KEY DESK",
		["cargo.tallycage"] = "TALLY CAGE",

		["hint.night_waybill"] = "The Vault Door passage, south-east corner of the yard. Covered all the way.",
		["hint.vault_ledger.down"] = "The Vault Door, the Ore Line, the Slag Stair, the Bell Stair. Covered all the way up.",
		["hint.vault_ledger.up"] = "Gravity is UP: from the Switchyard, the Ore Drop, the Slag Chute and the Bell Drop carry you home.",
		["hint.crane_chain.down"] = "Heavy. The Crane Drop, north side of the bridge, straight to the cages.",
		["hint.crane_chain.up"] = "Heavy, and gravity is UP: take the Crane Stair, covered all the way down.",

		["sign.cranedrop.up"] = "CRANE DROP  ·  UP ONLY",
		["sign.vaults.to.yard"] = "SWITCHYARD",
		["sign.vaults.to.span"] = "IRON SPAN",
		["sign.freightvaults"] = "FREIGHT VAULTS  ·  UNCLAIMED",
		["sign.keydesk"] = "KEY DESK  ·  I. ROOD",
		["sign.tallycage"] = "TALLY CAGE",

		["speaker.Imke"] = "IMKE",
		["speaker.Cagehand"] = "PIET",
		["speaker.Filer"] = "MR. SELWYN",

		["say.imke.pickup"] = "Signed out. Things that leave here usually don't. Enjoy it.",
		["say.receive.NIGHT_WAYBILL"] = "Nothing arrived, in triplicate. File it with the others.",
		["say.receive.VAULT_LEDGER"] = "Imke's ledger. I never read them. Page forty is missing a comma.",
		["say.receive.CRANE_CHAIN"] = "Two hundred and eight links. And you. Two hundred and nine.",

		["say.imke.talk1"] = "Some doors are doing their job.",
		["say.imke.talk2"] = "I looked for that key for nine years. Then I found it. I look for it less now.",
		["say.imke.talk3"] = "On UP everything in here rises a hand's width, and nothing changes shelf. I trained them.",
		["say.cagehand.talk1"] = "Unclaimed after a year, it's ours. After two, it's us that are theirs.",
		["say.cagehand.talk2"] = "Behind the big door? A draught. It's warm. I didn't say that.",
		["say.filer.talk1"] = "Form nine for what arrived. Form ten for what didn't. We're out of tens.",
		["say.filer.talk2"] = "The crane drops you on a plate fourteen studs wide. People aim. It's sweet.",
	},
}
