--!strict
-- Contract: systems/GRAVITY.md "Estado autoritativo" and TESTING.md G01, G02, G10, G15.
return function(t: any)
	local GravityClock = require(game.ReplicatedStorage.GravityLab.GravityClock)
	local test, expect = t.test, t.expect

	test("a new server starts in phase 1, cycle 1, DOWN", function()
		local clock = GravityClock.resolve(GravityClock.create(5, 60, 60), 5)
		expect.equal(clock.phaseId, 1)
		expect.equal(clock.cycleId, 1)
		expect.equal(clock.phase, "DOWN")
		expect.near(clock.remaining, 60)
	end)

	test("the boundary instant belongs to the phase that starts there", function()
		local snapshot = GravityClock.create(0, 60, 60)
		expect.equal(GravityClock.resolve(snapshot, 59.999).phase, "DOWN")
		expect.equal(GravityClock.resolve(snapshot, 60).phase, "UP")
		expect.equal(GravityClock.resolve(snapshot, 60).phaseId, 2)
		expect.near(GravityClock.resolve(snapshot, 60).remaining, 60)
	end)

	test("every phase id appears once, in order, over five cycles", function()
		local snapshot = GravityClock.create(0, 60, 60)
		local previous, changes = 1, 0
		for tick = 0, 600 * 60 - 1 do
			local id = GravityClock.resolve(snapshot, tick / 60).phaseId
			if id ~= previous then
				expect.equal(id, previous + 1)
				previous = id
				changes += 1
			end
		end
		expect.equal(changes, 9)
	end)

	test("phases of different lengths keep their own length", function()
		local clock = GravityClock.resolve(GravityClock.create(0, 40, 20), 45)
		expect.equal(clock.phase, "UP")
		expect.near(clock.startedAt, 40)
		expect.near(clock.endsAt, 60)
	end)

	test("a long stall lands on the right phase with no drift", function()
		local clock = GravityClock.resolve(GravityClock.create(0, 60, 60), 120 * 1000 + 61)
		expect.equal(clock.phaseId, 2002)
		expect.equal(clock.phase, "UP")
		expect.near(clock.remaining, 59)
	end)

	test("a snapshot from the next phase still gives the earlier moment its own phase", function()
		local later = { phaseId = 4, startedAt = 180, endsAt = 240, downSeconds = 60, upSeconds = 60 }
		local clock = GravityClock.resolve(later, 179.9)
		expect.equal(clock.phaseId, 3)
		expect.equal(clock.phase, "DOWN")
		expect.near(clock.remaining, 0.1, 1e-6)
	end)

	test("rescheduling restarts the current phase and keeps its id", function()
		local snapshot = GravityClock.reschedule(GravityClock.create(0, 60, 60), 70, 10, 15)
		expect.equal(snapshot.phaseId, 2)
		expect.near(snapshot.startedAt, 70)
		expect.near(snapshot.endsAt, 85)
	end)

	test("durations must be positive", function()
		expect.throws(function()
			GravityClock.create(0, 0, 60)
		end)
	end)

	test("the countdown rounds up and is never negative", function()
		expect.equal(GravityClock.formatCountdown(60), "01:00")
		expect.equal(GravityClock.formatCountdown(59.2), "01:00")
		expect.equal(GravityClock.formatCountdown(0.01), "00:01")
		expect.equal(GravityClock.formatCountdown(0), "00:00")
		expect.equal(GravityClock.formatCountdown(-3), "00:00")
	end)

	test("warnings start at 10 and 5 seconds", function()
		expect.equal(GravityClock.warningFor(10.01, 10, 5), "NONE")
		expect.equal(GravityClock.warningFor(10, 10, 5), "WARNING")
		expect.equal(GravityClock.warningFor(5, 10, 5), "URGENT")
	end)
end
