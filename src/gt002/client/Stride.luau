--!strict
-- Stride: how running, leaping, flying, hanging on the hook, vaulting and landing look. The legs step by the ground they
-- cover (RunCycle), the body leans into a start, a stop and a corner, the knees give after a fall, dust comes up under the
-- feet, two threads of wind follow a flight and the field of view opens a little at speed. A picture on this client: it reads
-- the state the simulation keeps on an avatar and never writes to it.
--
-- The joints are posed on top of whatever animation plays. With server authority the Animator writes them inside the step of
-- the simulation, and only what is written after it in the same step reaches the limbs: so a pose is worked out once a frame
-- (PreSimulation) and put on in every step (BindToSimulation). In a chamber where a wall is the floor (LocalField VECTOR)
-- the whole body is turned by its root joint, and everything below is measured in that turned body. It works on both kinds
-- of joint, Motor6D and
-- AnimationConstraint, and on R6 and R15; the root part, which is what collides and what the server knows, stays where it is.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local GearStats = require(GravityLab:WaitForChild("GearStats"))
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local GroundRun = require(GravityLab:WaitForChild("GroundRun"))
local LocalField = require(GravityLab:WaitForChild("LocalField"))
local HookWorld = require(GravityLab:WaitForChild("Simulation"):WaitForChild("HookWorld"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local Town = ReplicatedStorage:WaitForChild("GravityTown")
local CreatureRules = require(Town:WaitForChild("CreatureRules"))
local RunCycle = require(Town:WaitForChild("RunCycle"))
local StabilizerRules = require(Town:WaitForChild("StabilizerRules"))
local StrideRules = require(Town:WaitForChild("StrideRules"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local Audio = require(script.Parent.Audio)
local CargoSway = require(script.Parent.CargoSway)
local Chimes = require(script.Parent.Chimes)
local Footsteps = require(script.Parent.Footsteps)
local HarnessLook = require(script.Parent.HarnessLook)
local HookLook = require(script.Parent.HookLook)
local Nudge = require(script.Parent.Nudge)
local Quality = require(script.Parent.Quality)
local SkyLook = require(script.Parent.SkyLook)
local TurnWave = require(script.Parent.TurnWave)
local Vista = require(script.Parent.Vista)

type Joint = { joint: any, frame: CFrame, base: CFrame, written: CFrame?, turn: CFrame?, calm: number }
type Runner = {
	sway: CargoSway.Sway, -- of the box on the back
	character: Model,
	root: BasePart,
	humanoid: Humanoid,
	joints: { [string]: Joint },
	lookAgainAt: number,
	last: Vector3,
	pull: Vector3,
	size: number, -- of the legs, 1 for a usual avatar
	run: number,
	phase: number, -- of the two steps, RunCycle
	lead: number, -- radians the legs turn to where the avatar goes
	first: number, -- the leg that leads a leap: 1 the right one, -1 the left one
	leaping: number,
	hanging: number,
	hang: StrideRules.Hang,
	gliding: number, -- under the trolley of a SkyLine
	glide: StrideRules.Glide,
	glideWay: Vector3, -- of the world, flat: where the body looks there
	latching: number, -- the hand is at the ring
	latchAim: Vector3,
	drifting: number, -- held by the belt while gravity pulls up
	patting: number, -- the hand feels for the clip
	sprint: number,
	rising: number, -- carried up: takes the place of the falling animation
	rose: boolean, -- the floor has let go for this rise, and it was heard
	sink: number, -- studs/s downwards while it floats
	floats: boolean, -- was carried up, or has fallen for long: comes down in the same way, not with flailing arms
	rise: StrideRules.Rise,
	loose: number, -- 1 without the stabilizer, 0 with it
	tumble: StabilizerRules.Tumble?, -- over the head, once, in the lesson
	tumbledAt: number, -- of the last one that was heard
	flying: number,
	vaulting: number,
	room: number, -- 1 while nothing stands before the chest, 0 at a wall
	giving: number,
	loaded: number,
	air: number, -- seconds since the last floor
	fall: number, -- studs/s downwards, of the last moments in the air
	landedAt: number,
	landed: number, -- studs the knees give
	puffAt: number,
	wind: { Trail },
	state: string,
	posed: boolean,
	body: CFrame?, -- the rotation of a body that stands on a wall, while it does and until it is upright again
	dashing: number,
	dashUntil: number, -- of the last dash that was seen
	dashYaw: number, -- where it goes, from where the avatar faces
	strikeAt: number, -- os.clock() of the last strike
	struck: number, -- simulation time of the last strike the server told of
	hand: number, -- that strikes: 1 right, -1 left
}

-- The names of the joints of both kinds of avatar, and what they are here.
local NAMES = {
	Root = "root", RootJoint = "root", Waist = "waist", Neck = "neck",
	LeftShoulder = "leftArm", RightShoulder = "rightArm", ["Left Shoulder"] = "leftArm", ["Right Shoulder"] = "rightArm",
	LeftElbow = "leftElbow", RightElbow = "rightElbow",
	LeftHip = "leftLeg", RightHip = "rightLeg", ["Left Hip"] = "leftLeg", ["Right Hip"] = "rightLeg",
	LeftKnee = "leftKnee", RightKnee = "rightKnee", LeftAnkle = "leftAnkle", RightAnkle = "rightAnkle",
}
local SEEN_FROM = 95 -- studs from the camera, for the others
local LOOK_AGAIN_SECONDS = 0.5
local CHEST, CHEST_RADIUS, ROOM_STUDS, ROOM_SECONDS = Vector3.new(0, 0.9, 0), 0.5, 1.1, 0.12
local DIP_SECONDS = 0.28
local FLIGHT_AFTER = 0.2 -- seconds in the air; a kerb is no flight
local LEAP_AFTER = 0.07
local RISE_AFTER = 0.03
local FALL_AFTER = 1.05 -- longer in the air than any leap takes
local LONG_AIR, LONG_DIP = 1.1, 0.24 -- whoever was up that long lands on soft knees, however gently
local BRACE_SECONDS, BRACE_DIP = 0.3, 0.2 -- before the floor lets go
local WIND_SPEED = 15
local SKID_PULL, SKID_SPEED, SKID_PAUSE = 75, 11, 0.13
local MAX_LEAD = math.rad(42)
local DASH_PITCH, DASH_FIELD = math.rad(-66), 11
local STRIKE_SECONDS = CreatureRules.Strike.Seconds
local PELVIS = Vector3.new(0, -1, 0) -- from the middle of the root, where the body turns
local TROLLEY_BAR = 1.9 -- studs under the cable (tools/blender/skyline.py)
local WAIST = Vector3.new(0, -0.45, 0) -- and where it goes over
local FIELD_STEP = "StrideField"
local FLAT = Vector3.new(1, 0, 1)

local Stride = {}

local runners: { [Player]: Runner } = {}
local giveUntil = 0
local usualField = 70
local wide = 0 -- degrees more than that
local puffs: { { part: BasePart, dust: ParticleEmitter } } = {}
local puffTurn = 0

local function towards(value: number, wanted: number, quickness: number, deltaTime: number): number
	local next = value + (wanted - value) * (1 - math.exp(-quickness * deltaTime))
	return if math.abs(next - wanted) < 1e-3 then wanted else next
end

-- Dust ------------------------------------------------------------------------------------------------------------

local function newPuffs()
	local folder = Instance.new("Folder")
	folder.Name = "StrideDust"
	for _ = 1, 6 do
		local part = Instance.new("Part")
		part.Name = "Dust"
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Transparency = 1
		part.Size = Vector3.new(0.6, 0.1, 0.6)
		local dust = Instance.new("ParticleEmitter")
		dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
		dust.Color = ColorSequence.new(Color3.fromRGB(222, 211, 192))
		dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1.15) })
		dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(1, 1) })
		dust.Lifetime = NumberRange.new(0.28, 0.5)
		dust.Speed = NumberRange.new(1.2, 3)
		dust.SpreadAngle = Vector2.new(65, 65)
		dust.Rotation = NumberRange.new(0, 360)
		dust.Drag = 3
		dust.LightInfluence = 1
		dust.Rate = 0
		dust.Parent = part
		part.Parent = folder
		table.insert(puffs, { part = part, dust = dust })
	end
	folder.Parent = workspace
