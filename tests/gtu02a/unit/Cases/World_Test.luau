--!strict
-- The city as data: finding what is near, where a player may be, and the way to an address (GT-U02.A foundation).

return function(t: any)
	local CollectionService = game:GetService("CollectionService")
	local GravityLab = game.ReplicatedStorage.GravityLab
	local GravityTown = game.ReplicatedStorage.GravityTown
	local Atlas = require(GravityTown.Atlas)
	local CityMap = require(GravityTown.CityMap)
	local DeliveryConfig = require(GravityTown.DeliveryConfig)
	local GravityConfig = require(GravityLab.GravityConfig)
	local SpatialGrid = require(GravityLab.SpatialGrid)
	local Strings = require(GravityTown.UptownStrings)
	local Terminals = require(GravityTown.Terminals)
	local Wayfinder = require(GravityTown.Wayfinder)
	local WorldRegistry = require(GravityLab.WorldRegistry)
	local ZoneRules = require(GravityLab.ZoneRules)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onBlock = t.part(Realm.FirstShift, "the founding block of the couriers")
	WorldRegistry.start()
	Atlas.applyLimits()

	local function extentOf(zone: any): (Vector3, Vector3)
		return zone.cframe.Position, SpatialGrid.halfOf(zone.cframe, zone.size)
	end

	-- Where gravity's quick way puts somebody who stands at its start, or nil anywhere else.
	local function landingOf(step: any, at: Vector3, phase: string): Vector3?
		if step.leap and ((step.point - at) * Vector3.new(1, 0, 1)).Magnitude < 1.5 then
			for _, chart in Atlas.map.charts :: any do
				for _, shortcut in chart.shortcuts do
					if shortcut.phase == phase and (shortcut.a - step.point).Magnitude < 1 then
						return shortcut.b
					end
				end
			end
		end
		return nil
	end

	test("asking the columns finds exactly what asking every box finds", function()
		local random = Random.new(4)
		local boxes = {}
		for index = 1, 300 do
			boxes[index] = {
				cframe = CFrame.new(random:NextNumber(-900, 300), random:NextNumber(0, 500), random:NextNumber(-600, 500))
					* CFrame.Angles(0, random:NextNumber(0, 6), random:NextNumber(-0.4, 0.4)),
				size = Vector3.new(random:NextNumber(1, 160), random:NextNumber(1, 30), random:NextNumber(1, 60)),
			}
		end
		local grid = SpatialGrid.build(boxes, extentOf)
		local hits = 0
		for _ = 1, 3000 do
			local box = boxes[random:NextInteger(1, #boxes)]
			local half = box.size * 0.6
			local point = box.cframe * Vector3.new(random:NextNumber(-half.X, half.X), random:NextNumber(-half.Y, half.Y), random:NextNumber(-half.Z, half.Z))
			local near = ZoneRules.containsAny(SpatialGrid.at(grid, point), point)
			expect.equal(near, ZoneRules.containsAny(boxes, point))
			hits += if near then 1 else 0
		end
		expect.truthy(hits > 500 and hits < 3000)
	end)

	test("without volumes the limits are those of the lab; with them, their union and nothing between them", function()
		WorldRegistry.setLimits(nil)
		expect.equal(WorldRegistry.isOutside(Vector3.new(0, 5, 0)), false)
		expect.equal(WorldRegistry.isOutside(Vector3.new(GravityConfig.Bounds.HalfX + 1, 5, 0)), true)
		WorldRegistry.setLimits({
			{ cframe = CFrame.new(0, 0, 0), size = Vector3.new(20, 20, 20) },
			{ cframe = CFrame.new(500, 200, 0) * CFrame.Angles(0, math.rad(45), 0), size = Vector3.new(40, 20, 4) },
		})
		expect.equal(WorldRegistry.isOutside(Vector3.new(9, 9, 9)), false)
		expect.equal(WorldRegistry.isOutside(Vector3.new(250, 100, 0)), true) -- the open sky between two wards
		expect.equal(WorldRegistry.isOutside(Vector3.new(512, 200, -12)), false)
		expect.equal(WorldRegistry.isOutside(Vector3.new(512, 200, 12)), true) -- a turned volume counts by its own axes
		expect.equal(WorldRegistry.isOutside(Vector3.new(0 / 0, 0, 0)), true)
		Atlas.applyLimits()
	end)

	test("every counter, ring and checkpoint of the city is inside the limits, and the void below is not", function()
		for _, tag in { DeliveryConfig.TerminalTag, GravityConfig.Tags.Anchor, GravityConfig.Tags.Checkpoint } do
			for _, part in CollectionService:GetTagged(tag) do
				if part:IsDescendantOf(workspace) and WorldRegistry.isOutside(part.Position + Vector3.new(0, 2, 0)) then
					error(`{part:GetFullName()} is outside`)
				end
			end
		end
		for _, chart in Atlas.map.charts do
			for _, volume in chart.limits do
				local under = volume.cframe.Position - Vector3.new(0, volume.size.Y / 2 + 1, 0)
				local covered = false
				for _, other in Atlas.map.charts do
					covered = covered or ZoneRules.containsAny(other.limits, under)
				end
				expect.equal(WorldRegistry.isOutside(under), not covered)
			end
		end
	end)

	test("there is a way between every two counters in both phases, and following it gets there", function()
		local from = {}
		for id in DeliveryConfig.Terminals do
			local part = Terminals.getPart(id)
			expect.truthy(part)
			from[id] = (part :: BasePart).Position
		end
		for _, phase in { "DOWN", "UP" } do
			for targetId, target in from do
				local ways = { DOWN = Wayfinder.to(Atlas.map, target, "DOWN"), UP = Wayfinder.to(Atlas.map, target, "UP") } :: any
				for startId, start in from do
					if startId == targetId or DeliveryConfig.Terminals[startId].region ~= DeliveryConfig.Terminals[targetId].region then
						continue
					end
					local current = phase
					local way = ways[phase]
					local at, steps, arrived = start + Vector3.new(0, 3, 0), 0, false
					while steps < 1200 and not arrived do
						local step = Wayfinder.step(Atlas.map, way, at)
						if step == nil then
							error(`{phase}: no way from {startId} to {targetId} at {at}`)
						end
						local goal = (step :: any).ahead + Vector3.new(0, 3, 0)
						local gap = goal - at
						local there = ((step :: any).point + Vector3.new(0, 3, 0) - at).Magnitude < 4
						if (step :: any).wait and there then -- under cover, until gravity turns
							current = (step :: any).wait
							way = ways[current]
						elseif (step :: any).leap and there then -- gravity does the rest: go on where the quick way ends
							local edge = nil :: any
							for _, chart in Atlas.map.charts do
								for _, shortcut in chart.shortcuts do
									if shortcut.phase == current and (shortcut.a - (step :: any).point).Magnitude < 1 then
										edge = shortcut
									end
								end
							end
							at = edge.b + Vector3.new(0, 3, 0)
						elseif gap.Magnitude < 4 then
							at = goal
							arrived = (step :: any).final and (goal - target).Magnitude < 3.1
						else
							at += gap.Unit * 4
						end
						steps += 1
					end
					if not arrived then
						error(`{phase}: following the way from {startId} to {targetId} never arrives, stopped at {at}`)
					end
				end
				task.wait()
			end
		end
	end)

	test("nothing stands on the streets the guide leads along", function()
		local params = OverlapParams.new()
		params.RespectCanCollide = true
		local avatars = {}
		for _, player in game:GetService("Players"):GetPlayers() do
			table.insert(avatars, player.Character :: any)
		end
		for _, border in CollectionService:GetTagged("SideBorder") do -- in the way of the other side only (Crowd)
			table.insert(avatars, border)
		end
		params.FilterDescendantsInstances = avatars
		local blocked = {}
		for id, streets in Atlas.map.streets do -- with what joins them to gates and quick ways
			for index, street in streets do
				local a, b = Atlas.map.points[street.a], Atlas.map.points[street.b]
				local flat = (b - a) * Vector3.new(1, 0, 1)
				local steps = math.ceil(flat.Magnitude / 1.5)
				for step = 0, if flat.Magnitude > 0.5 then steps else -1 do
					local at = a:Lerp(b, step / steps) + Vector3.new(0, 3.6, 0)
					for _, part in workspace:GetPartBoundsInBox(CFrame.lookAt(at, at + flat), Vector3.new(1.9, 2.4, 0.9), params) do
						if part.Name ~= "FLOOR" and part.Name ~= "RAMP" then
							table.insert(blocked, `{id} at {at}: {part.Parent and part.Parent.Name}.{part.Name}`)
							break
						end
					end
				end
				if index % 20 == 0 then
					task.wait()
				end
			end
		end
		if #blocked > 0 then
			error(`{#blocked} places: {table.concat(blocked, "; ", 1, math.min(24, #blocked))}`)
		end
	end)

	test("whoever is on a street is led along it, not through the houses to the next one", function()
		local strayed, asked = {}, 0
		local params = OverlapParams.new()
		params.RespectCanCollide = true
		local function open(from: Vector3, to: Vector3): boolean -- crossing over to a street alongside is fine
			local line = CFrame.lookAt(from:Lerp(to, 0.5), to)
			for _, part in workspace:GetPartBoundsInBox(line + Vector3.new(0, 3.6, 0), Vector3.new(1.9, 2.4, (to - from).Magnitude), params) do
				if part.Name ~= "FLOOR" and part.Name ~= "RAMP" then
					return false
				end
			end
			return true
		end
		for address, terminal in DeliveryConfig.Terminals do
			local target = (Terminals.getPart(address) :: BasePart).Position
			for _, phase in { "UP", "DOWN" } do
				local way = Wayfinder.to(Atlas.map, target, phase) :: any
				for id, streets in Atlas.map.streets do
					local here = CityMap.regionOf(id)
					if here ~= terminal.region and here ~= "NEUTRAL" and terminal.region ~= "NEUTRAL" then
						continue -- nobody is ever led across the Divide
					end
					for _, street in streets do
						local a, b = Atlas.map.points[street.a], Atlas.map.points[street.b]
						local flat = (b - a) * Vector3.new(1, 0, 1)
						if (street.phase and street.phase ~= phase) or flat.Magnitude < 4 then
							continue
						end
						local aside = flat.Unit:Cross(Vector3.yAxis) * 2
						for step = 1, math.ceil(flat.Magnitude / 12) do
							local feet = a:Lerp(b, (step - 0.5) / math.ceil(flat.Magnitude / 12)) + (if step % 2 == 0 then aside else -aside)
							local next = Wayfinder.step(Atlas.map, way, feet + Vector3.new(0, 3, 0)) :: any
							asked += 1
							if ((next.ahead - feet) * Vector3.new(1, 0, 1)).Magnitude > 8 and open(feet, feet + flat.Unit * 0.1) and not open(feet, next.ahead) then
								table.insert(strayed, `{id} {phase} at {feet} to {address}: {next.ahead}`)
							end
						end
					end
				end
				task.wait()
			end
		end
		expect.truthy(asked > 1000)
		if #strayed > 0 then
			error(`{#strayed} of {asked}: {table.concat(strayed, "; ", 1, math.min(8, #strayed))}`)
		end
	end)

	-- On paper: a stud at a time towards the place the guide shows, on the floors that are really there.
	test("every delivery can be walked from door to door by following the guide, in both phases", function()
		local HIP, LEVEL = Vector3.new(0, 3, 0), Vector3.new(1, 0, 1)
		local params = RaycastParams.new()
		local people = {}
		for _, player in game.Players:GetPlayers() do
			table.insert(people, player.Character :: any)
		end
		params.FilterDescendantsInstances = people
		params.RespectCanCollide = true
		local lost, walked = {}, 0
		local function walk(name: string, from: Vector3, target: Vector3, phase: string)
			local way = Wayfinder.to(Atlas.map, target, phase) :: any
			local at, waited = from + HIP, false
			for _ = 1, 3600 do -- the island is higher since S06.1: from the roofs of the west to the harbour it is 2,700 studs on foot
				if ((at - target) * LEVEL).Magnitude < 2.4 and math.abs(at.Y - 3 - target.Y) < 3 then
					return
				end
				local step = Wayfinder.step(Atlas.map, way, at) :: any
				local landing = landingOf(step, at, phase)
				if landing then
					at = landing + HIP
					continue
				end
				if step.wait and not waited and ((step.point - at) * LEVEL).Magnitude < 1.5 then
					waited, phase = true, step.wait -- one turn of gravity is worth waiting for; a second one is not
					way = Wayfinder.to(Atlas.map, target, phase) :: any
					continue
				end
				local toward = (step.ahead - at) * LEVEL
				if toward.Magnitude < 0.05 then
					table.insert(lost, `{name} {phase} stands still at {at - HIP}`)
					return
				end
				at += toward.Unit * math.min(1, toward.Magnitude)
				walked += 1
				local floor = workspace:Raycast(at, Vector3.new(0, -9, 0), params)
				if floor == nil then
					table.insert(lost, `{name} {phase} has no floor at {at - HIP}`)
					return
				end
				at = Vector3.new(at.X, floor.Position.Y + 3, at.Z)
			end
			table.insert(lost, `{name} {phase} never arrives, it is at {at - HIP}`)
		end
		for id, template in DeliveryConfig.Templates do
			local from, to = (Terminals.getPart(template.origin) :: BasePart).Position, (Terminals.getPart(template.destination) :: BasePart).Position
			for _, phase in { "DOWN", "UP" } do
				if template.license then -- the first shift's own work also uses the open air of the block
					walk(id, from, to, phase)
				end
			end
			task.wait()
		end
		print(`[World_Test] walked {walked} studs on paper`)
		if #lost > 0 then
			error(table.concat(lost, "; "))
		end
	end)

	-- People stand beside the streets, not on them: to them and away from them, the guide must not lead into a wall.
	test("the guide leads to everybody one can talk to, and from there back to the street", function()
		local HIP, LEVEL = Vector3.new(0, 3, 0), Vector3.new(1, 0, 1)
		local avatars = {}
		for _, player in game.Players:GetPlayers() do
			table.insert(avatars, player.Character :: any)
		end
		local solid, floors = OverlapParams.new(), RaycastParams.new()
		solid.RespectCanCollide, floors.RespectCanCollide = true, true
		solid.FilterDescendantsInstances, floors.FilterDescendantsInstances = avatars, avatars
		local asked, bad = 0, {}
		-- Walks until `near` studs from `target` and returns where that is, or nil and what was in the way.
		local function walk(at: Vector3, target: Vector3, near: number, most: number): (Vector3?, string?)
			local way = Wayfinder.to(Atlas.map, target, "DOWN") :: any
			for _ = 1, most do
				if ((at - target) * LEVEL).Magnitude <= near and math.abs(at.Y - 3 - target.Y) < 3 then
					return at, nil
				end
				local step = Wayfinder.step(Atlas.map, way, at) :: any
				local landing = landingOf(step, at, "DOWN")
				if landing then
					at = landing + HIP
					continue
				end
				local toward = (step.ahead - at) * LEVEL
				if toward.Magnitude < 0.05 then
					return nil, `stands still at {at}`
				end
				at += toward.Unit * math.min(1, toward.Magnitude)
				local floor = workspace:Raycast(at, Vector3.new(0, -9, 0), floors)
				if floor == nil then
					return nil, `no floor at {at}`
				end
				at = Vector3.new(at.X, floor.Position.Y + 3, at.Z)
				for _, part in workspace:GetPartBoundsInBox(CFrame.new(at + Vector3.new(0, 0.7, 0)), Vector3.new(1, 2.4, 1), solid) do
					if part.Name ~= "FLOOR" and part.Name ~= "RAMP" and math.max(part.Size.X, part.Size.Z) > 3 then -- a post is walked round, a wall is not
						return nil, `{part:GetFullName()} at {at}`
					end
				end
			end
			return at, nil
		end
		for _, origin in CollectionService:GetTagged("UptownFolk") do
			local name, feet = (origin.Parent :: Instance).Name, (origin :: BasePart).Position
			local ward = Atlas.wardAt(feet + HIP)
			local hosts = false
			for _, terminal in DeliveryConfig.Terminals :: any do
				hosts = hosts or terminal.host == name
			end
			local speaks = Strings.has(`say.{string.lower(name)}.talk1`)
			if hosts or not speaks or not origin:IsDescendantOf(workspace) or ward == "CLOCKGATE" then
				continue -- behind a counter one is met at the counter; the founding block has no guide of its own to its people
			end
			for address in DeliveryConfig.Terminals do
				local counter = (Terminals.getPart(address) :: BasePart).Position
				if Atlas.wardAt(counter + Vector3.new(0, 1, 0)) == ward then
					asked += 1
					local there, wall = walk(counter + HIP, feet, 5.5, 600)
					if there then
						_, wall = walk(there, counter, 2.4, 40)
					end
					if wall then
						table.insert(bad, `{ward}: {address} and {name}: {wall}`)
					end
				end
			end
			task.wait()
		end
		expect.truthy(asked > 20)
		if #bad > 0 then
			error(`{#bad} of {asked}: {table.concat(bad, "; ", 1, math.min(10, #bad))}`)
		end
	end)

	test("whoever stands at a counter never sees the back of a wall", function()
		local CameraWalls = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.CameraWalls)
		local held, thick, bad = CameraWalls.boxes(), {}, {}
		for _, ward in (workspace :: any).UptownWards:GetChildren() do
			for _, part in ward.Solid:GetChildren() do
				local size = part.Size
				if (part.Name == "WALL" or part.Name == "HOUSE") and size.Y >= 7 and math.min(size.X, size.Z) >= 0.7 then
					table.insert(thick, { cframe = part.CFrame, half = size / 2 })
				end
			end
		end
		expect.truthy(#thick > 100)
		for id in DeliveryConfig.Terminals do
			local focus = (Terminals.getPart(id) :: BasePart).Position + Vector3.new(0, 4.2, 0)
			for turn = 0, 15 do
				local offset = CFrame.Angles(0, turn * math.pi / 8, 0):VectorToWorldSpace(Vector3.new(0, 0.2, 1)).Unit * 16
				local place, wall = CameraWalls.distance(focus, offset, held), CameraWalls.distance(focus, offset, thick)
				if place > wall + 0.01 then
					table.insert(bad, string.format("%s at %d degrees: camera %.1f away, wall in front of %.1f", id, turn * 22.5, place, wall))
				end
			end
			task.wait()
		end
		if #bad > 0 then
			error(`{#bad}: {table.concat(bad, "; ", 1, math.min(12, #bad))}`)
		end
	end)

	test("going down a stair, the camera never ends up under it", function()
		local CameraWalls = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.CameraWalls)
		local city, under, ramps, bad, held = CameraWalls.city(CameraWalls.boxes()), {}, {}, {}, 0
		for _, ward in (workspace :: any).UptownWards:GetChildren() do
			for _, part in ward.Solid:GetChildren() do
				if part.Name == "RAMP" or part.Name == "FLOOR" then
					table.insert(under, { cframe = part.CFrame, half = part.Size / 2 })
					if part.Name == "RAMP" then
						table.insert(ramps, part)
					end
				end
			end
		end
		expect.truthy(#ramps > 40)
		for index, part in ramps do
			local up = part.CFrame.UpVector
			local uphill = -(up * Vector3.new(1, 0, 1)).Unit
			for _, pitch in { 0.1, 0.25 } do -- the camera follows from behind, a little above the head
				local focus = part.Position + up * part.Size.Y / 2 + Vector3.new(0, 4.6, 0)
				local offset = (uphill + Vector3.new(0, pitch, 0)).Unit * 16
				local place, floor = CameraWalls.distance(focus, offset, CameraWalls.around(city, focus, 16)), CameraWalls.distance(focus, offset, under)
				held += if floor < 16 then 1 else 0
				if place > floor + 0.01 then
					table.insert(bad, `{part:GetFullName()} at {part.Position}: camera {place} away, the stair is at {floor}`)
				end
			end
			if index % 20 == 0 then
				task.wait()
			end
		end
		expect.truthy(held > #ramps / 2)
		if #bad > 0 then
			error(`{#bad} of {#ramps * 2}: {table.concat(bad, "; ", 1, math.min(8, #bad))}`)
		end
	end)

	test("the camera asks only the boxes around the avatar, and they say what all of them say", function()
		local CameraWalls = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.CameraWalls)
		local boxes = CameraWalls.boxes()
		local city, most = CameraWalls.city(boxes), 0
		local random = Random.new(7)
		for id in DeliveryConfig.Terminals do
			local focus = (Terminals.getPart(id) :: BasePart).Position + Vector3.new(0, 4.6, 0)
			for _ = 1, 12 do
				local offset = random:NextUnitVector() * 16
				local near = CameraWalls.around(city, focus, 16)
				most = math.max(most, #near)
				expect.near(CameraWalls.distance(focus, offset, near), CameraWalls.distance(focus, offset, boxes), 1e-6)
			end
			task.wait()
		end
		expect.equal(CameraWalls.around(city, Vector3.zero, 60), boxes)
		print(`[World_Test] the camera asks {most} of {#boxes} boxes at most`)
		expect.truthy(most < #boxes / 3)
	end)

	onBlock("the marker offers gravity's quick way only in the phase that carries", function()
		local garden, dock = Vector3.new(-135, 3, -33), Vector3.new(-149.5, 63, -33) -- the cable shaft of Windlass Court
		local function first(from: Vector3, to: Vector3, phase: string): any
			return Wayfinder.step(Atlas.map, Wayfinder.to(Atlas.map, to, phase) :: any, from)
		end
		expect.equal(first(garden, dock, "UP").leap, "UP")
		expect.equal(first(garden, dock, "DOWN").leap, nil)
		expect.equal(first(dock, garden, "DOWN").leap, "DOWN")
		expect.equal(first(dock, garden, "UP").leap, nil)
	end)

	test("the ward somebody is in follows the ground, and the map tells the truth about what is open", function()
		expect.equal(Atlas.wardAt(Vector3.new(0, 3, 0)), "CLOCKGATE")
		expect.equal(Atlas.wardAt(Vector3.new(-1, 63, 6)), "CLOCKGATE")
		expect.equal(Atlas.wardAt(Vector3.new(0, 3000, 0)), nil)
		local open = CityMap.countOpen()
		local charts = 0
		for id in Atlas.map.charts do
			charts += 1
			expect.equal(CityMap.isOpen(id), true)
		end
		expect.equal(open, charts)
		local _, uptown = CityMap.countOpen("UPTOWN")
		expect.equal(uptown, 17)
		local _, downtown = CityMap.countOpen("DOWNTOWN")
		expect.equal(downtown, if Realm.Downtown then 12 else 0)
	end)

	test("the guide asks little of a frame", function()
		local target = (Terminals.getPart("DISPATCH_GROUND") :: BasePart).Position
		local began = os.clock()
		for _ = 1, 20 do
			Wayfinder.to(Atlas.map, target, "DOWN")
		end
		local plan = (os.clock() - began) / 20
		local way = Wayfinder.to(Atlas.map, target, "DOWN") :: any
		began = os.clock()
		for _ = 1, 200 do
			Wayfinder.step(Atlas.map, way, Vector3.new(-300, 100, -80))
		end
		local step = (os.clock() - began) / 200
		print(string.format("[World_Test] plan %.2f ms, step %.3f ms, %d points", plan * 1000, step * 1000, #Atlas.map.points))
		expect.truthy(plan < 0.012 and step < 0.002)
	end)
end
