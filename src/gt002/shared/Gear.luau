--!strict
-- Gear: the one catalogue of equipment. What each piece costs, who may wear it, where on the body it sits, what it does
-- and what it takes in return. Pure. Owning a piece (Ledger.Account.upgrades) and wearing it (loadout) are two things.
--
-- One piece for each slot, so nothing adds up. All of it is bought with Credits, and no contract, licence or errand asks
-- for any of it. A new piece is one more entry here, its words (gear.<ID>...) and the counter that sells it (`shop` of a
-- counter in Wards/<ID>.luau). The numbers are hypotheses of GT-U06; the limits they must keep are in GearStats.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearStats = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GearStats"))

export type Slot = "CONTROL" | "ANCHOR" | "CARGO" | "CORE"
export type Item = {
	id: string,
	slot: Slot,
	price: number,
	license: string?, -- needed to buy it
	motion: { [string]: number }, -- fields of GearStats.Stats
	impact: number?, -- multiplier of what a hard landing takes from a fragile cargo
	heavyControl: number?, -- CargoControl under a heavy cargo, instead of CargoRules.HEAVY_CONTROL
	asset: string, -- its model
	faction: string?, -- the side that makes and sells it (Regions); UPTOWN when left out
}
export type Loadout = { [string]: string } -- slot -> id

local Gear = {}

Gear.Slots = { "CONTROL", "ANCHOR", "CARGO", "CORE" } :: { Slot } -- wrist, waist, back, chest
Gear.Order = { "MK2", "LINEKEEPER", "MK3", "FRAGILE_CRADLE", "FREIGHT_HARNESS", "WINDRUNNER" } -- of Uptown

Gear.List = {
	MK2 = { id = "MK2", slot = "CONTROL", price = 300, motion = { AirControl = 1.15 }, asset = "GearMk2" },
	LINEKEEPER = { id = "LINEKEEPER", slot = "ANCHOR", price = 650, license = "CERTIFIED", motion = { AnchorRange = 15, AnchorCooldown = 0.65 }, asset = "GearLinekeeper" },
	MK3 = { id = "MK3", slot = "CONTROL", price = 1100, license = "GARDEN_RUNNER", motion = { AirControl = 1.3 }, asset = "GearMk3" },
	FRAGILE_CRADLE = { id = "FRAGILE_CRADLE", slot = "CARGO", price = 1300, license = "GARDEN_RUNNER", motion = {}, impact = 0.5, asset = "GearCradle" },
	FREIGHT_HARNESS = { id = "FREIGHT_HARNESS", slot = "CARGO", price = 1800, license = "HARBOR_COURIER", motion = {}, heavyControl = 0.9, asset = "GearFreight" },
	WINDRUNNER = { id = "WINDRUNNER", slot = "CORE", price = 2800, license = "CAPITAL_COURIER", motion = { RiseSpeedCap = 30, AirSpeed = 18 }, asset = "GearWindrunner" },

	-- Downtown: the same places on the body and the same numbers, from another workshop.
	SCRAP_DIAL = { id = "SCRAP_DIAL", faction = "DOWNTOWN", slot = "CONTROL", price = 300, motion = { AirControl = 1.15 }, asset = "GearScrapDial" },
	RIVETLINE = { id = "RIVETLINE", faction = "DOWNTOWN", slot = "ANCHOR", price = 650, license = "SMUGGLER", motion = { AnchorRange = 15, AnchorCooldown = 0.65 }, asset = "GearRivetline" },
	DUAL_COIL = { id = "DUAL_COIL", faction = "DOWNTOWN", slot = "CONTROL", price = 1100, license = "FREERUNNER", motion = { AirControl = 1.3 }, asset = "GearDualCoil" },
	SHOCK_CRATE = { id = "SHOCK_CRATE", faction = "DOWNTOWN", slot = "CARGO", price = 1300, license = "FREERUNNER", motion = {}, impact = 0.5, asset = "GearShockCrate" },
	RAIL_HARNESS = { id = "RAIL_HARNESS", faction = "DOWNTOWN", slot = "CARGO", price = 1800, license = "ENFORCER", motion = {}, heavyControl = 0.9, asset = "GearRailHarness" },
	TETHER_CORE = { id = "TETHER_CORE", faction = "DOWNTOWN", slot = "CORE", price = 2800, license = "UNDERLORD", motion = { RiseSpeedCap = 30, AirSpeed = 18 }, asset = "GearTether" },
} :: { [string]: Item }

local DOWNTOWN = { "SCRAP_DIAL", "RIVETLINE", "DUAL_COIL", "SHOCK_CRATE", "RAIL_HARNESS", "TETHER_CORE" }

-- The pieces of one side, in the order of the catalogue.
function Gear.orderOf(faction: string?): { string }
	return if faction == "DOWNTOWN" then DOWNTOWN else Gear.Order
end

function Gear.isOf(item: Item, faction: string?): boolean
	return (item.faction or "UPTOWN") == (faction or "UPTOWN")
end

-- Only what may be worn: known pieces, each in its own slot, that this courier owns. What is dropped here stays owned.
function Gear.sanitize(loadout: any, owned: { [string]: boolean }): Loadout
	local clean: Loadout = {}
	for _, slot in Gear.Slots do
		local id = if type(loadout) == "table" then loadout[slot] else nil
		local item = if type(id) == "string" then Gear.List[id] else nil
		if item and item.slot == slot and owned[item.id] then
			clean[slot] = item.id
		end
	end
	return clean
end

function Gear.isWorn(loadout: Loadout?, id: string): boolean
	local item = Gear.List[id]
	return item ~= nil and loadout ~= nil and loadout[item.slot] == id
end

local function worn(loadout: Loadout, slot: Slot): Item?
	local id = loadout[slot]
	local item = if id then Gear.List[id] else nil
	return if item and item.slot == slot then item else nil
end

-- What this loadout does to the avatar's motion. `heavyControl` is what a heavy cargo leaves of the control while one is
-- carried (CargoRules), nil otherwise.
-- `assist`: what is left of the steering in the air while the stabilizer S0 is off (StabilizerRules.LOOSE_CONTROL).
function Gear.stats(loadout: Loadout, heavyControl: number?, assist: number?): GearStats.Stats
	local values: { [string]: any } = {}
	for _, slot in Gear.Slots do
		local item = worn(loadout, slot)
		for field, value in if item then item.motion else {} do
			values[field] = value
		end
	end
	if heavyControl then
		local frame = worn(loadout, "CARGO")
		values.CargoControl = if frame and frame.heavyControl then frame.heavyControl else heavyControl
	end
	if assist then
		values.AirControl = (values.AirControl or 1) * assist
	end
	return GearStats.of(values)
end

-- What is left of the damage of a hard landing.
function Gear.impact(loadout: Loadout): number
	local cradle = worn(loadout, "CARGO")
	return if cradle and cradle.impact then math.clamp(cradle.impact, 0, 1) else 1
end

return Gear
