--!strict
-- HookRules: which edge of the city a Gravity Hook would take, and how fast it pulls. Pure: what stands in the way is asked
-- by HookWorld, on the server and in the prediction alike.
--
-- A beam is an upright box that the build marked for it (tag GravityHook): a house, a deck, a gallery. The hook does not
-- need a ring: it takes the top edge of a beam, above the piece of wall somebody looks at or near the line of sight.
--
--   HOOKED  the cable flies (CastSeconds), then it pulls to `lip`, a point outside the edge and above it
--   LEDGE   over the edge to `landing`; with gravity DOWN that ends on the floor, in UP one hangs on there until letting go

local GravityConfig = require(script.Parent.GravityConfig)

type Config = GravityConfig.HookConfig

export type Side = { out: Vector3, along: Vector3, middle: Vector3, half: number } -- `middle` lies on the top edge
export type Beam = { part: BasePart?, centre: Vector3, half: Vector3, top: number, bottom: number, sides: { Side } }
export type Grip = { beam: Beam, out: Vector3, edge: Vector3, lip: Vector3, score: number }
export type Target = { edge: Vector3, out: Vector3, lip: Vector3, landing: Vector3, line: string? } -- `line`: the edge is a ring under that SkyLine
export type Refusal = "HOOK_AREA" | "HOOK_NONE" | "HOOK_FAR" | "HOOK_WALL"

local UPRIGHT = 0.999
local FLAT = Vector3.new(1, 0, 1)
local FACING = 0.4 -- studs: an avatar must stand this far outside the edge, or it would be pulled through the beam
local LEAST_HALF = 1.2 -- studs: nobody lands on anything narrower
local SIGHT = 24 -- studs above the length of the cable: an edge higher than that is not even called too far

local HookRules = {}

-- nil when the box is tilted or too narrow to land on.
function HookRules.read(cframe: CFrame, size: Vector3, part: BasePart?): Beam?
	local axes = { { cframe.XVector, size.X }, { cframe.YVector, size.Y }, { cframe.ZVector, size.Z } }
	local up = 0
	for index, axis in axes do
		if math.abs((axis[1] :: Vector3).Y) > UPRIGHT then
			up = index
		end
	end
	if up == 0 then
		return nil
	end
	local tall = (axes[up][2] :: number) / 2
	table.remove(axes, up)
	local a, b = ((axes[1][1] :: Vector3) * FLAT).Unit, ((axes[2][1] :: Vector3) * FLAT).Unit
	local halfA, halfB = (axes[1][2] :: number) / 2, (axes[2][2] :: number) / 2
	if math.min(halfA, halfB) < LEAST_HALF then
		return nil
	end
	local centre = cframe.Position
	local top = centre + Vector3.new(0, tall, 0)
	return {
		part = part,
		centre = centre,
		half = (a * halfA):Abs() + (b * halfB):Abs() + Vector3.new(0, tall, 0),
		top = top.Y,
		bottom = centre.Y - tall,
		sides = {
			{ out = a, along = b, middle = top + a * halfA, half = halfB },
			{ out = -a, along = b, middle = top - a * halfA, half = halfB },
			{ out = b, along = a, middle = top + b * halfB, half = halfA },
			{ out = -b, along = a, middle = top - b * halfB, half = halfA },
		},
	}
end

local function spot(side: Side, along: number, config: Config): Vector3
	local free = math.max(side.half - config.EndStuds, 0)
	return side.middle + side.along * math.clamp(along, -free, free)
end

-- Where a line of sight meets the wall under this edge: how far along it, or nil.
local function meets(side: Side, beam: Beam, eye: Vector3, aim: Vector3): number?
	local towards = -aim:Dot(side.out)
	if towards < 1e-3 then
		return nil
	end
	local distance = (eye - side.middle):Dot(side.out) / towards
	if distance <= 0 then
		return nil
	end
	local point = eye + aim * distance
	if point.Y > beam.top or point.Y < beam.bottom then
		return nil
	end
	local along = (point - side.middle):Dot(side.along)
	return if math.abs(along) <= side.half then along else nil
end

-- The point of the edge that comes nearest to the line of sight.
local function nearest(side: Side, eye: Vector3, aim: Vector3): number
	local offset = eye - side.middle
	local across = aim:Dot(side.along)
	local free = 1 - across * across
	if free < 1e-4 then
		return 0
	end
	return (offset:Dot(side.along) - across * offset:Dot(aim)) / free
end