end

local function puff(at: Vector3, count: number)
	puffTurn = puffTurn % #puffs + 1
	local entry = puffs[puffTurn]
	entry.part.CFrame = CFrame.new(at)
	entry.dust:Emit(if Quality.getLook().extras then count else math.ceil(count / 2))
end

-- Joints ----------------------------------------------------------------------------------------------------------

local function findJoints(character: Model): { [string]: Joint }
	local joints = {}
	for _, item in character:GetDescendants() do
		local name = (NAMES :: any)[item.Name]
		local isNew = item:IsA("AnimationConstraint") -- the joint of newer avatars wins where both kinds are there
		if name and (isNew or (joints[name] == nil and item:IsA("Motor6D"))) then
			local joint = item :: any
			joints[name] = { joint = joint, frame = joint.C0.Rotation, base = joint.Transform, written = nil, turn = nil, calm = 0 }
		end
	end
	return joints
end

-- From the next step on a joint is turned by `turn`, seen from the limb it hangs on, on top of the animation; `calm` is how
-- much of the animation is taken away.
local function bend(joint: Joint?, turn: CFrame, calm: number)
	if joint then
		joint.turn, joint.calm = turn, calm
	end
end

-- In a step, after the Animator. Where no animation moves a joint its Transform is still what was written here the last time:
-- then the pose starts from the same base again and never adds up. The same holds for a step that is played again.
local function put(joint: Joint)
	local turn, calm = joint.turn, joint.calm
	local now = joint.joint.Transform
	if turn == nil then
		if joint.written and now:FuzzyEq(joint.written, 1e-4) then
			joint.joint.Transform = joint.base
		end
		joint.written = nil
		return
	end
	if joint.written == nil or not now:FuzzyEq(joint.written, 1e-4) then
		joint.base = now
	end
	local base = if calm > 0 then joint.base:Lerp(CFrame.identity, calm) else joint.base
	local wanted = joint.frame:Inverse() * turn * joint.frame * base
	joint.joint.Transform = wanted
	joint.written = wanted
