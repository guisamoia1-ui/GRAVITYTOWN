--!strict
-- Contract of what is only shown (GT-B01 / T1.C and D): how a body leans and lands, and how a parcel changes hands.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local HandoverRules = require(Town.HandoverRules)
	local StrideRules = require(Town.StrideRules)
	local test, expect = t.test, t.expect

	local function motion(values: { [string]: any }): any
		local whole = { velocity = Vector3.zero, pull = Vector3.zero, sprint = 0, flying = 0, vaulting = 0, dip = 0, giving = 0, loaded = 0 }
		for name, value in values do
			(whole :: any)[name] = value
		end
		return whole
	end

	test("whoever stands stands straight", function()
		for name, value in StrideRules.pose(motion({})) do
			expect.near(value, 0, 1e-6)
		end
	end)

	test("a body leans into a sprint, a start, a stop and a corner, and never far", function()
		local pose = StrideRules.pose
		expect.truthy(pose(motion({ sprint = 1 })).pitch < 0)
		expect.truthy(pose(motion({ pull = Vector3.new(0, 0, -60) })).pitch < 0)
		expect.truthy(pose(motion({ pull = Vector3.new(0, 0, 60) })).pitch > 0)
		expect.truthy(pose(motion({ pull = Vector3.new(60, 0, 0) })).roll < 0)
		expect.truthy(pose(motion({ pull = Vector3.new(-60, 0, 0) })).roll > 0)
		local wild = pose(motion({ sprint = 1, pull = Vector3.new(9000, 0, -9000) }))
		expect.truthy(math.abs(wild.pitch) <= StrideRules.MAX_LEAN + 1e-6 and math.abs(wild.roll) <= StrideRules.MAX_ROLL + 1e-6)
		expect.near(wild.stance, -wild.pitch, 1e-6) -- the feet stay under the runner
	end)

	test("a landing bends the knees by how hard it was, a step does not", function()
		expect.near(StrideRules.dip(8, 0), 0)
		expect.truthy(StrideRules.dip(30, 0) < StrideRules.dip(60, 0))
		expect.truthy(StrideRules.dip(30, 0) < StrideRules.dip(30, 1))
		local pose = StrideRules.pose(motion({ dip = 5 }))
		expect.near(pose.drop, StrideRules.MAX_DIP)
		expect.near(2 * 0.95 * (1 - math.cos(pose.knees)), pose.drop, 1e-3) -- the soles stay on the floor
	end)

	test("the field of view opens by 6 degrees at the most", function()
		expect.near(StrideRules.field(21, 0, 0), 0)
		expect.near(StrideRules.field(27, 1, 0), 6)
		expect.truthy(StrideRules.field(60, 0, 1) <= 6)
	end)

	test("two feet in turn", function()
		local feet, travelled = {}, 0
		while #feet < 4 do
			local foot = StrideRules.footfall(travelled, travelled + 0.4)
			travelled += 0.4
			if foot then
				table.insert(feet, foot)
			end
		end
		expect.equal(feet[1], -feet[2])
		expect.equal(feet[1], feet[3])
	end)

	test("a receipt is shown once, and only a receipt", function()
		local memory = HandoverRules.newMemory()
		expect.equal(HandoverRules.isNew(memory, { contractId = "a", templateId = "X" }), true)
		expect.equal(HandoverRules.isNew(memory, { contractId = "a", templateId = "X" }), false)
		expect.equal(HandoverRules.isNew(memory, { contractId = "b", templateId = "X" }), true)
		expect.equal(HandoverRules.isNew(memory, {}), false)
		expect.equal(HandoverRules.isNew(memory, nil), false)
	end)

	test("the parcel arrives within 0.3 to 0.7 s, then the stamp comes down, and all of it goes", function()
		expect.truthy(HandoverRules.FLY_SECONDS >= 0.3 and HandoverRules.FLY_SECONDS <= 0.7)
		expect.near(HandoverRules.frame(0).parcel, 0)
		expect.near(HandoverRules.frame(HandoverRules.FLY_SECONDS).parcel, 1)
		expect.near(HandoverRules.frame(HandoverRules.FLY_SECONDS).stamp, 0)
		expect.near(HandoverRules.frame(1).stamp, 1)
		expect.near(HandoverRules.frame(1).fade, 0)
		expect.near(HandoverRules.frame(HandoverRules.SECONDS).fade, 1)
		local way = { from = Vector3.new(0, 3, 0), to = Vector3.new(4, 3, 0), rise = 1 }
		expect.near((HandoverRules.point(way, 0) - way.from).Magnitude, 0, 1e-4)
		expect.near((HandoverRules.point(way, 1) - way.to).Magnitude, 0, 1e-4)
		expect.near(HandoverRules.point(way, 0.5).Y, 4, 1e-4)
	end)

	test("a parcel is what a courier delivers, not what they wear", function()
		for _, asset in { "CrateMedium", "CrateHeavy", "CrateFragile", "ParcelFragile", "CargoBoxRoof7", "GreatCargo", "Manifest" } do
			expect.equal(HandoverRules.isParcel(asset), true)
		end
		for _, asset in { "CargoLock", "CarabinerSmall", "TetherWand", 4 } do
			expect.equal(HandoverRules.isParcel(asset), false)
		end
	end)
end
