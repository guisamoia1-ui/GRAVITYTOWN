--!strict
-- GravityService: owner of the global clock. The only writer of the replicated snapshot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityClock = require(GravityLab.GravityClock)
local GravityConfig = require(GravityLab.GravityConfig)
local GravityState = require(GravityLab.GravityState)

local GravityService = {}

-- Seconds. Simulation time falls behind wall-clock time when the server stalls. This must stay well below the lead a
-- client keeps in sync (about 0.06): with 0.1, a stall of 0.07 went unpublished and new clients waited 8 s (GT-001-B2).
local EPOCH_TOLERANCE = 0.02

local snapshot: GravityClock.Snapshot? = nil
local publishedEpoch = 0

local function publish(nextSnapshot: GravityClock.Snapshot, reason: string)
	snapshot = nextSnapshot
	GravityState.publish(nextSnapshot)
	if RunService:IsStudio() then
		print(
			string.format(
				"[GravityLab] %s: phase %d %s, cycle %d, t=%.3f, ends=%.3f",
				reason,
				nextSnapshot.phaseId,
				GravityClock.phaseOf(nextSnapshot.phaseId),
				GravityClock.cycleOf(nextSnapshot.phaseId),
				time(),
				nextSnapshot.endsAt
			)
		)
	end
end

-- Publishes at most once per phase id, even if the server stalls across several boundaries.
local function advance()
	local current = snapshot
	if current == nil then
		return
	end
	local resolved = GravityClock.resolve(current, time())
	if resolved.phaseId == current.phaseId then
		return
	end
	publish({
		phaseId = resolved.phaseId,
		startedAt = resolved.startedAt,
		endsAt = resolved.endsAt,
		downSeconds = current.downSeconds,
		upSeconds = current.upSeconds,
	}, "flip")
end

-- Lets clients measure how far their clock is from this one. Written only when it really changed.
local function trackEpoch()
	local epoch = workspace:GetServerTimeNow() - time()
	if math.abs(epoch - publishedEpoch) > EPOCH_TOLERANCE then
		publishedEpoch = epoch
		GravityState.publishEpoch(epoch)
	end
end

-- Studio-only: shorter phases for testing. The controls live in ServerStorage, which clients never receive,
-- and are ignored outside Studio.
local function connectDevControls()
	local controls = ServerStorage:FindFirstChild("GravityLabDev")
	if controls == nil or not RunService:IsStudio() then
		return
	end
	local function apply()
		local current = snapshot
		if current == nil then
			return
		end
		local down, up = GravityConfig.Cycle.DownSeconds, GravityConfig.Cycle.UpSeconds
		if controls:GetAttribute("Enabled") == true then
			local devDown, devUp = controls:GetAttribute("DownSeconds"), controls:GetAttribute("UpSeconds")
			down = if type(devDown) == "number" and devDown >= 1 then devDown else down
			up = if type(devUp) == "number" and devUp >= 1 then devUp else up
		end
		if down ~= current.downSeconds or up ~= current.upSeconds then
			publish(GravityClock.reschedule(current, time(), down, up), "dev reschedule")
		end
	end
	controls.AttributeChanged:Connect(apply)
	apply()
end

function GravityService.start()
	assert(snapshot == nil, "GravityService already started")
	publish(GravityClock.create(time(), GravityConfig.Cycle.DownSeconds, GravityConfig.Cycle.UpSeconds), "start")
	connectDevControls()
	RunService.PostSimulation:Connect(function()
		advance()
		trackEpoch()
	end)
end

return GravityService