end

local function rest(runner: Runner)
	if not runner.posed then
		return
	end
	runner.posed = false
	for _, joint in runner.joints do
		joint.turn = nil
	end
end

local VAULT_LIFT = 0.42 -- studs the hips come up over a rail
-- What an arm does on the cable that does not hold the launcher, and what the legs do.
local HANG_ARM = { pitch = math.rad(-30), spread = math.rad(38), elbow = math.rad(42) }
local LATCH_ELBOW = math.rad(20)
local DRIFT_LEAN = math.rad(9) -- backwards: the belt holds, the rest of the body wants to go on
local GLIDE_LEAD, GLIDE_FOLLOW = { thigh = math.rad(64), knee = math.rad(-72) }, { thigh = math.rad(38), knee = math.rad(-58) }
local HANG_LEAD, HANG_FOLLOW = { thigh = math.rad(58), knee = math.rad(-86) }, { thigh = math.rad(-10), knee = math.rad(-34) }

-- `run`, `leap` and `hang` are how much of each picture is seen; they take the place of the animation under them.
local function apply(runner: Runner, pose: StrideRules.Pose, cycle: RunCycle.Cycle, leap: StrideRules.Leap, run: number, strike: number)
	local joints, turn = runner.joints, CFrame.Angles
	local dive = runner.dashing
	run *= 1 - dive
	local air, hang = runner.leaping * (1 - dive), runner.hanging
	local latch, drift = runner.latching * (1 - hang), runner.drifting
	local glide, ride = runner.gliding * (1 - dive), runner.glide
	local up, rise = runner.rising * (1 - dive) * (1 - hang) * (1 - drift) * (1 - glide), runner.rise
	local own = math.clamp(run + air + hang + drift + dive + up + glide, 0, 1)
	local tumble = runner.tumble
	local tuck, reach = if tumble then tumble.tuck * up else 0, if tumble then tumble.reach * up else 0
	runner.posed = true
	local chest, hips, shoulders = pose.chest * runner.room, run * runner.room * (cycle.hips + runner.lead), run * runner.room * (cycle.chest - runner.lead * 0.75)
	local pitch, roll = pose.pitch * runner.room + hang * runner.hang.pitch + drift * DRIFT_LEAN, pose.roll * runner.room
	pitch, roll, chest = pitch + up * rise.pitch + glide * ride.pitch, roll + up * rise.roll + glide * ride.roll, chest + up * rise.chest - tuck * math.rad(24)
	-- A dash: flat through the air, low over the floor.
	pitch += dive * (if runner.state == "GROUNDED" then DASH_PITCH * 0.55 else DASH_PITCH) * runner.room
	-- The torso is solid and its pose is real: tilted over a rail it would touch what the avatar itself clears.
	local sink = (pose.drop + run * cycle.drop * runner.size) * (1 - runner.vaulting) - VAULT_LIFT * runner.vaulting + (if runner.state == "GROUNDED" then 0.55 * dive else 0)
	local tilt = CFrame.identity
	if runner.body then
		local turned = runner.root.CFrame.Rotation:Inverse() * runner.body
		tilt = CFrame.new(turned * PELVIS - PELVIS) * turned
	end
	if tumble and tumble.turn > 0 then -- forwards, about the belt; only what is drawn, the root stays upright
		local over = turn(-tumble.turn, 0, 0)
		local arm = PELVIS - WAIST
		tilt *= CFrame.new(over * arm - arm) * over
	end
	bend(joints.root, tilt * CFrame.new(0, -sink, 0) * turn(0, hang * runner.hang.yaw + dive * runner.dashYaw + glide * ride.yaw, 0) * turn(pitch, 0, roll) * turn(0, hips, 0), own)
	bend(joints.waist, turn(chest - strike * math.rad(9), shoulders + strike * runner.hand * math.rad(34), 0), math.max(own, strike))
	local bent = if joints.waist then pitch + chest else pitch
	bend(joints.neck, turn(-bent * 0.7 + hang * math.rad(18) - tuck * math.rad(30), -(hips + shoulders) * 0.8, -roll * 0.5), own)

	local still = math.max(own, pose.calm)
	local giving = 1 - runner.giving -- hands that hold something out do nothing else
	local function arm(side: number, shoulder: Joint?, elbow: Joint?, step: RunCycle.Arm)
		local ahead = if runner.first == side then -1 else 1 -- against the leg on the same side
		local turned = turn(
			pose.armPitch + giving * (run * step.pitch + air * (leap.armPitch + ahead * math.rad(26)) + up * rise.armPitch + tuck * math.rad(62)),
			0,
			side * (pose.armSpread + giving * (run * step.spread + air * leap.armSpread + up * rise.armSpread + reach * math.rad(34)))
		)
		local fold = pose.elbow + giving * (run * step.elbow + air * leap.elbow + up * rise.elbow + tuck * math.rad(50))
		-- a dash: the arms lie back along the body; a strike: one hand goes out, the other one is drawn back
		turned = turned:Lerp(turn(math.rad(-46), 0, side * math.rad(13)), dive)
		fold *= 1 - dive * 0.7
		if strike > 0 then
			local leads = side == runner.hand
			turned = turned:Lerp(turn(math.rad(if leads then 94 else -34), 0, side * math.rad(if leads then -8 else 24)), strike)
			fold = fold * (1 - strike) + strike * math.rad(if leads then 4 else 92)
		end
		if side == 1 then
			-- the launcher arm, straight to the claw
			turned = turned:Lerp(StrideRules.pointAt(runner.hang.aim), hang)
			fold *= 1 - hang
			-- the hand with the clip: to the ring with a bent arm, or only to the belt where there is none
			turned = (turned * turn(-runner.patting * math.rad(26), 0, runner.patting * math.rad(10))):Lerp(StrideRules.pointAt(runner.latchAim) * turn(-LATCH_ELBOW * 0.5, 0, 0), latch)
			fold = fold * (1 - latch) + latch * LATCH_ELBOW + runner.patting * math.rad(72)
		else
			turned *= turn(hang * HANG_ARM.pitch - drift * math.rad(16), 0, -(hang * HANG_ARM.spread + drift * math.rad(34)))
			fold += hang * HANG_ARM.elbow + drift * math.rad(30)
		end
		turned = turned:Lerp(StrideRules.pointAt(if side == 1 then ride.right else ride.left), glide)
		fold *= 1 - glide
		local quiet = math.max(if side == 1 then math.max(still, latch, runner.patting) else still, dive, strike)
		bend(shoulder, turned, quiet)
		bend(elbow, turn(fold, 0, 0), quiet)
	end
	arm(-1, joints.leftArm, joints.leftElbow, cycle.leftArm)
	arm(1, joints.rightArm, joints.rightElbow, cycle.rightArm)

	local usual, folded = pose.stance + pose.tuck + pose.knees - pose.trail, -2 * pose.knees - 1.3 * pose.tuck
	local function leg(side: number, hip: Joint?, knee: Joint?, ankle: Joint?, step: RunCycle.Leg)
		local leads = runner.first == side
		local thigh = run * step.thigh + air * (if leads then leap.lead else leap.follow) + hang * (if side == 1 then HANG_FOLLOW.thigh else HANG_LEAD.thigh)
		local shin = run * step.knee + air * (if leads then leap.leadKnee else leap.followKnee) + hang * (if side == 1 then HANG_FOLLOW.knee else HANG_LEAD.knee)
		thigh += drift * (if side == 1 then math.rad(30) else math.rad(6)) + dive * (if leads then math.rad(5) else math.rad(-12))
		shin -= drift * (if side == 1 then math.rad(62) else math.rad(26)) + dive * (if leads then math.rad(14) else math.rad(8))
		local drawn = if side == -1 then GLIDE_LEAD else GLIDE_FOLLOW
		thigh += glide * ride.tuck * drawn.thigh
		shin += glide * ride.tuck * drawn.knee
		thigh += up * (if side == -1 then rise.lead else rise.follow) + tuck * math.rad(88)
		shin += up * (if side == -1 then rise.leadKnee else rise.followKnee) - tuck * math.rad(84)
		if knee == nil then -- a leg of one piece points to where its foot would be
			thigh += shin * 0.5
		end
		bend(hip, turn(usual * (if side == 1 then 1 - 0.35 * runner.vaulting else 1) + thigh, 0, pose.stanceRoll), own)
		bend(knee, turn(folded + shin, 0, 0), own)
		bend(ankle, turn(pose.knees + run * step.ankle - (air + hang + glide) * math.rad(18) + up * rise.ankle, 0, 0), own)
	end
	leg(-1, joints.leftLeg, joints.leftKnee, joints.leftAnkle, cycle.left)
	leg(1, joints.rightLeg, joints.rightKnee, joints.rightAnkle, cycle.right)
