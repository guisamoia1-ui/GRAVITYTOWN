--!strict
-- ShiftGuide: leads this player through the first shift. It keeps what the player has seen, turns each new stage into a
-- line of somebody in the town, and runs the two looks (the tower's clock and the view from Roof 7).
--
-- It only shows things. Contracts, money, gravity and recovery are the server's and work the same with the shift
-- skipped; the steps follow the server's state, so a delivery made in any order counts.
--
-- GravityTown's attribute FirstShift = false starts a session with the shift skipped (the suites written before it).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local FirstShift = require(GravityTown:WaitForChild("FirstShift"))
local Objective = require(GravityTown:WaitForChild("Objective"))
local Quests = require(GravityTown:WaitForChild("Quests"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Wards = require(GravityTown:WaitForChild("Wards"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local SyncGate = require(lab:WaitForChild("SyncGate"))
local ContractBoard = require(script.Parent.ContractBoard)
local Courier = require(script.Parent.Courier)
local Dialogue = require(script.Parent.Dialogue)
local Townsfolk = require(script.Parent.Townsfolk)
local UptownArt = require(script.Parent.UptownArt)
local Vista = require(script.Parent.Vista)

-- The small talk of whoever stands at a counter (`host` of the counter), for a courier who asks.
local TALK_LINES = 3
local FOLK_STUDS = 6.5

-- People of the wards who only talk, and how many lines they have.
local folk: { [string]: number } = {}
for _, ward in Wards.list do
	for name, lines in ward.folk or {} do
		folk[name] = lines
	end
end

-- What is said when a stage begins. One line each, once per session.
local STAGE_LINES: { [string]: { speaker: string, key: string } } = {
	["LOCAL.ACCEPTED"] = { speaker = "Clerk", key = "say.clerk.pickup" },
	["LOCAL.IN_TRANSIT"] = { speaker = "Clerk", key = "say.clerk.locked" },
	["TOWER.TAKE"] = { speaker = "Mara", key = "say.mara.next" },
	["TOWER.ACCEPTED"] = { speaker = "Clerk", key = "say.clerk.tower" },
	["CLOCK"] = { speaker = "Keeper", key = "say.keeper.look" },
	["CLIP"] = { speaker = "Keeper", key = "say.keeper.ring" },
	["CLIP.UP"] = { speaker = "Keeper", key = "say.keeper.ring.up" },
	["CLIP.HELD"] = { speaker = "Keeper", key = "say.keeper.held" },
	["CLIP.GRIPPED"] = { speaker = "Keeper", key = "say.keeper.gripped" },
	["CLIP.HUNG"] = { speaker = "Keeper", key = "say.keeper.hung" },
	["NET"] = { speaker = "Keeper", key = "say.keeper.net" },
	["PRODUCE.ACCEPTED"] = { speaker = "Pip", key = "say.pip.pickup" },
	["PRODUCE.IN_TRANSIT"] = { speaker = "Pip", key = "say.pip.down" },
	["PRODUCE.IN_TRANSIT.UP"] = { speaker = "Pip", key = "say.pip.up" },
	["UPPER.TAKE"] = { speaker = "Mara", key = "say.mara.fruit" },
	["UPPER.ACCEPTED"] = { speaker = "Clerk", key = "say.clerk.upper" },
	["UPPER.IN_TRANSIT.HELD"] = { speaker = "", key = "say.sign.hold" },
	["UPPER.IN_TRANSIT.RELEASE"] = { speaker = "", key = "say.sign.release" },
	["RETURN.LOOK"] = { speaker = "Nico", key = "say.nico.arrive" },
	["RETURN.TAKE"] = { speaker = "Nico", key = "say.nico.return" },
	["RETURN.IN_TRANSIT.WAIT"] = { speaker = "Nico", key = "say.nico.wait" },
}

local STAGE_SETTLE_SECONDS = 0.25 -- a stage must last this long before anybody talks about it
local ARRIVAL_PATIENCE_SECONDS = 25 -- later than this after joining nobody is "arriving" any more
local ARRIVAL_STUDS = 4
local ARRIVAL_STILL_SECONDS = 1 -- whoever walked a moment ago knows where to go: leave the camera alone

local ShiftGuide = {}

local memory = FirstShift.newMemory()
local talked: { [string]: number } = {}
local finished = false

function ShiftGuide.getMemory(): FirstShift.Memory
	return memory
end

-- A choice of the player: the server keeps it for the next visit.
function ShiftGuide.setSkipped(value: boolean)
	memory.skipped = value
	Courier.request("SHIFT", if value then "SKIP" else "RESUME")
	if value then
		Dialogue.clear()
	end
end

-- "ACTIVE", "SKIPPED" or "DONE", and how many steps are behind the courier.
function ShiftGuide.status(): (string, number, number)
	local snapshot = Courier.getSnapshot()
	local count = if snapshot then FirstShift.countDone(snapshot, memory) else 0
	local total = #FirstShift.Steps
	return if count == total then "DONE" elseif memory.skipped then "SKIPPED" else "ACTIVE", count, total
end

local function shot(from: Vector3, look: Vector3, toFrom: Vector3, toLook: Vector3, seconds: number, field: number?): Vista.Shot
	return { from = CFrame.lookAt(from, look), to = CFrame.lookAt(toFrom, toLook), seconds = seconds, field = field }
end

-- Past the tram and the welcome sign, then from the hall out to the street with the clock at its end.
local ARRIVAL = {
	shot(Vector3.new(47, 11, -13), Vector3.new(27, 7, 9), Vector3.new(41, 9.5, -5), Vector3.new(18, 9, 1), 3.2, 62),
	shot(Vector3.new(10, 6.5, 3), Vector3.new(-40, 10, -2), Vector3.new(-27, 8.5, 2), Vector3.new(-68, 25, -9), 4, 66),
}
local TOWER_LOOK = {
	shot(Vector3.new(-74.5, 5, 22), Vector3.new(-72, 14, -10), Vector3.new(-75, 8, 17), Vector3.new(-71, 33, -10), 3.6, 60),
	shot(Vector3.new(-52, 32, 0), Vector3.new(-67, 34, -14), Vector3.new(-51, 35, -3), Vector3.new(-67, 35, -15), 2.6, 50),
}
local ROOF_LOOK = {
	shot(Vector3.new(-30, 70, 9), Vector3.new(-120, 66, -20), Vector3.new(-46, 71, 6), Vector3.new(-300, 100, -6), 3.6, 64),
	shot(Vector3.new(-48, 71, 6), Vector3.new(-300, 104, -4), Vector3.new(-49, 72, 2), Vector3.new(-300, 118, 0), 2.8, 42),
}

local function look()
	if Vista.isPlaying() then
		Vista.cancel()
		return
	end
	local view = Courier.view()
	local roof = view ~= nil and view.situation.terminalId == "ROOF7_UPPER"
	Dialogue.hurry() -- the view explains itself while it lasts
	if roof then
		Dialogue.sayOnce("Nico", "say.nico.view")
		Vista.play(ROOF_LOOK, function()
			memory.roofSeen = true
		end)
	else
		Dialogue.sayOnce("Keeper", "say.keeper.clock")
		Vista.play(TOWER_LOOK, function()
			memory.read = true
		end)
	end
end

local function hostOf(terminalId: string?): string?
	return if terminalId then DeliveryConfig.Terminals[terminalId].host else nil
end

-- Somebody without a counter who has something to say to a courier this close, and how many lines.
local function folkAt(position: Vector3): (string?, number)
	local name = Townsfolk.nearest(position, FOLK_STUDS)
	return if name and folk[name] then name else nil, if name then folk[name] or 0 else 0
end

local function talk()
	local view = Courier.view()
	local host, lines = hostOf(if view then view.situation.terminalId else nil), TALK_LINES
	if host == nil and view then
		host, lines = folkAt(view.position)
	end
	local snapshot = Courier.getSnapshot()
	if host and snapshot and Quests.matterOf(snapshot, host) then
		Courier.request("TALK", host) -- the server answers with a notice, and that is when it is said
	elseif host then
		local index = (talked[host] or 0) % lines + 1
		talked[host] = (talked[host] or 0) + 1
		Dialogue.clear()
		Dialogue.say(host, `say.{string.lower(host)}.talk{index}`)
	end
end

-- What is said when a quest begins or moves. A person's second line is the same key with .2.
local function tell(data: any)
	local quest, step = Quests.List[data.questId], data.step
	local at = quest.steps[step]
	local template = if at and at.deliver then DeliveryConfig.Templates[at.deliver] else nil
	local speaker = if template then hostOf(template.destination) elseif at then at.talk else quest.giver
	if template == nil then
		Dialogue.clear()
	end
	for _, more in { "", ".2" } do
		local key = `quest.{data.questId}.say.{step}{more}`
		if speaker and UptownStrings.has(key) then
			Dialogue.say(speaker, key)
		end
	end
end

-- The action button, for the two actions that only this client knows. Returns false for any other.
function ShiftGuide.act(action: Objective.Action?): boolean
	if action == "LOOK" then
		look()
		return true
	elseif action == "TALK" then
		talk()
		return true
	end
	return false
end

local function guide(snapshot: Objective.Snapshot, situation: FirstShift.Situation): FirstShift.Guidance?
	return FirstShift.current(snapshot, situation, memory)
end

-- Where the button would do nothing, or could only cancel the cargo while its courier waits for the turn on Roof 7, the
-- host of the counter has something to say. Never in the way of anything: after their lines the board is back.
local function action(snapshot: Objective.Snapshot, situation: FirstShift.Situation, base: Objective.Action?): Objective.Action?
	local host = hostOf(situation.terminalId)
	local person = host or (if situation.position then folkAt(situation.position) else nil)
	if person and base ~= "DELIVER" and base ~= "PICK_UP" and Quests.matterOf(snapshot, person) then
		return "TALK"
	elseif host == nil then
		return if base == nil and situation.position and folkAt(situation.position) then "TALK" else base
	end
	local contract = snapshot.contract
	local waits = base == "OPEN_BOARD" and contract ~= nil and contract.templateId == "RETURN" and situation.phase == "UP"
	if waits and (talked[host] or 0) < TALK_LINES then
		return "TALK"
	end
	return if base == nil then "TALK" else base
end

local met = false

-- Takes up the shift where this courier left it on an earlier visit. A shift that was finished then is not celebrated
-- again.
local function meet(snapshot: Objective.Snapshot)
	if met then
		return
	end
	met = true
	memory.skipped = memory.skipped or snapshot.shiftSkipped == true
	finished = FirstShift.countDone(snapshot, memory) == #FirstShift.Steps
end

local function isWalking(): boolean
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid == nil or humanoid.MoveDirection.Magnitude >= 0.1
end

local function arrive()
	local startedAt = os.clock()
	local walkedAt = -math.huge
	while not (UptownArt.isReady() and SyncGate.isOpen() and Courier.view()) do
		if os.clock() - startedAt > ARRIVAL_PATIENCE_SECONDS then
			return
		end
		if SyncGate.isOpen() and isWalking() then
			walkedAt = os.clock()
		end
		task.wait()
	end
	local root = LocalAvatar.getRoot()
	local start = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local snapshot = Courier.getSnapshot()
	if snapshot then
		meet(snapshot)
	end
	local fresh = root ~= nil
		and start ~= nil
		and ((root.Position - start.Position) * Vector3.new(1, 0, 1)).Magnitude < ARRIVAL_STUDS
		and root:GetAttribute("GT_State") == "GROUNDED"
		and not isWalking()
		and os.clock() - walkedAt >= ARRIVAL_STILL_SECONDS
		and not ContractBoard.isOpen()
		and snapshot ~= nil
		and snapshot.contract == nil
		and snapshot.deliveries == 0
		and not memory.skipped
	if not fresh then
		return
	end
	Dialogue.sayOnce("", "say.sign.welcome")
	Vista.play(ARRIVAL, function()
		if not memory.skipped then
			Dialogue.sayOnce("Clerk", "say.clerk.arrive", nil, true)
		end
	end)
end

function ShiftGuide.start()
	memory.skipped = GravityTown:GetAttribute("FirstShift") == false
	Courier.setGuide({ guide = guide, action = action })
	Dialogue.onSpoken(function(speaker)
		Townsfolk.gesture(speaker)
	end)

	Courier.onNotice(function(kind, data)
		if kind == "LICENSE" and UptownStrings.has(`say.clerk.license.{data.licenseId}`) then
			Dialogue.sayOnce("Clerk", `say.clerk.license.{data.licenseId}`)
		end
		if kind == "QUEST" then
			tell(data)
		end
		if kind ~= "RECEIPT" then
			return
		end
		local template = DeliveryConfig.Templates[data.templateId]
		local host = if template then hostOf(template.destination) else nil
		if host then
			Townsfolk.gesture(host)
			local ofShift = table.find(FirstShift.Steps, data.templateId) ~= nil
			if not ofShift or (not memory.skipped and not finished) then
				Dialogue.hurry()
				Dialogue.sayOnce(host, `say.receive.{data.templateId}`)
			end
		end
	end)

	local stage, since = "", 0
	RunService.Heartbeat:Connect(function(deltaTime)
		local view = Courier.view()
		if view == nil then
			return
		end
		meet(view.snapshot)
		FirstShift.observe(view.snapshot, view.situation :: FirstShift.Situation, memory)
		local guidance = view.guidance
		if not finished and FirstShift.countDone(view.snapshot, memory) == #FirstShift.Steps then
			finished = true
			ShiftGuide.onFinished()
			return
		end
		local now = if guidance then guidance.stage else ""
		if now ~= stage then
			stage, since = now, 0
			Dialogue.endStage()
			return
		end
		local before = since
		since += deltaTime
		if before < STAGE_SETTLE_SECONDS and since >= STAGE_SETTLE_SECONDS then
			local line = STAGE_LINES[stage]
			if line then
				Dialogue.sayOnce(line.speaker, line.key, nil, true)
			end
		end
	end)
	if not memory.skipped and Players.LocalPlayer then
		task.spawn(arrive)
	end
end

-- Replaced by the HUD, which shows the end of the shift.
ShiftGuide.onFinished = function() end

return ShiftGuide
