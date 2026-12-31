--!strict
-- The party: who may ask whom, and that nobody can be dragged, spammed or squeezed in. Up to four, without a network.

return function(t: any)
	local PartyRules = require(game.ReplicatedStorage.GravityTown.PartyRules)
	local test, expect = t.test, t.expect

	local function join(book: any, leader: string, names: { string })
		for _, name in names do
			expect.equal(PartyRules.invite(book, leader, name, 0), nil)
			local party, refusal = PartyRules.accept(book, name, 1)
			expect.truthy(party)
			expect.equal(refusal, nil)
		end
	end

	test("nobody is in a party before they say yes", function()
		local book = PartyRules.newBook()
		expect.equal(PartyRules.invite(book, "A", "B", 0), nil)
		expect.equal(PartyRules.partyOf(book, "A"), nil)
		expect.equal(PartyRules.partyOf(book, "B"), nil)
		PartyRules.accept(book, "B", 5)
		expect.equal(#(PartyRules.partyOf(book, "A") :: any).members, 2)
		expect.equal(PartyRules.isLeader(book, "A"), true)
		expect.equal(PartyRules.isLeader(book, "B"), false)
	end)

	test("four fit, a fifth does not, not even as a question", function()
		local book = PartyRules.newBook()
		join(book, "A", { "B", "C", "D" })
		expect.equal(#(PartyRules.partyOf(book, "D") :: any).members, 4)
		expect.equal(PartyRules.invite(book, "A", "E", 2), "PARTY_FULL")
		local open = PartyRules.newBook()
		join(open, "A", { "B" })
		expect.equal(PartyRules.invite(open, "A", "C", 2), nil)
		expect.equal(PartyRules.invite(open, "A", "D", 2), nil)
		expect.equal(PartyRules.invite(open, "A", "E", 2), "PARTY_FULL") -- open questions take a place
	end)

	test("only the leader asks, and nobody asks themselves or somebody who has a party", function()
		local book = PartyRules.newBook()
		join(book, "A", { "B" })
		expect.equal(PartyRules.invite(book, "B", "C", 2), "NOT_LEADER")
		expect.equal(PartyRules.invite(book, "A", "A", 2), "UNKNOWN")
		expect.equal(PartyRules.invite(book, "C", "B", 2), "IN_PARTY")
	end)

	test("a question ends by itself, and a late yes is worth nothing", function()
		local book = PartyRules.newBook()
		PartyRules.invite(book, "A", "B", 0)
		expect.equal(#PartyRules.expire(book, PartyRules.INVITE_SECONDS - 0.1), 0)
		local _, refusal = PartyRules.accept(book, "B", PartyRules.INVITE_SECONDS)
		expect.equal(refusal, "GONE")
		expect.equal(#PartyRules.expire(book, PartyRules.INVITE_SECONDS), 1)
		expect.equal(#PartyRules.expire(book, PartyRules.INVITE_SECONDS + 9), 0)
	end)

	test("a no is respected for a while, and questions are few", function()
		local book = PartyRules.newBook()
		PartyRules.invite(book, "A", "B", 0)
		expect.equal(PartyRules.decline(book, "B", 1), "A")
		expect.equal(PartyRules.invite(book, "A", "B", 5), "ASKED")
		expect.equal(PartyRules.invite(book, "A", "B", 1 + PartyRules.QUIET_SECONDS), nil)
		local busy = PartyRules.newBook()
		for turn = 1, PartyRules.IN_WINDOW do
			expect.equal(PartyRules.invite(busy, "A", `P{turn}`, turn), nil)
			expect.equal(PartyRules.cancel(busy, "A", `P{turn}`), true)
		end
		expect.equal(PartyRules.invite(busy, "A", "Z", 9), "ASKED")
		expect.equal(PartyRules.invite(busy, "A", "Z", 9 + PartyRules.WINDOW), nil)
	end)

	test("a leader who goes leaves the party to the next, and one alone is no party", function()
		local book = PartyRules.newBook()
		join(book, "A", { "B", "C" })
		local party, ended = PartyRules.leave(book, "A")
		expect.equal((party :: any).leader, "B")
		expect.equal(ended, false)
		local _, over = PartyRules.forget(book, "C")
		expect.equal(over, true)
		expect.equal(PartyRules.partyOf(book, "B"), nil)
		expect.equal(next(book.parties), nil)
	end)

	test("the leader can hand it over, nobody can take it", function()
		local book = PartyRules.newBook()
		join(book, "A", { "B", "C" })
		expect.equal(PartyRules.lead(book, "B", "C"), "NOT_LEADER")
		expect.equal(PartyRules.lead(book, "A", "X"), "UNKNOWN")
		expect.equal(PartyRules.lead(book, "A", "C"), nil)
		expect.equal(PartyRules.isLeader(book, "C"), true)
	end)

	test("whoever left the game leaves no question and no grudge behind", function()
		local book = PartyRules.newBook()
		PartyRules.invite(book, "A", "B", 0)
		PartyRules.decline(book, "B", 0)
		PartyRules.invite(book, "A", "C", 1)
		PartyRules.forget(book, "A")
		expect.equal(next(book.asked), nil)
		expect.equal(next(book.quiet), nil)
		expect.equal(next(book.of), nil)
	end)
end
