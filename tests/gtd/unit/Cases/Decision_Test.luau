--!strict
-- GT-D04: the last page asks something. Every answer is kept, pays the same, leads to the same place and has its words.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local Chapter = require(Town.Chapter)
	local Quests = require(Town.Quests)
	local Regions = require(Town.Regions)
	local UptownStrings = require(Town.UptownStrings)
	local Server = game.ServerScriptService.GravityTownServer
	local Ledger = require(Server.Ledger)
	local ProfileSchema = require(Server.Profile.ProfileSchema)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local below = t.part(Realm.Downtown, "the lower city")

	local asking = {}
	for id, quest in Quests.List do
		for index, step in quest.steps do
			if step.decide then
				table.insert(asking, { id = id, index = index, step = step })
			end
		end
	end

	below("a question is a talk, has more than one answer, and every answer has its words", function()
		expect.equal(#asking, 2) -- one of Downtown, one of the Divide
		local seen: { [string]: string } = {}
		for _, ask in asking do
			expect.truthy(ask.step.talk ~= nil and #ask.step.decide > 1)
			expect.truthy(UptownStrings.has(`quest.{ask.id}.ask`))
			for _, answer in ask.step.decide do
				expect.equal(seen[answer], nil) -- a request only names its answer
				seen[answer] = ask.id
				expect.truthy(UptownStrings.has(`quest.{ask.id}.ask.{answer}`))
				for index = ask.index, #Quests.List[ask.id].steps do
					if Quests.List[ask.id].steps[index].talk then
						expect.truthy(UptownStrings.has(`quest.{ask.id}.say.{index}.{answer}`))
					end
				end
			end
		end
	end)

	test("every answer is kept with the profile, pays the same and closes its page", function()
		for _, ask in asking do
			local quest = Quests.List[ask.id]
			for _, side in if quest.region == Regions.NEUTRAL then Regions.Order else { quest.region } do
				for number, answer in ask.step.decide do
					local account = Ledger.new(side)
					for _, page in Chapter.pagesOf(side) do
						if page.quest and page.quest ~= ask.id then
							account.flags[Quests.List[page.quest].key] = #Quests.List[page.quest].steps + 1
						end
					end
					for _, other in Quests.before(ask.id) do
						account.flags[Quests.List[other].key] = #Quests.List[other].steps + 1
					end
					if quest.needs.license then
						account.licenses[quest.needs.license] = 1
					end
					expect.equal(Quests.isOpen(account, ask.id), true)
					for _ = 1, ask.index do -- to the step that asks
						expect.equal(Quests.asking(account, answer), nil)
						expect.equal(Ledger.advance(account, ask.id), false)
					end
					local id, index = Quests.asking(account, answer)
					expect.equal(id, ask.id)
					expect.equal(index, number)
					expect.equal(Quests.asking(account, "BURN"), nil)
					local last = ask.index == #quest.steps
					expect.equal(Ledger.decide(account, ask.id, number), last)
					expect.equal(Quests.asking(account, answer), nil) -- asked once
					local again = ProfileSchema.decode(ProfileSchema.encode(account, nil))
					expect.equal(Quests.answerOf(again, ask.id), answer)
					expect.equal(Quests.isDone(again, ask.id), last)
					for step = ask.index + 1, #quest.steps do
						expect.equal(Ledger.advance(again, ask.id), step == #quest.steps)
					end
					expect.equal(again.credits, quest.credits)
					expect.equal(again.reputation, quest.reputation)
					expect.equal(Quests.isDone(again, ask.id), true)
					if quest.region == "DOWNTOWN" then
						expect.equal(Chapter.isComplete(again), true)
					end
					expect.equal(Ledger.advance(again, ask.id), false)
					expect.equal(again.credits, quest.credits)
				end
			end
		end
	end)
end
