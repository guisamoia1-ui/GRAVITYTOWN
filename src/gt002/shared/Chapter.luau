--!strict
-- Chapter: "The Courier's Ledger", the story that joins the first shift to the top of the city. Pure. It is only a way of
-- reading what a courier has done: every page follows from a licence, a contract or a quest that is saved already, so
-- nothing is stored for it, nobody can claim a page, and whoever did the work before the chapter existed has the pages.
--
-- A page needs its words: ledger.<ID> (its name), ledger.<ID>.page (written when it is done). Each side of the city has
-- its own pages; a record without a faction reads those of Uptown.

local DeliveryConfig = require(script.Parent.DeliveryConfig)
local FieldConfig = require(script.Parent.FieldConfig)
local Quests = require(script.Parent.Quests)
local Regions = require(script.Parent.Regions)

export type Page = { id: string, license: string?, delivered: string?, quest: string? } -- all of what is given
-- What to do next for a page: earn a licence, make a delivery, or talk to somebody. `ward` is where.
export type Need = { kind: "LICENSE" | "DELIVER" | "TALK" | "GO_ON", id: string, person: string?, ward: string? }

local Chapter = {}

Chapter.Pages = {
	{ id = "FIRST_SHIFT", license = "CERTIFIED" },
	{ id = "ROOFTOPS", delivered = "ROPE_LOFT" },
	{ id = "GARDENS", license = "GARDEN_RUNNER", quest = "SLEEPING_ORCHID" },
	{ id = "HARBOR", license = "HARBOR_COURIER", quest = "LATE_SHIP" },
	{ id = "ARCHIVE", license = "CAPITAL_COURIER", quest = "OLD_HOURS" },
	{ id = "OBSERVATORY", delivered = "NIGHT_LOG" },
	{ id = "WHOLE_CITY", quest = "WHOLE_CITY" },
	{ id = "LAST_PAGE", quest = "LAST_PAGE" },
} :: { Page }

-- "What Falls Must Be Carried".
local downtown: { Page } = {
	{ id = "FIRST_DROP", quest = "THE_FIRST_DROP" },
	{ id = "TIN_RECEIPT", quest = "THE_TIN_RECEIPT" },
	{ id = "COPPER_DEBT", quest = "COPPER_DEBT" },
	{ id = "UNDER_THE_NET", quest = "UNDER_THE_NET" },
	{ id = "MANIFEST", quest = "SWITCHYARD_MANIFEST" },
	{ id = "LAMPS", quest = "THE_LAMPS" },
	{ id = "MISSING_ADDRESS", quest = "THE_MISSING_ADDRESS" },
	{ id = "UNSENT_LETTER", quest = "THE_UNSENT_LETTER" },
}

-- What both sides may write, about the ground between them. It comes on top: the chapter of each side is complete without it.
Chapter.Shared = {
	{ id = "BOTH_HALVES", quest = "BOTH_HALVES" },
	{ id = "GREAT_CARGO", delivered = "GREAT_CARGO" },
	{ id = "SAME_MANIFEST", quest = "SAME_MANIFEST" },
} :: { Page }

function Chapter.pagesOf(faction: string?): { Page }
	return if faction == "DOWNTOWN" then downtown else Chapter.Pages
end

-- The title of whoever has written every page. It gives nothing but the name.
Chapter.TITLE = "ledger.title.earned"

local function wasDelivered(record: Quests.Record, templateId: string): boolean
	return record.delivered ~= nil and (record.delivered[templateId] or 0) > 0
end

local function holds(record: Quests.Record, license: string): boolean
	return record.licenses ~= nil and record.licenses[license] ~= nil
end

function Chapter.isDone(record: Quests.Record, page: Page): boolean
	return (page.license == nil or holds(record, page.license))
		and (page.delivered == nil or wasDelivered(record, page.delivered))
		and (page.quest == nil or Quests.isDone(record, page.quest))
end

-- How many pages are written, and the first one that is not: nil when the ledger is full.
function Chapter.progress(record: Quests.Record): (number, Page?)
	local written, open = 0, nil :: Page?
	for _, page in Chapter.pagesOf(record.faction) do
		if Chapter.isDone(record, page) then
			written += 1
		elseif open == nil then
			open = page
		end
	end
	return written, open
end

function Chapter.isComplete(record: Quests.Record): boolean
	local _, open = Chapter.progress(record)
	return open == nil
end

local function delivery(record: Quests.Record, templateId: string): Need
	local template, place = DeliveryConfig.Templates[templateId], FieldConfig.Places[templateId]
	if place then -- work in the field
		return { kind = "DELIVER", id = templateId, ward = place.ward }
	elseif template.license and not holds(record, template.license) then
		return { kind = "LICENSE", id = template.license }
	end
	return { kind = "DELIVER", id = templateId, ward = DeliveryConfig.Terminals[template.origin].ward or Regions.List.UPTOWN.home }
end

-- What stands between a courier and a quest, down to the first thing that can be done now.
local function questNeed(record: Quests.Record, questId: string): Need
	local quest = Quests.List[questId]
	local needs = quest.needs
	if Quests.step(record, questId) then
		return { kind = "GO_ON", id = questId, ward = nil }
	elseif needs.license and not holds(record, needs.license) then
		return { kind = "LICENSE", id = needs.license }
	elseif Quests.missing(record, questId) then
		return questNeed(record, Quests.missing(record, questId) :: string)
	elseif needs.delivered and not wasDelivered(record, needs.delivered) then
		return delivery(record, needs.delivered)
	end
	return { kind = "TALK", id = questId, person = quest.giver, ward = quest.ward }
end

-- The next thing to do for a page, or nil when it is written.
function Chapter.need(record: Quests.Record, page: Page): Need?
	if Chapter.isDone(record, page) then
		return nil
	elseif page.license and not holds(record, page.license) then
		return { kind = "LICENSE", id = page.license }
	elseif page.delivered and not wasDelivered(record, page.delivered) then
		return delivery(record, page.delivered)
	end
	return questNeed(record, page.quest :: string)
end

return Chapter
