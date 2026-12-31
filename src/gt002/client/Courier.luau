--!strict
-- Courier: this client's copy of the state the server keeps, and the only place that sends requests. It never changes
-- the state itself: money, cargo and contracts are whatever the last message from the server says.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityClock = require(GravityLab:WaitForChild("GravityClock"))
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Objective = require(GravityTown:WaitForChild("Objective"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local FirstShift = require(GravityTown:WaitForChild("FirstShift"))
local Quests = require(GravityTown:WaitForChild("Quests"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local TrialRules = require(GravityTown:WaitForChild("TrialRules"))
local Wayfinder = require(GravityTown:WaitForChild("Wayfinder"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local DisplayClock = require(lab:WaitForChild("DisplayClock"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local AscensionGuide = require(script.Parent.AscensionGuide)
local FieldGuide = require(script.Parent.FieldGuide)
local Side = require(script.Parent.Side)

export type View = {
	snapshot: Objective.Snapshot,
	situation: Objective.Situation,
	position: Vector3,
	remaining: number, -- seconds to the next flip
	action: string?, -- an Objective.Action, or a request of the field
	target: string,
	point: Vector3?, -- where the target is
	way: Wayfinder.Step?, -- the next corner on the way there; nil where one simply walks towards it
	pointKey: string, -- its name
	titleKey: string,
	hintKey: string,
	recommend: string?, -- the contract the guide wants to be taken
	guidance: FirstShift.Guidance?, -- set while the first shift leads
	advice: FieldGuide.Advice?, -- of the work in the field
	prompt: FieldGuide.Request?, -- what `action` asks the server for, when it is one of the field
	words: { [string]: string }?, -- for the title and the hint
	trial: Trial?, -- set during the Courier's Trial, when there is no side, no contract and no purse
}
export type Trial = { act: number, beat: number, kind: string }

-- How safe the progress is, from the server. `saved` is only true when the store confirmed the last change.
export type Save = { status: "LOADING" | "WAITING" | "READY" | "RETRYING" | "GUEST" | "LOST", saved: boolean, durable: boolean, choice: ("TRIAL" | "OPEN" | "SAVING" | "FAILED")?, trial: { beat: number, picks: { string } }?, leaning: string?, picks: { string }? }

-- Something that may lead the courier instead of the ordinary objective. All displays then follow it together.
export type Guide = {
	guide: (Objective.Snapshot, FirstShift.Situation) -> FirstShift.Guidance?,
	action: (Objective.Snapshot, FirstShift.Situation, Objective.Action?) -> Objective.Action?,
}

local SYNC_RETRY_SECONDS = 2
local TURN_SECONDS = 9 -- this close to a flip, the way of the coming phase counts

local Courier = {}

local net = GravityTown:WaitForChild("Net")
local requestEvent = net:WaitForChild("Request") :: RemoteEvent
local snapshot: Objective.Snapshot? = nil
local save: Save = { status = "LOADING", saved = false, durable = false }
local noticeHandlers: { (kind: string, data: any) -> () } = {}
local guide: Guide? = nil
local lead: string? = nil -- a ward chosen on the map
local errand: string? = nil -- the quest that moved last
local errandPaused = false
local ways: { [string]: Wayfinder.Way } = {} -- to the last targets, by target and phase
local waysKept = 0

-- What a courier without a side has: nothing yet.
local NOBODY: any = { credits = 0, reputation = 0, deliveries = 0, upgrades = {}, loadout = {}, delivered = {}, licenses = {}, lessons = {}, flags = {}, deliveredInPhase = {}, field = {} }

function Courier.getSnapshot(): Objective.Snapshot?
	return snapshot
end

function Courier.getSave(): Save
	return save
end

function Courier.request(action: string, id: string)
	requestEvent:FireServer(action, id)
end

function Courier.setGuide(value: Guide)
	guide = value
end

local function positionOf(target: string): Vector3?
	local place = FirstShift.of(Side.get()).Places[target]
	if place == nil then
		local part = Terminals.getPart(target)
		return if part then part.Position else nil
	end
	for _, anchor in CollectionService:GetTagged("GravityAnchor") do
		if anchor:IsA("BasePart") and anchor:GetAttribute("Id") == place.anchorId and anchor:IsDescendantOf(workspace) then
			return anchor.Position - Vector3.new(0, 4.5, 0)
		end
	end
	return nil
end

-- Leads to a ward until it is reached, or nowhere. Work in hand always comes first.
function Courier.setLead(wardId: string?)
	lead = if wardId and CityMap.isOpen(wardId) and Regions.mayVisit(Side.get(), CityMap.regionOf(wardId)) then wardId else nil
end

function Courier.getLead(): string?
	return lead
end

-- The quest the displays follow, if one is running, and whether the courier has put it aside.
function Courier.getErrand(): (string?, boolean)
	return if snapshot then Quests.running(snapshot, errand) else nil, errandPaused
end

function Courier.pauseErrand(value: boolean)
	errandPaused = value
end

-- Where somebody who walks into a ward arrives first.
local function entranceOf(wardId: string): Vector3?
	local chart = Atlas.map.charts[wardId]
	return if chart then chart.nodes[math.min(3, #chart.nodes)] else nil
end

-- The next corner towards a point. In the founding block the marker stands on the counter itself, as it always did.
local function wayTo(name: string, point: Vector3, position: Vector3, phase: string, remaining: number): Wayfinder.Step?
	local from, to = Atlas.wardAt(position), Atlas.wardAt(point)
	if from == nil or to == nil or (from == to and from == "CLOCKGATE") then
		return nil
	end
	local coming = if remaining < TURN_SECONDS then (if phase == "UP" then "DOWN" else "UP") else phase
	local key = `{name}/{coming}`
	if ways[key] == nil then
		if waysKept > 12 then
			table.clear(ways)
			waysKept = 0
		end
		local way = Wayfinder.to(Atlas.map, point, coming)
		if way == nil then
			return nil
		end
		ways[key] = way
		waysKept += 1
	end
	return Wayfinder.step(Atlas.map, ways[key], position)
end

function Courier.onNotice(handler: (kind: string, data: any) -> ())
	table.insert(noticeHandlers, handler)
end

local ringAt: Vector3?, ringFrom = nil, Vector3.one * math.huge

-- The floor under the nearest ring.
local function nearestRing(position: Vector3): Vector3?
	if (position - ringFrom).Magnitude > 4 then
		local best = math.huge
		ringFrom = position
		for _, anchor in CollectionService:GetTagged("GravityAnchor") do
			if anchor:IsA("BasePart") and (anchor.Position - position).Magnitude < best then
				best, ringAt = (anchor.Position - position).Magnitude, anchor.Position - Vector3.new(0, 4.5, 0)
			end
		end
	end
	return ringAt
end

-- The same for a new courier in the Courier's Trial.
local function trialView(root: BasePart, clock: GravityClock.Resolved, done: number): View?
	local beat, position = TrialRules.Beats[done + 1], root.Position
	if beat == nil then
		return nil
	end
	local there = beat.kind ~= "GRIP" and TrialRules.isThere(beat, position)
	local point = beat.at or nearestRing(position)
	local target = `trial/{done + 1}`
	local way = if point and beat.at then wayTo(target, point, position, clock.phase, clock.remaining) else nil
	local hintKey = `trial.beat.{done + 1}.hint`
	if way and way.leap == clock.phase then
		hintKey = `hint.way.{way.leap}`
	elseif way and way.wait then
		hintKey = `hint.way.wait.{way.wait}`
	end
	local state = root:GetAttribute("GT_State")
	return {
		snapshot = NOBODY,
		situation = {
			terminalId = nil,
			nearestBoard = "DISPATCH_GROUND",
			position = position,
			height = position.Y,
			heights = {},
			phase = clock.phase,
			ward = Atlas.wardAt(position),
			phaseId = clock.phaseId,
			anchored = state == "ANCHORED",
			hooked = state == "HOOKED" or state == "LEDGE",
			remaining = clock.remaining,
		} :: any,
		position = position,
		remaining = clock.remaining,
		action = if there then `TRIAL_{beat.kind}` else nil,
		target = target,
		point = point,
		way = way,
		pointKey = `trial.beat.{done + 1}.place`,
		titleKey = `trial.beat.{done + 1}`,
		hintKey = hintKey,
		recommend = nil,
		guidance = nil,
		advice = nil,
		prompt = if there and beat.kind ~= "ASK" then { action = "TRIAL", id = "STEP" } else nil,
		words = nil,
		trial = { act = beat.act, beat = done + 1, kind = beat.kind },
	}
end

-- Everything a display needs for this frame, or nil while there is no avatar, clock or state.
function Courier.view(): View?
	local root = LocalAvatar.getRoot()
	local clock = GravityState.resolve(DisplayClock.now())
	if save.choice == "TRIAL" and save.trial and root and clock then
		return trialView(root, clock, save.trial.beat)
	end
	if snapshot == nil or root == nil or clock == nil then
		return nil
	end
	local position = root.Position
	local heights: { [string]: number } = {}
	local nearestBoard, nearest = "", math.huge
	for id, terminal in DeliveryConfig.Terminals do
		local part = if Regions.mayVisit(snapshot.faction, terminal.region) then Terminals.getPart(id) else nil
		if part then
			heights[id] = part.Position.Y
			local distance = (part.Position - position).Magnitude
			if distance < nearest and Objective.hasOpenOffer(snapshot, id, clock.phaseId) then
				nearestBoard, nearest = id, distance
			end
		end
	end
	if nearestBoard == "" then
		return nil
	end
	local terminalId, state = Terminals.at(position), root:GetAttribute("GT_State")
	local situation: FirstShift.Situation = {
		terminalId = terminalId,
		nearestBoard = nearestBoard,
		position = position,
		height = position.Y,
		heights = heights,
		phase = clock.phase,
		ward = Atlas.wardAt(position),
		phaseId = clock.phaseId,
		anchored = state == "ANCHORED",
		hooked = state == "HOOKED" or state == "LEDGE",
		remaining = clock.remaining,
	}
	local guidance = if guide then guide.guide(snapshot, situation) else nil
	local objective = guidance or Objective.current(snapshot, situation)
	local action: string? = if guidance and guidance.action then guidance.action else Objective.action(snapshot, terminalId)
	if guide then
		action = guide.action(snapshot, situation, action :: any)
	end
	local advice, words = AscensionGuide.read(snapshot, position) or FieldGuide.read(snapshot, position, situation.ward), nil :: { [string]: string }?
	advice = AscensionGuide.social(snapshot, advice)
	local direct = false
	local prompt = if advice and action ~= "PICK_UP" and action ~= "DELIVER" and not (advice.weak and action == "OPEN_BOARD") then advice.prompt else nil
	if prompt then
		action = prompt.action
	end
	local target, titleKey, hintKey = objective.target, objective.titleKey, objective.hintKey
	local point = positionOf(target)
	local pointKey = `terminal.{target}`
	if lead and situation.ward == lead then
		lead = nil
	elseif lead and snapshot.contract == nil then
		target, point = `ward/{lead}`, entranceOf(lead)
		pointKey, titleKey, hintKey = `ward.{lead}`, "map.lead", "map.lead.hint"
	end
	local questId = Courier.getErrand()
	if questId and guidance == nil and lead == nil and snapshot.contract == nil and not errandPaused then
		local step, index = Quests.step(snapshot, questId)
		if step and step.talk then
			target, point, pointKey = `folk/{step.talk}`, Quests.whereIs(step.talk), `speaker.{step.talk}`
		elseif step and step.deliver then
			target = DeliveryConfig.Templates[step.deliver].origin
			point, pointKey = positionOf(target), `terminal.{target}`
		elseif step and step.field then
			local place = FieldGuide.placeOf(step.field)
			if place then
				target, point, pointKey = place.target, place.point, place.pointKey
			end
		end
		titleKey, hintKey = `quest.{questId}`, `quest.{questId}.todo.{index}`
	end
	-- Work in the field that has begun leads, unless a contract is in hand. The first shift waits meanwhile.
	local chosen = lead ~= nil or (questId ~= nil and not errandPaused)
	if advice and advice.lead and snapshot.contract == nil and not (advice.lead.soft and chosen) then
		local first = advice.lead
		guidance = nil
		direct = first.direct == true
		target, point, pointKey, titleKey, hintKey, words = first.target, first.point, first.pointKey, first.titleKey, first.hintKey, first.words
	end
	local way = if point and not direct then wayTo(target, point, position, clock.phase, clock.remaining) else nil
	if way and way.leap == clock.phase then
		hintKey = `hint.way.{way.leap}`
	elseif way and way.wait then
		hintKey = `hint.way.wait.{way.wait}`
	end
	return {
		snapshot = snapshot,
		situation = situation,
		position = position,
		remaining = clock.remaining,
		action = action,
		target = target,
		point = point,
		way = way,
		pointKey = pointKey,
		titleKey = titleKey,
		hintKey = hintKey,
		recommend = if guidance then guidance.recommend else nil,
		guidance = guidance,
		advice = advice,
		prompt = prompt,
		words = words,
	}
end

function Courier.start()
	(net:WaitForChild("State") :: RemoteEvent).OnClientEvent:Connect(function(state, saveState)
		snapshot = state or snapshot -- nil while the profile is on its way
		save = saveState or save
	end);
	(net:WaitForChild("Notice") :: RemoteEvent).OnClientEvent:Connect(function(kind, data)
		if kind == "QUEST" then
			errand, errandPaused = if data.done then nil else data.questId, false
		end
		for _, handler in noticeHandlers do
			task.spawn(handler, kind, data)
		end
	end)
	task.spawn(function()
		while snapshot == nil and save.choice == nil and Players.LocalPlayer.Parent do
			requestEvent:FireServer("SYNC")
			task.wait(SYNC_RETRY_SECONDS)
		end
	end)
end

return Courier
