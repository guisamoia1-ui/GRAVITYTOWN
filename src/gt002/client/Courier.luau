--!strict
-- Courier: this client's copy of the state the server keeps, and the only place that sends requests. It never changes
-- the state itself: money, cargo and contracts are whatever the last message from the server says.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Objective = require(GravityTown:WaitForChild("Objective"))
local FirstShift = require(GravityTown:WaitForChild("FirstShift"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local DisplayClock = require(lab:WaitForChild("DisplayClock"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))

export type View = {
	snapshot: Objective.Snapshot,
	situation: Objective.Situation,
	position: Vector3,
	remaining: number, -- seconds to the next flip
	action: Objective.Action?,
	target: string,
	point: Vector3?, -- where the target is
	pointKey: string, -- its name
	titleKey: string,
	hintKey: string,
	recommend: string?, -- the contract the guide wants to be taken
	guidance: FirstShift.Guidance?, -- set while the first shift leads
}

-- How safe the progress is, from the server. `saved` is only true when the store confirmed the last change.
export type Save = { status: "LOADING" | "WAITING" | "READY" | "RETRYING" | "GUEST" | "LOST", saved: boolean, durable: boolean }

-- Something that may lead the courier instead of the ordinary objective. All displays then follow it together.
export type Guide = {
	guide: (Objective.Snapshot, FirstShift.Situation) -> FirstShift.Guidance?,
	action: (Objective.Snapshot, FirstShift.Situation, Objective.Action?) -> Objective.Action?,
}

local SYNC_RETRY_SECONDS = 2

local Courier = {}

local net = GravityTown:WaitForChild("Net")
local requestEvent = net:WaitForChild("Request") :: RemoteEvent
local snapshot: Objective.Snapshot? = nil
local save: Save = { status = "LOADING", saved = false, durable = false }
local noticeHandlers: { (kind: string, data: any) -> () } = {}
local guide: Guide? = nil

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
	local place = FirstShift.Places[target]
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

function Courier.onNotice(handler: (kind: string, data: any) -> ())
	table.insert(noticeHandlers, handler)
end

-- Everything a display needs for this frame, or nil while there is no avatar, clock or state.
function Courier.view(): View?
	local root = LocalAvatar.getRoot()
	local clock = GravityState.resolve(DisplayClock.now())
	if snapshot == nil or root == nil or clock == nil then
		return nil
	end
	local position = root.Position
	local heights: { [string]: number } = {}
	local nearestBoard, nearest = "", math.huge
	for id in DeliveryConfig.Terminals do
		local part = Terminals.getPart(id)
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
	local terminalId = Terminals.at(position)
	local situation: FirstShift.Situation = {
		terminalId = terminalId,
		nearestBoard = nearestBoard,
		height = position.Y,
		heights = heights,
		phase = clock.phase,
		phaseId = clock.phaseId,
		anchored = root:GetAttribute("GT_State") == "ANCHORED",
		remaining = clock.remaining,
	}
	local guidance = if guide then guide.guide(snapshot, situation) else nil
	local objective = guidance or Objective.current(snapshot, situation)
	local action = if guidance and guidance.action then guidance.action else Objective.action(snapshot, terminalId)
	if guide then
		action = guide.action(snapshot, situation, action)
	end
	return {
		snapshot = snapshot,
		situation = situation,
		position = position,
		remaining = clock.remaining,
		action = action,
		target = objective.target,
		point = positionOf(objective.target),
		pointKey = `terminal.{objective.target}`,
		titleKey = objective.titleKey,
		hintKey = objective.hintKey,
		recommend = if guidance then guidance.recommend else nil,
		guidance = guidance,
	}
end

function Courier.start()
	(net:WaitForChild("State") :: RemoteEvent).OnClientEvent:Connect(function(state, saveState)
		snapshot = state or snapshot -- nil while the profile is on its way
		save = saveState or save
	end);
	(net:WaitForChild("Notice") :: RemoteEvent).OnClientEvent:Connect(function(kind, data)
		for _, handler in noticeHandlers do
			task.spawn(handler, kind, data)
		end
	end)
	task.spawn(function()
		while snapshot == nil and Players.LocalPlayer.Parent do
			requestEvent:FireServer("SYNC")
			task.wait(SYNC_RETRY_SECONDS)
		end
	end)
end

return Courier
