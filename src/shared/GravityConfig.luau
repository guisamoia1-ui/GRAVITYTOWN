--!strict
-- GravityConfig: the single source of tuning values for the Gravity Lab (GT-001).
-- Every number here is a starting hypothesis, not final balance (see DECISION_LOG D-005 and D-015).
-- Units: studs, seconds, studs/s, studs/s^2.

export type MotionConfig = {
	RiseAcceleration: number,
	RiseSpeedCap: number,
	FallSpeedCap: number,
	BrakeAcceleration: number,
	TransitionRampSeconds: number,
	LiftOffSpeed: number,
	WalkSpeed: number,
	JumpPower: number,
	AirSpeed: number,
	AirAcceleration: number,
}

export type AnchorConfig = {
	Range: number,
	HoldDistance: number,
	BreakDistance: number,
	CooldownSeconds: number,
	SeekSeconds: number,
	PullGain: number,
	PullSpeedCap: number,
}

export type BoundsConfig = {
	MinY: number,
	MaxY: number,
	HalfX: number,
	HalfZ: number,
}

local GravityConfig = {}

GravityConfig.Cycle = {
	DownSeconds = 60,
	UpSeconds = 60,
	WarningSeconds = 10, -- visual sub-state only: it never changes forces
	UrgentSeconds = 5,
}

GravityConfig.Motion = {
	RiseAcceleration = 45,
	RiseSpeedCap = 26,
	FallSpeedCap = 60,
	BrakeAcceleration = 160, -- how fast a speed above a cap is brought back to it
	TransitionRampSeconds = 0.75, -- the new pull fades in after a flip, so there is no burst
	LiftOffSpeed = 6, -- minimum upward speed when leaving the floor in UP
	WalkSpeed = 16,
	JumpPower = 50,
	AirSpeed = 20,
	AirAcceleration = 60, -- also the braking when the stick is released
} :: MotionConfig

GravityConfig.Anchor = {
	Range = 12,
	HoldDistance = 3.5,
	BreakDistance = 18, -- an anchored avatar further than this from its anchor is released
	CooldownSeconds = 0.35,
	SeekSeconds = 0.35, -- a press keeps looking for an anchor this long (forgiving at speed and on touch)
	PullGain = 10,
	PullSpeedCap = 32,
} :: AnchorConfig

GravityConfig.Bounds = {
	MinY = -100,
	MaxY = 120,
	HalfX = 90,
	HalfZ = 90,
} :: BoundsConfig

GravityConfig.Recovery = {
	HoldSeconds = 1.25,
	CooldownSeconds = 3, -- voluntary recovery only; leaving the bounds always recovers
}

GravityConfig.Tags = {
	Anchor = "GravityAnchor",
	StableZone = "StableZone",
	Checkpoint = "GravityCheckpoint",
	Body = "GravityBody",
	Label = "LabLabel",
}

return GravityConfig
