--!strict
-- The rules of the first shift: its order, its freedom and what it says in each phase.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local DeliveryConfig = require(Town.DeliveryConfig)
	local FirstShift = require(Town.FirstShift)
	local Strings = require(Town.UptownStrings)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onBlock = t.part(Realm.FirstShift, "the founding block of the couriers")

	local function snapshot(delivered: { string }, contract: any, credits: number?): any
		local inPhase = {}
		for _, id in delivered do
			inPhase[id] = 1
		end
		return { credits = credits or 0, reputation = 0, deliveries = #delivered, upgrades = {}, deliveredInPhase = inPhase, contract = contract }
	end
	local function at(fields: { [string]: any }?): any
		local situation: { [string]: any } = { terminalId = nil, nearestBoard = "DISPATCH_GROUND", height = 3, heights = {}, phase = "DOWN", phaseId = 3, anchored = false, remaining = 50 }
		for id, terminal in DeliveryConfig.Terminals do
			situation.heights[id] = if string.find(id, "ROOF") then 63 else 3
		end
		for key, value in fields or {} do
			situation[key] = value
		end
		return situation
	end
	local function memory(fields: { [string]: boolean }?): any
		local value: any = FirstShift.newMemory()
		for key, flag in fields or {} do
			value[key] = flag
		end
		return value
	end
	local function contract(id: string, status: string): any
		return { id = "x", templateId = id, status = status }
	end

	test("the seven steps come one after the other and then the shift is over", function()
		local seen = memory()
		local delivered: { string } = {}
		local order = {}
		for _ = 1, 8 do
			local step = FirstShift.step(snapshot(delivered), at(), seen)
			table.insert(order, step)
			if step == "CLOCK" then
				seen.read = true
			elseif step == "CLIP" then
				seen.hung = true
			else
				table.insert(delivered, step)
			end
		end
		expect.equal(table.concat(order, " "), "LOCAL TOWER CLOCK CLIP PRODUCE UPPER RETURN DONE")
		expect.equal(FirstShift.current(snapshot(delivered), at(), seen), nil)
		expect.equal(FirstShift.countDone(snapshot(delivered), seen), #FirstShift.Steps)
	end)

	test("a delivery made before its step counts and is not asked for again", function()
		local early = snapshot({ "PRODUCE", "LOCAL" })
		expect.equal(FirstShift.step(early, at(), memory()), "TOWER")
		expect.equal(FirstShift.countDone(early, memory()), 2)
		expect.equal(FirstShift.step(snapshot({ "PRODUCE", "LOCAL", "TOWER" }), at(), memory({ read = true, hung = true })), "UPPER")
	end)

	test("skipped, it says nothing; resumed, it goes on where the work is", function()
		expect.equal(FirstShift.current(snapshot({}), at(), memory({ skipped = true })), nil)
		local guidance = FirstShift.current(snapshot({ "LOCAL" }), at(), memory()) :: any
		expect.equal(guidance.step, "TOWER")
		expect.equal(guidance.recommend, "TOWER")
	end)

	test("above the street while gravity pulls up: the net has the courier, or the hook does", function()
		local aloft = { phase = "UP", height = 33 }
		local inNet = FirstShift.current(snapshot({ "LOCAL" }), at(aloft), memory()) :: any
		expect.equal(inNet.hintKey, "shift.net")
		expect.equal(inNet.stage, "NET")
		local hanging = FirstShift.current(snapshot({ "LOCAL" }), at({ phase = "UP", height = 33, hooked = true }), memory()) :: any
		expect.equal(hanging.hintKey, "shift.hooked")
		assert(Strings.has(hanging.hintKey), "no text")
		assert(hanging.stage ~= "NET", "the Keeper speaks of a net")
	end)

	onBlock("the contract in hand is what is guided, whatever step it belongs to", function()
		local guidance = FirstShift.current(snapshot({}, contract("UPPER", "IN_TRANSIT")), at(), memory()) :: any
		expect.equal(guidance.step, "LOCAL")
		expect.equal(guidance.recommend, nil)
		expect.equal(guidance.stage, "UPPER.IN_TRANSIT.WAIT")
		expect.equal((FirstShift.current(snapshot({}, contract("UPPER", "IN_TRANSIT")), at({ anchored = true }), memory()) :: any).hintKey, "shift.up.held")
	end)

	test("a ring held with a lot of DOWN left is enough, so nobody waits idle", function()
		local seen = memory({ read = true })
		local paid = snapshot({ "LOCAL", "TOWER" })
		expect.equal(FirstShift.observe(paid, at({ anchored = true, remaining = 40 }), seen), true)
		expect.equal(seen.gripped, true)
		expect.equal(FirstShift.step(paid, at(), seen), "PRODUCE")
	end)

	test("with little DOWN left the lesson waits for the turn, on the ring", function()
		local seen = memory({ read = true })
		local paid = snapshot({ "LOCAL", "TOWER" })
		expect.equal(FirstShift.observe(paid, at({ anchored = true, remaining = 12 }), seen), false)
		expect.equal((FirstShift.current(paid, at({ anchored = true, remaining = 12 }), seen) :: any).stage, "CLIP.HELD")
		expect.equal(FirstShift.observe(paid, at({ anchored = true, phase = "UP", remaining = 59 }), seen), true)
		expect.equal(seen.hung, true)
	end)

	test("a rail held before the keeper's lesson does not count as the lesson", function()
		local seen = memory()
		expect.equal(FirstShift.observe(snapshot({ "LOCAL" }), at({ anchored = true, phase = "UP" }), seen), false)
		expect.equal(FirstShift.step(snapshot({ "LOCAL" }), at(), seen), "TOWER")
	end)

	test("on the roof the way back comes first, and first the view", function()
		local up = at({ height = 63, phase = "UP", terminalId = "ROOF7_UPPER" })
		local view = FirstShift.current(snapshot({ "UPPER" }), up, memory()) :: any
		expect.equal(view.step, "RETURN")
		expect.equal(view.action, "LOOK")
		local take = FirstShift.current(snapshot({ "UPPER" }), up, memory({ roofSeen = true })) :: any
		expect.equal(take.recommend, "RETURN")
		expect.equal(take.target, "ROOF7_UPPER")
	end)

	test("down again without the way back, another climb is offered instead of a dead end", function()
		local seen = memory({ read = true, hung = true, roofSeen = true })
		local guidance = FirstShift.current(snapshot({ "LOCAL", "TOWER", "PRODUCE", "UPPER" }), at(), seen) :: any
		expect.equal(guidance.step, "RETURN")
		expect.equal(guidance.recommend, "UPPER")
		expect.equal(guidance.target, "DISPATCH_GROUND")
	end)

	test("the Mk II is mentioned when it can be paid, and never twice", function()
		local seen = memory({ read = true, hung = true })
		local work = { "LOCAL", "TOWER", "PRODUCE" }
		expect.equal((FirstShift.current(snapshot(work, nil, 340), at(), seen) :: any).hintKey, "shift.take.UPPER.mk2")
		expect.equal((FirstShift.current(snapshot(work, nil, 299), at(), seen) :: any).hintKey, "shift.take.UPPER.spare")
		local owner = snapshot(work, nil, 340)
		owner.upgrades.MK2 = true
		expect.equal((FirstShift.current(owner, at(), seen) :: any).hintKey, "shift.take.UPPER.spare")
	end)

	test("two couriers are independent", function()
		local one, two = memory(), memory()
		one.read, one.hung = true, true
		expect.equal(FirstShift.step(snapshot({ "LOCAL", "TOWER" }), at(), one), "PRODUCE")
		expect.equal(FirstShift.step(snapshot({ "LOCAL", "TOWER" }), at(), two), "CLOCK")
	end)

	test("everything it can say has a text, and every step points at a place that exists", function()
		local works = { {}, { "LOCAL" }, { "LOCAL", "TOWER" }, { "LOCAL", "TOWER", "PRODUCE" }, { "LOCAL", "TOWER", "PRODUCE", "UPPER" } }
		local memories = { memory(), memory({ read = true }), memory({ read = true, hung = true }), memory({ read = true, hung = true, roofSeen = true }) }
		local count = 0
		local function look(state: any, situation: any, seen: any)
			local guidance = FirstShift.current(state, situation, seen) :: any
			if guidance then
				count += 1
				assert(Strings.has(guidance.titleKey), `no text for {guidance.titleKey}`)
				assert(Strings.has(guidance.hintKey), `no text for {guidance.hintKey}`)
				assert(DeliveryConfig.Terminals[guidance.target] or FirstShift.Places[guidance.target], `no place {guidance.target}`)
				assert(guidance.recommend == nil or DeliveryConfig.Templates[guidance.recommend], `no contract {guidance.recommend}`)
			end
		end
		for _, work in works do
			for _, seen in memories do
				for _, phase in { "DOWN", "UP" } do
					for _, height in { 3, 30, 63 } do
						for _, anchored in { false, true } do
							for _, remaining in { 4, 50 } do
								for _, credits in { 0, 340 } do
									local situation = at({ phase = phase, height = height, anchored = anchored, remaining = remaining })
									look(snapshot(work, nil, credits), situation, seen)
									for id in DeliveryConfig.Templates do
										look(snapshot(work, contract(id, "ACCEPTED"), credits), situation, seen)
										look(snapshot(work, contract(id, "IN_TRANSIT"), credits), situation, seen)
									end
								end
							end
						end
					end
				end
			end
		end
		expect.truthy(count > 5000)
	end)
end
