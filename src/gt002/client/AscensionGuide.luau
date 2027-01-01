--!strict
-- AscensionGuide: what the First Ascension, a run in a chamber or somebody on the back asks of this player now, in the form
-- of FieldGuide's advice: a place, what the action button does here, a small plate. And which marks stand in the world for
-- it (TrialMarks). It reads what the server sent and decides nothing.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AdriftRules = require(GravityTown:WaitForChild("AdriftRules"))
local AscensionRules = require(GravityTown:WaitForChild("AscensionRules"))
local EncounterRules = require(GravityTown:WaitForChild("EncounterRules"))
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local FieldConfig = require(GravityTown:WaitForChild("FieldConfig"))
local PulseRules = require(GravityTown:WaitForChild("PulseRules"))
local RescueRules = require(GravityTown:WaitForChild("RescueRules"))
local TrainingRules = require(GravityTown:WaitForChild("TrainingRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local FieldGuide = require(script.Parent.FieldGuide)
local Townsfolk = require(script.Parent.Townsfolk)

export type Shown = {
	id: string, -- the same as long as it is the same mark
	kind: "RING" | "DISC",
	need: string, -- PASS, DASH, LAND, HOOK, HOME
	at: CFrame, -- a ring looks along z, a disc lies on y
	radius: number,
	next: boolean, -- the one to go to now; false: the one after it
}


local LECTERN_STUDS = 9
local LESSON_STUDS, AGENT_STUDS = 30, 9 -- from here one may skip the lesson; so close to the agent one may ask for it again
local NEAR = 170 -- studs: closer than this one is led straight to a mark, not along the streets
local STAND_STUDS = 6 -- this close to the place a mark is taken from, one is told to look up and fire

local AscensionGuide = {}

AscensionGuide.wants = nil :: string? -- what somebody asked to be led to: a trial, the guardian, a place of the index

local function pips(done: number, all: number): string
	return string.rep("●", math.clamp(done, 0, all)) .. string.rep("○", math.max(all - done, 0))
end
AscensionGuide.pips = pips

local function flat(offset: Vector3): number
	return Vector3.new(offset.X, 0, offset.Z).Magnitude
end

-- Who needs help closest by, and where.
local function nearestLost(position: Vector3): (string?, Vector3?)
	local best, id, at = math.huge, nil :: string?, nil :: Vector3?
	for _, prop in CollectionService:GetTagged(FieldConfig.PROP_TAG) do
		local place = prop:GetAttribute("Rescue")
		if type(place) == "string" and prop:IsA("BasePart") and prop:IsDescendantOf(workspace) then
			local far = (prop.Position - position).Magnitude
			if far < best then
				best, id, at = far, place, prop.Position
			end
		end
	end
	return id, at
end

local function lead(target: string, point: Vector3, key: string, words: { [string]: string }?, direct: boolean?, soft: boolean?): FieldGuide.Lead
	return { target = target, point = point, pointKey = `{key}.place`, titleKey = key, hintKey = `{key}.hint`, words = words, direct = direct, soft = soft }
end

-- The lesson of the stabilizer: which part it is, how long until it turns, and the way out of it. The arrow says which way one
-- is carried, also to whoever wants little motion.
local function ofLesson(lesson: any): any
	local stage = lesson.stage
	return {
		title = UptownStrings.get(`lesson.{stage}`),
		line = UptownStrings.get(`lesson.{stage}.line`),
		till = if stage == "RAW_WARN" or stage == "STABLE_WARN" then lesson.till else nil,
		yes = nil,
		no = if stage == "LEAVE" then nil elseif lesson.replay then { key = "lesson.stop", action = "LESSON", id = "STOP" } else { key = "lesson.skip", action = "LESSON", id = "SKIP" },
	}
end

-- What the action button does here, whatever else is going on. `learns`: the hook is still being proven in the chamber; `step`
-- is how far the First Ascension is.
local function promptAt(position: Vector3, isFree: boolean, learns: boolean, step: number, adrift: any): FieldGuide.Request?
	if (position - ExplorationRules.StarMap.at).Magnitude < ExplorationRules.StarMap.reach then
		return { action = "READ_MAP", id = "STARMAP" }
	end
	local stone = ExplorationRules.stoneAt(position)
	if stone and step > 2 then -- also in the middle of something else: it asks for a moment only
		return { action = "READ_STONE", id = stone.id }
	end
	local page = ExplorationRules.findAt(position)
	if page and step > 2 then
		return { action = "READ_FIND", id = page.id }
	elseif not isFree then
		return nil
	elseif PulseRules.isInside(position) then
		local board = PulseRules.read(GravityTown)
		if board and (board.phase == "WARNING" or board.phase == "ACTIVE") and board.count < PulseRules.MOST then
			return { action = "PULSE", id = "JOIN" }
		end
	end
	local lectern = AscensionRules.Steps[#AscensionRules.Steps].at :: Vector3
	if (position - lectern).Magnitude < LECTERN_STUDS then
		return { action = "TRIALS", id = "" }
	elseif (position - EncounterRules.List.GUARDIAN.gate).Magnitude < EncounterRules.Fight.GateStuds - 2 then
		return { action = "GUARDIAN_GATE", id = "" } -- opens a page; nothing is asked of the server (CourierHud)
	elseif TrainingRules.startAt(position) == "FLIGHT" then
		return { action = "TRAIN", id = "FLIGHT" }
	elseif step > 2 and Townsfolk.nearest(position, AGENT_STUDS) == "Mentor" then
		return { action = "LESSON", id = "REPLAY" } -- once the rings over the square are behind them
	elseif TrainingRules.isOnPad(TrainingRules.Vectors.pads[1], position) then
		return { action = "TRAIN", id = "VECTORS" }
	elseif not learns and TrainingRules.startAt(position) == "HOOK" and Players.LocalPlayer:GetAttribute("CanHook") then
		return { action = "TRAIN", id = "HOOK" }
	end
	local crate = if step > 2 then AdriftRules.crateAt(position, if adrift then adrift.done else nil) else nil
	if crate then
		return { action = "ADRIFT", id = tostring(crate) }
	end
	local id, at = nearestLost(position)
	if id and at and RescueRules.isAt(position, at, RescueRules.HAND_STUDS) then
		return { action = "CARRY", id = id }
	end
	return nil
end

local function ofTraining(run: any): FieldGuide.Advice
	local key = `training.{run.trial}`
	local all, done, point = 0, 0, Vector3.zero
	if run.trial == "FLIGHT" then
		local rings = TrainingRules.Flight.rings
		all, done, point = #rings + 1, run.mark - 1, rings[run.mark] or TrainingRules.Flight.landing
	elseif run.trial == "HOOK" then
		local marks = TrainingRules.Hook.marks
		local mark = marks[run.mark]
		all, done, point = #marks + 1, run.mark - 1, if mark then mark.at else TrainingRules.Hook.landing
	else
		local pads = TrainingRules.Vectors.pads
		all, done = #pads - 1, run.mark - 1
		point = pads[math.min(run.mark + 1, #pads)].at
	end
	local words = { marks = pips(done, all) }
	return {
		lead = lead(`training/{run.trial}/{run.mark}`, point, key, words, true),
		prompt = nil,
		weak = false,
		panel = { title = UptownStrings.get(key, words), line = UptownStrings.get(`{key}.hint`), till = nil, yes = nil, no = { key = "training.stop", action = "TRAIN", id = "STOP" } },
		tools = nil,
	}
end

-- A trial that stands ready in the chamber: to where it begins, and how to put it away again.
local function ofSession(session: any, flags: { [string]: number }, position: Vector3, prompt: FieldGuide.Request?): FieldGuide.Advice
	local mode = session.mode :: TrainingRules.Trial
	local record = TrainingRules.record(flags, mode)
	local start = TrainingRules.startOf(mode)
	local name, clean = UptownStrings.get(`training.{mode}.name`), pips(record.clean, TrainingRules.MASTERY)
	local words = { trial = name, marks = clean }
	local here = TrainingRules.startAt(position) == mode
	return {
		lead = lead(`session/{mode}`, start, `session.{mode}`, words, (position - start).Magnitude < NEAR),
		prompt = prompt,
		weak = false,
		panel = {
			title = UptownStrings.get("session.ready", { trial = name, marks = clean }),
			line = UptownStrings.get(if here then "session.here" else `session.{mode}.hint`),
			till = nil,
			yes = nil,
			no = { key = "session.clear", action = "TRAIN", id = "CLEAR" },
		},
		tools = nil,
	}
end

-- The Orbital Pulse, for somebody who has joined: the nearest anchor that still sleeps and can be reached with this pull.
local function ofPulse(position: Vector3): FieldGuide.Advice?
	local board = PulseRules.read(GravityTown)
	if board == nil then
		return nil
	end
	local best, far, done = PulseRules.CENTRE, math.huge, 0
	for index, anchor in PulseRules.Anchors do
		local away = (anchor.at - position).Magnitude + (if anchor.up == board.up then 0 else 200)
		if board.charges[index] >= 1 then
			done += 1
		elseif away < far then
			best, far = anchor.at, away
		end
	end
	local key = if board.phase == "WARNING" then "pulse.waits" elseif far >= 200 then "pulse.other" elseif board.up then "pulse.up" else "pulse.down"
	local steady = pips(done, #PulseRules.Anchors)
	return {
		lead = lead(`pulse/{key}/{done}`, best, key, { marks = steady }, true),
		prompt = nil,
		weak = false,
		panel = { title = UptownStrings.get("pulse.title", { marks = steady }), line = UptownStrings.get(`{key}.hint`), till = board.till, yes = nil, no = { key = "pulse.leave", action = "PULSE", id = "LEAVE" } },
		tools = nil,
	}
end

-- The floating cargo: with a crate on the back to the ring of the dock; before and after that, near by, how many are still out
-- there, and the way to the next one.
local function ofAdrift(adrift: any, position: Vector3): FieldGuide.Advice?
	local count, all = AdriftRules.count(adrift.done), #AdriftRules.Crates
	local marks = { marks = pips(count, all) }
	if adrift.carrying then
		return {
			lead = lead("adrift/dock", AdriftRules.Dock, "adrift.home", marks, true),
			prompt = nil,
			weak = false,
			panel = { title = UptownStrings.get("adrift.home", { marks = marks.marks }), line = UptownStrings.get("adrift.home.hint"), till = nil, yes = nil, no = { key = "adrift.leave", action = "ADRIFT", id = "LEAVE" } },
			tools = nil,
		}
	elseif count == all or (position - AdriftRules.Dock).Magnitude > AdriftRules.NEAR then
		return nil
	end
	for index, crate in AdriftRules.Crates do
		if not adrift.done[index] then
			local first = lead(`adrift/{index}`, crate.at, "adrift.next", marks, true)
			first.hintKey = if crate.up then "adrift.next.up" else "adrift.next.hint"
			return { lead = first, prompt = nil, weak = true, panel = nil, tools = nil }
		end
	end
	return nil
end

-- The run over the roofs of the west, once the first of them has been reached.
local function ofRoof(roof: any): FieldGuide.Advice
	local marks = ExplorationRules.Roof.marks
	local reached = pips(roof.mark - 1, #marks)
	return {
		lead = lead(`roof/{roof.mark}`, marks[math.min(roof.mark, #marks)].at, "roof.run", { marks = reached }, true),
		prompt = nil,
		weak = false,
		panel = { title = UptownStrings.get("roof.run", { marks = reached }), line = UptownStrings.get("roof.run.hint"), till = roof.till, yes = nil, no = { key = "roof.leave", action = "ROOF", id = "STOP" } },
		tools = nil,
	}
end

-- The fight with the guardian: where it is, or who needs a hand, and the way out of it.
local function ofFight(encounter: any): FieldGuide.Advice
	local me = Players.LocalPlayer
	local point, key = EncounterRules.List[encounter.id].arena, "encounter.fight"
	if me:GetAttribute("Down") then
		key = "encounter.down"
	else
		for _, id in encounter.down or {} do
			local friend = Players:GetPlayerByUserId(id)
			local root = if friend and friend.Character then friend.Character.PrimaryPart else nil
			if root then
				point, key = root.Position, "encounter.help"
				break
			end
		end
	end
	return {
		lead = lead("encounter/fight", point, key, nil, true),
		prompt = nil,
		weak = false,
		panel = { title = UptownStrings.get(key), line = UptownStrings.get(`{key}.hint`), till = encounter.till, yes = nil, no = { key = "encounter.leave", action = "GUARDIAN", id = "STOP" } },
		tools = nil,
	}
end

-- What other players want of this one: a question, or a call that was answered. It takes the plate only where nothing else
-- needs it, and never the place of what a player is doing.
function AscensionGuide.social(snapshot: any, advice: FieldGuide.Advice?): FieldGuide.Advice?
	local field = snapshot.field or {}
	local party, call = field.party, field.encounter
	local result: FieldGuide.Advice = if advice then table.clone(advice) else { lead = nil, prompt = nil, weak = true, panel = nil, tools = nil }
	if result.panel then
		return advice
	elseif party and party.asked then
		result.panel = {
			title = UptownStrings.get("party.wants", { name = party.asked.name }),
			line = UptownStrings.get("party.wants.line"),
			till = party.asked.till,
			yes = { key = "party.yes", action = "PARTY_YES", id = "" },
			no = { key = "party.no", action = "PARTY_NO", id = "" },
		}
		return result
	elseif call == nil or call.state ~= "CALL" then
		return advice
	end
	local mine, yes, all = nil :: string?, 0, 0
	for _, entry in call.answers do
		all += 1
		yes += if entry.answer == "YES" then 1 else 0
		if entry.id == Players.LocalPlayer.UserId then
			mine = entry.answer
		end
	end
	if call.leader == Players.LocalPlayer.UserId then
		result.panel = {
			title = UptownStrings.get("encounter.wait", { count = tostring(yes), all = tostring(all) }),
			line = UptownStrings.get("encounter.wait.line"),
			till = call.till,
			yes = if yes > 1 then { key = "encounter.begin", action = "GUARDIAN", id = "GO" } else nil,
			no = { key = "encounter.leave", action = "GUARDIAN", id = "STOP" },
		}
	elseif mine == "ASKED" then
		result.panel = {
			title = UptownStrings.get("encounter.calls", { name = call.name }),
			line = UptownStrings.get("encounter.calls.line"),
			till = call.till,
			yes = { key = "encounter.yes", action = "GUARDIAN", id = "YES" },
			no = { key = "encounter.no", action = "GUARDIAN", id = "NO" },
		}
	elseif mine == "YES" then
		result.lead = lead("encounter/meet", EncounterRules.List[call.id].gate, "encounter.meet")
		result.panel = { title = UptownStrings.get("encounter.meet"), line = UptownStrings.get("encounter.meet.hint"), till = call.till, yes = nil, no = { key = "encounter.no", action = "GUARDIAN", id = "NO" } }
	else
		return advice
	end
	return result
end

-- `mastery` is what comes after the Ascension: a suggestion that gives way to everything a player chose.
local function mastery(flags: { [string]: number }): FieldGuide.Lead?
	local wanted = AscensionGuide.wants
	if wanted and EncounterRules.List[wanted] then
		return lead(`trial/{wanted}`, EncounterRules.List[wanted].gate, `mastery.{wanted}`, nil, false, false)
	elseif wanted then
		for _, entry in ExplorationRules.Entries do
			local at = ExplorationRules.leadOf(flags, entry)
			if entry.id == wanted and entry.group ~= "TRIAL" and at then
				if ExplorationRules.has(flags, entry) and entry.group ~= "MEETING" then
					AscensionGuide.wants = nil -- arrived
					break
				end
				local result = lead(`place/{wanted}`, at, "explore.lead", { name = UptownStrings.get(`ex.{wanted}`) }, false, false)
				if entry.group == "STONE" or entry.later then
					result.hintKey = `ex.{wanted}.hint` -- what it takes to get there
				end
				result.pointKey = `ex.{wanted}`
				return result
			end
		end
	end
	for _, trial in TrainingRules.Modes do
		local record = TrainingRules.record(flags, trial)
		if (wanted == nil and trial ~= "HOOK" and not record.mastered) or wanted == trial then
			-- To the lectern first: what one trains stands in the chamber only once it was chosen.
			local at = AscensionRules.Steps[#AscensionRules.Steps].at :: Vector3
			return lead(`trial/{trial}`, at, `mastery.{trial}`, { marks = pips(record.clean, TrainingRules.MASTERY) }, false, wanted == nil)
		end
	end
	return nil
end

function AscensionGuide.read(snapshot: any, position: Vector3): FieldGuide.Advice?
	local field = snapshot.field or {}
	local state, run, rescue = field.ascension, field.training, field.rescue
	if field.encounter and field.encounter.state == "FIGHT" then
		return ofFight(field.encounter)
	elseif run then
		return ofTraining(run)
	elseif field.pulse then
		return ofPulse(position)
	elseif field.adrift and field.adrift.carrying then
		return ofAdrift(field.adrift, position)
	elseif rescue and rescue.carrying then
		return {
			lead = lead("rescue/shelter", RescueRules.Shelter, "rescue.home", nil, (position - RescueRules.Shelter).Magnitude < 60),
			prompt = nil,
			weak = false,
			panel = { title = UptownStrings.get("rescue.home"), line = UptownStrings.get("rescue.home.hint"), till = nil, yes = nil, no = { key = "rescue.leave", action = "CARRY_LEAVE", id = "" } },
			tools = nil,
		}
	elseif state == nil then
		return nil
	end
	if state.lesson and state.lesson.replay then
		return { lead = nil, prompt = nil, weak = false, panel = ofLesson(state.lesson), tools = nil }
	end
	local advice: FieldGuide.Advice = { lead = nil, prompt = promptAt(position, snapshot.contract == nil, state.id == "HOOK", state.step, field.adrift), weak = true, panel = nil, tools = nil }
	if field.session and state.id ~= "HOOK" then
		return ofSession(field.session, snapshot.flags or {}, position, advice.prompt)
	elseif field.roof then
		return ofRoof(field.roof)
	elseif state.id == "DONE" then
		local adrift = if field.adrift then ofAdrift(field.adrift, position) else nil
		advice.lead = if adrift then adrift.lead else mastery(snapshot.flags or {})
		return advice
	end
	local step = AscensionRules.Steps[state.step]
	local key = `asc.{step.id}`
	local mark = step.marks[state.mark]
	local words = { marks = pips(state.mark - 1, #step.marks) }
	if step.id == "HOOK" and not AscensionRules.isInAtrium(position) then
		advice.lead = lead("asc/institute", TrainingRules.Chamber.entry, "asc.HOOK.way", words)
	elseif mark then
		local from = mark.from
		local early = from ~= nil and position.Y < mark.at.Y and (position - from - Vector3.new(0, 3, 0)).Magnitude > STAND_STUDS
		local to = if early and from then from else mark.at
		local first = lead(`asc/{step.id}/{state.mark}{if early then "/from" else ""}`, to, key, words, (position - to).Magnitude < NEAR)
		if state.lesson then
			first.hintKey = `asc.LIFT.{if state.lesson.stage == "RETURN" then "back" else "up"}`
			advice.panel = ofLesson(state.lesson)
		elseif early then
			first.hintKey = "asc.stand"
		elseif step.id == "ROUTE" then
			first.hintKey = `asc.ROUTE.{state.mark}`
		end
		if step.id == "LIFT" and state.lesson == nil and (position - to).Magnitude < LESSON_STUDS then
			advice.panel = { title = UptownStrings.get("lesson.READY"), line = UptownStrings.get("lesson.READY.line"), till = nil, yes = nil, no = { key = "lesson.skip", action = "LESSON", id = "SKIP" } }
		end
		advice.lead = first
	elseif step.id == "RESCUE" then
		local id, at = nearestLost(position)
		local to = if rescue and rescue.at then rescue.at else at or RescueRules.Places[1].at
		advice.lead = lead(`asc/RESCUE/{id or ""}`, to, key, words, (position - to).Magnitude < 70)
	elseif step.at then
		advice.lead = lead(`asc/{step.id}`, step.at, key, words, flat(position - step.at) < 40)
	end
	return advice
end

-- The marks of this moment, the next one first.
function AscensionGuide.marks(snapshot: any, position: Vector3): { Shown }
	local field = snapshot.field or {}
	local state, run, rescue = field.ascension, field.training, field.rescue
	local shown: { Shown } = {}
	local function ring(id: string, at: Vector3, from: Vector3, need: string, radius: number, isNext: boolean)
		local way = at - from
		way = if way.Magnitude < 1 then Vector3.new(0, 0, -1) else way.Unit
		local up = if math.abs(way.Y) > 0.92 then Vector3.xAxis else Vector3.yAxis
		table.insert(shown, { id = id, kind = "RING", need = need, at = CFrame.lookAt(at, at + way, up), radius = radius, next = isNext })
	end
	if run and run.trial == "FLIGHT" then
		local flight = TrainingRules.Flight
		for index = run.mark, math.min(run.mark + 1, #flight.rings) do
			local at, from = flight.rings[index], flight.rings[index - 1] or flight.start
			ring(`FLIGHT/{index}`, at, Vector3.new(from.X, at.Y, from.Z), "PASS", flight.ring * 0.9, index == run.mark) -- inside the great ring that hangs there
		end
		if run.mark >= #flight.rings then
			table.insert(shown, { id = "FLIGHT/LAND", kind = "DISC", need = "LAND", at = CFrame.new(flight.landing), radius = flight.landingRadius * 0.75, next = run.mark > #flight.rings })
		end
		return shown
	elseif run and run.trial == "HOOK" then
		local hook = TrainingRules.Hook
		local mark = hook.marks[run.mark]
		if mark and position.Y < mark.at.Y then
			table.insert(shown, { id = `HOOK/{run.mark}/from`, kind = "DISC", need = "STAND", at = CFrame.new(mark.from), radius = 2.4, next = true })
		end
		for index = run.mark, math.min(run.mark + 1, #hook.marks) do
			table.insert(shown, { id = `HOOK/{index}`, kind = "DISC", need = "HOOK", at = CFrame.new(hook.marks[index].at), radius = hook.marks[index].radius, next = index == run.mark })
		end
		if mark == nil then
			table.insert(shown, { id = "HOOK/LAND", kind = "DISC", need = "LAND", at = CFrame.new(hook.landing), radius = hook.landingRadius * 0.6, next = true })
		end
		return shown
	elseif run then
		local pads = TrainingRules.Vectors.pads
		local pad = pads[math.min(run.mark + 1, #pads)]
		return { { id = `VECTORS/{run.mark + 1}`, kind = "DISC", need = "LAND", at = CFrame.fromMatrix(pad.at, pad.right, -pad.pull), radius = 5.4, next = true } }
	elseif rescue and rescue.carrying then
		return { { id = "HOME", kind = "DISC", need = "HOME", at = CFrame.new(RescueRules.Shelter), radius = RescueRules.SHELTER_STUDS, next = true } }
	elseif field.adrift and field.adrift.carrying then
		return { { id = "DOCK", kind = "DISC", need = "HOME", at = CFrame.new(AdriftRules.Dock), radius = AdriftRules.DOCK_STUDS, next = true } }
	elseif field.pulse then
		local board = PulseRules.read(GravityTown)
		for index, anchor in PulseRules.Anchors do
			if board and board.phase == "ACTIVE" and board.charges[index] < 1 then
				local at = if anchor.up then CFrame.fromMatrix(anchor.at, Vector3.xAxis, -Vector3.yAxis) else CFrame.new(anchor.at)
				table.insert(shown, { id = `PULSE/{index}`, kind = "DISC", need = "LAND", at = at, radius = PulseRules.REACH, next = anchor.up == board.up })
			end
		end
		return shown
	elseif field.roof then
		local marks = ExplorationRules.Roof.marks
		for index = field.roof.mark, math.min(field.roof.mark + 1, #marks) do
			table.insert(shown, { id = `ROOF/{index}`, kind = "DISC", need = marks[index].need, at = CFrame.new(marks[index].at), radius = marks[index].radius, next = index == field.roof.mark })
		end
		return shown
	elseif field.session and TrainingRules.startAt(position) ~= field.session.mode and (state == nil or state.id ~= "HOOK") then
		return { { id = `{field.session.mode}/START`, kind = "DISC", need = "LAND", at = CFrame.new(TrainingRules.startOf(field.session.mode)), radius = 5.4, next = true } }
	elseif TrainingRules.startAt(position) == "FLIGHT" then
		return { { id = "FLIGHT/START", kind = "DISC", need = "LAND", at = CFrame.new(TrainingRules.Flight.start), radius = 5.5, next = true } }
	elseif TrainingRules.startAt(position) == "VECTORS" and (state == nil or state.id ~= "HOOK") then
		return { { id = "VECTORS/START", kind = "DISC", need = "LAND", at = CFrame.new(TrainingRules.Vectors.pads[1].at), radius = 5.4, next = true } }
	elseif TrainingRules.startAt(position) == "HOOK" and (state == nil or state.id ~= "HOOK") then
		return { { id = "HOOK/START", kind = "DISC", need = "LAND", at = CFrame.new(TrainingRules.Hook.start), radius = 4, next = true } }
	elseif state and state.lesson then -- the ring stays on the floor below them all the while
		local mark = AscensionRules.Steps[1].marks[1]
		return { { id = "LIFT/1", kind = "DISC", need = "LAND", at = CFrame.new(mark.at), radius = mark.radius, next = true } }
	elseif state == nil or state.id == "DONE" then
		-- The way over the roofs shows its beginning to whoever comes near and has the hook for it.
		local roof = ExplorationRules.Roof
		if state and state.id == "DONE" and (roof.marks[1].at - position).Magnitude < roof.seen and not ((snapshot.flags or {})[ExplorationRules.key(roof.id)]) then
			table.insert(shown, { id = "ROOF/1", kind = "DISC", need = "HOOK", at = CFrame.new(roof.marks[1].at), radius = roof.marks[1].radius, next = true })
		end
		return shown
	end
	local step = AscensionRules.Steps[state.step]
	if step.id == "RESCUE" then
		local id, at = nearestLost(position)
		if id and at then
			table.insert(shown, { id = `HELP/{id}`, kind = "DISC", need = "HELP", at = CFrame.new(at), radius = 3.4, next = true })
		end
		return shown
	end
	local now = step.marks[state.mark]
	if now and now.from and position.Y < now.at.Y then
		table.insert(shown, { id = `{step.id}/{state.mark}/from`, kind = "DISC", need = "STAND", at = CFrame.new(now.from), radius = 2.4, next = true })
	end
	for index = state.mark, math.min(state.mark + 1, #step.marks) do
		local mark = step.marks[index]
		local before = step.marks[index - 1]
		if mark.kind == "RING" then
			ring(`{step.id}/{index}`, mark.at, if before then before.at else mark.at + Vector3.new(0, 0, 10), mark.need, mark.radius, index == state.mark)
		else
			table.insert(shown, { id = `{step.id}/{index}`, kind = "DISC", need = mark.need, at = CFrame.new(mark.at), radius = mark.radius, next = index == state.mark })
		end
	end
	return shown
end

return AscensionGuide
