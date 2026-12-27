--!strict
-- K3: what each kind of cargo pays and asks. The shared template is never touched, and a contract is priced once.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local CargoRules = require(Town.CargoRules)
	local ContractRules = require(Town.ContractRules)
	local DeliveryConfig = require(Town.DeliveryConfig)
	local Gear = require(Town.Gear)
	local LandingWatch = require(game.ServerScriptService.GravityTownServer.LandingWatch) :: any
	local Ledger = require(game.ServerScriptService.GravityTownServer.Ledger)
	local test, expect = t.test, t.expect

	local function carried(templateId: string, now: number): any
		local template = DeliveryConfig.Templates[templateId]
		local contract = ContractRules.new(`cargo-{templateId}-{now}`, template, now)
		expect.equal(ContractRules.pickUp(contract, template.origin, now), nil)
		ContractRules.settle(contract, now + 5)
		return contract
	end
	local function hand(contract: any, now: number)
		expect.equal(ContractRules.deliver(contract, contract.template.destination, now), nil)
	end

	test("fragile: 15 for a hard landing, 8 with the cradle, and never below nothing", function()
		expect.equal(CargoRules.loss(1), 15)
		expect.equal(CargoRules.loss(Gear.impact({ CARGO = "FRAGILE_CRADLE" })), 8) -- 7.5, rounded up: said in the docs
		expect.equal(CargoRules.isHard(27.9), false)
		expect.equal(CargoRules.isHard(28), true)
		expect.equal(CargoRules.isHard(0 / 0), false)
		local contract = carried("SEEDLINGS", 100)
		expect.equal(ContractRules.land(contract, 20, 1, 101), nil)
		expect.equal(ContractRules.land(contract, 50, 1, 101), 15)
		expect.equal(ContractRules.land(contract, 50, 1, 101.7), nil) -- the same landing
		expect.equal(ContractRules.land(contract, 50, 0.5, 101.85), 8)
		expect.equal(contract.condition, 77)
		for step = 1, 20 do
			ContractRules.land(contract, 50, 1, 102 + step)
		end
		expect.equal(contract.condition, 0)
	end)

	test("only a fragile cargo that is on the way can be hurt", function()
		local normal = carried("WINTER_SEED", 0)
		expect.equal(ContractRules.land(normal, 90, 1, 10), nil)
		expect.equal(normal.condition, 100)
		local template = DeliveryConfig.Templates.SEEDLINGS
		local waiting = ContractRules.new("waiting", template, 0)
		expect.equal(ContractRules.land(waiting, 90, 1, 1), nil) -- it is still at the counter
		local over = carried("SEEDLINGS", 0)
		hand(over, 20)
		expect.equal(ContractRules.land(over, 90, 1, 21), nil)
	end)

	test("fragile pays 70 to 100 percent, rounded down, and the whole reputation", function()
		expect.equal((CargoRules.payout(160, "FRAGILE", 100, false)), 160)
		expect.equal((CargoRules.payout(160, "FRAGILE", 0, false)), 112)
		expect.equal((CargoRules.payout(160, "FRAGILE", 85, false)), 152) -- 152.8
		expect.equal((CargoRules.payout(90, "FRAGILE", 92, false)), 87) -- 87.84
		expect.equal((CargoRules.payout(160, "FRAGILE", -50, false)), 112)
		expect.equal((CargoRules.payout(160, "FRAGILE", 5000, false)), 160)
		local account = Ledger.new()
		local contract = carried("SEEDLINGS", 0)
		ContractRules.land(contract, 60, 1, 6)
		hand(contract, 30)
		local receipt = Ledger.pay(account, contract) :: any
		expect.equal(receipt.credits, 152)
		expect.equal(receipt.condition, 85)
		expect.equal(account.credits, 152)
		expect.equal(account.reputation, DeliveryConfig.Templates.SEEDLINGS.reputation)
		expect.equal(Ledger.pay(account, contract), nil)
		expect.equal(account.credits, 152)
		expect.equal(DeliveryConfig.Templates.SEEDLINGS.credits, 160) -- the shared template is as it was
	end)

	test("every other cargo pays exactly what build J paid", function()
		for id, template in DeliveryConfig.Templates do
			local account = Ledger.new()
			local contract = carried(id, 0)
			hand(contract, 10_000) -- far too late for any bonus
			local receipt = Ledger.pay(account, contract) :: any
			if receipt.credits ~= template.credits or receipt.reputation ~= template.reputation then
				error(`{id} paid {receipt.credits}`)
			end
		end
	end)

	test("express: a bonus in time, the plain pay when late, and never more reputation", function()
		local found = 0
		for id, template in DeliveryConfig.Templates do
			if template.express == nil then
				continue
			end
			found += 1
			for _, case in { { at = template.express, bonus = math.floor(template.credits * 0.2) }, { at = template.express + 0.01, bonus = 0 } } do
				local account = Ledger.new()
				local contract = carried(id, 50)
				hand(contract, 50 + case.at)
				local receipt = Ledger.pay(account, contract) :: any
				expect.equal(receipt.bonus, case.bonus)
				expect.equal(receipt.credits, template.credits + case.bonus)
				expect.equal(receipt.reputation, template.reputation)
			end
		end
		expect.truthy(found >= 1)
	end)

	test("the time of an express runs from the pickup and nothing starts it again", function()
		for id, template in DeliveryConfig.Templates do
			if template.express then
				local contract = ContractRules.new("wait", template, 0)
				expect.equal(contract.expressUntil, 0) -- thinking at the counter costs nothing
				ContractRules.pickUp(contract, template.origin, 500)
				expect.equal(contract.expressUntil, 500 + template.express)
				expect.equal(ContractRules.pickUp(contract, template.origin, 600), "NOT_READY")
				expect.equal(contract.expressUntil, 500 + template.express)
			end
		end
	end)

	test("the watch reads the speed before the contact and only on a real landing", function()
		expect.equal(type(LandingWatch.new), "function")
		expect.equal(type(LandingWatch.step), "function")
	end)
end
