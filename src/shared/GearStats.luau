--!strict
-- GearStats: the few numbers of one avatar's own motion that equipment and cargo may change. Pure, except that read and
-- write use the attributes of an avatar's root.
--
-- The server writes them; server and prediction read them here, so both always move the avatar by the same numbers. What
-- is missing, no number, NaN or infinite counts as the plain value; what is out of range counts as the nearest allowed
-- one. The gravity cycle, Workspace.Gravity, the fall cap and the rules of an anchor are not in this list on purpose.

local GravityConfig = require(script.Parent.GravityConfig)

export type Stats = {
	AirControl: number, -- multiplier of Motion.AirAcceleration
	CargoControl: number, -- a second one, applied after the first was clamped: a heavy cargo always weighs
	AnchorRange: number,
	AnchorCooldown: number,
	RiseSpeedCap: number, -- in UP only
	AirSpeed: number,
}

type Limit = { attribute: string, base: number, min: number, max: number }

local GearStats = {}

GearStats.Limits = {
	AirControl = { attribute = "GT_AirControl", base = 1, min = 1, max = 1.5 },
	CargoControl = { attribute = "GT_CargoControl", base = 1, min = 0.5, max = 1 },
	AnchorRange = { attribute = "GT_AnchorRange", base = GravityConfig.Anchor.Range, min = GravityConfig.Anchor.Range, max = 15 },
	AnchorCooldown = { attribute = "GT_AnchorCooldown", base = GravityConfig.Anchor.CooldownSeconds, min = GravityConfig.Anchor.CooldownSeconds, max = 1 },
	RiseSpeedCap = { attribute = "GT_RiseSpeedCap", base = GravityConfig.Motion.RiseSpeedCap, min = GravityConfig.Motion.RiseSpeedCap, max = 30 },
	AirSpeed = { attribute = "GT_AirSpeed", base = GravityConfig.Motion.AirSpeed, min = 16, max = GravityConfig.Motion.AirSpeed },
} :: { [string]: Limit }

-- One number, made safe.
function GearStats.clean(field: string, value: any): number
	local limit = GearStats.Limits[field]
	if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
		return limit.base
	end
	return math.clamp(value, limit.min, limit.max)
end

-- Every number of an avatar; `values` may hold some, all or none of them.
function GearStats.of(values: { [string]: any }?): Stats
	local stats = {}
	for field in GearStats.Limits do
		stats[field] = GearStats.clean(field, if values then values[field] else nil)
	end
	return stats :: any
end

-- What holds for this avatar now. nil is an avatar without any equipment.
function GearStats.read(root: Instance?): Stats
	local stats = {}
	for field, limit in GearStats.Limits do
		stats[field] = GearStats.clean(field, if root then root:GetAttribute(limit.attribute) else nil)
	end
	return stats :: any
end

-- Server only.
function GearStats.write(root: Instance, stats: Stats)
	for field, limit in GearStats.Limits do
		local value = GearStats.clean(field, (stats :: any)[field])
		if root:GetAttribute(limit.attribute) ~= value then
			root:SetAttribute(limit.attribute, value)
		end
	end
end

return GearStats
