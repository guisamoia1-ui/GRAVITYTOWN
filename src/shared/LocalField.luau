--!strict
-- LocalField: a training field around ONE avatar. The world has one gravity clock and this never touches it: while a
-- player has a field, the simulation reads the pull for that avatar from here instead of from the clock, so there is
-- still exactly one pull on every avatar in every step. Only the server gives and takes a field (Training); it is written
-- on the Player, so server and prediction resolve the same pull for the same step without a message in between.
--
--   VERTICAL  the pull is DOWN or UP and acts like the city's (the flight trial)
--   VECTOR    the pull may be any of the six directions of a chamber, gently, and one lands on its walls (SideGravity)
--
-- What comes next, and when, is always part of the field: nothing turns without being announced.

local GravityClock = require(script.Parent.GravityClock)

export type Kind = "VERTICAL" | "VECTOR"

export type Field = {
	kind: Kind,
	pull: Vector3, -- unit vector
	coming: Vector3, -- the pull after this one; the same when nothing is announced
	elapsed: number,
	remaining: number, -- until it turns; math.huge when nothing is announced
	pace: number?, -- VERTICAL: no faster than this along the pull; nil: as in the city
}

local KIND, PULL, NEXT, SINCE, AT, PACE = "GT_FieldKind", "GT_FieldPull", "GT_FieldNext", "GT_FieldSince", "GT_FieldAt", "GT_FieldPace"

local LocalField = {}

LocalField.DOWN = Vector3.new(0, -1, 0)
LocalField.UP = Vector3.new(0, 1, 0)

-- Pure: the field of these values at `now`.
function LocalField.resolve(kind: any, pull: any, coming: any, since: any, at: any, now: number, pace: any?): Field?
	if (kind ~= "VERTICAL" and kind ~= "VECTOR") or typeof(pull) ~= "Vector3" or typeof(coming) ~= "Vector3" or type(since) ~= "number" or type(at) ~= "number" then
		return nil
	end
	if now < since then
		return nil -- announced, not here yet
	end
	local slow: number? = if type(pace) == "number" and pace > 0 then pace else nil
	if at > 0 and now >= at then -- it has turned; whoever wrote it says later what comes after that
		return { kind = kind, pull = coming, coming = coming, elapsed = now - at, remaining = math.huge, pace = slow }
	end
	return { kind = kind, pull = pull, coming = coming, elapsed = now - since, remaining = if at > 0 then at - now else math.huge, pace = slow }
end

function LocalField.of(player: Instance, now: number): Field?
	return LocalField.resolve(
		player:GetAttribute(KIND),
		player:GetAttribute(PULL),
		player:GetAttribute(NEXT),
		player:GetAttribute(SINCE),
		player:GetAttribute(AT),
		now,
		player:GetAttribute(PACE)
	)
end

-- A vertical field as a phase, for the rules that are written for the city's clock.
function LocalField.asClock(field: Field): GravityClock.Resolved
	local up = field.pull.Y > 0
	return {
		phaseId = if up then 2 else 3, -- 1 would mean a world that never turned yet
		cycleId = 1,
		phase = if up then "UP" else "DOWN",
		startedAt = 0,
		endsAt = 0,
		elapsed = field.elapsed,
		remaining = field.remaining,
	} :: GravityClock.Resolved
end

-- Server only. `since` and `at` are simulation time (time()); at = 0: it stays as it is.
function LocalField.write(player: Instance, kind: Kind, pull: Vector3, coming: Vector3, since: number, at: number, pace: number?)
	player:SetAttribute(PACE, pace)
	player:SetAttribute(PULL, pull)
	player:SetAttribute(NEXT, coming)
	player:SetAttribute(SINCE, since)
	player:SetAttribute(AT, at)
	player:SetAttribute(KIND, kind)
end

function LocalField.clear(player: Instance)
	for _, name in { KIND, PULL, NEXT, SINCE, AT, PACE } do
		if player:GetAttribute(name) ~= nil then
			player:SetAttribute(name, nil)
		end
	end
end

return LocalField
