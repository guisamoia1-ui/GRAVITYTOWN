--!strict
-- Descent: THE LAST COUNTERWEIGHT, how somebody who chose the Undertow gets there. In the chamber of the great clock's
-- counterweights a keeper takes the official seal, a sign nobody mentions lights up, an old gate opens in the floor, and the
-- courier steps through: down a shaft of rails, wheels and iron, out of the warm light into the blue, until Downtown lies there.
--
-- It is a picture for this one player. The shaft is built here, far from the city, out of a few hundred plain parts, and is gone
-- afterwards; the figure that falls is a copy. The real avatar was put down at Dropgate by the server before any of this and
-- stands there, so nothing that happens on the way can lose it, and leaving in the middle changes nothing. It can be ended at
-- any moment. With reduced motion there is no fall, only two still pictures.

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("WorldRegistry"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Regions = require(GravityTown:WaitForChild("Regions"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))
local Chimes = require(script.Parent.Chimes)
local ShiftGuide = require(script.Parent.ShiftGuide)
local UiKit = require(script.Parent.UiKit)
local UptownArt = require(script.Parent.UptownArt)
local WardArt = require(script.Parent.WardArt)

local BASE = CFrame.new(300, 1500, 3200) -- of the chamber's floor; nothing of the city is near it
local HATCH, INNER = 9, 25 -- half the opening, and from the middle to the walls
local RING = 40 -- from one ring of the shaft to the next
local RINGS = 14
local DEPTH = RING * RINGS
local FALL_ACCELERATION, FALL_SPEED = 46, 92
local FALL_SECONDS = 7.4
local LEAP_SECONDS = 0.7
local OPEN_SECONDS = 1.1 -- the leaves of the gate
local HAND_OVER_SECONDS = 2.4 -- the seal goes to the keeper before the gate can be used
local WAIT_SECONDS = 14 -- whoever does not step through is taken along
local REVEAL_SECONDS = 4.4
local SILHOUETTE_SHARE = 0.6 -- of these for the city from afar; then where the courier stands
local STILL_SECONDS = 3.2
local PATIENCE_SECONDS = 10 -- for Dropgate to be drawn, after the fall
local STEP_NAME = "UptownDescent"

local WARM, COLD = Color3.fromRGB(255, 226, 190), Color3.fromRGB(176, 204, 255)
local IRON, BRASS, RUST = Color3.fromRGB(46, 48, 54), Color3.fromRGB(176, 132, 70), Color3.fromRGB(104, 62, 44)

type Joints = { [string]: { joint: any, frame: CFrame } }
type Scene = {
	folder: Folder,
	leaves: { { part: BasePart, home: CFrame, side: number } },
	sign: { BasePart }, -- lights up when the seal was handed over
	weight: Model, -- the last counterweight
	wheels: { { model: Model, home: CFrame, speed: number } },
	rising: { { model: Model, home: CFrame, speed: number } }, -- other weights, on their way up
	figure: Model?,
	joints: Joints,
	glow: PointLight, -- goes down with the courier, so that the walls are seen
	tint: ColorCorrectionEffect,
	wind: Sound,
}

local Descent = {}

-- The avatar already stands down there: whoever pushes a stick during the picture must not walk it over an edge unseen.
local CONTROLS = { { "InputContexts", "CharacterContext" }, { "GravityLabContext" } }

local scene: Scene? = nil
local playing = false
local skipped = false

function Descent.isPlaying(): boolean
	return playing
end

-- Straight to the bottom, as with the button.
function Descent.skip()
	skipped = playing
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- How far somebody has fallen, `t` seconds after the step. Pure.
function Descent.fallen(t: number): number
	local full = FALL_SPEED / FALL_ACCELERATION
	return if t < full then FALL_ACCELERATION * t * t / 2 else FALL_ACCELERATION * full * full / 2 + FALL_SPEED * (t - full)
end

local function part(parent: Instance, size: Vector3, frame: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local new = Instance.new("Part")
	new.Anchored, new.CanCollide, new.CanQuery, new.CanTouch = true, false, false, false
	new.CastShadow = false
	new.Shape = shape or Enum.PartType.Block
	new.Size, new.CFrame, new.Color, new.Material = size, BASE * frame, color, material
	new.TopSurface, new.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	new.Parent = parent
	return new
end

local function lamp(parent: Instance, frame: CFrame, color: Color3, bright: number, range: number)
	local glass = part(parent, Vector3.new(1.1, 2.4, 1.1), frame, color, Enum.Material.Neon)
	part(parent, Vector3.new(1.7, 0.4, 1.7), frame * CFrame.new(0, 1.4, 0), IRON, Enum.Material.Metal)
	part(parent, Vector3.new(1.7, 0.4, 1.7), frame * CFrame.new(0, -1.4, 0), IRON, Enum.Material.Metal)
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range, light.Shadows = color, bright, range, false
	light.Parent = glass
end

-- A wheel with teeth, that turns about the z axis of `frame`.
local function wheel(parent: Instance, frame: CFrame, radius: number, thick: number, color: Color3): Model
	local model = Instance.new("Model")
	model.Name = "Wheel"
	local hub = part(model, Vector3.new(thick * 1.5, radius * 0.5, radius * 0.5), frame * CFrame.Angles(0, math.rad(90), 0), BRASS, Enum.Material.Metal, Enum.PartType.Cylinder)
	model.PrimaryPart = hub
	local count = 14
	for i = 1, count do
		local turn = CFrame.Angles(0, 0, i / count * math.pi * 2)
		part(model, Vector3.new(radius * 0.47, radius * 0.17, thick), frame * turn * CFrame.new(0, radius * 0.92, 0), color, Enum.Material.CorrodedMetal)
		part(model, Vector3.new(radius * 0.16, radius * 0.16, thick * 0.8), frame * turn * CFrame.new(0, radius * 1.06, 0), color, Enum.Material.CorrodedMetal)
		if i % 2 == 0 then
			part(model, Vector3.new(radius * 0.09, radius * 0.75, thick * 0.6), frame * turn * CFrame.new(0, radius * 0.5, 0), color, Enum.Material.Metal)
		end
	end
	model.Parent = parent
	return model
end

-- A counterweight: iron plates between brass bands, on two chains that end in the dark above.
local function weight(parent: Instance, frame: CFrame, size: Vector3, color: Color3, chain: number): Model
	local model = Instance.new("Model")
	model.Name = "Counterweight"
	model.PrimaryPart = part(model, size, frame, color, Enum.Material.Metal)
	for i = -1, 1 do
		part(model, Vector3.new(size.X + 0.5, size.Y * 0.1, size.Z + 0.5), frame * CFrame.new(0, i * size.Y * 0.36, 0), BRASS, Enum.Material.Metal)
	end
	part(model, Vector3.new(size.X * 0.7, size.Y * 0.18, size.Z * 0.4), frame * CFrame.new(0, size.Y * 0.58, 0), IRON, Enum.Material.Metal)
	for _, side in { -1, 1 } do
		part(model, Vector3.new(0.45, chain, 0.45), frame * CFrame.new(side * size.X * 0.28, size.Y / 2 + chain / 2, 0), Color3.fromRGB(70, 66, 62), Enum.Material.DiamondPlate)
	end
	model.Parent = parent
	return model
end

local function mist(parent: Instance, frame: CFrame, color: Color3, rate: number)
	local source = part(parent, Vector3.new(INNER * 1.7, 1, INNER * 1.7), frame, color, Enum.Material.SmoothPlastic)
	source.Transparency = 1
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(color)
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 12), NumberSequenceKeypoint.new(1, 24) })
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(1, 1) })
	smoke.Lifetime, smoke.Rate, smoke.Speed = NumberRange.new(3, 5), rate, NumberRange.new(1, 4)
	smoke.Rotation, smoke.RotSpeed, smoke.LightInfluence = NumberRange.new(0, 360), NumberRange.new(-12, 12), 0.35
	smoke.EmissionDirection, smoke.SpreadAngle = Enum.NormalId.Top, Vector2.new(40, 40)
	smoke.Parent = source
	smoke:Emit(rate * 2)
