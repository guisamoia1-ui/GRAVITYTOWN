--!strict
-- GearText: what a piece of equipment changes for this courier, in words and numbers. Every number comes from the same
-- functions the server uses (Gear, GearStats, CargoRules), so the shop can never promise something else.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CargoRules = require(GravityTown:WaitForChild("CargoRules"))
local Gear = require(GravityTown:WaitForChild("Gear"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))

export type Change = { label: string, before: string, after: string, better: boolean }

local FIELDS = { "AirControl", "AnchorRange", "AnchorCooldown", "RiseSpeedCap", "AirSpeed" }
local LESS_IS_MORE = { AnchorCooldown = true, impact = true }

local GearText = {}

local function percent(value: number): string
	return `{math.floor(value * 100 + 0.5)}%`
end

local function plain(value: number): string
	return if value % 1 == 0 then tostring(value) else string.format("%.2f", value)
end

-- What putting this piece on would change, or what it changes now when it is worn (compared with an empty slot).
function GearText.changes(loadout: Gear.Loadout, gearId: string): { Change }
	local item = Gear.List[gearId]
	local before, after = table.clone(loadout), table.clone(loadout)
	if Gear.isWorn(loadout, gearId) then
		before[item.slot] = nil
	end
	after[item.slot] = gearId
	local list: { Change } = {}
	local function compare(field: string, a: number, b: number, write: (number) -> string)
		if math.abs(a - b) > 1e-6 then
			table.insert(list, { label = UptownStrings.get(`stat.{field}`), before = write(a), after = write(b), better = (b > a) ~= (LESS_IS_MORE[field] == true) })
		end
	end
	local a, b = Gear.stats(before) :: any, Gear.stats(after) :: any
	for _, field in FIELDS do
		compare(field, a[field], b[field], if field == "AirControl" then percent else plain)
	end
	compare("impact", CargoRules.loss(Gear.impact(before)), CargoRules.loss(Gear.impact(after)), function(value)
		return `-{plain(value)}`
	end)
	local heavy = CargoRules.HEAVY_CONTROL
	local function loaded(worn: Gear.Loadout): number
		local stats = Gear.stats(worn, heavy)
		return stats.CargoControl
	end
	compare("heavy", loaded(before), loaded(after), percent)
	return list
end

return GearText
