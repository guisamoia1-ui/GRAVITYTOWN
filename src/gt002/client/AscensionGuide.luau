--!strict
-- AscensionGuide: what the First Ascension, a run in a chamber or somebody on the back asks of this player now, in the form
-- of FieldGuide's advice: a place, what the action button does here, a small plate. And which marks stand in the world for
-- it (TrialMarks). It reads what the server sent and decides nothing.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AscensionRules = require(GravityTown:WaitForChild("AscensionRules"))
local EncounterRules = require(GravityTown:WaitForChild("EncounterRules"))
local FieldConfig = require(GravityTown:WaitForChild("FieldConfig"))
local RescueRules = require(GravityTown:WaitForChild("RescueRules"))
local TrainingRules = require(GravityTown:WaitForChild("TrainingRules"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local FieldGuide = require(script.Parent.FieldGuide)

export type Shown = {
	id: string, -- the same as long as it is the same mark
	kind: "RING" | "DISC",
	need: string, -- PASS, DASH, LAND, HOOK, HOME
	at: CFrame, -- a ring looks along z, a disc lies on y
	radius: number,
	next: boolean, -- the one to go to now; false: the one after it
}

local INSTITUTE = Vector3.new(-458, 184, -120)
local LECTERN_STUDS = 9
local NEAR = 170 -- studs: closer than this one is led straight to a mark, not along the streets
local STAND_STUDS = 6 -- this close to the place a mark is taken from, one is told to look up and fire

local AscensionGuide = {}

AscensionGuide.wants = nil :: string? -- the trial somebody asked to be led to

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

local function chamberOf(trial: string): Vector3
	return if trial == "FLIGHT" then TrainingRules.Flight.start else TrainingRules.Vectors.pads[1].at
end

-- What the action button does here, whatever else is going on.
local function promptAt(position: Vector3, isFree: boolean): FieldGuide.Request?
	if not isFree then
		return nil
	end
	local lectern = AscensionRules.Steps[#AscensionRules.Steps].at :: Vector3
	if (position - lectern).Magnitude < LECTERN_STUDS then
		return { action = "TRIALS", id = "" }
	elseif TrainingRules.isInTower(position) and position.Y < TrainingRules.Flight.centre.Y + 6 then
		return { action = "TRAIN", id = "FLIGHT" }
	elseif TrainingRules.isInCube(position) and TrainingRules.isOnPad(TrainingRules.Vectors.pads[1], position) then
		return { action = "TRAIN", id = "VECTORS" }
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

-- `mastery` is what comes after the Ascension: a suggestion that gives way to everything a player chose.
local function mastery(flags: { [string]: number }): FieldGuide.Lead?
	local wanted = AscensionGuide.wants
	if wanted and EncounterRules.List[wanted] then
		return lead(`trial/{wanted}`, EncounterRules.List[wanted].gate, `mastery.{wanted}`, nil, false, false)
	end
	for _, trial in { "FLIGHT", "VECTORS" } :: { TrainingRules.Trial } do
		local record = TrainingRules.record(flags, trial)
		if (wanted == nil and not record.mastered) or wanted == trial then
			return lead(`trial/{trial}`, chamberOf(trial), `mastery.{trial}`, { marks = pips(record.clean, TrainingRules.MASTERY) }, false, wanted == nil)
		end
	end
	return nil
end

function AscensionGuide.read(snapshot: any, position: Vector3): FieldGuide.Advice?
	local field = snapshot.field or {}
	local state, run, rescue = field.ascension, field.training, field.rescue
	if run then
		return ofTraining(run)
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
	local advice: FieldGuide.Advice = { lead = nil, prompt = promptAt(position, snapshot.contract == nil), weak = true, panel = nil, tools = nil }
	if state.id == "DONE" then
		advice.lead = mastery(snapshot.flags or {})
		return advice
	end
	local step = AscensionRules.Steps[state.step]
	local key = `asc.{step.id}`
	local mark = step.marks[state.mark]
	local words = { marks = pips(state.mark - 1, #step.marks) }
	if step.id == "HOOK" and not AscensionRules.isInAtrium(position) then
		advice.lead = lead("asc/institute", INSTITUTE, "asc.HOOK.way", words)
	elseif mark then
		local from = mark.from
		local early = from ~= nil and position.Y < mark.at.Y and (position - from - Vector3.new(0, 3, 0)).Magnitude > STAND_STUDS
		local to = if early and from then from else mark.at
		local first = lead(`asc/{step.id}/{state.mark}{if early then "/from" else ""}`, to, key, words, (position - to).Magnitude < NEAR)
		if state.lifting then
			first.hintKey = "asc.LIFT.up"
		elseif early then
			first.hintKey = "asc.stand"
		elseif step.id == "ROUTE" then
			first.hintKey = `asc.ROUTE.{state.mark}`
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
		local tower = TrainingRules.Flight
		for index = run.mark, math.min(run.mark + 1, #tower.rings) do
			local at = tower.rings[index]
			ring(`FLIGHT/{index}`, at, at - Vector3.new(0, if index == #tower.rings then -1 else 1, 0) * 4, "PASS", tower.ring, index == run.mark)
		end
		if run.mark >= #tower.rings then
			table.insert(shown, { id = "FLIGHT/LAND", kind = "DISC", need = "LAND", at = CFrame.new(tower.landing), radius = tower.landingRadius, next = run.mark > #tower.rings })
		end
		return shown
	elseif run then
		local pads = TrainingRules.Vectors.pads
		local pad = pads[math.min(run.mark + 1, #pads)]
		return { { id = `VECTORS/{run.mark + 1}`, kind = "DISC", need = "LAND", at = CFrame.fromMatrix(pad.at, pad.right, -pad.pull), radius = 5.4, next = true } }
	elseif rescue and rescue.carrying then
		return { { id = "HOME", kind = "DISC", need = "HOME", at = CFrame.new(RescueRules.Shelter), radius = RescueRules.SHELTER_STUDS, next = true } }
	elseif TrainingRules.isInTower(position) then
		return { { id = "FLIGHT/START", kind = "DISC", need = "LAND", at = CFrame.new(TrainingRules.Flight.start), radius = 5.5, next = true } }
	elseif TrainingRules.isInCube(position) then
		return { { id = "VECTORS/START", kind = "DISC", need = "LAND", at = CFrame.new(TrainingRules.Vectors.pads[1].at), radius = 4.6, next = true } }
	elseif state == nil or state.id == "DONE" or state.lifting then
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
