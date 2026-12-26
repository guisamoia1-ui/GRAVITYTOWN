--!strict
-- Bonded Stores: customs and warehouses. Long freight between the districts starts and ends here.

return {
	id = "BONDED_STORES",
	district = "CLOUD_HARBOR",
	counters = {
		COUNTING_HOUSE = { offers = { "SEALED_CRATE" }, host = "Fennimore" },
		WAREHOUSE_NINE = { offers = { "TEA_CHEST" }, host = "Ingram" },
	},
	extraOffers = { MILL = { "HARBOR_FLOUR" } },
	contracts = {
		HARBOR_FLOUR = {
			origin = "MILL",
			destination = "COUNTING_HOUSE",
			credits = 230,
			reputation = 2,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.harborflour.down", UP = "hint.harborflour.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.customs" },
		},
		SEALED_CRATE = {
			origin = "COUNTING_HOUSE",
			destination = "WAREHOUSE_NINE",
			credits = 80,
			reputation = 1,
			oncePerPhase = true,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.sealed", UP = "hint.sealed" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.store9" },
		},
		-- From the clouds to the market of the founding block: the longest work of the harbour.
		TEA_CHEST = {
			origin = "WAREHOUSE_NINE",
			destination = "MARKET_PIP",
			credits = 290,
			reputation = 3,
			license = "CERTIFIED",
			levelHints = { DOWN = "hint.tea.down", UP = "hint.tea.up" },
			cargo = { asset = "CrateMedium", labelKey = "cargo.market" },
		},
	},
	quests = {
		UNCLAIMED = {
			giver = "Ingram",
			needs = { license = "CERTIFIED", delivered = "SEALED_CRATE" },
			steps = { { talk = "Fennimore" }, { talk = "Dorrit" }, { talk = "Ingram" } },
			credits = 100,
			reputation = 1,
		},
	},
	folk = { Weigher = 2, Porter = 2 },
	text = {
		["ward.BONDED_STORES"] = "Bonded Stores",
		["ward.BONDED_STORES.about"] = "Customs and warehouses, for freight that crosses districts",

		["terminal.COUNTING_HOUSE"] = "The Counting House",
		["terminal.WAREHOUSE_NINE"] = "Warehouse Nine",

		["contract.HARBOR_FLOUR"] = "Flour for the Fleet",
		["contract.HARBOR_FLOUR.about"] = "From the mill to the customs counter, above the clouds.",
		["contract.SEALED_CRATE"] = "Sealed Crate",
		["contract.SEALED_CRATE.about"] = "Through the Cage. Don't break the seal.",
		["contract.TEA_CHEST"] = "Tea Chest",
		["contract.TEA_CHEST.about"] = "All the way down to Pip's stall in the market.",
		["cargo.store9"] = "STORE 9",
		["cargo.market"] = "MARKET",

		["hint.harborflour.down"] = "The Grain Hoist lifts only on UP. On DOWN the way round is long: wait for the turn, on the lower race.",
		["hint.harborflour.up"] = "Gravity is UP: the Grain Hoist, at the west end of the lower race.",
		["hint.sealed"] = "Under the arch across the street, then through the glass crossing of the Cage.",
		["hint.tea.down"] = "Gravity is DOWN: the Grain Hoist, at the east end of the street, drops you to Millrace.",
		["hint.tea.up"] = "The Grain Hoist falls only on DOWN. Wait for the turn at the east end of the street.",

		["quest.UNCLAIMED"] = "Unclaimed",
		["quest.UNCLAIMED.todo.1"] = "Ask Fennimore at the Counting House who owns crate 212.",
		["quest.UNCLAIMED.todo.2"] = "Ask Dorrit at the crew mess on the quay.",
		["quest.UNCLAIMED.todo.3"] = "Tell Ingram at Warehouse Nine.",
		["quest.UNCLAIMED.say.0"] = "Crate 212. Four years on my shelf, duty paid, nobody's name on it. And lately it hums.",
		["quest.UNCLAIMED.say.0.2"] = "Fennimore keeps the book. Would you ask? I'd rather not leave it alone.",
		["quest.UNCLAIMED.say.1"] = "212, 212... 'One accordion, property of the cook.' The Slack Line has only ever had one cook.",
		["quest.UNCLAIMED.say.2"] = "My accordion? I thought it went over the side in the storm! Tell him to bring it Friday. Tell him to bring himself.",
		["quest.UNCLAIMED.say.3"] = "An accordion. Friday. Well. I'd better find a clean shirt.",

		["sign.bonded"] = "BONDED STORES",
		["sign.countinghouse"] = "COUNTING HOUSE  ·  CUSTOMS",
		["sign.warehouse9"] = "WAREHOUSE NINE",
		["sign.cage"] = "THE CAGE",
		["sign.to.hoist"] = "GRAIN HOIST",
		["sign.grainhoist.up"] = "GRAIN HOIST  ·  UP ONLY",
		["sign.grainhoist.down"] = "GRAIN HOIST  ·  DOWN ONLY",

		["speaker.Fennimore"] = "FENNIMORE",
		["speaker.Ingram"] = "INGRAM",
		["speaker.Weigher"] = "TALLOW",
		["speaker.Porter"] = "BIG JUNE",

		["say.receive.HARBOR_FLOUR"] = "Flour. Weighed on UP or on DOWN? It matters. It matters to me.",
		["say.receive.MANIFEST"] = "In triplicate! Oh, that is handsome. Corliss is learning.",
		["say.receive.SEALED_CRATE"] = "Seal's whole. You'd be surprised how rare that is.",
		["say.receive.TEA_CHEST"] = "Harbor tea! Smell that. I'll have a queue before it's open.",

		["say.fennimore.talk1"] = "Anything to declare? I always ask. Once, somebody said yes.",
		["say.fennimore.talk2"] = "A thing weighs what it weighs. The sign in front changes twice a minute, that's all.",
		["say.fennimore.talk3"] = "We tax the crate, not the courier. You're very welcome.",
		["say.ingram.talk1"] = "Shelves with lids, floors with rails. Nothing here has moved in thirty years, whatever gravity says.",
		["say.ingram.talk2"] = "Silk on the left, tea on the right, mystery at the back.",
		["say.ingram.talk3"] = "One day we'll send freight to the Capital by the stair. White gloves only, I'm told.",
		["say.weigher.talk1"] = "I weigh it on DOWN and check it on UP. If the two agree, it's cheese.",
		["say.weigher.talk2"] = "The Hoist goes all the way to the canals. I dropped a pencil once. It's still my pencil.",
		["say.porter.talk1"] = "The crane does the lifting. I do the arguing with the crane.",
		["say.porter.talk2"] = "Lash it, check it, lash it again. Then have your tea.",
	},
}
