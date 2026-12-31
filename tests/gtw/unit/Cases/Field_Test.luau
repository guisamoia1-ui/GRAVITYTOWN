--!strict
-- Phase 4: the work couriers do together or against a machine. Every way into and out of a crew, a round and a payment, as
-- pure rules: nobody is paid twice, for nothing, or held by somebody who left.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local Lab = game.ReplicatedStorage.GravityLab
	local Carriage = require(Lab.Carriage)
	local ContractRules = require(Town.ContractRules)
	local CrewRules = require(Town.CrewRules)
	local DeliveryConfig = require(Town.DeliveryConfig)
	local FieldConfig = require(Town.FieldConfig)
	local FieldMotion = require(Town.FieldMotion)
	local OperationRules = require(Town.OperationRules)
	local WatchRules = require(Town.WatchRules)
	local Ledger = require(game.ServerScriptService.GravityTownServer.Ledger)
	local ProfileSchema = require(game.ServerScriptService.GravityTownServer.Profile.ProfileSchema)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onDivide = t.part(Realm.Divide, "the neutral ground")
	local CREW, OP, YARD = FieldConfig.Crew, FieldConfig.Operation, FieldConfig.Yard

	local function always()
		return true
	end
	-- Holds the next post from beginning to end.
	local function holdNext(crew: any, now: number): number
		local post = (CrewRules.nextPosts(crew) :: { string })[1]
		expect.equal(CrewRules.hold(crew, CrewRules.holder(crew), post, now), true)
		local till = now + (if crew.helper then CREW.HoldSeconds else CREW.SoloSeconds)
		expect.equal(CrewRules.step(crew, till - 0.1, always), nil)
		expect.equal(CrewRules.step(crew, till, always), "HELD")
		return till
	end

	test("crew: two couriers, three posts, one delivery; each earns once", function()
		local crew = CrewRules.new("c1", "a", false, 0, 1000)
		expect.equal(CrewRules.take(crew, "a"), false) -- nobody has said yes yet
		expect.equal(CrewRules.join(crew, "a", 1), false) -- not with oneself
		expect.equal(CrewRules.join(crew, "b", 1), true)
		expect.equal(CrewRules.join(crew, "c", 1), false) -- there is one second place
		expect.equal(CrewRules.take(crew, "b"), false) -- the roles stay
		expect.equal(CrewRules.take(crew, "a"), true)
		expect.equal(CrewRules.deliver(crew, "a"), false) -- not before the posts
		expect.equal(CrewRules.hold(crew, "a", CREW.Posts[1][1], 2), false) -- the carrier does not steady
		expect.equal(CrewRules.hold(crew, "b", CREW.Posts[3][1], 2), false) -- not out of turn
		local now = 2
		for _ = 1, #CREW.Posts do
			now = holdNext(crew, now)
		end
		expect.equal(CrewRules.nextPosts(crew), nil)
		expect.equal(CrewRules.earned(crew, "a"), nil)
		expect.equal(CrewRules.deliver(crew, "b"), false)
		expect.equal(CrewRules.deliver(crew, "a"), true)
		expect.equal(CrewRules.deliver(crew, "a"), false)
		expect.equal(CrewRules.earned(crew, "a"), "GREAT_CARGO")
		expect.equal(CrewRules.earned(crew, "b"), "GREAT_CARGO")
		expect.equal(CrewRules.earned(crew, "c"), nil)
	end)

	test("crew: whoever stays goes on alone, whoever leaves gets nothing", function()
		local crew = CrewRules.new("c2", "a", false, 0, 1000)
		CrewRules.join(crew, "b", 1)
		CrewRules.take(crew, "a")
		local now = holdNext(crew, 2)
		CrewRules.leave(crew, "a") -- the one with the cargo
		expect.equal(crew.state, "LOOSE")
		expect.equal(crew.carrier, "b")
		expect.equal(crew.helper, nil)
		expect.equal(#crew.posts, 1) -- the way behind them still counts
		expect.equal(CrewRules.take(crew, "b"), true)
		now = holdNext(crew, now)
		now = holdNext(crew, now)
		expect.equal(CrewRules.deliver(crew, "b"), true)
		expect.equal(CrewRules.earned(crew, "b"), "GREAT_CARGO_SOLO")
		expect.equal(CrewRules.earned(crew, "a"), nil)
		CrewRules.leave(crew, "b")
		expect.equal(crew.state, "DONE") -- too late to change anything
	end)

	test("crew: a second courier who held one post of three is not paid", function()
		local crew = CrewRules.new("c3", "a", true, 0, 1000)
		CrewRules.take(crew, "a")
		local now = 1
		for _ = 1, 3 do
			now = holdNext(crew, now)
		end
		crew.helper, crew.steadied = "b", { b = 1, a = 2 }
		CrewRules.deliver(crew, "a")
		expect.equal(CrewRules.earned(crew, "b"), nil)
		expect.equal(CrewRules.earned(crew, "a"), "GREAT_CARGO")
	end)

	test("crew: falls, time, an empty invitation and walking away from a post", function()
		local crew = CrewRules.new("c4", "a", true, 0, 1000)
		for fall = 1, CREW.MaxDrops do
			CrewRules.take(crew, "a")
			expect.equal(CrewRules.drop(crew), true)
			expect.equal(crew.state, "LOOSE")
		end
		CrewRules.take(crew, "a")
		CrewRules.drop(crew)
		expect.equal(crew.state, "FAILED")
		expect.equal(crew.reason, "DROPPED")
		local late = CrewRules.new("c5", "a", true, 0, 1000)
		expect.equal(CrewRules.step(late, CREW.Seconds, always), "FAILED")
		expect.equal(late.reason, "LATE")
		local lonely = CrewRules.new("c6", "a", false, 0, 1000)
		expect.equal(CrewRules.step(lonely, FieldConfig.INVITE_SECONDS, always), "FAILED")
		expect.equal(lonely.reason, "NOBODY")
		expect.equal(CrewRules.join(lonely, "b", 99), false)
		local away = CrewRules.new("c7", "a", true, 0, 1000)
		CrewRules.take(away, "a")
		CrewRules.hold(away, "a", CREW.Posts[1][1], 1)
		expect.equal(CrewRules.step(away, 2, function()
			return false
		end), "LET_GO")
		expect.equal(#away.posts, 0)
		local alone = CrewRules.new("c8", "a", false, 0, 1000)
		expect.equal(CrewRules.alone(alone, "b", 1), false)
		expect.equal(CrewRules.alone(alone, "a", 1), true)
		expect.equal(CrewRules.take(alone, "a"), true)
	end)

	test("award: one occurrence is paid once, also long after its receipt was forgotten", function()
		local account = Ledger.new("UPTOWN")
		local kind, award = "GREAT_CARGO", FieldConfig.Awards.GREAT_CARGO
		local receipt = Ledger.award(account, award, kind, "x1", 5000, 5100)
		expect.equal(receipt ~= nil, true)
		expect.equal(account.credits, award.credits)
		expect.equal(account.reputation, award.reputation)
		expect.equal(account.delivered.GREAT_CARGO, 1)
		expect.equal(Ledger.award(account, award, kind, "x1", 5000, 5101), nil)
		-- another name for the same work, or work that ran beside it
		expect.equal(Ledger.award(account, award, kind, "x2", 5050, 5200), nil)
		for index = 1, Ledger.HISTORY + 5 do
			Ledger.remember(account, { contractId = `filler-{index}`, templateId = "MARKET_RATES", credits = 0, reputation = 0 })
		end
		expect.equal(account.receipts[`{kind}/x1`], nil)
		expect.equal(Ledger.award(account, award, kind, "x1", 5000, 9000), nil)
		expect.equal(account.credits, award.credits)
		expect.equal(Ledger.mayEarn(account, award, 5100 + award.cooldown - 1), false)
		expect.equal(Ledger.mayEarn(account, award, 5100 + award.cooldown), true)
		-- work that began after the payment, and ended before its time
		expect.equal(Ledger.award(account, award, kind, "x3", 5110, 5100 + award.cooldown - 1), nil)
		expect.equal(account.credits, award.credits)
		expect.equal(Ledger.award(account, award, kind, "x4", 5110, 5100 + award.cooldown) ~= nil, true)
	end)

	test("award: a rescue and a crew wait for themselves, and all of it is kept in a profile", function()
		local account = Ledger.new("DOWNTOWN")
		Ledger.award(account, FieldConfig.Awards.CARGO_RESCUE, "CARGO_RESCUE", "r", 100, 200)
		expect.equal(Ledger.mayEarn(account, FieldConfig.Awards.GREAT_CARGO, 201), true)
		expect.equal(Ledger.mayEarn(account, FieldConfig.Awards.CARGO_RESCUE, 201), false)
		Ledger.award(account, FieldConfig.Awards.SALVAGE_RUN, "SALVAGE_RUN", "s", 100, 200)
		expect.equal(account.delivered.MANIFEST_PAGE, 1)
		-- a round and a run count for the same page, and each keeps its own time
		expect.equal(Ledger.mayEarn(account, FieldConfig.Awards.OPERATION, 201), true)
		local back = ProfileSchema.decode(ProfileSchema.encode(account, nil))
		expect.equal(back.delivered.CARGO_RESCUE, 1)
		expect.equal(back.lastPaid.CARGO_RESCUE, 200)
		expect.equal(back.credits, account.credits)
	end)

	onDivide("rescue: the found cargo is a new contract on the way that pays its share and no bonus", function()
		local template = DeliveryConfig.Templates.WEIGHT_SLIPS
		local contract = ContractRules.resumed("new", template, 100, 0.8, 50)
		expect.equal(contract.status, "IN_TRANSIT")
		expect.equal(ContractRules.hasCargo(contract), true)
		expect.equal(ContractRules.deliver(contract, template.destination, 60), nil)
		local account = Ledger.new("UPTOWN")
		local receipt = Ledger.pay(account, contract)
		expect.equal(receipt.credits, math.floor(template.credits * 0.8))
		expect.equal(receipt.bonus or 0, 0)
		expect.equal(Ledger.pay(account, contract), nil)
	end)

	test("lift: the car is where the time says, and a seat ends with its trip", function()
		local trip = { trip = 3, from = Vector3.zero, to = Vector3.new(0, 210, 0), startAt = 10, duration = 14 }
		expect.equal(Carriage.floorAt(trip, 5), Vector3.zero)
		expect.equal(Carriage.floorAt(trip, 24), trip.to)
		expect.equal(math.abs(Carriage.floorAt(trip, 17).Y - 105) < 0.01, true)
		local fastest = 0
		for step = 0, 139 do
			fastest = math.max(fastest, (Carriage.floorAt(trip, 10.1 + step / 10) - Carriage.floorAt(trip, 10 + step / 10)).Magnitude * 10)
		end
		expect.equal(fastest < 26, true) -- studs a second, for whoever is held to it
		local car, root = Instance.new("Part"), Instance.new("Part")
		car:SetAttribute("Id", "TEST_LIFT")
		car:SetAttribute("Trip", 3)
		car:SetAttribute("From", trip.from)
		car:SetAttribute("To", trip.to)
		car:SetAttribute("StartAt", 10)
		car:SetAttribute("Duration", 14)
		car.Parent = workspace
		game:GetService("CollectionService"):AddTag(car, Carriage.TAG)
		expect.equal(Carriage.seatOf(root, 12), nil)
		Carriage.board(root, "TEST_LIFT", 3, Vector3.new(2, 3, 1))
		local seat = Carriage.seatOf(root, 9.9) :: Vector3
		expect.equal((seat - Vector3.new(2, 3, 1)).Magnitude < 0.05, true)
		expect.equal((Carriage.seatOf(root, 24.2) :: Vector3).Y, 213)
		expect.equal(Carriage.seatOf(root, 24 + Carriage.SETTLE_SECONDS), nil)
		root:SetAttribute(Carriage.RIDE_TRIP, 2) -- of an earlier trip
		expect.equal(Carriage.seatOf(root, 12), nil)
		car:Destroy()
		root:SetAttribute(Carriage.RIDE_TRIP, 3)
		expect.equal(Carriage.seatOf(root, 12), nil) -- no car, no hold
	end)

	test("machine: warns first, takes only what is carried in front of it, and a shield stops it", function()
		local function seen(offset: Vector3, carries: boolean, shielded: boolean)
			return { key = "a", offset = offset, carries = carries, shielded = shielded }
		end
		local watch = WatchRules.new()
		expect.equal(WatchRules.step(watch, 0, { seen(Vector3.new(3, 0, 0), false, false) }), nil) -- empty hands
		expect.equal(WatchRules.step(watch, 0, { seen(Vector3.new(3, YARD.SightHeight + 1, 0), true, false) }), nil) -- overhead
		expect.equal(WatchRules.step(watch, 0, { seen(Vector3.new(3, 0, 0), true, false) }), "ALERT")
		expect.equal(WatchRules.step(watch, YARD.WindUp - 0.1, { seen(Vector3.new(3, 0, 0), true, false) }), nil)
		expect.equal(WatchRules.step(watch, YARD.WindUp, { seen(Vector3.new(3, 0, 0), true, false) }), "TOOK")
		expect.equal(WatchRules.step(watch, YARD.WindUp + 1, { seen(Vector3.new(3, 0, 0), true, false) }), nil) -- it rests
		watch = WatchRules.new()
		WatchRules.step(watch, 0, { seen(Vector3.new(3, 0, 0), true, false) })
		expect.equal(WatchRules.step(watch, YARD.WindUp, { seen(Vector3.new(3, 0, 0), true, true) }), "BLOCKED")
		watch = WatchRules.new()
		WatchRules.step(watch, 0, { seen(Vector3.new(3, 0, 0), true, false) })
		expect.equal(WatchRules.step(watch, YARD.WindUp, { seen(Vector3.new(YARD.ReachStuds + 1, 0, 0), true, false) }), "MISSED")
		expect.equal(WatchRules.stun(watch, 9), true)
		expect.equal(WatchRules.stun(watch, 9), false)
	end)

	test("pages float with gravity and come down again", function()
		expect.equal(FieldMotion.risen({ phase = "DOWN", elapsed = 30 }), 0)
		expect.equal(FieldMotion.risen({ phase = "UP", elapsed = 30 }), 1)
		expect.equal(FieldMotion.risen({ phase = "UP", elapsed = 0 }), 0)
		expect.equal(FieldMotion.walk(Vector3.zero, Vector3.new(10, 0, 0), 5, 10, 10), Vector3.new(5, 0, 0))
	end)

	test("operation: two sides, one winner, pay only for whoever brought something", function()
		local round = OperationRules.open("o1", 0, 1000)
		expect.equal(OperationRules.join(round, "a", "UPTOWN"), true)
		expect.equal(OperationRules.join(round, "a", "DOWNTOWN"), false)
		expect.equal(OperationRules.join(round, "n", "NEUTRAL"), false)
		OperationRules.join(round, "b", "DOWNTOWN")
		OperationRules.join(round, "idle", "UPTOWN")
		expect.equal(OperationRules.bring(round, "a", 1), false) -- not yet
		expect.equal(OperationRules.step(round, OP.SignUp), "ACTIVE")
		expect.equal(round.mode, "CONTEST")
		expect.equal(OperationRules.join(round, "late", "UPTOWN"), false)
		expect.equal(OperationRules.bring(round, "stranger", 30), false)
		expect.equal(OperationRules.bring(round, "b", 30), true)
		for _ = 1, OP.Target do
			OperationRules.bring(round, "a", 31)
		end
		expect.equal(round.phase, "RESULT") -- the target ends it at once
		expect.equal(OperationRules.bring(round, "a", 32), false)
		expect.equal(round.winner, "UPTOWN")
		expect.equal(OperationRules.earned(round, "a"), "OPERATION_WON")
		expect.equal(OperationRules.earned(round, "b"), "OPERATION")
		expect.equal(OperationRules.earned(round, "idle"), nil)
		expect.equal(OperationRules.step(round, 31 + OP.Result), "RESET")
		expect.equal(OperationRules.step(round, 31 + OP.Result + OP.Reset), "IDLE")
		expect.equal(OperationRules.count(round), 0)
		expect.equal(round.winner, nil)
	end)

	test("operation: nobody, one side only, everybody gone, a tie", function()
		local empty = OperationRules.open("o2", 0, 1000)
		expect.equal(OperationRules.step(empty, OP.SignUp), "RESET")
		local alone = OperationRules.open("o3", 0, 1000)
		OperationRules.join(alone, "a", "DOWNTOWN")
		OperationRules.step(alone, OP.SignUp)
		expect.equal(alone.mode, "TOGETHER")
		expect.equal(alone.target, OP.Quota)
		for _ = 1, OP.Quota do
			OperationRules.bring(alone, "a", 40)
		end
		expect.equal(alone.winner, "BOTH")
		expect.equal(OperationRules.earned(alone, "a"), "OPERATION")
		local gone = OperationRules.open("o4", 0, 1000)
		OperationRules.join(gone, "a", "UPTOWN")
		OperationRules.join(gone, "b", "DOWNTOWN")
		OperationRules.step(gone, OP.SignUp)
		OperationRules.bring(gone, "a", 30)
		expect.equal(OperationRules.leave(gone, "a"), true)
		expect.equal(OperationRules.leave(gone, "a"), false)
		expect.equal(OperationRules.earned(gone, "a"), nil)
		OperationRules.leave(gone, "b")
		expect.equal(OperationRules.step(gone, 31), "RESULT")
		local tie = OperationRules.open("o5", 0, 1000)
		OperationRules.join(tie, "a", "UPTOWN")
		OperationRules.join(tie, "b", "DOWNTOWN")
		OperationRules.step(tie, OP.SignUp)
		OperationRules.bring(tie, "a", 30)
		OperationRules.bring(tie, "b", 30)
		OperationRules.step(tie, OP.SignUp + OP.Active)
		expect.equal(tie.winner, "BOTH")
		expect.equal(OperationRules.earned(tie, "b"), "OPERATION")
	end)

	test("every state of an avatar has its words", function()
		local Strings = require(game.ReplicatedStorage.GravityLab.Strings) :: any
		for _, state in { "GROUNDED", "FREE", "ANCHORED", "RIDING", "RECOVERING" } do
			local key = `state.{string.lower(state)}`
			expect.truthy(Strings.get(key) ~= key)
		end
	end)
end
