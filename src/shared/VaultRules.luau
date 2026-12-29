--!strict
-- VaultRules: whether a running avatar goes over a low rail, and where to. Pure: what stands in the way is asked by
-- PlayerTraversal, on the server and in the prediction alike.
--
-- A rail is an upright box that somebody marked for it (tag GravityVault). Its shorter side on the ground is the way across.

local GravityConfig = require(script.Parent.GravityConfig)

export type Rail = {
	part: BasePart?,
	centre: Vector3,
	across: Vector3, -- horizontal, length 1
	along: Vector3,
	thick: number,
	long: number,
	top: number, -- height of its upper face in the world
}
export type Refusal = "SLOW" | "ASLANT" | "FAR" | "LOW" | "HIGH" | "EDGE"
export type Crossing = {
	over: Vector3, -- the middle of the avatar just behind the rail, high enough
	landing: Vector3, -- the same height, over the floor it will come down to
	direction: Vector3,
	gap: number, -- studs to the near face
}

local PAST_STUDS = 0.6 -- behind the far face the vault is over
local EXACT = 0.01 -- studs: a rail of exactly the highest height is one
local UPRIGHT = 0.99
local NEAR_SPEED = 32 -- studs/s; nobody runs faster than this

local VaultRules = {}

-- nil when the box cannot be one: tilted, too thick, or shorter than the hands need.
function VaultRules.read(cframe: CFrame, size: Vector3, part: BasePart?, config: GravityConfig.VaultConfig): Rail?
	if cframe.YVector.Y < UPRIGHT then
		return nil
	end
	local wide = size.X > size.Z
	local thick, long = math.min(size.X, size.Z), math.max(size.X, size.Z)
	if thick > config.MaxThickness or long < 2 * config.EndStuds + 1 then
		return nil
	end
	local flat = Vector3.new(1, 0, 1)
	return {
		part = part,
		centre = cframe.Position,
		across = ((if wide then cframe.ZVector else cframe.XVector) * flat).Unit,
		along = ((if wide then cframe.XVector else cframe.ZVector) * flat).Unit,
		thick = thick,
		long = long,
		top = cframe.Position.Y + size.Y / 2,
	}
end

-- Is it worth asking? Cheap, before anything is measured.
function VaultRules.isNear(rail: Rail, position: Vector3, config: GravityConfig.VaultConfig): boolean
	local offset = position - rail.centre
	local reach = rail.thick / 2 + config.LeadStuds + config.LeadSeconds * NEAR_SPEED
	return math.abs(offset:Dot(rail.across)) < reach and math.abs(offset:Dot(rail.along)) < rail.long / 2 + 1
end

-- Would this run go over the rail now? `position` is the middle of the avatar's root, `half` half its height, `floor` the
-- height of the floor it runs on.
function VaultRules.cross(rail: Rail, position: Vector3, velocity: Vector3, floor: number, half: number, config: GravityConfig.VaultConfig): (Crossing?, Refusal?)
	local run = velocity * Vector3.new(1, 0, 1)
	local across = if run:Dot(rail.across) >= 0 then rail.across else -rail.across
	local towards = run:Dot(across)
	if towards < config.MinSpeed then
		return nil, "SLOW"
	elseif towards < run.Magnitude * math.cos(math.rad(config.MaxDegrees)) then
		return nil, "ASLANT"
	end
	local gap = (rail.centre - position):Dot(across) - rail.thick / 2
	if gap < 0 or gap > config.LeadStuds + config.LeadSeconds * towards then
		return nil, "FAR"
	end
	local height = rail.top - floor
	if height < config.MinHeight - EXACT then
		return nil, "LOW"
	elseif height > config.MaxHeight + EXACT then
		return nil, "HIGH"
	end
	local entry = position + run * (gap / towards)
	local over = position + run * ((gap + rail.thick + PAST_STUDS) / towards)
	local reach = rail.long / 2 - config.EndStuds
	if math.abs((entry - rail.centre):Dot(rail.along)) > reach or math.abs((over - rail.centre):Dot(rail.along)) > reach then
		return nil, "EDGE"
	end
	over = Vector3.new(over.X, math.max(position.Y, rail.top + config.Clearance + half), over.Z)
	return { over = over, landing = over + run.Unit * config.LandStuds, direction = run.Unit, gap = gap }, nil
end

-- Behind the rail the hold point only says that this fall is the end of a vault, and from which height. It is kept in the same
-- attribute because the root of an avatar has few bytes left (D-112).
function VaultRules.wayDown(over: Vector3): Vector3
	return Vector3.new(0, over.Y, 0)
end

function VaultRules.isWayDown(point: Vector3): boolean
	return point.X == 0 and point.Z == 0 and point.Y ~= 0
end

-- The way down is over below the lowest floor that a vault may lead to: whoever steps off an edge right after it falls like
-- everybody else.
function VaultRules.isDown(position: Vector3, point: Vector3, config: GravityConfig.VaultConfig): boolean
	return position.Y < point.Y - config.MaxHeight - config.Clearance - config.MaxDrop - 0.5
end

-- The velocity that carries an avatar over: the run goes on, and the height is reached as fast as `LiftSpeed` allows and then
-- kept. nil once it is behind the rail.
function VaultRules.velocity(position: Vector3, over: Vector3, run: Vector3, deltaTime: number, engineGravity: number, config: GravityConfig.VaultConfig): Vector3?
	local offset = over - position
	if offset.X * run.X + offset.Z * run.Z <= 0 then
		return nil
	end
	local lift = math.clamp(offset.Y / deltaTime, -config.LiftSpeed, config.LiftSpeed)
	return Vector3.new(run.X, lift + engineGravity * deltaTime * 0.5, run.Z) -- gravity acts during the step (GravityMotion.holdVelocity)
end

return VaultRules
