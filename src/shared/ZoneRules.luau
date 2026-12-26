--!strict
-- ZoneRules: pure geometry for stable zones and world limits.

local GravityConfig = require(script.Parent.GravityConfig)

export type Zone = {
	cframe: CFrame,
	size: Vector3,
}

export type BoundsReason = "TOO_LOW" | "TOO_HIGH" | "TOO_FAR"

local ZoneRules = {}

function ZoneRules.contains(zone: Zone, point: Vector3): boolean
	local localPoint = zone.cframe:PointToObjectSpace(point)
	local half = zone.size / 2
	return math.abs(localPoint.X) <= half.X and math.abs(localPoint.Y) <= half.Y and math.abs(localPoint.Z) <= half.Z
end

function ZoneRules.containsAny(zones: { Zone }, point: Vector3): boolean
	for _, zone in zones do
		if ZoneRules.contains(zone, point) then
			return true
		end
	end
	return false
end

-- nil while inside the limits. A position that is not a number also counts as outside.
function ZoneRules.outOfBounds(point: Vector3, bounds: GravityConfig.BoundsConfig): BoundsReason?
	if not (point.Y >= bounds.MinY) then
		return "TOO_LOW"
	elseif not (point.Y <= bounds.MaxY) then
		return "TOO_HIGH"
	elseif not (math.abs(point.X) <= bounds.HalfX and math.abs(point.Z) <= bounds.HalfZ) then
		return "TOO_FAR"
	end
	return nil
end

return ZoneRules
