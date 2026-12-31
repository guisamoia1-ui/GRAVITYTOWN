--!strict
-- PulseLook: what one sees of the Orbital Pulse (PulseRules): three anchors that sleep on their deck, a beam and two rings in
-- the sky while it announces itself and while it beats, and the light that grows in an anchor as somebody steadies it. It
-- reads what the server wrote on the board (server/Adventure/OrbitalPulse) and decides nothing.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local PulseRules = require(GravityTown:WaitForChild("PulseRules"))

local ArtRig = require(script.Parent.ArtRig)

local TEAL, GOLD, ROSE, ASLEEP = Color3.fromRGB(95, 230, 212), Color3.fromRGB(255, 206, 110), Color3.fromRGB(255, 128, 96), Color3.fromRGB(70, 120, 124)
local NEAR = 520 -- studs of the camera: the anchors are drawn
local BEAM_HIGH, BEAM_WIDE = 620, 2.4
local LIFT = 7.4 -- of an orb over the foot of its anchor
local BETWEEN = 0.1 -- seconds between two looks while nothing happens


local PulseLook = {}

local shelf: Folder
local beam: Part, core: Part
local halos: { ArtRig.Rig } = {}
local orbs: { ArtRig.Rig } = {}
local lamps: { PointLight } = {}


local function newBeam(wide: number, color: Color3): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Size = Vector3.new(BEAM_HIGH, wide, wide)
	part.CFrame = CFrame.new(PulseRules.CENTRE + Vector3.new(0, BEAM_HIGH / 2 + 34, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	part.Transparency = 1
	part.Parent = shelf
	return part
end

local function clear(list: { ArtRig.Rig })
	for _, rig in list do
		ArtRig.drop(rig)
	end
	table.clear(list)
end

local shown = 0 -- of the beam: 0 to 1

local function draw(now: number, deltaTime: number)
	local board = PulseRules.read(GravityTown)
	local camera = workspace.CurrentCamera
	if board == nil or camera == nil then
		return
	end
	local still = GuiService.ReducedMotionEnabled
	local calls = board.phase == "WARNING" or board.phase == "ACTIVE"
	local over = board.phase == "SUCCESS" or board.phase == "FAILURE"
	local colour = if board.phase == "SUCCESS" then GOLD elseif board.phase == "FAILURE" then ROSE else TEAL
	shown += ((if calls or over then 1 else 0) - shown) * (1 - math.exp(-2.2 * deltaTime))
	local breath = if still then 0.5 else 0.5 + 0.5 * math.sin(now * (if board.phase == "ACTIVE" then 5 else 2.4))
	if shown > 0.02 then
		beam.Transparency, core.Transparency = 1 - shown * (0.1 + 0.05 * breath), 1 - shown * (0.26 + 0.14 * breath)
		beam.Color, core.Color = colour, colour:Lerp(Color3.new(1, 1, 1), 0.3)
		if #halos == 0 then
			halos[1], halos[2] = ArtRig.new("TrialRing", shelf), ArtRig.new("TrialRing", shelf)
		end
		for index, halo in halos do -- two rings that come down the beam, one behind the other
			local fall = if still then index * 0.4 else (now * 0.12 + index * 0.5) % 1
			ArtRig.glow(halo, colour)
			ArtRig.fade(halo, 1 - shown * math.sin(fall * math.pi) * 0.85)
			ArtRig.place(halo, CFrame.new(PulseRules.CENTRE + Vector3.new(0, 40 + (1 - fall) * 170, 0)) * CFrame.Angles(math.pi / 2, 0, 0), 5.2)
		end
	elseif #halos > 0 then
		clear(halos)
		beam.Transparency, core.Transparency = 1, 1
	end
	if (camera.CFrame.Position - PulseRules.CENTRE).Magnitude > NEAR then
		if #orbs > 0 then
			clear(orbs)
			for _, lamp in lamps do
				lamp.Enabled = false
			end
		end
		return
	end
	for index, anchor in PulseRules.Anchors do
		local orb = orbs[index]
		if orb == nil then
			orb = ArtRig.new("PulseOrb", shelf)
			orbs[index] = orb
		end
		local charge = if calls or over then board.charges[index] else 0
		local open = board.phase == "ACTIVE" and charge < 1 and anchor.up == board.up
		local at = anchor.at + Vector3.new(0, if anchor.up then -LIFT else LIFT, 0)
		local turn = if still then 0 else now * (0.4 + charge * 2.2)
		ArtRig.glow(orb, if charge >= 1 then GOLD elseif calls then TEAL else ASLEEP)
		ArtRig.fade(orb, if calls or over then 0 else 0.25)
		ArtRig.place(orb, CFrame.new(at) * CFrame.Angles(turn * 0.6, turn, 0), 0.8 + 0.45 * charge + (if open and not still then 0.08 * breath else 0))
		local lamp = lamps[index]
		lamp.Enabled = calls or over
		lamp.Color = if charge >= 1 then GOLD else TEAL
		lamp.Brightness = 0.6 + 1.6 * charge
	end
end

function PulseLook.start()
	shelf = Instance.new("Folder")
	shelf.Name = "OrbitalPulse"
	shelf.Parent = workspace
	beam, core = newBeam(BEAM_WIDE * 3, TEAL), newBeam(BEAM_WIDE, TEAL)
	for index, anchor in PulseRules.Anchors do
		local holder = Instance.new("Part")
		holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow = true, false, false, false, false
		holder.Transparency, holder.Size = 1, Vector3.one
		holder.Position = anchor.at + Vector3.new(0, if anchor.up then -LIFT else LIFT, 0)
		local lamp = Instance.new("PointLight")
		lamp.Range, lamp.Shadows, lamp.Enabled = 20, false, false
		lamp.Parent = holder
		holder.Parent = shelf
		lamps[index] = lamp
	end
	local waits = 0
	RunService.PreRender:Connect(function(deltaTime)
		waits += deltaTime
		if shown < 0.02 and waits < BETWEEN then -- it sleeps most of the time
			return
		end
		draw(os.clock(), waits)
		waits = 0
	end)
end


return PulseLook
