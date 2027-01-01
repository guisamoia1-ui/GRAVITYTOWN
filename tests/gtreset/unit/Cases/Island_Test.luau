--!strict
-- GT-M03-S06.1: the plan of the living capital against the contract of the creators (references/.../spatial-contract.json): the 21
-- squares where they were drawn, all 29 streets between them, and every square on one net. Written by hand from the contract, so
-- that a plan that drifts is seen here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CityStreets = require(GravityTown:WaitForChild("CityStreets")) :: any
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local WardAtlas = require(GravityTown:WaitForChild("WardAtlas")) :: any

local ACROSS, HIGH = 20, 8 -- studs a square may have moved from the contract

-- x, height of the floor, z
local CONTRACT: { [string]: Vector3 } = {
	ARRIVAL = Vector3.new(0, 120, 0), ORBIT = Vector3.new(0, 150, -296), ARCH = Vector3.new(-238, 182, -304), INST = Vector3.new(440, 190, -357),
	GLASS = Vector3.new(-540, 230, -330), MEADOW = Vector3.new(-404, 222, -452), MILL = Vector3.new(-222, 145, -128), TANNER = Vector3.new(-392, 198, -190),
	LAKE = Vector3.new(-394, 260, -610), PALACE = Vector3.new(-252, 400, -930), CHIMNEY = Vector3.new(-548, 312, -716), ROOFLINE = Vector3.new(-372, 350, -812),
	BOND = Vector3.new(248, 166, -292), OBS = Vector3.new(396, 304, -872), CROSSING = Vector3.new(92, 318, -1030), TRAM = Vector3.new(240, 146, -122),
	PIER = Vector3.new(286, 290, -990), RIGGERS = Vector3.new(404, 174, -206), KITE = Vector3.new(-604, 268, -510), RUIN = Vector3.new(592, 188, -330),
	ARENA = Vector3.new(446, 224, -742),
}
local PROTECTED = { "ARRIVAL", "ORBIT", "INST", "BOND", "TRAM", "RUIN", "ARENA" } -- these have not moved at all

local STREETS = {
	{ "ARRIVAL", "ORBIT" }, { "ARRIVAL", "MILL" }, { "ARRIVAL", "TRAM" }, { "ORBIT", "ARCH" }, { "BOND", "INST" }, { "ARCH", "GLASS" }, { "GLASS", "MEADOW" },
	{ "INST", "RUIN" }, { "ORBIT", "MILL" }, { "MILL", "TANNER" }, { "TANNER", "ARCH" }, { "TANNER", "GLASS" }, { "ARCH", "MEADOW" }, { "GLASS", "KITE" },
	{ "KITE", "CHIMNEY" }, { "MEADOW", "LAKE" }, { "LAKE", "CHIMNEY" }, { "CHIMNEY", "ROOFLINE" }, { "LAKE", "ROOFLINE" }, { "ROOFLINE", "PALACE" },
	{ "CHIMNEY", "PALACE" }, { "ORBIT", "BOND" }, { "BOND", "TRAM" }, { "TRAM", "RIGGERS" }, { "RIGGERS", "INST" }, { "INST", "OBS" }, { "ARENA", "OBS" },
	{ "OBS", "PIER" }, { "PIER", "CROSSING" },
}

return function(t: any)
	local test, expect = t.test, t.expect
	local places: { [string]: any } = {}
	for _, place in ExplorationRules.Places :: any do
		places[place.id] = place
	end

	test("the 21 squares are where the contract has them", function()
		expect.equal(#ExplorationRules.Places, 21)
		for id, wanted in CONTRACT do
			local offset = places[id].at - wanted
			if math.abs(offset.X) > ACROSS or math.abs(offset.Z) > ACROSS or math.abs(offset.Y) > HIGH then
				error(`{id} is {offset} away from the contract`)
			end
		end
		for _, id in PROTECTED do
			expect.near((places[id].at - CONTRACT[id]).Magnitude, 0, 0.01)
		end
	end)

	test("the capital climbs: each of the two high ends stands far over the great square", function()
		expect.truthy(places.PALACE.at.Y - places.ORBIT.at.Y > 230)
		expect.truthy(places.OBS.at.Y - places.ORBIT.at.Y > 140)
		for _, way in { { "MILL", "TANNER", "GLASS", "KITE", "CHIMNEY", "ROOFLINE", "PALACE" }, { "TRAM", "RIGGERS", "INST", "ARENA", "OBS" } } do
			for index = 2, #way do
				expect.truthy(places[way[index]].at.Y > places[way[index - 1]].at.Y)
			end
		end
	end)

	test("every square has streets of the map on its own floor, and all 29 streets leave from both their ends", function()
		-- kind, y, rise, x, z, half width, half depth, turn: is there paving beside this point, at about its height?
		local flat: { number } = {}
		for id, list in CityStreets do
			if id ~= "GROUND" then
				table.move(list, 1, #list, #flat + 1, flat)
			end
		end
		local function paved(at: Vector3, high: number): boolean
			for index = 1, #flat, 8 do
				local y, rise, wide = flat[index + 1], flat[index + 2], math.max(flat[index + 5], flat[index + 6])
				if math.abs(y - at.Y) <= high + math.abs(rise) and Vector3.new(flat[index + 3] - at.X, 0, flat[index + 4] - at.Z).Magnitude <= wide + 6 then
					return true
				end
			end
			return false
		end
		expect.equal(#STREETS, 29)
		for id, place in places do
			if not paved(place.at, 2) then
				error(`{id} has no floor on the map`)
			end
		end
		for _, street in STREETS do
			for side = 1, 2 do
				local from, to = places[street[side]], places[street[3 - side]]
				local way = ((to.at - from.at) * Vector3.new(1, 0, 1)).Unit
				if not paved(from.at + way * from.radius * 0.7, 3) then
					error(`{street[1]}-{street[2]} begins on nothing at {street[side]}`)
				end
			end
		end
	end)

	test("one comes from every square to every other on foot", function()
		local first, net = {}, {}
		for _, street in STREETS do
			for side = 1, 2 do
				net[street[side]] = net[street[side]] or {}
				table.insert(net[street[side]], street[3 - side])
			end
		end
		local open = { "ARRIVAL" }
		first.ARRIVAL = true
		while #open > 0 do
			for _, id in net[table.remove(open) :: string] do
				if not first[id] then
					first[id] = true
					table.insert(open, id)
				end
			end
		end
		for id in CONTRACT do
			expect.equal(first[id], true)
		end
	end)

	test("the 17 quarters hang together by their gates, in both directions", function()
		local count, beside = 0, {}
		for id, ward in WardAtlas do
			if type(ward) == "table" and ward.gates then
				count += 1
				beside[id] = beside[id] or {}
				for _, gate in ward.gates do
					beside[gate.from] = beside[gate.from] or {}
					beside[gate.to] = beside[gate.to] or {}
					beside[gate.from][gate.to], beside[gate.to][gate.from] = true, true
				end
			end
		end
		expect.equal(count, 17)
		local reached, open = { WHITE_STAIRS = true }, { "WHITE_STAIRS" }
		while #open > 0 do
			for id in beside[table.remove(open) :: string] do
				if not reached[id] then
					reached[id] = true
					table.insert(open, id)
				end
			end
		end
		for id in beside do
			if not reached[id] then
				error(`{id} has no gate that leads to it`)
			end
		end
	end)
end
