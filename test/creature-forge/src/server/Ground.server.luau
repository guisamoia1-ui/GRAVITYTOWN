--!strict
-- Ground: neutral test pads, one for each region, with the approach marked. This is a studio floor, not an arena and not a
-- place of the game: the definitive sites come later, from the measures of the finished models.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("CreatureForge")
local Sites = require(Shared.Sites)

local COLORS = { Color3.fromRGB(168, 160, 146), Color3.fromRGB(92, 106, 74), Color3.fromRGB(120, 146, 152), Color3.fromRGB(196, 162, 112), Color3.fromRGB(88, 94, 110), Color3.fromRGB(198, 212, 222) }
local MATERIALS = { Enum.Material.Limestone, Enum.Material.Ground, Enum.Material.Sandstone, Enum.Material.Sand, Enum.Material.Basalt, Enum.Material.Snow }

local folder = Instance.new("Folder")
folder.Name = "CF_Ground"

local function block(name: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape or Enum.PartType.Block
	part.Size, part.CFrame, part.Color, part.Material = size, place, color, material
	part.Anchored = true
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Parent = folder
	return part
end

for region in Sites.REGIONS do
	local centre = Vector3.new((region - 1) * Sites.SPACING, 0, 40)
	local color = COLORS[region]
	block("Floor", Vector3.new(700, 8, 620), CFrame.new(centre - Vector3.new(0, 4, 0)), color, MATERIALS[region])
end
for _, site in Sites.list do
	if ReplicatedStorage.CreatureForgeData:FindFirstChild(site.creature) then
		local tint = COLORS[site.region]:Lerp(Color3.new(1, 1, 1), 0.18)
		-- the line where it may notice somebody, and the place to start from
		for a = -60, 60, 12 do
			local r = math.rad(a)
			block("Range", Vector3.new(site.range * 0.1, 0.12, 0.5), CFrame.new(site.at + Vector3.new(math.sin(r), 0, math.cos(r)) * site.range) * CFrame.Angles(0, r, 0) * CFrame.new(0, 0.03, 0), Color3.fromRGB(214, 174, 96), Enum.Material.SmoothPlastic).CanCollide = false
		end
		block("Start", Vector3.new(0.2, 9, 9), CFrame.new(site.at + Vector3.new(0, 0, site.start)) * CFrame.Angles(0, 0, math.rad(90)), tint, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).CanCollide = false
	end
end
local spawnPoint = Instance.new("SpawnLocation")
spawnPoint.Size = Vector3.new(10, 1, 10)
spawnPoint.CFrame = CFrame.new(0, 0, 215) * CFrame.Angles(0, 0, 0)
spawnPoint.Anchored, spawnPoint.Neutral, spawnPoint.Transparency, spawnPoint.CanCollide = true, true, 1, false
spawnPoint.Duration = 0
spawnPoint.Parent = folder
folder.Parent = workspace
