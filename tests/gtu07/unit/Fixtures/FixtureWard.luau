--!strict
-- A ward module of another faction, written like every other ward module. Only for NextDistrict_Test.

return {
	id = "FIXTURE_GATE",
	district = "FIXTURE_DISTRICT",
	counters = {
		FIXTURE_COUNTER = { offers = { "FIXTURE_PARCEL" }, host = "Fixture" },
		FIXTURE_DOOR = { offers = {} },
	},
	contracts = {
		FIXTURE_PARCEL = {
			origin = "FIXTURE_COUNTER",
			destination = "FIXTURE_DOOR",
			credits = 90,
			reputation = 1,
			kind = "FRAGILE",
			cargo = { asset = "CrateMedium" },
		},
	},
	quests = {
		FIXTURE_ERRAND = {
			giver = "Fixture",
			steps = { { talk = "Fixture" }, { deliver = "FIXTURE_PARCEL" } },
			credits = 40,
			reputation = 1,
		},
	},
	text = {
		["ward.FIXTURE_GATE"] = "Fixture Gate",
		["terminal.FIXTURE_COUNTER"] = "Fixture Counter",
		["terminal.FIXTURE_DOOR"] = "Fixture Door",
		["contract.FIXTURE_PARCEL"] = "Fixture Parcel",
	},
}
