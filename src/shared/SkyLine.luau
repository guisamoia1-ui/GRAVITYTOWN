--!strict
-- SkyLine: the cables between the terraces of the city, and how somebody glides along one. Pure: a net of docks, forks and
-- lines is made once from what the build wrote down, and a ride is four numbers: the line, how far along it, how fast (the
-- sign is the way), and what the next fork is set to. The server, the prediction and the pictures ask the same functions.
--
--   DOCK   a tower with a platform; a ride begins there and ends there
--   FORK   a pillar where lines meet; the one that is taken is rounded off, so nobody turns on the spot
--   RING   a marked place under a cable that the Gravity Hook takes from the air
--
-- `code`, what a fork is set to: -1, 0 or 1 is the wish on the way to it (left, straight on, right); within CurveStuds of a fork
-- it is 1 + the place in `node.lines` of the line at the other end of the curve.

local GravityConfig = require(script.Parent.GravityConfig)

type Config = GravityConfig.LineConfig

export type Node = { id: string, kind: string, name: string, at: Vector3, stand: Vector3, way: Vector3, lines: { Line } }
export type Line = { id: string, from: Node, to: Node, points: { Vector3 }, at: { number }, length: number }
export type Ring = { line: Line, s: number, eye: Vector3, hold: Vector3 }
export type Net = { nodes: { [string]: Node }, docks: { Node }, lines: { Line }, byId: { [string]: Line }, rings: { Ring } }
export type Ride = { line: Line, s: number, v: number, code: number, wait: number }
export type Closed = (id: string) -> boolean

local FLAT = Vector3.new(1, 0, 1)
local UP = Vector3.yAxis
local STEP = 4 -- studs between two points of a cable
local LEAST = 0.01 -- studs/s: whoever stands still still looks one way
local PUSH, BACK, ASIDE = 0.25, -0.35, 0.5 -- of a full stick: what counts as forwards, back and to a side

local SkyLine = {}

-- --- the net ----------------------------------------------------------------------------------------------------------------

local function bend(a: Vector3, c: Vector3, b: Vector3, t: number): (Vector3, Vector3)
	local p, q = a:Lerp(c, t), c:Lerp(b, t)
	return p:Lerp(q, t), q - p
end

