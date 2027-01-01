--!strict
-- FirstLesson: what the agent of Station Square does while the server runs the lesson of the stabilizer (server/Adventure/
-- Lesson, board GT-R03-FEEL-02): says one short line for a part of it, points, and holds out the module, which glides from
-- the palm to the belt and is the one on the belt from the moment the server has given it. Pictures and words on this
-- screen only: nothing here moves the player, turns the camera or decides what comes next.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Town = ReplicatedStorage:WaitForChild("GravityTown")
local AscensionRules = require(Town:WaitForChild("AscensionRules"))
local StabilizerRules = require(Town:WaitForChild("StabilizerRules"))
local ArtRig = require(script.Parent.ArtRig)
local Audio = require(script.Parent.Audio)
local Citizens = require(script.Parent.Citizens)
local Courier = require(script.Parent.Courier)
local Dialogue = require(script.Parent.Dialogue)
local Townsfolk = require(script.Parent.Townsfolk)

local AGENT = "Mentor"
local PALM = Vector3.new(-1.51, 3.5, -1.34) -- of the left hand, from the feet (tools/blender/agents.py, mentor)
local BUCKLE = CFrame.new(0, 0, -0.685) -- the same place as in server/GearArt
local HELD_SIZE = 1.3 -- in the hand it is a little larger than it will be worn, so that one sees what it is
local SEEN_STUDS = 110
local INVITE_STUDS, INVITE_AFTER = 30, 1.5
local KEPT_STUDS = 4 -- round the ring
local LINES: { [string]: string } = { RAW_WARN = "lesson.say.RAW", RAW_RISE = "lesson.say.TURN", EQUIP = "lesson.say.GIVE", STABLE_RISE = "lesson.say.STEER" }

local FirstLesson = {}

local module: ArtRig.Rig? = nil
local givenAt: number? = nil -- since when it has been on its way
local near = 0

-- Where the agent stands on this client, or nil.
local function agentOf(): BasePart?
	for _, origin in CollectionService:GetTagged("UptownFolk") do
		if origin:IsA("BasePart") and origin.Parent and origin.Parent.Name == AGENT then
			return origin
		end
	end
	return nil
end

-- Where the module sits on the belt of this player, or nil.
local function buckleOf(character: Model?): CFrame?
	local harness = character and character:FindFirstChild("GravityHarness")
	local origin = harness and harness:FindFirstChild("Origin")
	return if origin and origin:IsA("BasePart") then origin.CFrame * BUCKLE else nil
end

-- From the palm to the belt, `share` of the way: up a little, and it turns to face the same way as its wearer.
function FirstLesson.way(from: CFrame, to: CFrame, share: number): CFrame
	local eased = share * share * (3 - 2 * share)
	local lift = Vector3.yAxis * math.sin(math.pi * eased) * 0.9
	return from:Lerp(to, eased) + lift
end

local function putAway()
	if module then
		ArtRig.drop(module)
		module = nil
	end
	givenAt = nil
end

local function hear(data: any)
	local stage = data.stage
	if stage == "LEAVE" then
		Dialogue.hurry()
		return
	end
	local line = LINES[stage]
	if line and not data.replay then
		Dialogue.say(AGENT, line)
	end
	if stage == "RAW_WARN" or stage == "STABLE_WARN" then
		Townsfolk.receive(AGENT) -- the other hand points at the ring
	elseif stage == "EQUIP" and not data.replay then
		givenAt = os.clock()
		Audio.play("PASS")
	end
end

function FirstLesson.start()
	Courier.onNotice(function(kind, data)
		if kind == "LESSON" then
			hear(data)
		elseif kind == "ASCENSION" and data.event == "STEP" and data.id == "LIFT" then
			Townsfolk.gesture(AGENT)
			Dialogue.say(AGENT, "lesson.say.DONE")
		end
	end)
	RunService.PreRender:Connect(function(deltaTime)
		local snapshot = Courier.getSnapshot() :: any
		local state = if snapshot and snapshot.field then snapshot.field.ascension else nil
		local character = Players.LocalPlayer.Character
		local root = character and character.PrimaryPart
		local ring = AscensionRules.Steps[1].marks[1]
		Citizens.keep(if state and (state.lesson or state.id == "LIFT") then ring.at else nil, ring.radius + KEPT_STUDS) -- nobody strolls through it
		if state == nil or state.stabilizer ~= "NONE" or root == nil then
			putAway()
			return
		end
		local agent = agentOf()
		if agent == nil or (agent.Position - root.Position).Magnitude > SEEN_STUDS then
			putAway()
			return
		end
		-- The invitation: once, to somebody who stands there and has not stepped into the light yet.
		near = if state.lesson == nil and (root.Position - ring.at).Magnitude < INVITE_STUDS then near + deltaTime else 0
		if near > INVITE_AFTER then
			Dialogue.sayOnce(AGENT, "lesson.say.INVITE")
		end
		local rig = module or ArtRig.new("GearStabilizer", workspace)
		module = rig
		local palm = agent.CFrame * PALM
		local toPlayer = (root.Position - palm) * Vector3.new(1, 0, 1)
		local held = if toPlayer.Magnitude > 0.5 then CFrame.lookAt(palm, palm + toPlayer) else CFrame.new(palm)
		local buckle = buckleOf(character)
		local share = if givenAt and buckle then math.clamp((os.clock() - givenAt) / StabilizerRules.Lesson.Give, 0, 1) else 0
		if givenAt and os.clock() - givenAt > StabilizerRules.Lesson.Give + 4 then
			givenAt = nil -- it was broken off: back into the hand
		end
		ArtRig.place(rig, if share > 0 and buckle then FirstLesson.way(held, buckle, share) else held, HELD_SIZE + (1 - HELD_SIZE) * share)
	end)
end

return FirstLesson