end

-- Avatars ---------------------------------------------------------------------------------------------------------

local function newWind(root: BasePart): { Trail }
	local trails = {}
	for _, side in { -1, 1 } do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Name, b.Name = "StrideWind", "StrideWind"
		a.Position, b.Position = Vector3.new(side * 1.15, 0.35, 0.3), Vector3.new(side * 1.27, 0.35, 0.3)
		a.Parent, b.Parent = root, root
		local trail = Instance.new("Trail")
		trail.Name = "StrideWind"
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Lifetime = 0.38
		trail.Color = ColorSequence.new(Color3.fromRGB(248, 246, 238))
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
		trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.2) })
		trail.FaceCamera = true
		trail.LightInfluence = 0.4
		trail.Enabled = false
		trail.Parent = root
		table.insert(trails, trail)
	end
	return trails
end

local function runnerOf(player: Player): Runner?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (character and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0) then
		runners[player] = nil
		return nil
	end
	local runner = runners[player]
	if runner == nil or runner.root ~= root then
		runner = {
			character = character, root = root, humanoid = humanoid, joints = {}, lookAgainAt = 0, last = root.AssemblyLinearVelocity * FLAT, pull = Vector3.zero,
			size = 1, run = 0, phase = 0, lead = 0, first = 1, leaping = 0, hanging = 0, hang = StrideRules.hang(Vector3.zero),
			gliding = 0, glide = StrideRules.glide(-Vector3.zAxis, Vector3.zero, 2.5, 0), glideWay = root.CFrame.LookVector * FLAT,
			latching = 0, latchAim = Vector3.new(0, 1, 0), drifting = 0, patting = 0,
			sprint = 0, rising = 0, rose = false, floats = false, sink = 0, rise = StrideRules.rise(Vector3.zero, 9, 0, 0), loose = 0, tumble = nil, tumbledAt = 0, flying = 0, vaulting = 0, room = 1, giving = 0, loaded = 0, air = 0, fall = 0, landedAt = 0, landed = 0, puffAt = 0, sway = CargoSway.new(),
			wind = newWind(root), state = "", posed = false, body = nil,
			dashing = 0, dashUntil = 0, dashYaw = 0, strikeAt = -math.huge, struck = 0, hand = 1,
		} :: Runner
		runners[player] = runner
	end
	local now, found = os.clock(), runner :: Runner
	local gone = found.joints.root == nil or found.joints.root.joint.Parent == nil or (found.joints.leftArm ~= nil and found.joints.leftArm.joint.Parent == nil)
	if gone and now >= found.lookAgainAt then -- the avatar's own body arrives later than its root
		found.lookAgainAt = now + LOOK_AGAIN_SECONDS
		found.joints = findJoints(character)
		found.size = if humanoid.RigType == Enum.HumanoidRigType.R15 then math.clamp(humanoid.HipHeight / 2, 0.6, 1.8) else 1
	end
	return found
