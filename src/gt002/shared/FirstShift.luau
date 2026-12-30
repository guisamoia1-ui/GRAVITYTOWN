--!strict
-- FirstShift: the guided first working day of a courier. Pure: from the state the server sent, where the avatar is and
-- the few things this player has already seen, it says which step comes now, where to go and what to do there.
--
-- It never changes the clock, money, cargo or gravity. A delivery step is done when the server's own state says that
-- the contract was delivered, so it can be done in any order, before the step comes up or while the shift is skipped.
-- Two players are always independent: nothing here is shared or sent to the server.
--
-- This one is Uptown's. FirstShift.of(faction) gives the shift of a courier's own side, with the same functions.

local DeliveryConfig = require(script.Parent.DeliveryConfig)
local LowerShift = require(script.Parent.LowerShift)
local Objective = require(script.Parent.Objective)

export type StepId = string -- one of Steps, or DONE

-- What this player has seen in this session. Lives on the client and is never saved. Whoever comes back is recognised by
-- what the server saved: deliveries it paid and the lesson it saw.
export type Memory = {
	skipped: boolean,
	read: boolean, -- looked up at the clock with the keeper
	gripped: boolean, -- held a ring with a lot of DOWN left: enough practice, no idle waiting
	hung: boolean, -- held on while gravity turned UP
	roofSeen: boolean, -- looked out from Roof 7, or down the first shaft
}

export type Guidance = {
	step: StepId,
	stage: string, -- changes when something to say about it changes
	target: string, -- a terminal or a place
	titleKey: string,
	hintKey: string,
	recommend: string?, -- the contract to take at the board
	action: Objective.Action?, -- replaces what the button does here
}

export type Situation = Objective.Situation & { remaining: number }

local FirstShift = {}

-- In the order in which a new courier needs them.
FirstShift.Steps = { "LOCAL", "TOWER", "CLOCK", "CLIP", "PRODUCE", "UPPER", "RETURN" } :: { StepId }

-- Points that are not counters. The position is read from the world, by the anchor's Id.
FirstShift.Places = { RING = { anchorId = "ANCHOR_SQUARE_W" } } :: { [string]: { anchorId: string } }

-- The delivery after which holding a ring is a lesson.
FirstShift.LessonAfter = "TOWER"

-- With more DOWN left than this, holding a ring once is enough; with less, waiting for the turn is worth it.
FirstShift.RING_PATIENCE_SECONDS = 22
-- With more DOWN left than this, there is time for another contract before the climb.
FirstShift.SPARE_SECONDS = 32

local HOME = "CLOCKGATE" -- the whole shift happens in this ward
local ROOF_HEIGHT = 40 -- above this, in that ward, the courier is on the level of Roof 7
local ALOFT_HEIGHT = 14 -- above this and below the roof level: rising, or resting in a net

-- Other wards are higher than Roof 7, and nobody there is "on the roof".
local function isOnRoof(situation: Situation): boolean
	return situation.height > ROOF_HEIGHT and (situation.ward == nil or situation.ward == HOME)
end

function FirstShift.newMemory(): Memory
	return { skipped = false, read = false, gripped = false, hung = false, roofSeen = false }
end

local function delivered(snapshot: Objective.Snapshot, templateId: string): boolean
	return snapshot.deliveredInPhase[templateId] ~= nil or (snapshot.delivered ~= nil and (snapshot.delivered[templateId] or 0) > 0)
end

function FirstShift.isDone(step: StepId, snapshot: Objective.Snapshot, memory: Memory): boolean
	if (step == "CLOCK" or step == "CLIP") and snapshot.lessons and snapshot.lessons.CLIP then
		return true -- nobody needs either lesson twice
	end
	if step == "CLOCK" then
		return memory.read or memory.gripped or memory.hung
	elseif step == "CLIP" then
		return memory.gripped or memory.hung
	end
	return delivered(snapshot, step)
end

function FirstShift.countDone(snapshot: Objective.Snapshot, memory: Memory): number
	local count = 0
	for _, step in FirstShift.Steps do
		count += if FirstShift.isDone(step, snapshot, memory) then 1 else 0
	end
	return count
end

-- The first step that is left. On the roof the way back comes first: nobody is sent down with empty hands.
function FirstShift.step(snapshot: Objective.Snapshot, situation: Situation, memory: Memory): StepId
	if isOnRoof(situation) and delivered(snapshot, "UPPER") and not delivered(snapshot, "RETURN") then
		return "RETURN"
	end
	for _, step in FirstShift.Steps do
		if not FirstShift.isDone(step, snapshot, memory) then
			return step
		end
	end
	return "DONE"
end

local function isAloft(situation: Situation): boolean
	return situation.phase == "UP" and (situation.ward == nil or situation.ward == HOME) and situation.height > ALOFT_HEIGHT and situation.height < ROOF_HEIGHT + ALOFT_HEIGHT and not situation.anchored
end

