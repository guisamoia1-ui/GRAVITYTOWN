--!strict
-- GT-D04: the last page asks something. Every answer is kept, pays the same, leads to the same place and has its words.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local Chapter = require(Town.Chapter)
	local Quests = require(Town.Quests)
	local UptownStrings = require(Town.UptownStrings)
	local Server = game.ServerScriptService.GravityTownServer
	local Ledger = require(Server.Ledger)
	local ProfileSchema = require(Server.Profile.ProfileSchema)
	local test, expect = t.test, t.expect

	local asking = {}
	for id, quest in Quests.List do
		for index, step in quest.steps do
			if step.decide then
				table.insert(asking, { id = id, index = index, step = step })
			end
		end
	end

	test("a question is a talk, has more than one answer, and every answer has its words", function()
		expect.equal(#asking, 1)
		for _, ask in asking do
			expect.truthy(ask.step.talk ~= nil and #ask.step.decide > 1)
			expect.truthy(UptownStrings.has(`quest.{ask.id}.ask`))
			for _, answer in ask.step.decide do
				expect.truthy(UptownStrings.has(`quest.{ask.id}.ask.{answer}`))
				for index = ask.index, #Quests.List[ask.id].steps do
					if Quests.List[ask.id].steps[index].talk then
						expect.truthy(UptownStrings.has(`quest.{ask.id}.say.{index}.{answer}`))
					end
				end
			end
		end
	end)

	test("every answer is kept with the profile, pays the same and closes the ledger", function()
		for _, ask in asking do
			local quest = Quests.List[ask.id]
			for number, answer in ask.step.decide do
				local account = Ledger.new("DOWNTOWN")
				for _, page in Chapter.pagesOf("DOWNTOWN") do
					if page.quest and page.quest ~= ask.id then
						local before = Quests.List[page.quest]
						account.flags[before.key] = #before.steps + 1
					end
				end
				account.licenses[quest.needs.license :: string] = 1
				expect.equal(Quests.isOpen(account, ask.id), true)
				expect.equal(Quests.asking(account, answer), nil)
				expect.equal(Ledger.advance(account, ask.id), false)
				local id, index = Quests.asking(account, answer)
				expect.equal(id, ask.id)
				expect.equal(index, number)
				expect.equal(Quests.asking(account, "BURN"), nil)
				expect.equal(Ledger.decide(account, ask.id, number), false)
				expect.equal(Quests.asking(account, answer), nil) -- asked once
				local again = ProfileSchema.decode(ProfileSchema.encode(account, nil))
				expect.equal(Quests.answerOf(again, ask.id), answer)
				expect.equal(Chapter.isComplete(again), false)
				expect.equal(Ledger.advance(again, ask.id), true)
				expect.equal(again.credits, quest.credits)
				expect.equal(again.reputation, quest.reputation)
				expect.equal(Chapter.isComplete(again), true)
				expect.equal(Ledger.advance(again, ask.id), false)
				expect.equal(again.credits, quest.credits)
			end
		end
	end)
end
