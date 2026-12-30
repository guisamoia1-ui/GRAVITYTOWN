--!strict
-- Licenses: what a courier is trusted with. Pure. The server grants a licence from deliveries it paid itself; a client
-- only shows it. A licence opens work and never a street, and none of them ever asks for money or equipment.
--
-- Another licence is one more entry in Order and List: nothing below knows one by name. The first shift pays exactly the
-- 7 Reputation of CERTIFIED. The other numbers are hypotheses of GT-U06 (systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md).

export type License = {
	id: string,
	reputation: number,
	contracts: { string }, -- template ids that must all have been delivered at least once
	choice: { count: number, of: { string } }?, -- so many different ones of these
	including: { string }?, -- and at least one of these
	districts: { string }, -- whose contracts and errands it opens
	opens: string?, -- the first ward it sends the courier to (CityMap)
}
export type Catalog = { Order: { string }, List: { [string]: License } } -- each licence needs the one before it

export type Record = { reputation: number, delivered: { [string]: number }, licenses: { [string]: number }, faction: string? }
type Mark = { id: string, done: boolean }
export type Progress = {
	id: string,
	reputation: number,
	needed: number,
	contracts: { Mark },
	choice: { have: number, count: number, contracts: { Mark } }?,
	including: { done: boolean, contracts: { Mark } }?,
}

local Licenses = {}

-- Uptown, from the first to the last. Everybody holds the first one.
Licenses.Order = { "ROOKIE", "CERTIFIED", "GARDEN_RUNNER", "HARBOR_COURIER", "CAPITAL_COURIER" }

Licenses.List = {
	ROOKIE = { id = "ROOKIE", reputation = 0, contracts = {}, districts = {} },
	CERTIFIED = {
		id = "CERTIFIED",
		reputation = 7,
		contracts = { "LOCAL", "UPPER", "RETURN" },
		districts = { "OLD_UPTOWN", "UPPER_DISTRICT" },
		opens = "ROOFLINE",
	},
	GARDEN_RUNNER = {
		id = "GARDEN_RUNNER",
		reputation = 18,
		contracts = {},
		choice = { count = 3, of = { "ROPE_LOFT", "STATION_GLASS", "NUMBER_THREE", "EMPTY_SPOOLS", "FLOUR", "HOOPS", "SILK_LINE", "WIND_REPORT", "AXLE", "MILL_FLOUR" } },
		districts = { "HANGING_GARDENS" },
		opens = "GLASSHOUSE_TERRACES",
	},
	HARBOR_COURIER = {
		id = "HARBOR_COURIER",
		reputation = 38,
		contracts = {},
		choice = { count = 4, of = { "SEEDLINGS", "WINTER_SEED", "POTTED_HERBS", "TINCTURE", "WIND_CURE", "LAMP_OIL", "WATER_BOOK", "SPRING_WATER" } },
		including = { "SEEDLINGS", "POTTED_HERBS" }, -- fragile
		districts = { "CLOUD_HARBOR" },
		opens = "LONG_PIER",
	},
	CAPITAL_COURIER = {
		id = "CAPITAL_COURIER",
		reputation = 65,
		contracts = {},
		choice = {
			count = 4,
			of = { "BALLAST_BOOK", "CAST_OFF", "MANIFEST", "HOT_SUPPER", "NEW_ROPE", "TOP_LINE", "STORM_CARD", "HARBOR_FLOUR", "SEALED_CRATE", "TEA_CHEST" },
		},
		including = { "HARBOR_FLOUR", "SEALED_CRATE" }, -- heavy
		districts = { "SKY_CAPITAL" },
		opens = "WHITE_STAIRS",
	},
} :: { [string]: License }

