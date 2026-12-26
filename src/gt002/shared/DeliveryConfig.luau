--!strict
-- DeliveryConfig: the single source of contracts, terminals, rewards and equipment prices.
-- Every number is a session hypothesis for GT-002 and GT-U01, not final balance.
--
-- To add a district: place its terminals in src/gt002/art/districts/<district>.json and add its entries here.
-- Nothing else knows a contract, a terminal or a district by name.

export type CargoLook = {
	asset: string, -- a model CargoArt can carry
	labelKey: string?, -- text for a cargo without a printed destination
}

export type Template = {
	id: string,
	district: string,
	origin: string, -- terminal where it is accepted and picked up
	destination: string, -- terminal where it is delivered
	credits: number,
	reputation: number,
	route: "LEVEL" | "UP" | "DOWN", -- the gravity phase that carries the courier there; LEVEL works in both
	oncePerPhase: boolean, -- after a delivery, the next one appears when gravity flips
	levelHints: { DOWN: string, UP: string }?, -- string keys: the open way in DOWN, the covered way in UP
	cargo: CargoLook,
}

export type Terminal = {
	id: string,
	district: string,
	offers: { string }, -- template ids, in menu order
	shop: { string }, -- upgrade ids
}

export type Upgrade = {
	id: string,
	price: number,
	airControl: number, -- multiplier of GravityConfig.Motion.AirAcceleration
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
	},
} :: { [string]: Template }

DeliveryConfig.Terminals = {
	DISPATCH_GROUND = { id = "DISPATCH_GROUND", district = "OLD_UPTOWN", offers = { "LOCAL", "UPPER", "TOWER" }, shop = { "MK2" } },
	MARA_GROUND = { id = "MARA_GROUND", district = "OLD_UPTOWN", offers = {}, shop = {} },
	ROOF7_UPPER = { id = "ROOF7_UPPER", district = "OLD_UPTOWN", offers = { "RETURN" }, shop = {} },
	TOWER_CLOCK = { id = "TOWER_CLOCK", district = "OLD_UPTOWN", offers = {}, shop = {} },
	MARKET_PIP = { id = "MARKET_PIP", district = "OLD_UPTOWN", offers = { "PRODUCE" }, shop = {} },
} :: { [string]: Terminal }

DeliveryConfig.Upgrades = {
	MK2 = { id = "MK2", price = 300, airControl = 1.15 },
} :: { [string]: Upgrade }

-- Where a courier without any delivery is sent.
DeliveryConfig.FirstTerminal = "DISPATCH_GROUND"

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

DeliveryConfig.TerminalTag = "DeliveryTerminal"

return DeliveryConfig
