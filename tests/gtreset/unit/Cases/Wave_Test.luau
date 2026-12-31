--!strict
-- What a turn looks like: it starts at nothing, ends at nothing, and never makes anybody seasick.

return function(t: any)
	local TurnWave = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.TurnWave)
	local test, expect = t.test, t.expect

	test("the breath of the view is small and over in little more than a second", function()
		for _, isUp in { true, false } do
			local most = 0
			for step = 0, 200 do
				most = math.max(most, math.abs(TurnWave.swellAt(step / 100, isUp)))
			end
			expect.near(TurnWave.swellAt(0, isUp), 0, 1e-6)
			expect.equal(TurnWave.swellAt(1.2, isUp), 0)
			expect.truthy(most > 2 and most < 8)
		end
	end)

	test("the ring only grows, and fades to nothing", function()
		local last = 0
		for step = 0, 40 do
			local radius, clear = TurnWave.ringAt(step / 20)
			expect.truthy(radius > last)
			expect.truthy(clear >= 0 and clear <= 1)
			last = radius
		end
		local _, clear = TurnWave.ringAt(4)
		expect.equal(clear, 0)
	end)
end