end

-- Whether a runner may lean: the chest is solid, and it would meet a wall before the server's upright one does.
local function hasRoom(runner: Runner, speed: number): boolean
	local way = runner.humanoid.MoveDirection * FLAT
	if way.Magnitude < 0.1 then
		return true
	end
	local params = HookWorld.withoutAvatars()
	return workspace:Spherecast(runner.root.Position + CHEST, CHEST_RADIUS, way.Unit * (ROOM_STUDS + speed * ROOM_SECONDS), params) == nil
end

-- How deep the knees are bent `since` seconds after a landing: quickly down, slowly up.
local function dipAt(since: number): number
	local share = since / DIP_SECONDS
	if share >= 1 then
		return 0
	end
	local up = if share < 0.3 then share / 0.3 else 1 - (share - 0.3) / 0.7
	return up * up * (3 - 2 * up)
end

-- The rotation of the body where the pull may come from any side. Returns which way is up for it.
local function stand(runner: Runner, field: LocalField.Field?, velocity: Vector3, deltaTime: number): Vector3
	local usual = runner.root.CFrame.Rotation
	local onWall = field ~= nil and field.kind == "VECTOR"
	if not onWall and runner.body == nil then
		return Vector3.yAxis
	end
	local body = runner.body or usual
	local up = if onWall and field then -field.pull else Vector3.yAxis
	local wanted = usual
	if onWall then
		local way = velocity - up * velocity:Dot(up)
		if way.Magnitude < 2 then
			way = body.LookVector - up * body.LookVector:Dot(up)
		end
		if way.Magnitude < 0.05 then
			way = body.UpVector - up * body.UpVector:Dot(up)
		end
		wanted = CFrame.lookAt(Vector3.zero, way, up)
	end
	body = body:Lerp(wanted, 1 - math.exp(-9 * deltaTime))
	local _, left = body:ToObjectSpace(wanted):ToAxisAngle()
	runner.body = if onWall or math.abs(left) > 0.02 then body else nil
	return up
end

-- What turns a direction of the world into one of the drawn body.
local function seatOf(runner: Runner): CFrame
	return (runner.body or runner.root.CFrame.Rotation):Inverse()
end

-- A dash that has just begun, on whichever avatar.
local function burst(runner: Runner, isSelf: boolean, seat: CFrame)
	local way = runner.root:GetAttribute("GT_DashWay")
	if typeof(way) == "Vector3" and way.Magnitude > 0.5 then
		local ahead = seat * way
		runner.dashYaw = math.atan2(-ahead.X, -ahead.Z)
	end
	Audio.at("DASH", runner.root.Position, isSelf)
	puff(runner.root.Position - seat:Inverse() * Vector3.new(0, 2.2, 0), if runner.state == "GROUNDED" then 9 else 5)
end

