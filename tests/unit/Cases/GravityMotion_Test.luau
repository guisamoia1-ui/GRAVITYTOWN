--!strict
-- Contract: speed caps, smooth transition and no accumulation (GT-001 step 3, TESTING.md G04).
return function(t: any)
	local GravityLab = game.ReplicatedStorage.GravityLab
	local GravityMotion = require(GravityLab.GravityMotion)
	local config = require(GravityLab.GravityConfig)
	local test, expect = t.test, t.expect
	local G, DT, motion = 196.2, 1 / 60, config.Motion

	local function settle(start: number, pull: any, seconds: number): number
		local speed = start
		for _ = 1, seconds * 60 do
			speed = GravityMotion.nextVerticalSpeed(speed, pull, 1, DT, G, motion)
		end
		return speed
	end

	test("UP settles exactly at the rise cap, from rest or from a fall", function()
		expect.near(settle(0, "UP", 10), motion.RiseSpeedCap)
		expect.near(settle(-motion.FallSpeedCap, "UP", 10), motion.RiseSpeedCap)
	end)

	test("DOWN settles exactly at the fall cap, from rest or from a rise", function()
		expect.near(settle(0, "DOWN", 10), -motion.FallSpeedCap)
		expect.near(settle(motion.RiseSpeedCap, "DOWN", 10), -motion.FallSpeedCap)
	end)

	test("a speed far above a cap is braked back, never kept", function()
		expect.near(settle(500, "UP", 10), motion.RiseSpeedCap)
		expect.near(settle(-500, "DOWN", 10), -motion.FallSpeedCap)
	end)

	test("the pull is zero at the flip and full after the ramp", function()
		expect.near(GravityMotion.ramp(0, 0.75), 0)
		expect.near(GravityMotion.ramp(0.375, 0.75), 0.5)
		expect.near(GravityMotion.ramp(9, 0.75), 1)
		expect.near(GravityMotion.ramp(0, 0), 1)
		expect.near(GravityMotion.nextVerticalSpeed(3, "DOWN", 0, DT, G, motion), 3)
		expect.near(GravityMotion.nextVerticalSpeed(3, "UP", 0, DT, G, motion), 3)
	end)

	test("one step never changes speed by more than the strongest configured acceleration", function()
		local limit = math.max(G, motion.BrakeAcceleration, motion.RiseAcceleration) * DT + 1e-6
		for speed = -200, 200 do
			for _, pull in { "UP", "DOWN" } do
				local after = GravityMotion.nextVerticalSpeed(speed, pull, 1, DT, G, motion)
				expect.truthy(math.abs(after - speed) <= limit)
			end
		end
	end)

	test("air steering never changes speed faster than its limit, and reaches the target", function()
		local velocity, wanted = Vector3.zero, Vector3.new(20, 0, 0)
		local after = GravityMotion.approach(velocity, wanted, 1)
		expect.near(after.Magnitude, 1, 1e-4)
		for _ = 1, 25 do
			velocity = GravityMotion.approach(velocity, wanted, 1)
		end
		expect.equal(velocity, wanted)
	end)

	test("no impulse is needed for a normal engine fall", function()
		local target = GravityMotion.nextVerticalSpeed(-10, "DOWN", 1, DT, G, motion)
		expect.near(GravityMotion.verticalImpulse(12, -10, target, DT, G), 0, 1e-6)
	end)

	test("the impulse scales with mass, so light and heavy bodies move alike", function()
		local light = GravityMotion.verticalImpulse(1, 0, 5, DT, G)
		expect.near(GravityMotion.verticalImpulse(40, 0, 5, DT, G), light * 40, 1e-6)
	end)

	test("the pull towards an anchor is capped, so grabbing is never a teleport", function()
		local anchor = config.Anchor
		local velocity = GravityMotion.holdVelocity(Vector3.zero, Vector3.new(1000, 0, 0), DT, 0, anchor)
		expect.near(velocity.Magnitude, anchor.PullSpeedCap, 1e-3)
		expect.truthy(anchor.PullGain * DT < 1) -- otherwise the hold would overshoot
	end)
end
