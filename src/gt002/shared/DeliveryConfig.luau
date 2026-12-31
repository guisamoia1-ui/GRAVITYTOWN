--!strict
-- DeliveryConfig: the single source of contracts, terminals and rewards. Equipment is in Gear.
-- Every number is a session hypothesis for GT-002 and GT-U01, not final balance.
--
-- The founding block is written here. Every other ward brings its own counters and contracts (Wards/<ID>.luau); they are
-- added below. Nothing else knows a contract, a terminal or a ward by name.

local CargoRules = require(script.Parent.CargoRules)
local Gear = require(script.Parent.Gear)
local Realm = require(script.Parent.Realm)
local Regions = require(script.Parent.Regions)
local Wards = require(script.Parent.Wards)

export type Template = {
	id: string,
	district: string,
	region: string, -- the side of the city; a courier of the other one cannot take it
	origin: string, -- terminal where it is accepted and picked up
	destination: string, -- terminal where it is delivered
	credits: number,
	reputation: number,
	route: "LEVEL" | "UP" | "DOWN", -- the gravity phase that carries the courier there; LEVEL works in both
	oncePerPhase: boolean, -- after a delivery, the next one appears when gravity flips
	levelHints: { DOWN: string, UP: string }?, -- string keys: the open way in DOWN, the covered way in UP
	cargo: Wards.CargoLook,
	license: string?, -- needed to accept it
	kind: CargoRules.Kind,
	express: number?, -- seconds from the pickup for the bonus
}

export type Terminal = {
	id: string,
	district: string,
	region: string,
	offers: { string }, -- template ids, in menu order
	shop: { string }, -- ids of Gear.List
	ward: string?, -- where it stands; nil in the founding block
	host: string?, -- who stands there and talks
}

local DeliveryConfig = {}

DeliveryConfig.Templates = {
	LOCAL = {
		id = "LOCAL",
		district = "OLD_UPTOWN",
		origin = "DISPATCH_GROUND",
		destination = "MARA_GROUND",
		credits = 100,
		reputation = 1,
		route = "LEVEL",
		oncePerPhase = true,
		cargo = { asset = "CrateMedium", labelKey = "cargo.mara" },
		kind = "NORMAL",
	},
	UPPER = {
		id = "UPPER",
		district = "OLD_UPTOWN",
		origin = "DISPATCH_GROUND",
		destination = "ROOF7_UPPER",
		credits = 140,
		reputation = 2,
		route = "UP",
		oncePerPhase = false,
		cargo = { asset = "CargoBoxRoof7" }, -- its label is printed on the model
		kind = "NORMAL",
	},
	RETURN = {
		id = "RETURN",
		district = "OLD_UPTOWN",
		origin = "ROOF7_UPPER",
		destination = "DISPATCH_GROUND",
		credits = 140,
		reputation = 2,
		route = "DOWN",
		oncePerPhase = false,
		cargo = { asset = "CrateMedium", labelKey = "cargo.dispatch" },
		kind = "NORMAL",
	},
	TOWER = {
		id = "TOWER",
		district = "OLD_UPTOWN",
		origin = "DISPATCH_GROUND",
		destination = "TOWER_CLOCK",
		credits = 120,
		reputation = 1,
		route = "LEVEL",
		oncePerPhase = true,
		levelHints = { DOWN = "hint.tower.down", UP = "hint.tower.up" },
		cargo = { asset = "CrateMedium", labelKey = "cargo.tower" },
		kind = "NORMAL",
	},
	PRODUCE = {
		id = "PRODUCE",
		district = "OLD_UPTOWN",
		origin = "MARKET_PIP",
		destination = "MARA_GROUND",
		credits = 120,
		reputation = 1,
		route = "LEVEL",
		oncePerPhase = true,
		levelHints = { DOWN = "hint.produce.down", UP = "hint.produce.up" },
		cargo = { asset = "CrateMedium", labelKey = "cargo.mara" },
		kind = "NORMAL",
	},
} :: any -- { [string]: Template }, once every entry has its region

