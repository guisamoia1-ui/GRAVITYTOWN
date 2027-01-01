--!strict
-- TraversalState: one avatar's movement state, stored in attributes on its HumanoidRootPart so that it
-- replicates and rolls back. A new character starts with none, so death and respawn leave nothing behind.

export type MovementState = "GROUNDED" | "FREE" | "ANCHORED" | "HOOKED" | "LEDGE" | "GLIDING" | "RIDING" | "RECOVERING"

export type State = {
	State: string,
	AnchorId: string, -- "" when not anchored; GLIDING: the line; HOOKED: the line whose ring the hook has taken
	HoldPoint: Vector3, -- where ANCHORED holds; in FREE the point behind the rail that is being vaulted, then VaultRules.wayDown; HOOKED: the lip; LEDGE: the landing (HookRules); GLIDING: how far along, how fast, the fork (SkyLine.Ride); else zero
	AnchorReadyAt: number,
	SeekUntil: number, -- 0 when no press is waiting for an anchor; HOOKED and LEDGE: when the hook gives up; GLIDING: SkyLine.Ride.wait
	Held: number, -- the buttons that were down on the previous step (PlayerInput.BITS)
	RecoverUntil: number,
	RecoverReadyAt: number,
	RecoverCount: number,
	CheckpointId: string,
	RejectReason: string,
	RejectAt: number,
	DashUntil: number, -- 0 when none was done; the end of the last one (DashRules)
	DashReadyAt: number,
	DashSpent: number, -- 1 while this flight has had its dash
	DashWay: Vector3, -- unit vector
	AirVelocity: Vector3, -- horizontal velocity the run and the air steering are at (GroundRun); in build S zero on a floor; HOOKED and LEDGE: inwards over the edge
}

local PREFIX = "GT_"

local DEFAULTS: State = {
	State = "GROUNDED",
	AnchorId = "",
	HoldPoint = Vector3.zero,
	AnchorReadyAt = 0,
	SeekUntil = 0,
	Held = 0,
	RecoverUntil = 0,
	RecoverReadyAt = 0,
	RecoverCount = 0,
	CheckpointId = "",
	RejectReason = "",
	RejectAt = 0,
	DashUntil = 0,
	DashReadyAt = 0,
	DashSpent = 0,
	DashWay = Vector3.zero,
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
