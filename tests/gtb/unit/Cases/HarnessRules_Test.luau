--!strict
-- Contract of the Gravity Lock Harness (GT-B02 / T2.A-X.1, B): one click for each confirmed latch, one for each release,
-- nothing at all for a guess that the server did not share.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local HarnessRules = require(Town.HarnessRules)
	local test, expect = t.test, t.expect

	local FRAME = 1 / 60
	local function run(harness: any, asked: string?, confirmed: string?, pulled: boolean, seconds: number): { [string]: number }
		local heard: { [string]: number } = { LOCK = 0, RELEASE = 0, CREAK = 0 }
		for _ = 1, math.ceil(seconds / FRAME) do
			for _, moment in HarnessRules.step(harness, asked, confirmed, pulled, 0.5, FRAME) do
				heard[moment] += 1
			end
		end
		return heard
	end

	test("a latch clicks once when the server has confirmed it, and once when it lets go", function()
		local harness = HarnessRules.new()
		expect.equal(run(harness, "A", nil, false, 0.5).LOCK, 0) -- asked, the answer is on its way
		expect.equal(harness.reach, 1)
		expect.equal(harness.throw, 0)
		local held = run(harness, "A", "A", false, 2)
		expect.equal(held.LOCK, 1)
		expect.equal(held.RELEASE, 0)
		local freed = run(harness, nil, nil, false, 2)
		expect.equal(freed.RELEASE, 1)
		expect.equal(freed.LOCK, 0)
		expect.equal(harness.throw, 0)
		expect.equal(harness.reach, 0)
	end)

	test("a guess that the server takes back is silent", function()
		local harness = HarnessRules.new()
		run(harness, "A", nil, true, 0.3)
		local after = run(harness, nil, nil, true, 1)
		expect.equal(after.LOCK + after.RELEASE + after.CREAK, 0)
		expect.equal(harness.reach, 0)
	end)

	test("from one ring to the next it lets go before it holds again", function()
		local harness = HarnessRules.new()
		run(harness, "A", "A", false, 1)
		local order = {}
		for _ = 1, 120 do
			for _, moment in HarnessRules.step(harness, "B", "B", false, 0.5, FRAME) do
				table.insert(order, moment)
			end
		end
		expect.equal(table.concat(order, " "), "RELEASE LOCK")
		expect.equal(harness.ring, "B")
	end)

	test("the strap creaks only under a pull that lasts, and rarely", function()
		local harness = HarnessRules.new()
		expect.equal(run(harness, "A", "A", false, 20).CREAK, 0)
		local pulled = run(harness, "A", "A", true, 30).CREAK
		expect.truthy(pulled >= 3 and pulled <= 6)
	end)

	test("the cable leaves the belt on the side of the ring and never sags through the floor", function()
		local half = Vector2.new(1, 0.6)
		for degrees = 0, 345, 15 do
			local way = Vector3.new(math.sin(math.rad(degrees)), 0.4, math.cos(math.rad(degrees)))
			local point = HarnessRules.leaves(way, half)
			expect.truthy(point.X * way.X + point.Z * way.Z > 0)
			expect.truthy(math.abs((point.X / half.X) ^ 2 + (point.Z / half.Y) ^ 2 - 1) < 1e-4)
		end
		expect.equal(HarnessRules.slack(4, 1, true), 0)
		expect.truthy(HarnessRules.slack(60, 0.5, false) <= 1.1)
	end)
end
