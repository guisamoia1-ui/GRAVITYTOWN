--!strict
-- Ledger: what one courier has earned, bought and been licensed for. Every change of money goes through here, and nothing
-- here yields, so two requests can never see the same balance. Profile/ keeps an account between sessions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CargoRules = require(GravityTown.CargoRules)
local FieldConfig = require(GravityTown.FieldConfig)
local ContractRules = require(GravityTown.ContractRules)
local Gear = require(GravityTown.Gear)
local Licenses = require(GravityTown.Licenses)
local Quests = require(GravityTown.Quests)

-- `credits` is what was really paid. The last two say why, where the kind of cargo asked for it.
export type Receipt = { contractId: string, templateId: string, credits: number, reputation: number, condition: number?, bonus: number? }
export type Account = {
	faction: string?, -- the side of this courier (Regions); nil until it was chosen, and never changed after that
	credits: number,
	reputation: number, -- with that side
	upgrades: { [string]: boolean }, -- the equipment this courier owns (Gear)
	loadout: Gear.Loadout, -- and what of it is worn, by slot
	receipts: { [string]: Receipt }, -- by contract id: the proof that a contract was already paid
	history: { string }, -- contract ids of those receipts, oldest first
	deliveries: number,
	delivered: { [string]: number }, -- times each contract was paid, by template id
	lastPaid: { [string]: number }, -- when each was paid last, in Unix seconds
	licenses: { [string]: number }, -- licence id -> when it was granted
	lessons: { [string]: boolean }, -- of the first shift, as the server saw them
	flags: { [string]: number }, -- how far each quest is, by its key (Quests)
	shiftSkipped: boolean, -- a preference, worth nothing
}

local Ledger = {}

Ledger.MAX_CREDITS = 1e9
Ledger.MAX_REPUTATION = 1e6
Ledger.MAX_COUNT = 1e6
-- An old receipt may be forgotten safely: a contract can only be paid while it is open in this server's memory, and its
-- id is never used again. The list only tells "already delivered" from "no such contract".
Ledger.HISTORY = 40

function Ledger.new(faction: string?): Account
	return {
		faction = faction,
		credits = 0,
		reputation = 0,
		upgrades = {},
		loadout = {},
		receipts = {},
		history = {},
		deliveries = 0,
		delivered = {},
		lastPaid = {},
		licenses = {},
		lessons = {},
		flags = {},
		shiftSkipped = false,
	}
end

function Ledger.remember(account: Account, receipt: Receipt)
	account.receipts[receipt.contractId] = receipt
	table.insert(account.history, receipt.contractId)
	while #account.history > Ledger.HISTORY do
		account.receipts[table.remove(account.history, 1) :: string] = nil
	end
end

-- Pays a DELIVERED contract once. The price is worked out here and nowhere else, from the template and what the server saw
-- on the way (CargoRules). nil if it is not delivered or was already paid.
function Ledger.pay(account: Account, contract: ContractRules.Contract): Receipt?
	if contract.status ~= "DELIVERED" or account.receipts[contract.id] then
		return nil
	end
	local template = contract.template
	local credits, bonus = CargoRules.payout(template.credits, template.kind, contract.condition, ContractRules.inTime(contract))
	credits = math.floor(credits * contract.share)
	local receipt: Receipt = {
		contractId = contract.id,
		templateId = template.id,
		credits = credits,
		reputation = template.reputation,
		condition = if template.kind == "FRAGILE" then contract.condition else nil,
		bonus = if template.express then bonus else nil,
	}
	Ledger.remember(account, receipt)
	account.credits = math.min(Ledger.MAX_CREDITS, account.credits + credits)
	account.reputation = math.min(Ledger.MAX_REPUTATION, account.reputation + template.reputation)
	account.deliveries = math.min(Ledger.MAX_COUNT, account.deliveries + 1)
	account.delivered[template.id] = math.min(Ledger.MAX_COUNT, (account.delivered[template.id] or 0) + 1)
	account.lastPaid[template.id] = os.time()
	return receipt
end

-- Would work of this kind that starts now be paid? The time of the last payment is kept with the profile, so neither
-- leaving nor another server starts it again.
function Ledger.mayEarn(account: Account, award: FieldConfig.Award, now: number): boolean
	local last = account.lastPaid[award.counts[1]]
	return last == nil or now >= last + award.cooldown or now < last - award.cooldown -- the last: a clock that was set back
