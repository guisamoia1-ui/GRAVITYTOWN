--!strict
-- ContractRules: the life of one contract, as pure functions. No services, no players, no money.
--
--   (offer) -> ACCEPTED -> PICKED_UP -> IN_TRANSIT -> DELIVERED
--                  \____________\____________\_____-> FAILED | CANCELLED
--
-- The three last states are final: nothing changes a contract after that.

local DeliveryConfig = require(script.Parent.DeliveryConfig)

export type Status = "ACCEPTED" | "PICKED_UP" | "IN_TRANSIT" | "DELIVERED" | "FAILED" | "CANCELLED"

export type Contract = {
	id: string,
	cargoId: string,
	template: DeliveryConfig.Template,
	status: Status,
	acceptedAt: number,
	locksAt: number, -- when the lock closes; 0 before the pickup
	endedAt: number,
	reason: string, -- why it FAILED, or ""
}

export type Refusal = "NO_CONTRACT" | "WRONG_CONTRACT" | "NOT_READY" | "WRONG_PLACE" | "ALREADY_DONE"

local ContractRules = {}

function ContractRules.new(id: string, template: DeliveryConfig.Template, now: number): Contract
	return {
		id = id,
		cargoId = id .. "-CARGO",
		template = template,
		status = "ACCEPTED",
		acceptedAt = now,
		locksAt = 0,
		endedAt = 0,
		reason = "",
	}
end

function ContractRules.isOpen(contract: Contract): boolean
	return contract.status == "ACCEPTED" or contract.status == "PICKED_UP" or contract.status == "IN_TRANSIT"
end

function ContractRules.hasCargo(contract: Contract): boolean
	return contract.status == "PICKED_UP" or contract.status == "IN_TRANSIT"
end

-- nil when it was picked up. `terminalId` is where the courier really stands, or nil.
function ContractRules.pickUp(contract: Contract, terminalId: string?, now: number): Refusal?
	if not ContractRules.isOpen(contract) then
		return "ALREADY_DONE"
	elseif contract.status ~= "ACCEPTED" then
		return "NOT_READY"
	elseif terminalId ~= contract.template.origin then
		return "WRONG_PLACE"
	end
	contract.status = "PICKED_UP"
	contract.locksAt = now + DeliveryConfig.Interaction.LockSeconds
	return nil
end

-- Closes the lock when its moment has come. True on the step it does.
function ContractRules.settle(contract: Contract, now: number): boolean
	if contract.status == "PICKED_UP" and now >= contract.locksAt then
		contract.status = "IN_TRANSIT"
		return true
	end
	return false
end

-- nil when it was delivered. Exactly one call per contract can return nil.
function ContractRules.deliver(contract: Contract, terminalId: string?, now: number): Refusal?
	if not ContractRules.isOpen(contract) then
		return "ALREADY_DONE"
	elseif contract.status ~= "IN_TRANSIT" then
		return "NOT_READY"
	elseif terminalId ~= contract.template.destination then
		return "WRONG_PLACE"
	end
	contract.status = "DELIVERED"
	contract.endedAt = now
	return nil
end

-- Ends an open contract without a reward. False if it had already ended.
function ContractRules.close(contract: Contract, status: "FAILED" | "CANCELLED", reason: string, now: number): boolean
	if not ContractRules.isOpen(contract) then
		return false
	end
	contract.status = status
	contract.reason = reason
	contract.endedAt = now
	return true
end

return ContractRules
