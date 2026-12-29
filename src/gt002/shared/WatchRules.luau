--!strict
-- WatchRules: what the machine of the salvage yard does, as pure functions. It walks its round, looks along the floor, and
-- takes back whatever is carried in front of it, after a warning that is long enough to answer. It never touches a courier.
--
--   PATROL -> ALERT (red lamp, WindUp) -> REACH -> REST -> PATROL
--                \-> STUNNED (a shield held up at the reach, or a tether) -> PATROL

local FieldConfig = require(script.Parent.FieldConfig)

local YARD = FieldConfig.Yard

export type Mode = "PATROL" | "ALERT" | "REST" | "STUNNED"
export type Watch = { mode: Mode, till: number, target: string? }
export type Seen = { key: string, offset: Vector3, carries: boolean, shielded: boolean } -- `offset` from the machine's foot to the courier's

local WatchRules = {}

function WatchRules.new(): Watch
	return { mode = "PATROL", till = 0, target = nil }
end

function WatchRules.sees(seen: Seen, reach: number): boolean
	local flat = Vector3.new(seen.offset.X, 0, seen.offset.Z).Magnitude
	return seen.carries and flat <= reach and math.abs(seen.offset.Y) <= YARD.SightHeight
end

local function nearest(couriers: { Seen }): Seen?
	local best: Seen?, far = nil, math.huge
	for _, seen in couriers do
		local distance = seen.offset.Magnitude
		if WatchRules.sees(seen, YARD.SightStuds) and distance < far then
			best, far = seen, distance
		end
	end
	return best
end

-- Returns what happened and to whom: ALERT, TOOK (the target loses what it carries), BLOCKED, MISSED, WALK.
function WatchRules.step(watch: Watch, now: number, couriers: { Seen }): (string?, string?)
	if watch.mode == "PATROL" then
		local seen = nearest(couriers)
		if seen then
			watch.mode, watch.till, watch.target = "ALERT", now + YARD.WindUp, seen.key
			return "ALERT", seen.key
		end
	elseif now >= watch.till then
		local target = watch.target
		watch.target = nil
		if watch.mode == "ALERT" then
			for _, seen in couriers do
				if seen.key == target and WatchRules.sees(seen, YARD.ReachStuds) then
					if seen.shielded then
						watch.mode, watch.till = "STUNNED", now + YARD.StunSeconds
						return "BLOCKED", target
					end
					watch.mode, watch.till = "REST", now + YARD.RestSeconds
					return "TOOK", target
				end
			end
			watch.mode, watch.till = "REST", now + YARD.RestSeconds / 2
			return "MISSED", target
		end
		watch.mode = "PATROL"
		return "WALK", nil
	end
	return nil, nil
end

-- A tether caught it.
function WatchRules.stun(watch: Watch, now: number): boolean
	if watch.mode == "STUNNED" then
		return false
	end
	watch.mode, watch.till, watch.target = "STUNNED", now + YARD.StunSeconds, nil
	return true
end

return WatchRules