end

-- Pays one occurrence of field work once, and not more often than its cooldown allows. Two things stand against a second
-- time: the receipt, and that nothing which began before the last payment of its kind is ever paid. The second one is
-- enough by itself, also long after the receipt was forgotten (HISTORY).
function Ledger.award(account: Account, award: FieldConfig.Award, kind: string, occurrence: string, startedAt: number, now: number): Receipt?
	local id, last = `{kind}/{occurrence}`, account.lastPaid[award.counts[1]]
	if account.receipts[id] or (last ~= nil and startedAt <= last) or not Ledger.mayEarn(account, award, now) then
		return nil
	end
	local receipt: Receipt = { contractId = id, templateId = kind, credits = award.credits, reputation = award.reputation }
	Ledger.remember(account, receipt)
	account.credits = math.min(Ledger.MAX_CREDITS, account.credits + award.credits)
	account.reputation = math.min(Ledger.MAX_REPUTATION, account.reputation + award.reputation)
	for _, name in award.counts do
		account.delivered[name] = math.min(Ledger.MAX_COUNT, (account.delivered[name] or 0) + 1)
		account.lastPaid[name] = now
	end
	return receipt
end

-- Starts a quest or closes the step it is on. The reward is paid here, at the step that ends it, so it can only be paid
-- once: from then on the quest has no step to close. Returns whether it is over.
function Ledger.advance(account: Account, questId: string): boolean
	local quest = Quests.List[questId]
	local at = account.flags[quest.key] or 0
	if at > #quest.steps then
		return false
	end
	account.flags[quest.key] = at + 1
	if at < #quest.steps then
		return false
	end
	account.credits = math.min(Ledger.MAX_CREDITS, account.credits + quest.credits)
	account.reputation = math.min(Ledger.MAX_REPUTATION, account.reputation + quest.reputation)
	return true
end

-- Answers what a quest asks, and closes that step. Once: from then on nothing asks for it.
function Ledger.decide(account: Account, questId: string, index: number): boolean
	account.flags[`{Quests.List[questId].key}.answer`] = index
	return Ledger.advance(account, questId)
end

-- Buys a piece of equipment. nil when it was bought: once, and never charged again. Wearing it is another matter.
-- A piece of the other side is not on offer, whoever asks.
function Ledger.buy(account: Account, gearId: string): ("UNKNOWN" | "OWNED" | "NEEDS_LICENSE" | "NOT_ENOUGH")?
	local item = Gear.List[gearId]
	if item == nil or not Gear.isOf(item, account.faction) then
		return "UNKNOWN"
	elseif account.upgrades[gearId] then
		return "OWNED"
	elseif item.license and account.licenses[item.license] == nil then
		return "NEEDS_LICENSE"
	elseif account.credits < item.price then
		return "NOT_ENOUGH"
	end
	account.credits -= item.price
	account.upgrades[gearId] = true
	return nil
end

-- Puts a piece into its slot, in place of whatever is there. nil when it is worn now.
function Ledger.equip(account: Account, gearId: string): ("UNKNOWN" | "NOT_OWNED" | "WORN")?
	local item = Gear.List[gearId]
	if item == nil then
		return "UNKNOWN"
	elseif not account.upgrades[gearId] then
		return "NOT_OWNED"
	elseif account.loadout[item.slot] == gearId then
		return "WORN"
	end
	account.loadout[item.slot] = gearId
	return nil
end

-- nil when it was taken off.
function Ledger.unequip(account: Account, gearId: string): ("UNKNOWN" | "NOT_WORN")?
	local item = Gear.List[gearId]
	if item == nil then
		return "UNKNOWN"
	elseif account.loadout[item.slot] ~= gearId then
		return "NOT_WORN"
	end
	account.loadout[item.slot] = nil
	return nil
end

-- Grants every licence the account deserves by now and returns the new ones.
function Ledger.license(account: Account): { string }
	local earned = Licenses.earned(account)
	for _, id in earned do
		account.licenses[id] = os.time()
	end
	return earned
end

return Ledger
