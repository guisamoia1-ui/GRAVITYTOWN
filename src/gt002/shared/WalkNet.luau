--!strict
-- WalkNet: the net of ways that the townspeople walk along (built by tools/art/Walks.cs). Pure: points, the links between
-- them, and for every open point the way to the nearest cover. Nobody searches a path while the game runs hot: the way to
-- shelter is worked out once, and a stroll is a short search over a few dozen points.

export type Net = {
	at: { Vector3 },
	covered: { boolean },
	ward: { string },
	near: { { number } }, -- the points one can walk to from each point
	shelter: { number }, -- the next point on the way to cover; 0 when there is none
	shelterStuds: { number }, -- how far cover is; 0 under it
	doors: { [string]: number }, -- the point beside a gate, until its other side is known
	cells: { [Vector3]: { number } },
}

local CELL = 48
local WalkNet = {}

function WalkNet.new(): Net
	return { at = {}, covered = {}, ward = {}, near = {}, shelter = {}, shelterStuds = {}, doors = {}, cells = {} }
end

local function cellOf(position: Vector3): Vector3
	return Vector3.new(position.X // CELL, position.Y // CELL, position.Z // CELL)
end

-- Adds the ways of a ward. Two wards join where both name the same gate.
function WalkNet.add(net: Net, wardId: string, text: string)
	local first = #net.at
	local points, links = string.match(text, "^(.*)|(.*)$")
	assert(points and links, `the ways of {wardId} cannot be read`)
	for x, y, z, kind, door in string.gmatch(points, "(-?%d+),(-?%d+),(-?%d+)([co])([%w_]*);") do
		local position = Vector3.new(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number) / 10
		table.insert(net.at, position)
		local index = #net.at
		net.covered[index], net.ward[index], net.near[index] = kind == "c", wardId, {}
		net.shelter[index], net.shelterStuds[index] = 0, if kind == "c" then 0 else math.huge
		local cell = cellOf(position)
		local list = net.cells[cell]
		if list then
			table.insert(list, index)
		else
			net.cells[cell] = { index }
		end
		if door ~= "" then
			local other = net.doors[door]
			if other then
				table.insert(net.near[other], index)
				table.insert(net.near[index], other)
				net.doors[door] = nil
			else
				net.doors[door] = index
			end
		end
	end
	for a, b in string.gmatch(links, "(%d+)-(%d+);") do
		local from, to = first + (tonumber(a) :: number), first + (tonumber(b) :: number)
		table.insert(net.near[from], to)
		table.insert(net.near[to], from)
	end
	-- from every cover outwards, the nearest first
	local queue = {}
	for index = first + 1, #net.at do
		if net.covered[index] then
			table.insert(queue, index)
		end
	end
	local head = 1
	while head <= #queue do
		local here = queue[head]
		head += 1
		for _, there in net.near[here] do
			local studs = net.shelterStuds[here] + (net.at[here] - net.at[there]).Magnitude
			if studs < net.shelterStuds[there] - 0.01 then
				net.shelterStuds[there], net.shelter[there] = studs, here
				table.insert(queue, there)
			end
		end
	end
end

-- The points within `studs` of a place.
function WalkNet.around(net: Net, position: Vector3, studs: number): { number }
	local found = {}
	local low, high = cellOf(position - Vector3.one * studs), cellOf(position + Vector3.one * studs)
	for x = low.X, high.X do
		for y = low.Y, high.Y do
			for z = low.Z, high.Z do
				for _, index in net.cells[Vector3.new(x, y, z)] or {} do
					if (net.at[index] - position).Magnitude <= studs then
						table.insert(found, index)
					end
				end
			end
		end
	end
	return found
end

-- The way from one point to cover, the first point left out; empty when one stands under it.
function WalkNet.toShelter(net: Net, from: number): { number }
	local way, here = {}, from
	while not net.covered[here] and net.shelter[here] ~= 0 and #way < 60 do
		here = net.shelter[here]
		table.insert(way, here)
	end
	return way
end

-- A stroll: out to a point `studs` or more away and there along the shortest ways, the first point left out. `dice` gives
-- 0 to 1. Only under cover when `dry`; otherwise rather out to the open places. Open points farther than `reach` from cover
-- are left alone. Nil when there is none.
local OPEN_AIR = 22 -- studs that a place under the sky is worth, while gravity points down
function WalkNet.stroll(net: Net, from: number, studs: number, dry: boolean, reach: number, dice: () -> number): { number }?
	local cameFrom, far = { [from] = 0 }, { [from] = 0 }
	local queue, head, steps = { from }, 1, 0
	local ends = {}
	local heading = Vector3.new(dice() - 0.5, 0, dice() - 0.5)
	while head <= #queue and steps < 260 do
		local here = queue[head]
		head += 1
		steps += 1
		if far[here] >= studs then
			table.insert(ends, here)
			if #ends >= 24 then
				break
			end
		else
			for _, there in net.near[here] do
				if cameFrom[there] == nil and (net.covered[there] or not dry and net.shelterStuds[there] <= reach) then
					cameFrom[there] = here
					far[there] = far[here] + (net.at[there] - net.at[here]).Magnitude
					table.insert(queue, there)
				end
			end
		end
	end
	if #ends == 0 then -- a short street: to its end
		if #queue < 3 then
			return nil
		end
		ends = { queue[#queue] }
	end
	local goal, best = ends[1], -math.huge
	for _, index in ends do
		local fit = heading:Dot(net.at[index] - net.at[from]) + dice() * 8 + (if dry or net.covered[index] then 0 else OPEN_AIR)
		if fit > best then
			goal, best = index, fit
		end
	end
	local way, here = {}, goal
	while here ~= from do
		table.insert(way, 1, here)
		here = cameFrom[here]
	end
	return way
end

-- Round a place that is left free: where the walk from `from` to `goal` ends (at its edge, if the goal lies inside) and
-- which point to head for now. Only flat distances count.
function WalkNet.skirt(from: Vector3, goal: Vector3, centre: Vector3, radius: number): (Vector3, Vector3)
	local flat = Vector3.new(1, 0, 1)
	local here, there = (from - centre) * flat, (goal - centre) * flat
	local out = if here.Magnitude > 0.05 then here.Unit else Vector3.xAxis
	if there.Magnitude < radius then
		there = (if there.Magnitude > 0.05 then there.Unit else out) * radius
		goal = Vector3.new(centre.X + there.X, goal.Y, centre.Z + there.Z)
	end
	if here.Magnitude < radius - 0.5 then -- inside: out of it first
		return goal, centre + out * (radius + 2)
	end
	local way = there - here
	local nearest = if way.Magnitude > 0.05 then here + way * math.clamp(-here:Dot(way) / way:Dot(way), 0, 1) else here
	if nearest.Magnitude >= radius - 0.25 then
		return goal, goal
	end
	local turn = math.atan2(out.X * there.Z - out.Z * there.X, out:Dot(there)) -- to the goal, the shorter way round
	local angle = (if turn < 0 then -1 else 1) * math.min(math.abs(turn), math.acos(math.min(radius / here.Magnitude, 1)) + 0.3)
	local side = Vector3.new(out.X * math.cos(angle) - out.Z * math.sin(angle), 0, out.X * math.sin(angle) + out.Z * math.cos(angle))
	return goal, centre + side * (radius + 0.6)
end

return WalkNet
