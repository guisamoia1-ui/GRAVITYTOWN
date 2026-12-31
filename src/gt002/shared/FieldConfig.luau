--!strict
-- FieldConfig: the numbers of the work that couriers do together or against a machine: rescues, the great cargo, the
-- freight lift, the salvage yard and the operations. Hypotheses, like every number of DeliveryConfig. Pure data.
--
-- Nothing here is needed for anything else: no licence, contract or page of a side's own chapter waits for it, and each has
-- a way for one courier alone.

export type Award = { credits: number, reputation: number, cooldown: number, counts: { string } }

local FieldConfig = {}

FieldConfig.SPOT_TAG = "FieldSpot"
FieldConfig.PROP_TAG = "FieldProp"
FieldConfig.HAND_STUDS = 8 -- how near one must be to take, hand over or put down; the server allows SLACK more
FieldConfig.SLACK_STUDS = 3
FieldConfig.INVITE_SECONDS = 30
FieldConfig.MAX_INVITED = 8

-- What a piece of this work pays, once per occurrence, and how long before it pays the same courier again. `counts` are the
-- names under which it is written into the profile: quests and pages ask for those. The first one keeps the time.
FieldConfig.Awards = {
	CARGO_RESCUE = { credits = 45, reputation = 1, cooldown = 90, counts = { "CARGO_RESCUE" } },
	GREAT_CARGO = { credits = 150, reputation = 2, cooldown = 300, counts = { "GREAT_CARGO" } },
	GREAT_CARGO_SOLO = { credits = 125, reputation = 2, cooldown = 300, counts = { "GREAT_CARGO" } },
	SALVAGE_RUN = { credits = 90, reputation = 1, cooldown = 240, counts = { "SALVAGE_RUN", "MANIFEST_PAGE" } },
	OPERATION = { credits = 110, reputation = 2, cooldown = 300, counts = { "OPERATION", "MANIFEST_PAGE" } },
	OPERATION_WON = { credits = 130, reputation = 2, cooldown = 300, counts = { "OPERATION", "MANIFEST_PAGE" } },
	-- The same pay and the same clock as any operation: going from one to the other earns nothing more.
	CONVERGENCE = { credits = 110, reputation = 2, cooldown = 300, counts = { "OPERATION", "CONVERGENCE" } },
	CONVERGENCE_WON = { credits = 130, reputation = 2, cooldown = 300, counts = { "OPERATION", "CONVERGENCE" } },
	-- Gravity Town (server/Adventure): the First Ascension once, bringing somebody home, a guardian that was beaten.
	ASCENSION = { credits = 120, reputation = 1, cooldown = 1, counts = { "ASCENSION" } },
	RESCUE = { credits = 40, reputation = 1, cooldown = 150, counts = { "RESCUE" } },
	GUARDIAN = { credits = 80, reputation = 1, cooldown = 300, counts = { "GUARDIAN" } },
} :: { [string]: Award }

-- Where the guide leads for what counts under these names.
FieldConfig.Places = {
	GREAT_CARGO = { spot = "GREAT_BAY", ward = "LIFT_EXCHANGE" },
	SALVAGE_RUN = { spot = "YARD_DESK", ward = "LIFT_EXCHANGE" },
	OPERATION = { spot = "YARD_DESK", ward = "LIFT_EXCHANGE" },
	CONVERGENCE = { spot = "YARD_DESK", ward = "LIFT_EXCHANGE" },
	MANIFEST_PAGE = { spot = "YARD_DESK", ward = "LIFT_EXCHANGE" },
} :: { [string]: { spot: string, ward: string } }

FieldConfig.Rescue = {
	KeepSeconds = 150, -- a lost cargo waits this long where it was lost
	WorkSeconds = 180, -- for a helper, from the moment they accept
	AskCooldown = 45, -- between two calls of one courier
	PairSeconds = 600, -- the same two are not paid for it more often than this
	HelpsPerHour = 6,
	Share = 0.8, -- what a cargo that was lost once still pays
	Hurt = 15, -- what losing it takes from a fragile one
}

FieldConfig.Crew = {
	Seconds = 420,
	Posts = { { "STEADY_EXCHANGE" }, { "STEADY_SPAN", "STEADY_LIFT" }, { "STEADY_PLAZA" } }, -- one of each, in this order
	Start = "GREAT_BAY",
	End = "PLAZA_POST", -- a terminal
	HoldSeconds = 3, -- two couriers steady the cargo in this time
	SoloSeconds = 8, -- and one alone in this
	Together = 14, -- studs from the post that both have to stay within
	MaxDrops = 3,
	HelperShare = 2, -- posts the second courier must have held to be paid
}

