--!strict
-- Wayfinder: which ward a point is in, and the way from anywhere to an address. Pure.
--
-- The streets of every ward come from the build (WardAtlas): points that the checker walked under cover, so the way it
-- gives works in both phases. A ward adds gates to its neighbours, and quick ways that only one phase of gravity makes.
-- Nothing here names a ward: a new plan is on the map as soon as it is built.

export type Volume = { cframe: CFrame, size: Vector3 }
export type Gate = { id: string, from: string, to: string, a: Vector3, b: Vector3, license: string? }
export type Shortcut = { phase: string, a: Vector3, b: Vector3 }
export type Chart = { limits: { Volume }, gates: { Gate }, shortcuts: { Shortcut }, nodes: { Vector3 }, edges: { number }, phases: { string }? }

type Edge = { from: number, to: number, cost: number, phase: string?, leap: boolean }
type Stretch = { a: number, b: number, phase: string? }
export type Map = {
	charts: { [string]: Chart },
	points: { Vector3 },
	wards: { string }, -- of each point
	byWard: { [string]: { number } },
	incoming: { { Edge } },
	streets: { [string]: { Stretch } }, -- what can be walked, both directions, by ward
	gates: { Gate },
}
-- For every point: how far the target is and which edge leads there.
export type Way = { target: Vector3, phase: string, last: number, left: { number }, by: { Edge? } }
export type Step = {
	point: Vector3, -- where to go now
	left: number, -- studs to the target along the way
	leap: string?, -- the phase that carries the courier from `point` on
	wait: string?, -- the way goes on from `point` only in this phase: wait there, under cover
	final: boolean, -- `point` is the target
}

local STOREY = 3 -- one stud up or down counts as much as this many along the floor, when looking for the nearest point
local LEAP_COST = 0.45 -- of a quick way, against walking the same distance
local WAIT_COST = 400 -- of a stretch that only the other phase makes: walk round it if that is shorter than half a minute
local ARRIVED = 9 -- studs from a point where the next one is shown
local FLATTEN = Vector3.new(1, STOREY, 1)
local SAME_STREET = 5 -- studs: streets this much farther than the closest one still count as the place where one stands
local FEET = Vector3.new(0, 3, 0) -- from the floor to the centre of an avatar
local SAME_POINT = 0.5

local Wayfinder = {}

local function holds(volume: Volume, point: Vector3): boolean
	local room = volume.size / 2 - volume.cframe:PointToObjectSpace(point):Abs()
	return math.min(room.X, room.Y, room.Z) > 0
end

local function far(a: Vector3, b: Vector3): number
	local gap = a - b
	return (gap * FLATTEN).Magnitude
end

-- The point closest to `point` in the given wards, or in the whole city when they are none or have no streets.
local function nearest(map: Map, wardIds: { string }, point: Vector3): number?
	local best: number?, bestGap = nil, math.huge
	local function try(index: number)
		local gap = far(map.points[index], point)
		if gap < bestGap then
			best, bestGap = index, gap
		end
	end
	for _, wardId in wardIds do
		for _, index in map.byWard[wardId] do
			try(index)
		end
	end
	if best == nil then
		for index in map.points do
			try(index)
		end
	end
	return best
end

