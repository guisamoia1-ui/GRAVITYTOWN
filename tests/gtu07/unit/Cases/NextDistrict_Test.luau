--!strict
-- L2, preflight of phase 3: another ward, another ladder and another faction are data. These cases build them from fixtures in a
-- copy of the shared modules; no such place, licence or profile exists in the game (systems/GT-U07-PHASE-3-PREFLIGHT.md).

return function(t: any)
	local Fixtures = script.Parent.Parent.Fixtures
	local HttpService = game:GetService("HttpService")
	local Licenses = require(game.ReplicatedStorage.GravityTown.Licenses)
	local Server = game.ServerScriptService.GravityTownServer
	local Ledger = require(Server.Ledger)
	local ProfileSchema = require(Server.Profile.ProfileSchema)
	local test, expect = t.test, t.expect

	test("a ward of another district is one plan and one module: contracts, counters, errands, words and the way there", function()
		local town = game.ReplicatedStorage.GravityTown:Clone()
		town.WardAtlas:Destroy()
		local atlas = Fixtures.FixtureAtlas:Clone()
		atlas.Name = "WardAtlas"
		atlas.Parent = town
		local ward = Fixtures.FixtureWard:Clone()
		ward.Name = "FIXTURE_GATE"
		ward.Parent = town.Wards
		local regions = town.Regions :: ModuleScript -- and one word: whose half of the city the new district lies in
		regions.Source = string.gsub(regions.Source, '"SKY_CAPITAL" }', '"SKY_CAPITAL", "FIXTURE_DISTRICT" }')
		local map = town.CityMap :: ModuleScript -- and its line on the map, which every ward has
		map.Source = string.gsub(map.Source, "local wards: any = {", '%0 FIXTURE_GATE = { id = "FIXTURE_GATE", district = "FIXTURE_DISTRICT", status = "PLANNED" },')
		town.Parent = game.ServerStorage
		local DeliveryConfig, Quests = require(town.DeliveryConfig) :: any, require(town.Quests) :: any
		local Atlas, Strings = require(town.Atlas) :: any, require(town.UptownStrings) :: any
		town.Parent = nil
		expect.equal(DeliveryConfig.Templates.FIXTURE_PARCEL.district, "FIXTURE_DISTRICT")
		expect.equal(DeliveryConfig.Templates.FIXTURE_PARCEL.kind, "FRAGILE")
		expect.equal(DeliveryConfig.Terminals.FIXTURE_COUNTER.host, "Fixture")
		expect.equal(#Quests.List.FIXTURE_ERRAND.steps, 2)
		expect.equal(Strings.get("ward.FIXTURE_GATE"), "Fixture Gate")
		expect.equal(Atlas.wardAt(Vector3.new(30, -510, 0)), "FIXTURE_GATE")
		expect.equal(Atlas.distanceTo("FIXTURE_GATE", Vector3.new(0, -500, 0)), 0)
		-- And the city that is there stays what it was
		expect.equal(DeliveryConfig.Templates.LOCAL.credits, 100)
		local real = require(game.ReplicatedStorage.GravityTown.DeliveryConfig) :: any
		expect.equal(real.Templates.FIXTURE_PARCEL, nil)
	end)

	test("another faction has a ladder of its own, and neither touches the other", function()
		local below: any = {
			Order = { "RUNNER", "SMUGGLER" },
			List = {
				RUNNER = { id = "RUNNER", reputation = 0, contracts = {}, districts = {} },
				SMUGGLER = { id = "SMUGGLER", reputation = 7, contracts = {}, choice = { count = 1, of = { "FIXTURE_PARCEL" } }, districts = { "FIXTURE_DISTRICT" } },
			},
		}
		local record = { reputation = 9, delivered = { FIXTURE_PARCEL = 1 }, licenses = {} }
		expect.equal(table.concat(Licenses.earned(record, below), " "), "SMUGGLER")
		expect.equal(Licenses.current({ SMUGGLER = 5 }, below), "SMUGGLER")
		expect.equal(#Licenses.earned(record), 0) -- nine Reputation below are worth nothing above without the work
	end)

	-- What build K and L stored: schema 2, without a faction. The step to 3 is the one of the game since build M.
	local function toVersion3(old: any): any
		local record = ProfileSchema.read({ schema = 2, revision = 1, savedAt = 1, data = old })
		return (record :: any).data
	end

	test("an account of build K or L becomes one of Uptown: nothing is asked, bought again or lost", function()
		local account = Ledger.new("UPTOWN")
		account.credits, account.reputation, account.deliveries = 1234, 41, 30
		account.upgrades, account.loadout = { MK2 = true, LINEKEEPER = true }, { CONTROL = "MK2" }
		account.licenses, account.flags, account.delivered = { CERTIFIED = 5, GARDEN_RUNNER = 6 }, { ["UNCLAIMED.v1"] = 2 }, { LOCAL = 4 }
		local stored = HttpService:JSONDecode(HttpService:JSONEncode(ProfileSchema.encode(account, nil)))
		stored.factionId = nil
		local moved = toVersion3(stored)
		expect.equal(moved.factionId, "UPTOWN")
		expect.equal(moved.reputation.UPTOWN, 41) -- kept by faction since version 1
		moved.factionId = nil
		expect.equal(HttpService:JSONEncode(moved), HttpService:JSONEncode(stored))
	end)

	test("this build leaves a profile of the next version alone, and carries what it does not know", function()
		local record, problem = ProfileSchema.read({ schema = ProfileSchema.VERSION + 1, revision = 1, savedAt = 1, data = {} })
		expect.equal(record, nil)
		expect.equal(problem, "NEWER")
		local base = ProfileSchema.encode(Ledger.new(), nil)
		base.reputation.DOWNTOWN, base.factionId = 12, "DOWNTOWN"
		local again = ProfileSchema.encode(ProfileSchema.decode(base), base)
		expect.equal(again.reputation.DOWNTOWN, 12)
		expect.equal(ProfileSchema.decode(base).reputation, 12)
		expect.equal(again.factionId, "DOWNTOWN")
	end)
end
