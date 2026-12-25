--!strict
-- AnchorRules: which anchor a press grabs, and where the avatar is held. Pure: line of sight is injected.
-- The client never names an anchor. Server and client run this same choice from the avatar's position.

export type Candidate = {
	id: string,
	position: Vector3,
	part: BasePart?,
}

export type RejectReason = "NO_TARGET" | "BLOCKED"

local AnchorRules = {}

-- The nearest candidate in range with a clear line of sight. Otherwise nil and the reason.
function AnchorRules.select(
	origin: Vector3,
	candidates: { Candidate },
	range: number,
	hasLineOfSight: (origin: Vector3, candidate: Candidate) -> boolean
): (Candidate?, RejectReason?)
	local best: Candidate? = nil
	local bestDistance = math.huge
	local blocked = false
	for _, candidate in candidates do
		local distance = (candidate.position - origin).Magnitude
		if distance <= range and distance < bestDistance then
			if hasLineOfSight(origin, candidate) then
				best = candidate
				bestDistance = distance
			else
				blocked = true
			end
		end
	end
	if best then
		return best, nil
	end
	return nil, if blocked then "BLOCKED" else "NO_TARGET"
end

-- On the straight line from the anchor to the avatar, which is known to be clear. An avatar that is already
-- closer than the hold distance stays where it is.
function AnchorRules.holdPoint(origin: Vector3, anchorPosition: Vector3, holdDistance: number): Vector3
	local offset = origin - anchorPosition
	if offset.Magnitude <= holdDistance then
		return origin
	end
	return anchorPosition + offset.Unit * holdDistance
end

return AnchorRules
