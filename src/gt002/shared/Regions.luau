--!strict
-- Regions: the two halves of the city, and nothing but their names: where a courier of each side starts and which
-- districts are theirs. Pure data, at the bottom of everything. What belongs to a side lives with its own kind and is
-- asked for by faction: Licenses.of, Chapter.pagesOf, FirstShift.of, Gear.orderOf, CityMap.districtsOf.
--
-- A courier has one faction, chosen once (server/Arrival) and kept by the profile. Whoever has none in a record or in a
-- state is a courier of Uptown: that is what everybody was before there was a choice.
--
-- A region is a place and a faction is somebody's side: two different things. The Divide is the third region and nobody's
-- side (NEUTRAL): both may walk and work there, what is earned there counts for one's own side, and it can never be chosen,
-- joined or have a reputation. Where a courier may go and work is only decided by mayVisit.

export type Region = {
	id: string, -- also the name of the faction in a profile and of its Reputation
	home: string, -- the ward where everybody of this side arrives
	firstTerminal: string, -- where a courier without any delivery is sent
	checkpoint: string, -- the Id of the SpawnLocation where they arrive; Back to Safety leads there until another one was touched
	districts: { string }, -- in the order of the map
}

local Realm = require(script.Parent.Realm)

local Regions = {}

Regions.DEFAULT = "UPTOWN"
Regions.Order = if Realm.Downtown then { "UPTOWN", "DOWNTOWN" } else { "UPTOWN" } -- the sides that are built
Regions.NEUTRAL = "NEUTRAL"
Regions.NeutralDistricts = if Realm.Divide then { "THE_DIVIDE" } else {}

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
ofDistrict.THE_DIVIDE = Regions.NEUTRAL

-- May this name be a faction? Only the exact names above.
function Regions.isFaction(value: any): boolean
	return type(value) == "string" and Regions.List[value] ~= nil
end

function Regions.of(faction: string?): Region
	return Regions.List[faction or Regions.DEFAULT] or Regions.List[Regions.DEFAULT]
end

-- The region a district lies in, NEUTRAL included. A district that nobody knows is a mistake in the data, never Uptown.
function Regions.ofDistrict(district: string): string
	return ofDistrict[district] or error(`the district {district} lies in no region`)
end

-- May a courier of this side walk, work and be sent there? Their own half and the neutral ground, nothing else.
function Regions.mayVisit(faction: string?, region: string?): boolean
	return region ~= nil and (region == Regions.NEUTRAL or region == Regions.of(faction).id)
end

-- The districts on the map of this side: its own, then the neutral ones.
function Regions.districtsOf(faction: string?): { string }
	local list = table.clone(Regions.of(faction).districts)
	table.move(Regions.NeutralDistricts, 1, #Regions.NeutralDistricts, #list + 1, list)
	return list
end

return Regions
