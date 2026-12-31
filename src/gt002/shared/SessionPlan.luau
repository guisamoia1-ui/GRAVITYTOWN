--!strict
-- SessionPlan: what stands in the great chamber of the Institute while somebody trains there, and which trial would help
-- them most. The architecture is fixed and empty; the rings of the flight, the arrows of the vectors and the plates of the
-- hook come with a session and go with it (board GT-R03-GI-01). Pure: the client draws it (client/SessionModules), the
-- places follow from TrainingRules, so nothing can be shown where the trial is not.

local Preparation = require(script.Parent.Preparation)
local TrainingRules = require(script.Parent.TrainingRules)

export type Module = {
	id: string,
	asset: "InstituteRing" | "SessionArrow" | "SessionPlate" | "TrialDisc",
	at: CFrame, -- +Z is the side one looks at
	scale: number,
	order: number, -- which comes first
}

local SessionPlan = {}

SessionPlan.STAGGER, SessionPlan.RISE, SessionPlan.DEPTH = 0.13, 0.75, 15 -- seconds between two, seconds of each, studs from below

-- Degrees around, for the way through each ring: along the flight, not towards the middle.
local TURNS = { 130, 130, 124, 113, 95 }
local OVER = 0.22 -- studs over the face they lie on

-- The faces under the three ledges: where a plate hangs, and the way it looks (measured on the built chamber).
local PLATES = {
	{ at = Vector3.new(116.9, 22.4, 35.9), out = Vector3.new(0.88, 0, 0.47) },
	{ at = Vector3.new(77.6, 40.6, -61.8), out = Vector3.new(-0.5, 0, 0.87) },
	{ at = Vector3.new(59.2, 70.6, -82.3), out = Vector3.new(0.95, 0, 0.3) },
}

local function facing(at: Vector3, out: Vector3): CFrame
	return CFrame.lookAt(at, at - out)
end

-- An arrow whose tip goes along `way` and whose face looks along `out`.
local function arrow(at: Vector3, way: Vector3, out: Vector3): CFrame
	return CFrame.fromMatrix(at, way:Cross(out), way, out)
end

local function flight(): { Module }
	local list: { Module } = {}
	for index, at in TrainingRules.Flight.rings do
		table.insert(list, { id = `ring{index}`, asset = "InstituteRing", at = CFrame.new(at) * CFrame.Angles(0, math.rad(TURNS[index]), 0), scale = 1, order = index })
	end
	return list
end

-- On every pad three arrows say where the floor goes next; where it goes to the opposite side they stand in the air.
local function vectors(): { Module }
	local list: { Module } = {}
	local pads = TrainingRules.Vectors.pads
	for index = 1, #pads - 1 do
		local pad, coming = pads[index], pads[index + 1].pull
		local opposite = pad.pull:Dot(coming) < -0.5
		for step = 1, if opposite then 2 else 3 do
			local at = if opposite then pad.at + coming * (9 + step * 7) else pad.at + coming * (4 + step * 5) - pad.pull * OVER
			local out = if opposite then -pad.up else -pad.pull
			table.insert(list, { id = `arrow{index}/{step}`, asset = "SessionArrow", at = arrow(at, coming, out), scale = if opposite then 1.1 else 0.85, order = index })
		end
		local target = pads[index + 1]
		table.insert(list, { id = `pad{index + 1}`, asset = "TrialDisc", at = CFrame.fromMatrix(target.at, target.right, -target.pull), scale = 1.2, order = index + 1 })
	end
	return list
end

local function hook(): { Module }
	local list: { Module } = {}
	for index, plate in PLATES do
		table.insert(list, { id = `plate{index}`, asset = "SessionPlate", at = facing(TrainingRules.Chamber.centre + plate.at, plate.out.Unit), scale = 0.8, order = index })
	end
	local landing = TrainingRules.Hook.landing
	table.insert(list, { id = "land", asset = "TrialDisc", at = CFrame.new(landing), scale = 1.7, order = 4 })
	for step = 1, 2 do -- down onto the deck, seen from the crescent it is leapt from
		table.insert(list, { id = `down{step}`, asset = "SessionArrow", at = arrow(landing + Vector3.new(0, 6 + step * 6, 0), -Vector3.yAxis, Vector3.new(-0.35, 0, -0.94).Unit), scale = 1, order = 4 + step })
	end
	return list
end

local plans: { [string]: { Module } } = { FLIGHT = flight(), VECTORS = vectors(), HOOK = hook() }

function SessionPlan.modules(mode: string?): { Module }
	return if mode then plans[mode] or {} else {}
end

-- What this trial needs, or nil: { has: is it there?, key: what to call it }.
function SessionPlan.needs(mode: string, canHook: boolean): (string?, boolean)
	if mode == "HOOK" then
		return "session.needs.HOOK", canHook
	end
	return nil, true
end

-- Which page of the lectern helps this player most, and the axis of the index it helps (Preparation). It recommends and
-- never locks. The hook has no weight in the index (GI-0.1), so it is recommended only when nothing with a weight is left.
function SessionPlan.recommend(flags: { [string]: number }, axes: Preparation.Axes): (string, string)
	local flying, turning = TrainingRules.record(flags, "FLIGHT"), TrainingRules.record(flags, "VECTORS")
	if not flying.proven then
		return "FLIGHT", "control"
	elseif not turning.proven then
		return "VECTORS", "control"
	elseif axes.force < axes.control and axes.force <= axes.endurance and axes.control >= 45 then
		return "GUARDIAN", "force"
	elseif not (flying.mastered and turning.mastered) then
		return if flying.clean <= turning.clean and not flying.mastered then "FLIGHT" elseif turning.mastered then "FLIGHT" else "VECTORS", "control"
	elseif not TrainingRules.record(flags, "HOOK").mastered then
		return "HOOK", "practice"
	end
	return "GUARDIAN", "force"
end

return SessionPlan
