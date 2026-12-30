--!strict
-- Wayfinder: which ward a point is in, and the way from anywhere to an address. Pure.
--
-- The streets of every ward come from the build (WardAtlas): points that the checker walked under cover, so the way it
-- gives works in both phases. A ward adds gates to its neighbours, and quick ways that only one phase of gravity makes.
-- Nothing here names a ward: a new plan is on the map as soon as it is built.

export type Volume = { cframe: CFrame, size: Vector3 }
export type Gate = { id: string, from: string, to: string, a: Vector3, b: Vector3, license: string?, leap: boolean? }
export type Shortcut = { phase: string, a: Vector3, b: Vector3 }
export type Chart = { limits: { Volume }, gates: { Gate }, shortcuts: { Shortcut }, nodes: { Vector3 }, edges: { number }, phases: { string }? }
-- A closed shaft with a lift: whoever is in it leaves by the dock that is nearer, wherever the car is just now.
export type Shaft = { volume: Volume, low: Vector3, high: Vector3 }

type Edge = { from: number, to: number, cost: number, phase: string?, leap: boolean }
type Stretch = { a: number, b: number, phase: string? }
export type Map = {
	charts: { [string]: Chart },
	points: { Vector3 },
	wards: { string }, -- of each point
	byWard: { [string]: { number } },
	incoming: { { Edge } },
	roofed: { [number]: boolean }, -- the points on a street that both phases hold
	streets: { [string]: { Stretch } }, -- what can be walked, both directions, by ward
	gates: { Gate },
	shafts: { Shaft },
}
-- For every point: how far the target is and which edge leads there.
-- `cover` and `coverBy` are the same for whoever is out on a street that belongs to the other phase: along it to the next roof.
export type Way = { target: Vector3, phase: string, last: number, left: { number }, by: { Edge? }, cover: { number }, coverBy: { Edge? } }
export type Step = {
	point: Vector3, -- where to go now
	left: number, -- studs to the target along the way
	leap: string?, -- the phase that carries the courier from `point` on
	wait: string?, -- the way goes on from `point` only in this phase: wait there, under cover
	final: boolean, -- `point` is the target
	ahead: Vector3, -- a few studs on along the middle of the street: for one who follows it step by step
}

local STOREY = 3 -- one stud up or down counts as much as this many along the floor, when looking for the nearest point
local LEAP_COST = 0.45 -- of a quick way, against walking the same distance
local WAIT_COST = 400 -- of a stretch that only the other phase makes: walk round it if that is shorter than half a minute
local HINT_REACH = 14 -- studs from a quick way where the courier is told to wait for it
local FLATTEN = Vector3.new(1, STOREY, 1)
local LEVEL = Vector3.new(1, 0, 1)
local AHEAD = 4 -- studs
local ON_STREET = 1.5 -- studs from the middle of a street: closer than this one is on it, and past its corner
local PAD_REACH = 4 -- somebody this close to the middle of an open street is on the way to the pad at its end
local RISE = 4 -- studs: a street that starts or ends on a slope runs this much above or below the floor
local STRAY_COST = 12 -- of a stud away from the street, against one along it: the next street may be behind the houses
local CROSS_OVER = 14 -- studs: a street this much further away than the nearest one is alongside, and may be crossed over to
local OPEN_COST = 5 -- of a stud on a street that this phase does not hold, against one under cover: out of it by the short way
local FEET = Vector3.new(0, 3, 0) -- from the floor to the centre of an avatar
local SAME_POINT = 0.5
local TIE = 0.01 -- studs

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

function Wayfinder.new(charts: { [string]: Chart }, shafts: { Shaft }?): Map
	local map: Map = { charts = charts, points = {}, wards = {}, byWard = {}, incoming = {}, roofed = {}, streets = {}, gates = {}, shafts = shafts or {} }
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
		if phase == nil and not leap then
			map.roofed[to] = true
		end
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
			if gate.leap then
				continue -- a shaft: its quick ways join the two wards, nobody walks through
			end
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
			local from, to = nearest(map, {}, shortcut.a), nearest(map, {}, shortcut.b) -- one steps in from any ward: a shaft may open into its neighbour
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

-- Where the way of an avatar begins: in a lift it is the dock, not the height of the car on its way there.
local function docked(map: Map, position: Vector3): Vector3
	for _, shaft in map.shafts do
		if holds(shaft.volume, position) then
			local dock = if position.Y - FEET.Y > (shaft.low.Y + shaft.high.Y) / 2 then shaft.high else shaft.low
			return Vector3.new(position.X, dock.Y, position.Z) + FEET
		end
	end
	return position
end

