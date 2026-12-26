--!strict
-- PlainTown: the town, or a part of it, without its drawn architecture. The art needs EditableMesh, which a published experience only has
-- after its owner allows it; without that permission, or without memory for it, this shows the same solid boxes the
-- player collides with, in the colours of the town. Signs, boards, zones, rings, terminals and the core of every house
-- are ordinary parts and are there anyway, so every contract can be played.

local CollectionService = game:GetService("CollectionService")

local WALL, METAL, WOOD, BRASS = Color3.fromRGB(205, 184, 148), Color3.fromRGB(31, 95, 99), Color3.fromRGB(123, 82, 50), Color3.fromRGB(198, 154, 75)
local PERSON, CARGO = Color3.fromRGB(181, 103, 58), Color3.fromRGB(185, 138, 85)
local HOUSE_VOLUME = 700 -- cubic studs: from here on a box is a building

-- The solids of the wards say what they are by their name.
local NET, WATER = Color3.fromRGB(214, 190, 142), Color3.fromRGB(70, 130, 140)
local WARD_LOOKS: { [string]: { color: Color3, material: Enum.Material, transparency: number? } } = {
	FLOOR = { color = Color3.fromRGB(168, 150, 130), material = Enum.Material.Cobblestone },
	RAMP = { color = Color3.fromRGB(150, 132, 112), material = Enum.Material.Cobblestone },
	HOUSE = { color = WALL, material = Enum.Material.Brick },
	WALL = { color = WALL, material = Enum.Material.Brick },
	PIER = { color = Color3.fromRGB(143, 127, 116), material = Enum.Material.Limestone },
	ROOF = { color = METAL, material = Enum.Material.Metal },
	BOX = { color = WOOD, material = Enum.Material.Wood },
	RAIL = { color = BRASS, material = Enum.Material.Metal, transparency = 0.35 },
	NET = { color = NET, material = Enum.Material.Fabric, transparency = 0.78 },
	WATER = { color = WATER, material = Enum.Material.Glass, transparency = 0.3 },
}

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

local ringsShown = false

-- Every ring there is, and those that are still on their way to this client.
local function revealRings()
	if ringsShown then
		return
	end
	ringsShown = true
	local function show(anchor: Instance)
		if anchor:IsA("BasePart") and anchor.Transparency == 1 then
			reveal(anchor, BRASS, Enum.Material.Metal)
		end
	end
	CollectionService:GetInstanceAddedSignal("GravityAnchor"):Connect(show)
	for _, anchor in CollectionService:GetTagged("GravityAnchor") do
		show(anchor)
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

local wardsShown: { [string]: boolean } = {}

-- A whole ward in plain boxes. Its colliders, signs, lamps and counters are ordinary parts and were there all the time.
function PlainTown.showWard(wardId: string)
	if wardsShown[wardId] then
		return
	end
	wardsShown[wardId] = true
	local ward = workspace:WaitForChild("UptownWards"):WaitForChild(wardId)
	for _, part in ward:WaitForChild("Solid"):GetChildren() do
		local look = WARD_LOOKS[part.Name]
		if look and part:IsA("BasePart") then
			reveal(part, look.color, look.material)
			part.Transparency = look.transparency or 0
		end
	end
	for _, model in ward:GetChildren() do
		if model:FindFirstChild("Origin") then
			revealModel(model)
		end
	end
	revealRings()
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
	local art = workspace:WaitForChild("GT002Art")
	art.DescendantAdded:Connect(function(part)
		if part.Name == "Origin" or part.Name == "Collider" then -- the town may still be arriving
			task.defer(revealModel, part.Parent)
		end
	end)
	for _, part in art:GetDescendants() do
		if part.Name == "Origin" then
			revealModel(part.Parent :: Instance)
		end
	end
	revealRings()
end

return PlainTown