end

-- Eight walls with their beams, from `top` down over `high` studs. `share` says how deep this is, 0 to 1.
local function shaftRing(parent: Instance, top: number, high: number, share: number)
	local wide = 2 * INNER * math.tan(math.rad(22.5))
	local stone = Color3.fromRGB(84, 58, 46):Lerp(Color3.fromRGB(50, 60, 78), smooth(share * 1.3))
	for i = 0, 7 do
		local turn = CFrame.Angles(0, math.rad(i * 45), 0)
		part(parent, Vector3.new(wide + 1.6, high, 2), turn * CFrame.new(0, top - high / 2, -INNER - 1), stone:Lerp(Color3.new(), (i % 2) * 0.12), if share < 0.3 then Enum.Material.Brick else Enum.Material.Slate)
		part(parent, Vector3.new(wide + 1.2, 1.6, 1.8), turn * CFrame.new(0, top - 1, -INNER + 0.6), IRON, Enum.Material.Metal)
		part(parent, Vector3.new(1.4, high, 1.4), turn * CFrame.Angles(0, math.rad(22.5), 0) * CFrame.new(0, top - high / 2, -INNER / math.cos(math.rad(22.5)) + 1.4), RUST:Lerp(IRON, share), Enum.Material.CorrodedMetal)
	end
end