-- `fieldTime` is the time of the simulation, by which fields, dashes and strikes are written; `cityLeft` is how long the
-- city still pulls down, if the next turn goes up.
local function step(runner: Runner, player: Player, deltaTime: number, still: boolean, run: GravityConfig.RunConfig?, cityUp: boolean, cityLeft: number, fieldTime: number)
	local isSelf = player == Players.LocalPlayer
	local root, now = runner.root, os.clock()
	local velocity = root.AssemblyLinearVelocity
	local field = LocalField.of(player, fieldTime)
	local floorUp = stand(runner, field, velocity, deltaTime)
	local onWall = field ~= nil and field.kind == "VECTOR"
	local isUp = if field then not onWall and field.pull.Y > 0 else cityUp
	local stable = field == nil and WorldRegistry.isStable(root.Position)
	local flat = velocity - floorUp * velocity:Dot(floorUp)
	local state = tostring(root:GetAttribute("GT_State"))
	local hold = root:GetAttribute("GT_HoldPoint")
	local vaults = state == "FREE" and typeof(hold) == "Vector3" and hold ~= Vector3.zero
	local control = GearStats.clean("CargoControl", root:GetAttribute(GearStats.Limits.CargoControl.attribute))
	local grounded = state == "GROUNDED"
	local cycles = run ~= nil and run.Cycle

	local ease = 1 - math.exp(-14 * deltaTime)
	runner.pull += ((flat - runner.last) / math.max(deltaTime, 1 / 240) - runner.pull) * ease
	runner.last = flat
	local wasUp = runner.air
	runner.air = if grounded then 0 else runner.air + deltaTime

	-- A floor again: how hard, from the last moments in the air.
	if state == "FREE" then
		runner.fall = math.max(-velocity:Dot(floorUp), runner.fall - 150 * deltaTime)
	elseif grounded and runner.state == "FREE" then
		local dip = math.max(StrideRules.dip(runner.fall, if control < 1 then 1 else 0), if wasUp > LONG_AIR and not onWall then LONG_DIP else 0)
		if dip > 0 then
			runner.landedAt, runner.landed = now, dip
			puff(root.Position - floorUp * 2.9, math.ceil(4 + 14 * dip))
			Footsteps.land(root, isSelf, dip / StrideRules.MAX_DIP)
			if isSelf and dip > 0.2 then
				Nudge.dip(dip / StrideRules.MAX_DIP)
			end
		end
		runner.fall = 0
	else
		runner.fall = 0
	end
	if vaults and runner.vaulting == 0 then
		if isSelf then
			Chimes.play("VAULT")
		end
		puff(hold :: Vector3, 5) -- dust off the rail, under the hand
	end
	runner.state = state

	local sprint = if run and grounded then GroundRun.sprintShare(flat.Magnitude, control, run) else 0
	runner.sprint = towards(runner.sprint, sprint, 7, deltaTime)
	runner.vaulting = towards(runner.vaulting, if vaults then 1 else 0, if vaults then 26 else 12, deltaTime)
	runner.room = towards(runner.room, if isSelf and grounded and not onWall and not hasRoom(runner, flat.Magnitude) then 0 else 1, 24, deltaTime)
	-- In the air: a leap while the ground pulls, a flight where the sky does.
	local free = state == "FREE" and not vaults
	local flies = isUp and not stable
	local carried = free and flies and cycles and runner.air > RISE_AFTER
	runner.floats = free and cycles and not onWall and (carried or runner.floats or runner.air > FALL_AFTER)
	runner.rising = towards(runner.rising, if runner.floats then 1 else 0, if grounded then 16 elseif carried then 7 else 5, deltaTime)
	local mode = player:GetAttribute(StabilizerRules.MODE)
	runner.loose = towards(runner.loose, if mode == "ON" or mode == nil then 0 else 1, 5, deltaTime)
	runner.sink += ((if runner.floats then math.max(-velocity:Dot(floorUp), 0) else 0) - runner.sink) * (1 - math.exp(-6 * deltaTime))
	runner.rise = StrideRules.rise(seatOf(runner) * flat, runner.air, runner.loose, if still then 0 else now, runner.sink)
	if carried and not runner.rose then
		runner.rose = true
		Audio.at("ASCEND", root.Position, isSelf)
	elseif not carried and (grounded or not flies) then
		runner.rose = false
	end
	-- Over the head: only while the server says that this is the lift without the module, and by its time, so nobody can see
	-- it twice or at another moment. Who wants little motion sees the same lift with a short bow.
	local rawAt = player:GetAttribute(StabilizerRules.RAW_AT)
	local tumble = if mode == "RAW" and type(rawAt) == "number" and fieldTime >= rawAt then StabilizerRules.tumble(fieldTime - rawAt) else nil
	if tumble and not tumble.over and tumble.turn > 0.02 and runner.tumbledAt ~= rawAt then
		runner.tumbledAt = rawAt :: number
		Audio.at("TUMBLE", root.Position, isSelf)
	end
	if tumble and still then
		tumble = { turn = math.rad(14) * tumble.tuck, tuck = tumble.tuck * 0.2, reach = tumble.reach * 0.4, over = tumble.over }
	end
	runner.tumble = tumble
	runner.flying = towards(runner.flying, if free and (flies or not cycles) and runner.air > FLIGHT_AFTER and not still then 1 else 0, if grounded then 16 else 7, deltaTime)
	runner.leaping = towards(runner.leaping, if free and cycles and not flies and not runner.floats and runner.air > LEAP_AFTER then 1 else 0, if grounded then 20 else 15, deltaTime)
	runner.giving = towards(runner.giving, if isSelf and now < giveUntil then 1 else 0, 16, deltaTime)
	local cargo = runner.character:FindFirstChild("CarriedCargo")
	if cargo and runner.loaded == 0 then
		Audio.at("CARGO_TAKE", root.Position, isSelf)
	end
	runner.loaded = towards(runner.loaded, if cargo then 1 else 0, 8, deltaTime)

	local seat = seatOf(runner)
	local dashUntil = root:GetAttribute("GT_DashUntil")
	local dashes = type(dashUntil) == "number" and fieldTime < dashUntil and dashUntil - fieldTime < 1
	if dashes and math.abs(dashUntil :: number - runner.dashUntil) > 0.3 then
		runner.dashUntil = dashUntil :: number
		burst(runner, isSelf, seat)
	end
	runner.dashing = towards(runner.dashing, if dashes then (if still then 0.35 else 1) else 0, if dashes then 30 else 9, deltaTime)
	local struck = player:GetAttribute("StrikeAt")
	if not isSelf and type(struck) == "number" and struck ~= runner.struck then
		if runner.struck > 0 or fieldTime - struck < 0.5 then
			runner.strikeAt, runner.hand = now, -runner.hand
		end
		runner.struck = struck
	end
	local swing = math.clamp((now - runner.strikeAt) / STRIKE_SECONDS, 0, 1)
	local strike = if swing < 1 then math.sin(math.pi * swing ^ 0.55) * (if still then 0.6 else 1) else 0
	local edge = HookLook.edgeOf(player)
	if edge then
		runner.hang = StrideRules.hang(seat * (edge - root.Position))
	end
	runner.hanging = towards(runner.hanging, if edge then 1 else 0, if edge then 24 else 11, deltaTime)
	-- Under a trolley: the body looks along the line, whichever way the root is turned.
	local lineWay, lineSpeed = SkyLook.rideOf(player, root)
	if lineWay then
		if runner.gliding < 0.05 then
			runner.glideWay = lineWay
		end
		local turning = runner.glideWay:Lerp(lineWay, 1 - math.exp(-11 * deltaTime)) + lineWay:Cross(Vector3.yAxis) * 0.002 -- it has to turn round on one side
		runner.glideWay = turning.Unit
		runner.glide = StrideRules.glide(seat * runner.glideWay, if still then Vector3.zero else seat * runner.pull, GravityConfig.Line.Hang - TROLLEY_BAR, math.clamp(lineSpeed / GravityConfig.Line.Fast, 0, 1))
	end
	runner.gliding = towards(runner.gliding, if lineWay then 1 else 0, if lineWay then 13 else 9, deltaTime)

	-- The harness: the hand brings the clip to the ring. With gravity DOWN it lets go of it again, with gravity UP it stays.
	local latch = HarnessLook.holdOf(player)
	if latch and latch.reach > 0 then
		local shoulder = root.CFrame:PointToWorldSpace(Vector3.new(1.2, 0.8, 0))
		local grip = latch.ring:Lerp(root.CFrame:PointToWorldSpace(Vector3.new(0, -0.6, 0)), 0.46 * math.clamp(latch.locked / 0.35, 0, 1)) -- first the ring, then the middle of the strap
		runner.latchAim = seat * (grip - shoulder)
	end
	local reaches = latch ~= nil and latch.reach > 0 and (isUp and not stable or latch.locked < 0.55)
	runner.latching = towards(runner.latching, if reaches then 1 else 0, if reaches then 26 else 9, deltaTime)
	runner.drifting = towards(runner.drifting, if state == "ANCHORED" and isUp and not stable then 1 else 0, 6, deltaTime)
	runner.patting = if latch and not still then math.sin(math.pi * latch.pat) else 0

	-- The steps: by the ground that was covered, and backwards for somebody who walks backwards.
	local speed = flat.Magnitude / runner.size
	local way = seat * flat
	local back = way.Z > 0.35 * way.Magnitude
	runner.run = towards(runner.run, if grounded and cycles then math.clamp((speed - 2) / 5, 0, 1) else 0, if grounded then 15 else 18, deltaTime)
	runner.lead = towards(runner.lead, if speed < 3 then 0 elseif back then math.clamp(math.atan2(way.X, way.Z), -MAX_LEAD, MAX_LEAD) else math.clamp(math.atan2(-way.X, -way.Z), -MAX_LEAD, MAX_LEAD), 14, deltaTime)

	-- Dust under the feet of somebody who sprints, starts, or stops.
	if grounded then
		local before = runner.phase
		runner.phase = RunCycle.advance(before, (if back then -1 else 1) * speed * deltaTime, speed)
		local foot = if back then nil else RunCycle.footfall(before, runner.phase)
		if foot then
			runner.first = foot
		end
		if foot or back and RunCycle.footfall(runner.phase, before) then
			Footsteps.step(root, isSelf, runner.sprint)
		end
		if foot and runner.sprint > 0.25 then
			puff(root.Position + seat:Inverse() * Vector3.new(foot * 0.5, -2.9, 0.3), 2)
		elseif runner.pull.Magnitude > SKID_PULL and flat.Magnitude > SKID_SPEED and now >= runner.puffAt then
			runner.puffAt = now + SKID_PAUSE
			puff(root.Position - floorUp * 2.9, 3)
			if isSelf and runner.pull:Dot(flat) < -0.4 * runner.pull.Magnitude * flat.Magnitude then -- a brake, not a start
				Audio.play("SKID")
			end
		end
	end
	local windy = (runner.dashing > 0.3 or (runner.flying > 0.5 or runner.gliding > 0.5) and velocity.Magnitude > WIND_SPEED) and not still and (isSelf or Quality.getLook().extras)
	for _, trail in runner.wind do
		trail.Enabled = windy
	end

	local dip = if still then 0 else runner.landed * dipAt(now - runner.landedAt)
	local left = if field then (if field.coming.Y > 0.5 and field.pull.Y < 0 then field.remaining else math.huge) elseif stable then math.huge else cityLeft
	if grounded and not still and left < BRACE_SECONDS then
		dip = math.max(dip, BRACE_DIP * (1 - left / BRACE_SECONDS))
	end
	local share = if still then 0.35 else 1
	local held = edge ~= nil or state == "ANCHORED" or state == "RIDING" or state == "RECOVERING" or state == "GLIDING"
	CargoSway.step(runner.sway, cargo, seat * runner.pull * share, dip, deltaTime)
	local motion: StrideRules.Motion = {
		velocity = seat * velocity,
		pull = if held then Vector3.zero else seat * runner.pull * share,
		run = runner.run * share,
		sprint = runner.sprint * share,
		flying = if cycles then 0 else runner.flying,
		rising = runner.rising,
		leaping = runner.leaping,
		vaulting = runner.vaulting,
		dip = dip,
		giving = runner.giving,
		loaded = if held then 0 else runner.loaded,
	}
	local any = runner.rising + runner.latching + runner.drifting + runner.patting + runner.run + runner.leaping + runner.hanging + runner.gliding + runner.sprint + runner.flying + runner.vaulting + runner.giving + motion.loaded + dip + runner.dashing + strike
	if any > 0.01 or motion.pull.Magnitude > 4 or runner.body then
		local cycle = RunCycle.pose(runner.phase, speed, runner.sprint, motion.loaded, if still then 1 else 0)
		apply(runner, StrideRules.pose(motion), cycle, StrideRules.leap(velocity:Dot(floorUp), flat.Magnitude), runner.run * (1 - math.max(runner.vaulting, runner.hanging, runner.gliding)), strike)
	else
		rest(runner)
	end
	if isSelf then
		local wanted = if still then 0 else StrideRules.field(velocity.Magnitude, runner.sprint, math.max(runner.flying, runner.hanging, runner.gliding)) + (if dashes then DASH_FIELD else 0)
		wide = towards(wide, wanted, if dashes then 13 else 4, deltaTime)
	end
