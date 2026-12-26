--!strict
-- PlainTown: the town, or a part of it, without its drawn architecture. The art needs EditableMesh, which a published experience only has
-- after its owner allows it; without that permission, or without memory for it, this shows the same solid boxes the
-- player collides with, in the colours of the town. Signs, boards, zones, rings, terminals and the core of every house
-- are ordinary parts and are there anyway, so every contract can be played.

local CollectionService = game:GetService("CollectionService")

local WALL, METAL, WOOD, BRASS = Color3.fromRGB(205, 184, 148), Color3.fromRGB(31, 95, 99), Color3.fromRGB(123, 82, 50), Color3.fromRGB(198, 154, 75)
local PERSON, CARGO = Color3.fromRGB(181, 103, 58), Color3.fromRGB(185, 138, 85)
local HOUSE_VOLUME = 700 -- cubic studs: from here on a box is a building

local PlainTown = {}

local shown = false

function PlainTown.isShown(): boolean
	return shown
end

local function reveal(part: BasePart, color: Color3, material: Enum.Material)
	part.Transparency = 0
	part.Color = color
	part.Material = material
end

-- A plain box where an avatar carries a model that could not be drawn.
function PlainTown.box(origin: BasePart): BasePart
	local box = Instance.new("Part")
	box.Name = "PlainBox"
	box.Size = Vector3.new(1.4, 1, 1.4)
	box.Color = CARGO
	box.Material = Enum.Material.WoodPlanks
	box.CanCollide, box.CanQuery, box.CanTouch, box.Massless = false, false, false, true
	box.CFrame = origin.CFrame
	local weld = Instance.new("Weld")
	weld.Name = "ArtWeld"
	weld.Part0, weld.Part1 = origin, box
	weld.Parent = box
	box.Parent = origin.Parent
	return box
end

local function revealRings()
	for _, anchor in CollectionService:GetTagged("GravityAnchor") do
		if anchor:IsA("BasePart") and anchor.Transparency == 1 then
			reveal(anchor, BRASS, Enum.Material.Metal)
		end
	end
end

local function revealModel(model: Instance)
	local origin = model:FindFirstChild("Origin")
	local person = origin ~= nil and CollectionService:HasTag(origin, "UptownFolk")
	for _, part in model:GetChildren() do
		if not part:IsA("BasePart") or part.Name ~= "Collider" then
			continue
		end
		if person then
			reveal(part, PERSON, Enum.Material.Fabric)
		elseif part.Size.X * part.Size.Y * part.Size.Z > HOUSE_VOLUME then
			reveal(part, WALL, Enum.Material.Brick)
		elseif part.Size.Y > 6 or part.Size.Y < 0.7 then
			reveal(part, METAL, Enum.Material.Metal) -- posts and roofs
		else
			reveal(part, WOOD, Enum.Material.Wood)
		end
	end
end

-- One model could not be drawn: nobody may walk into something that is not there to see.
function PlainTown.standIn(origin: BasePart)
	if origin.Anchored then
		revealModel(origin.Parent :: Instance)
		revealRings()
	end
end

-- No model can be drawn on this client.
function PlainTown.show()
	if shown then
		return
	end
	shown = true
	for _, part in workspace:WaitForChild("GT002Art"):GetDescendants() do
		if part.Name == "Origin" then
			revealModel(part.Parent :: Instance)
		end
	end
	revealRings()
end

return PlainTown
