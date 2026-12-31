--!strict
-- CityMap: the stable ids of the city's districts and wards, and how far each one is built. Contracts, licences, signs
-- and the skyline refer to a place by its id, so a silhouette can become a real ward without changing anything else.
-- The plans behind it: world/UPTOWN_TOPOLOGY.md and world/DOWNTOWN_TOPOLOGY.md. A name here is a proposal until its ward is PLAYABLE_OPEN, and a ward is
-- only that when it was built: a plan that passed the checks, and a module in Wards with work and a way back.

local Realm = require(script.Parent.Realm)
local Regions = require(script.Parent.Regions)
local Wards = require(script.Parent.Wards)

export type Status = "HORIZON_ONLY" | "PLANNED" | "BLOCKOUT" | "PLAYABLE_LOCKED" | "PLAYABLE_OPEN"
export type Ward = { id: string, district: string, status: Status, region: string } -- `region` follows from the district

local CityMap = {}

CityMap.Districts = {} :: { string }
for _, id in Regions.Order :: { string } do
	for _, district in Regions.List[id].districts do
		table.insert(CityMap.Districts, district)
	end
end
for _, district in Regions.NeutralDistricts do
	table.insert(CityMap.Districts, district)
end

local wards: any = {
	CLOCKGATE = { id = "CLOCKGATE", district = "OLD_UPTOWN", status = "PLAYABLE_OPEN" },
	TANNERS_STEPS = { id = "TANNERS_STEPS", district = "OLD_UPTOWN", status = "HORIZON_ONLY" },
	TRAMSHED = { id = "TRAMSHED", district = "OLD_UPTOWN", status = "HORIZON_ONLY" },
	MILLRACE = { id = "MILLRACE", district = "OLD_UPTOWN", status = "HORIZON_ONLY" },
	ROOFLINE = { id = "ROOFLINE", district = "UPPER_DISTRICT", status = "PLANNED" },
	CHIMNEY_ROW = { id = "CHIMNEY_ROW", district = "UPPER_DISTRICT", status = "HORIZON_ONLY" },
	KITE_GREEN = { id = "KITE_GREEN", district = "UPPER_DISTRICT", status = "HORIZON_ONLY" },
	GLASSHOUSE_TERRACES = { id = "GLASSHOUSE_TERRACES", district = "HANGING_GARDENS", status = "HORIZON_ONLY" },
	APOTHECARY_WALK = { id = "APOTHECARY_WALK", district = "HANGING_GARDENS", status = "HORIZON_ONLY" },
	WATERSTAIR = { id = "WATERSTAIR", district = "HANGING_GARDENS", status = "HORIZON_ONLY" },
	LONG_PIER = { id = "LONG_PIER", district = "CLOUD_HARBOR", status = "HORIZON_ONLY" },
	RIGGERS_REST = { id = "RIGGERS_REST", district = "CLOUD_HARBOR", status = "HORIZON_ONLY" },
	BONDED_STORES = { id = "BONDED_STORES", district = "CLOUD_HARBOR", status = "HORIZON_ONLY" },
	WHITE_STAIRS = { id = "WHITE_STAIRS", district = "SKY_CAPITAL", status = "HORIZON_ONLY" },
	ARCHIVE_HILL = { id = "ARCHIVE_HILL", district = "SKY_CAPITAL", status = "HORIZON_ONLY" },
	OBSERVATORY_QUAY = { id = "OBSERVATORY_QUAY", district = "SKY_CAPITAL", status = "HORIZON_ONLY" },
	GRAVITY_INSTITUTE = { id = "GRAVITY_INSTITUTE", district = "SKY_CAPITAL", status = "PLANNED" },

	DROPGATE = { id = "DROPGATE", district = "SCRAPMARKET", status = "PLANNED" },
	TIN_BAZAAR = { id = "TIN_BAZAAR", district = "SCRAPMARKET", status = "PLANNED" },
	RIVET_YARD = { id = "RIVET_YARD", district = "SCRAPMARKET", status = "PLANNED" },
	FURNACE_ROW = { id = "FURNACE_ROW", district = "RUST_DISTRICT", status = "PLANNED" },
	COPPER_SUMP = { id = "COPPER_SUMP", district = "RUST_DISTRICT", status = "PLANNED" },
	ROPEWORKS = { id = "ROPEWORKS", district = "RUST_DISTRICT", status = "PLANNED" },
	SWITCHYARD = { id = "SWITCHYARD", district = "BLACK_RAIL", status = "PLANNED" },
	IRON_SPAN = { id = "IRON_SPAN", district = "BLACK_RAIL", status = "PLANNED" },
	FREIGHT_VAULTS = { id = "FREIGHT_VAULTS", district = "BLACK_RAIL", status = "PLANNED" },
	LANTERN_WARD = { id = "LANTERN_WARD", district = "THE_HOLLOWS", status = "PLANNED" },
	DEEP_FOUNDRY = { id = "DEEP_FOUNDRY", district = "THE_HOLLOWS", status = "PLANNED" },
	ECHO_ARCHIVE = { id = "ECHO_ARCHIVE", district = "THE_HOLLOWS", status = "PLANNED" },

	BRIDGE_MARKET = { id = "BRIDGE_MARKET", district = "THE_DIVIDE", status = "PLANNED" },
	INSPECTION_BRIDGE = { id = "INSPECTION_BRIDGE", district = "THE_DIVIDE", status = "PLANNED" },
	LIFT_EXCHANGE = { id = "LIFT_EXCHANGE", district = "THE_DIVIDE", status = "PLANNED" },
}
if not Realm.Downtown then -- what this build does not hold is on no map
	for id, ward in table.clone(wards) do
		if Regions.ofDistrict(ward.district) ~= "UPTOWN" and not (Realm.Divide and ward.district == "THE_DIVIDE") then
			wards[id] = nil
		end
	end
end
for _, ward in wards do
	ward.region = Regions.ofDistrict(ward.district)
end
CityMap.Wards = wards :: { [string]: Ward }

for _, ward in Wards.list do
	local entry = CityMap.Wards[ward.id]
	assert(entry and entry.district == ward.district, `the ward {ward.id} is not on the map of its district`)
	entry.status = "PLAYABLE_OPEN"
end

-- Can a courier be sent there today?
function CityMap.isOpen(wardId: string): boolean
	local ward = CityMap.Wards[wardId]
	return ward ~= nil and ward.status == "PLAYABLE_OPEN"
end

-- The wards that are open and all of them, on one side of the city or on both.
function CityMap.countOpen(region: string?): (number, number)
	local open, all = 0, 0
	for _, ward in CityMap.Wards do
		if region == nil or ward.region == region then
			all += 1
			open += if ward.status == "PLAYABLE_OPEN" then 1 else 0
		end
	end
	return open, all
end

-- The region in which a ward lies: one of the two sides, or NEUTRAL.
function CityMap.regionOf(wardId: string?): string?
	local ward = if wardId then CityMap.Wards[wardId] else nil
	return if ward then ward.region else nil
end

return CityMap
