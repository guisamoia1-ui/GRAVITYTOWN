--!strict
-- Licenses: what a courier is trusted with. Pure. The server grants a licence from deliveries it paid itself; a client
-- only shows it. The numbers are hypotheses: the first shift pays exactly 7 Reputation, so finishing it is enough and
-- neither the Mk II nor money is ever needed.

export type License = {
	id: string,
	reputation: number,
	contracts: { string }, -- template ids that must have been delivered at least once
	opens: string?, -- the ward it will let the courier into (CityMap)
}

export type Record = { reputation: number, delivered: { [string]: number }, licenses: { [string]: number } }
export type Progress = { id: string, reputation: number, needed: number, contracts: { { id: string, done: boolean } } }

local Licenses = {}

-- From the first to the last. Everybody holds the first one.
Licenses.Order = { "ROOKIE", "CERTIFIED" }

Licenses.List = {
	ROOKIE = { id = "ROOKIE", reputation = 0, contracts = {} },
	CERTIFIED = { id = "CERTIFIED", reputation = 7, contracts = { "LOCAL", "UPPER", "RETURN" }, opens = "ROOFLINE" },
} :: { [string]: License }

local function deserves(license: License, record: Record): boolean
	if record.reputation < license.reputation then
		return false
	end
	for _, templateId in license.contracts do
		if (record.delivered[templateId] or 0) < 1 then
			return false
		end
	end
	return true
end

-- The highest licence held.
function Licenses.current(licenses: { [string]: number }): string
	local held = Licenses.Order[1]
	for _, id in Licenses.Order do
		held = if licenses[id] then id else held
	end
	return held
end

-- Ids of the licences this courier has earned and does not hold yet, in order. A licence is never taken back.
function Licenses.earned(record: Record): { string }
	local list = {}
	for index, id in Licenses.Order do
		if index > 1 and record.licenses[id] == nil and deserves(Licenses.List[id], record) then
			table.insert(list, id)
		end
	end
	return list
end

-- What is missing for the next licence, or nil when there is none.
function Licenses.progress(record: Record): Progress?
	for index, id in Licenses.Order do
		if index > 1 and record.licenses[id] == nil then
			local license = Licenses.List[id]
			local contracts = {}
			for _, templateId in license.contracts do
				table.insert(contracts, { id = templateId, done = (record.delivered[templateId] or 0) > 0 })
			end
			return { id = id, reputation = math.min(record.reputation, license.reputation), needed = license.reputation, contracts = contracts }
		end
	end
	return nil
end

return Licenses
