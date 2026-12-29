--!strict
-- ProfileSchema: the shape of a saved profile, its versions and its limits. Pure.
--
-- Reading never repairs. A profile that is broken or comes from a newer version of the game is refused as it is, so
-- that nothing writes over it. Fields and ids this version does not know are carried along untouched.
--
--   0  GT-002 to GT-004-U: the account as it was in memory, never saved in a published game
--   1  GT-005 to GT-U05: what is owned was worn
--   2  GT-U06: `upgrades` is what is owned, `loadout` what of it is worn, by slot
--   3  GT-D01: `factionId` is the side of this courier. Everybody from before is of Uptown; a new courier has none until
--      the choice is made, and until then nothing else can be earned

local GravityTown = game:GetService("ReplicatedStorage"):WaitForChild("GravityTown")
local Gear = require(GravityTown:WaitForChild("Gear"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local Ledger = require(script.Parent.Parent.Ledger)

export type Lock = { id: string, server: string, at: number }
export type Record = { schema: number, revision: number, savedAt: number, write: string?, session: Lock?, data: any }
export type Problem = "UNREADABLE" | "NEWER"

local ProfileSchema = {}

ProfileSchema.VERSION = 3
ProfileSchema.FACTION = "UPTOWN" -- of every profile from before version 3. Reputation is kept by faction

local MAX_TIME = 2 ^ 40

local function count(value: any, limit: number): boolean
	return type(value) == "number" and value >= 0 and value <= limit and value % 1 == 0 -- also refuses NaN
end

local function mapOf(value: any, accepts: (any) -> boolean): boolean
	if type(value) ~= "table" then
		return false
	end
	for key, entry in value do
		if type(key) ~= "string" or not accepts(entry) then
			return false
		end
	end
	return true
end

local function isTrue(value: any): boolean
	return value == true
end
local function isCount(value: any): boolean
	return count(value, Ledger.MAX_COUNT)
end
local function isTime(value: any): boolean
	return count(value, MAX_TIME)
end

local function isReceipt(value: any): boolean
	return type(value) == "table"
		and type(value.contractId) == "string"
		and type(value.templateId) == "string"
		and count(value.credits, Ledger.MAX_CREDITS)
		and count(value.reputation, Ledger.MAX_REPUTATION)
end

function ProfileSchema.isValid(data: any): boolean
	if type(data) ~= "table" or type(data.receipts) ~= "table" or type(data.shiftSkipped) ~= "boolean" then
		return false
	end
	for _, receipt in data.receipts do
		if not isReceipt(receipt) then
			return false
		end
	end
	return (data.factionId == nil or Regions.isFaction(data.factionId))
		and count(data.credits, Ledger.MAX_CREDITS)
		and count(data.deliveries, Ledger.MAX_COUNT)
		and mapOf(data.reputation, function(value)
			return count(value, Ledger.MAX_REPUTATION)
		end)
		and mapOf(data.upgrades, isTrue)
		and mapOf(data.delivered, isCount)
		and mapOf(data.lastPaid, isTime)
		and mapOf(data.licenses, isTime)
		and mapOf(data.lessons, isTrue)
		and (data.flags == nil or mapOf(data.flags, isCount)) -- since GT-U02.C; an older profile has none
end

-- One step each: [n] turns the data of version n into version n + 1.
local migrations: { [number]: (any) -> any } = {
	-- 0 is the session account of GT-002 to GT-004-U, written as it was: one number of reputation, deliveries without
	-- their contracts. It was never saved in a published game; tools and tests may still hold one.
	[0] = function(old)
		local new = table.clone(old) -- and whatever else a test or a tool put there
		for field, value in {
			credits = old.credits,
			reputation = { [ProfileSchema.FACTION] = old.reputation },
			upgrades = old.upgrades,
			deliveries = old.deliveries,
			delivered = {},
			lastPaid = {},
			licenses = {},
			lessons = {},
			shiftSkipped = false,
			receipts = {},
		} :: { [string]: any } do
			new[field] = value
		end
		return new
	end,
	-- The Mk II was worn from the moment it was bought. Whoever owns it still wears it, and pays nothing again.
	[1] = function(old)
		local new = table.clone(old)
		new.loadout = if old.upgrades.MK2 then { CONTROL = "MK2" } else {}
		return new
	end,
	-- There was only one side to belong to. Nobody is asked again, and nothing else changes.
	[2] = function(old)
		local new = table.clone(old)
		new.factionId = ProfileSchema.FACTION
		return new
	end,
}

function ProfileSchema.newRecord(): Record
	return { schema = ProfileSchema.VERSION, revision = 0, savedAt = 0, data = ProfileSchema.encode(Ledger.new(), nil) }
end

-- The record in a stored value, brought to the current version, or why it must be left alone. nil is a new player.
function ProfileSchema.read(raw: any): (Record?, Problem?)
	if raw == nil then
		return ProfileSchema.newRecord(), nil
	elseif type(raw) ~= "table" then
		return nil, "UNREADABLE"
	end
	local record: any
	if raw.schema == nil then
		record = { schema = 0, revision = 0, savedAt = 0, data = raw }
	else
		record = table.clone(raw)
	end
	if not count(record.schema, 1e6) or not count(record.revision, 2 ^ 50) or not count(record.savedAt, MAX_TIME) then
		return nil, "UNREADABLE"
	elseif record.schema > ProfileSchema.VERSION then
		return nil, "NEWER"
	elseif record.session ~= nil and not (type(record.session) == "table" and type(record.session.id) == "string" and count(record.session.at, MAX_TIME)) then
		return nil, "UNREADABLE"
	elseif type(record.data) ~= "table" then
		return nil, "UNREADABLE"
	end
	while record.schema < ProfileSchema.VERSION do
		local ok, migrated = pcall(migrations[record.schema], record.data)
		if not ok then
			return nil, "UNREADABLE"
		end
		record.data, record.schema = migrated, record.schema + 1
	end
	if not ProfileSchema.isValid(record.data) then
		return nil, "UNREADABLE"
	end
	return record, nil
end

-- The account of a valid profile.
function ProfileSchema.decode(data: any): Ledger.Account
	local account = Ledger.new(data.factionId)
	account.credits = data.credits
	account.reputation = data.reputation[data.factionId or ProfileSchema.FACTION] or 0
	account.deliveries = data.deliveries
	account.upgrades = table.clone(data.upgrades)
	account.loadout = Gear.sanitize(data.loadout, account.upgrades) -- a loadout that makes no sense is only taken off
	account.delivered = table.clone(data.delivered)
	account.lastPaid = table.clone(data.lastPaid)
	account.licenses = table.clone(data.licenses)
	account.lessons = table.clone(data.lessons)
	account.flags = table.clone(data.flags or {})
	account.shiftSkipped = data.shiftSkipped
	for _, receipt in data.receipts do
		Ledger.remember(account, table.clone(receipt))
	end
	return account
end

-- The data to store for an account. `base` is the data it was loaded from: whatever this version does not know stays.
function ProfileSchema.encode(account: Ledger.Account, base: any): any
	local data = if base then table.clone(base) else {}
	data.reputation = if data.reputation then table.clone(data.reputation) else {}
	data.factionId = account.faction
	if account.faction then
		data.reputation[account.faction] = account.reputation
	end
	data.credits = account.credits
	data.deliveries = account.deliveries
	data.upgrades = table.clone(account.upgrades)
	data.loadout = if type(data.loadout) == "table" then table.clone(data.loadout) else {} -- a slot this version does not know stays
	for _, slot in Gear.Slots do
		data.loadout[slot] = account.loadout[slot]
	end
	data.delivered = table.clone(account.delivered)
	data.lastPaid = table.clone(account.lastPaid)
	data.licenses = table.clone(account.licenses)
	data.lessons = table.clone(account.lessons)
	data.flags = table.clone(account.flags)
	data.shiftSkipped = account.shiftSkipped
	data.receipts = {}
	for _, contractId in account.history do
		table.insert(data.receipts, table.clone(account.receipts[contractId]))
	end
	return data
end

return ProfileSchema
