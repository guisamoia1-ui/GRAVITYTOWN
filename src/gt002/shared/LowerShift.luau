--!strict
-- LowerShift: the first shift of a courier of the Undertow, behind the same functions as FirstShift. Pure, and the same
-- promises: it changes nothing, a delivery counts in any order, and it can be skipped.
--
-- It teaches what Downtown asks for: the bell, a ring held through the turn, a shaft down, the shaft back up, and that
-- there is always a covered stair beside it. Its five deliveries pay exactly the 7 Reputation of a Smuggler.

local DeliveryConfig = require(script.Parent.DeliveryConfig)
local Objective = require(script.Parent.Objective)

local LowerShift = {}

LowerShift.Steps = { "FIRST_DROP", "BELL", "CLIP", "UNDER_COUNTER", "NIGHT_BREAD", "LONG_WAY_UP", "BELT_BUCKLES" }
LowerShift.Places = { BELL_RING = { anchorId = "DROPGATE_BELL_RING" } } :: { [string]: { anchorId: string } }
LowerShift.LessonAfter = "FIRST_DROP" -- the server watches for the lesson with the ring from this delivery on

local BELL = "OLD_SALLOW" -- the counter under the bell

local function delivered(snapshot: Objective.Snapshot, templateId: string): boolean
	return snapshot.deliveredInPhase[templateId] ~= nil or (snapshot.delivered ~= nil and (snapshot.delivered[templateId] or 0) > 0)
end

function LowerShift.isDone(step: string, snapshot: Objective.Snapshot, memory: any): boolean
	local learned = memory.gripped or memory.hung or (snapshot.lessons ~= nil and snapshot.lessons.CLIP == true)
	if step == "BELL" then
		return memory.read or learned
	elseif step == "CLIP" then
		return learned
	end
	return delivered(snapshot, step)
end

function LowerShift.countDone(snapshot: Objective.Snapshot, memory: any): number
	local count = 0
	for _, step in LowerShift.Steps do
		count += if LowerShift.isDone(step, snapshot, memory) then 1 else 0
	end
	return count
end

function LowerShift.step(snapshot: Objective.Snapshot, _: any, memory: any): string
	for _, step in LowerShift.Steps do
		if not LowerShift.isDone(step, snapshot, memory) then
			return step
		end
	end
	return "DONE"
end

local function ring(situation: any): any
	local title, hint, stage = "shift.clip", "shift.clip.near", "CLIP"
	if situation.anchored and situation.phase == "UP" then
		title, hint, stage = "shift.clip.hang", "shift.clip.hang.hint", "CLIP.HUNG"
	elseif situation.anchored then
		title, hint, stage = "shift.clip.keep", "shift.clip.keep.hint", "CLIP.HELD"
	elseif situation.phase == "UP" then
		hint, stage = "shift.clip.roof", "CLIP.UP"
	end
	return { step = "CLIP", stage = stage, target = "BELL_RING", titleKey = title, hintKey = hint, recommend = nil, action = nil }
end

function LowerShift.current(snapshot: Objective.Snapshot, situation: any, memory: any): any
	if memory.skipped then
		return nil
	end
	local step = LowerShift.step(snapshot, situation, memory)
	if step == "DONE" then
		return nil
	end
	local contract = snapshot.contract
	if contract then -- what is in hand is always what is guided
		local base = Objective.current(snapshot, situation)
		local id = contract.templateId
		local mine = table.find(LowerShift.Steps, id) ~= nil
		return {
			step = step,
			stage = `{id}.{contract.status}{if contract.status == "IN_TRANSIT" and situation.phase == "UP" then ".UP" else ""}`,
			target = base.target,
			titleKey = base.titleKey,
			hintKey = if mine and contract.status == "ACCEPTED" then `shift.pickup.{id}` else base.hintKey,
			recommend = nil,
			action = nil,
		}
	end
	local learning = step == "BELL" or step == "CLIP"
	if situation.anchored and (learning or step == "UNDER_COUNTER") then
		if learning then
			return ring(situation)
		end
		-- The lesson is over: letting go is the next thing.
		local hanging = situation.phase == "UP"
		return {
			step = "CLIP",
			stage = if hanging then "CLIP.HUNG" else "CLIP.GRIPPED",
			target = "BELL_RING",
			titleKey = if hanging then "shift.clip.hang" else "shift.clip.good",
			hintKey = if hanging then "shift.clip.hang.hint" else "shift.clip.good.hint",
			recommend = nil,
			action = nil,
		}
	end
	if step == "BELL" then
		return { step = step, stage = "BELL", target = BELL, titleKey = "shift.bell", hintKey = "shift.bell.hint", recommend = nil, action = if situation.terminalId == BELL then "LOOK" else nil }
	elseif step == "CLIP" then
		return ring(situation)
	end
	return {
		step = step,
		stage = `{step}.TAKE`,
		target = DeliveryConfig.Templates[step].origin,
		titleKey = `shift.take.{step}`,
		hintKey = `shift.take.{step}.hint`,
		recommend = step,
		action = nil,
	}
end

return LowerShift
