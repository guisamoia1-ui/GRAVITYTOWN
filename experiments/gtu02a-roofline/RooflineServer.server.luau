--!strict
-- RooflineServer: builds the grey-box of the first crossing next to Clockgate and serves its probe.
-- EXPERIMENT (GT-U02.A preflight): only roofline-blockout.project.json loads it. The town's own files do not change.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityConfig = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityConfig"))
local Layout = require(ReplicatedStorage:WaitForChild("RooflineLayout"))

-- One box for everything, only for this experiment. The real change is one box per ward (world/UPTOWN_TOPOLOGY.md).
local limits: any = GravityConfig.Bounds
limits.HalfX, limits.HalfZ, limits.MaxY = 450, 190, 170

local LOOK: { [string]: { color: string, material: Enum.Material, transparency: number } } = {
	FLOOR = { color = "#b9a58d", material = Enum.Material.Pavement, transparency = 0 },
	RAMP = { color = "#a8896a", material = Enum.Material.WoodPlanks, transparency = 0 },
	WALL = { color = "#8d5a48", material = Enum.Material.Brick, transparency = 0 },
	HOUSE = { color = "#c3a287", material = Enum.Material.SmoothPlastic, transparency = 0 },
	SHOP = { color = "#d8b45a", material = Enum.Material.SmoothPlastic, transparency = 0 },
	ROOF = { color = "#2f6e6a", material = Enum.Material.SmoothPlastic, transparency = 0.25 },
	NET = { color = "#e2b13c", material = Enum.Material.DiamondPlate, transparency = 0.82 },
	RAIL = { color = "#2f6e6a", material = Enum.Material.Metal, transparency = 0.35 },
	PIER = { color = "#94867b", material = Enum.Material.Slate, transparency = 0 },
	LANDMARK = { color = "#e8dfd0", material = Enum.Material.Limestone, transparency = 0 },
	GATE = { color = "#c4553a", material = Enum.Material.SmoothPlastic, transparency = 0 },
}

-- The three pieces of Clockgate that the crossing opens: a rail, and the lookout's west parapet.
local function openClockgate()
	for _, part in workspace.GT002Art:GetDescendants() do
		if part:IsA("BasePart") then
			local rail = (part.Position - Vector3.new(-87.4, 1.75, 0)).Magnitude < 0.2 and part.Size.Z > 80
			local parapet = (part.Position - Vector3.new(-79.2, 61.6, -16)).Magnitude < 0.2 and part.Size.Z > 14
			if rail or parapet then
				part.CanCollide = false
				part.CanQuery = false
			end
		end
	end
end

local function build()
	local folder = Instance.new("Folder")
	folder.Name = "RooflineBlockout"
	for index, piece in Layout.Pieces do
		local part = Instance.new("Part")
		part.Name = piece.name
		part.Anchored = true
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Size, part.CFrame = piece.size, piece.cframe
		if piece.kind == "ZONE" or piece.kind == "CHECKPOINT" then
			part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Transparency = false, false, false, false, 1
			part:SetAttribute("Id", if piece.kind == "ZONE" then `SZ_{piece.name}_{index}` else piece.name)
			CollectionService:AddTag(part, if piece.kind == "ZONE" then GravityConfig.Tags.StableZone else GravityConfig.Tags.Checkpoint)
		elseif piece.kind == "ANCHOR" then
			part.CanCollide, part.Shape, part.Color, part.Material = false, Enum.PartType.Ball, Color3.fromHex("#f0c24a"), Enum.Material.Neon
			part:SetAttribute("Id", piece.name)
			CollectionService:AddTag(part, GravityConfig.Tags.Anchor)
		else
			local look = LOOK[piece.kind]
			part.Color, part.Material, part.Transparency = Color3.fromHex(look.color), look.material, look.transparency
			part.CastShadow = piece.kind ~= "NET"
			part:SetAttribute("Kind", piece.kind)
		end
		part.Parent = folder
	end
	-- The probe needs all of it from the first second. How to stream it is a question for the real ward.
	local model = Instance.new("Model")
	model.Name = "RooflineBlockout"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	folder.Name = "Pieces"
	folder.Parent = model
	model.Parent = workspace
end

openClockgate()
build()

-- The probe asks to be put at a starting point. Only this experiment has such a request.
local place = Instance.new("RemoteEvent")
place.Name = "RooflinePlace"
place.OnServerEvent:Connect(function(player, position)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root and typeof(position) == "Vector3" then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(position)
	end
end)
place.Parent = ReplicatedStorage
workspace:SetAttribute("RooflineReady", true)
