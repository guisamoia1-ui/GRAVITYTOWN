--!strict
-- Contract of the Gravity Hook (GT-B02): which edge a look means, what is refused, how the cable pulls and what it leaves.

return function(t: any)
	local Lab = game.ReplicatedStorage.GravityLab
	local GravityConfig = require(Lab.GravityConfig)
	local HookRules = require(Lab.HookRules)
	local test, expect = t.test, t.expect

	local config = GravityConfig.Hook
	local FEET = 3
	-- A house 20 wide, 16 tall and 10 deep; its front looks towards +z.
	local house = HookRules.read(CFrame.new(0, 8, -20), Vector3.new(20, 16, 10), nil) :: HookRules.Beam

	local function look(from: Vector3, at: Vector3, pulledUp: boolean?): ({ HookRules.Grip }, boolean)
		return HookRules.candidates({ house }, from, FEET, from + Vector3.new(0, 1.5, 0), (at - from - Vector3.new(0, 1.5, 0)).Unit, pulledUp == true, config)
	end

	test("a beam is an upright box that somebody can stand on", function()
		expect.near(house.top, 16)
		expect.equal(#house.sides, 4)
		expect.equal(HookRules.read(CFrame.Angles(0.3, 0, 0), Vector3.new(9, 9, 9), nil), nil)
		expect.equal(HookRules.read(CFrame.identity, Vector3.new(20, 9, 1), nil), nil)
		expect.truthy(HookRules.read(CFrame.Angles(math.pi / 2, 0, 0), Vector3.new(9, 9, 9), nil) ~= nil)
	end)

	test("a look at the wall takes the edge above that spot", function()
		local found = look(Vector3.new(4, 3, 4), Vector3.new(4, 9, -15))
		expect.equal(#found, 1)
		expect.near((found[1].edge - Vector3.new(4, 16, -15)).Magnitude, 0, 1e-3)
		expect.near((found[1].lip - Vector3.new(4, 16 + FEET + config.Lift, -15 + config.Out)).Magnitude, 0, 1e-3)
		expect.near((HookRules.edgeOf(found[1].lip, -found[1].out, FEET, config) - found[1].edge).Magnitude, 0, 1e-3)
	end)

	test("out of range is told apart from nothing there", function()
		local found, far = look(Vector3.new(0, 3, 60), Vector3.new(0, 14, -15))
		expect.equal(#found, 0)
		expect.equal(far, true)
		found, far = look(Vector3.new(0, 3, 4), Vector3.new(0, 3, 90))
		expect.equal(#found, 0)
		expect.equal(far, false)
	end)

	test("nobody is pulled through a beam, or down to one that is below them while the ground pulls", function()
		expect.equal(#look(Vector3.new(0, 3, -20), Vector3.new(0, 16, -15)), 0)
		expect.equal(#look(Vector3.new(0, 24, 4), Vector3.new(0, 16, -15)), 0)
		expect.equal(#look(Vector3.new(0, 24, 4), Vector3.new(0, 16, -15), true), 1) -- in UP the cable also brings one down
	end)

	test("a camera that is no direction counts as none", function()
		for _, value in { 4, "x", CFrame.new(0 / 0, 0, 0), CFrame.new(1e9, 0, 0) } :: { any } do
			expect.equal(HookRules.aim(value), nil)
		end
		expect.equal(HookRules.aim(nil), nil)
	end)

	test("a cable pulls quickly, never beyond its speed, and arrives", function()
		local position, velocity, lip, seconds = Vector3.zero, Vector3.new(20, 0, 0), Vector3.new(0, 22, -18), 0
		local fastest = 0
		while not HookRules.hasArrived(position, lip, config) and seconds < 5 do
			velocity = HookRules.pull(position, velocity, lip, HookRules.speed(1, config), 1 / 60, config)
			position += velocity / 60
			seconds += 1 / 60
			fastest = math.max(fastest, velocity.Magnitude)
		end
		expect.truthy(seconds < config.MaxSeconds)
		expect.truthy(fastest <= config.Speed + 1e-3)
	end)

	test("cargo slows the cable, and nothing speeds it up", function()
		expect.near(HookRules.speed(1, config), config.Speed)
		expect.truthy(HookRules.speed(0.5, config) < config.Speed)
		expect.near(HookRules.speed(9, config), config.Speed)
		expect.truthy(HookRules.speed(0, config) > 0)
	end)

	test("the edge is taken softly enough for a fragile parcel", function()
		local position, landing, steps, down = Vector3.new(0, 20, 0), Vector3.new(0, 19, -4), 0, 0
		local over = false
		while not over and steps < 120 do
			local velocity: Vector3
			velocity, over = HookRules.ledge(position, landing, 1 / 60, config)
			down = math.max(down, -velocity.Y)
			if not over then
				position += velocity / 60
			end
			steps += 1
		end
		expect.equal(over, true)
		expect.truthy(down < require(game.ReplicatedStorage.GravityTown.CargoRules).IMPACT_SPEED)
	end)

	test("letting go keeps a part of the way, and no more", function()
		local kept = HookRules.keep(Vector3.new(300, 300, 0), config)
		expect.near(kept.X, config.KeepSpeed)
		expect.near(kept.Y, config.KeepRise)
		expect.near((HookRules.keep(Vector3.new(3, -50, 0), config) - Vector3.new(3, -50, 0)).Magnitude, 0)
	end)

	test("the cable is timed: cast, pull, end", function()
		local deadline = HookRules.deadline(10, config)
		expect.equal(HookRules.isCast(10, deadline, config), true)
		expect.equal(HookRules.isCast(10 + config.CastSeconds + 0.01, deadline, config), false)
		expect.near(deadline, 10 + config.CastSeconds + config.MaxSeconds)
	end)
end