-- The ways to `target` from every point, for one phase of gravity. Gravity is waited for once: what follows in one piece in
-- the other phase, street after street across the square, is all open by then and costs nothing more. If this phase is needed
-- right after that, it has to come round again.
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
			local turns = 0
			if edge.phase ~= nil and edge.phase ~= phase then
				local on = by[to]
				local after = if on then on.phase else nil
				turns = if after == nil then 1 elseif after == phase then 2 else 0
			end
			local through = left[to] + edge.cost + turns * WAIT_COST
			if through < left[edge.from] - 1e-3 then
				left[edge.from], by[edge.from] = through, edge
				table.insert(line, edge.from)
			end
		end
	end
	local cover, coverBy = table.create(#map.points, math.huge), {} :: { Edge? }
	line, at = {}, 1
	for index in map.roofed do
		cover[index] = left[index]
		table.insert(line, index)
	end
	while line[at] do
		local to = line[at]
		at += 1
		for _, edge in map.incoming[to] do
			local through = cover[to] + edge.cost * OPEN_COST
			if not edge.leap and edge.phase ~= nil and edge.phase ~= phase and not map.roofed[edge.from] and through < cover[edge.from] - 1e-3 then
				cover[edge.from], coverBy[edge.from] = through, edge
				table.insert(line, edge.from)
			end
		end
	end
	return { target = target, phase = phase, last = last, left = left, by = by, cover = cover, coverBy = coverBy }
end

-- How far a street is from here: on the ground plan, and a storey up or down counts as much as a walk.
local function gapTo(from: Vector3, to: Vector3, feet: Vector3): number
	local along = (to - from) * LEVEL
	local off = from:Lerp(to, math.clamp((feet - from):Dot(along) / math.max(along:Dot(along), 1e-6), 0, 1)) - feet
	return (off * LEVEL).Magnitude + STOREY * math.max(0, math.abs(off.Y) - RISE)
end

-- The corner to walk to first, and the place on its street that is closest to `feet`. Of all the streets around, the one with
-- the least to go: back to the street, along it, and on. Every step towards the corner makes that less by as much as any
-- other choice could gain, so the marker does not swing to and fro. The third answer is true for whoever is out on a street of
-- the other phase, when gravity is about to turn or has turned: that street leads to the next roof, a straight line may not.
-- Whoever is under cover is never sent out on such a street, however short it is: they wait for the turn where they are.
-- A street may also end at a pad where the turn itself lifts one on: whoever is on that street goes to the pad, and whoever is
-- already in the air above the pad goes on to where the flight ends.
local function firstCorner(map: Map, way: Way, wardIds: { string }, feet: Vector3): (number?, Vector3, boolean)
	local best: number?, least, rest = nil, math.huge, 0 -- over streets that hold now
	local place, covered = feet, false
	local exit: number?, exitLeast, exitRest, exitPlace = nil, math.huge, 0, feet -- over streets that do not
	local pad: number?, padLeast, padPlace = nil, math.huge, feet
	-- Whoever is on a street or close to one crosses over to the next one only if that is alongside: a street further off may
	-- be the shorter one as the crow flies, and behind a house.
	local closest = math.huge
	local function measure(streets: { Stretch })
		for _, stretch in streets do
			if stretch.phase == nil or stretch.phase == way.phase then
				closest = math.min(closest, gapTo(map.points[stretch.a], map.points[stretch.b], feet))
			end
		end
	end
	local function look(streets: { Stretch })
		for _, stretch in streets do
			local out = stretch.phase ~= nil and stretch.phase ~= way.phase
			local from, to = map.points[stretch.a], map.points[stretch.b]
			-- Measured on the ground plan: on a stair, whoever is above the line is not further along it.
			local along = (to - from) * LEVEL
			local share = math.clamp((feet - from):Dot(along) / math.max(along:Dot(along), 1e-6), 0, 1)
			local back = from:Lerp(to, share)
			local off = back - feet
			local gap = (off * LEVEL).Magnitude + STOREY * math.max(0, math.abs(off.Y) - RISE)
			local stray = STRAY_COST * math.max(0, gap - ON_STREET)
			covered = covered or (not out and gap < ON_STREET)
			for _, index in { stretch.a, stretch.b } do
				local on = (map.points[index] - back).Magnitude
				local total = if out then stray + on * OPEN_COST + way.cover[index] else stray + on + way.left[index]
				-- Where a street ends at a door, its end and what lies behind the door cost the same: the end comes first.
				if out then
					local flight = way.by[index]
					local leads = flight ~= nil and flight.leap and flight.phase == way.phase and (off * LEVEL).Magnitude < PAD_REACH
					local through = on * OPEN_COST + way.left[index]
					if flight and leads and through < padLeast then
						local risen = -off.Y
						if math.abs(risen) < RISE then
							pad, padLeast, padPlace = index, through, back
						elseif risen > 0 and risen < map.points[flight.to].Y - back.Y and on < PAD_REACH * 2 then
							pad, padLeast, padPlace = flight.to, through, feet
						end
					end
					if total < exitLeast - TIE or (total < exitLeast + TIE and on < exitRest) then
						exit, exitLeast, exitRest, exitPlace = index, total, on, back
					end
				elseif gap < closest + CROSS_OVER and (total < least - TIE or (total < least + TIE and on < rest)) then
					best, least, rest, place = index, total, on, back
				end
			end
		end
	end
	for _, wardId in wardIds do
		measure(map.streets[wardId])
	end
	for _, wardId in wardIds do
		look(map.streets[wardId])
	end
	if best == nil and exit == nil then
		for _, streets in map.streets do
			measure(streets)
		end
		for _, streets in map.streets do
			look(streets)
		end
	end
	if not covered and pad and padLeast < math.min(exitLeast, least) then
		return pad, padPlace, false
	end
	if not covered and (exitLeast < least - TIE or (exitLeast < least + TIE and exitRest < rest)) then
		return exit, exitPlace, true
	end
	return best, place, false
end

local function towards(from: Vector3, to: Vector3, lead: number): Vector3
	local gap = to - from
	return if gap.Magnitude > lead then from + gap.Unit * lead else to
end

-- What to walk to now, for an avatar whose centre is at `position`. nil when no way is known from here.
function Wayfinder.step(map: Map, way: Way, position: Vector3): Step?
	position = docked(map, position)
	local feet = position - FEET
	local current, place, open = firstCorner(map, way, wardsAt(map, position), feet)
	if current == nil then
		return nil
	end
	if open then
		local street = way.coverBy[current]
		while street and (map.points[current] - feet).Magnitude < ON_STREET do
			current = street.to
			street = way.coverBy[current]
		end
		if street or (map.points[current] - feet).Magnitude >= ON_STREET then
			local corner, left = map.points[current], (map.points[current] - feet).Magnitude
			local lead = math.max(0, AHEAD - ((place - feet) * LEVEL).Magnitude)
			local ahead = if left < ON_STREET then corner else towards(place, corner, lead)
			local last = current
			while street do
				left += street.cost
				last = street.to
				street = way.coverBy[last]
			end
			return { point = corner, left = left + way.left[last], final = false, ahead = ahead }
		end
	end
	local edge = way.by[current]
	-- Where two wards meet, two corners may lie half a step apart: whoever stands on the second one is past both.
	while edge and not edge.leap and (edge.phase == nil or edge.phase == way.phase) and (map.points[edge.to] - feet).Magnitude < ON_STREET do
		current = edge.to
		edge = way.by[current]
	end
	local corner = map.points[current]
	local here = (corner - feet).Magnitude
	local off = ((place - feet) * LEVEL).Magnitude -- back to the street first: what lies ahead of there may be behind a wall
	local step: Step = { point = corner, left = here + way.left[current], final = false, ahead = towards(place, corner, math.max(0, AHEAD - off)) }
	if edge == nil then
		if here < ON_STREET or (way.target - feet).Magnitude < (way.target - corner).Magnitude then
			step.point, step.left, step.final = way.target, (way.target - feet).Magnitude, true
			step.ahead = towards(feet, way.target, AHEAD)
		end
	elseif edge.phase and edge.phase ~= way.phase then
		step.left -= WAIT_COST
		step.wait = if here < HINT_REACH then edge.phase else nil
	elseif edge.leap then
		step.leap = if here < HINT_REACH then edge.phase else nil
	elseif here < ON_STREET then
		step.point = map.points[edge.to]
		step.left = (step.point - feet).Magnitude + way.left[edge.to]
		step.ahead = towards(corner, step.point, AHEAD)
	end
	return step
end

-- The way from an avatar at `position` as a line: its feet, the street, every corner and the target. Not further than `reach`
-- studs along the way. The second answer is how far the target is along all of it. Pure, for the maps.
function Wayfinder.trace(map: Map, way: Way, position: Vector3, reach: number): ({ Vector3 }, number)
	position = docked(map, position)
	local feet = position - FEET
	local line, long = { feet }, 0
	local current, place, open = firstCorner(map, way, wardsAt(map, position), feet)
	local function add(point: Vector3)
		local last = line[#line]
		if (point - last).Magnitude >= SAME_POINT then
			long += (point - last).Magnitude
			table.insert(line, point)
		end
	end
	if current == nil then
		return line, 0
	end
	add(place)
	add(map.points[current])
	while long < reach do
		local edge = if open then way.coverBy[current] else way.by[current]
		if edge == nil and open then
			open = false -- under the next roof: from here on the usual way
			edge = way.by[current]
		end
		if edge == nil then
			add(way.target)
			return line, long
		end
		current = edge.to
		add(map.points[current])
	end
	local left = if open then way.cover[current] else way.left[current]
	return line, if left < math.huge then long + left else long
end

return Wayfinder