-- The contract in hand is always what is guided, whatever step it belongs to.
local function carry(step: StepId, snapshot: Objective.Snapshot, situation: Situation): Guidance
	local contract = snapshot.contract :: any
	local base = Objective.current(snapshot, situation)
	local id: string, status = contract.templateId, contract.status
	local stage = `{id}.{status}`
	local hint, action = base.hintKey, nil :: Objective.Action?
	if table.find(FirstShift.Steps :: { string }, id) == nil then
		return { step = step, stage = stage, target = base.target, titleKey = base.titleKey, hintKey = hint, recommend = nil, action = nil }
	elseif status == "ACCEPTED" then
		hint = `shift.pickup.{id}`
	elseif id == "LOCAL" or id == "TOWER" or id == "PRODUCE" then
		if situation.phase == "UP" and id ~= "LOCAL" then
			stage ..= ".UP"
		end
		if id == "LOCAL" then
			hint = "shift.carry.LOCAL"
		end
	elseif id == "UPPER" then
		if base.hintKey == "hint.up.wait" then
			hint = if situation.anchored then "shift.up.held" else "shift.up.hold"
			stage ..= if situation.anchored then ".HELD" else ".WAIT"
		elseif base.hintKey == "hint.up.release" then
			hint, stage = "shift.up.release", stage .. ".RELEASE"
		end
	elseif id == "RETURN" and base.hintKey == "hint.down.wait" then
		stage ..= ".WAIT"
	end
	return { step = step, stage = stage, target = base.target, titleKey = base.titleKey, hintKey = hint, recommend = nil, action = action }
end

local function ring(situation: Situation, memory: Memory): Guidance
	local title, hint, stage = "shift.clip", "shift.clip.near", "CLIP"
	if situation.anchored then
		if situation.phase == "UP" then
			title, hint, stage = "shift.clip.stay", "shift.clip.stay.hint", "CLIP.HUNG"
		else
			title, hint, stage = "shift.clip.keep", "shift.clip.keep.hint", "CLIP.HELD"
		end
	elseif situation.phase == "UP" then
		hint, stage = "shift.clip.roof", "CLIP.UP"
	end
	return { step = "CLIP", stage = stage, target = "RING", titleKey = title, hintKey = hint, recommend = nil, action = nil }
end

-- What to do now, or nil when the shift is over or skipped: then the ordinary objective applies.
function FirstShift.current(snapshot: Objective.Snapshot, situation: Situation, memory: Memory): Guidance?
	if memory.skipped then
		return nil
	end
	local step = FirstShift.step(snapshot, situation, memory)
	if step == "DONE" then
		return nil
	elseif snapshot.contract then
		return carry(step, snapshot, situation)
	end
	-- Still on the ring after the lesson: letting go is the next thing, not the next contract.
	if situation.anchored and (step == "CLIP" or step == "CLOCK" or (step == "PRODUCE" and not isOnRoof(situation))) then
		if step == "PRODUCE" then
			local hanging = situation.phase == "UP"
			return {
				step = "CLIP",
				stage = if hanging then "CLIP.HUNG" else "CLIP.GRIPPED",
				target = "RING",
				titleKey = if hanging then "shift.clip.stay" else "shift.clip.good",
				hintKey = if hanging then "shift.clip.stay.hint" else "shift.clip.good.hint",
				recommend = nil,
				action = nil,
			}
		end
		return ring(situation, memory)
	end
	if step == "CLOCK" then
		return {
			step = step,
			stage = "CLOCK",
			target = "TOWER_CLOCK",
			titleKey = "shift.clock",
			hintKey = "shift.clock.hint",
			recommend = nil,
			action = if situation.terminalId == "TOWER_CLOCK" then "LOOK" else nil,
		}
	elseif step == "CLIP" then
		return ring(situation, memory)
	end

	local template = DeliveryConfig.Templates[step]
	local target = template.origin
	local title, hint, recommend, action = `shift.take.{step}`, `shift.take.{step}.hint`, step :: string, nil :: Objective.Action?
	local stage = `{step}.TAKE`
	if step == "RETURN" then
		if not isOnRoof(situation) then
			-- Down again without the cargo of the way back: the way to Roof 7 is another climb, and it pays.
			target, title, hint, recommend, stage = "DISPATCH_GROUND", "shift.climb_again", "shift.climb_again.hint", "UPPER", "RETURN.AGAIN"
		elseif not memory.roofSeen then
			title, hint, recommend, stage = "shift.look", "shift.look.hint", nil :: any, "RETURN.LOOK"
			action = if situation.terminalId == target then "LOOK" else nil
		end
	elseif isOnRoof(situation) then
		hint = if situation.phase == "UP" then "hint.down.wait" else "hint.down.drop"
	elseif step == "PRODUCE" then
		hint = if situation.phase == "UP" then "shift.take.PRODUCE.up" else hint
		stage ..= if situation.phase == "UP" then ".UP" else ""
	elseif step == "UPPER" and situation.phase == "DOWN" and situation.remaining > FirstShift.SPARE_SECONDS then
		local mk2 = DeliveryConfig.Upgrades.MK2
		hint = if snapshot.credits >= mk2.price and not snapshot.upgrades.MK2 then "shift.take.UPPER.mk2" else "shift.take.UPPER.spare"
	end
	if isAloft(situation) then
		hint, stage = if situation.hooked then "shift.hooked" else "shift.net", if situation.hooked then stage else "NET"
	end
	return { step = step, stage = stage, target = target, titleKey = title, hintKey = hint, recommend = recommend, action = action }
end

-- The shift of one side of the city: Steps, Places, LessonAfter, isDone, countDone, step and current.
function FirstShift.of(faction: string?): any
	return if faction == "DOWNTOWN" then LowerShift else FirstShift
end

-- What this moment teaches: call it on every frame, before `current`. Returns true when something new was learned.
function FirstShift.observe(snapshot: Objective.Snapshot, situation: Situation, memory: Memory): boolean
	if not situation.anchored or not delivered(snapshot, FirstShift.of(snapshot.faction).LessonAfter) then
		return false
	end
	if situation.phase == "UP" and not memory.hung then
		memory.hung = true
		return true
	elseif situation.phase == "DOWN" and not memory.gripped and situation.remaining > FirstShift.RING_PATIENCE_SECONDS then
		memory.gripped = true
		return true
	end
	return false
end

return FirstShift
