--!strict
-- TraversalState: one avatar's movement state, stored in attributes on its HumanoidRootPart so that it
-- replicates and rolls back. A new character starts with none, so death and respawn leave nothing behind.

export type MovementState = "GROUNDED" | "FREE" | "ANCHORED" | "RIDING" | "RECOVERING"

export type State = {
	State: string,
	AnchorId: string, -- "" when not anchored
	HoldPoint: Vector3, -- where ANCHORED holds; in FREE the point behind the rail that is being vaulted, then VaultRules.wayDown; else zero
	AnchorReadyAt: number,
	SeekUntil: number, -- 0 when no press is waiting for an anchor
	AnchorHeld: boolean, -- button state on the previous step
	RecoverHeld: boolean,
	RecoverUntil: number,
	RecoverReadyAt: number,
	RecoverCount: number,
	CheckpointId: string,
	RejectReason: string,
	RejectAt: number,
	AirVelocity: Vector3, -- horizontal velocity the run and the air steering are at (GroundRun); in build S zero on a floor
}

local PREFIX = "GT_"

local DEFAULTS: State = {
	State = "GROUNDED",
	AnchorId = "",
	HoldPoint = Vector3.zero,
	AnchorReadyAt = 0,
	SeekUntil = 0,
	AnchorHeld = false,
	RecoverHeld = false,
	RecoverUntil = 0,
	RecoverReadyAt = 0,
	RecoverCount = 0,
	CheckpointId = "",
	RejectReason = "",
	RejectAt = 0,
	AirVelocity = Vector3.zero,
}

local TraversalState = {}

function TraversalState.read(root: Instance): State
	local state: any = {}
	for name, default in DEFAULTS :: any do
		local value = root:GetAttribute(PREFIX .. name)
		state[name] = if typeof(value) == typeof(default) then value else default
	end
	return state
end

-- Writes only what changed (plus anything never written), to keep replication small.
function TraversalState.write(root: Instance, state: State)
	for name in DEFAULTS :: any do
		local value = (state :: any)[name]
		if root:GetAttribute(PREFIX .. name) ~= value then
			root:SetAttribute(PREFIX .. name, value)
		end
	end
end

return TraversalState