local function gantry(parent: Instance, y: number, turn: number, reach: number)
	local frame = CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, y, -INNER)
	part(parent, Vector3.new(9, 0.7, reach), frame * CFrame.new(0, 0, reach / 2), Color3.fromRGB(74, 66, 60), Enum.Material.DiamondPlate)
	for _, side in { -1, 1 } do
		part(parent, Vector3.new(0.4, 0.4, reach), frame * CFrame.new(side * 4.3, 3.2, reach / 2), BRASS, Enum.Material.Metal)
		part(parent, Vector3.new(0.7, 1.4, reach), frame * CFrame.new(side * 4.1, -0.9, reach / 2), IRON, Enum.Material.Metal)
		for i = 0, 3 do
			part(parent, Vector3.new(0.35, 3.4, 0.35), frame * CFrame.new(side * 4.3, 1.6, 0.6 + i * (reach - 1.2) / 3), IRON, Enum.Material.Metal)
		end
		part(parent, Vector3.new(0.7, reach * 0.9, 0.7), frame * CFrame.new(side * 3.6, -reach * 0.32, reach * 0.32) * CFrame.Angles(math.rad(45), 0, 0), IRON, Enum.Material.Metal)
	end
end

-- A copy of the courier as they are now, with what they wear. Without one the shaft is seen through their own eyes.
local function figureOf(folder: Folder): (Model?, Joints)
	local joints: Joints = {}
	local character = Players.LocalPlayer.Character
	if character == nil then
		return nil, joints
	end
	local could = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = could
	local root = copy:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return nil, joints
	end
	for _, item in copy:GetDescendants() do
		if item:IsA("LuaSourceContainer") or item:IsA("Sound") or item:IsA("Animator") or item:IsA("InputContext") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.CanCollide, item.CanQuery, item.CanTouch, item.Anchored = false, false, false, false
			item.LocalTransparencyModifier = 0
		elseif item:IsA("AnimationConstraint") or (item:IsA("Motor6D") and joints[item.Name] == nil) then
			joints[item.Name] = { joint = item, frame = (item :: any).C0.Rotation } -- newer avatars have the first kind
		end
	end
	root.Anchored = true
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.EvaluateStateMachine = false
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	copy.Name = "Falling"
	copy.Parent = folder
	return copy, joints
end

