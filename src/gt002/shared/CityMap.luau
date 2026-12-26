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
	ROOFLINE = { id = "ROOFLINE", district = "UPPER_DISTRICT", status = "PLANNED", license = "CERTIFIED" },
	GLASSHOUSE_TERRACES = { id = "GLASSHOUSE_TERRACES", district = "HANGING_GARDENS", status = "HORIZON_ONLY" },
	LONG_PIER = { id = "LONG_PIER", district = "CLOUD_HARBOR", status = "HORIZON_ONLY" },
	WHITE_STAIRS = { id = "WHITE_STAIRS", district = "SKY_CAPITAL", status = "HORIZON_ONLY" },
} :: { [string]: Ward }

-- Can a courier be sent there today?
function CityMap.isOpen(wardId: string): boolean
	local ward = CityMap.Wards[wardId]
	return ward ~= nil and ward.status == "PLAYABLE_OPEN"
end

return CityMap
