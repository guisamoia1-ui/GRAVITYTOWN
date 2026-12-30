--!strict
-- Objective: what the courier should do next, from the state the server sent and where the avatar is. Pure: the HUD, the
-- waypoint and the action button all use the same answer, so they can never point at different things.

local ContractRules = require(script.Parent.ContractRules)
local DeliveryConfig = require(script.Parent.DeliveryConfig)
local Regions = require(script.Parent.Regions)

export type Snapshot = {
	faction: string?, -- UPTOWN when left out (Regions)
	credits: number,
	reputation: number,
	deliveries: number,
	upgrades: { [string]: boolean },
	loadout: { [string]: string }?, -- the equipment worn, by slot (Gear)
	deliveredInPhase: { [string]: number },
	delivered: { [string]: number }?, -- times each contract was ever paid
	lessons: { [string]: boolean }?,
	licenses: { [string]: number }?,
	flags: { [string]: number }?, -- how far each quest is (Quests)
	shiftSkipped: boolean?,
	field: any?, -- what the work in the field says about this courier (server/Field), read by FieldGuide
	contract: { id: string, templateId: string, status: ContractRules.Status, condition: number?, expressUntil: number? }?, -- the last one on the clock of GetServerTimeNow
}

export type Situation = {
	terminalId: string?, -- the terminal in reach
	nearestBoard: string, -- the closest terminal with a contract to take now, wherever it is
	position: Vector3?, -- of the avatar; only talk needs it
	height: number, -- of the avatar
	heights: { [string]: number }, -- of each terminal
	phase: "DOWN" | "UP",
	ward: string?, -- where the avatar is
	phaseId: number,
	anchored: boolean,
	hooked: boolean?, -- on the cable or at an edge the Gravity Hook holds
}

export type Action = "DELIVER" | "PICK_UP" | "OPEN_BOARD" | "LOOK" | "TALK" -- the last two only show something; the server hears of a talk when a quest is in it

local LANDING_MARGIN = 2
local DROP_HEIGHT = 12

local Objective = {}

-- Can this contract be accepted now, as far as this client knows? The server decides again.
-- Has this courier done, in this phase, all the neutral work there is for one? Pure; the server asks the same question.
function Objective.neutralSpent(deliveredInPhase: { [string]: number }, phaseId: number): boolean
	local count = 0
	for templateId, phase in deliveredInPhase do
		local template = DeliveryConfig.Templates[templateId]
		count += if phase == phaseId and template and template.region == Regions.NEUTRAL then 1 else 0
	end
	return count >= DeliveryConfig.NeutralPerPhase
end

local function notYet(snapshot: Snapshot, template: DeliveryConfig.Template, phaseId: number): boolean
	return (template.oncePerPhase and snapshot.deliveredInPhase[template.id] == phaseId)
		or (template.region == Regions.NEUTRAL and Objective.neutralSpent(snapshot.deliveredInPhase, phaseId))
end

function Objective.offerState(snapshot: Snapshot, templateId: string, phaseId: number): "OPEN" | "BUSY" | "NOT_YET" | "NEEDS_LICENSE"
	if snapshot.contract then
		return "BUSY"
	end
	local template = DeliveryConfig.Templates[templateId]
	if template.license and not (snapshot.licenses and snapshot.licenses[template.license]) then
		return "NEEDS_LICENSE"
	end
	if notYet(snapshot, template, phaseId) then
		return "NOT_YET"
	end
	return "OPEN"
end

-- Does this terminal have a contract that can be taken in this phase?
function Objective.hasOpenOffer(snapshot: Snapshot, terminalId: string, phaseId: number): boolean
	for _, templateId in DeliveryConfig.Terminals[terminalId].offers do
		local template = DeliveryConfig.Templates[templateId]
		local allowed = template.license == nil or (snapshot.licenses ~= nil and snapshot.licenses[template.license] ~= nil)
		if allowed and not notYet(snapshot, template, phaseId) then
			return true
		end
	end
	return false
end

-- The one thing the action button does here, or nil. Delivering comes before everything else.
function Objective.action(snapshot: Snapshot, terminalId: string?): Action?
	if terminalId == nil then
		return nil
	end
	local contract = snapshot.contract
	if contract then
		local template = DeliveryConfig.Templates[contract.templateId]
		if contract.status == "ACCEPTED" and terminalId == template.origin then
			return "PICK_UP"
		elseif contract.status ~= "ACCEPTED" and terminalId == template.destination then
			return "DELIVER"
		end
	end
	local terminal = DeliveryConfig.Terminals[terminalId]
	return if #terminal.offers > 0 or #terminal.shop > 0 then "OPEN_BOARD" else nil
end

-- The terminal to go to and the string keys that explain it.
function Objective.current(snapshot: Snapshot, situation: Situation): { target: string, titleKey: string, hintKey: string }
	local contract = snapshot.contract
	if contract == nil then
		if snapshot.deliveries == 0 then
			local first = Regions.of(snapshot.faction).firstTerminal
			local near = situation.nearestBoard == first
			return { target = first, titleKey = "objective.first", hintKey = if near then "hint.first" else "hint.first.far" }
		end
		local target = situation.nearestBoard
		return { target = target, titleKey = `objective.next.{target}`, hintKey = "hint.next" }
	end
	local template = DeliveryConfig.Templates[contract.templateId]
	if contract.status == "ACCEPTED" then
		return { target = template.origin, titleKey = `objective.pickup.{template.origin}`, hintKey = "hint.pickup" }
	end
	local above = situation.height - (situation.heights[template.destination] or 0) -- over the destination's floor
	local hint = if template.levelHints then template.levelHints[situation.phase] else "hint.level"
	if template.route == "UP" then
		if above > -LANDING_MARGIN then
			hint = "hint.up.land"
		elseif situation.phase == "DOWN" then
			hint = "hint.up.wait"
		else
			hint = if situation.anchored then "hint.up.release" else "hint.up.fly"
		end
	elseif template.route == "DOWN" then
		if above < DROP_HEIGHT then
			hint = "hint.down.street"
		else
			hint = if situation.phase == "UP" then "hint.down.wait" else "hint.down.drop"
		end
	end
	return { target = template.destination, titleKey = `objective.deliver.{template.destination}`, hintKey = hint }
end

return Objective