-- Builds the chamber and the shaft. Called while the choice is on the screen, so that nobody waits for it.
function Descent.prepare()
	if scene then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "LastCounterweight"
	folder.Parent = workspace

	-- The chamber: warm brick, a great wheel, and in its floor a gate of two leaves with a sign on it.
	for i = 0, 3 do
		local turn = CFrame.Angles(0, math.rad(i * 90), 0)
		local reach = INNER + 4 - HATCH
		part(folder, Vector3.new(HATCH * 2 + reach * 2, 1.4, reach), turn * CFrame.new(0, -0.7, -HATCH - reach / 2), Color3.fromRGB(84, 68, 58), Enum.Material.Cobblestone)
		part(folder, Vector3.new(HATCH * 2 + 2.4, 0.5, 1.2), turn * CFrame.new(0, 0.1, -HATCH - 0.6), BRASS, Enum.Material.Metal)
	end
	shaftRing(folder, 34, 34, 0)
	part(folder, Vector3.new(INNER * 2.4, 1, INNER * 2.4), CFrame.new(0, 34, 0), Color3.fromRGB(40, 32, 28), Enum.Material.WoodPlanks)
	for i = 0, 3 do
		lamp(folder, CFrame.Angles(0, math.rad(45 + i * 90), 0) * CFrame.new(0, 11, -INNER + 2.4), Color3.fromRGB(255, 190, 110), 0.6, 30)
	end
	local wheels = {}
	local function addWheel(frame: CFrame, radius: number, thick: number, speed: number, color: Color3)
		local model = wheel(folder, frame, radius, thick, color)
		table.insert(wheels, { model = model, home = model:GetPivot(), speed = speed })
	end
	addWheel(CFrame.new(-6, 15, -INNER + 3), 9, 1.6, 0.25, Color3.fromRGB(96, 74, 52))
	addWheel(CFrame.new(8.2, 23, -INNER + 3.4), 5, 1.4, -0.45, BRASS)
	for _, x in { -13, 14, 17 } do
		part(folder, Vector3.new(34, 1.3, 1.3), CFrame.new(x, 17, -INNER + 1.6) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(150, 98, 60), Enum.Material.Metal, Enum.PartType.Cylinder)
	end

	local leaves, sign = {}, {}
	for _, side in { -1, 1 } do
		local function onLeaf(size: Vector3, frame: CFrame, color: Color3, material: Enum.Material, glows: boolean?)
			local new = part(folder, size, frame, color, material)
			table.insert(leaves, { part = new, home = new.CFrame, side = side })
			if glows then
				table.insert(sign, new)
			end
		end
		onLeaf(Vector3.new(HATCH, 0.8, HATCH * 2), CFrame.new(side * HATCH / 2, -0.5, 0), Color3.fromRGB(66, 58, 54), Enum.Material.DiamondPlate)
		onLeaf(Vector3.new(0.5, 0.95, HATCH * 2), CFrame.new(side * 0.3, -0.5, 0), IRON, Enum.Material.Metal)
		-- Half of a weight on its beam, with an arrow that points down: together the sign of the Undertow.
		local dull = Color3.fromRGB(92, 66, 50)
		onLeaf(Vector3.new(5.6, 0.1, 1), CFrame.new(side * 2.9, -0.04, -6), dull, Enum.Material.Metal, true)
		onLeaf(Vector3.new(1, 0.1, 2.6), CFrame.new(side * 5.2, -0.04, -4.3), dull, Enum.Material.Metal, true)
		onLeaf(Vector3.new(0.8, 0.1, 11), CFrame.new(side * 0.5, -0.04, 0), dull, Enum.Material.Metal, true)
		onLeaf(Vector3.new(1.2, 0.1, 5.6), CFrame.new(side * 2.3, -0.04, 3.6) * CFrame.Angles(0, math.rad(side * -45), 0), dull, Enum.Material.Metal, true)
		onLeaf(Vector3.new(3.4, 0.1, 1), CFrame.new(side * 1.8, -0.04, 7), dull, Enum.Material.Metal, true)
	end

	-- The shaft.
	for ring = 0, RINGS - 1 do
		local share = ring / (RINGS - 1)
		shaftRing(folder, -1.4 - ring * RING, RING, share)
		local color = Color3.fromRGB(255, 184, 104):Lerp(Color3.fromRGB(120, 176, 255), smooth(share * 1.5))
		for side = 0, 1 do
			lamp(folder, CFrame.Angles(0, math.rad(ring * 45 + side * 180), 0) * CFrame.new(0, -14 - ring * RING, -INNER + 2.2), color, if ring == 0 then 0.5 else 2.4 + 2.2 * share, if ring == 0 then 24 elseif ring == 1 then 46 else 60) -- the first ones leave the chamber dim
		end
	end
	for i = 0, 3 do -- the rails of the weights
		for _, side in { -1.2, 1.2 } do
			part(folder, Vector3.new(0.6, DEPTH, 1), CFrame.Angles(0, math.rad(i * 90 + 22), 0) * CFrame.new(side, -DEPTH / 2, -INNER + 1.4), Color3.fromRGB(118, 112, 108), Enum.Material.Metal)
		end
	end
	for i, angle in { 58, 66, 148, 236, 243, 251, 330 } do
		local thick = 1 + i % 3 * 0.5
		part(folder, Vector3.new(DEPTH, thick, thick), CFrame.Angles(0, math.rad(angle), 0) * CFrame.new(0, -DEPTH / 2, -INNER + 1.2) * CFrame.Angles(0, 0, math.rad(90)), if i % 2 == 0 then RUST else Color3.fromRGB(134, 92, 58), Enum.Material.Metal, Enum.PartType.Cylinder)
	end
	for i, entry in { { -52, 40, 17 }, { -96, 205, 14 }, { -150, 300, 18 }, { -204, 130, 15 }, { -262, 20, 18 }, { -330, 230, 16 }, { -396, 95, 18 }, { -470, 300, 15 } } do
		gantry(folder, entry[1], entry[2], entry[3])
		if i % 2 == 0 then
			addWheel(CFrame.Angles(0, math.rad(entry[2] + 150), 0) * CFrame.new(0, entry[1] - 18, -INNER + 3), 8 + i % 3 * 2, 1.8, if i % 4 == 0 then 0.7 else -0.5, RUST:Lerp(IRON, i / 8))
		end
	end
	local rising = {}
	for i, entry in { { -120, 22, 12 }, { -240, 112, 16 }, { -350, 202, 10 }, { -430, 292, 14 } } do
		local model = weight(folder, CFrame.Angles(0, math.rad(entry[2]), 0) * CFrame.new(0, entry[1], -INNER + 7), Vector3.new(6, 9, 5), IRON:Lerp(RUST, i / 5), 90)
		table.insert(rising, { model = model, home = model:GetPivot(), speed = entry[3] })
	end
	mist(folder, CFrame.new(0, -190, 0), Color3.fromRGB(150, 160, 178), 14)
	mist(folder, CFrame.new(0, -340, 0), Color3.fromRGB(120, 146, 188), 18)
	mist(folder, CFrame.new(0, -500, 0), Color3.fromRGB(104, 138, 196), 26)
	mist(folder, CFrame.new(0, -DEPTH, 0), Color3.fromRGB(90, 126, 190), 30)

	-- The keeper, who takes the seal, stands where the light is.
	task.spawn(function()
		local ok, meshes = pcall(UptownArt.getMeshes, "TownsfolkSimple")
		for _, mesh in if ok and folder.Parent then meshes else {} do
			if mesh.Name == "Person0" then
				local keeper = mesh:Clone()
				keeper.CFrame = BASE * CFrame.new(-12.6, 0, 4) * CFrame.Angles(0, math.rad(-100), 0) * CFrame.new(mesh.Position)
				keeper.Parent = folder
			end
		end
	end)

	local tint = Instance.new("ColorCorrectionEffect")
	tint.Name, tint.Enabled = "Descent", false
	tint.Parent = Lighting
	local wind = Instance.new("Sound")
	wind.Name = "DescentWind"
	wind.SoundId = "rbxasset://sounds/action_falling.ogg"
	wind.Looped, wind.Volume = true, 0
	wind.Parent = SoundService
	local figure, joints = figureOf(folder)
	local glow = Instance.new("PointLight")
	glow.Brightness, glow.Range, glow.Shadows = 0.9, 50, false
	local holder = part(folder, Vector3.one, CFrame.new(0, 8, 0), IRON, Enum.Material.Metal)
	holder.Name, holder.Transparency = "Glow", 1
	glow.Parent = holder
	scene = {
		folder = folder,
		leaves = leaves,
		sign = sign,
		weight = weight(folder, CFrame.new(0, 19, 0), Vector3.new(9, 11, 9), Color3.fromRGB(86, 82, 84), 70),
		wheels = wheels,
		rising = rising,
		figure = figure,
		joints = joints,
		glow = glow,
		tint = tint,
		wind = wind,
	}
