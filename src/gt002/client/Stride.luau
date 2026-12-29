--!strict
-- Stride: how running, flying, vaulting and landing look. The body leans into a start, a stop and a corner, the knees give
-- after a fall, dust comes up under the feet, two threads of wind follow a flight and the field of view opens a little at
-- speed. A picture on this client: it reads the state the simulation keeps on an avatar and never writes to it.
--
-- The joints are posed on top of whatever animation plays: `Transform` is written after the Animator and before the
-- physics step (PreSimulation). It works on both kinds of joint, Motor6D and AnimationConstraint, and on R6 and R15; the
-- root part, which is what collides and what the server knows, stays where it is.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local GearStats = require(GravityLab:WaitForChild("GearStats"))
local GroundRun = require(GravityLab:WaitForChild("GroundRun"))
local StrideRules = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("StrideRules"))
local Chimes = require(script.Parent.Chimes)
local Quality = require(script.Parent.Quality)
local Vista = require(script.Parent.Vista)

type Joint = { joint: any, frame: CFrame, base: CFrame, written: CFrame? }
type Runner = {
	character: Model,
	root: BasePart,
	humanoid: Humanoid,
	joints: { [string]: Joint },
	lookAgainAt: number,
	last: Vector3,
	pull: Vector3,
	sprint: number,
	flying: number,
	vaulting: number,
	giving: number,
	loaded: number,
	air: number, -- seconds since the last floor
	fall: number, -- studs/s downwards, of the last moments in the air
	landedAt: number,
	landed: number, -- studs the knees give
	travelled: number,
	puffAt: number,
	wind: { Trail },
	state: string,
	posed: boolean,
}

-- The names of the joints of both kinds of avatar, and what they are here.
local NAMES = {
	Root = "root", RootJoint = "root", Waist = "waist",
	LeftShoulder = "leftArm", RightShoulder = "rightArm", ["Left Shoulder"] = "leftArm", ["Right Shoulder"] = "rightArm",
	LeftElbow = "leftElbow", RightElbow = "rightElbow",
	LeftHip = "leftLeg", RightHip = "rightLeg", ["Left Hip"] = "leftLeg", ["Right Hip"] = "rightLeg",
	LeftKnee = "leftKnee", RightKnee = "rightKnee", LeftAnkle = "leftAnkle", RightAnkle = "rightAnkle",
}
local SEEN_FROM = 95 -- studs from the camera, for the others
local LOOK_AGAIN_SECONDS = 0.5
local DIP_SECONDS = 0.28
local FLIGHT_AFTER = 0.2 -- seconds in the air; a kerb is no flight
local WIND_SPEED = 15
local SKID_PULL, SKID_SPEED, SKID_PAUSE = 75, 11, 0.13
local FIELD_STEP = "StrideField"
local FLAT = Vector3.new(1, 0, 1)

local Stride = {}

local runners: { [Player]: Runner } = {}
local giveUntil = 0
local usualField = 70
local field = 0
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
			joints[name] = { joint = joint, frame = joint.C0.Rotation, base = joint.Transform, written = nil }
		end
	end
	return joints
end

-- Turns a joint by `turn`, seen from the limb it hangs on, on top of the animation. Where no animation moves a joint its
-- Transform is still what was written here the last time: then the pose starts from the same base again and never adds up.
local function bend(joint: Joint?, turn: CFrame, calm: number)
	if joint == nil then
		return
	end
	local now = joint.joint.Transform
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
		if joint.written and joint.joint.Transform:FuzzyEq(joint.written, 1e-4) then
			joint.joint.Transform = joint.base
		end
		joint.written = nil
	end
end

local function apply(runner: Runner, pose: StrideRules.Pose)
	local joints, turn = runner.joints, CFrame.Angles
	runner.posed = true
	bend(joints.root, CFrame.new(0, -pose.drop, 0) * turn(pose.pitch, 0, pose.roll), 0)
	bend(joints.waist, turn(pose.chest, 0, 0), 0)
	bend(joints.leftArm, turn(pose.armPitch, 0, -pose.armSpread), pose.calm)
	bend(joints.rightArm, turn(pose.armPitch, 0, pose.armSpread), pose.calm)
	bend(joints.leftElbow, turn(pose.elbow, 0, 0), pose.calm)
	bend(joints.rightElbow, turn(pose.elbow, 0, 0), pose.calm)
	local thigh = pose.stance + pose.tuck + pose.knees - pose.trail
	bend(joints.leftLeg, turn(thigh, 0, pose.stanceRoll), 0)
	bend(joints.rightLeg, turn(thigh * (1 - 0.35 * runner.vaulting), 0, pose.stanceRoll), 0)
	local shin = -2 * pose.knees - 1.3 * pose.tuck
	bend(joints.leftKnee, turn(shin, 0, 0), 0)
	bend(joints.rightKnee, turn(shin, 0, 0), 0)
	bend(joints.leftAnkle, turn(pose.knees, 0, 0), 0)
	bend(joints.rightAnkle, turn(pose.knees, 0, 0), 0)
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
			character = character, root = root, humanoid = humanoid, joints = {}, lookAgainAt = 0, last = root.AssemblyLinearVelocity, pull = Vector3.zero,
			sprint = 0, flying = 0, vaulting = 0, giving = 0, loaded = 0, air = 0, fall = 0, landedAt = 0, landed = 0, travelled = 0, puffAt = 0,
			wind = newWind(root), state = "", posed = false,
		} :: Runner
		runners[player] = runner
	end
	local now, found = os.clock(), runner :: Runner
	local gone = found.joints.root == nil or found.joints.root.joint.Parent == nil or (found.joints.leftArm ~= nil and found.joints.leftArm.joint.Parent == nil)
	if gone and now >= found.lookAgainAt then -- the avatar's own body arrives later than its root
		found.lookAgainAt = now + LOOK_AGAIN_SECONDS
		found.joints = findJoints(character)
	end
	return found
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

