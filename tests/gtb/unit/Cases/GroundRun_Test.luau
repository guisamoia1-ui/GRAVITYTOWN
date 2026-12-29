--!strict
-- Contract of the run on a floor (GT-B01 / T1.A): quick to its speed, a sprint by itself, and every way out of it.

return function(t: any)
	local Lab = game.ReplicatedStorage.GravityLab
	local config = require(Lab.GravityConfig)
	local GearStats = require(Lab.GearStats)
	local GravityMotion = require(Lab.GravityMotion)
	local GroundRun = require(Lab.GroundRun)
	local test, expect = t.test, t.expect
	local DT, FLOW = 1 / 60, config.Runs.FLOW
	local AHEAD, ASIDE = Vector3.new(0, 0, -1), Vector3.new(1, 0, 0)

	-- An avatar that does what it is told, for so many seconds. `wall` is one that cannot move.
	local function run(velocity: Vector3, stick: Vector3, seconds: number, control: number?, wall: boolean?): Vector3
		for _ = 1, math.round(seconds * 60) do
			velocity = GroundRun.step(velocity, if wall then Vector3.zero else velocity, stick, control or 1, DT, FLOW)
		end
		return velocity
	end
	local function secondsTo(velocity: Vector3, stick: Vector3, speed: number, control: number?): number
		for index = 1, 300 do
			velocity = run(velocity, stick, DT, control)
			if velocity:Dot(stick) >= speed - 0.01 then
				return index * DT
			end
		end
		return math.huge
	end

	test("the numbers of GT-B01: 21 at a run, 27 at a sprint, 16 in the profile S", function()
		expect.equal(FLOW.Speed, 21)
		expect.equal(FLOW.SprintSpeed, 27)
		expect.equal(config.Motion.WalkSpeed, 16)
		expect.equal(config.Runs.S, nil)
		expect.equal(config.Motion.AirSpeed, 20)
		expect.equal(config.Motion.RiseSpeedCap, 26)
		expect.equal(config.Motion.FallSpeedCap, 60)
	end)

	test("a run is at its speed in a quarter of a second, without a jump", function()
		local time = secondsTo(Vector3.zero, AHEAD, FLOW.Speed)
		expect.truthy(time > 0.1 and time <= 0.25)
		expect.truthy(run(Vector3.zero, AHEAD, DT).Magnitude < 3)
	end)

	test("straight on for about 0.7 s more it is a sprint, and never faster", function()
		local time = secondsTo(Vector3.zero, AHEAD, FLOW.SprintSpeed) - secondsTo(Vector3.zero, AHEAD, FLOW.Speed)
		expect.near(time, FLOW.SprintSeconds, 0.06)
		expect.near(run(Vector3.zero, AHEAD, 10).Magnitude, FLOW.SprintSpeed, 1e-3)
	end)

	test("a sharp corner ends the sprint, a slight one does not", function()
		local sprint = AHEAD * FLOW.SprintSpeed
		expect.truthy(run(sprint, ASIDE, 0.35).Magnitude < FLOW.Speed + 1)
		expect.truthy(secondsTo(sprint, ASIDE, FLOW.SprintSpeed) > 0.7)
		expect.near(run(sprint, (AHEAD + ASIDE * 0.5).Unit, 0.5).Magnitude, FLOW.SprintSpeed, 0.05)
		local back = run(sprint, -AHEAD, 0.1)
		expect.truthy(back:Dot(AHEAD) > 0 and back.Magnitude < sprint.Magnitude) -- first the old speed goes
	end)

	test("letting go stops soon, and a stick that is half pushed walks", function()
		expect.equal(run(AHEAD * FLOW.SprintSpeed, Vector3.zero, 0.25), Vector3.zero)
		expect.near(run(Vector3.zero, AHEAD * 0.45, 2).Magnitude, FLOW.Speed / 2, 1e-3)
		expect.near(run(AHEAD * FLOW.SprintSpeed, AHEAD * 0.45, 1).Magnitude, FLOW.Speed / 2, 1e-3)
	end)

	test("a wall ends a sprint", function()
		expect.truthy(run(AHEAD * FLOW.SprintSpeed, AHEAD, 0.5, 1, true).Magnitude < FLOW.Speed)
	end)

	test("a heavy cargo runs at 18 or more, starts slower and turns wider", function()
		for _, control in { 0.75, 0.9 } do
			local settled = run(Vector3.zero, AHEAD, 5, control).Magnitude
			expect.truthy(settled >= 18 and settled < FLOW.SprintSpeed)
			expect.truthy(FLOW.Speed * GroundRun.loadShare(control, FLOW) >= 18)
			expect.truthy(secondsTo(Vector3.zero, AHEAD, 18, control) > secondsTo(Vector3.zero, AHEAD, 18))
			expect.truthy(run(AHEAD * 18, ASIDE, 0.1, control):Dot(AHEAD) > run(AHEAD * 18, ASIDE, 0.1):Dot(AHEAD))
		end
		expect.truthy(FLOW.Speed * GroundRun.loadShare(0.75, FLOW) < FLOW.Speed * GroundRun.loadShare(0.9, FLOW)) -- a harness helps
	end)

	test("nothing but the weight of a cargo changes the run: equal gear, equal run", function()
		for _, control in { GearStats.of({ AirControl = 1.5, AirSpeed = 16 }).CargoControl, GearStats.of(nil).CargoControl } do
			expect.near(run(Vector3.zero, AHEAD, 3, control).Magnitude, FLOW.SprintSpeed, 1e-3)
		end
	end)

	test("what the Humanoid is told makes the speed that is remembered, and never a wild one", function()
		expect.near(GroundRun.walkSpeed(AHEAD * 24, AHEAD, FLOW), 24, 1e-3)
		expect.near(GroundRun.walkSpeed(AHEAD * 10, AHEAD * 0.5, FLOW) * 0.5, 10, 1e-3)
		expect.near(GroundRun.walkSpeed(AHEAD * 24, ASIDE, FLOW), 24, 1e-3)
		expect.near(GroundRun.walkSpeed(AHEAD * 24, -AHEAD, FLOW), 0, 1e-3)
		expect.near(GroundRun.walkSpeed(AHEAD * 24, Vector3.zero, FLOW), FLOW.Speed, 1e-3)
		expect.near(GroundRun.walkSpeed(Vector3.zero, AHEAD, FLOW), 0, 1e-3)
		expect.truthy(GroundRun.walkSpeed(AHEAD * 27, AHEAD * 0.06, FLOW) <= 60)
	end)

	test("the share of a sprint: 0 at a run, 1 at its end, with a cargo too", function()
		for _, control in { 1, 0.75 } do
			local share = GroundRun.loadShare(control, FLOW)
			expect.near(GroundRun.sprintShare(FLOW.Speed * share, control, FLOW), 0, 1e-6)
			expect.near(GroundRun.sprintShare(FLOW.SprintSpeed * share, control, FLOW), 1, 1e-6)
			expect.near(GroundRun.sprintShare(0, control, FLOW), 0)
		end
	end)

	test("a take-off keeps the speed of the run for a moment; the cap of the air stays 20", function()
		local velocity, over = AHEAD * FLOW.SprintSpeed, 0
		for _ = 1, 60 do
			velocity = GravityMotion.approach(velocity, GravityMotion.airWanted(velocity, AHEAD, 20, FLOW.AirBleed, DT), 1)
			over += if velocity.Magnitude > 20.01 then DT else 0
		end
		expect.near(velocity.Magnitude, 20, 1e-3)
		expect.near(over, (FLOW.SprintSpeed - 20) / FLOW.AirBleed, 0.04)
		expect.near(GravityMotion.airWanted(AHEAD * 10, AHEAD, 20, FLOW.AirBleed, DT).Magnitude, 20) -- the stick brings no more than the cap
		expect.equal(GravityMotion.airWanted(AHEAD * 27, AHEAD, 20, nil, DT), AHEAD * 20) -- build S
		expect.equal(GravityMotion.airWanted(AHEAD * 27, Vector3.zero, 20, FLOW.AirBleed, DT), Vector3.zero)
		expect.near(GravityMotion.airWanted(AHEAD * 27, ASIDE, 20, FLOW.AirBleed, DT):Dot(AHEAD), 0, 1e-3)
	end)
end