end

-- It is not needed after all, or not any more.
function Descent.discard()
	if scene and not playing then
		scene.folder:Destroy()
		scene.tint:Destroy()
		scene.wind:Destroy()
		scene = nil
	end
end

local function turnJoint(now: Scene, name: string, turn: CFrame)
	local entry = now.joints[name]
	if entry then
		entry.joint.Transform = entry.frame:Inverse() * turn * entry.frame
	end
end

-- How a courier falls: arms wide against the wind, the legs behind; `share` goes from standing (0) to falling (1).
local function pose(now: Scene, share: number, clock: number)
	local sway = math.sin(clock * 5.2) * 0.12
	for _, side in { "Left", "Right" } do
		local sign = if side == "Left" then -1 else 1
		turnJoint(now, `{side}Shoulder`, CFrame.Angles(math.rad(-20) * share + sway * share * sign, 0, math.rad(sign * 118) * share))
		turnJoint(now, `{side}Elbow`, CFrame.Angles(math.rad(28) * share + sway * share, 0, 0))
		turnJoint(now, `{side}Hip`, CFrame.Angles(math.rad(-34) * share - sway * share * sign, 0, math.rad(sign * 14) * share))
		turnJoint(now, `{side}Knee`, CFrame.Angles(math.rad(-48 - sign * 14) * share, 0, 0))
	end
	turnJoint(now, "Neck", CFrame.Angles(math.rad(-26) * share, 0, 0))
end

local function light(now: Scene, on: number)
	for _, piece in now.sign do
		piece.Material = if on > 0.02 then Enum.Material.Neon else Enum.Material.Metal
		piece.Color = Color3.fromRGB(92, 66, 50):Lerp(Color3.fromRGB(255, 96, 40), on)
	end
end

-- Where the camera of the game takes over: behind the avatar that stands at Dropgate, with the market street ahead and
-- nothing in between.
local function standing(): (CFrame, Vector3)
	local root = LocalAvatar.getRoot()
	local pad = WorldRegistry.resolveCheckpoint(Regions.List.DOWNTOWN.checkpoint)
	local at = if root then root.Position elseif pad then pad.part.Position + Vector3.new(0, 3, 0) else Vector3.zero
	local eye = at + Vector3.new(0, 1.5, 0)
	return CFrame.lookAt(eye + Vector3.new(-11.6, 3.4, 3.4), eye), at
end

-- The first sight of Downtown: its bridges and houses between the rocks of the chasm, still sinking.
local REVEAL_FROM = CFrame.lookAt(Vector3.new(172, -112, 232), Vector3.new(420, -300, -120))
local REVEAL_TO = CFrame.lookAt(Vector3.new(190, -176, 214), Vector3.new(400, -306, -90))

