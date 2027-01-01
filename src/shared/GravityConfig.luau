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
	Cycle: boolean, -- the body steps by the ground it covers (RunCycle); only a picture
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

export type HookConfig = {
	Enabled: boolean,
	Range: number, -- from the avatar to the point where the cable brings it
	MinDistance: number,
	MinRise: number, -- of an edge above the feet while gravity pulls DOWN
	DropInUp: number, -- in UP an edge may also lie this much lower
	AssistDegrees: number, -- an edge this near to the line of sight is meant
	WallDegrees: number, -- the edge above the wall in the line of sight counts as if it were this far beside it
	DistanceDegrees: number, -- per stud: the nearer one of two
	EndStuds: number, -- kept free at the ends of an edge
	Out: number, -- the lip is this far outside the edge ...
	Lift: number, -- ... and the soles this far above it, or above the rail that stands there
	Inset: number, -- the landing is this far behind the edge
	MaxRail: number, -- a rail at the edge may be this high
	CastSeconds: number, -- the hook flies
	MaxSeconds: number, -- of pull; a cable that takes longer lets go
	Speed: number,
	LoadShare: number, -- how much of what a heavy cargo takes from the steering it also takes from this speed
	Acceleration: number,
	ArriveSpeed: number,
	ArriveGain: number, -- studs/s more for each stud that is still to go
	ArriveStuds: number,
	LedgeSpeed: number, -- over the edge, and the speed at which the run may go on
	LedgeSeconds: number,
	OverStuds: number, -- nearer than this to the landing it goes down
	DropSpeed: number, -- below the speed of a hard landing (CargoRules.IMPACT_SPEED)
	BreakStuds: number,
	StallSeconds: number, -- after this much pull ...
	StallSpeed: number, -- ... whoever is slower than this hangs at something
	KeepSpeed: number, -- of the momentum that stays when the hook lets go in the air
	KeepRise: number,
	CooldownSeconds: number, -- after a shot that found nothing, or a cable that was let go
	ChainSeconds: number, -- after an edge that was climbed: the next hook may follow at once
}

-- The dash of the harness (GT-RESET-01): see DashRules.
export type DashConfig = {
	Enabled: boolean,
	Speed: number, -- at its first moment
	EndSpeed: number, -- at its last one
	Seconds: number,
	GroundShare: number, -- of these speeds on a floor, where it is a dodge
	Rise: number, -- a flight is held up this fast meanwhile, in both pulls
	KeepSpeed: number, -- of the momentum that goes on afterwards
	CooldownSeconds: number, -- from its beginning
	LoadShare: number, -- how much of what a heavy cargo takes from the steering it also takes from this speed
	EvadeSeconds: number, -- after its end an attack still misses
	RechargeUp: number, -- seconds after the cooldown in which a flight upwards gets its dash back: it never gives height
	BlockedSpeed: number, -- slower than this after a moment: something solid is in the way, and it is over
}