local function step(runner: Runner, deltaTime: number, isSelf: boolean, still: boolean, run: GravityConfig.RunConfig?)
	local root, now = runner.root, os.clock()
	local velocity = root.AssemblyLinearVelocity
	local flat = velocity * FLAT
	local state = tostring(root:GetAttribute("GT_State"))
	local hold = root:GetAttribute("GT_HoldPoint")
	local vaults = state == "FREE" and typeof(hold) == "Vector3" and hold ~= Vector3.zero
	local control = GearStats.clean("CargoControl", root:GetAttribute(GearStats.Limits.CargoControl.attribute))
	local grounded = state == "GROUNDED"

	local ease = 1 - math.exp(-14 * deltaTime)
	runner.pull += ((flat - runner.last * FLAT) / math.max(deltaTime, 1 / 240) - runner.pull) * ease
	runner.last = velocity
	runner.air = if grounded then 0 else runner.air + deltaTime

	-- A floor again: how hard, from the last moments in the air.
	if state == "FREE" then
		runner.fall = math.max(-velocity.Y, runner.fall - 150 * deltaTime)
	elseif grounded and runner.state == "FREE" then
		local dip = StrideRules.dip(runner.fall, if control < 1 then 1 else 0)
		if dip > 0 then
			runner.landedAt, runner.landed = now, dip
			puff(root.Position - Vector3.new(0, 2.9, 0), math.ceil(4 + 14 * dip))
		end
		runner.fall = 0
	else
		runner.fall = 0
	end
	if vaults and runner.vaulting == 0 and isSelf then
		Chimes.play("VAULT")
	end
	runner.state = state

	local sprint = if run and grounded then GroundRun.sprintShare(flat.Magnitude, control, run) else 0
	runner.sprint = towards(runner.sprint, sprint, 7, deltaTime)
	runner.vaulting = towards(runner.vaulting, if vaults then 1 else 0, if vaults then 26 else 12, deltaTime)
	runner.flying = towards(runner.flying, if state == "FREE" and not vaults and runner.air > FLIGHT_AFTER and not still then 1 else 0, if grounded then 16 else 7, deltaTime)
	runner.giving = towards(runner.giving, if isSelf and now < giveUntil then 1 else 0, 16, deltaTime)
	runner.loaded = towards(runner.loaded, if runner.character:FindFirstChild("CarriedCargo") then 1 else 0, 8, deltaTime)

	-- Dust under the feet of somebody who sprints, starts, or stops.
	if grounded then
		local before = runner.travelled
		runner.travelled += flat.Magnitude * deltaTime
		local foot = StrideRules.footfall(before, runner.travelled)
		if foot and runner.sprint > 0.25 then
			puff(root.CFrame * Vector3.new(foot * 0.5, -2.9, 0.3), 2)
		elseif runner.pull.Magnitude > SKID_PULL and flat.Magnitude > SKID_SPEED and now >= runner.puffAt then
			runner.puffAt = now + SKID_PAUSE
			puff(root.Position - Vector3.new(0, 2.9, 0), 3)
		end
	end
	local windy = runner.flying > 0.5 and velocity.Magnitude > WIND_SPEED and not still and (isSelf or Quality.getLook().extras)
	for _, trail in runner.wind do
		trail.Enabled = windy
	end

	local seat = root.CFrame.Rotation:Inverse()
	local dip = if still then 0 else runner.landed * dipAt(now - runner.landedAt)
	local share = if still then 0.35 else 1
	local held = state == "ANCHORED" or state == "RIDING" or state == "RECOVERING"
	local motion: StrideRules.Motion = {
		velocity = seat * velocity,
		pull = if held then Vector3.zero else seat * runner.pull * share,
		sprint = runner.sprint * share,
		flying = runner.flying,
		vaulting = runner.vaulting,
		dip = dip,
		giving = runner.giving,
		loaded = if held then 0 else runner.loaded,
	}
	if runner.sprint + runner.flying + runner.vaulting + runner.giving + motion.loaded + dip > 0.01 or motion.pull.Magnitude > 4 then
		apply(runner, StrideRules.pose(motion))
	else
		rest(runner)
	end
	if isSelf then
		local wanted = if still then 0 else StrideRules.field(velocity.Magnitude, runner.sprint, runner.flying)
		field = towards(field, wanted, 4, deltaTime)
	end
end

-- The hands of this player's avatar are held out for a moment: something is handed over.
function Stride.give(seconds: number)
	giveUntil = os.clock() + seconds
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
		for _, player in Players:GetPlayers() do
			local isSelf = player == Players.LocalPlayer
			local runner = if isSelf or everybody then runnerOf(player) else runners[player]
			if runner == nil then
				continue
			elseif isSelf or (everybody and (runner.root.Position - eye).Magnitude < SEEN_FROM) then
				step(runner, deltaTime, isSelf, still, run)
			else
				rest(runner)
				for _, trail in runner.wind do
					trail.Enabled = false
				end
			end
		end
	end)
	-- The usual camera only: a look (Vista) and the first screen have fields of their own.
	RunService:BindToRenderStep(FIELD_STEP, Enum.RenderPriority.Camera.Value + 1, function()
		local view = workspace.CurrentCamera
		if view and view.CameraType == Enum.CameraType.Custom and not Vista.isPlaying() and math.abs(view.FieldOfView - usualField - field) > 0.02 then
			view.FieldOfView = usualField + field
		end
	end)
end

return Stride