DeliveryConfig.Terminals = {
	DISPATCH_GROUND = { id = "DISPATCH_GROUND", district = "OLD_UPTOWN", offers = { "LOCAL", "UPPER", "TOWER" }, shop = { "MK2" }, host = "Clerk" },
	MARA_GROUND = { id = "MARA_GROUND", district = "OLD_UPTOWN", offers = {}, shop = {}, host = "Mara" },
	ROOF7_UPPER = { id = "ROOF7_UPPER", district = "OLD_UPTOWN", offers = { "RETURN" }, shop = {}, host = "Nico" },
	TOWER_CLOCK = { id = "TOWER_CLOCK", district = "OLD_UPTOWN", offers = {}, shop = {}, host = "Keeper" },
	MARKET_PIP = { id = "MARKET_PIP", district = "OLD_UPTOWN", offers = { "PRODUCE" }, shop = {}, host = "Pip" },
} :: any -- { [string]: Terminal }

DeliveryConfig.Upgrades = Gear.List -- its name since GT-002

DeliveryConfig.Interaction = {
	Range = 5, -- studs from the terminal's point, measured on the floor
	HeightRange = 7, -- above or below someone who stands there
	-- The client predicts its own avatar, so it lands a moment before the server sees it land (measured: 3.6 studs higher
	-- on the server). The server accepts this much more, or the first press after a landing would be refused. Two counters
	-- 13.6 studs apart must never both be in reach: keep ServerRange under 6.8.
	ServerRange = 6.5,
	ServerHeightRange = 12,
	LockSeconds = 0.6, -- the lock closes this long after the pickup; only then the cargo may be delivered
}

-- Requests per player: a short burst, then a steady rate. More than that is dropped.
DeliveryConfig.RateLimit = { Burst = 10, PerSecond = 5 }

-- Neutral work is a visit, not a living: so many of its contracts in one phase of gravity, and each of them once.
DeliveryConfig.NeutralPerPhase = 4

DeliveryConfig.TerminalTag = "DeliveryTerminal"

for _, ward in Wards.list do
	for id, counter in ward.counters do
		assert(DeliveryConfig.Terminals[id] == nil, `the counter {id} exists twice`)
		DeliveryConfig.Terminals[id] = { id = id, district = ward.district, ward = ward.id, offers = table.clone(counter.offers or {}), shop = table.clone(counter.shop or {}), host = counter.host }
	end
	for id, contract in ward.contracts do
		assert(DeliveryConfig.Templates[id] == nil, `the contract {id} exists twice`)
		DeliveryConfig.Templates[id] = {
			id = id,
			district = ward.district,
			origin = contract.origin,
			destination = contract.destination,
			credits = contract.credits,
			reputation = contract.reputation,
			route = contract.route or "LEVEL",
			oncePerPhase = contract.oncePerPhase == true,
			levelHints = contract.levelHints,
			cargo = contract.cargo,
			license = contract.license,
			kind = contract.kind or "NORMAL",
			express = contract.express,
		}
	end
end
for _, ward in Wards.list do -- once every counter exists
	for terminalId, offers in ward.extraOffers or {} do
		for _, templateId in offers do
			table.insert(DeliveryConfig.Terminals[terminalId].offers, templateId)
		end
	end
end

-- On the island every counter is reached on foot, under cover, whichever way gravity points: no delivery waits for a turn, and
-- the hints speak of the arcades and of the open air, not of the shafts and stairs of the old city (GT-RESET-01).
if not Realm.Downtown then
	for _, template in DeliveryConfig.Templates :: { [string]: any } do
		template.route = "LEVEL"
		template.levelHints = if template.levelHints then { DOWN = "hint.isle.down", UP = "hint.isle.up" } else nil
	end
	for id, ward in { DISPATCH_GROUND = "CLOCKGATE", MARKET_PIP = "CLOCKGATE", MARA_GROUND = "BONDED_STORES", ROOF7_UPPER = "ROOFLINE", TOWER_CLOCK = "WHITE_STAIRS" } do
		DeliveryConfig.Terminals[id].ward = ward
	end
end

for _, list in { DeliveryConfig.Templates, DeliveryConfig.Terminals } :: { any } do
	for _, entry in list do
		entry.region = Regions.ofDistrict(entry.district)
	end
end

-- The counter that sells a piece of equipment, or nil.
function DeliveryConfig.sellerOf(gearId: string): string?
	for id, terminal in DeliveryConfig.Terminals :: { [string]: Terminal } do
		if table.find(terminal.shop, gearId) then
			return id
		end
	end
	return nil
end

return DeliveryConfig
