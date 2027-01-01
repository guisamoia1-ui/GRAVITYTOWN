--!strict
-- GT-M03-S06.1: the Orbital Ray (RayRules, the two states it added to CreatureRules), the floating cargo (AdriftRules) and the six
-- pages (ExplorationRules.Finds), as pure rules.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AdriftRules = require(GravityTown:WaitForChild("AdriftRules"))
local CreatureRules = require(GravityTown:WaitForChild("CreatureRules"))
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local Preparation = require(GravityTown:WaitForChild("Preparation"))
local RayRules = require(GravityTown:WaitForChild("RayRules"))
local TrainingRules = require(GravityTown:WaitForChild("TrainingRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))

local UP, DOWN = 60, 60 -- the length of the phases of the town

return function(t: any)
	local test, expect = t.test, t.expect
	local ray = CreatureRules.Kinds.RAY
	local home = RayRules.CEILING - Vector3.new(0, ray.hover, 0)

	test("the ray comes only while the town pulls UP, with time for a fight, and is gone before the turn", function()
		for second = 0, DOWN do
			expect.equal(RayRules.comes(false, second, DOWN - second), false)
			expect.equal(RayRules.leaves(false, DOWN - second), true)
		end
		for tenth = 0, UP * 10 do
			local elapsed = tenth / 10
			local comes, leaves = RayRules.comes(true, elapsed, UP - elapsed), RayRules.leaves(true, UP - elapsed)
			expect.equal(comes and leaves, false)
			expect.equal(comes, elapsed >= RayRules.COMES and UP - elapsed >= RayRules.LEAVES + RayRules.WORTH)
		end
		-- also a leap that had just begun and the way out end before the floor is a ceiling again
		expect.truthy(RayRules.LEAVES > ray.leap + RayRules.DIVE + 2)
		expect.truthy(UP - RayRules.COMES - RayRules.DIVE - RayRules.LEAVES > 45)
	end)

	test("its circle is timed so that it stands over an open side when it dives", function()
		local quarter = math.pi / 2
		for waits = 3, 120, 0.7 do
			local turned = RayRules.pace(waits) * waits / quarter
			expect.near(turned, math.round(turned), 1e-6)
			expect.truthy(RayRules.pace(waits) < 0.6)
		end
		for angle = 0, 7, 0.3 do
			local side = RayRules.side(RayRules.onCircle(angle))
			expect.near(side / quarter, math.round(side / quarter), 1e-6)
			expect.truthy((RayRules.onCircle(side) - RayRules.onCircle(angle)).Magnitude <= RayRules.Sky.radius * 0.77)
		end
		expect.near(RayRules.waits(true, 10, 50, DOWN), 50 + DOWN + RayRules.COMES, 1e-6)
		expect.near(RayRules.waits(false, 10, 50, DOWN), 50 + RayRules.COMES, 1e-6)
		expect.near(RayRules.waits(true, 0.5, 59.5, DOWN), RayRules.COMES - 0.5, 1e-6)
	end)

	test("on its circle nobody reaches it, and its dive passes outside and under the ceiling, not through it", function()
		for angle = 0, 6, 0.5 do
			for now = 0, 60, 3 do
				local at = CreatureRules.place("CRUISE", RayRules.Sky.at, Vector3.new(RayRules.Sky.radius, RayRules.Sky.pace, angle), 0, 60, now, true)
				expect.truthy((at - RayRules.REFUGE).Magnitude > 60 and at.Y > RayRules.CEILING.Y)
			end
		end
		for side = 0, 3 do
			local sky = RayRules.onCircle(side * math.pi / 2)
			for _, way in { { sky, home }, { home, sky } } do
				expect.near((CreatureRules.place("DIVE", way[1], way[2], 0, RayRules.DIVE, 0, true) - way[1]).Magnitude, 0, 1e-3)
				expect.near((CreatureRules.place("DIVE", way[1], way[2], 0, RayRules.DIVE, RayRules.DIVE, true) - way[2]).Magnitude, 0, 1e-3)
				for step = 0, 60 do
					local at = CreatureRules.place("DIVE", way[1], way[2], 0, RayRules.DIVE, RayRules.DIVE * step / 60, true)
					local out = ((at - RayRules.CEILING) * Vector3.new(1, 0, 1)).Magnitude
					if out < RayRules.RADIUS + 2 then
						expect.truthy(at.Y < RayRules.CEILING.Y - 3)
					end
				end
			end
		end
	end)

	test("it stays under its ceiling, and its lane ends before the edge", function()
		for degrees = 0, 350, 10 do
			local way = CFrame.Angles(0, math.rad(degrees), 0).LookVector
			local target = RayRules.CEILING + way * (RayRules.RADIUS - 1) - Vector3.new(0, 3, 0)
			local to = CreatureRules.aim(ray, home, target, home)
			expect.truthy(((to - home) * Vector3.new(1, 0, 1)).Magnitude <= ray.stay + 1e-3)
			expect.equal(CreatureRules.isInFight(ray, home, target), true)
			expect.equal(RayRules.isInside(target), true)
		end
		expect.truthy(ray.stay + CreatureRules.lane(ray) < RayRules.RADIUS + 1)
		expect.truthy((home - RayRules.REFUGE).Magnitude > ray.hover + ray.reach + 20) -- below, on the refuge, it touches nobody
		expect.equal(RayRules.isInside(RayRules.REFUGE), false)
		expect.truthy(ray.gather > 1 and ray.open >= 2.4)
		-- open, it sinks towards whoever stands there
		expect.near(CreatureRules.place("OPEN", home, home, 0, 2, 1, true).Y, home.Y + 0.8, 1e-4)
		expect.near(CreatureRules.place("OPEN", home, home, 0, 2, 1).Y, home.Y - 0.8, 1e-4)
	end)

	test("more people meet more of it, each of them has less to do, and no last strike is needed", function()
		local last = 0
		for count = 1, RayRules.MOST do
			expect.truthy(RayRules.health(count) > last)
			expect.truthy(RayRules.health(count) / count <= RayRules.health(1))
			last = RayRules.health(count)
		end
		expect.equal(RayRules.health(9), RayRules.health(RayRules.MOST))
		expect.equal(RayRules.tookPart(nil), false)
		expect.equal(RayRules.tookPart(CreatureRules.Strike.Damage), false)
		expect.equal(RayRules.tookPart(2 * CreatureRules.Strike.Damage), true)
		expect.equal(RayRules.tookPart(CreatureRules.damage("OPEN", false, 1)), true)
		-- alone: what it takes fits into two windows even if only the open moments are used, four strikes in each
		local round = ray.alert + ray.gather + ray.leap + ray.open
		local each = math.floor(ray.open / CreatureRules.Strike.Cooldown) * CreatureRules.damage("OPEN", false, 1) * 0.6
		expect.truthy(RayRules.health(1) / each * round < 2 * 45)
	end)

	test("the meeting is written down once and counts from then on", function()
		local flags: { [string]: number } = {}
		local entry
		for _, each in ExplorationRules.Entries do
			if each.id == "RAY" then
				entry = each
			end
		end
		expect.truthy(entry ~= nil and entry.group == "MEETING" and entry.at == RayRules.REFUGE)
		expect.equal(ExplorationRules.has(flags, entry), false)
		flags[RayRules.FLAG] = 1
		expect.equal(ExplorationRules.has(flags, entry), true)
		expect.equal(ExplorationRules.leadOf({}, entry), RayRules.REFUGE)
	end)

	test("each crate is taken only where it floats, from the side on which one stands", function()
		for index, crate in AdriftRules.Crates do
			local up = if crate.up then -1 else 1
			expect.equal(AdriftRules.crateAt(crate.at + Vector3.new(4, 3 * up, 0)), index)
			expect.equal(AdriftRules.crateAt(crate.at + Vector3.new(4, 3 * up, 0), { index == 1, index == 2, index == 3 }), nil)
			expect.equal(AdriftRules.crateAt(crate.at + Vector3.new(4, -3 * up, 0)), nil)
			expect.equal(AdriftRules.crateAt(crate.at + Vector3.new(9, 3 * up, 0)), nil)
			expect.truthy((AdriftRules.middle(crate) - crate.at).Y * up > 1)
		end
		expect.equal(#AdriftRules.Sockets, #AdriftRules.Crates)
	end)

	test("a crate counts on the floor of the dock, not on its ceiling and not beside it", function()
		local dock = AdriftRules.Dock
		expect.equal(AdriftRules.isDocked(dock + Vector3.new(0, 3, 0)), true)
		expect.equal(AdriftRules.isDocked(dock + Vector3.new(6, 3, 3)), true)
		expect.equal(AdriftRules.isDocked(dock + Vector3.new(9, 3, 0)), false)
		expect.equal(AdriftRules.isDocked(AdriftRules.Crates[3].at - Vector3.new(0, 3, 0)), false)
		expect.equal(AdriftRules.count(nil), 0)
		expect.equal(AdriftRules.count({ true, false, true }), 2)
		for _, crate in AdriftRules.Crates do
			expect.equal(AdriftRules.isDocked(crate.at + Vector3.new(0, if crate.up then -3 else 3, 0)), false)
		end
	end)

	test("the plates are a hook apart from each other, and the last crate lies where the dock pulls UP", function()
		local crates = AdriftRules.Crates
		local between = ((crates[2].at - crates[1].at) * Vector3.new(1, 0, 1)).Magnitude
		expect.truthy(between > 14 and between < 34) -- too far for a leap, within the hook
		expect.equal(ExplorationRules.isUnder(crates[3].at - Vector3.new(0, 3, 0)), true)
		expect.equal(ExplorationRules.isUnder(AdriftRules.Dock + Vector3.new(0, 3, 0)), true)
		expect.equal(ExplorationRules.isUnder(crates[1].at + Vector3.new(0, 3, 0)), false)
		expect.equal(ExplorationRules.isUnder(crates[2].at + Vector3.new(0, 3, 0)), false)
	end)

	test("somebody rises from the refuge to the ceiling of the ray without a gap", function()
		for y = RayRules.REFUGE.Y - 3, RayRules.CEILING.Y - 2, 1 do
			expect.equal(ExplorationRules.isUnder(Vector3.new(RayRules.REFUGE.X + 11, y, RayRules.REFUGE.Z)), true)
		end
		for degrees = 0, 330, 30 do
			local a = math.rad(degrees)
			expect.equal(ExplorationRules.isUnder(RayRules.CEILING + Vector3.new(math.cos(a) * 24, -3, math.sin(a) * 24)), true)
		end
		expect.equal(ExplorationRules.isUnder(RayRules.onCircle(0)), false)
	end)

	test("each of the six pages is read beside its stand only, and has words of its own", function()
		expect.equal(#ExplorationRules.Finds, 6)
		for _, page in ExplorationRules.Finds do
			local up = if page.up then -1 else 1
			local found = ExplorationRules.findAt(page.at + Vector3.new(3, 3 * up, 0))
			expect.equal(if found then found.id else nil, page.id)
			expect.equal(ExplorationRules.findAt(page.at + Vector3.new(3, -3 * up, 0)), nil)
			expect.equal(ExplorationRules.findAt(page.at + Vector3.new(7, 3 * up, 0)), nil)
			expect.equal(ExplorationRules.isUnder(page.at + Vector3.new(0, 3 * up, 0)), page.up)
			for _, key in { "", ".hint", ".title", ".line" } do
				expect.truthy(UptownStrings.get(`ex.{page.id}{key}`) ~= `ex.{page.id}{key}`)
			end
			local flags: { [string]: number } = {}
			expect.equal(ExplorationRules.note(flags, page.id), true)
			expect.equal(ExplorationRules.note(flags, page.id), false)
			expect.equal(Preparation.of({ flags = flags, upgrades = {}, deliveries = 0 }).index, Preparation.of({ flags = {}, upgrades = {}, deliveries = 0 }).index)
		end
	end)

	test("what came later takes the title of the island from nobody", function()
		local flags: { [string]: number } = { ["fight.driftling"] = 1, ["fight.guardian.solo"] = 1, ["fight.guardian.team"] = 1, [ExplorationRules.PULSE] = 1 }
		for _, trial in TrainingRules.Modes do
			TrainingRules.note(flags, trial, 20, "GOLD")
		end
		for _, entry in ExplorationRules.Entries do
			if not entry.later and (entry.group == "PLACE" or entry.group == "FIND") then
				ExplorationRules.note(flags, entry.id)
			end
		end
		expect.equal(ExplorationRules.title(flags), "title.ISLAND")
		local found, all = ExplorationRules.count(flags)
		expect.truthy(found < all)
	end)
end
