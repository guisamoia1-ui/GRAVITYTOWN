--!strict
-- Wards: what the game knows about each ward besides its shape: counters, contracts, people and words. One module per
-- ward, named by its id. The list of wards comes from the plans in src/gt002/art/wards (WardAtlas, written by the build),
-- so a new ward is one plan and one module here; no controller, service or interface names a ward.

local WardAtlas = require(script.Parent:WaitForChild("WardAtlas")) :: any

export type CargoLook = {
	asset: string, -- a model CargoArt can carry
	labelKey: string?, -- text for a cargo without a printed destination
}

export type Contract = {
	origin: string, -- terminal where it is accepted and picked up
	destination: string, -- terminal where it is delivered
	credits: number,
	reputation: number,
	route: ("LEVEL" | "UP" | "DOWN")?, -- LEVEL when left out
	oncePerPhase: boolean?,
	levelHints: { DOWN: string, UP: string }?,
	cargo: CargoLook,
	license: string?, -- needed to accept it. Streets are free; only work asks for a licence
	kind: ("NORMAL" | "FRAGILE" | "HEAVY")?, -- how the cargo behaves (CargoRules); NORMAL when left out
	express: number?, -- seconds from the pickup for the express bonus
}

export type Counter = {
	offers: { string }?,
	shop: { string }?, -- pieces of the catalogue (Gear) that are sold here
	host: string?, -- who stands there: the name of a PERSON of the plan
}

-- One step of a quest: a talk with a person of the town, or a contract delivered while the step is open. With `decide` the
-- talk is a question: its words are quest.<ID>.ask and quest.<ID>.ask.<ANSWER>, and what is said from there on may have
-- the answer behind its key. No answer changes a reward or what comes next. `field` is work that has no counter, by one of
-- the names it counts under (FieldConfig.Awards).
export type QuestStep = { talk: string?, deliver: string?, field: string?, decide: { string }? }
export type QuestNeeds = { license: string?, quest: string?, quests: { string }?, delivered: string? } -- `quests` is for more than one
-- Its words are quest.<ID> (the title), quest.<ID>.todo.<step>, and what is said: quest.<ID>.say.<step>, where step 0 is
-- the giver's opening; a second line of the same person has the same key with .2.
export type Quest = {
	giver: string,
	version: number?, -- 1 when left out
	needs: QuestNeeds?,
	steps: { QuestStep },
	credits: number,
	reputation: number,
}

export type Ward = {
	id: string,
	district: string,
	counters: { [string]: Counter },
	contracts: { [string]: Contract },
	extraOffers: { [string]: { string } }?, -- contracts of this ward that a counter of another ward hands out
	quests: { [string]: Quest }?,
	folk: { [string]: number }?, -- people without a counter, and how many lines they have
	text: { [string]: string },
}

local Wards = {}

Wards.list = {} :: { Ward }
Wards.byId = {} :: { [string]: Ward }

local ids = {}
for id in WardAtlas do
	table.insert(ids, id)
end
table.sort(ids) -- the same order on every machine
for _, id in ids do
	local ward = require(script:WaitForChild(id)) :: any
	assert(ward.id == id, `the ward module {id} says it is {ward.id}`)
	Wards.byId[id] = ward
	table.insert(Wards.list, ward)
end

return Wards
