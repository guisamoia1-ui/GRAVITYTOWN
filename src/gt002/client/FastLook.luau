--!strict
-- FastLook: what Fast Mode (Quality LOW) does besides drawing less far. The engine draws no shadow map then (LookControl
-- switches it off with the light that belongs to it), so everybody near gets a soft dark spot on the floor they stand on or
-- are about to land on; and the lawns of the terrain keep their colour but grow no blades: those were a sixth of all the
-- triangles of a view. Only looks, only on this client, and all of it goes back when the player leaves Fast Mode.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local HookWorld = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Simulation"):WaitForChild("HookWorld"))
local WardAtlas = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("WardAtlas")) :: any
local Quality = require(script.Parent.Quality)

local LAWN, SMOOTH = Enum.Material.Grass, Enum.Material.Mud -- the island has no mud: whatever is mud was lawn
local SAME = Vector3.new(0.72, 0.6, 0.5) -- its grain is lighter and greener: with this it looks like the lawn
local SLAB_STUDS = 128 -- the island is done slab by slab, a few thousandths of a second each
-- A part of the island that comes later brings its blades along: what lies round the camera is done once more, the first
-- time that it is there.
local LOOK_SECONDS, CELL_STUDS, AROUND = 0.7, 96, Vector3.new(256, 160, 256)
local SPOT_MOST, SPOT_FROM = 6, 70 -- spots, studs from the camera
local SPOT_REACH = 26 -- studs under the feet, or over the head: whichever surface is nearer
local RINGS = { { 3.5, 0.86 }, { 2.7, 0.82 }, { 1.8, 0.8 } } -- studs across, transparency: one on the other they look soft

type Spot = { parts: { BasePart }, shown: boolean }

local FastLook = {}

local spots: { Spot } = {}
local folder: Folder
local turn = 0 -- goes up with every change of level: work that began under another one stops

-- The slabs of terrain that hold the city. Pure.
function FastLook.slabs(charts: { [string]: any }): { Region3 }
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, chart in charts do
		for _, volume in chart.limits do
			local half = Vector3.one * (volume.size.Magnitude / 2)
			low, high = low:Min(volume.cframe.Position - half), high:Max(volume.cframe.Position + half)
		end
	end
	local slabs = {}
	if low.X < high.X then
		for x = math.floor(low.X / SLAB_STUDS), math.ceil(high.X / SLAB_STUDS) - 1 do
			local from = Vector3.new(x * SLAB_STUDS, low.Y, low.Z)
			table.insert(slabs, Region3.new(from, Vector3.new((x + 1) * SLAB_STUDS, high.Y, high.Z)):ExpandToGrid(4))
		end
	end
	return slabs
end

-- How a spot looks `gap` studs over the floor: how wide, and how much of it is left. Pure.
function FastLook.spotAt(gap: number): (number, number)
	local share = math.clamp(gap / SPOT_REACH, 0, 1)
	return 1 + share * 0.9, (1 - share) ^ 1.5
end

local function mow(slabs: { Region3 }, mine: number)
	local terrain = workspace.Terrain
	local isFast = Quality.getLevel() == "LOW"
	local from, to = if isFast then LAWN else SMOOTH, if isFast then SMOOTH else LAWN
	for _, slab in slabs do
		terrain:ReplaceMaterial(slab, 4, from, to)
		task.wait()
		if mine ~= turn then
			return
		end
	end
	local seen: { [Vector3]: boolean } = {}
	while isFast and mine == turn do
		local camera = workspace.CurrentCamera
		local at = if camera then camera.CFrame.Position else Vector3.zero
		local cell = (at / CELL_STUDS):Floor()
		if camera and not seen[cell] then
			seen[cell] = true
			terrain:ReplaceMaterial(Region3.new(at - AROUND / 2, at + AROUND / 2):ExpandToGrid(4), 4, from, to)
		end
		task.wait(LOOK_SECONDS)
	end
end

local function newSpot(): Spot
	local parts = {}
	for _, ring in RINGS do
		local part = Instance.new("Part")
		part.Name = "ContactShade"
		part.Shape = Enum.PartType.Cylinder
		part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(16, 18, 30)
		part.Anchored, part.CastShadow = true, false
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		table.insert(parts, part)
	end
	return { parts = parts, shown = false }
end

local function hide(spot: Spot)
	if spot.shown then
		spot.shown = false
		for _, part in spot.parts do
			part.Parent = nil
		end
	end
end

local function lay(spot: Spot, root: BasePart, params: RaycastParams): boolean
	local under = workspace:Raycast(root.Position, Vector3.new(0, -SPOT_REACH, 0), params)
	local over = workspace:Raycast(root.Position, Vector3.new(0, SPOT_REACH, 0), params)
	local hit = if under and over then (if over.Distance < under.Distance then over else under) else under or over
	if hit == nil then
		return false
	end
	local wide, left = FastLook.spotAt(math.max(hit.Distance - 3, 0))
	local flat = CFrame.lookAt(hit.Position, hit.Position + hit.Normal) * CFrame.Angles(0, math.rad(90), 0) -- a cylinder lies along its X
	for index, ring in RINGS do
		local part = spot.parts[index]
		part.Size = Vector3.new(0.02, ring[1] * wide, ring[1] * wide)
		part.CFrame = flat + hit.Normal * (0.05 + index * 0.02)
		part.Transparency = 1 - (1 - ring[2]) * left
		part.Parent = folder
	end
	spot.shown = true
	return true
end

local function shade()
	local camera = workspace.CurrentCamera
	local used = 0
	if camera and Quality.getLevel() == "LOW" then
		local params = HookWorld.withoutAvatars()
		for _, player in Players:GetPlayers() do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if used < SPOT_MOST and root and root:IsA("BasePart") and (root.Position - camera.CFrame.Position).Magnitude < SPOT_FROM then
				local spot = spots[used + 1] or newSpot()
				spots[used + 1] = spot
				if lay(spot, root, params) then
					used += 1
				end
			end
		end
	end
	for index = used + 1, #spots do
		hide(spots[index])
	end
end

function FastLook.start()
	folder = Instance.new("Folder")
	folder.Name = "FastLook"
	folder.Parent = workspace
	local slabs = FastLook.slabs(WardAtlas)
	local lawn = workspace.Terrain:GetMaterialColor(LAWN)
	workspace.Terrain:SetMaterialColor(SMOOTH, Color3.new(lawn.R * SAME.X, lawn.G * SAME.Y, lawn.B * SAME.Z))
	local wasFast = false
	local function follow()
		local isFast = Quality.getLevel() == "LOW"
		if isFast ~= wasFast then
			wasFast = isFast
			turn += 1
			task.spawn(mow, slabs, turn)
		end
	end
	Quality.onChanged(follow)
	follow()
	RunService.PreRender:Connect(shade)
end

return FastLook
