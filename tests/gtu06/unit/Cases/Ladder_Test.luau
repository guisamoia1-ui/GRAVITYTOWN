--!strict
-- K1: the five licences. The ladder has no loop, every rung can be reached with the work the rungs below it open, no rung
-- asks for money or equipment, and a sixth one would be content only.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local DeliveryConfig = require(Town.DeliveryConfig)
	local Gear = require(Town.Gear)
	local Ledger = require(game.ServerScriptService.GravityTownServer.Ledger)
	local ContractRules = require(Town.ContractRules)
	local Licenses = require(Town.Licenses)
	local Quests = require(Town.Quests)
	local Regions = require(Town.Regions)
	local Strings = require(Town.UptownStrings)
	local test, expect = t.test, t.expect

	local serial = 0
	local function deliver(account: any, templateId: string)
		serial += 1
		local contract = ContractRules.new(`ladder-{serial}`, DeliveryConfig.Templates[templateId], 0)
		contract.status = "DELIVERED"
		Ledger.pay(account, contract)
	end
	local function allowed(account: any, templateId: string): boolean
		local license = DeliveryConfig.Templates[templateId].license
		return license == nil or account.licenses[license] ~= nil
	end

	test("the ladder is the approved one", function()
		expect.equal(table.concat(Licenses.Order, " "), "ROOKIE CERTIFIED GARDEN_RUNNER HARBOR_COURIER CAPITAL_COURIER")
		local needed = {}
		for _, id in Licenses.Order do
			table.insert(needed, tostring(Licenses.List[id].reputation))
		end
		expect.equal(table.concat(needed, " "), "0 7 18 38 65")
		expect.equal(#Licenses.List.GARDEN_RUNNER.choice.of, 10) -- with STATION_GLASS of GT-B02
		expect.equal(#Licenses.List.HARBOR_COURIER.choice.of, 8)
		expect.equal(#Licenses.List.CAPITAL_COURIER.choice.of, 10)
	end)

	test("every contract asks for the licence of its district, wherever it starts", function()
		local opened = {}
		for _, side in Regions.Order do
			local catalog = Licenses.of(side)
			for _, id in catalog.Order do
				for _, district in catalog.List[id].districts do
					expect.equal(Regions.ofDistrict(district), side)
					if side == "UPTOWN" then
						expect.equal(opened[district], nil) -- above, one licence opens one district
					end
					opened[district] = opened[district] or {}
					opened[district][id] = true
				end
			end
		end
		local count = 0
		for id, template in DeliveryConfig.Templates do
			count += if template.region == "UPTOWN" then 1 else 0
			if template.license then
				if not opened[template.district][template.license] then
					error(`{id} in {template.district} asks for {template.license}`)
				end
			elseif template.region ~= "NEUTRAL" then -- between the cities nobody is asked for a licence (GT-W01)
				expect.equal(template.district, if template.region == "UPTOWN" then "OLD_UPTOWN" else "SCRAPMARKET") -- the five of each first shift
			end
		end
		expect.equal(count, 57)
	end)

	test("no licence asks for work that it opens itself, or that a later one opens", function()
		local opened: { [string]: number } = {}
		for index, id in Licenses.Order do
			for _, district in Licenses.List[id].districts do
				opened[district] = index
			end
		end
		for index, id in Licenses.Order do
			local license = Licenses.List[id]
			local function before(templateId: string)
				local template = DeliveryConfig.Templates[templateId]
				if template.license and table.find(Licenses.Order, template.license) :: number >= index then
					error(`{id} asks for {templateId}, which needs {template.license}`)
				end
			end
			for _, list in { license.contracts, if license.choice then license.choice.of else {}, license.including or {} } do
				for _, templateId in list do
					before(templateId)
				end
			end
			if license.choice then
				expect.truthy(license.choice.count <= #license.choice.of)
				for _, templateId in license.including or {} do
					expect.truthy(table.find(license.choice.of, templateId))
				end
			end
		end
		expect.equal(opened.SKY_CAPITAL, #Licenses.Order)
	end)

	test("work of a kind comes with the licence that trusts one with it", function()
		local kinds = {}
		for id, template in DeliveryConfig.Templates do
			if template.kind ~= "NORMAL" and template.region ~= "NEUTRAL" then
				kinds[id] = `{template.kind} {template.license}`
			end
		end
		expect.equal(kinds.SEEDLINGS, "FRAGILE GARDEN_RUNNER")
		expect.equal(kinds.POTTED_HERBS, "FRAGILE GARDEN_RUNNER")
		expect.equal(kinds.STATION_GLASS, "FRAGILE CERTIFIED") -- the two of the Grand Ascent (GT-B02)
		expect.equal(kinds.LENS_CASE, "FRAGILE CAPITAL_COURIER")
		expect.equal(kinds.HARBOR_FLOUR, "HEAVY HARBOR_COURIER")
		expect.equal(kinds.SEALED_CRATE, "HEAVY HARBOR_COURIER")
		local count = 0
		for id, kind in kinds do
			if DeliveryConfig.Templates[id].region == "UPTOWN" then
				count += 1
			else
				expect.truthy(kind == "FRAGILE FREERUNNER" or kind == "HEAVY ENFORCER" or kind == "FRAGILE UNDERLORD")
			end
		end
		expect.equal(count, 6)
	end)

	test("a courier who never buys anything and only takes what is allowed reaches the top", function()
		-- Always the job that brings the least Reputation, none twice before all are done: the slowest honest way up.
		local account = Ledger.new()
		local steps, used = {}, {}
		while account.deliveries < 200 and Licenses.current(account.licenses) ~= "CAPITAL_COURIER" do
			local best: string? = nil
			for id, template in DeliveryConfig.Templates do
				if allowed(account, id) and not used[id] and (best == nil or template.reputation < DeliveryConfig.Templates[best].reputation
					or template.reputation == DeliveryConfig.Templates[best].reputation and id < best) then
					best = id
				end
			end
			if best == nil then
				table.insert(steps, `all done once: {account.reputation} Rep`)
				table.clear(used)
				continue
			end
			used[best] = true
			deliver(account, best)
			for _, license in Ledger.license(account) do
				table.insert(steps, `{license} after {account.deliveries} deliveries, {account.reputation} Rep, {account.credits} Cr`)
			end
		end
		print(`[Ladder_Test] {table.concat(steps, "; ")}`)
		expect.equal(Licenses.current(account.licenses), "CAPITAL_COURIER")
		expect.equal(next(account.upgrades), nil)
	end)

	test("each rung needs all of it: the reputation, the different jobs and the special one", function()
		local account = Ledger.new()
		account.licenses = { CERTIFIED = 1 }
		account.reputation = 17
		account.delivered = { ROPE_LOFT = 1, FLOUR = 1, AXLE = 1 }
		expect.equal(#Licenses.earned(account), 0)
		account.reputation = 18
		account.delivered = { ROPE_LOFT = 9, FLOUR = 1 } -- nine times the same one is one
		expect.equal(#Licenses.earned(account), 0)
		account.delivered.AXLE = 1
		expect.equal(Licenses.earned(account)[1], "GARDEN_RUNNER")
		account.licenses.GARDEN_RUNNER = 1
		account.reputation = 38
		for _, id in { "WINTER_SEED", "TINCTURE", "WIND_CURE", "LAMP_OIL", "WATER_BOOK" } do
			account.delivered[id] = 1
		end
		expect.equal(#Licenses.earned(account), 0) -- nothing fragile yet
		local progress = Licenses.progress(account) :: any
		expect.equal(progress.choice.have, 4)
		expect.equal(progress.including.done, false)
		expect.equal(Licenses.wants(account, "POTTED_HERBS"), true)
		expect.equal(Licenses.wants(account, "SPRING_WATER"), false) -- the count is full
		account.delivered.POTTED_HERBS = 1
		expect.equal(Licenses.earned(account)[1], "HARBOR_COURIER")
	end)

	test("a courier of build J is recognised at once, in order, and pays nothing", function()
		local account = Ledger.new()
		account.licenses = { CERTIFIED = 1 }
		account.reputation, account.credits, account.upgrades = 90, 1234, { MK2 = true }
		for _, id in Licenses.Order do
			local license = Licenses.List[id]
			for _, list in { license.contracts, if license.choice then license.choice.of else {} } do
				for _, templateId in list do
					account.delivered[templateId] = 1
				end
			end
		end
		expect.equal(table.concat(Ledger.license(account), " "), "GARDEN_RUNNER HARBOR_COURIER CAPITAL_COURIER")
		expect.equal(#Ledger.license(account), 0)
		expect.equal(account.credits, 1234)
		expect.equal(Licenses.progress(account), nil)
	end)

	test("a rung that is missing stops the ones above it", function()
		local account = Ledger.new()
		account.licenses = { CERTIFIED = 1 }
		account.reputation = 500
		for _, templateId in Licenses.List.HARBOR_COURIER.choice.of do
			account.delivered[templateId] = 1
		end
		expect.equal(#Ledger.license(account), 0)
		expect.equal((Licenses.progress(account) :: any).id, "GARDEN_RUNNER")
	end)

	test("a sixth licence is one more entry, and nothing else has to know", function()
		local catalog = { Order = table.clone(Licenses.Order), List = table.clone(Licenses.List) }
		table.insert(catalog.Order, "TEST_MASTER")
		catalog.List.TEST_MASTER = { id = "TEST_MASTER", reputation = 70, contracts = { "TRUE_HOUR" }, districts = {} }
		local account = Ledger.new()
		account.reputation = 70
		for _, id in Licenses.Order do
			account.licenses[id] = 1
		end
		expect.equal((Licenses.progress(account, catalog) :: any).id, "TEST_MASTER")
		expect.equal(#Licenses.earned(account, catalog), 0)
		account.delivered.TRUE_HOUR = 1
		expect.equal(Licenses.earned(account, catalog)[1], "TEST_MASTER")
		account.licenses.TEST_MASTER = 1
		expect.equal(Licenses.current(account.licenses, catalog), "TEST_MASTER")
	end)

	test("no quest asks for a licence out of reach, and none waits for itself", function()
		for _, id in Quests.Order do
			local function down(at: string, depth: number)
				expect.truthy(depth < #Quests.Order) -- a loop would never end
				for _, other in Quests.before(at) do
					down(other, depth + 1)
				end
			end
			down(id, 0)
			local quest = Quests.List[id]
			local order = Licenses.of(quest.region).Order
			expect.truthy(quest.needs.license == nil or table.find(order, quest.needs.license))
			for _, step in quest.steps do
				if step.deliver then
					-- What the quest wants delivered is open to whoever may start it.
					local license = DeliveryConfig.Templates[step.deliver].license
					local mine = if quest.needs.license then table.find(order, quest.needs.license) :: number else 1
					expect.equal(DeliveryConfig.Templates[step.deliver].region, quest.region)
					if license and table.find(order, license) :: number > mine then
						error(`{id} asks for {step.deliver}, which needs {license}`)
					end
				end
			end
		end
	end)

	test("no licence, contract or quest ever needs a piece of equipment", function()
		for _, id in Licenses.Order do
			expect.equal((Licenses.List[id] :: any).gear, nil)
		end
		for id in Gear.List do
			for _, template in DeliveryConfig.Templates do
				expect.truthy(template.license ~= id)
			end
			for _, quest in Quests.List do
				expect.equal((quest.needs :: any)[id], nil)
			end
		end
	end)

	test("every licence has its words", function()
		for index, id in Licenses.Order do
			expect.truthy(Strings.has(`license.{id}`))
			if index > 1 then
				for _, key in { `license.{id}.short`, `license.{id}.open`, `license.{id}.soon`, `say.clerk.license.{id}` } do
					if not Strings.has(key) then
						error(key)
					end
				end
			end
		end
	end)
end
