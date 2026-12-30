--!strict
-- CargoSway: the box on the back is a thing with weight. It leans against every start, stop and turn, settles after a
-- landing and jumps when the landing was too hard for it. Only drawn, only here: the server's box never moves.

local GuiService = game:GetService("GuiService")

export type Sway = { lean: Vector3, speed: Vector3, weld: Weld?, seat: CFrame? }

local STIFF, DAMPING = 130, 13 -- a box that comes to rest in half a second
local LEAN = 0.0022 -- radians for every stud/s² of the avatar
local MOST = 0.13 -- radians; more would go through the back
local SINK = 0.1 -- studs, of a landing that bends the knees all the way
local KICK = 2.6 -- radians/s, what a hurt box gets

local CargoSway = {}

function CargoSway.new(): Sway
	return { lean = Vector3.zero, speed = Vector3.zero, weld = nil, seat = nil }
end

-- `lean` is X: forwards, Y: down, Z: sideways. A spring in small even steps, so a slow frame cannot make it fly.
function CargoSway.advance(sway: Sway, wanted: Vector3, deltaTime: number)
	local left = math.min(deltaTime, 0.1)
	while left > 0 do
		local step = math.min(left, 1 / 120)
		sway.speed += ((wanted - sway.lean) * STIFF - sway.speed * DAMPING) * step
		sway.lean += sway.speed * step
		left -= step
	end
	local limit = Vector3.new(MOST, SINK, MOST)
	sway.lean = sway.lean:Max(-limit):Min(limit)
end

function CargoSway.wanted(pull: Vector3, dip: number): Vector3
	return Vector3.new(math.clamp(pull.Z * LEAN, -MOST, MOST), SINK * dip, math.clamp(-pull.X * LEAN, -MOST, MOST))
end

local function weldOf(rig: Instance?): Weld?
	local origin = rig and rig:IsA("Model") and rig.PrimaryPart
	local weld = origin and origin:FindFirstChild("LimbWeld")
	return if weld and weld:IsA("Weld") then weld else nil
end

-- One frame. `pull` is the acceleration as the avatar feels it (its own axes), `dip` how deep the knees are bent.
function CargoSway.step(sway: Sway, rig: Instance?, pull: Vector3, dip: number, deltaTime: number)
	local weld = weldOf(rig)
	if weld ~= sway.weld then
		sway.weld, sway.seat = weld, if weld then weld.C0 else nil
		sway.lean, sway.speed = Vector3.zero, Vector3.zero
	end
	if weld == nil or sway.seat == nil then
		return
	end
	CargoSway.advance(sway, if GuiService.ReducedMotionEnabled then Vector3.zero else CargoSway.wanted(pull, dip), deltaTime)
	local lean = sway.lean
	weld.C0 = sway.seat * CFrame.new(0, -lean.Y, 0) * CFrame.Angles(lean.X, 0, lean.Z)
end

function CargoSway.kick(sway: Sway)
	if not GuiService.ReducedMotionEnabled then
		sway.speed += Vector3.new(KICK, KICK * 0.6, KICK * (if math.random() < 0.5 then -0.7 else 0.7))
	end
end

return CargoSway