FieldConfig.Lift = {
	Id = "FREIGHT_LIFT",
	Low = Vector3.new(201, -300, 7), -- the middle of the car's floor at each dock
	High = Vector3.new(201, -90, 7),
	Seconds = 14,
	BoardSeconds = 3,
	CloseSeconds = 0.7,
	RestSeconds = 1.5,
	Half = 6.8, -- of the shaft, from its middle
	Seat = 4.4, -- a rider is held no further than this from the middle
	Button = 7, -- studs from the door
}

FieldConfig.Yard = {
	-- The machine works in the first box; what it wants may be carried in both.
	Floor = { min = Vector3.new(122, -302, -118), max = Vector3.new(194, -274, -56) },
	Lobby = { min = Vector3.new(146, -302, -56), max = Vector3.new(186, -274, -44) },
	Racks = { "RACK_1", "RACK_2", "RACK_3", "RACK_4" },
	RackSeconds = 6, -- until a rack has a crate again
	Crates = 3, -- of one run
	Watch = { "WATCH_1", "WATCH_2", "WATCH_3", "WATCH_4" },
	Speed = 7,
	SightStuds = 15,
	SightHeight = 9, -- it looks along the floor: whoever floats above it passes
	WindUp = 1.3, -- seconds between the red lamp and the reach
	ReachStuds = 14,
	RestSeconds = 5,
	StunSeconds = 4,
}

FieldConfig.Tools = {
	ShieldSeconds = 2.5,
	ShieldCooldown = 8,
	TetherStuds = 26,
	TetherCooldown = 6,
	TetherSeconds = 0.5, -- of its line, only drawn
}

FieldConfig.Operation = {
	SignUp = 25,
	Active = 120,
	Result = 9,
	Reset = 5,
	Pages = { "PAGE_1", "PAGE_2", "PAGE_3", "PAGE_4", "PAGE_5", "PAGE_6" },
	PageSeconds = 4, -- until a page lies there again
	Target = 6, -- the side that has this many first wins
	Quota = 3, -- together, for each courier, when there is only one side
	QuotaMax = 9,
	HoldSeconds = 2, -- at the stand
	Rise = 16, -- studs: with gravity UP the loose pages hang under the net
	Stands = { UPTOWN = "STAND_UPTOWN", DOWNTOWN = "STAND_DOWNTOWN" },
}

-- The other kind of operation: a counterweight that has broken loose (ConvergenceRules). Sign-up, length and result are
-- those of FieldConfig.Operation.
FieldConfig.Convergence = {
	Enabled = true,
	Stations = {
		REGULATOR_WEST = { work = "REGULATOR", mark = 5.6 }, -- `mark`: how high above the spot its ring hangs
		REGULATOR_EAST = { work = "REGULATOR", mark = 5.6 },
		TURBINE_NORTH = { work = "TURBINE", mark = 4.6 },
		TURBINE_SOUTH = { work = "TURBINE", mark = 4.6 },
		VALVE_WEST = { work = "VALVE", mark = 7.4 },
		VALVE_EAST = { work = "VALVE", mark = 7.4 },
	} :: { [string]: { work: string, mark: number } },
	Work = {
		REGULATOR = { seconds = 2, together = nil, easy = "DOWN" },
		TURBINE = { seconds = 2, together = nil, easy = "UP" },
		VALVE = { seconds = 3.2, together = 1.2, easy = nil },
	} :: { [string]: { seconds: number, together: number?, easy: string? } },
	Need = 7, -- pieces of work for each courier of a side: more than the six stations, so a round sees two phases or good company
	NeedTogether = 6, -- when there is only one side
	RestSeconds = 5, -- of a station, for the side that worked there; the other side may use it at once
	IdleSeconds = 50, -- without any work, then a courier is out of the round
	MinWork = 2, -- pieces of work to be paid
	FlagSeconds = 300, -- the colours of the side that won hang in the Lift Exchange
	Pivot = "WEIGHT_PIVOT", -- where the weight hangs from
	Alarms = { "ALARM_DOOR", "ALARM_DESK" },
	Flag = "FLAG_POLE",
}

return FieldConfig
