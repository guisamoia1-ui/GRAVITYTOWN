--!strict
-- The three shapes of a house or a landmark (WardArt, GT-RESET-03 phase D): never none, and nothing flickers at a limit.

return function(t: any)
	local WardArt = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.WardArt)
	local test, expect = t.test, t.expect

	test("whole near by, the middle shape beyond, the simplest at the end", function()
		local limits = { 85, 170 }
		expect.equal(WardArt.levelAt(0, limits, 1), 1)
		expect.equal(WardArt.levelAt(120, limits, 1), 2)
		expect.equal(WardArt.levelAt(400, limits, 1), 3)
		expect.equal(WardArt.levelAt(400, { 85 }, 1), 2) -- a landmark keeps its middle shape
	end)

	test("walking to and fro over a limit changes nothing", function()
		local limits = { 85, 170 }
		local now, changes = 1, 0
		for step = 0, 200 do
			local level = WardArt.levelAt(85 + math.sin(step / 3) * 4, limits, now)
			changes += if level ~= now then 1 else 0
			now = level
		end
		expect.truthy(changes <= 1)
	end)

	test("each limit is left on the near side of where it was passed", function()
		local limits = { 85, 170 }
		local out, back = nil, nil
		local now = 1
		for distance = 0, 250 do
			local level = WardArt.levelAt(distance, limits, now)
			out = if level == 2 and now == 1 then distance else out
			now = level
		end
		expect.equal(now, 3)
		for distance = 250, 0, -1 do
			local level = WardArt.levelAt(distance, limits, now)
			back = if level == 1 and now == 2 then distance else back
			now = level
		end
		expect.equal(now, 1)
		expect.truthy((out :: any) > (back :: any))
	end)
end
