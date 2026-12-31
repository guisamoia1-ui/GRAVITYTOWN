--!strict
-- Reveal: the Orbital Reveal (GT-DPLAY07): something that was won stands before its owner for a moment, held by two orbits,
-- and then goes to where it is worn. One to three seconds, over the world and never over the way: one can walk on meanwhile.
-- It only ever follows the word of the server that the thing is theirs.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ArtRig = require(script.Parent.ArtRig)
local Audio = require(script.Parent.Audio)

type Kind = { asset: string, scale: number, wornAt: string, turn: CFrame }
local KINDS: { [string]: Kind } = {
	HOOK = { asset = "GearHook", scale = 2.3, wornAt = "RightHand", turn = CFrame.Angles(0, math.rad(90), 0) },
	ORBIT = { asset = "GearHarness", scale = 1.5, wornAt = "LowerTorso", turn = CFrame.identity },
}
local GOLD = Color3.fromRGB(255, 206, 118)
local GROW, STAY, GO = 0.55, 1.35, 0.5 -- seconds
local ORBIT_SCALE = 0.52

local Reveal = {}

local running = 0

function Reveal.isPlaying(): boolean
	return running > 0
end

local function smooth(share: number): number
	return share * share * (3 - 2 * share)
end

function Reveal.play(id: string)
	local kind = KINDS[id]
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if kind == nil or character == nil or not (root and root:IsA("BasePart")) then
		return
	end
	running += 1
	Audio.play("REVEAL")
	Audio.duck("MUSIC", 0.35, 3)
	local folder = Instance.new("Folder")
	folder.Name = "Reveal"
	folder.Parent = workspace
	local thing, rings = ArtRig.new(kind.asset, folder), { ArtRig.new("GuardianRing", folder), ArtRig.new("GuardianRing", folder) }
	local heart = Instance.new("Part")
	heart.Anchored, heart.Transparency, heart.Size = true, 1, Vector3.one
	heart.CanCollide, heart.CanQuery, heart.CanTouch = false, false, false
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Shadows = GOLD, 18, false
	light.Parent = heart
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(GOLD)
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
	sparks.Lifetime = NumberRange.new(0.5, 1)
	sparks.Speed = NumberRange.new(3, 9)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag, sparks.LightEmission, sparks.Rate = 2, 1, 26
	sparks.Parent = heart
	heart.Parent = folder
	local since, still = os.clock(), GuiService.ReducedMotionEnabled
	local burst = false
	local connection: RBXScriptConnection
	connection = RunService.PreRender:Connect(function()
		local age, camera = os.clock() - since, workspace.CurrentCamera
		if age > GROW + STAY + GO or not root:IsDescendantOf(workspace) or camera == nil then
			connection:Disconnect()
			for _, rig in { thing, rings[1], rings[2] } do
				ArtRig.drop(rig)
			end
			folder:Destroy()
			running -= 1
			return
		end
		local side = camera.CFrame.RightVector * Vector3.new(1, 0, 1)
		side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
		local float = root.Position + side * 3.4 + Vector3.new(0, 2.6 + (if still then 0 else math.sin(age * 3) * 0.14), 0)
		local worn = character:FindFirstChild(kind.wornAt)
		local home = if worn and worn:IsA("BasePart") then worn.Position else root.Position
		local grown = smooth(math.clamp(age / GROW, 0, 1))
		local leaving = smooth(math.clamp((age - GROW - STAY) / GO, 0, 1))
		local at = float:Lerp(home, leaving)
		local scale = grown * (1 - 0.72 * leaving)
		local spin = if still then 0.6 else age * 1.7
		ArtRig.place(thing, CFrame.new(at) * CFrame.Angles(0, spin, 0) * kind.turn, math.max(kind.scale * scale, 0.02))
		ArtRig.place(rings[1], CFrame.new(at) * CFrame.Angles(math.rad(24), spin * 2, math.rad(10)), math.max(ORBIT_SCALE * scale, 0.02))
		ArtRig.place(rings[2], CFrame.new(at) * CFrame.Angles(math.rad(-58), -spin * 1.6, math.rad(28)), math.max(ORBIT_SCALE * 0.84 * scale, 0.02))
		ArtRig.glow(rings[1], GOLD)
		heart.CFrame = CFrame.new(at)
		light.Brightness = 3 * scale
		if leaving > 0 and not burst then
			burst = true
			sparks.Rate = 0
			sparks:Emit(24)
		end
	end)
end

return Reveal