-- A cable through these points: every span hangs through by its sag, and the corners over the posts are rounded.
function SkyLine.trace(corners: { Vector3 }, sags: { number }, curve: number): { Vector3 }
	local points: { Vector3 } = {}
	for span = 1, #corners - 1 do
		local a, b = corners[span], corners[span + 1]
		local long, sag = (b - a).Magnitude, sags[span] or 0
		local first = if span > 1 then curve / long else 0
		local last = if span < #corners - 1 then 1 - curve / long else 1
		local function at(t: number): Vector3
			return a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
		end
		local count = math.max(2, math.ceil((last - first) * long / STEP))
		for index = 0, count do
			table.insert(points, at(first + (last - first) * index / count))
		end
		if span < #corners - 1 then
			local after = corners[span + 2]
			local free = curve / (after - b).Magnitude
			local out = b:Lerp(after, free) - Vector3.new(0, (sags[span + 1] or 0) * 4 * free * (1 - free), 0)
			local from = points[#points]
			for index = 1, 5 do
				table.insert(points, (bend(from, b, out, index / 6)))
			end
		end
	end
	return points
end

local function vector(row: { number }): Vector3
	return Vector3.new(row[1], row[2], row[3])
end

-- `data` is what tools/build-art.ps1 wrote (SkyLines.luau).
function SkyLine.new(data: any, config: Config): Net
	local net: Net = { nodes = {}, docks = {}, lines = {}, byId = {}, rings = {} }
	for _, item in data.nodes do
		local yaw = math.rad(item.yaw or 0)
		local node: Node = {
			id = item.id, kind = item.kind, name = item.name or item.id, at = vector(item.at),
			stand = if item.stand then vector(item.stand) else vector(item.at),
			way = Vector3.new(math.sin(yaw), 0, math.cos(yaw)), lines = {},
		}
		net.nodes[node.id] = node
		if node.kind == "DOCK" then
			table.insert(net.docks, node)
		end
	end
	for _, item in data.lines do
		local from, to = net.nodes[item.from], net.nodes[item.to]
		assert(from and to, `the line {item.id} ends nowhere`)
		local corners = { from.at }
		for _, by in item.by or {} do
			table.insert(corners, vector(by))
		end
		table.insert(corners, to.at)
		local points = SkyLine.trace(corners, item.sag or {}, config.CurveStuds)
		local at = { 0 }
		for index = 2, #points do
			at[index] = at[index - 1] + (points[index] - points[index - 1]).Magnitude
		end
		local line: Line = { id = item.id, from = from, to = to, points = points, at = at, length = at[#at] }
		table.insert(net.lines, line)
		net.byId[line.id] = line
		table.insert(from.lines, line)
		table.insert(to.lines, line)
	end
	for _, item in data.rings or {} do
		local line = net.byId[item[1]]
		local s = math.clamp(item[2], 0, line.length)
		local point = SkyLine.sample(line, s)
		table.insert(net.rings, { line = line, s = s, eye = point - Vector3.new(0, config.RingDrop, 0), hold = point - Vector3.new(0, config.Hang, 0) })
	end
	return net
end

-- The point of the bare cable `s` studs from its beginning, and the unit vector along it.
function SkyLine.sample(line: Line, s: number): (Vector3, Vector3)
	local at, points = line.at, line.points
	local low, high = 1, #at
	while high - low > 1 do
		local middle = (low + high) // 2
		if at[middle] <= s then
			low = middle
		else
			high = middle
		end
	end
	local a, b = points[low], points[high]
	local way = (b - a).Unit
	return a + way * math.clamp(s - at[low], 0, at[high] - at[low]), way
end

local function fromNode(line: Line, node: Node, studs: number): Vector3
	return (SkyLine.sample(line, if line.from == node then studs else line.length - studs))
end

-- The flat unit vector of a line as one leaves a node along it.
local function leaving(line: Line, node: Node): Vector3
	local _, way = SkyLine.sample(line, if line.from == node then 0 else line.length)
	return ((if line.from == node then way else -way) * FLAT).Unit
end

-- Where a trolley is, and the unit vector along the line (towards its end): rounded off where a fork has been set.
function SkyLine.place(line: Line, s: number, code: number, config: Config): (Vector3, Vector3)
	local curve = config.CurveStuds
	local node, gap = nil :: Node?, 0
	if line.length - s < curve and line.to.kind == "FORK" then
		node, gap = line.to, line.length - s
	elseif s < curve and line.from.kind == "FORK" then
		node, gap = line.from, s
	end
	local other = if node and code >= 2 then node.lines[code - 1] else nil
	if node == nil or other == nil or other == line then
		return SkyLine.sample(line, s)
	end
	local point, way = bend(fromNode(line, node, curve), node.at, fromNode(other, node, curve), (curve - math.max(gap, 0)) / (2 * curve))
	return point, if node == line.to then way.Unit else -way.Unit
end

-- The place along a line that is nearest to a point, looked for around `near` or everywhere.
function SkyLine.nearest(line: Line, point: Vector3, near: number?): number
	local s = if near then math.clamp(near, 0, line.length) else 0
	if near == nil then
		local least = math.huge
		for index, at in line.points do
			local far = (at - point).Magnitude
			if far < least then
				s, least = line.at[index], far
			end
		end
	end
	for _ = 1, 3 do
		local at, way = SkyLine.sample(line, s)
		s = math.clamp(s + (point - at):Dot(way), 0, line.length)
	end
	return s
end

-- --- forks ------------------------------------------------------------------------------------------------------------------

-- How far to the right one turns from `way` into `out`, in radians; negative is left. Both flat and unit.
function SkyLine.turn(way: Vector3, out: Vector3): number
	return math.atan2(out:Dot(way:Cross(UP)), out:Dot(way))
end

export type Exit = { line: Line, angle: number, node: Node }

-- The open lines on which somebody who comes along `line` may leave a fork, from the leftmost to the rightmost.
function SkyLine.exits(node: Node, line: Line, isClosed: Closed): { Exit }
	local way = -leaving(line, node)
	local found: { Exit } = {}
	for _, other in node.lines do
		if other ~= line and not isClosed(other.id) then
			table.insert(found, { line = other, angle = SkyLine.turn(way, leaving(other, node)), node = if other.from == node then other.to else other.from })
		end
	end
	table.sort(found, function(a, b)
		return a.angle < b.angle
	end)
	return found
end

-- The one that is taken: to the side that was asked for, or else the straightest.
function SkyLine.choose(exits: { Exit }, wish: number): Exit?
	if wish < 0 then
		return exits[1]
	elseif wish > 0 then
		return exits[#exits]
	end
	local best: Exit? = nil
	for _, exit in exits do
		if best == nil or math.abs(exit.angle) < math.abs(best.angle) then
			best = exit
		end
	end
	return best
end

local function ahead(ride: Ride): (Node, number)
	if ride.v >= 0 then
		return ride.line.to, ride.line.length - ride.s
	end
	return ride.line.from, ride.s
end

-- The fork that this ride is coming to, its exits and which of them is set; nil when the next node is none or still far.
function SkyLine.fork(ride: Ride, isClosed: Closed, config: Config): ({ Exit }?, Exit?)
	local node, gap = ahead(ride)
	if node.kind ~= "FORK" or gap > config.ForkStuds then
		return nil, nil
	end
	local exits = SkyLine.exits(node, ride.line, isClosed)
	if ride.code >= 2 and gap < config.CurveStuds then
		for _, exit in exits do
			if exit.line == node.lines[ride.code - 1] then
				return exits, exit
			end
		end
	end
	return exits, SkyLine.choose(exits, if ride.code >= 2 then 0 else ride.code)
end

-- --- the ride ---------------------------------------------------------------------------------------------------------------

-- Which line somebody takes from a dock: where two leave from it, the one that leaves most nearly the way they look.
function SkyLine.lineOf(dock: Node, look: Vector3?): Line
	local best, most = dock.lines[1], -math.huge
	if look and #dock.lines > 1 then
		for _, line in dock.lines do
			local along = leaving(line, dock):Dot(look)
			if along > most then
				best, most = line, along
			end
		end
	end
	return best
end

-- The flat unit vector of a line as one leaves a dock along it.
function SkyLine.outwards(line: Line, dock: Node): Vector3
	return leaving(line, dock)
end

-- The docks that a line from `dock` leads to, over all the forks on the way.
function SkyLine.reaches(line: Line, dock: Node): { Node }
	local found: { Node }, seen = {}, { [line] = true }
	local function follow(along: Line, from: Node)
		local node = if along.from == from then along.to else along.from
		if node.kind == "DOCK" then
			table.insert(found, node)
			return
		end
		for _, other in node.lines do
			if not seen[other] then
				seen[other] = true
				follow(other, node)
			end
		end
	end
	follow(line, dock)
	return found
end

-- From a dock outwards.
function SkyLine.board(dock: Node, now: number, config: Config, look: Vector3?): Ride
	local line = SkyLine.lineOf(dock, look)
	local away = line.from == dock
	return { line = line, s = if away then 0 else line.length, v = if away then LEAST else -LEAST, code = 0, wait = now + config.ClipSeconds }
end

-- From a ring, towards `way`, with what there is of `velocity` along the cable.
function SkyLine.catch(line: Line, s: number, velocity: Vector3, way: Vector3, now: number, config: Config): Ride
	local _, tangent = SkyLine.sample(line, s)
	local sign = if way:Dot(tangent) < 0 then -1 else 1
	local speed = math.clamp(velocity:Dot(tangent) * sign, config.CatchSpeed, config.Fast)
	return { line = line, s = s, v = speed * sign, code = 0, wait = now + config.ClipSeconds }
end

-- Within this speed the next node is still taken well.
local function most(gap: number, last: number, config: Config): number
	return math.sqrt(last * last + 2 * config.EndBrake * math.max(gap, 0))
end

-- One step of a ride. `stick`: where the player pushes, flat, up to 1 long. `load`: 1 with empty hands. Returns the dock
-- where it ends, or nil. Time and place are the only things that change a speed: nothing on the way adds to it.
function SkyLine.advance(ride: Ride, stick: Vector3, load: number, isClosed: Closed, now: number, deltaTime: number, config: Config): Node?
	local _, tangent = SkyLine.place(ride.line, ride.s, ride.code, config)
	local sign = if ride.v < 0 then -1 else 1
	local way = tangent * sign * FLAT
	way = if way.Magnitude > 1e-3 then way.Unit else Vector3.zAxis
	local push, aside = stick:Dot(way), stick:Dot(way:Cross(UP))
	local back = push < BACK and -push > math.abs(aside) -- whoever points more to a side than back wants to turn off, not to stop
	local node, gap = ahead(ride)
	local speed = math.abs(ride.v)

	-- What the fork is set to.
	local limit = config.Fast
	if node.kind == "DOCK" then
		limit = most(gap, config.EndSpeed, config)
	else
		if gap >= config.CurveStuds then
			if ride.code >= 2 and (if sign > 0 then ride.s else ride.line.length - ride.s) >= config.CurveStuds then
				ride.code = 0
			end
			if gap > config.ForkStuds then
				ride.code = if ride.code >= 2 then ride.code else 0
			elseif ride.code < 2 and math.abs(aside) > ASIDE then
				ride.code = if aside > 0 then 1 else -1
			end
		end
		local exits = SkyLine.exits(node, ride.line, isClosed)
		local exit: Exit? = nil
		if gap < config.CurveStuds and ride.code >= 2 then
			for _, each in exits do
				exit = if each.line == node.lines[ride.code - 1] then each else exit
			end
		else
			exit = SkyLine.choose(exits, if ride.code >= 2 then 0 else ride.code)
		end
		if exit == nil then -- nothing is open behind it: back the way it came
			limit = most(gap - config.CurveStuds - 2, 0, config)
			if limit < 1.5 then
				ride.v, ride.wait = -sign * LEAST, now + config.PauseSeconds
				return nil
			end
		else
			local sharp = math.clamp((1 - math.cos(exit.angle)) / 1.2, 0, 1)
			limit = most(gap - config.CurveStuds, config.Fast + (config.TurnSpeed - config.Fast) * sharp, config)
			if gap < config.CurveStuds then
				ride.code = 1 + (table.find(node.lines, exit.line) :: number)
			end
		end
	end

	-- The speed.
	if now < ride.wait and speed < 1 then
		return nil -- still clipping in, or standing for a breath before it goes back
	end
	local wanted = (if push > PUSH then config.Cruise + (config.Fast - config.Cruise) * math.min(push, 1) elseif back then 0 else config.Cruise) * load
	if speed < wanted then
		speed = math.min(wanted, speed + config.Gain * deltaTime)
	else
		speed = math.max(wanted, speed - (if back then config.Brake else config.Ease) * deltaTime)
	end
	if speed > limit then
		speed = math.max(limit, math.abs(ride.v) - config.HardBrake * deltaTime)
	end
	if back and speed < 0.5 then
		if math.abs(ride.v) >= 0.5 then
			ride.v, ride.wait = sign * LEAST, now + config.PauseSeconds -- it has to stand before it turns round
		else
			ride.v = -sign * 0.5
		end
		return nil
	end
	ride.v = sign * math.max(speed, LEAST)
	ride.s += ride.v * deltaTime

	-- The end of the line.
	gap -= math.abs(ride.v) * deltaTime
	if node.kind == "DOCK" then
		if gap <= config.DoneStuds then
			ride.s = if sign > 0 then ride.line.length else 0
			return node
		end
	elseif gap <= 0 then
		local old = ride.line
		local next = node.lines[ride.code - 1]
		if next then
			ride.line, ride.code = next, 1 + (table.find(node.lines, old) :: number)
			local outwards = next.from == node
			ride.s = if outwards then -gap else next.length + gap
			ride.v = if outwards then math.abs(ride.v) else -math.abs(ride.v)
		end
	end
	return nil
end

-- What is left of a ride when it lets go: no faster than a dash leaves one, and never much of a hop.
function SkyLine.keep(velocity: Vector3, config: Config): Vector3
	local flat = velocity * FLAT
	if flat.Magnitude > config.KeepSpeed then
		flat = flat.Unit * config.KeepSpeed
	end
	return flat + Vector3.new(0, math.clamp(velocity.Y, -config.KeepFall, config.KeepRise), 0)
end

-- The dock on whose platform somebody stands, or nil. `position` is the middle of the avatar.
function SkyLine.dockAt(net: Net, position: Vector3, config: Config): Node?
	for _, dock in net.docks do
		local offset = position - dock.stand
		if offset.Y > 0.5 and offset.Y < config.DockHigh and (offset * FLAT).Magnitude < config.DockStuds then
			return dock
		end
	end
	return nil
end

return SkyLine