-- The SkyLines, the cables between terraces (GT-M03-S02): see SkyLine.
export type LineConfig = {
	Enabled: boolean,
	Hang: number, -- studs from the cable down to the middle of the avatar
	Cruise: number, -- studs/s with nothing pressed ...
	Fast: number, -- ... and with the stick pushed forwards
	Gain: number, -- studs/s² up to either
	Ease: number, -- and back down to the cruise
	Brake: number, -- with the stick held back
	HardBrake: number, -- the most that the end of a line or a sharp fork may ask for
	PauseSeconds: number, -- it stands this long before it turns round
	EndSpeed: number, -- at a dock
	EndBrake: number, -- studs/s² with which it slows down for one
	DoneStuds: number,
	TurnSpeed: number, -- round the sharpest fork
	CurveStuds: number, -- from a fork: where its curve begins
	ForkStuds: number, -- from a fork: where a side may be chosen
	CatchSpeed: number, -- least speed after the hook took a ring
	ClipSpeed: number, -- studs/s with which an avatar is brought under its trolley
	ClipSeconds: number, -- it has this long to get there
	ClipStuds: number, -- nearer than this it hangs, and the ride begins
	BreakStuds: number, -- further away than this something holds it back, and it lets go
	ClipSlack: number, -- while it is still clipping in, the trolley only leaves with somebody who is this near
	DockStuds: number, -- around the middle of a platform
	DockHigh: number,
	RingDrop: number, -- of a ring under the cable
	KeepSpeed: number, -- of the momentum that stays after letting go
	KeepRise: number,
	KeepFall: number,
	CooldownSeconds: number, -- until the next line or ring
	LoadShare: number, -- how much of what a heavy cargo takes from the steering it also takes from these speeds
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
		Cycle = true,
	},
	T1 = { -- as FLOW, with the body as in build T1: leans on top of the usual animation. To compare the two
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
		Cycle = false,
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

-- The Gravity Hook (GT-B02): a cable to the top edge of a house, a deck or a gallery that carries the tag GravityHook. Its
-- range reaches the roofs from the street and the upper street from the roofs, but not the upper street from the street.
GravityConfig.Hook = {
	Enabled = true,
	Range = 38,
	MinDistance = 5,
	MinRise = 2,
	DropInUp = 14,
	AssistDegrees = 13,
	WallDegrees = 3,
	DistanceDegrees = 0.08,
	EndStuds = 1.6,
	Out = 1.8,
	Lift = 0.5,
	Inset = 2.6,
	MaxRail = 3.6,
	CastSeconds = 0.12,
	MaxSeconds = 1.6,
	Speed = 60,
	LoadShare = 0.6,
	Acceleration = 340,
	ArriveSpeed = 16,
	ArriveGain = 9,
	ArriveStuds = 1.3,
	LedgeSpeed = 20,
	LedgeSeconds = 0.8,
	OverStuds = 1,
	DropSpeed = 16,
	BreakStuds = 9,
	StallSeconds = 0.25,
	StallSpeed = 5,
	KeepSpeed = 27,
	KeepRise = 30,
	CooldownSeconds = 0.35,
	ChainSeconds = 0.1,
} :: HookConfig

-- nil switches the hook off everywhere: no key, no mark, no cable. In Studio the attribute HookEnabled = false of
-- ReplicatedStorage.GravityLab, set on the server, does the same during a session.
function GravityConfig.hook(): HookConfig?
	local on: any = GravityConfig.Hook.Enabled
	if RunService:IsStudio() and script.Parent:GetAttribute("HookEnabled") == false then
		on = false
	end
	return if on then GravityConfig.Hook else nil
end

GravityConfig.Dash = {
	Enabled = true,
	Speed = 74,
	EndSpeed = 42,
	Seconds = 0.24,
	GroundShare = 0.78,
	Rise = 3,
	KeepSpeed = 31,
	CooldownSeconds = 1.05,
	LoadShare = 0.7,
	EvadeSeconds = 0.08,
	RechargeUp = 1.4,
	BlockedSpeed = 8,
} :: DashConfig

GravityConfig.Line = {
	Enabled = true,
	Hang = 4.4,
	Cruise = 40,
	Fast = 54,
	Gain = 22,
	Ease = 10,
	Brake = 42,
	HardBrake = 90,
	PauseSeconds = 0.35,
	EndSpeed = 9,
	EndBrake = 30,
	DoneStuds = 0.6,
	TurnSpeed = 20,
	CurveStuds = 11,
	ForkStuds = 75,
	CatchSpeed = 12,
	ClipSpeed = 24,
	ClipSeconds = 1.1,
	ClipStuds = 1.2,
	BreakStuds = 4.5,
	ClipSlack = 3.6,
	DockStuds = 8.5,
	DockHigh = 9,
	RingDrop = 1.5,
	KeepSpeed = 31,
	KeepRise = 12,
	KeepFall = 20,
	CooldownSeconds = 0.3,
	LoadShare = 0.4,
} :: LineConfig

-- nil closes every line; in Studio LineEnabled = false on ReplicatedStorage.GravityLab does it for a session.
function GravityConfig.line(): LineConfig?
	local on: any = GravityConfig.Line.Enabled
	if RunService:IsStudio() and script.Parent:GetAttribute("LineEnabled") == false then
		on = false
	end
	return if on then GravityConfig.Line else nil
end

-- The orbit stabilizer MK I: after a dash in the air whoever wears it falls, or rises, no faster than this for a breath.
GravityConfig.Stabilizer = { FallSpeed = 9, RiseSpeed = 8 }

-- nil switches the dash off everywhere; in Studio DashEnabled = false on ReplicatedStorage.GravityLab does it for a session.
function GravityConfig.dash(): DashConfig?
	local on: any = GravityConfig.Dash.Enabled
	if RunService:IsStudio() and script.Parent:GetAttribute("DashEnabled") == false then
		on = false
	end
	return if on then GravityConfig.Dash else nil
end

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
	Hook = "GravityHook",
}

return GravityConfig