-- The edges a look may mean, the best one first. `position` is the middle of the avatar's root, `feet` how far its soles are
-- below that. Second result: something is there, but further away than the cable is long.
function HookRules.candidates(beams: { Beam }, position: Vector3, feet: number, eye: Vector3, aim: Vector3, pulledUp: boolean, config: Config): ({ Grip }, boolean)
	local found: { Grip }, far = {}, false
	local least = if pulledUp then -config.DropInUp else config.MinRise
	for _, beam in beams do
		local rise = beam.top - (position.Y - feet)
		if rise < least or rise > config.Range + SIGHT then
			continue -- a district above or below this one
		end
		for _, side in beam.sides do
			if (position - side.middle):Dot(side.out) < FACING then
				continue -- the avatar is above this beam or under it
			end
			local along = meets(side, beam, eye, aim)
			local edge = spot(side, along or nearest(side, eye, aim), config)
			local angle = config.WallDegrees
			if along == nil then
				local sight = edge - eye
				angle = if sight.Magnitude > 0.1 then math.deg(math.acos(math.clamp(sight.Unit:Dot(aim), -1, 1))) else 0
				if angle > config.AssistDegrees then
					continue
				end
			end
			local lip = edge + side.out * config.Out + Vector3.new(0, feet + config.Lift, 0)
			local distance = (lip - position).Magnitude
			if distance > config.Range then
				far = true
			elseif distance >= config.MinDistance then
				table.insert(found, { beam = beam, out = side.out, edge = edge, lip = lip, score = angle + distance * config.DistanceDegrees })
			end
		end
	end
	table.sort(found, function(a, b) -- the same order on every machine
		if a.score ~= b.score then
			return a.score < b.score
		end
		return if a.edge.X == b.edge.X then a.edge.Z < b.edge.Z else a.edge.X < b.edge.X
	end)
	return found, far
end

-- What a camera says, made safe: whatever is not a direction counts as none.
function HookRules.aim(cframe: any): (Vector3?, Vector3?)
	if typeof(cframe) ~= "CFrame" then
		return nil, nil
	end
	local eye, look = cframe.Position, cframe.LookVector
	if eye ~= eye or look ~= look or math.abs(look.Magnitude - 1) > 0.01 or eye.Magnitude > 1e6 then
		return nil, nil
	end
	return eye, look.Unit
end

-- How fast a cable pulls what hangs on it. `cargoControl` is the one of GearStats: 1 with empty hands.
function HookRules.speed(cargoControl: number, config: Config): number
	return config.Speed * (1 - (1 - math.clamp(cargoControl, 0, 1)) * config.LoadShare)
end

-- The edge that a lip belongs to: where the claw sits. `inwards` is over the edge. For the displays.
function HookRules.edgeOf(lip: Vector3, inwards: Vector3, feet: number, config: Config): Vector3
	local flat = inwards * FLAT
	return lip + (if flat.Magnitude > 1e-3 then flat.Unit * config.Out else Vector3.zero) - Vector3.new(0, feet + config.Lift, 0)
end

function HookRules.deadline(now: number, config: Config): number
	return now + config.CastSeconds + config.MaxSeconds
end

-- Is the hook still flying? `deadline` is the one above.
function HookRules.isCast(now: number, deadline: number, config: Config): boolean
	return now < deadline - config.MaxSeconds
end

function HookRules.hasArrived(position: Vector3, lip: Vector3, config: Config): boolean
	return (lip - position).Magnitude < config.ArriveStuds
end

-- The velocity of the next step on the cable: towards the lip, slower near it, and never changed by more than Acceleration.
function HookRules.pull(position: Vector3, velocity: Vector3, lip: Vector3, speed: number, deltaTime: number, config: Config): Vector3
	local offset = lip - position
	local distance = offset.Magnitude
	if distance < 1e-3 then
		return velocity
	end
	local wanted = offset / distance * math.min(speed, config.ArriveSpeed + distance * config.ArriveGain)
	local change = wanted - velocity
	local most = config.Acceleration * deltaTime
	return if change.Magnitude <= most then wanted else velocity + change.Unit * most
end

-- Over the edge: inwards at the height of the lip, and down only once there is floor below.
function HookRules.ledge(position: Vector3, landing: Vector3, deltaTime: number, config: Config): (Vector3, boolean)
	local offset = landing - position
	local flat = offset * FLAT
	local distance = flat.Magnitude
	local inwards = if distance > 1e-3 then flat / distance * math.min(config.LedgeSpeed, distance / deltaTime) else Vector3.zero
	local rise = 0
	if offset.Y > 0 then
		rise = math.min(offset.Y / deltaTime, config.LedgeSpeed)
	elseif distance < config.OverStuds then
		rise = math.max(offset.Y / deltaTime, -config.DropSpeed)
	end
	return inwards + Vector3.new(0, rise, 0), distance < 0.4 and math.abs(offset.Y) < 0.3
end

-- What is left of a velocity when the hook lets go in the air.
function HookRules.keep(velocity: Vector3, config: Config): Vector3
	local flat = velocity * FLAT
	if flat.Magnitude > config.KeepSpeed then
		flat = flat.Unit * config.KeepSpeed
	end
	return flat + Vector3.new(0, math.min(velocity.Y, config.KeepRise), 0)
end

return HookRules
