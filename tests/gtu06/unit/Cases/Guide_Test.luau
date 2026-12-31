--!strict
-- K4: what a whole journey found out about the guide. Whoever goes to Roof 7 over the roofs waits for gravity once and is
-- never sent down to the square and up again; whoever is out on the street when it turns is led along the street, not
-- through a house.

return function(t: any)
	local GravityTown = game:GetService("ReplicatedStorage").GravityTown
	local Atlas = require(GravityTown.Atlas)
	local HomeWard = require(GravityTown.HomeWard)
	local Terminals = require(GravityTown.Terminals)
	local Wayfinder = require(GravityTown.Wayfinder)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onBlock = t.part(Realm.FirstShift, "the founding block of the couriers")
	local HIP = Vector3.new(0, 3, 0)
	local places = HomeWard.places
	local body = OverlapParams.new()
	body.RespectCanCollide = true
	for _, player in game:GetService("Players"):GetPlayers() do
		body:AddToFilter(player.Character or {})
	end

	-- The corners of the way from here, as long as this phase lasts, and the last step of it.
	local function follow(target: Vector3, phase: string, from: Vector3): ({ Vector3 }, any)
		local way, at = Wayfinder.to(Atlas.map, target, phase) :: any, from
		local corners, step = {}, nil :: any
		for _ = 1, 80 do
			step = Wayfinder.step(Atlas.map, way, at)
			if step == nil or step.final or step.wait or step.leap then
				break
			end
			table.insert(corners, step.point)
			at = step.point + HIP
		end
		return corners, step
	end

	onBlock("over the roofs to Roof 7 gravity is waited for once, up there", function()
		local roof7 = (Terminals.getPart("ROOF7_UPPER") :: BasePart).Position
		local corners, step = follow(roof7, "UP", Vector3.new(-246, 91, -55) + HIP)
		for _, corner in corners do
			expect.truthy(corner.Y > 55)
		end
		expect.equal(step.wait, "DOWN")
		expect.truthy((step.point - places.upper).Magnitude < 1)
	end)

	onBlock("who is out on the street when it turns is led along it to the next roof, or to a pad that lifts them on", function()
		local roofs = { places.dispatch, places.mara, places.clock, places.garden, places.marketFront, places.shelter, places.awning, places.mouth, places.mouthWest, places.porch, places.arcadeWest }
		for _, target in { Vector3.new(-246, 91, -55), Vector3.new(90, 0, -21), Vector3.new(-160, -16, 73) } do
			local way = Wayfinder.to(Atlas.map, target, "UP") :: any
			for _, from in { places.street, places.launch, places.corner, places.square, Vector3.new(-44, 0, -4), Vector3.new(-44, 0, 3), Vector3.new(-22, 0, 0) } do
				local at, least = from + HIP, math.huge
				local arrived = false
				for _ = 1, 400 do
					local step = Wayfinder.step(Atlas.map, way, at) :: any
					expect.truthy(step)
					expect.truthy(step.left < least + 1) -- the marker never runs away
					least = math.min(least, step.left)
					for _, part in workspace:GetPartBoundsInBox(CFrame.new(at + Vector3.new(0, 0.6, 0)), Vector3.new(1, 2, 1), body) do
						error(`from {from} the marker leads through {part:GetFullName()} at {at}`)
					end
					for _, roof in roofs do
						arrived = arrived or ((at - HIP - roof) * Vector3.new(1, 0, 1)).Magnitude < 2
					end
					arrived = arrived or (step.leap == "UP" and (step.point + HIP - at).Magnitude < 2)
					if arrived then
						break
					end
					at += (step.ahead + HIP - at).Unit * 0.5
				end
				expect.truthy(arrived)
			end
		end
	end)

	onBlock("nobody under a roof is sent into the open while gravity points up", function()
		for _, target in { Vector3.new(-246, 91, -55), Vector3.new(-160, -16, 73), (Terminals.getPart("ROOF7_UPPER") :: BasePart).Position } do
			for _, from in { places.dispatch, places.shelter, places.clock, places.passage, places.arcadeIn, places.garden, places.market } do
				local corners = follow(target, "UP", from + HIP)
				for _, corner in corners do
					for _, open in { places.street, places.launch, places.corner, places.square, places.deck } do
						expect.truthy((corner - open).Magnitude > 1)
					end
				end
			end
		end
	end)
end
