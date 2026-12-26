--!strict
-- CityMap: the stable ids of Uptown's districts and wards, and how far each one is built. Contracts, licences, signs
-- and the skyline refer to a place by its id, so a silhouette can become a real ward without changing anything else.
-- The plan behind it: world/UPTOWN_TOPOLOGY.md. A name here is a proposal until its ward is PLAYABLE_OPEN.

export type Status = "HORIZON_ONLY" | "PLANNED" | "BLOCKOUT" | "PLAYABLE_LOCKED" | "PLAYABLE_OPEN"
export type Ward = { id: string, district: string, status: Status, license: string? }

local CityMap = {}

CityMap.Districts = { "OLD_UPTOWN", "UPPER_DISTRICT", "HANGING_GARDENS", "CLOUD_HARBOR", "SKY_CAPITAL" }

CityMap.Wards = {
	CLOCKGATE = { id = "CLOCKGATE", district = "OLD_UPTOWN", status = "PLAYABLE_OPEN" },
	TANNERS_STEPS = { id = "TANNERS_STEPS", district = "OLD_UPTOWN", status = "HORIZON_ONLY" },
	TRAMSHED = { id = "TRAMSHED", district = "OLD_UPTOWN", status = "HORIZON_ONLY" },
	MILLRACE = { id = "MILLRACE", district = "OLD_UPTOWN", status = "HORIZON_ONLY" },
	ROOFLINE = { id = "ROOFLINE", district = "UPPER_DISTRICT", status = "PLANNED", license = "CERTIFIED" },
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
} :: { [string]: Ward }

-- Can a courier be sent there today?
function CityMap.isOpen(wardId: string): boolean
	local ward = CityMap.Wards[wardId]
	return ward ~= nil and ward.status == "PLAYABLE_OPEN"
end

return CityMap