end

-- This player's avatar strikes. The others see it when the server says so.
function Stride.strike()
	local runner = runners[Players.LocalPlayer]
	if runner then
		runner.strikeAt, runner.hand = os.clock(), -runner.hand
	end
end

-- The hands of this player's avatar are held out for a moment: something is handed over.
function Stride.give(seconds: number)
	giveUntil = os.clock() + seconds
end

-- The box on this player's back took a landing that was too hard for it.
function Stride.jolt()
	local runner = runners[Players.LocalPlayer]
	if runner then
		CargoSway.kick(runner.sway)
	end
end

function Stride.start()
	newPuffs()
	local camera = workspace.CurrentCamera
	usualField = if camera and camera.CameraType == Enum.CameraType.Custom then camera.FieldOfView else 70
	Players.PlayerRemoving:Connect(function(player)
		runners[player] = nil
	end)
	RunService.PreSimulation:Connect(function(deltaTime)
		if deltaTime <= 0 then
			return
		end
		local view = workspace.CurrentCamera
		local eye = if view then view.CFrame.Position else Vector3.zero
		local still, everybody, run = GuiService.ReducedMotionEnabled, Quality.getLevel() ~= "LOW", GravityConfig.run()
		local fieldTime = DisplayClock.now()
		local clock = GravityState.resolve(fieldTime)
		local isUp = clock ~= nil and clock.phase == "UP"
		local cityLeft = if clock and not isUp then clock.remaining else math.huge
		for _, player in Players:GetPlayers() do
			local isSelf = player == Players.LocalPlayer
			local runner = if isSelf or everybody then runnerOf(player) else runners[player]
			if runner == nil then
				continue
			elseif isSelf or (everybody and (runner.root.Position - eye).Magnitude < SEEN_FROM) then
				step(runner, player, deltaTime, still, run, isUp, cityLeft, fieldTime)
			else
				rest(runner)
				for _, trail in runner.wind do
					trail.Enabled = false
				end
			end
		end
	end)
	RunService:BindToSimulation(function()
		for _, runner in runners do
			for _, joint in runner.joints do
				if (joint.turn or joint.written) and joint.joint.Parent then
					put(joint)
				end
			end
		end
	end)
	-- The usual camera only: a look (Vista) and the first screen have fields of their own.
	RunService:BindToRenderStep(FIELD_STEP, Enum.RenderPriority.Camera.Value + 1, function()
		local view = workspace.CurrentCamera
		if view and view.CameraType == Enum.CameraType.Custom and not Vista.isPlaying() and math.abs(view.FieldOfView - usualField - wide - TurnWave.swell()) > 0.02 then
			view.FieldOfView = usualField + wide + TurnWave.swell()
		end
	end)
end

return Stride
