--!strict
-- The stabilizer S0 (GT-M03 S01): who has one, what the switch does and does not touch, the one turn of a body without it,
-- and how a body looks that is carried up with it.

return function(t: any)
	local GravityLab, Town = game.ReplicatedStorage.GravityLab, game.ReplicatedStorage.GravityTown
	local AscensionRules = require(Town.AscensionRules)
	local GearStats = require(GravityLab.GearStats)
	local GravityConfig = require(GravityLab.GravityConfig)
	local GravityMotion = require(GravityLab.GravityMotion)
	local StabilizerRules = require(Town.StabilizerRules)
	local StrideRules = require(Town.StrideRules)
	local WalkNet = require(Town.WalkNet)
	local test, expect = t.test, t.expect

	test("a newcomer has none until it is given; whoever was here before it has one", function()
		expect.equal(StabilizerRules.mode({}, 0), "NONE")
		expect.equal(StabilizerRules.mode({ [AscensionRules.KEY] = 0 }, 0), "NONE")
		expect.equal(StabilizerRules.mode({ [AscensionRules.KEY] = 1 }, 0), "ON")
		expect.equal(StabilizerRules.mode({ [AscensionRules.KEY] = 7 }, 0), "ON")
		expect.equal(StabilizerRules.mode({}, 12), "ON")
		local flags = {}
		expect.equal(StabilizerRules.give(flags), true)
		expect.equal(StabilizerRules.give(flags), false) -- once for good
		expect.equal(StabilizerRules.mode(flags, 0), "ON")
	end)

	test("the switch is written once, comes back the same, and touches nothing else", function()
		local flags: { [string]: number } = { [AscensionRules.KEY] = 4, ["gear.keep"] = 3 }
		expect.equal(StabilizerRules.switch(flags, 0, true), false)
		expect.equal(StabilizerRules.switch(flags, 0, false), true)
		expect.equal(StabilizerRules.switch(flags, 0, false), false)
		expect.equal(StabilizerRules.mode(flags, 0), "OFF")
		for _ = 1, 50 do
			StabilizerRules.switch(flags, 0, true)
			StabilizerRules.switch(flags, 0, false)
		end
		StabilizerRules.switch(flags, 0, true)
		expect.equal(StabilizerRules.mode(flags, 0), "ON")
		expect.equal(flags[StabilizerRules.OFF], nil)
		expect.equal(flags[AscensionRules.KEY], 4)
		expect.equal(flags["gear.keep"], 3)
		expect.equal(StabilizerRules.switch({}, 0, false), false) -- who has none has nothing to switch
	end)

	test("it is switched on the floor or at an anchor, and never in the middle of a dash", function()
		expect.equal(StabilizerRules.refusal("GROUNDED", false), nil)
		expect.equal(StabilizerRules.refusal("ANCHORED", false), nil)
		expect.equal(StabilizerRules.refusal("GROUNDED", true), "S0_AIR")
		for _, state in { "FREE", "HOOKED", "LEDGE", "RECOVERING" } do
			expect.equal(StabilizerRules.refusal(state, false), "S0_AIR", state)
		end
		expect.equal(StabilizerRules.refusal(nil, false), "S0_AIR")
	end)

	test("switched off it only steers less: no seconds, no speed, no pull", function()
		local loose = StabilizerRules.LOOSE_CONTROL
		expect.truthy(loose >= GravityMotion.MIN_AIR_CONTROL and loose < 1)
		expect.near(GravityMotion.airAcceleration(60, loose), 60 * loose)
		expect.near(GearStats.clean("AirControl", loose), loose)
		expect.truthy(StabilizerRules.Lesson.Pace <= GravityConfig.Motion.RiseSpeedCap)
		-- the numbers of the city are those of GT-RESET-03
		expect.equal(GravityConfig.Motion.RiseAcceleration, 45)
		expect.equal(GravityConfig.Motion.RiseSpeedCap, 26)
		expect.equal(GravityConfig.Motion.FallSpeedCap, 60)
		expect.equal(GravityConfig.Cycle.DownSeconds, 60)
		expect.equal(GravityConfig.Cycle.UpSeconds, 60)
	end)

	test("without it a body goes over once: forwards, all the way, without a jump, in its time", function()
		local rule = StabilizerRules.Tumble
		expect.truthy(rule.Seconds >= 0.9 and rule.Seconds <= 1.4)
		local was, began, ended = 0, nil, nil
		for frame = -30, 60 * 6 do
			local now = StabilizerRules.tumble(frame / 60)
			expect.truthy(now.turn >= was - 1e-9 and now.turn - was < math.rad(12), frame) -- never back, never more than that in a frame
			expect.truthy(now.tuck >= 0 and now.tuck <= 1 and now.reach >= 0 and now.reach <= 1.0001, frame)
			began = began or (if now.turn > 0 then frame / 60 else nil)
			ended = ended or (if now.over then frame / 60 else nil)
			was = now.turn
		end
		expect.near(was, 2 * math.pi, 1e-6)
		expect.near(began, rule.After, 0.05)
		expect.near(ended - began, rule.Seconds, 0.05)
		expect.truthy(rule.After + rule.Seconds < StabilizerRules.Lesson.RawUp) -- upright again before the pull turns back
		expect.near(StabilizerRules.tumble(0).turn, 0)
	end)

	test("every part of the lesson leads on to the next, and the module comes between the two lifts", function()
		local stage: any, seen = "RAW_WARN", {}
		while stage do
			expect.equal(table.find(seen, stage), nil, stage)
			table.insert(seen, stage)
			stage = StabilizerRules.next(stage)
		end
		expect.equal(table.concat(seen, " "), "RAW_WARN RAW_RISE RECOVER EQUIP FIT STABLE_WARN STABLE_RISE LAND")
		expect.truthy(StabilizerRules.isRaw("RAW_RISE") and StabilizerRules.isRaw("RETURN"))
		expect.truthy(not StabilizerRules.isRaw("FIT") and not StabilizerRules.isRaw("STABLE_RISE") and not StabilizerRules.isRaw("LEAVE") and not StabilizerRules.isRaw(nil))
	end)

	test("people walk round the ring of the lesson and still get where they go", function()
		local centre, radius = Vector3.new(36, 120, 21), 9.5
		for _, walk in {
			{ Vector3.new(6, 120, 21), Vector3.new(66, 120, 21) }, -- straight through the middle
			{ Vector3.new(36, 120, 61), Vector3.new(38, 120, 20) }, -- to somewhere inside
			{ Vector3.new(37, 120, 22), Vector3.new(0, 120, 0) }, -- begins inside
			{ Vector3.new(30, 120, -10), Vector3.new(45, 120, 50) },
			{ Vector3.new(6, 120, 60), Vector3.new(66, 120, 60) }, -- far past it
		} do
			local at, out, length = walk[1], false, 0
			local arrived = false
			for _ = 1, 1500 do
				local goal, head = WalkNet.skirt(at, walk[2], centre, radius)
				local left = (goal - at) * Vector3.new(1, 0, 1)
				if left.Magnitude < 1.4 then
					arrived = true
					break
				end
				local way = (head - at) * Vector3.new(1, 0, 1)
				expect.truthy(way.Magnitude > 0.01)
				at += way.Unit * math.min(0.11, left.Magnitude)
				length += 0.11
				local flat = ((at - centre) * Vector3.new(1, 0, 1)).Magnitude
				out = out or flat >= radius - 0.5
				expect.truthy(not out or flat > radius - 1, `{flat}`)
			end
			expect.truthy(arrived, `{walk[1]}`)
			expect.truthy(length < (walk[2] - walk[1]).Magnitude + 20, `{length}`)
		end
	end)

	test("carried up, the body stays upright, leans where it goes, and the arms stay below the shoulders", function()
		for _, loose in { 0, 1 } do
			for _, way in { Vector3.zero, Vector3.new(0, 0, -20), Vector3.new(0, 0, 20), Vector3.new(20, 0, 0), Vector3.new(-9, 0, -9), Vector3.new(0, 26, 0) } do
				for _, since in { 0, 0.2, 0.5, 4 } do
					for _, sink in { 0, 13, 60 } do
						for _, now in { 0, 1.3, 77.7 } do
							local rise = StrideRules.rise(way, since, loose, now, sink)
							expect.truthy(math.abs(rise.pitch) < math.rad(42) and math.abs(rise.roll) < math.rad(42))
							expect.truthy(rise.armSpread < math.rad(88) and rise.armSpread > 0)
							expect.truthy(rise.leadKnee <= 0 and rise.followKnee <= 0) -- knees bend one way
						end
					end
				end
			end
		end
		local still = StrideRules.rise(Vector3.zero, 4, 0, 0)
		expect.near(still.pitch, 0, 1e-6)
		expect.near(still.roll, 0, 1e-6)
		expect.truthy(still.follow < still.lead) -- one foot a little behind
		expect.truthy(StrideRules.rise(Vector3.new(0, 0, -20), 4, 0, 0).pitch < 0) -- forwards
		expect.truthy(StrideRules.rise(Vector3.new(0, 0, -20), 4, 1, 0).pitch < StrideRules.rise(Vector3.new(0, 0, -20), 4, 0, 0).pitch)
	end)
end
