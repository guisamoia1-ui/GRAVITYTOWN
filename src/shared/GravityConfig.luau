--!strict
-- GravityConfig: the single source of tuning values for the Gravity Lab (GT-001).
-- Every number here is a starting hypothesis, not final balance (see DECISION_LOG D-005 and D-015).
-- Units: studs, seconds, studs/s, studs/s^2.

local RunService = game:GetService("RunService")

-- How an avatar runs on a floor (GroundRun). Speeds and accelerations are for an empty-handed courier.
export type RunConfig = {
	Speed: number, -- full stick, from the first moment
	SprintSpeed: number, -- what a steady straight run builds up to by itself
	SprintSeconds: number, -- from Speed to SprintSpeed
	Acceleration: number, -- up to Speed, round corners, and down again when the direction changes
	Braking: number, -- of the speed that is remembered once the stick is released
	StraightDegrees: number, -- a turn of more than this ends the sprint
	FullStick: number, -- share of the stick that counts as all of it; below it one walks slower
	LoadShare: number, -- how much of what a heavy cargo takes from the steering (CargoControl) it also takes from the speed
	ResyncSpeed: number, -- the remembered speed is never further than this above the real one: a wall stops a run
	AirBleed: number, -- a take-off faster than AirSpeed loses the difference this gently
}

export type VaultConfig = {
	Enabled: boolean,
	MinHeight: number, -- of the top of a rail above the feet; lower ones are simply stepped over
	MaxHeight: number,
	MaxThickness: number,
	MinSpeed: number, -- towards the rail
	MaxDegrees: number, -- between the run and the straight way across
	LeadStuds: number, -- it begins this far in front of the rail ...
	LeadSeconds: number, -- ... and this much earlier for whoever is fast
	EndStuds: number, -- free space each side of the hands at the ends of a rail
	Clearance: number, -- between the rail and the body
	LiftSpeed: number, -- up
	DropSpeed: number, -- and down again; gravity adds two or three steps of its own at the floor, and no landing after a vault may be a hard one (CargoRules.IMPACT_SPEED)
	LandStuds: number, -- the floor behind the rail is looked for up to here
	MaxDrop: number, -- that floor may be this much lower
	MaxRise: number, -- or higher
}

export type MotionConfig = {
	Profile: string,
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
	Profile = "FLOW", -- how avatars move on a floor: "FLOW" (GT-B01) or "S", exactly as in build S. See GravityConfig.run
	RiseAcceleration = 45,
	RiseSpeedCap = 26,
	FallSpeedCap = 60,
	BrakeAcceleration = 160, -- how fast a speed above a cap is brought back to it
	TransitionRampSeconds = 0.75, -- the new pull fades in after a flip, so there is no burst
	LiftOffSpeed = 6, -- minimum upward speed when leaving the floor in UP
	WalkSpeed = 16, -- of the profile "S"; the other one has its own speeds in GravityConfig.Runs
	JumpPower = 50,
	AirSpeed = 20,
	AirAcceleration = 60, -- also the braking when the stick is released
} :: MotionConfig

GravityConfig.Runs = {
	FLOW = {
		Speed = 21,
		SprintSpeed = 27,
		SprintSeconds = 0.7,
		Acceleration = 110,
		Braking = 150,
		StraightDegrees = 50,
		FullStick = 0.9,
		LoadShare = 0.5,
		ResyncSpeed = 10,
		AirBleed = 24,
	},
} :: { [string]: RunConfig }

-- A low rail that a running courier goes over without a key. Only parts with the tag GravityVault, and only where the
-- simulation finds room above and a floor behind (VaultRules, PlayerTraversal).
GravityConfig.Vault = {
	Enabled = true,
	MinHeight = 1.2,
	MaxHeight = 3.4,
	MaxThickness = 2,
	MinSpeed = 12,
	MaxDegrees = 40,
	LeadStuds = 1.1,
	LeadSeconds = 0.09,
	EndStuds = 0.8,
	Clearance = 0.3,
	LiftSpeed = 25,
	DropSpeed = 17,
	LandStuds = 3,
	MaxDrop = 0.2,
	MaxRise = 0.8,
} :: VaultConfig

-- The way avatars run now; nil is build S. In Studio the attribute MotionProfile of ReplicatedStorage.GravityLab, set on the
-- server, changes it during a session to compare the two. Server and prediction read the same value.
function GravityConfig.run(): RunConfig?
	local name: any = GravityConfig.Motion.Profile
	if RunService:IsStudio() then
		name = script.Parent:GetAttribute("MotionProfile") or name
	end
	return GravityConfig.Runs[name]
end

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
	Vault = "GravityVault",
}

return GravityConfig
