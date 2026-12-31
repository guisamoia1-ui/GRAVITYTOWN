--!strict
-- Contract of the Gravity Convergence (GT-B02 / T2.A-X, D): both sides work at the same stations, fair by the head, once
-- for each courier, station and phase of gravity, and paid like any operation.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local ConvergenceRules = require(Town.ConvergenceRules)
	local FieldConfig = require(Town.FieldConfig)
	local OperationRules = require(Town.OperationRules)
	local Spots = require(Town.Spots)
	local UptownStrings = require(Town.UptownStrings)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onDivide = t.part(Realm.Divide, "the neutral ground")

	local OP, CV = FieldConfig.Operation, FieldConfig.Convergence
	local ORDER = { "REGULATOR_WEST", "TURBINE_NORTH", "VALVE_WEST", "REGULATOR_EAST", "TURBINE_SOUTH", "VALVE_EAST" }

	local function begin(members: { [string]: string }): any
		local round = OperationRules.open("c", 0, 1000, "CONVERGENCE")
		for member, side in members do
			expect.equal(OperationRules.join(round, member, side), true)
		end
		OperationRules.step(round, OP.SignUp)
		return round
	end
	-- One courier goes round the stations, from phase 1 on, until they have done so much.
	local function work(round: any, member: string, pieces: number, from: number): number
		local now, done, turn = from, 0, 1
		while done < pieces and round.phase == "ACTIVE" do
			for _, station in ORDER do
				if done < pieces and OperationRules.work(round, { member }, station, turn, now) then
					done += 1
				end
				now += CV.RestSeconds
			end
			turn += 1
		end
		return now
	end

	test("a side wins with its share of the work, and both are paid once", function()
		local round = begin({ a = "UPTOWN", b = "DOWNTOWN", idle = "DOWNTOWN" })
		expect.equal(round.mode, "CONTEST")
		expect.equal(round.work.need.UPTOWN, CV.Need)
		expect.equal(round.work.need.DOWNTOWN, CV.Need * 2)
		work(round, "b", CV.MinWork, 30)
		expect.equal(round.phase, "ACTIVE")
		work(round, "a", CV.Need, 30)
		expect.equal(round.phase, "RESULT")
		expect.equal(round.winner, "UPTOWN")
		expect.equal(OperationRules.earned(round, "a"), "CONVERGENCE_WON")
		expect.equal(OperationRules.earned(round, "b"), "CONVERGENCE")
		expect.equal(OperationRules.earned(round, "idle"), nil)
	end)

	test("a station counts once for a courier in each phase of gravity", function()
		local round = begin({ a = "UPTOWN", b = "DOWNTOWN" })
		expect.equal(OperationRules.work(round, { "a" }, "VALVE_WEST", 1, 30), true)
		expect.equal(OperationRules.work(round, { "a" }, "VALVE_WEST", 1, 31), false)
		expect.equal(OperationRules.work(round, { "a" }, "VALVE_WEST", 1, 60), false)
		expect.equal(OperationRules.work(round, { "a" }, "VALVE_WEST", 2, 61), true)
		expect.equal(round.score.UPTOWN, 2)
		expect.equal(OperationRules.work(round, { "a" }, "NOWHERE", 2, 62), false)
		expect.equal(OperationRules.work(round, { "stranger" }, "VALVE_EAST", 2, 62), false)
	end)

	test("no side can shut the other one out of a station", function()
		local round = begin({ a = "UPTOWN", c = "UPTOWN", b = "DOWNTOWN" })
		expect.equal(OperationRules.work(round, { "a" }, "REGULATOR_WEST", 1, 30), true)
		expect.equal(OperationRules.work(round, { "c" }, "REGULATOR_WEST", 1, 30.1), false) -- it rests for its own side
		expect.equal(OperationRules.work(round, { "b" }, "REGULATOR_WEST", 1, 30.1), true)
		expect.equal(OperationRules.work(round, { "c" }, "REGULATOR_WEST", 1, 30 + CV.RestSeconds), true)
	end)

	test("two at a valve are quicker, and it counts once for the side and once for each", function()
		expect.truthy(ConvergenceRules.seconds("VALVE_WEST", 2) < ConvergenceRules.seconds("VALVE_WEST", 1) / 2)
		expect.equal(ConvergenceRules.seconds("REGULATOR_WEST", 2), ConvergenceRules.seconds("REGULATOR_WEST", 1))
		local round = begin({ a = "UPTOWN", c = "UPTOWN", b = "DOWNTOWN" })
		expect.equal(OperationRules.work(round, { "a", "c", "b" }, "VALVE_WEST", 1, 30), true)
		expect.equal(round.score.UPTOWN, 1)
		expect.equal(round.score.DOWNTOWN, 0)
		expect.equal(round.pages.a, 1)
		expect.equal(round.pages.c, 1)
		expect.equal(round.pages.b, nil)
	end)

	test("one side alone works against the clock", function()
		local round = begin({ a = "DOWNTOWN" })
		expect.equal(round.mode, "TOGETHER")
		work(round, "a", CV.NeedTogether, 30)
		expect.equal(round.winner, "BOTH")
		expect.equal(OperationRules.earned(round, "a"), "CONVERGENCE")
		local late = begin({ a = "DOWNTOWN" })
		work(late, "a", 1, 30)
		expect.equal(OperationRules.step(late, OP.SignUp + OP.Active), "RESULT")
		expect.equal(late.winner, "NOBODY")
		expect.equal(OperationRules.earned(late, "a"), nil)
	end)

	test("when the time is up the larger share wins, not the larger number", function()
		local round = begin({ a = "UPTOWN", b = "DOWNTOWN", c = "DOWNTOWN" })
		work(round, "a", 3, 30)
		work(round, "b", 4, 30)
		OperationRules.step(round, OP.SignUp + OP.Active)
		expect.equal(round.winner, "UPTOWN")
	end)

	test("who leaves takes along what they owed and leaves what they did", function()
		local round = begin({ a = "UPTOWN", c = "UPTOWN", b = "DOWNTOWN" })
		work(round, "c", 2, 30)
		expect.equal(OperationRules.leave(round, "c"), true)
		expect.equal(round.work.need.UPTOWN, CV.Need * 2 - (CV.Need - 2))
		expect.equal(round.score.UPTOWN, 2)
		expect.equal(OperationRules.earned(round, "c"), nil)
		OperationRules.leave(round, "a")
		OperationRules.leave(round, "b")
		expect.equal(OperationRules.step(round, 40), "RESULT")
		expect.equal(OperationRules.step(round, 40 + OP.Result), "RESET")
		expect.equal(OperationRules.step(round, 40 + OP.Result + OP.Reset), "IDLE")
		expect.equal(round.work, nil)
		expect.equal(round.kind, "MANIFEST")
	end)

	test("whoever does nothing is let go, whoever works is not", function()
		local round = begin({ a = "UPTOWN", b = "DOWNTOWN" })
		expect.equal(ConvergenceRules.sleeps(round.work, 0, OP.SignUp + 1), false)
		expect.equal(ConvergenceRules.sleeps(round.work, 0, OP.SignUp + CV.IdleSeconds + 1), true)
		expect.equal(ConvergenceRules.sleeps(round.work, 1, OP.SignUp + CV.IdleSeconds + 1), false)
	end)

	test("pages do not count here, and stations not in the other kind", function()
		local round = begin({ a = "UPTOWN" })
		expect.equal(OperationRules.bring(round, "a", 30), false)
		local pages = OperationRules.open("m", 0, 1000)
		expect.equal(pages.kind, "MANIFEST")
		OperationRules.join(pages, "a", "UPTOWN")
		OperationRules.step(pages, OP.SignUp)
		expect.equal(OperationRules.work(pages, { "a" }, "VALVE_WEST", 1, 30), false)
	end)

	test("it pays no more than an operation, on the same clock", function()
		for _, pair in { { "CONVERGENCE", "OPERATION" }, { "CONVERGENCE_WON", "OPERATION_WON" } } do
			local own, old = FieldConfig.Awards[pair[1]], FieldConfig.Awards[pair[2]]
			expect.truthy(own.credits <= old.credits and own.reputation <= old.reputation and own.cooldown >= old.cooldown)
			expect.equal(own.counts[1], old.counts[1])
		end
	end)

	test("one courier can reach the quota in either phase to begin with", function()
		-- Six stations in a phase of a minute: each may be done once, whatever gravity does.
		expect.truthy(CV.NeedTogether <= #ORDER)
		expect.truthy(OP.Active >= 120 and OP.Active <= 120)
	end)

	onDivide("every station stands in the yard, the same way for both sides, and has its words", function()
		local middle = (Spots.get("STAND_UPTOWN") :: Vector3):Lerp(Spots.get("STAND_DOWNTOWN") :: Vector3, 0.5).X
		local xs: { [string]: number } = {}
		for id, station in CV.Stations do
			local at = Spots.get(id)
			expect.truthy(at ~= nil and Spots.within(FieldConfig.Yard.Floor, at :: Vector3))
			xs[station.work] = (xs[station.work] or 0) + (at :: Vector3).X - middle
			for _, side in { "UPTOWN", "DOWNTOWN" } do
				for _, key in { `cv.{station.work}.{side}`, `cv.hold.{station.work}.{side}`, `cv.{station.work}.hint`, `cv.{station.work}.against`, `spot.{station.work}` } do
					expect.truthy(UptownStrings.has(key))
				end
			end
		end
		for _, off in xs do
			expect.near(off, 0, 0.5)
		end
	end)
end
