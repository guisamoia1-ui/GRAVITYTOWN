--!strict
-- GT-B01: the display. The maps say where the streets really are and on which level, the dotted way leads to the target and
-- stays still while one walks along it, and no instrument stands on another one or on a button of the thumb.

return function(t: any)
	local Town = game:GetService("ReplicatedStorage").GravityTown
	local client = game:GetService("StarterPlayer").StarterPlayerScripts
	local Atlas = require(Town.Atlas)
	local FieldConfig = require(Town.FieldConfig)
	local HomeWard = require(Town.HomeWard)
	local StreetPlan = require(Town.StreetPlan)
	local Terminals = require(Town.Terminals)
	local Wayfinder = require(Town.Wayfinder)
	local BrassKit = require(client.GravityLabClient.BrassKit)
	local ScreenFit = require(client.GravityLabClient.ScreenFit)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onBlock = t.part(Realm.FirstShift, "the founding block of the couriers")
	local HIP = Vector3.new(0, 3, 0)
	local lift = FieldConfig.Lift

	-- A street, a bridge over it, a cellar under it, and a stair from the street to the bridge.
	local small = StreetPlan.new({
		B = { StreetPlan.FLOOR, 36, 0, 0, 0, 5, 30, 0, StreetPlan.FLOOR, -24, 0, 0, 0, 20, 20, 0 },
		A = { StreetPlan.FLOOR, 0, 0, 0, 0, 40, 8, 0, StreetPlan.STAIR, 0, 36, 30, 20, 4, 12, 0, StreetPlan.HOUSE, 0, 24, 0, -20, 20, 10, 0 },
	})

	test("the level is the street underfoot, and on a stair the height of the step", function()
		expect.equal(#small.pieces, 5)
		expect.near(StreetPlan.levelAt(small, Vector3.new(20, 0, 0)), 0)
		expect.near(StreetPlan.levelAt(small, Vector3.new(0, 36, 0)), 36)
		expect.near(StreetPlan.levelAt(small, Vector3.new(0, 0.4, 0)), 0) -- under the bridge
		expect.near(StreetPlan.levelAt(small, Vector3.new(0, -24, 15)), -24)
		expect.near(StreetPlan.levelAt(small, Vector3.new(30, 18, 25)), 18)
		expect.near(StreetPlan.levelAt(small, Vector3.new(900, 77, 900)), 77) -- nothing around
	end)

	test("the strip names the floors in storeys and marks the side of the target", function()
		local above, below = StreetPlan.neighbours(small, 0, 0, 0)
		expect.equal(above, 36)
		expect.equal(below, -24)
		local strip = StreetPlan.strip(0, 36, above, below)
		expect.equal(strip.target, "ABOVE")
		expect.equal(StreetPlan.floorName(strip.above :: number), "L+3")
		expect.equal(StreetPlan.floorName(strip.below :: number), "L−2")
		expect.equal(StreetPlan.strip(0, 3, above, below).target, "HERE")
		expect.equal(StreetPlan.strip(36, 0, nil, 0).target, "BELOW")
		expect.equal(StreetPlan.strip(0, nil, nil, nil).target, nil)
		expect.equal(StreetPlan.floorName(0), "L0")
		expect.equal(StreetPlan.floors(0, 8), 1) -- another street is never called this one
		expect.equal(StreetPlan.floors(0, -8), -1)
	end)

	test("north is up, east is right, and what is outside stays at the edge", function()
		local at = StreetPlan.project(Vector3.new(10, 0, -20), Vector3.zero, 2)
		expect.near(at.X, 20)
		expect.near(at.Y, -40)
		local edge = StreetPlan.clip(Vector2.new(300, 400), 50)
		expect.near(edge.X, 30, 1e-3)
		expect.near(edge.Y, 40, 1e-3)
		expect.equal(StreetPlan.clip(Vector2.new(3, 4), 50), Vector2.new(3, 4))
		expect.near(StreetPlan.heading(Vector3.new(0, 0, -1)), 0, 1e-3)
		expect.near(StreetPlan.heading(Vector3.new(1, 0, 0)), 90, 1e-3)
		expect.near(math.abs(StreetPlan.heading(Vector3.new(0, 0, 1))), 180, 1e-3)
	end)

	test("a turned street is where it is drawn", function()
		local plan = StreetPlan.new({ A = { StreetPlan.FLOOR, 0, 0, 0, 0, 40, 4, 45 } })
		local along = math.sqrt(0.5) * 30 -- clockwise on the map: its right end points down, to +X +Z
		expect.near(StreetPlan.gap(plan.pieces[1], along, along), 0)
		expect.near(StreetPlan.gap(plan.pieces[1], along, -along), 26, 1e-3)
		expect.equal(#StreetPlan.near(plan, along, along, 2), 1)
		expect.equal(#StreetPlan.near(plan, 200, 200, 20), 0)
	end)

	test("the dots stand still while the courier walks towards them", function()
		local target = Vector3.new(100, 0, 0)
		local first = StreetPlan.dots({ Vector3.zero, target }, 100, 9, 80, 50)
		local later = StreetPlan.dots({ Vector3.new(4, 0, 0), target }, 96, 9, 80, 50)
		expect.truthy(#first >= 8)
		for _, dot in later do
			expect.near((100 - dot.X) % 9 % 8.999, 0, 0.01)
		end
		for _, dot in first do
			expect.near((100 - dot.X) % 9 % 8.999, 0, 0.01)
			expect.truthy(dot.X <= 80.01)
		end
		expect.equal(#StreetPlan.dots({}, 0, 9, 80, 50), 0)
		expect.equal(#StreetPlan.dots({ Vector3.zero, target }, 100, 1, 200, 12), 12)
	end)

	test("the streets of the build are there, on every ward of the map", function()
		local raw = require(Town.CityStreets) :: any
		for ward in Atlas.map.charts do
			expect.truthy(raw[ward] and #raw[ward] > 0)
			expect.equal(#raw[ward] % 8, 0)
		end
		local plan = StreetPlan.new(raw)
		for id, terminal in require(Town.DeliveryConfig).Terminals :: any do -- who stands at a counter stands on a street of the map
			local part = Terminals.getPart(id)
			if part then
				local feet = part.Position - Vector3.new(0, 3, 0)
				local level = StreetPlan.levelAt(plan, feet)
				if math.abs(level - feet.Y) > StreetPlan.SAME_LEVEL then
					error(`{id} at {part.Position} is on no street: the nearest one is at {level}`)
				end
			end
			expect.truthy(terminal)
		end
	end)

	onBlock("the dotted way ends at the target, and is as long as the guide says", function()
		local places = HomeWard.places
		for _, target in { (Terminals.getPart("ROOF7_UPPER") :: BasePart).Position, (Terminals.getPart("MARA_GROUND") :: BasePart).Position } do
			for _, phase in { "UP", "DOWN" } do
				local way = Wayfinder.to(Atlas.map, target, phase) :: any
				for _, from in { places.dispatch, places.clock, places.market, places.street } do
					local line, left = Wayfinder.trace(Atlas.map, way, from + HIP, 5000)
					expect.truthy((line[#line] - target).Magnitude < 0.6)
					expect.truthy((line[1] - from).Magnitude < 0.01)
					local long = 0
					for index = 2, #line do
						long += (line[index] - line[index - 1]).Magnitude
					end
					expect.near(long, left, 1)
					local short, sameLeft = Wayfinder.trace(Atlas.map, way, from + HIP, 20)
					expect.truthy(#short <= #line)
					expect.truthy(sameLeft > 0)
				end
			end
		end
	end)

	onBlock("GT-B01-F5 on the launch pad, before the turn, the dotted way goes up and not back indoors", function()
		local places = HomeWard.places
		local target = (Terminals.getPart("ROOF7_UPPER") :: BasePart).Position
		local way = Wayfinder.to(Atlas.map, target, "UP") :: any
		for _, off in { Vector3.zero, Vector3.new(-3, 0, 2), Vector3.new(2, 0, -2), Vector3.new(6, 0, 0) } do
			local line, left = Wayfinder.trace(Atlas.map, way, places.launch + off + HIP, 5000)
			expect.truthy(left < 90) -- the flight alone is 74 studs; the way indoors was more than 800
			local rises = false
			for index = 2, #line do
				rises = rises or (line[index - 1] - places.launch).Magnitude < 0.1 and (line[index] - places.roofEdge).Magnitude < 0.1
			end
			expect.truthy(rises)
		end
		expect.equal((Wayfinder.step(Atlas.map, way, places.launch + HIP) :: any).leap, "UP")
		-- In the air above the pad nothing leads down again.
		for height = 6, 56, 5 do
			for _, off in { Vector3.zero, Vector3.new(3, 0, 1), Vector3.new(-2, 0, -2) } do
				local feet = places.launch + off + Vector3.new(0, height, 0)
				for _, point in (Wayfinder.trace(Atlas.map, way, feet + HIP, 5000)) do
					expect.truthy(point.Y >= height - 0.1)
				end
			end
		end
		-- Whoever is still indoors waits there: the pad is out of reach once gravity points up.
		for _, from in { places.mouthWest, places.awning, places.dispatch, places.porch } do
			for _, point in (Wayfinder.trace(Atlas.map, way, from + HIP, 60)) do
				expect.truthy((point - places.launch).Magnitude > 1)
			end
		end
	end)

	onBlock("GT-B02-A the founding block is itself, whatever hangs over it, and its neighbours begin at their gates", function()
		for _, at in { Vector3.new(-72, 0, -3), Vector3.new(-84, 0, -19), Vector3.new(-84, 0, 24), Vector3.new(-79.6, 30, -25.2), Vector3.new(-75, 60, -16), Vector3.new(-54.85, 33, -21.5), Vector3.new(0, 0, -28), Vector3.new(47, 0, -21), Vector3.new(-14, 60, 0), Vector3.new(-42, 22, 44) } do
			expect.equal(Atlas.wardAt(at + HIP), "CLOCKGATE")
		end
		expect.equal(Atlas.wardAt(Vector3.new(-95, 0, -19) + HIP), "ROOFLINE")
		expect.equal(Atlas.wardAt(Vector3.new(-120, 0, 90) + HIP), "MILLRACE")
		expect.equal(Atlas.wardAt(Vector3.new(85, 0, -50) + HIP), "TRAMSHED")
		expect.equal(Atlas.wardAt(Vector3.new(0, 12, -110) + HIP), "TANNERS_STEPS")
	end)

	onBlock("GT-B02-F12 the shaft of the founding block is open down to the lower platform, and so is the cave around it", function()
		local rock = RaycastParams.new()
		rock.FilterType = Enum.RaycastFilterType.Include
		rock.FilterDescendantsInstances = { workspace.Terrain }
		local shut = {}
		for x = 26, 42, 4 do -- the shaft
			for z = -8, 8, 4 do
				local hit = workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, -76, 0), rock)
				if hit then
					table.insert(shut, `shaft {hit.Position}`)
				end
			end
		end
		for y = -66, -10, 8 do -- the room over the platform, and out to the east where one falls off it
			for z = -24, 24, 8 do
				local hit = workspace:Raycast(Vector3.new(-10, y, z), Vector3.new(120, 0, 0), rock)
				if hit then
					table.insert(shut, `cave {hit.Position}`)
				end
			end
		end
		expect.equal(table.concat(shut, "; "), "")
	end)

	test("GT-B02-A no rail, wall or person stands in a gate between two wards", function()
		local params = RaycastParams.new()
		params.RespectCanCollide = true
		expect.truthy(#Atlas.map.gates >= 25) -- the first island: one at each street that joins two wards
		local shut = {}
		for _, gate in Atlas.map.gates do
			if gate.leap then
				continue
			end
			for _, way in { { gate.a, gate.b }, { gate.b, gate.a } } do
				local from, to = way[1] + Vector3.new(0, 4, 0), way[2] + Vector3.new(0, 4, 0)
				local hit = workspace:Blockcast(CFrame.lookAt(from, to), Vector3.new(2, 3, 1), to - from, params)
				if hit and hit.Normal.Y < 0.7 and hit.Instance.Name ~= "Border" then -- a border is between the sides on purpose
					table.insert(shut, `{gate.id}: {hit.Instance:GetFullName()} at {hit.Position}`)
				end
			end
		end
		expect.equal(table.concat(shut, "; "), "")
	end)

	onBlock("GT-B02-A from the end of the arcade the way goes past the fire stair, not into its rail", function()
		local places = HomeWard.places
		local way = Wayfinder.to(Atlas.map, places.arrival, "DOWN") :: any
		local line = Wayfinder.trace(Atlas.map, way, places.arcadeWest + HIP, 60)
		for index = 2, #line do
			for share = 0, 1, 0.1 do
				local at = line[index - 1]:Lerp(line[index], share)
				if at.Z > -21 and at.Z < -11 then
					expect.truthy(at.X > -52.2)
				end
			end
		end
	end)

	onBlock("GT-W-G3 in the freight lift the way begins at the dock that is nearer", function()
		local upper, lower = Atlas.wardAt(lift.High + HIP), Atlas.wardAt(lift.Low + HIP)
		expect.truthy(upper and lower and upper ~= lower)
		local target = (Terminals.getPart("DISPATCH_GROUND") :: BasePart).Position
		local way = Wayfinder.to(Atlas.map, target, "DOWN") :: any
		local atTop = Wayfinder.step(Atlas.map, way, lift.High + HIP) :: any
		-- On the last studs of the ride the guide already speaks of the door on top, not of a stair far below.
		for _, short in { 2, 10, 40 } do
			local step = Wayfinder.step(Atlas.map, way, lift.High + HIP - Vector3.new(0, short, 0)) :: any
			expect.truthy(math.abs(step.point.Y - lift.High.Y) < 30)
			expect.near(step.left, atTop.left, 0.01)
		end
		local low = Wayfinder.step(Atlas.map, way, lift.Low + HIP + Vector3.new(0, 30, 0)) :: any
		expect.truthy(math.abs(low.point.Y - lift.Low.Y) < 60)
	end)

	-- Sizes of the area below the top bar, as in License_Test, and what a thumb needs there: jump, Grip, Back to safety.
	local SCREENS = {
		{ size = Vector2.new(568, 262), touch = true },
		{ size = Vector2.new(667, 317), touch = true },
		{ size = Vector2.new(844, 332), touch = true },
		{ size = Vector2.new(320, 510), touch = true },
		{ size = Vector2.new(390, 786), touch = true },
		{ size = Vector2.new(768, 966), touch = true },
		{ size = Vector2.new(1024, 710), touch = true },
		{ size = Vector2.new(800, 542), touch = false },
		{ size = Vector2.new(1366, 710), touch = false },
		{ size = Vector2.new(1920, 1022), touch = false },
	}
	local function meets(a: Rect, b: Rect): boolean
		return a.Min.X < b.Max.X and b.Min.X < a.Max.X and a.Min.Y < b.Max.Y and b.Min.Y < a.Max.Y
	end

	test("the card, the map, the gauge and the buttons of the thumb leave each other room", function()
		for _, screen in SCREENS do
			local size = screen.size
			local compact = ScreenFit.isCompact(size)
			local grip = ScreenFit.grip(size, screen.touch)
			local jump, fromRight, fromBottom = if compact then 70 else 120, if compact then 95 else 170, if compact then 20 else 90
			local areas: { [string]: Rect } = {}
			if screen.touch then
				areas.jump = Rect.new(size.X - fromRight, size.Y - fromBottom - jump, size.X - fromRight + jump, size.Y - fromBottom)
				areas.grip = Rect.new(size.X - fromRight - 35 - grip, size.Y - fromBottom - grip, size.X - fromRight - 35, size.Y - fromBottom)
				areas.safe = Rect.new(size.X - 152, size.Y - fromBottom - jump - 82, size.X - 12, size.Y - fromBottom - jump - 38)
			else
				areas.grip = Rect.new(size.X - 22 - grip, size.Y - 56 - grip, size.X - 22, size.Y - 56)
			end
			local map = ScreenFit.map(size, compact, if areas.safe then areas.safe.Min.Y else areas.grip.Min.Y - 24)
			local at, width = ScreenFit.card(size, compact, map)
			areas.map = Rect.new(map.Min, map.Max + Vector2.new(18, 0)) -- with its level strip
			areas.card = Rect.new(at.X, at.Y, at.X + width, at.Y + 58)
			if not compact then
				areas.gauge = Rect.new(size.X / 2 - ScreenFit.GAUGE.X / 2, ScreenFit.GAUGE_TOP, size.X / 2 + ScreenFit.GAUGE.X / 2, ScreenFit.GAUGE_TOP + ScreenFit.GAUGE.Y)
			end
			expect.near(map.Width, map.Height)
			for name, area in areas do
				if area.Min.X < 0 or area.Min.Y < 0 or area.Max.X > size.X or area.Max.Y > size.Y then
					error(`{name} leaves the screen {size}: {area}`)
				end
				for other, otherArea in areas do
					if name < other and meets(area, otherArea) then
						error(`{name} {area} covers {other} {otherArea} on {size}`)
					end
				end
			end
			if compact then
				local fit: any = { compact = true, portrait = size.Y > size.X, size = size, bar = nil, map = map }
				local message = ScreenFit.messageArea(fit, at.Y + 70)
				expect.truthy(message.Width >= 200)
				expect.truthy(message.Max.X <= size.X and not meets(message, map))
			end
		end
	end)

	test("the frames of the plates close, and stay inside them", function()
		for _, cut in { "SCALLOP", "SLANT" } :: { any } do
			expect.near(BrassKit.cutAt(cut, 8, 0), 8)
			expect.near(BrassKit.cutAt(cut, 8, 8), 0)
			for _, inset in { 0, 4 } do
				local points = BrassKit.outline(10, 20, 200, 60, cut, 8, inset)
				expect.equal(points[1], points[#points])
				expect.truthy(#points <= 100) -- the most a Path2D takes
				for _, point in points do
					expect.truthy(point.X >= 10 + inset - 0.01 and point.X <= 210 - inset + 0.01)
					expect.truthy(point.Y >= 20 + inset - 0.01 and point.Y <= 80 - inset + 0.01)
				end
			end
		end
	end)
end
