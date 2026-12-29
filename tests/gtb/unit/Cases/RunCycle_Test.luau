--!strict
-- Contract of the steps of a run (GT-B02 / T1.5): feet that do not slide, legs that follow them, two feet in turn.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local RunCycle = require(Town.RunCycle)
	local StrideRules = require(Town.StrideRules)
	local test, expect = t.test, t.expect

	-- Where a leg with these joints puts the foot: ahead of the hips and below them.
	local function footOf(leg: any): (number, number)
		local thigh, shin = leg.thigh, leg.thigh + leg.knee
		return math.sin(thigh) * RunCycle.THIGH + math.sin(shin) * RunCycle.SHIN, math.cos(thigh) * RunCycle.THIGH + math.cos(shin) * RunCycle.SHIN
	end

	test("a foot on the floor stays where it came down, at every speed", function()
		for _, speed in { 4, 8, 12, 16, 21, 27 } do
			local travelled, first = 0, nil :: number?
			local phase = 0
			while phase < RunCycle.contact(speed) - 0.01 do
				local cycle = RunCycle.pose(phase, speed, 0, 0, 0)
				local ahead, below = footOf(cycle.right)
				first = first or ahead
				expect.near(ahead + travelled, first :: number, 0.05)
				expect.near(below + cycle.drop, RunCycle.LEG, 0.05)
				phase, travelled = RunCycle.advance(phase, 0.1, speed), travelled + 0.1
			end
		end
	end)

	test("no foot goes through the floor, and a knee never bends the wrong way", function()
		for _, speed in { 6, 21, 27 } do
			for index = 0, 59 do
				local cycle = RunCycle.pose(index / 60, speed, if speed > 21 then 1 else 0, 0, 0)
				for _, leg in { cycle.left, cycle.right } do
					local _, below = footOf(leg)
					expect.truthy(below + cycle.drop <= RunCycle.LEG + 0.05)
					expect.truthy(leg.knee <= 0)
				end
			end
		end
	end)

	test("steps get longer with the speed and stay as quick as those of a runner", function()
		expect.truthy(RunCycle.stepLength(27) > RunCycle.stepLength(21))
		for _, speed in { 21, 27 } do
			local perSecond = speed / RunCycle.stepLength(speed)
			expect.truthy(perSecond > 3 and perSecond < 4.6)
		end
	end)

	test("two feet in turn", function()
		local feet, phase = {}, 0.2
		while #feet < 4 do
			local after = RunCycle.advance(phase, 0.4, 21)
			local foot = RunCycle.footfall(phase, after)
			phase = after
			if foot then
				table.insert(feet, foot)
			end
		end
		expect.equal(feet[1], -feet[2])
		expect.equal(feet[1], feet[3])
	end)

	test("no joint jumps from one frame to the next", function()
		local before = RunCycle.pose(0, 27, 1, 0, 0)
		for index = 1, 240 do
			local now = RunCycle.pose(index / 240 % 1, 27, 1, 0, 0)
			for _, side in { "left", "right" } do
				for _, name in { "thigh", "knee" } do
					expect.truthy(math.abs((now :: any)[side][name] - (before :: any)[side][name]) < 0.25)
				end
			end
			before = now
		end
	end)

	test("hands with a cargo on the back stay near its straps, and calm motion swings less", function()
		local function swing(loaded: number, calm: number): number
			local least, most = math.huge, -math.huge
			for index = 0, 30 do
				local pitch = RunCycle.pose(index / 30, 21, 0, loaded, calm).leftArm.pitch
				least, most = math.min(least, pitch), math.max(most, pitch)
			end
			return most - least
		end
		expect.truthy(swing(1, 0) < swing(0, 0) * 0.6)
		expect.truthy(swing(0, 1) < swing(0, 0) * 0.8)
	end)

	test("a leap opens and gathers the legs, a cable pulls the arm to the claw", function()
		local up, down = StrideRules.leap(30, 21), StrideRules.leap(-40, 21)
		expect.truthy(up.lead > down.lead and up.follow < down.follow)
		for _, way in { Vector3.new(0, 20, -12), Vector3.new(14, 20, 3), Vector3.new(0, 20, 0), Vector3.new(-9, -4, 9) } do
			local hang = StrideRules.hang(way)
			local body = CFrame.Angles(0, hang.yaw, 0) * CFrame.Angles(hang.pitch, 0, 0)
			local arm = body * StrideRules.pointAt(hang.aim) * Vector3.new(0, -1, 0)
			expect.near((arm - way.Unit).Magnitude, 0, 1e-3)
		end
	end)
end
