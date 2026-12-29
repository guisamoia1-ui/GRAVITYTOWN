--!strict
-- Quests: small stories told by the people of the wards. Each is a list of steps in a ward's module: talk to somebody, or
-- deliver a contract while the step is open. Pure: the server moves them and pays, a client only shows them.
--
-- How far a courier is lives in one number per quest (Ledger.Account.flags): nothing before the first talk, 1 with the
-- first step open, and one more than there are steps when it is over. Paid once, at the moment that number gets there.

local CollectionService = game:GetService("CollectionService")

local Regions = require(script.Parent.Regions)
local Wards = require(script.Parent.Wards)

export type Quest = {
	id: string,
	ward: string,
	region: string, -- only a courier who may work there hears of it (Regions.mayVisit)
	key: string, -- its name in the flags; a quest that is rewritten gets a new version and starts again
	giver: string,
	steps: { Wards.QuestStep },
	needs: Wards.QuestNeeds,
	credits: number,
	reputation: number,
}

-- What a decision needs to know; a snapshot and an account both have it.
export type Record = { flags: { [string]: number }?, licenses: { [string]: number }?, delivered: { [string]: number }?, faction: string? }

local FOLK_TAG = "UptownFolk"

local Quests = {}

Quests.List = {} :: { [string]: Quest }
Quests.Order = {} :: { string }

for _, ward in Wards.list do
	for id, quest in ward.quests or {} do
		assert(Quests.List[id] == nil, `the quest {id} exists twice`)
		Quests.List[id] = {
			id = id,
			ward = ward.id,
			region = Regions.ofDistrict(ward.district),
			key = `{id}.v{quest.version or 1}`,
			giver = quest.giver,
			steps = quest.steps,
			needs = quest.needs or {},
			credits = quest.credits,
			reputation = quest.reputation,
		}
		table.insert(Quests.Order, id)
	end
end
table.sort(Quests.Order)

local function progress(record: Record, quest: Quest): number
	return if record.flags then record.flags[quest.key] or 0 else 0
end

function Quests.isDone(record: Record, id: string): boolean
	local quest = Quests.List[id]
	return progress(record, quest) > #quest.steps
end

-- The step this courier is on, or nil when the quest is not running.
function Quests.step(record: Record, id: string): (Wards.QuestStep?, number)
	local quest = Quests.List[id]
	local index = progress(record, quest)
	return quest.steps[index], index
end

-- What this courier answered in a quest that asks something, or nil. It is kept as the number of the answer.
function Quests.answerOf(record: Record, id: string): string?
	local quest = Quests.List[id]
	local index = if record.flags then record.flags[`{quest.key}.answer`] else nil
	for _, step in if index then quest.steps else {} do
		if step.decide then
			return step.decide[index]
		end
	end
	return nil
end

-- The quest that waits for this answer now, and where the answer stands in its list.
function Quests.asking(record: Record, answer: string): (string?, number?)
	for _, id in Quests.Order do
		local step = Quests.step(record, id)
		local index = if step and step.decide then table.find(step.decide, answer) else nil
		if index then
			return id, index
		end
	end
	return nil, nil
end

-- The quests that come before this one.
function Quests.before(id: string): { string }
	local needs = Quests.List[id].needs
	return if needs.quests then needs.quests elseif needs.quest then { needs.quest } else {}
end

-- The first of them that is not over, or nil.
function Quests.missing(record: Record, id: string): string?
	for _, other in Quests.before(id) do
		if not Quests.isDone(record, other) then
			return other
		end
	end
	return nil
end

-- Can it be started now?
function Quests.isOpen(record: Record, id: string): boolean
	local quest = Quests.List[id]
	local needs = quest.needs
	return progress(record, quest) == 0
		and Regions.mayVisit(record.faction, quest.region)
		and (needs.license == nil or (record.licenses ~= nil and record.licenses[needs.license] ~= nil))
		and Quests.missing(record, id) == nil
		and (needs.delivered == nil or (record.delivered ~= nil and (record.delivered[needs.delivered] or 0) > 0))
end

-- The quest that a talk with this person would move: one that waits for them first, then one they have to give.
function Quests.matterOf(record: Record, person: string): string?
	for _, id in Quests.Order do
		local step = Quests.step(record, id)
		if step and step.talk == person then
			return id
		end
	end
	for _, id in Quests.Order do
		if Quests.List[id].giver == person and Quests.isOpen(record, id) then
			return id
		end
	end
	return nil
end

-- The quests whose open step is this contract, or this work in the field.
function Quests.waitingFor(record: Record, templateId: string): { string }
	local list = {}
	for _, id in Quests.Order do
		local step = Quests.step(record, id)
		if step and (step.deliver == templateId or step.field == templateId) then
			table.insert(list, id)
		end
	end
	return list
end

-- One of the quests that are running, `preferred` if it is one of them.
function Quests.running(record: Record, preferred: string?): string?
	if preferred and Quests.List[preferred] and Quests.step(record, preferred) then
		return preferred
	end
	for _, id in Quests.Order do
		if Quests.step(record, id) then
			return id
		end
	end
	return nil
end

-- Where somebody of the town stands.
local places: { [string]: BasePart } = {}
function Quests.whereIs(person: string): Vector3?
	local known = places[person]
	if known == nil or not known:IsDescendantOf(workspace) then
		for _, origin in CollectionService:GetTagged(FOLK_TAG) do
			if origin:IsA("BasePart") and origin.Parent and origin:IsDescendantOf(workspace) then
				places[origin.Parent.Name] = origin
			end
		end
		known = places[person]
	end
	return if known and known:IsDescendantOf(workspace) then known.Position else nil
end

return Quests
