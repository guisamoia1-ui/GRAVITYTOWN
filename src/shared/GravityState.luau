--!strict
-- GravityState: reads and writes the replicated clock snapshot. Only the server's GravityService writes it.

local GravityClock = require(script.Parent.GravityClock)

local INSTANCE_NAME = "ClockSnapshot"

local GravityState = {}

local function getInstance(): Instance?
	return script.Parent:FindFirstChild(INSTANCE_NAME)
end

-- nil until the server has published the first snapshot.
function GravityState.read(): GravityClock.Snapshot?
	local instance = getInstance()
	if instance == nil then
		return nil
	end
	local phaseId = instance:GetAttribute("PhaseId")
	local startedAt = instance:GetAttribute("PhaseStartedAt")
	local endsAt = instance:GetAttribute("PhaseEndsAt")
	local downSeconds = instance:GetAttribute("DownSeconds")
	local upSeconds = instance:GetAttribute("UpSeconds")
	if
		type(phaseId) ~= "number"
		or type(startedAt) ~= "number"
		or type(endsAt) ~= "number"
		or type(downSeconds) ~= "number"
		or type(upSeconds) ~= "number"
		or phaseId < 1
		or downSeconds <= 0
		or upSeconds <= 0
	then
		return nil
	end
	return {
		phaseId = phaseId,
		startedAt = startedAt,
		endsAt = endsAt,
		downSeconds = downSeconds,
		upSeconds = upSeconds,
	}
end

-- The phase at `now`, or nil before the first snapshot arrives.
function GravityState.resolve(now: number): GravityClock.Resolved?
	local snapshot = GravityState.read()
	return if snapshot then GravityClock.resolve(snapshot, now) else nil
end

-- Server only. `epoch` is the server's wall-clock time at simulation time zero.
function GravityState.publishEpoch(epoch: number)
	local instance = getInstance()
	if instance then
		instance:SetAttribute("ServerEpoch", epoch)
	end
end

-- How far this machine's simulation time is ahead of the server's. A client in sync runs slightly ahead, so
-- that its input arrives in time. Negative means the server gets its input late. nil until it is known.
function GravityState.getLead(): number?
	local instance = getInstance()
	local epoch = instance and instance:GetAttribute("ServerEpoch")
	return if type(epoch) == "number" then time() - (workspace:GetServerTimeNow() - epoch) else nil
end

function GravityState.publish(snapshot: GravityClock.Snapshot)
	local instance = getInstance()
	assert(instance, "ClockSnapshot is missing from ReplicatedStorage.GravityLab")
	instance:SetAttribute("PhaseId", snapshot.phaseId)
	instance:SetAttribute("CycleId", GravityClock.cycleOf(snapshot.phaseId))
	instance:SetAttribute("Phase", GravityClock.phaseOf(snapshot.phaseId))
	instance:SetAttribute("PhaseStartedAt", snapshot.startedAt)
	instance:SetAttribute("PhaseEndsAt", snapshot.endsAt)
	instance:SetAttribute("DownSeconds", snapshot.downSeconds)
	instance:SetAttribute("UpSeconds", snapshot.upSeconds)
end

return GravityState
