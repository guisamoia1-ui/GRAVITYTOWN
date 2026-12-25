--!strict
-- GravityClock: pure phase arithmetic. No services and no state.
--
-- The server publishes one snapshot (phase id, start, end, durations). Everyone resolves the phase for
-- any moment `now` of the synchronized clock from it, so server and clients flip on the same simulation
-- step and nobody runs a timer of their own. Odd phase ids are DOWN and even ids are UP.

export type Phase = "DOWN" | "UP"
export type Warning = "NONE" | "WARNING" | "URGENT"

export type Snapshot = {
	phaseId: number,
	startedAt: number,
	endsAt: number,
	downSeconds: number,
	upSeconds: number,
}

export type Resolved = {
	phaseId: number,
	cycleId: number,
	phase: Phase,
	startedAt: number,
	endsAt: number,
	elapsed: number,
	remaining: number,
}

local GravityClock = {}

function GravityClock.phaseOf(phaseId: number): Phase
	return if phaseId % 2 == 1 then "DOWN" else "UP"
end

function GravityClock.cycleOf(phaseId: number): number
	return math.ceil(phaseId / 2)
end

local function durationOf(phaseId: number, snapshot: Snapshot): number
	return if phaseId % 2 == 1 then snapshot.downSeconds else snapshot.upSeconds
end

-- First snapshot of a server: phase 1 (DOWN) starting at `now`.
function GravityClock.create(now: number, downSeconds: number, upSeconds: number): Snapshot
	assert(downSeconds > 0 and upSeconds > 0, "phase durations must be positive")
	return {
		phaseId = 1,
		startedAt = now,
		endsAt = now + downSeconds,
		downSeconds = downSeconds,
		upSeconds = upSeconds,
	}
end

-- Restarts the current phase with new durations. The phase id is kept, so ids never repeat or go back.
function GravityClock.reschedule(snapshot: Snapshot, now: number, downSeconds: number, upSeconds: number): Snapshot
	assert(downSeconds > 0 and upSeconds > 0, "phase durations must be positive")
	local current = GravityClock.resolve(snapshot, now)
	return {
		phaseId = current.phaseId,
		startedAt = now,
		endsAt = now + (if current.phase == "DOWN" then downSeconds else upSeconds),
		downSeconds = downSeconds,
		upSeconds = upSeconds,
	}
end

-- The phase at `now`, rolling the snapshot forwards or backwards as needed. A boundary belongs to the
-- phase that starts there.
function GravityClock.resolve(snapshot: Snapshot, now: number): Resolved
	local phaseId, startedAt, endsAt = snapshot.phaseId, snapshot.startedAt, snapshot.endsAt

	if now >= endsAt then
		-- Skip whole cycles at once, so a long pause costs the same as a short one.
		local cycleSeconds = snapshot.downSeconds + snapshot.upSeconds
		local skipped = math.floor((now - endsAt) / cycleSeconds)
		phaseId += skipped * 2
		startedAt += skipped * cycleSeconds
		endsAt += skipped * cycleSeconds
		while now >= endsAt do
			phaseId += 1
			startedAt = endsAt
			endsAt = startedAt + durationOf(phaseId, snapshot)
		end
	end

	-- A client that rolls back can briefly ask for a moment before the snapshot it already received.
	while now < startedAt and phaseId > 1 do
		phaseId -= 1
		endsAt = startedAt
		startedAt = endsAt - durationOf(phaseId, snapshot)
	end

	return {
		phaseId = phaseId,
		cycleId = GravityClock.cycleOf(phaseId),
		phase = GravityClock.phaseOf(phaseId),
		startedAt = startedAt,
		endsAt = endsAt,
		elapsed = math.max(0, now - startedAt),
		remaining = math.max(0, endsAt - now),
	}
end

function GravityClock.warningFor(remaining: number, warningSeconds: number, urgentSeconds: number): Warning
	if remaining <= urgentSeconds then
		return "URGENT"
	elseif remaining <= warningSeconds then
		return "WARNING"
	end
	return "NONE"
end

-- "01:00", "00:09". Rounds up, so the display reaches 00:00 only at the flip and is never negative.
function GravityClock.formatCountdown(remaining: number): string
	local seconds = math.max(0, math.ceil(remaining))
	return string.format("%02d:%02d", seconds // 60, seconds % 60)
end

return GravityClock
