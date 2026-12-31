--!strict
-- SideGravity: how an avatar moves where the pull may be any direction (LocalField VECTOR). Pure vector arithmetic; the
-- collision box of the avatar stays upright, only its picture turns (Stride). "Floor" is whatever lies in the direction of
-- the pull: one stands STAND studs away from it, as on any floor.

local GravityConfig = require(script.Parent.GravityConfig)
local GravityMotion = require(script.Parent.GravityMotion)

local SideGravity = {}

SideGravity.STAND = 3 -- studs from the middle of an avatar to the soles
local GAIN, GAIN_CAP = 12, 18
local MIN_AXIS = 0.05

-- What the camera calls ahead and right, on the plane that is the floor of this pull. Looking straight at that floor,
-- ahead is what is up on the screen, so the stick always moves the avatar the way it is pushed. The camera stays upright
-- when a ceiling is the floor: right is then still the right of the screen, not that of the avatar on its head.
function SideGravity.axes(camera: CFrame, pull: Vector3): (Vector3, Vector3)
	local up = -pull
	local ahead = camera.LookVector + camera.UpVector * camera.LookVector:Dot(pull)
	ahead -= up * ahead:Dot(up)
	if ahead.Magnitude < MIN_AXIS then
		ahead = camera.UpVector - up * camera.UpVector:Dot(up)
	end
	ahead = if ahead.Magnitude < 1e-3 then up:Cross(Vector3.xAxis + Vector3.zAxis * 0.5).Unit else ahead.Unit
	local aside = ahead:Cross(up)
	return ahead, if pull.Y > 0.5 then -aside else aside
end

-- The stick of a humanoid (flat, by the yaw of the camera) as a direction on that plane, at most 1 long.
function SideGravity.steer(camera: CFrame, stick: Vector3, pull: Vector3): Vector3
	local flat = Vector3.new(stick.X, 0, stick.Z)
	if flat.Magnitude < 0.05 then
		return Vector3.zero
	end
	local look = camera.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude < 1e-3 then (camera.UpVector * Vector3.new(1, 0, 1)) else look
	look = if look.Magnitude < 1e-3 then Vector3.new(0, 0, -1) else look.Unit
	local right = look:Cross(Vector3.yAxis)
	local ahead, aside = SideGravity.axes(camera, pull)
	local wish = ahead * flat:Dot(look) + aside * flat:Dot(right)
	return if wish.Magnitude > 1 then wish.Unit else wish
end

-- The velocity of the next step. `gap`: studs from the middle of the avatar to the floor of this pull, nil in the air.
function SideGravity.velocity(
	velocity: Vector3,
	pull: Vector3,
	wish: Vector3,
	gap: number?,
	ramp: number,
	deltaTime: number,
	airSpeed: number,
	airAcceleration: number,
	cap: number,
	config: GravityConfig.MotionConfig,
	run: GravityConfig.RunConfig?
): Vector3
	local along = velocity:Dot(pull)
	local across = velocity - pull * along
	if gap and along > -1 then
		local settle = math.clamp((gap - SideGravity.STAND) * GAIN, -GAIN_CAP, GAIN_CAP)
		local speed = if run then run.Speed else config.WalkSpeed
		local change = if wish.Magnitude > 0.05 then (if run then run.Acceleration else 200) else (if run then run.Braking else 200)
		return GravityMotion.approach(across, wish * speed, change * deltaTime) + pull * settle
	end
	local fall = if along > cap then math.max(cap, along - config.BrakeAcceleration * deltaTime) else math.min(cap, along + config.RiseAcceleration * ramp * deltaTime)
	local wanted = GravityMotion.airWanted(across, wish, airSpeed, if run then run.AirBleed else nil, deltaTime)
	return GravityMotion.approach(across, wanted, airAcceleration * deltaTime) + pull * fall
end

return SideGravity
