--!strict
-- The living island (GT-RESET-03): what stands in the chamber for a session, the hook trial, what there is to find, and the
-- Orbital Pulse from its warning to its end.

return function(t: any)
	local GravityTown = game.ReplicatedStorage.GravityTown
	local AscensionRules = require(GravityTown.AscensionRules)
	local ExplorationRules = require(GravityTown.ExplorationRules)
	local Preparation = require(GravityTown.Preparation)
	local PulseRules = require(GravityTown.PulseRules)
	local SessionPlan = require(GravityTown.SessionPlan)
	local TrainingRules = require(GravityTown.TrainingRules)
	local UptownStrings = require(GravityTown.UptownStrings)
	local test, expect = t.test, t.expect

	local function counts(mode: string?): { [string]: number }
		local list: { [string]: number } = {}
		for _, module in SessionPlan.modules(mode) do
			list[module.asset] = (list[module.asset] or 0) + 1
		end
		return list
	end

	test("without a session nothing stands in the chamber, and every mode has pieces of its own", function()
		expect.equal(#SessionPlan.modules(nil), 0)
		expect.equal(#SessionPlan.modules("SOMETHING"), 0)
		expect.equal(counts("FLIGHT").InstituteRing, 5)
		expect.equal(counts("VECTORS").InstituteRing, nil)
		expect.equal(counts("VECTORS").TrialDisc, #TrainingRules.Vectors.pads - 1)
		expect.truthy((counts("VECTORS").SessionArrow or 0) >= 10)
		expect.equal(counts("HOOK").SessionPlate, 3)
		expect.equal(counts("HOOK").InstituteRing, nil)
	end)

	test("the pieces stand where the trial is, inside the chamber, each once", function()
		for index, ring in TrainingRules.Flight.rings do
			expect.near((SessionPlan.modules("FLIGHT")[index].at.Position - ring).Magnitude, 0, 0.01)
		end
		for _, mode in TrainingRules.Modes do
			local seen = {}
			for _, module in SessionPlan.modules(mode) do
				expect.equal(seen[module.id], nil)
				seen[module.id] = true
				expect.truthy(TrainingRules.isInChamber(module.at.Position, 16))
			end
		end
	end)

	test("an arrow of the vectors points where the floor goes next", function()
		local pads = TrainingRules.Vectors.pads
		for _, module in SessionPlan.modules("VECTORS") do
			if module.asset == "SessionArrow" then
				expect.near(module.at.UpVector:Dot(pads[module.order + 1].pull), 1, 1e-3)
			end
		end
	end)

	test("the plates hang under the ledges of the hook trial", function()
		for index, module in SessionPlan.modules("HOOK") do
			local mark = TrainingRules.Hook.marks[index]
			if module.asset == "SessionPlate" and mark then
				local offset = mark.at - module.at.Position
				expect.truthy(offset.Y > 0 and offset.Y < 6)
				expect.truthy(Vector3.new(offset.X, 0, offset.Z).Magnitude < 8)
			end
		end
	end)

	test("the hook trial has its own place, medals and record, and no weight in the index", function()
		expect.equal(TrainingRules.startAt(TrainingRules.Hook.start + Vector3.new(0, 3, 0)), "HOOK")
		expect.equal(TrainingRules.startAt(TrainingRules.Flight.start + Vector3.new(0, 3, 0)), "FLIGHT")
		expect.equal(TrainingRules.isInTrial("HOOK", TrainingRules.Hook.start), true)
		expect.equal(TrainingRules.isInTrial("FLIGHT", TrainingRules.Hook.start), false)
		expect.equal(TrainingRules.medal("HOOK", 20, 0), "GOLD")
		expect.equal(TrainingRules.medal("HOOK", 20, 1), "SILVER")
		expect.equal(TrainingRules.medal("HOOK", 90, 0), "BRONZE")
		local flags: { [string]: number } = {}
		local before = Preparation.of({ flags = flags, upgrades = {}, deliveries = 0 }).index
		for _ = 1, 3 do
			TrainingRules.note(flags, "HOOK", 20, "GOLD")
		end
		expect.equal(TrainingRules.record(flags, "HOOK").mastered, true)
		expect.equal(Preparation.of({ flags = flags, upgrades = {}, deliveries = 0 }).index, before)
		expect.equal(AscensionRules.Steps[3].marks[1].at, TrainingRules.Hook.marks[1].at)
	end)

	test("the lectern recommends what the index lacks", function()
		local function next_(flags: { [string]: number }): (string, string)
			return SessionPlan.recommend(flags, Preparation.of({ flags = flags, upgrades = {}, deliveries = 0 }))
		end
		expect.equal((next_({})), "FLIGHT")
		expect.equal((next_({ ["tr.flight.runs"] = 1 })), "VECTORS")
		local all = { ["asc.step"] = 7, ["asc.dash"] = 1, ["asc.hook"] = 1, ["tr.flight.runs"] = 5, ["tr.flight.clean"] = 3, ["tr.vectors.runs"] = 5, ["tr.vectors.clean"] = 3 }
		expect.equal((next_(all)), "GUARDIAN")
		all["fight.driftling"], all["fight.guardian.solo"], all["fight.guardian.team"] = 5, 1, 1
		expect.equal((next_(all)), "HOOK")
	end)

	test("every square is written down once, where it is, and not on the way past above it", function()
		expect.equal(#ExplorationRules.Places, 21)
		local flags: { [string]: number } = {}
		for _, place in ExplorationRules.Places do
			local at = ExplorationRules.placeAt(place.at + Vector3.new(0, 3, 0))
			expect.equal(if at then at.id else nil, place.id)
			expect.equal(ExplorationRules.placeAt(place.at + Vector3.new(0, 80, 0)), nil)
			expect.equal(ExplorationRules.note(flags, place.id), true)
			expect.equal(ExplorationRules.note(flags, place.id), false)
		end
		expect.equal((ExplorationRules.count(flags, "PLACE")), 21)
		expect.equal(ExplorationRules.title(flags), "title.PLACES")
		expect.equal(ExplorationRules.title({}), nil)
		expect.equal(Preparation.of({ flags = flags, upgrades = {}, deliveries = 0 }).index, Preparation.of({ flags = {}, upgrades = {}, deliveries = 0 }).index)
	end)

	test("a stone is read from its own floor, and the one on the ceiling only by who stands on the ceiling", function()
		expect.equal(#ExplorationRules.Stones, 6)
		local flags: { [string]: number } = {}
		for _, stone in ExplorationRules.Stones do
			local off = Vector3.new(0, if stone.up then -3 else 3, 0)
			local here = ExplorationRules.stoneAt(stone.at + off + Vector3.new(2.5, 0, 0))
			expect.equal(if here then here.id else nil, stone.id)
			expect.equal(ExplorationRules.stoneAt(stone.at - off), nil)
			expect.equal(ExplorationRules.stoneAt(stone.at + off * 4), nil)
			expect.equal(ExplorationRules.stoneAt(stone.at + off + Vector3.new(0, 0, 9)), nil)
			expect.equal(ExplorationRules.note(flags, stone.id), true)
			expect.equal(ExplorationRules.note(flags, stone.id), false)
			for _, key in { "", ".hint", ".title", ".line" } do
				expect.truthy(UptownStrings.get(`ex.{stone.id}{key}`) ~= `ex.{stone.id}{key}`)
			end
		end
		expect.equal((ExplorationRules.count(flags, "STONE")), 6)
		expect.equal(ExplorationRules.title(flags), "title.ORBITS")
		expect.equal(Preparation.of({ flags = flags, upgrades = {}, deliveries = 0 }).index, Preparation.of({ flags = {}, upgrades = {}, deliveries = 0 }).index)
	end)

	test("the page leads to a stone only once the old map was read, and to a square always", function()
		for _, entry in ExplorationRules.Entries do
			if entry.group == "STONE" then
				expect.equal(ExplorationRules.leadOf({}, entry), nil)
				expect.equal(ExplorationRules.leadOf({ [ExplorationRules.key("STARMAP")] = 1 }, entry), entry.at)
			elseif entry.group == "PLACE" then
				expect.equal(ExplorationRules.leadOf({}, entry), entry.at)
			end
		end
	end)

	test("whoever had found everything before there were stones keeps the title", function()
		local flags: { [string]: number } = { ["fight.driftling"] = 1, ["fight.guardian.solo"] = 1, ["fight.guardian.team"] = 1, [ExplorationRules.PULSE] = 1 }
		for _, trial in TrainingRules.Modes do
			TrainingRules.note(flags, trial, 20, "GOLD")
		end
		for _, entry in ExplorationRules.Entries do
			if not entry.later and (entry.group == "PLACE" or entry.group == "FIND") then
				ExplorationRules.note(flags, entry.id)
			end
		end
		expect.equal((ExplorationRules.count(flags, "STONE")), 0)
		expect.equal(ExplorationRules.title(flags), "title.ISLAND")
	end)

	test("everything on the page has a name", function()
		for _, entry in ExplorationRules.Entries do
			expect.truthy(UptownStrings.get(`ex.{entry.id}`) ~= `ex.{entry.id}`)
		end
		for _, phase in { "IDLE", "WARNING", "ACTIVE", "SUCCESS", "FAILURE" } do
			expect.truthy(UptownStrings.get(`pulse.board.{phase}`, { time = "0:10" }) ~= `pulse.board.{phase}`)
		end
	end)

	-- Lets an event run: `who` says where each of them stands, by the pull of the moment. Returns the state and the events.
	local function run(who: (state: PulseRules.State, now: number) -> { [any]: number }, seconds: number): (PulseRules.State, { [string]: number })
		local state, now, seen = PulseRules.new(0), 0, {} :: { [string]: number }
		state.till = 0
		while now < seconds do
			local event = PulseRules.advance(state, now, 0.1, if state.phase == "ACTIVE" then who(state, now) else {})
			if event then
				seen[event] = (seen[event] or 0) + 1
				if event == "SUCCESS" or event == "FAILURE" then
					break
				end
			end
			now += 0.1
		end
		return state, seen
	end

	-- Holds what is left on the floor of the moment, two seconds after every turn.
	local function helper(state: PulseRules.State, now: number): number
		if state.flipAt - now > PulseRules.FLIP - 2 then
			return 0
		end
		for index, anchor in PulseRules.Anchors do
			if anchor.up == state.up and state.charges[index] < 1 then
				return index
			end
		end
		return 0
	end

	test("one person alone can steady the pulse in time", function()
		local state, seen = run(function(state, now)
			return { a = helper(state, now) }
		end, 200)
		expect.equal(seen.WARNING, 1)
		expect.equal(seen.SUCCESS, 1)
		expect.equal(state.most, 1)
		expect.equal(PulseRules.tookPart(state, "a"), true)
	end)

	test("four ask for more, and one of them only watched", function()
		expect.truthy(PulseRules.pace(4) < PulseRules.pace(1))
		expect.equal(PulseRules.pace(9), PulseRules.pace(4))
		local state, seen = run(function(state, now)
			local up = helper(state, now)
			return { a = up, b = up, c = up, d = 0 }
		end, 200)
		expect.equal(seen.SUCCESS, 1)
		expect.equal(state.most, 4)
		expect.equal(PulseRules.tookPart(state, "a"), true)
		expect.equal(PulseRules.tookPart(state, "d"), false)
	end)

	test("nobody there: it breaks off, and begins again later with nothing left of it", function()
		local state, seen = run(function()
			return {}
		end, 200)
		expect.equal(seen.FAILURE, 1)
		expect.equal(PulseRules.advance(state, state.till + 0.1, 0.1, {}), "IDLE")
		expect.equal(PulseRules.advance(state, state.till + 0.1, 0.1, {}), "WARNING")
		expect.equal(state.serial, 2)
		expect.equal(PulseRules.done(state), 0)
	end)

	test("an anchor is held from its own floor only", function()
		local floor, ring = PulseRules.Anchors[1], PulseRules.Anchors[2]
		expect.equal(PulseRules.anchorAt(floor.at + Vector3.new(4, 3, 0), false), 1)
		expect.equal(PulseRules.anchorAt(floor.at + Vector3.new(4, 3, 0), true), nil)
		expect.equal(PulseRules.anchorAt(ring.at + Vector3.new(0, -3, 4), true), 2)
		expect.equal(PulseRules.anchorAt(ring.at + Vector3.new(0, -3, 4), false), nil)
		expect.equal(PulseRules.isInside(PulseRules.CENTRE + Vector3.new(0, 3, 0)), true)
		expect.equal(PulseRules.isInside(PulseRules.CENTRE + Vector3.new(40, 3, 0)), false)
	end)
end