function Wayfinder.new(charts: { [string]: Chart }): Map
	local map: Map = { charts = charts, points = {}, wards = {}, byWard = {}, incoming = {}, streets = {}, gates = {} }
	local function add(wardId: string, point: Vector3): number
		for _, index in map.byWard[wardId] do -- quick ways may start where another one ends
			if (map.points[index] - point).Magnitude < SAME_POINT then
				return index
			end
		end
		local index = #map.points + 1
		map.points[index], map.wards[index], map.incoming[index] = point, wardId, {}
		table.insert(map.byWard[wardId], index)
		return index
	end
	local function link(from: number, to: number, phase: string?, leap: boolean)
		local cost = (map.points[from] - map.points[to]).Magnitude * (if leap then LEAP_COST else 1)
		table.insert(map.incoming[to], { from = from, to = to, cost = cost, phase = phase, leap = leap })
	end
	local function both(a: number?, b: number?, phase: string?)
		if a and b and a ~= b then
			link(a, b, phase, false)
			link(b, a, phase, false)
			table.insert(map.streets[map.wards[a]], { a = a, b = b, phase = phase })
			if map.wards[b] ~= map.wards[a] then
				table.insert(map.streets[map.wards[b]], { a = a, b = b, phase = phase })
			end
		end
	end
	local ids = {}
	for id in charts do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, id in ids do
		local chart = charts[id]
		map.byWard[id], map.streets[id] = {}, {}
		local indexes = {}
		for _, point in chart.nodes do
			table.insert(indexes, add(id, point))
		end
		for i = 1, #chart.edges, 2 do
			local phase = if chart.phases and chart.phases[(i + 1) // 2] ~= "" then chart.phases[(i + 1) // 2] else nil
			both(indexes[chart.edges[i]], indexes[chart.edges[i + 1]], phase)
		end
	end
	local seen: { [string]: boolean } = {}
	for _, id in ids do
		for _, gate in charts[id].gates do
			if seen[gate.id] or charts[gate.from] == nil or charts[gate.to] == nil then
				continue -- both neighbours may describe the same gate, and one of them may not exist yet
			end
			seen[gate.id] = true
			table.insert(map.gates, gate)
			local inside, outside = nearest(map, { gate.from }, gate.a), nearest(map, { gate.to }, gate.b)
			local a, b = add(gate.from, gate.a), add(gate.to, gate.b)
			both(a, inside)
			both(b, outside)
			both(a, b)
		end
	end
	for _, id in ids do
		for _, shortcut in charts[id].shortcuts do
			local wardA, wardB = Wayfinder.wardAt(map, shortcut.a) or id, Wayfinder.wardAt(map, shortcut.b) or id
			local from, to = nearest(map, { wardA }, shortcut.a), nearest(map, { wardB }, shortcut.b)
			local a, b = add(wardA, shortcut.a), add(wardB, shortcut.b)
			both(a, from)
			both(b, to)
			link(a, b, shortcut.phase, true)
		end
	end
	return map
end

-- The ward a point is in, or nil outside of all. Where limits overlap, the smallest one is the most precise.
function Wayfinder.wardAt(map: Map, point: Vector3): string?
	local best: string?, least = nil, math.huge
	for id, chart in map.charts do
		for _, volume in chart.limits do
			local room = volume.size.X * volume.size.Y * volume.size.Z
			if (room < least or (room == least and best and id < best)) and holds(volume, point) then
				best, least = id, room
			end
		end
	end
	return best
end

-- Every ward whose limits hold the point: a street next to it may belong to any of them.
local function wardsAt(map: Map, point: Vector3): { string }
	local found = {}
	for id, chart in map.charts do
		for _, volume in chart.limits do
			if holds(volume, point) then
				table.insert(found, id)
				break
			end
		end
	end
	return found
end

-- The ways to `target` from every point, for one phase of gravity.
function Wayfinder.to(map: Map, target: Vector3, phase: string): Way?
	local last = nearest(map, wardsAt(map, target), target)
	if last == nil then
		return nil
	end
	local left, by = table.create(#map.points, math.huge), {} :: { Edge? }
	left[last] = (map.points[last] - target).Magnitude
	local line, at = { last }, 1
	while line[at] do
		local to = line[at]
		at += 1
		for _, edge in map.incoming[to] do
			local through = left[to] + edge.cost + (if edge.phase == nil or edge.phase == phase then 0 else WAIT_COST)
			if through < left[edge.from] - 1e-3 then
				left[edge.from], by[edge.from] = through, edge
				table.insert(line, edge.from)
			end
		end
	end
	return { target = target, phase = phase, last = last, left = left, by = by }
end

-- The corner to walk to first: an end of a street close to `feet`, the one on the shortest way in all. Going straight to it
-- never makes another corner the better choice, so the marker does not swing to and fro.
local function firstCorner(map: Map, way: Way, wardIds: { string }, feet: Vector3): number?
	local at = feet * FLATTEN
	local gaps: { [Stretch]: number } = {}
	local closest = math.huge
	local function look(streets: { Stretch })
		for _, stretch in streets do
			if stretch.phase == nil or stretch.phase == way.phase then
				local a = map.points[stretch.a] * FLATTEN
				local along = map.points[stretch.b] * FLATTEN - a
				local share = math.clamp((at - a):Dot(along) / math.max(along:Dot(along), 1e-6), 0, 1)
				local gap = (a + along * share - at).Magnitude
				gaps[stretch] = gap
				closest = math.min(closest, gap)
			end
		end
	end
	for _, wardId in wardIds do
		look(map.streets[wardId])
	end
	if closest == math.huge then
		for _, streets in map.streets do
			look(streets)
		end
	end
	local best: number?, least = nil, math.huge
	for stretch, gap in gaps do
		if gap <= closest + SAME_STREET then
			for _, index in { stretch.a, stretch.b } do
				local total = (map.points[index] - feet).Magnitude + way.left[index]
				if total < least or (total == least and best and index < best) then
					best, least = index, total
				end
			end
		end
	end
	return best
end

-- What to walk to now, for an avatar whose centre is at `position`. nil when no way is known from here.
function Wayfinder.step(map: Map, way: Way, position: Vector3): Step?
	local feet = position - FEET
	local current = firstCorner(map, way, wardsAt(map, position), feet)
	if current == nil then
		return nil
	end
	local corner = map.points[current]
	local here, edge = (corner - feet).Magnitude, way.by[current]
	if far(way.target, feet) < ARRIVED * 1.6 or (edge == nil and here < ARRIVED) then
		return { point = way.target, left = (way.target - feet).Magnitude, leap = nil, wait = nil, final = true }
	elseif edge and edge.phase and edge.phase ~= way.phase then
		return { point = corner, left = here + way.left[current] - WAIT_COST, leap = nil, wait = if here < ARRIVED then edge.phase else nil, final = false }
	elseif edge and edge.leap then
		return { point = corner, left = here + way.left[current], leap = if here < ARRIVED * 1.6 then edge.phase else nil, wait = nil, final = false }
	elseif edge and here < ARRIVED then
		local gap = (map.points[edge.to] - feet).Magnitude
		return { point = map.points[edge.to], left = gap + way.left[edge.to], leap = nil, wait = nil, final = false }
	end
	return { point = corner, left = here + way.left[current], leap = nil, wait = nil, final = false }
end

return Wayfinder