-- Downtown. Nobody there prints a card: a rank is what people say about you. It holds only the ranks whose district exists.
local downtown: Catalog = {
	Order = { "STREET_RUNNER", "SMUGGLER", "FREERUNNER", "ENFORCER", "UNDERLORD" },
	List = {
		STREET_RUNNER = { id = "STREET_RUNNER", reputation = 0, contracts = {}, districts = {} },
		SMUGGLER = {
			id = "SMUGGLER",
			reputation = 7,
			contracts = { "FIRST_DROP", "UNDER_COUNTER", "LONG_WAY_UP" },
			districts = { "SCRAPMARKET", "RUST_DISTRICT" },
			opens = "FURNACE_ROW",
		},
		FREERUNNER = {
			id = "FREERUNNER",
			reputation = 18,
			contracts = {},
			choice = {
				count = 3,
				of = {
					"TIN_RECEIPTS", "RIVET_BUCKETS", "PATCHED_CANVAS", "BAZAAR_SCALES", "COAL_TOKENS", "HOT_RIVETS",
					"FURNACE_SHIFT", "SPARE_ROPE", "CABLE_DRUM", "WINCH_HANDLES", "PUMP_LEATHERS", "SCRAP_MANIFEST",
				},
			},
			districts = { "RUST_DISTRICT" },
			opens = "COPPER_SUMP",
		},
		ENFORCER = {
			id = "ENFORCER",
			reputation = 38,
			contracts = {},
			choice = {
				count = 4,
				of = { "GAUGE_GLASS", "SUMP_LENSES", "MERCURY_VIALS", "COPPER_PLATES", "VALVE_KEYS", "NET_WEIGHTS", "FLOOD_BOOK", "BELLOWS_SKIN", "SALVAGE_TAGS" },
			},
			including = { "GAUGE_GLASS", "SUMP_LENSES", "MERCURY_VIALS" }, -- fragile
			districts = { "BLACK_RAIL" },
			opens = "SWITCHYARD",
		},
		UNDERLORD = {
			id = "UNDERLORD",
			reputation = 65,
			contracts = {},
			choice = {
				count = 4,
				of = { "SIGNAL_OIL", "RAIL_CHAIRS", "SPAN_BOLTS", "SAFE_DOOR", "NIGHT_WAYBILL", "BRAKE_BLOCKS", "VAULT_LEDGER", "CRANE_CHAIN", "LAST_TRAIN", "BUFFER_GREASE" },
			},
			including = { "RAIL_CHAIRS", "SAFE_DOOR", "CRANE_CHAIN" }, -- heavy
			districts = { "THE_HOLLOWS" },
			opens = "LANTERN_WARD",
		},
	},
}

-- The ladder of a faction.
function Licenses.of(faction: string?): Catalog
	return if faction == "DOWNTOWN" then downtown else Licenses :: Catalog
end

local function marksOf(contracts: { string }, record: Record): ({ Mark }, number)
	local marks, done = {}, 0
	for _, templateId in contracts do
		local paid = (record.delivered[templateId] or 0) > 0
		done += if paid then 1 else 0
		table.insert(marks, { id = templateId, done = paid })
	end
	return marks, done
end

local function deserves(license: License, record: Record): boolean
	local _, all = marksOf(license.contracts, record)
	if record.reputation < license.reputation or all < #license.contracts then
		return false
	end
	if license.choice then
		local _, chosen = marksOf(license.choice.of, record)
		if chosen < license.choice.count then
			return false
		end
	end
	if license.including then
		local _, included = marksOf(license.including, record)
		return included > 0
	end
	return true
end

-- The highest licence held. Here and below: without a catalogue, the ladder of the record's own faction.
function Licenses.current(licenses: { [string]: number }, catalog: Catalog?): string
	local order = (catalog or Licenses :: Catalog).Order
	local held = order[1]
	for _, id in order do
		held = if licenses[id] then id else held
	end
	return held
end

-- Ids of the licences this courier has earned and does not hold yet, in order: one that is not earned stops those after
-- it. A licence is never taken back.
function Licenses.earned(record: Record, catalog: Catalog?): { string }
	local from = catalog or Licenses.of(record.faction)
	local list = {}
	for index, id in from.Order do
		if index > 1 and record.licenses[id] == nil then
			if not deserves(from.List[id], record) then
				break
			end
			table.insert(list, id)
		end
	end
	return list
end

-- What is missing for the next licence, or nil when there is none.
function Licenses.progress(record: Record, catalog: Catalog?): Progress?
	local from = catalog or Licenses.of(record.faction)
	for index, id in from.Order do
		if index > 1 and record.licenses[id] == nil then
			local license = from.List[id]
			local progress: Progress = {
				id = id,
				reputation = math.min(record.reputation, license.reputation),
				needed = license.reputation,
				contracts = (marksOf(license.contracts, record)),
			}
			if license.choice then
				local marks, have = marksOf(license.choice.of, record)
				progress.choice = { have = math.min(have, license.choice.count), count = license.choice.count, contracts = marks }
			end
			if license.including then
				local marks, have = marksOf(license.including, record)
				progress.including = { done = have > 0, contracts = marks }
			end
			return progress
		end
	end
	return nil
end

-- Does this contract bring the next licence closer, beyond its Reputation?
function Licenses.wants(record: Record, templateId: string, catalog: Catalog?): boolean
	local progress = Licenses.progress(record, catalog)
	if progress == nil or (record.delivered[templateId] or 0) > 0 then
		return false
	end
	local function among(marks: { Mark }): boolean
		for _, mark in marks do
			if mark.id == templateId then
				return true
			end
		end
		return false
	end
	local choice, including = progress.choice, progress.including
	return among(progress.contracts)
		or (choice ~= nil and choice.have < choice.count and among(choice.contracts))
		or (including ~= nil and not including.done and among(including.contracts))
end

return Licenses
