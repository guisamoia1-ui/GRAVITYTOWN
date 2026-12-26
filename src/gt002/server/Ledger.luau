--!strict
-- Ledger: what one courier has earned, bought and been licensed for. Every change of money goes through here, and nothing
-- here yields, so two requests can never see the same balance. Profile/ keeps an account between sessions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ContractRules = require(GravityTown.ContractRules)
local DeliveryConfig = require(GravityTown.DeliveryConfig)
local Licenses = require(GravityTown.Licenses)
local Quests = require(GravityTown.Quests)

export type Receipt = { contractId: string, templateId: string, credits: number, reputation: number }
export type Account = {
	credits: number,
	reputation: number, -- with Uptown
	upgrades: { [string]: boolean },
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

function Ledger.new(): Account
	return {
		credits = 0,
		reputation = 0,
		upgrades = {},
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

-- Pays a DELIVERED contract once. nil if it is not delivered or was already paid.
function Ledger.pay(account: Account, contract: ContractRules.Contract): Receipt?
	if contract.status ~= "DELIVERED" or account.receipts[contract.id] then
		return nil
	end
	local template = contract.template
	local receipt = {
		contractId = contract.id,
		templateId = template.id,
		credits = template.credits,
		reputation = template.reputation,
	}
	Ledger.remember(account, receipt)
	account.credits = math.min(Ledger.MAX_CREDITS, account.credits + template.credits)
	account.reputation = math.min(Ledger.MAX_REPUTATION, account.reputation + template.reputation)
	account.deliveries = math.min(Ledger.MAX_COUNT, account.deliveries + 1)
	account.delivered[template.id] = math.min(Ledger.MAX_COUNT, (account.delivered[template.id] or 0) + 1)
	account.lastPaid[template.id] = os.time()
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

-- nil when it was bought.
function Ledger.buy(account: Account, upgradeId: string): ("UNKNOWN" | "OWNED" | "NOT_ENOUGH")?
	local upgrade = DeliveryConfig.Upgrades[upgradeId]
	if upgrade == nil then
		return "UNKNOWN"
	elseif account.upgrades[upgradeId] then
		return "OWNED"
	elseif account.credits < upgrade.price then
		return "NOT_ENOUGH"
	end
	account.credits -= upgrade.price
	account.upgrades[upgradeId] = true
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
