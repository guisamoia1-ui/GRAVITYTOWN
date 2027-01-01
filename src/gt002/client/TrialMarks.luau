--!strict
-- TrialMarks: the rings and marks of whatever this player is doing (AscensionGuide.marks), standing in the world for them
-- alone. The next one is bright and says with a small sign how it wants to be taken; the one after it is a shadow of itself.
-- What was passed opens and is gone. Taking a mark is decided by the server; this shows it when it is told.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(lab:WaitForChild("BrassKit"))
local ArtRig = require(script.Parent.ArtRig)
local AscensionGuide = require(script.Parent.AscensionGuide)
local Audio = require(script.Parent.Audio)
local Courier = require(script.Parent.Courier)

local TEAL, AMBER, ROSE = Color3.fromRGB(95, 230, 212), Color3.fromRGB(255, 178, 74), Color3.fromRGB(255, 226, 170)
local COLORS: { [string]: Color3 } = { PASS = TEAL, DASH = AMBER, LAND = TEAL, HOOK = TEAL, HOME = ROSE, STAND = ROSE, HELP = AMBER }
local MADE = { RING = 4.8, DISC = 5.5 } -- radius of the models
local LATER = 0.72 -- how much one looks through the one after the next
local OPEN_SECONDS = 0.45
local SEEN_STUDS = 520

type Mark = { rig: ArtRig.Rig, shown: AscensionGuide.Shown, see: number, takenAt: number?, sign: BillboardGui?, sparks: ParticleEmitter?, light: PointLight?, holder: Part? }

local TrialMarks = {}

local shelf: Folder
local marks: { [string]: Mark } = {}

local function newSign(parent: Instance, need: string): BillboardGui
	local sign = Instance.new("BillboardGui")
	sign.Name = "Need"
	sign.Size = UDim2.fromOffset(46, 46)
	sign.StudsOffsetWorldSpace = Vector3.new(0, 0, 0)
	sign.LightInfluence = 0
	sign.MaxDistance = 260
	sign.AlwaysOnTop = true
	local face = Instance.new("Frame")
	face.BackgroundTransparency = 1
	face.Size = UDim2.fromScale(1, 1)
	face.Parent = sign
	BrassKit.skin(face, function(layer, size, theme)
		local middle = size.X / 2
		BrassKit.disc(layer, middle, middle, middle, theme.line)
		BrassKit.gradient(BrassKit.disc(layer, middle, middle, middle - 1, Color3.new(1, 1, 1), 2), BrassKit.metalOf(theme), 55)
		BrassKit.disc(layer, middle, middle, middle - 4, theme.tealDeep, 3)
		if need == "DASH" then
			BrassKit.dash(layer, middle, middle, size.X * 0.5, theme, 4)
		elseif need == "HOOK" then
			BrassKit.hook(layer, middle, middle, size.X * 0.56, theme, 4)
		else
			BrassKit.arrow(layer, middle, middle, size.X * 0.56, false, theme.cream, 4)
		end
	end)
	sign.Parent = parent
	return sign
end

local function newMark(shown: AscensionGuide.Shown): Mark
	local rig = ArtRig.new(if shown.kind == "RING" then "TrialRing" else "TrialDisc", shelf)
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow = false, false, false, false
	holder.Transparency = 1
	holder.Size = Vector3.one
	holder.CFrame = shown.at
	local light = Instance.new("PointLight")
	light.Color = (COLORS[shown.need] or TEAL):Lerp(Color3.new(1, 1, 1), 0.45) -- it must not dye whoever stands beside it
	light.Range, light.Brightness, light.Shadows, light.Enabled = 13, 0.45, false, false
	light.Parent = holder
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(COLORS[shown.need] or TEAL)
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
	sparks.Lifetime = NumberRange.new(0.35, 0.7)
	sparks.Speed = NumberRange.new(10, 22)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag = 4
	sparks.LightEmission = 1
	sparks.Rate = 0
	sparks.Parent = holder
	holder.Parent = shelf
	return { rig = rig, shown = shown, see = 1, takenAt = nil, sign = nil, sparks = sparks, light = light, holder = holder }
end

local function drop(id: string)
	local mark = marks[id]
	if mark then
		marks[id] = nil
		ArtRig.drop(mark.rig)
		if mark.holder then
			mark.holder:Destroy()
		end
	end
end

-- The mark that led until now has been taken.
function TrialMarks.take()
	local any = false
	for _, mark in marks do
		if mark.takenAt == nil and mark.shown.next then
			mark.takenAt = os.clock()
			any = true
			if mark.sparks and mark.shown.need ~= "STAND" then
				mark.sparks:Emit(26)
			end
		end
	end
	if any then
		Audio.play("RING")
	end
end

function TrialMarks.start()
	shelf = Instance.new("Folder")
	shelf.Name = "TrialMarks"
	shelf.Parent = workspace
	RunService.PreRender:Connect(function(deltaTime)
		local snapshot = Courier.getSnapshot()
		local character = Players.LocalPlayer.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local wanted: { [string]: boolean } = {}
		if snapshot and root and root:IsA("BasePart") then
			for _, shown in AscensionGuide.marks(snapshot, root.Position) do
				if (shown.at.Position - root.Position).Magnitude < SEEN_STUDS then
					wanted[shown.id] = true
					local mark = marks[shown.id]
					if mark == nil then
						mark = newMark(shown)
						marks[shown.id] = mark
					end
					mark.shown = shown
				end
			end
		end
		local still = GuiService.ReducedMotionEnabled
		for id, mark in table.clone(marks) do
			local shown = mark.shown
			local opening = if mark.takenAt then (os.clock() - mark.takenAt) / OPEN_SECONDS else 0
			if opening >= 1 then
				if wanted[id] then
					mark.takenAt = nil -- it is asked for again
				else
					drop(id)
				end
				continue
			end
			local gone = not wanted[id] and mark.takenAt == nil
			local see = if mark.takenAt then opening elseif gone then 1 elseif shown.next then 0 else LATER
			mark.see += (see - mark.see) * (1 - math.exp(-9 * deltaTime))
			if gone and mark.see > 0.97 then
				drop(id)
				continue
			end
			local color = COLORS[shown.need] or TEAL
			local beat = if still or not shown.next then 1 else 1 + 0.025 * math.sin(os.clock() * 4)
			local scale = shown.radius / MADE[shown.kind] * beat * (1 + opening * 0.6)
			local turn = if still then 0 else os.clock() * (if shown.kind == "RING" then 0.35 else 0.5)
			local at = shown.at * (if shown.kind == "RING" then CFrame.Angles(0, 0, turn) else CFrame.Angles(0, turn, 0))
			ArtRig.glow(mark.rig, color)
			ArtRig.fade(mark.rig, mark.see)
			ArtRig.place(mark.rig, at, scale)
			if mark.light then
				mark.light.Enabled = shown.next and shown.need ~= "STAND"
			end
			local signed = shown.next and mark.takenAt == nil and shown.need ~= "STAND"
			if signed and mark.sign == nil and mark.holder then
				local sign = newSign(mark.holder, shown.need)
				sign.StudsOffsetWorldSpace = if shown.kind == "RING" then Vector3.zero else shown.at.UpVector * (if shown.need == "HELP" then 8 else 5)
				mark.sign = sign
			elseif not signed and mark.sign then
				mark.sign:Destroy()
				mark.sign = nil
			end
		end
	end)
end

return TrialMarks
