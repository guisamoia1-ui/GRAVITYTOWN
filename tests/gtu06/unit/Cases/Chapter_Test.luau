--!strict
-- K4: the Courier's Ledger. Whoever only follows what the book asks for next writes every page, from the first shift to the
-- last talk, without buying anything; and what a courier of an earlier build did already counts.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local Chapter = require(Town.Chapter)
	local ContractRules = require(Town.ContractRules)
	local DeliveryConfig = require(Town.DeliveryConfig)
	local Ledger = require(game.ServerScriptService.GravityTownServer.Ledger)
	local Licenses = require(Town.Licenses)
	local Quests = require(Town.Quests)
	local Strings = require(Town.UptownStrings)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local below = t.part(Realm.Downtown, "the lower city")

	local serial = 0
	local function deliver(account: any, templateId: string)
		local template = DeliveryConfig.Templates[templateId]
		if template.license and account.licenses[template.license] == nil then
			error(`{templateId} asks for {template.license}`)
		end
		serial += 1
		local contract = ContractRules.new(`chapter-{serial}`, template, 0)
		contract.status = "DELIVERED"
		Ledger.pay(account, contract)
		for _, id in Quests.waitingFor(account, templateId) do
			Ledger.advance(account, id)
		end
		Ledger.license(account)
	end

	for side, everyday in { UPTOWN = "TOWER", DOWNTOWN = "FIRST_DROP" } do
	(if side == "DOWNTOWN" then below else test)(`{side}: following the book from page to page fills it`, function()
		local account = Ledger.new(side)
		local turns = 0
		while not Chapter.isComplete(account) and turns < 400 do
			turns += 1
			local _, page = Chapter.progress(account)
			local need = Chapter.need(account, page :: Chapter.Page) :: Chapter.Need
			if need.kind == "LICENSE" then
				-- The panel shows what that licence takes: the first job on it that is not done, or any for the Reputation.
				local progress = Licenses.progress(account, Licenses.of(side)) :: any
				local job: string? = nil
				for _, list in { progress.contracts, if progress.including and not progress.including.done then progress.including.contracts else {}, if progress.choice and progress.choice.have < progress.choice.count then progress.choice.contracts else {} } do
					for _, mark in list do
						job = job or if mark.done then nil else mark.id
					end
				end
				deliver(account, job or everyday)
			elseif need.kind == "DELIVER" then
				expect.truthy(need.ward)
				deliver(account, need.id)
			elseif need.kind == "TALK" then
				expect.truthy(need.ward and need.person and Quests.isOpen(account, need.id))
				Ledger.advance(account, need.id)
			else
				local step = Quests.step(account, need.id) :: any
				if step.deliver then
					deliver(account, step.deliver)
				else
					Ledger.advance(account, need.id)
				end
			end
		end
		print(`[Chapter_Test] {side} full after {turns} things, {account.deliveries} deliveries, {account.reputation} Rep, {account.credits} Cr`)
		expect.truthy(Chapter.isComplete(account))
		expect.equal(next(account.upgrades), nil)
		expect.equal((Chapter.progress(account)), #Chapter.pagesOf(side))
	end)
	end

	test("work done before the book existed counts, in any order", function()
		local account = Ledger.new()
		account.licenses = { CERTIFIED = 1 }
		account.delivered = { ROPE_LOFT = 1, NIGHT_LOG = 1 }
		local whole = Quests.List.WHOLE_CITY
		account.flags[whole.key] = #whole.steps + 1
		local written, open = Chapter.progress(account)
		expect.equal(written, 4)
		expect.equal((open :: any).id, "GARDENS")
	end)

	test("nothing of the book can be claimed: it is read from what the server saved", function()
		expect.equal((Ledger.new() :: any).pages, nil)
		expect.equal((Chapter.progress(Ledger.new())), 0)
	end)

	below("every page and every need has its words", function()
		for _, page in table.move(Chapter.pagesOf("DOWNTOWN"), 1, 100, #Chapter.Pages + 1, table.clone(Chapter.Pages)) do
			for _, key in { `ledger.{page.id}`, `ledger.{page.id}.page` } do
				if not Strings.has(key) then
					error(key)
				end
			end
			expect.truthy(page.license == nil or Licenses.List[page.license] or Licenses.of("DOWNTOWN").List[page.license])
			expect.truthy(page.delivered == nil or DeliveryConfig.Templates[page.delivered])
			expect.truthy(page.quest == nil or Quests.List[page.quest])
		end
		for _, kind in { "LICENSE", "DELIVER", "TALK", "GO_ON" } do
			expect.truthy(Strings.has(`ledger.need.{kind}`))
		end
		expect.truthy(Strings.has(Chapter.TITLE))
	end)
end
