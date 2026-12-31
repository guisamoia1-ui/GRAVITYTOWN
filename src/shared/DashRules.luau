--!strict
-- DashRules: the short burst of the harness. Pure. A dash is a speed along one flat way for a moment, never a change of
-- place: whatever is solid stops it like any run. In the air it can be done once until the avatar has held on to something
-- again (a floor, an anchor, a ledge), so it corrects a flight and never replaces the ground.

local GravityConfig = require(script.Parent.GravityConfig)

type Config = GravityConfig.DashConfig

local DashRules = {}

local FLAT = Vector3.new(1, 0, 1)

-- Why a press does nothing now, or nil when it may begin. `spent`: the one of this flight is used up.
function DashRules.refusal(now: number, readyAt: number, spent: boolean, grounded: boolean): string?
	if now < readyAt then
		return "DASH_WAIT"
	elseif spent and not grounded then
		return "DASH_SPENT"
	end
	return nil
end

-- Where to: the stick, or straight ahead without one. Always a flat unit vector.
function DashRules.way(stick: Vector3, look: Vector3): Vector3
	local flat = stick * FLAT
	if flat.Magnitude < 0.15 then
		flat = look * FLAT
	end
	return if flat.Magnitude < 1e-3 then Vector3.new(0, 0, -1) else flat.Unit
end

-- The speed `since` seconds after it began: hard at first, then giving way. `cargo` is GearStats.CargoControl.
function DashRules.speed(since: number, grounded: boolean, cargo: number, config: Config): number
	local share = math.clamp(since / config.Seconds, 0, 1)
	local speed = config.Speed + (config.EndSpeed - config.Speed) * share
	local load = 1 - (1 - math.clamp(cargo, 0, 1)) * config.LoadShare
	return speed * load * (if grounded then config.GroundShare else 1)
end

-- How far an empty-handed dash goes in the open air.
function DashRules.reach(config: Config): number
	return (config.Speed + config.EndSpeed) / 2 * config.Seconds
end

-- Whether an attack finds nobody: during the burst, and for a breath after it.
function DashRules.evades(now: number, dashUntil: number, config: Config): boolean
	return dashUntil > 0 and now <= dashUntil + config.EvadeSeconds and now >= dashUntil - config.Seconds - 0.05
end

return DashRules
