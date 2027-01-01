--!strict
-- Where the camera stands during the fight with a guardian: aside, slowly, and never where there is no room for it.

return function(t: any)
	local Client = game:GetService("StarterPlayer").StarterPlayerScripts.GravityTownClient
	local FightView = require(Client.FightView)
	local test, expect = t.test, t.expect
	local seat = CFrame.new(3, 10, -7) * CFrame.Angles(0, 1.1, 0)

	test("the camera steps aside with the fight, and back after it", function()
		FightView.set(false)
		expect.equal(FightView.step(seat, 14, 0.1), Vector3.zero)
		FightView.set(true)
		local first = FightView.step(seat, 14, 0.1)
		expect.truthy(first.Magnitude < 1.2) -- no jump on the first frame
		local last = first
		for _ = 1, 30 do
			last = FightView.step(seat, 14, 0.1)
		end
		expect.near(last:Dot(seat.RightVector), 3.6, 1e-3)
		expect.near(last:Dot(seat.UpVector), 0.9, 1e-3)
		expect.near(last:Dot(seat.LookVector), 0, 1e-3) -- neither closer nor farther
		FightView.set(false)
		for _ = 1, 30 do
			last = FightView.step(seat, 14, 0.1)
		end
		expect.equal(last, Vector3.zero)
	end)

	test("under a ceiling the lens goes down by what it lacks, slowly, and comes back", function()
		for _ = 1, 30 do
			expect.equal(FightView.lower(nil, 6, 0.1), 0)
		end
		expect.truthy(FightView.lower(4.5, 6, 0.05) <= 1.001)
		for _ = 1, 30 do
			FightView.lower(4.5, 6, 0.1)
		end
		expect.near(FightView.lower(4.5, 6, 0.1), 6 - (4.5 - 2.3), 1e-3)
		expect.near(FightView.lower(4.5, 6, 0), 3.8, 1e-3)
		for _ = 1, 30 do
			FightView.lower(4.5, 1, 0.1) -- it looks up from below: there is room
		end
		expect.equal(FightView.lower(nil, 1, 0.1), 0)
	end)

	test("with the lens at the head it stays there", function()
		expect.equal(FightView.share(2), 0)
		expect.near(FightView.share(6), 0.5, 1e-6)
		expect.equal(FightView.share(20), 1)
	end)
end
