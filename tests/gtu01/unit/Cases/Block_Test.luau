--!strict
-- The founding block as a place to move in: its ways, its covered places and its nets. The rule the player learns is
-- "what is covered is safe, what is open obeys the gravity of the minute", so the tests hold the world to it.

return function(t: any)
	local CollectionService = game:GetService("CollectionService")
	local GravityConfig = require(game.ReplicatedStorage.GravityLab.GravityConfig)
	local ZoneRules = require(game.ReplicatedStorage.GravityLab.ZoneRules)
	local Strings = require(game.ReplicatedStorage.GravityTown.UptownStrings)
	local DeliveryConfig = require(game.ReplicatedStorage.GravityTown.DeliveryConfig)
	local Terminals = require(game.ReplicatedStorage.GravityTown.Terminals)
	local CameraWalls = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.CameraWalls)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local onBlock = t.part(Realm.FirstShift, "the founding block of the couriers")
	local play = workspace.UptownPlay

	local characters: { Instance } = {}
	for _, player in game.Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end

	local function zonesOf(filter: (BasePart) -> boolean): { ZoneRules.Zone }
		local zones = {}
		for _, part in CollectionService:GetTagged(GravityConfig.Tags.StableZone) do
			if part:IsA("BasePart") and part:IsDescendantOf(workspace) and filter(part) then
				table.insert(zones, { cframe = part.CFrame, size = part.Size })
			end
		end
		return zones
	end
	local everyZone = zonesOf(function()
		return true
	end)
	local newZones = zonesOf(function(part)
		return part:IsDescendantOf(play)
	end)

	-- The ground of the town, stud by stud: where an avatar fits, and where it is covered -------------------------------
	local X0, X1, Z0, Z1 = -88, 53, -44, 44
	local WIDTH = X1 - X0 + 1
	local BODY = Vector3.new(2.2, 4.6, 2.2)
	local overlap = OverlapParams.new()
	overlap.RespectCanCollide = true
	overlap.MaxParts = 1
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = characters
	local fits: { [number]: boolean }, covered: { [number]: boolean } = {}, {}
	local function cell(x: number, z: number): number
		return (z - Z0) * WIDTH + x - X0
	end
	for z = Z0, Z1 do
		for x = X0, X1 do
			fits[cell(x, z)] = #workspace:GetPartBoundsInBox(CFrame.new(x, 3.4, z), BODY, overlap) == 0
			covered[cell(x, z)] = ZoneRules.containsAny(everyZone, Vector3.new(x, 3.2, z))
		end
	end

	-- The length of the shortest way between two places, or nil.
	local function way(from: Vector2, to: Vector2, onlyCovered: boolean): number?
		local start, goal = cell(from.X, from.Y), cell(to.X, to.Y)
		local length = { [start] = 0 }
		local queue, head = { start }, 1
		while head <= #queue do
			local here = queue[head]
			head += 1
			local x, z = here % WIDTH + X0, here // WIDTH + Z0
			for dx = -1, 1 do
				for dz = -1, 1 do
					local nx, nz = x + dx, z + dz
					if (dx ~= 0 or dz ~= 0) and nx >= X0 and nx <= X1 and nz >= Z0 and nz <= Z1 then
						local there = cell(nx, nz)
						if fits[there] and (covered[there] or not onlyCovered) then
							local total = length[here] + (if dx ~= 0 and dz ~= 0 then 1.4142 else 1)
							if length[there] == nil or total < length[there] - 0.01 then
								length[there] = total
								table.insert(queue, there)
							end
						end
					end
				end
			end
		end
		return length[goal]
	end
	local SPAWN, TOWER, MARKET = Vector2.new(0, 4), Vector2.new(-72, -14), Vector2.new(-70, 31)

	test("the open way joins the counters, the square, the lane, the yard and the shaft walk", function()
		for name, place in {
			tower = TOWER, market = MARKET, counter = Vector2.new(-72, -8), launch = Vector2.new(-34, 0), lane = Vector2.new(-20, -37),
			hall = Vector2.new(-15, 31), garden = Vector2.new(-84, 2), shaftNorth = Vector2.new(40, -16), shaftSouth = Vector2.new(40, 16),
		} do
			local length = way(SPAWN, place, false)
			if length == nil or length > 130 then
				error(`{name}: {length}`)
			end
		end
	end)

	onBlock("a covered way joins every counter of the ground, so a level contract never depends on the phase", function()
		expect.truthy(way(SPAWN, TOWER, true))
		expect.truthy(way(SPAWN, MARKET, true))
		-- To the tower it is a real choice: longer than the street, not absurd. To the market it is the way through the great
		-- hall since GT-B01 (D-T1-01): hardly longer than the street.
		local street, roofs = way(SPAWN, TOWER, false) :: number, way(SPAWN, TOWER, true) :: number
		expect.truthy(roofs > street * 1.3 and roofs < street * 3)
		street, roofs = way(SPAWN, MARKET, false) :: number, way(SPAWN, MARKET, true) :: number
		expect.truthy(roofs >= street and roofs < street * 1.3)
	end)

	local function solidAbove(position: Vector3, height: number): boolean
		local params = RaycastParams.new()
		params.RespectCanCollide = true
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = characters
		return workspace:Raycast(position, Vector3.new(0, height, 0), params) ~= nil
	end

	onBlock("what is covered is safe: a solid roof stands over every stable place of the block", function()
		local places = 0
		for z = Z0, Z1 do
			for x = X0, X1 do
				local here = Vector3.new(x, 3.2, z)
				-- a stud inside the edge, because eaves and zones do not end on the same stud
				local inside = ZoneRules.containsAny(newZones, here) and covered[cell(x, z)]
				for _, step in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis } do
					inside = inside and ZoneRules.containsAny(everyZone, here + step)
				end
				if inside and fits[cell(x, z)] then
					places += 1
					if not solidAbove(here, 90) then -- the vault of the terminal is 80 studs up (GT-B01); before, no roof was higher than 14
						error(`no roof over {here}`)
					end
				end
			end
		end
		expect.truthy(places > 500)
	end)

	test("open sky is never called a shelter", function() -- the net over the square is gone since GT-B02: who rises there is brought back
		local open = 0
		for z = Z0, Z1 do
			for x = X0, X1 do
				local here = Vector3.new(x, 3.2, z)
				if fits[cell(x, z)] and x > -87 and not solidAbove(here, 100) then
					open += 1
					local inside = ZoneRules.containsAny(everyZone, here) -- a stud inside the edge, as above
					for _, step in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis } do
						inside = inside and ZoneRules.containsAny(everyZone, here + step * 1.5)
					end
					if inside then
						error(`called a shelter without a roof: {x}, {z}`)
					end
				end
			end
		end
		expect.truthy(open > 100)
	end)

	test("the block leaves the flight and the laboratory alone", function()
		for y = 2, 58, 4 do
			for _, spot in { Vector3.new(34, y, 0), Vector3.new(26, y, -8), Vector3.new(42, y, 8), Vector3.new(-34, y, 0), Vector3.new(-42, y, 7), Vector3.new(-26, y, -7), Vector3.new(0, y, -36) } do -- the yard at z 36 is the covered hall of the terminal since GT-B01
				expect.equal(ZoneRules.containsAny(newZones, spot), false)
			end
		end
		for _, part in play:GetChildren() do
			expect.equal(ZoneRules.outOfBounds(part.Position, GravityConfig.Bounds), nil)
		end
	end)

	onBlock("the new anchors stand in the open, where a rising courier needs them, and nothing hides them", function()
		local count = 0
		for _, anchor in play:GetChildren() do
			if CollectionService:HasTag(anchor, GravityConfig.Tags.Anchor) then
				count += 1
				local place = anchor.Position
				expect.equal(ZoneRules.containsAny(everyZone, place), false)
				local free = 0
				for step = 0, 7 do
					local side = Vector3.new(math.cos(step * math.pi / 4), 0, math.sin(step * math.pi / 4)) * 3.5
					local params = RaycastParams.new()
					params.FilterDescendantsInstances = characters
					local hit = workspace:Raycast(place + side - Vector3.new(0, 1, 0), Vector3.new(0, 1, 0) - side, params)
					free += if hit and hit.Instance == anchor then 1 else 0
				end
				expect.truthy(free >= 7)
			end
		end
		expect.equal(count, 6) -- four round the square, two over it on the Lamplighters' Walk (GT-B01 / T1.5)
	end)

	-- Somebody who works on an open square is made fast to a post at their back (MooringPost, tools/blender/landmarks_town.py,
	-- GT-M03 S01), and the post has to be there: a solid of its size, not further away than the line is long.
	local function isMoored(chest: Vector3): boolean
		for _, part in workspace:GetPartBoundsInRadius(chest, 2.6) do
			if part.Name == "BOX" and part.Anchored and (part.Size - Vector3.new(0.8, 3.4, 0.8)).Magnitude < 0.01 then
				return true
			end
		end
		return false
	end

	test("the people stand where gravity never lifts them, or are made fast", function()
		local count, moored = 0, 0
		for _, origin in CollectionService:GetTagged("UptownFolk") do
			if origin:IsDescendantOf(workspace) then
				count += 1
				local chest = origin.Position + Vector3.new(0, 3, 0)
				local safe = false
				for _, step in { Vector3.zero, Vector3.zAxis, -Vector3.zAxis, Vector3.xAxis, -Vector3.xAxis } do
					safe = safe or ZoneRules.containsAny(everyZone, chest + step)
				end
				if not safe then
					if not isMoored(chest) then
						error(`{origin.Parent and origin.Parent.Name} is in the open`)
					end
					moored += 1
				end
			end
		end
		expect.truthy(count >= 10)
		expect.truthy(moored <= 1) -- the agent of Station Square, and nobody else
	end)

	onBlock("the camera stays under the roof of the lookout", function()
		local boxes = CameraWalls.boxes()
		for _, direction in { Vector3.new(-0.5, 0.62, -0.62), Vector3.new(0.4, 0.8, -0.3), Vector3.new(0, 0.7, -1) } do
			local focus, offset = Vector3.new(-74, 64.6, -9.6), direction.Unit * 17
			local place = focus + offset.Unit * CameraWalls.distance(focus, offset, boxes)
			expect.truthy(place.Y < 70.5)
		end
		-- the piers never pull it into the player's hat: level with the eyes it goes right through the arches
		local level = Vector3.new(-0.6, 0.15, -1).Unit * 17
		expect.near(CameraWalls.distance(Vector3.new(-74, 64.6, -9.6), level, boxes), 17, 1e-4)
		-- and is free where there is nothing above
		local free = Vector3.new(-3, 5, 14)
		expect.near(CameraWalls.distance(Vector3.new(-74, 64.6, -9.6), free, boxes), free.Magnitude, 1e-4)
	end)

	test("every sign of the block has its text", function()
		local count = 0
		for _, sign in CollectionService:GetTagged("UptownSign") do
			if sign:IsDescendantOf(workspace) then
				count += 1
				expect.truthy(Strings.has(sign:GetAttribute("TextKey")))
			end
		end
		expect.truthy(count > 30)
	end)

	test("no two counters are ever in reach together", function()
		for id in DeliveryConfig.Terminals do
			for other in DeliveryConfig.Terminals do
				if id < other then
					local a, b = (Terminals.getPart(id) :: BasePart).Position, (Terminals.getPart(other) :: BasePart).Position
					expect.truthy((a - b).Magnitude > 2 * DeliveryConfig.Interaction.ServerRange)
				end
			end
		end
	end)
end
