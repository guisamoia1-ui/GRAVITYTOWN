--!strict
-- Contract of the Courier's Trial (GT-B02 / T2.A-X, C): three jobs, three questions, and nothing that counts skill.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local TrialRules = require(Town.TrialRules)
	local UptownStrings = require(Town.UptownStrings)
	local test, expect = t.test, t.expect
	local FAR = Vector3.new(0, 500, 0)

	-- Plays the whole trial with these answers.
	local function play(answers: { string }): any
		local flags = {}
		while not TrialRules.isOver(flags) do
			local beat = TrialRules.current(flags)
			local step = if beat.kind == "ASK" then answers[beat.act] elseif beat.kind == "GRIP" then "GRIP" else "STEP"
			expect.equal(TrialRules.advance(flags, step, beat.at or FAR, true), nil)
		end
		return flags
	end

	test("there are three jobs, and each ends with one question", function()
		local asks = {}
		for index, beat in TrialRules.Beats do
			expect.truthy(beat.act >= 1 and beat.act <= TrialRules.ACTS)
			if beat.kind == "ASK" then
				table.insert(asks, beat.act)
				expect.truthy(index == #TrialRules.Beats or TrialRules.Beats[index + 1].act == beat.act + 1)
			end
		end
		expect.equal(table.concat(asks, ","), "1,2,3")
	end)

	test("most answers for one side recommend it", function()
		expect.equal(TrialRules.leaning(play({ "UNION", "UNION", "UNDERTOW" })), "UPTOWN")
		expect.equal(TrialRules.leaning(play({ "UNDERTOW", "UNION", "UNDERTOW" })), "DOWNTOWN")
		expect.equal(TrialRules.leaning(play({ "UNDERTOW", "UNDERTOW", "UNDERTOW" })), "DOWNTOWN")
	end)

	test("whoever skips gets no recommendation, wherever they were", function()
		local flags = {}
		expect.equal(TrialRules.advance(flags, "STEP", TrialRules.Beats[1].at, true), nil)
		TrialRules.skip(flags)
		expect.truthy(TrialRules.isOver(flags))
		expect.equal(TrialRules.leaning(flags), nil)
		local late = {}
		for _ = 1, 3 do
			local beat = TrialRules.current(late)
			TrialRules.advance(late, if beat.kind == "ASK" then "UNION" else "STEP", beat.at, true)
		end
		TrialRules.skip(late)
		expect.equal(TrialRules.leaning(late), nil)
	end)

	test("a step counts only at its place, in its order and once", function()
		local flags = {}
		expect.truthy(TrialRules.advance(flags, "STEP", FAR, true) ~= nil)
		expect.truthy(TrialRules.advance(flags, "UNION", TrialRules.Beats[1].at, true) ~= nil)
		expect.truthy(TrialRules.advance(flags, "GRIP", TrialRules.Beats[1].at, true) ~= nil)
		expect.equal(TrialRules.count(flags), 0)
		expect.equal(TrialRules.advance(flags, "STEP", TrialRules.Beats[1].at, true), nil)
		expect.truthy(TrialRules.advance(flags, "STEP", TrialRules.Beats[1].at, true) ~= nil) -- the same button twice
		expect.equal(TrialRules.count(flags), 1)
	end)

	test("an answer is one of two words, and is not given twice", function()
		local flags = {}
		TrialRules.advance(flags, "STEP", TrialRules.Beats[1].at, true)
		TrialRules.advance(flags, "STEP", TrialRules.Beats[2].at, true)
		for _, wrong in { "STEP", "UPTOWN", "", "union" } do
			expect.truthy(TrialRules.advance(flags, wrong, TrialRules.Beats[3].at, true) ~= nil)
		end
		expect.equal(TrialRules.advance(flags, "UNDERTOW", TrialRules.Beats[3].at, true), nil)
		expect.truthy(TrialRules.advance(flags, "UNION", TrialRules.Beats[3].at, true) ~= nil)
		expect.equal(TrialRules.picks(flags)[1], "UNDERTOW")
	end)

	test("a finished trial takes nothing more", function()
		local flags = play({ "UNION", "UNION", "UNION" })
		expect.truthy(TrialRules.advance(flags, "UNDERTOW", TrialRules.Beats[10].at, true) ~= nil)
		expect.equal(TrialRules.leaning(flags), "UPTOWN")
	end)

	test("what is saved are whole numbers, so any profile can hold them", function()
		for _, value in play({ "UNION", "UNDERTOW", "UNION" }) do
			expect.truthy(type(value) == "number" and value % 1 == 0 and value >= 0)
		end
	end)

	test("something is carried from every pick-up to its hand-over", function()
		local flags = {}
		local seen = {}
		while not TrialRules.isOver(flags) do
			local beat = TrialRules.current(flags)
			local cargo = TrialRules.cargoOf(flags)
			if beat.kind == "GIVE" then
				expect.truthy(cargo ~= nil and cargo ~= "" and TrialRules.Cargo[cargo] ~= nil)
				seen[cargo] = true
			end
			TrialRules.advance(flags, if beat.kind == "ASK" then "UNION" elseif beat.kind == "GRIP" then "GRIP" else "STEP", beat.at or FAR, true)
		end
		expect.truthy(seen.POUCH and seen.CRATE and seen.SEAL)
	end)

	test("every beat and both answers have their words", function()
		for index, beat in TrialRules.Beats do
			for _, key in { `trial.beat.{index}`, `trial.beat.{index}.place`, `trial.beat.{index}.hint` } do
				expect.truthy(UptownStrings.get(key) ~= key)
			end
			for _, pick in if beat.kind == "ASK" then TrialRules.Answers else {} do
				for _, key in { `trial.{beat.act}.{pick}`, `trial.{beat.act}.{pick}.why`, `say.trial.{beat.act}.{pick}` } do
					expect.truthy(UptownStrings.get(key) ~= key)
				end
			end
		end
	end)
end
