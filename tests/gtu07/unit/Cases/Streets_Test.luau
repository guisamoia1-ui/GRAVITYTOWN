--!strict
-- GT-U07-R1: where the guide lets somebody wait for the turn, gravity must not be able to take them.

return function(t: any)
	local CollectionService = game:GetService("CollectionService")
	local Atlas = require(game.ReplicatedStorage.GravityTown.Atlas) :: any
	local GravityConfig = require(game.ReplicatedStorage.GravityLab.GravityConfig) :: any
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onBlock = t.part(Realm.FirstShift, "the founding block of the couriers")

	-- How far a point is from the nearest place where gravity is always DOWN, 0 inside.
	local zones = {}
	for _, zone in CollectionService:GetTagged(GravityConfig.Tags.StableZone) do
		if zone:IsA("BasePart") and zone:IsDescendantOf(workspace) then
			table.insert(zones, zone)
		end
	end
	local function outside(point: Vector3): number
		local best = math.huge
		for _, zone in zones do
			local at, half = zone.CFrame:PointToObjectSpace(point), zone.Size / 2
			best = math.min(best, (at - at:Max(-half):Min(half)).Magnitude)
		end
		return best
	end

	test("GT-U07-R1 every place on a covered street is covered, except the mouths of the shafts", function()
		local mouths = {} -- there one waits in the open on purpose: the turn itself is the way on
		for _, chart in Atlas.map.charts do
			for _, shortcut in chart.shortcuts do
				table.insert(mouths, shortcut.a)
				table.insert(mouths, shortcut.b)
			end
		end
		local asked, open = 0, {}
		for index in Atlas.map.roofed do
			local point = Atlas.map.points[index]
			local isMouth = false
			for _, mouth in mouths do
				isMouth = isMouth or (mouth - point).Magnitude < 1
			end
			asked += 1
			local gap = outside(point + Vector3.new(0, 3, 0))
			if not isMouth and gap > 0.05 then
				table.insert(open, `{Atlas.wardAt(point + Vector3.new(0, 3, 0))} at {point}, {math.round(gap * 10) / 10} studs outside`)
			end
		end
		expect.truthy(asked > 200 and #zones > 100)
		if #open > 0 then
			error(table.concat(open, "; "))
		end
	end)

	onBlock("GT-U07-R1 with gravity up, nobody is led off Roof 7 and whoever flies past it is led onto it", function()
		local HomeWard = require(game.ReplicatedStorage.GravityTown.HomeWard) :: any
		local Wayfinder = require(game.ReplicatedStorage.GravityTown.Wayfinder) :: any
		local places = HomeWard.places
		local away = { Vector3.new(-246, 91, -55), Vector3.new(90, 0, -21), Vector3.new(-160, -16, 73) }
		for _, target in { away[1], away[2], away[3], places.roof7 } do
			local way = Wayfinder.to(Atlas.map, target, "UP")
			-- on the roof: on to the edge at most, and there one waits for the turn
			local at = places.roof7 + Vector3.new(0, 3, 0)
			for _ = 1, 60 do
				local step = Wayfinder.step(Atlas.map, way, at)
				if step.final then
					break
				end
				expect.truthy(outside(step.point + Vector3.new(0, 3, 0)) <= 0.05)
				at += (step.ahead + Vector3.new(0, 3, 0) - at) * 0.25
			end
			expect.truthy(outside(at) <= 0.05)
		end
		local way = Wayfinder.to(Atlas.map, places.roof7, "UP")
		for _, flying in { Vector3.new(-20, 64, 0), Vector3.new(-16, 70, 2), Vector3.new(-14, 80, 4), Vector3.new(-18, 63, -4), Vector3.new(-31, 63, 0) } do
			local at = flying
			for _ = 1, 200 do
				local ahead = (Wayfinder.step(Atlas.map, way, at).ahead - at) * Vector3.new(1, 0, 1)
				if outside(at) <= 0.05 or ahead.Magnitude < 0.01 then
					break
				end
				at += ahead.Unit * math.min(0.5, ahead.Magnitude)
			end
			expect.truthy(outside(at) <= 0.05 and at.X > -13)
		end
	end)
end
