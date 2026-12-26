--!strict
-- Ledger: what one courier has earned and bought in this session. Every change of money goes through here.
-- Nothing yields, so two requests can never see the same balance. Not saved yet: persistence is GT-005.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ContractRules = require(GravityTown.ContractRules)
local DeliveryConfig = require(GravityTown.DeliveryConfig)

export type Receipt = { contractId: string, templateId: string, credits: number, reputation: number }
export type Account = {
	credits: number,
	reputation: number,
	upgrades: { [string]: boolean },
	receipts: { [string]: Receipt }, -- by contract id: the proof that a contract was already paid
	deliveries: number,
}

local Ledger = {}

function Ledger.new(): Account
	return { credits = 0, reputation = 0, upgrades = {}, receipts = {}, deliveries = 0 }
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
	account.receipts[contract.id] = receipt
	account.credits += template.credits
	account.reputation += template.reputation
	account.deliveries += 1
	return receipt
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

return Ledger
