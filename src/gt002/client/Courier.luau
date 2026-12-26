--!strict
-- Courier: this client's copy of the state the server keeps, and the only place that sends requests. It never changes
-- the state itself: money, cargo and contracts are whatever the last message from the server says.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Objective = require(GravityTown:WaitForChild("Objective"))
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
	titleKey: string,
	hintKey: string,
}

local SYNC_RETRY_SECONDS = 2

local Courier = {}

local net = GravityTown:WaitForChild("Net")
local requestEvent = net:WaitForChild("Request") :: RemoteEvent
local snapshot: Objective.Snapshot? = nil
local noticeHandlers: { (kind: string, data: any) -> () } = {}

function Courier.getSnapshot(): Objective.Snapshot?
	return snapshot
end

function Courier.request(action: string, id: string)
	requestEvent:FireServer(action, id)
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
	local situation: Objective.Situation = {
		terminalId = terminalId,
		nearestBoard = nearestBoard,
		height = position.Y,
		heights = heights,
		phase = clock.phase,
		phaseId = clock.phaseId,
		anchored = root:GetAttribute("GT_State") == "ANCHORED",
	}
	local objective = Objective.current(snapshot, situation)
	return {
		snapshot = snapshot,
		situation = situation,
		position = position,
		remaining = clock.remaining,
		action = Objective.action(snapshot, terminalId),
		target = objective.target,
		titleKey = objective.titleKey,
		hintKey = objective.hintKey,
	}
end

function Courier.start()
	(net:WaitForChild("State") :: RemoteEvent).OnClientEvent:Connect(function(state)
		snapshot = state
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
