--!strict
-- Regions: the two halves of the city, and nothing but their names: where a courier of each side starts and which
-- districts are theirs. Pure data, at the bottom of everything. What belongs to a side lives with its own kind and is
-- asked for by faction: Licenses.of, Chapter.pagesOf, FirstShift.of, Gear.orderOf, CityMap.districtsOf.
--
-- A courier has one faction, chosen once (server/Arrival) and kept by the profile. Whoever has none in a record or in a
-- state is a courier of Uptown: that is what everybody was before there was a choice.

export type Region = {
	id: string, -- also the name of the faction in a profile and of its Reputation
	home: string, -- the ward where everybody of this side arrives
	firstTerminal: string, -- where a courier without any delivery is sent
	checkpoint: string, -- the Id of the SpawnLocation where they arrive; Back to Safety leads there until another one was touched
	districts: { string }, -- in the order of the map
}

local Regions = {}

Regions.DEFAULT = "UPTOWN"
Regions.Order = { "UPTOWN", "DOWNTOWN" }

Regions.List = {
	UPTOWN = {
		id = "UPTOWN",
		home = "CLOCKGATE",
		firstTerminal = "DISPATCH_GROUND",
		checkpoint = "CP_GROUND",
		districts = { "OLD_UPTOWN", "UPPER_DISTRICT", "HANGING_GARDENS", "CLOUD_HARBOR", "SKY_CAPITAL" },
	},
	DOWNTOWN = {
		id = "DOWNTOWN",
		home = "DROPGATE",
		firstTerminal = "UNDERCOUNTER",
		checkpoint = "DROPGATE_ARRIVAL",
		districts = { "SCRAPMARKET", "RUST_DISTRICT", "BLACK_RAIL", "THE_HOLLOWS" },
	},
} :: { [string]: Region }

local ofDistrict: { [string]: string } = {}
for id, region in Regions.List do
	for _, district in region.districts do
		ofDistrict[district] = id
	end
end

-- May this name be a faction? Only the exact names above.
function Regions.isFaction(value: any): boolean
	return type(value) == "string" and Regions.List[value] ~= nil
end

function Regions.of(faction: string?): Region
	return Regions.List[faction or Regions.DEFAULT] or Regions.List[Regions.DEFAULT]
end

-- The side a district belongs to.
function Regions.ofDistrict(district: string): string
	return ofDistrict[district] or Regions.DEFAULT
end

return Regions
