--!strict
-- The First Ascension and the trials: a step is closed by what was really done, and mastery is more than one good try.

return function(t: any)
	local GravityTown = game.ReplicatedStorage.GravityTown
	local AscensionRules = require(GravityTown.AscensionRules)
	local RescueRules = require(GravityTown.RescueRules)
	local TrainingRules = require(GravityTown.TrainingRules)
	local test, expect = t.test, t.expect

	local function doing(position: Vector3, how: { string }): any
		local is = { position = position, dashing = false, standing = false, hooked = false }
		for _, name in how do
			(is :: any)[name] = true
		end
		return is
	end

	test("the seven steps come in their order", function()
		local ids = {}
		for _, step in AscensionRules.Steps do
			table.insert(ids, step.id)
		end
		expect.equal(table.concat(ids, " "), "LIFT DASH HOOK ROUTE CREATURE RESCUE TRIALS")
		expect.equal((AscensionRules.current({}) :: any).id, "LIFT")
		expect.equal((AscensionRules.current({ ["asc.step"] = 2 }) :: any).id, "HOOK")
		expect.equal(AscensionRules.current({ ["asc.step"] = 7 }), nil)
		expect.equal(AscensionRules.isOver({ ["asc.step"] = 999 }), true)
	end)

	test("no tool before its proof, and an old player keeps both", function()
		expect.equal(AscensionRules.hasDash({}, 0), false)
		expect.equal(AscensionRules.hasHook({}, 0), false)
		expect.equal(AscensionRules.hasDash({ ["asc.step"] = 1 }, 0), true)
		expect.equal(AscensionRules.hasHook({ ["asc.step"] = 2 }, 0), false)
		expect.equal(AscensionRules.hasHook({ ["asc.step"] = 3, ["asc.hook"] = 1 }, 0), true)
		expect.equal(AscensionRules.hasHook({}, 12), true)
	end)

	test("a ring for the dash wants a dash, a disc for the hook wants the hook", function()
		local ring = AscensionRules.Steps[2].marks[1]
		expect.equal(AscensionRules.takes(ring, doing(ring.at, {})), false)
		expect.equal(AscensionRules.takes(ring, doing(ring.at, { "dashing" })), true)
		expect.equal(AscensionRules.takes(ring, doing(ring.at + Vector3.new(0, 9, 0), { "dashing" })), false)
		local disc = AscensionRules.Steps[3].marks[1]
		local there = disc.at + Vector3.new(0, 3, 0)
		expect.equal(AscensionRules.takes(disc, doing(there, { "standing" })), false) -- the stairs are no proof
		expect.equal(AscensionRules.takes(disc, doing(there, { "standing", "hooked" })), true)
	end)

	test("every place to hook is in reach of where one stands for it", function()
		local HookRules = require(game.ReplicatedStorage.GravityLab.GravityConfig).Hook
		for _, step in AscensionRules.Steps do
			for _, mark in step.marks do
				if mark.from then
					expect.truthy((mark.at - mark.from).Magnitude <= HookRules.Range + mark.radius)
				end
			end
		end
	end)

	test("mastery needs three clean runs, and a bronze is none", function()
		local flags: { [string]: number } = {}
		local isBest, mastered = TrainingRules.note(flags, "FLIGHT", 40, TrainingRules.medal("FLIGHT", 40, 0))
		expect.equal(isBest, true)
		expect.equal(mastered, false)
		expect.equal(TrainingRules.record(flags, "FLIGHT").proven, true)
		expect.equal(TrainingRules.record(flags, "FLIGHT").clean, 0)
		for turn = 1, 3 do
			local _, now = TrainingRules.note(flags, "FLIGHT", 12, TrainingRules.medal("FLIGHT", 12, 0))
			expect.equal(now, turn == 3)
		end
		local _, again = TrainingRules.note(flags, "FLIGHT", 11, "GOLD")
		expect.equal(again, false) -- told once
		expect.near(TrainingRules.record(flags, "FLIGHT").best :: number, 11, 1e-9)
		expect.equal(TrainingRules.record(flags, "VECTORS").proven, false)
	end)

	test("gold is fast and without a slip", function()
		expect.equal(TrainingRules.medal("FLIGHT", 10, 0), "GOLD")
		expect.equal(TrainingRules.medal("FLIGHT", 10, 1), "SILVER")
		expect.equal(TrainingRules.medal("FLIGHT", 13, 1), "SILVER")
		expect.equal(TrainingRules.medal("VECTORS", 60, 0), "BRONZE")
	end)

	test("the room of many vectors pulls to five sides, ends on the floor, and every pad can be stood on", function()
		local seen: { [string]: boolean } = {}
		for _, pad in TrainingRules.Vectors.pads do
			local key = `{math.round(pad.pull.X * 10)},{math.round(pad.pull.Y * 10)},{math.round(pad.pull.Z * 10)}`
			seen[key] = true
			expect.equal(TrainingRules.isInChamber(pad.at - pad.pull * 3), true)
			expect.equal(TrainingRules.isOnPad(pad, pad.at - pad.pull * 3), true)
			expect.equal(TrainingRules.isOnPad(pad, pad.at - pad.pull * 9), false)
		end
		local count = 0
		for _ in seen do
			count += 1
		end
		expect.equal(count, 5) -- the sixth is the side people look in from
		local pads = TrainingRules.Vectors.pads
		expect.near(pads[#pads].pull.Y, -1, 1e-5)
	end)

	test("somebody is only safe inside the shelter", function()
		expect.equal(RescueRules.isAt(RescueRules.Shelter, RescueRules.Shelter, RescueRules.SHELTER_STUDS), true)
		expect.equal(RescueRules.isAt(RescueRules.Shelter + Vector3.new(0, 14, 0), RescueRules.Shelter, RescueRules.SHELTER_STUDS), false)
		for _, place in RescueRules.Places do
			expect.equal(RescueRules.isAt(place.at, RescueRules.Shelter, RescueRules.SHELTER_STUDS), false)
		end
	end)
end