-- Plays it, then calls `done`. Everything is given back in any case, also when something breaks.
function Descent.play(done: () -> ())
	if playing then
		return
	end
	Descent.prepare()
	local now = scene :: Scene
	local camera = workspace.CurrentCamera
	playing = true
	local still = GuiService.ReducedMotionEnabled
	local field = camera.FieldOfView
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local hidden: { ScreenGui } = {}
	local touch = GuiService.TouchControlsEnabled
	local held: { InputContext } = {}

	local gui = Instance.new("ScreenGui")
	gui.Name = "Descent"
	gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = false, true, 30
	gui.ClipToDeviceSafeArea = false
	local black = Instance.new("Frame")
	black.Name = "Black"
	black.AnchorPoint, black.Position, black.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, 240, 1, 160)
	black.BackgroundColor3, black.BorderSizePixel, black.ZIndex = Color3.fromRGB(10, 13, 19), 0, 1
	black.Parent = gui
	for _, top in { true, false } do -- two bars, as in a cinema
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, if top then 0 else 1)
		bar.Position, bar.Size = UDim2.fromScale(0.5, if top then 0 else 1), UDim2.new(1, 240, 0.085, 0)
		bar.BackgroundColor3, bar.BorderSizePixel, bar.ZIndex = Color3.fromRGB(8, 9, 12), 0, 2
		bar.Parent = gui
	end
	local low = camera.ViewportSize.Y < 500 -- a phone on its side: two lines have to fit above the button
	local words = if low then UDim2.new(0.5, 0, 0.9, -112) else UDim2.new(0.5, 0, 0.72, 0)
	local speaker = UiKit.text(gui, "Speaker", if low then 13 else 15, true, UiKit.Colors.gold)
	speaker.AnchorPoint, speaker.Position, speaker.Size = Vector2.new(0.5, 1), words, UDim2.new(0.8, 0, 0, 20)
	local line = UiKit.text(gui, "Line", if low then 17 else 21, true, Color3.fromRGB(246, 236, 214))
	line.AnchorPoint, line.Position, line.Size = Vector2.new(0.5, 0), words + UDim2.fromOffset(0, 2), UDim2.new(0.8, 0, 0, 52)
	for _, label in { speaker, line } do
		label.TextXAlignment, label.TextYAlignment, label.ZIndex = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top, 5
		label.TextStrokeColor3, label.TextStrokeTransparency = Color3.fromRGB(12, 12, 16), 0.45
	end
	local function say(who: string?, key: string?)
		speaker.Text = if who then UptownStrings.get(who) else ""
		line.Text = if key then UptownStrings.get(key) else ""
	end
	local skip = UiKit.button(gui, "Skip", 15)
	skip.AnchorPoint, skip.Position, skip.Size, skip.ZIndex = Vector2.new(1, 0), UDim2.new(1, -20, 0.1, 6), UDim2.fromOffset(116, 40), 6
	skip.Text = UptownStrings.get("descent.skip")
	local step = UiKit.button(gui, "Step", 19)
	step.AnchorPoint, step.Position, step.Size, step.ZIndex = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.9, -8), UDim2.fromOffset(280, 52), 6
	step.BackgroundColor3 = Color3.fromRGB(122, 36, 48)
	step.Visible = false
	gui.Parent = playerGui

	local startedAt = os.clock()
	local steppedAt: number? = nil -- through the gate
	local landedAt: number? = nil -- out of the shaft
	local revealAt: number? = nil
	local over, said, lit = false, 0, false
	skipped = false
	local function stepThrough()
		if steppedAt == nil and os.clock() - startedAt > HAND_OVER_SECONDS then
			steppedAt = os.clock()
			step.Visible = false
			say(nil, nil)
			Chimes.play("THUD")
			now.wind:Play()
		end
	end
	step.Activated:Connect(stepThrough)
	skip.Activated:Connect(Descent.skip)
	local keys = UserInputService.InputBegan:Connect(function(input, taken)
		local key = input.KeyCode
		if key == Enum.KeyCode.F or key == Enum.KeyCode.ButtonY then
			stepThrough()
		elseif not taken and (key == Enum.KeyCode.K or key == Enum.KeyCode.ButtonB) then
			Descent.skip()
		end
	end)

	local function finish()
		if over then
			return
		end
		over = true
		RunService:UnbindFromRenderStep(STEP_NAME)
		keys:Disconnect()
		for _, other in hidden do
			other.Enabled = true
		end
		UptownArt.watched = nil
		GuiService.TouchControlsEnabled = touch
		for _, context in held do
			context.Enabled = true
		end
		local humanoid = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			camera.CameraSubject = humanoid
		end
		camera.FieldOfView = field
		camera.CameraType = Enum.CameraType.Custom
		playing = false
		gui:Destroy()
		Descent.discard()
		done()
	end

	local function frame()
		local clock = os.clock()
		for _, other in playerGui:GetChildren() do -- nothing else belongs into this picture
			if other:IsA("ScreenGui") and other ~= gui and other.Enabled and other.Name ~= "ChoiceScreen" then
				other.Enabled = false
				table.insert(hidden, other)
			end
		end
		GuiService.TouchControlsEnabled = false
		for _, path in CONTROLS do
			local context: Instance? = Players.LocalPlayer
			for _, name in path do
				context = context and context:FindFirstChild(name)
			end
			if context and context:IsA("InputContext") and context.Enabled then
				context.Enabled = false
				table.insert(held, context)
			end
		end
		camera.CameraType = Enum.CameraType.Scriptable
		local home, at = standing()
		UptownArt.watched = at -- the city down there is drawn while nobody looks at it yet
		if now.figure == nil and LocalAvatar.getRoot() then
			now.figure, now.joints = figureOf(now.folder) -- whoever chose without the trial had no avatar before
		end
		for _, one in now.wheels do
			one.model:PivotTo(one.home * CFrame.Angles((clock - startedAt) * one.speed, 0, 0))
		end
		for _, one in now.rising do
			one.model:PivotTo(one.home + Vector3.new(0, (if steppedAt then clock - steppedAt else 0) * one.speed, 0))
		end
		local stands = LocalAvatar.getRoot() ~= nil and Players.LocalPlayer.Character ~= nil

		if skipped and revealAt == nil then
			say(nil, nil)
			step.Visible, skip.Visible = false, false
			now.wind.Volume = 0
			now.tint.Enabled = false
			landedAt = landedAt or clock
			black.BackgroundTransparency = math.max(0, black.BackgroundTransparency - 0.12)
			if black.BackgroundTransparency <= 0 and stands and (WardArt.isHomeShown() or clock - (landedAt :: number) > PATIENCE_SECONDS) then
				camera.CFrame = home
				finish()
			elseif clock - (landedAt :: number) > 1 then
				say(nil, "choice.opening.DOWNTOWN")
			end
			return
		end

		if revealAt then -- Downtown
			local t = clock - revealAt
			local seconds = if still then STILL_SECONDS else REVEAL_SECONDS
			local share = smooth(t / seconds)
			local cut = seconds * SILHOUETTE_SHARE
			if t < cut then
				camera.CFrame = if still then REVEAL_FROM else REVEAL_FROM:Lerp(REVEAL_TO, smooth(0.15 + t / cut * 0.85))
				camera.FieldOfView = 70
			else
				local settled = if still then 1 else 1 - (1 - math.clamp((t - cut) / (seconds - cut), 0, 1)) ^ 3
				camera.CFrame = home * CFrame.new(0, 0.5 * (1 - settled), 2 * (1 - settled)) * CFrame.Angles(math.rad(-5) * (1 - settled), 0, 0)
				camera.FieldOfView = field
			end
			camera.Focus = camera.CFrame * CFrame.new(0, 0, -40)
			now.tint.TintColor = COLD:Lerp(Color3.new(1, 1, 1), share)
			now.tint.Brightness, now.tint.Contrast, now.tint.Saturation = 0.1 * (1 - share), 0.08 * (1 - share), 0
			now.wind.Volume = 0.25 * (1 - share)
			black.BackgroundTransparency = math.clamp(math.min(t / 0.6, math.abs(t - cut) / 0.3), 0, 1)
			say(nil, if t > 0.5 and t < cut - 0.2 then "descent.arrive" else nil)
			if t >= seconds then
				finish()
			end
			return
		end

		now.tint.Enabled = true
		local fall = if steppedAt then clock - steppedAt - LEAP_SECONDS else -1
		local figure = now.figure
		if steppedAt == nil then -- the chamber
			local t = clock - startedAt
			black.BackgroundTransparency = math.clamp(t / 0.5, 0, 1)
			now.tint.TintColor, now.tint.Contrast, now.tint.Brightness, now.tint.Saturation = WARM, 0.22, -0.1, -0.18
			now.glow.Color, now.glow.Brightness = WARM, 0.35
			if said == 0 and t > 0.4 then
				said = 1
				say("speaker.Sealkeeper", "descent.seal")
			elseif said == 1 and t > HAND_OVER_SECONDS then
				said = 2
				lit = true
				Chimes.play("LOCK")
				say("speaker.Sealkeeper", "descent.gate")
				step.Visible = true
			end
			light(now, if lit then math.clamp((t - HAND_OVER_SECONDS) / 0.8, 0, 1) else 0)
			step.Text = UptownStrings.get(if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then "descent.step.key" else "descent.step")
			local ease = if still then 0.5 else smooth(t / 7)
			camera.CFrame = BASE * CFrame.lookAt(Vector3.new(13, 12.5, 21), Vector3.new(-2, 3, -4)):Lerp(CFrame.lookAt(Vector3.new(7, 14, 17), Vector3.new(-0.5, 1.4, -1)), ease)
			camera.FieldOfView = 62
			camera.Focus = BASE -- light is worked out around this point
			if figure then
				figure:PivotTo(BASE * CFrame.new(1.4, 3, HATCH + 1.6))
				pose(now, 0, clock)
			end
			if t > WAIT_SECONDS then
				stepThrough()
			end
			return
		end

		-- Through the gate: the leaves run apart, the weight goes first, the courier after it.
		local since = clock - (steppedAt :: number)
		local open = smooth(since / OPEN_SECONDS * 1.6)
		for _, leaf in now.leaves do
			leaf.part.CFrame = leaf.home + Vector3.new(leaf.side * open * (HATCH + 1.5), -1.1 * math.min(1, open * 4), 0)
		end
		if still then
			black.BackgroundTransparency = 1 - smooth(since / 0.8)
			landedAt = landedAt or (if since > 0.8 then clock else nil)
		else
			local down = if fall > 0 then Descent.fallen(fall) else 0
			local deep = math.clamp(down / DEPTH, 0, 1)
			local lead = Descent.fallen(math.max(0, since - 0.25)) * (1 - 0.14 * deep)
			now.weight:PivotTo(BASE * CFrame.new(0, 19 - math.min(lead, DEPTH + 60), 0) * CFrame.Angles(0, since * 0.12, 0))
			local leap = math.clamp(since / LEAP_SECONDS, 0, 1)
			local body = Vector3.new(1.4 * (1 - leap), 3 + math.sin(leap * math.pi) * 3.4 - down, (HATCH + 1.6) * (1 - smooth(leap)))
			local sway = Vector3.new(math.sin(clock * 1.7) * 2.2, 0, math.cos(clock * 1.3) * 2) * math.clamp(fall / 1.5, 0, 1)
			if figure then
				figure:PivotTo(BASE * CFrame.new(body + sway) * CFrame.Angles(math.rad(-58) * smooth(leap), math.sin(clock * 0.9) * 0.4, math.sin(clock * 1.9) * 0.16))
				pose(now, smooth(leap), clock)
			end
			-- The camera waits at the rim, looks after the courier, and dives.
			local rim = CFrame.lookAt(Vector3.new(7, 14, 17), Vector3.new(-0.5, 1.4, -1))
			local behind = body + sway + Vector3.new(5 * math.cos(clock * 0.35), 13 - 3 * deep, 6.5 * math.sin(clock * 0.35) + 3)
			local dive = CFrame.lookAt(behind, body + sway + Vector3.new(0, -9, 0), Vector3.new(0, 0, -1))
			local shake = math.clamp(fall / 3, 0, 1) * 0.12
			local tremble = CFrame.new((math.noise(clock * 9, 1) * shake), (math.noise(clock * 9, 7) * shake), 0)
			camera.CFrame = BASE * rim:Lerp(dive, smooth(since / 1.5)) * tremble
			camera.Focus = BASE * CFrame.new(body)
			camera.FieldOfView = 62 + 26 * smooth(fall / 2.5)
			black.BackgroundTransparency = if fall > FALL_SECONDS - 0.7 then math.clamp((FALL_SECONDS - fall) / 0.7, 0, 1) else 1
			now.tint.TintColor = WARM:Lerp(COLD, smooth(deep * 1.4))
			local gone = smooth(deep * 3) -- out of the dim chamber into the mist
			now.tint.Brightness, now.tint.Contrast, now.tint.Saturation = -0.1 * (1 - gone) + 0.04 * deep, 0.22 - 0.16 * gone, -0.18 * (1 - gone)
			now.glow.Brightness = 0.35 + 0.55 * gone
			now.glow.Color = Color3.fromRGB(255, 196, 130):Lerp(Color3.fromRGB(140, 184, 255), smooth(deep * 1.4))
			local holder = now.glow.Parent :: BasePart
			holder.CFrame = BASE * CFrame.new(body + Vector3.new(0, 10, 0))
			now.wind.Volume = 0.6 * math.clamp(fall / 2, 0, 1)
			now.wind.PlaybackSpeed = 0.8 + 0.5 * math.clamp(fall / 4, 0, 1)
			if said == 2 and fall > 2.2 then
				said = 3
				say(nil, "descent.fall")
			elseif said == 3 and fall > 5 then
				said = 4
				say(nil, nil)
			end
			if fall >= FALL_SECONDS then
				landedAt = landedAt or clock
			end
		end
		if landedAt then
			black.BackgroundTransparency = 0
			local ready = stands and WardArt.isHomeShown()
			if ready or clock - landedAt > PATIENCE_SECONDS then
				revealAt = clock
				skip.Visible = false
			elseif clock - landedAt > 1 then
				say(nil, "choice.opening.DOWNTOWN")
			end
		end
	end

	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 3, function()
		local ok, message = pcall(frame)
		if not ok then
			warn(`[Descent] ended early: {message}`)
			camera.CFrame = (standing())
			finish()
		end
	end)
end

ShiftGuide.isHeld = Descent.isPlaying

return Descent
