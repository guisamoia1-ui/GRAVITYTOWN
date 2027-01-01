--!strict
-- The dash, a field of one's own, gravity to a side, and the creatures: the rules that both sides of the network share.

return function(t: any)
	local GravityLab = game.ReplicatedStorage.GravityLab
	local CreatureRules = require(game.ReplicatedStorage.GravityTown.CreatureRules)
	local DashRules = require(GravityLab.DashRules)
	local GravityConfig = require(GravityLab.GravityConfig)
	local LocalField = require(GravityLab.LocalField)
	local SideGravity = require(GravityLab.SideGravity)
	local test, expect = t.test, t.expect
	local config = GravityConfig.Dash

	test("one dash in the air, the next after the floor", function()
		expect.equal(DashRules.refusal(10, 9, false, false), nil)
		expect.equal(DashRules.refusal(10, 9, true, false), "DASH_SPENT")
		expect.equal(DashRules.refusal(10, 9, true, true), nil)
		expect.equal(DashRules.refusal(10, 10.5, false, true), "DASH_WAIT")
	end)

	test("the dash is flat, goes where the stick points, and is over soon", function()
		local way = DashRules.way(Vector3.new(0.4, 5, 0.3), Vector3.zAxis)
		expect.near(way.Magnitude, 1, 1e-5)
		expect.equal(way.Y, 0)
		expect.near(DashRules.way(Vector3.zero, Vector3.new(0, -3, -1)).Z, -1, 1e-5)
		expect.near(DashRules.way(Vector3.zero, Vector3.new(0, -1, 0)).Magnitude, 1, 1e-5) -- looking straight down
		expect.near(DashRules.speed(0, false, 1, config), config.Speed, 1e-6)
		expect.near(DashRules.speed(9, false, 1, config), config.EndSpeed, 1e-6)
		expect.truthy(DashRules.reach(config) > 10 and DashRules.reach(config) < 18)
	end)

	test("a dash lets a leap pass while it lasts and not for ever", function()
		local till = 20
		expect.equal(DashRules.evades(till - 0.1, till, config), true)
		expect.equal(DashRules.evades(till + config.EvadeSeconds + 0.01, till, config), false)
		expect.equal(DashRules.evades(till - config.Seconds - 0.2, till, config), false)
		expect.equal(DashRules.evades(0.01, 0, config), false) -- never dashed
	end)

	test("a field turns when it said it would, on both sides", function()
		local down, up = LocalField.DOWN, LocalField.UP
		expect.equal(LocalField.resolve(nil, nil, nil, nil, nil, 5), nil)
		expect.equal(LocalField.resolve("VERTICAL", down, up, 10, 13, 9.9), nil) -- announced, not here yet
		local before = LocalField.resolve("VERTICAL", down, up, 10, 13, 12) :: any
		expect.equal(before.pull, down)
		expect.near(before.remaining, 1, 1e-9)
		local after = LocalField.resolve("VERTICAL", down, up, 10, 13, 13) :: any
		expect.equal(after.pull, up)
		expect.equal(after.remaining, math.huge)
		expect.equal(LocalField.resolve("SPIN", down, up, 10, 13, 12), nil)
	end)

	test("on a wall ahead is up the wall, and standing on it settles", function()
		local camera = CFrame.lookAt(Vector3.new(0, 0, 0), Vector3.new(10, 0, 0))
		local pull = Vector3.new(1, 0, 0) -- the wall in front is the floor
		local ahead, aside = SideGravity.axes(camera, pull)
		expect.near(ahead:Dot(pull), 0, 1e-5)
		expect.near(aside:Dot(pull), 0, 1e-5)
		expect.near(ahead.Magnitude, 1, 1e-5)
		local wish = SideGravity.steer(camera, Vector3.new(1, 0, 0), pull)
		expect.near(wish:Dot(pull), 0, 1e-5)
		expect.truthy(wish.Magnitude > 0.9)
		local fall = Vector3.zero
		for _ = 1, 600 do
			fall = SideGravity.velocity(fall, pull, Vector3.zero, nil, 1, 1 / 60, 20, 60, 60, GravityConfig.Motion)
		end
		expect.truthy(fall:Dot(pull) <= 60 + 1e-3) -- and never faster than the cap
	end)

	test("on a floor and on a ceiling the stick goes where the screen says", function()
		for _, look in { Vector3.new(0, 0, -1), Vector3.new(0.7, -0.5, 0.4), Vector3.new(-1, 0.6, 0.2) } do
			local camera = CFrame.lookAt(Vector3.zero, look)
			local flat = Vector3.new(look.X, 0, look.Z).Unit
			for _, pull in { LocalField.DOWN, LocalField.UP } do
				expect.near(SideGravity.steer(camera, flat, pull):Dot(flat), 1, 1e-4)
				expect.near(SideGravity.steer(camera, camera.RightVector, pull):Dot(camera.RightVector), 1, 1e-4)
			end
		end
		-- The wall one faces, and the one behind: right is right there as well.
		local camera = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -1))
		for _, pull in { Vector3.new(0, 0, -1), Vector3.new(0, 0, 1) } do
			expect.near(SideGravity.steer(camera, camera.RightVector, pull):Dot(camera.RightVector), 1, 1e-4)
		end
	end)

	test("a leap goes in one straight line that was announced", function()
		local kind = CreatureRules.Kinds.GUARDIAN
		local from, target = Vector3.new(0, 5, 0), Vector3.new(10, 1, 0)
		local to = CreatureRules.aim(kind, from, target, from)
		expect.near(to.Y, from.Y, 1e-6)
		expect.near(to.X, 10 + kind.beyond, 1e-4)
		expect.equal(CreatureRules.aim(kind, from, from, from), from)
		expect.equal(CreatureRules.place("LEAP", from, to, 1, 2, 1), from)
		expect.near((CreatureRules.place("LEAP", from, to, 1, 2, 2) - to).Magnitude, 0, 1e-4)
		expect.near(CreatureRules.place("PULSE", from, from, 0, 2, 2).Y, from.Y + CreatureRules.RISES, 1e-4)
	end)

	test("it never leaves its own ground, and always comes down again", function()
		local kind = CreatureRules.Kinds.GUARDIAN
		local home = Vector3.new(100, 20, 50)
		local here = home + Vector3.new(0, CreatureRules.RISES, 0)
		for turn = 1, 40 do
			local angle = turn * 1.7
			local target = home + Vector3.new(math.cos(angle) * 38, -3, math.sin(angle) * 38)
			here = CreatureRules.place("GATHER", here, Vector3.new(target.X, home.Y, target.Z), 0, 1, 1)
			expect.near(here.Y, home.Y, 1e-4)
			local to = CreatureRules.aim(kind, here, target, home)
			expect.truthy(((to - home) * Vector3.new(1, 0, 1)).Magnitude <= kind.stay + 1e-3)
			here = CreatureRules.place("OPEN", to, to, 0, 1, 1)
		end
		expect.equal(CreatureRules.isInFight(kind, home, home + Vector3.new(29, 0, 0)), true)
		expect.equal(CreatureRules.isInFight(kind, home, home + Vector3.new(34, 0, 0)), false)
	end)

	test("the lane on the floor is exactly as wide as the leap hits whoever stands there, and it stands fast in time", function()
		for _, each in CreatureRules.Kinds do
			local half, above = CreatureRules.lane(each), each.hover - CreatureRules.BODY
			expect.near(Vector3.new(half, above, 0).Magnitude, each.reach, 1e-4)
			expect.equal(each.lock > 0.2 and each.lock < each.gather / 2, true)
		end
		local guardian = CreatureRules.Kinds.GUARDIAN
		expect.equal(CreatureRules.lane(guardian) + guardian.stay < 28, true) -- where SAFE ENTRY lies on the terrace
	end)

	test("an open creature is worth twice, and nobody strikes behind themselves", function()
		expect.equal(CreatureRules.damage("OPEN", false, 1), 2 * CreatureRules.damage("GATHER", false, 1))
		local here, ahead = Vector3.zero, Vector3.new(0, 0, -1)
		expect.equal(CreatureRules.hits(here, ahead, Vector3.new(0, 0, -10), 1.7), true)
		expect.equal(CreatureRules.hits(here, ahead, Vector3.new(0, 0, 10), 1.7), false)
		expect.equal(CreatureRules.hits(here, ahead, Vector3.new(0, 0, -30), 1.7), false)
	end)
end
