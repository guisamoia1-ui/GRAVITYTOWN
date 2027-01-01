--!strict
-- The rules of discovery, without a place. Run from the command bar or by the lab's test script:
--   require(game.ServerStorage.CreatureForgeTests.EncounterSpec)()
return function(): { { name: string, ok: boolean, note: string } }
	local Encounter = require(game.ReplicatedStorage.CreatureForge.Encounter)
	local results = {}
	local spec = { range = 80, debounce = 0.35, release = 1.5, idle = 20, hold = nil, reveal = 13, part = 2, reset = 7, active = 5, fast = 1.6 }
	local function at(d: number, sight: boolean?, commit: boolean?, key: any?)
		return { key = key or "a", distance = d, sight = sight ~= false, commit = commit == true }
	end
	local function run(state: any, s: any, from: number, to: number, observers: { any }): number
		local t = from
		while t < to do
			t = math.min(to, t + 1 / 20)
			Encounter.step(state, s, t, observers)
		end
		return t
	end
	local function test(name: string, fn: () -> ())
		local ok, err = pcall(fn)
		table.insert(results, { name = name, ok = ok, note = if ok then "" else tostring(err) })
	end
	test("out of range it sleeps", function()
		local s = Encounter.new(0)
		run(s, spec, 0, 30, { at(81) })
		assert(s.name == "DORMANT" and s.cycle == 0)
	end)
	test("in range without sight it sleeps", function()
		local s = Encounter.new(0)
		run(s, spec, 0, 30, { at(20, false) })
		assert(s.name == "DORMANT")
	end)
	test("a moment in range is not enough", function()
		local s = Encounter.new(0)
		for i = 0, 20 do
			run(s, spec, i, i + 0.25, { at(70) })
			run(s, spec, i + 0.25, i + 1, { at(95) })
		end
		assert(s.name == "DORMANT")
	end)
	test("range and sight start the signature, which ends in READY", function()
		local s = Encounter.new(0)
		run(s, spec, 0, 0.5, { at(70) })
		assert(s.name == "OMEN" and s.clip == "Reveal")
		run(s, spec, 0.5, 3, { at(70) })
		assert(s.name == "EMERGE")
		run(s, spec, 3, 14, { at(70) })
		assert(s.name == "READY" and s.clip == "ReadyIdle")
	end)
	test("ten players are one discovery", function()
		local s = Encounter.new(0)
		local many = {}
		for i = 1, 10 do
			table.insert(many, at(40 + i, true, false, i))
		end
		run(s, spec, 0, 60, many)
		assert(s.cycle == 1 and s.name == "READY")
		assert(Encounter.discover(s, spec, 61, "late") == false and s.cycle == 1)
	end)
	test("walking in and out does not start it again", function()
		local s = Encounter.new(0)
		run(s, spec, 0, 14, { at(70) })
		local epoch = s.epoch
		for i = 0, 8 do
			run(s, spec, 14 + i * 2, 15 + i * 2, { at(100) })
			run(s, spec, 15 + i * 2, 16 + i * 2, { at(60) })
		end
		assert(s.cycle == 1 and s.name == "READY" and s.epoch == epoch)
	end)
	test("READY stays neutral for as long as somebody watches, even in contact", function()
		local s = Encounter.new(0)
		run(s, spec, 0, 600, { at(0) })
		assert(s.name == "READY")
	end)
	test("the first one leaves: the signature goes on", function()
		local s = Encounter.new(0)
		run(s, spec, 0, 1, { at(70) })
		run(s, spec, 1, 15, {})
		assert(s.name == "READY")
	end)
	test("alone for a while: back to sleep, and it can be discovered again", function()
		local s = Encounter.new(0)
		run(s, spec, 0, 14, { at(70) })
		run(s, spec, 14, 36, {})
		assert(s.name == "RESETTING", s.name)
		run(s, spec, 36, 45, {})
		assert(s.name == "DORMANT")
		run(s, spec, 45, 46, { at(70) })
		assert(s.cycle == 2 and s.name == "OMEN")
	end)
	test("a valid voluntary attack of a prepared player is the only way out of READY", function()
		local s = Encounter.new(0)
		assert(Encounter.attack(s, spec, 0, true, "PREPARED") == false)
		run(s, spec, 0, 5, { at(70) })
		assert(Encounter.attack(s, spec, 5, true, "PREPARED") == false)
		run(s, spec, 5, 14, { at(70) })
		for _, index in { "NOT_YET", "UNKNOWN" } do
			local ok, why = Encounter.attack(s, spec, 14, true, index)
			assert(not ok and why == index and s.name == "READY")
		end
		assert(Encounter.attack(s, spec, 14, false, "PREPARED") == false and s.name == "READY")
		assert(Encounter.attack(s, spec, 14, true, "PREPARED") and s.name == "ACTIVE_DEMO")
	end)
	test("the second threshold holds the reveal until somebody passes", function()
		local two = table.clone(spec) :: any
		two.hold = 6
		two.reveal = 16
		local s = Encounter.new(0)
		run(s, two, 0, 60, { at(50) })
		assert(s.name == "WATCHING" and s.clip == "Watching")
		run(s, two, 60, 60.2, { at(20, true, true) })
		assert(s.name == "EMERGE" and s.clip == "Reveal" and math.abs((60 - s.epoch) - 6) < 0.2)
		run(s, two, 60.2, 71, { at(20, true, true) })
		assert(s.name == "READY")
	end)
	test("somebody who joins late finds the same moment from clip, epoch and rate", function()
		local s = Encounter.new(0)
		s.fast = true
		run(s, spec, 0, 5, { at(70) })
		local phase = (5 - s.epoch) * s.rate
		assert(s.clip == "Reveal" and s.rate == 1.6 and math.abs(phase - 4.6 * 1.6) < 0.2, tostring(phase))
	end)
	test("demonstrations run from READY and return to it", function()
		local s = Encounter.new(0)
		assert(Encounter.demo(s, 0, { { clip = "Stagger", seconds = 2, loop = false } }) == false)
		run(s, spec, 0, 14, { at(70) })
		assert(Encounter.demo(s, 14, { { clip = "TelegraphPreview", seconds = 2, loop = false }, { clip = "ActionPreview", seconds = 1, loop = false } }))
		run(s, spec, 14, 16.5, { at(70) })
		assert(s.clip == "ActionPreview")
		run(s, spec, 16.5, 18, { at(70) })
		assert(s.clip == "ReadyIdle" and s.name == "READY")
	end)
	return results
end
