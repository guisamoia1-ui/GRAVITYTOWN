--!strict
-- FieldMotion: where a thing of the field is at a moment, from its attributes and the shared time. Server and client ask
-- the same function, so what is in reach is what is seen, and nothing has to be sent while something moves. Pure, except
-- that `at` reads the attributes of a part.
--
--   (none)  where the part is
--   LIFT    the car of a Carriage
--   WALK    along a straight line: From, To, StartAt, Duration; it looks where it goes, or along Yaw
--   PAGE    on the floor while gravity is DOWN and under the net while it is UP: Rise studs higher
--   SWAY    hangs from where the part is and swings: Swing degrees, less of it the higher Calm is (0 to 1); it lifts by Rise
--           while gravity is UP

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local Carriage = require(GravityLab:WaitForChild("Carriage"))

local FieldMotion = {}

local TURN_SECONDS = 1.6 -- a page needs this long from the floor to the net

function FieldMotion.walk(from: Vector3, to: Vector3, startAt: number, duration: number, now: number): Vector3
	return if duration <= 0 then to else from:Lerp(to, math.clamp((now - startAt) / duration, 0, 1))
end

-- How far up a page is, from 0 to 1. `clock` is GravityState.resolve(now).
function FieldMotion.risen(clock: { phase: string, elapsed: number }?): number
	if clock == nil then
		return 0
	end
	local share = math.clamp(clock.elapsed / TURN_SECONDS, 0, 1)
	share = share * share * (3 - 2 * share)
	return if clock.phase == "UP" then share else 1 - share
end

function FieldMotion.at(part: BasePart, now: number, clock: any): CFrame
	local motion = part:GetAttribute("Motion")
	if motion == "LIFT" then
		local trip = Carriage.read(part)
		return if trip then CFrame.new(Carriage.floorAt(trip, now)) else part.CFrame
	elseif motion == "WALK" then
		local from, to = part:GetAttribute("From"), part:GetAttribute("To")
		local startAt, duration, yaw = part:GetAttribute("StartAt"), part:GetAttribute("Duration"), part:GetAttribute("Yaw")
		if typeof(from) == "Vector3" and typeof(to) == "Vector3" and type(startAt) == "number" and type(duration) == "number" then
			return CFrame.new(FieldMotion.walk(from, to, startAt, duration, now)) * CFrame.Angles(0, if type(yaw) == "number" then yaw else 0, 0)
		end
	elseif motion == "PAGE" then
		local rise = part:GetAttribute("Rise")
		return part.CFrame + Vector3.new(0, FieldMotion.risen(clock) * (if type(rise) == "number" then rise else 0), 0)
	elseif motion == "SWAY" then
		local rise, swing, calm = part:GetAttribute("Rise"), part:GetAttribute("Swing"), part:GetAttribute("Calm")
		local wild = if type(swing) == "number" and type(calm) == "number" then math.rad(swing) * (1 - calm) else 0
		local lift = Vector3.new(0, FieldMotion.risen(clock) * (if type(rise) == "number" then rise else 0), 0)
		return (part.CFrame + lift) * CFrame.Angles(math.sin(now * 0.83) * wild, math.sin(now * 0.31) * wild * 2, math.sin(now * 1.07 + 1) * wild)
	end
	return part.CFrame
end

return FieldMotion
