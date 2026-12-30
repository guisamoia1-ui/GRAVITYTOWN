--!strict
-- PlainGear: equipment and special cargo in plain parts, for a client that cannot build the drawn models (see PlainTown).
-- Each piece keeps the one or two things that tell it apart: the dial, the reel, the dome, the frame, the sphere.

type Piece = { size: Vector3, at: Vector3, look: string, shape: Enum.PartType? }

local LOOKS: { [string]: { color: Color3, material: Enum.Material, transparency: number? } } = {
	Leather = { color = Color3.fromRGB(94, 59, 40), material = Enum.Material.Leather },
	Brass = { color = Color3.fromRGB(199, 154, 75), material = Enum.Material.Metal },
	Petrol = { color = Color3.fromRGB(56, 113, 122), material = Enum.Material.Metal },
	Cream = { color = Color3.fromRGB(239, 228, 202), material = Enum.Material.SmoothPlastic },
	Copper = { color = Color3.fromRGB(196, 106, 52), material = Enum.Material.Metal },
	Steel = { color = Color3.fromRGB(143, 146, 145), material = Enum.Material.Metal },
	Canvas = { color = Color3.fromRGB(179, 154, 114), material = Enum.Material.Fabric },
	Glass = { color = Color3.fromRGB(225, 240, 235), material = Enum.Material.SmoothPlastic, transparency = 0.7 },
	Wood = { color = Color3.fromRGB(122, 86, 54), material = Enum.Material.WoodPlanks },
	Straw = { color = Color3.fromRGB(217, 189, 114), material = Enum.Material.Fabric },
	Leaf = { color = Color3.fromRGB(95, 139, 62), material = Enum.Material.Fabric },
}

local function p(look: string, x: number, y: number, z: number, sx: number, sy: number, sz: number, shape: Enum.PartType?): Piece
	return { look = look, at = Vector3.new(x, y, z), size = Vector3.new(sx, sy, sz), shape = shape }
end

local CYLINDER, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball -- a cylinder lies along x
local PIECES: { [string]: { Piece } } = {
	GearMk2 = {
		p("Leather", 0, 0, 0, 1.12, 0.42, 1.12), p("Petrol", 0.6, 0, 0, 0.2, 0.74, 0.84), p("Brass", 0.74, 0, 0.07, 0.1, 0.6, 0.6, CYLINDER), p("Cream", 0.77, 0, 0.07, 0.06, 0.44, 0.44, CYLINDER),
	},
	GearMk3 = {
		p("Leather", 0, 0, 0, 1.12, 0.42, 1.12), p("Petrol", 0.62, 0, 0, 0.24, 0.9, 0.94), p("Brass", 0.78, -0.1, 0.12, 0.1, 0.6, 0.6, CYLINDER), p("Cream", 0.81, -0.1, 0.12, 0.06, 0.44, 0.44, CYLINDER),
		p("Copper", 0.86, 0.38, -0.03, 0.14, 0.14, 0.34), p("Brass", 0.94, 0.38, 0.42, 0.06, 0.15, 0.3),
	},
	GearLinekeeper = {
		p("Leather", 0, 0, 0, 2.14, 0.4, 1.14), p("Canvas", 0.06, 0, -0.59, 0.72, 0.46, 0.06), p("Brass", -0.66, 0.03, 0.72, 0.5, 0.54, 0.34), p("Petrol", -0.68, 0.03, 0.9, 0.36, 0.36, 0.04), p("Brass", 0.58, -0.4, 0.67, 0.18, 0.3, 0.05),
	},
	GearCradle = {
		p("Canvas", 0, 0.03, 0.56, 1, 1.18, 0.1), p("Petrol", 0, -0.49, 1, 0.74, 0.24, 0.74), p("Brass", 0, -0.36, 1, 0.8, 0.06, 0.8), p("Cream", 0, -0.25, 1, 0.68, 0.16, 0.68), p("Glass", 0, 0.15, 1, 0.7, 0.7, 0.7), p("Brass", 0, 0.64, 1, 0.4, 0.2, 0.5),
		p("Brass", -0.47, -0.05, 1.16, 0.12, 0.6, 0.12), p("Brass", 0.47, -0.05, 1.16, 0.12, 0.6, 0.12), p("Leather", -0.52, 0.1, -0.54, 0.22, 1.2, 0.06), p("Leather", 0.52, 0.1, -0.54, 0.22, 1.2, 0.06),
	},
	GearFreight = {
		p("Steel", -0.55, 0.1, 0.62, 0.09, 1.34, 0.09), p("Steel", 0.55, 0.1, 0.62, 0.09, 1.34, 0.09), p("Steel", 0, 0.77, 0.62, 1.1, 0.09, 0.09), p("Petrol", 0, -0.48, 1.03, 1.1, 0.18, 0.76), p("Leather", -0.54, 0.1, -0.54, 0.26, 1.2, 0.06), p("Leather", 0.54, 0.1, -0.54, 0.26, 1.2, 0.06),
	},
	GearFreightPack = { p("Canvas", 0, 0.14, 0.99, 1, 1.04, 0.62), p("Leather", -0.27, 0.14, 1.31, 0.15, 1.04, 0.04), p("Leather", 0.27, 0.14, 1.31, 0.15, 1.04, 0.04) },
	GearWindrunner = { p("Petrol", -0.4, 0.12, -0.62, 0.68, 0.98, 0.16), p("Brass", -0.4, 0.3, -0.7, 0.6, 0.6, 0.06), p("Cream", -0.4, 0.3, -0.76, 0.34, 0.34, 0.34, BALL), p("Leather", 0.35, -0.2, -0.54, 1.3, 0.18, 0.06) },
	GearWindrunnerRings = { p("Brass", 0, 0, 0, 0.46, 0.05, 0.46), p("Brass", 0, 0, 0, 0.05, 0.46, 0.46) },
	GearHook = {
		p("Petrol", 0, 0, 0.37, 0.42, 0.4, 0.5), p("Canvas", 0, 0, -0.2, 0.5, 0.5, 0.62), p("Brass", 0, 0, 0.14, 0.66, 0.66, 0.08), p("Brass", 0, 0, -0.52, 0.66, 0.66, 0.08), p("Steel", 0, 0, -0.75, 0.24, 0.24, 0.4),
		p("Leather", 0, -0.56, 0.57, 0.26, 0.6, 0.28), p("Brass", 0, 0.42, 0.13, 0.08, 0.08, 0.5),
	},
	GearHookClaw = { p("Steel", 0, 0, -0.32, 0.12, 0.12, 0.6), p("Steel", 0, 0, -0.46, 0.1, 0.9, 0.14), p("Brass", 0, 0.52, -0.2, 0.08, 0.1, 0.42), p("Brass", 0, -0.52, -0.2, 0.08, 0.1, 0.42) },
	GearHookHolster = { p("Leather", 0.54, 0.02, 0, 0.08, 0.78, 0.6), p("Leather", 0, 0.3, 0.52, 1.06, 0.14, 0.04), p("Leather", 0, 0.3, -0.52, 1.06, 0.14, 0.04) },
	CrateFragile = { p("Wood", 0, -0.06, 0, 1.32, 0.7, 1), p("Straw", 0, 0.3, 0, 1.2, 0.06, 0.9), p("Leaf", -0.35, 0.5, 0, 0.24, 0.4, 0.24), p("Leaf", 0.3, 0.52, 0, 0.26, 0.44, 0.26) },
	CrateHeavy = { p("Wood", 0, 0, 0, 1.12, 1.08, 0.84), p("Steel", 0, 0.48, 0, 1.2, 0.13, 0.92), p("Steel", 0, -0.48, 0, 1.2, 0.13, 0.92) },
	CrateGlass = { p("Wood", 0, -0.06, 0, 1.32, 0.7, 1), p("Straw", 0, 0.3, 0, 1.2, 0.06, 0.9), p("Steel", 0, 0.45, -0.2, 0.92, 0.6, 0.04), p("Steel", 0, 0.45, 0.1, 0.92, 0.6, 0.04) },
	ParcelGlass = { p("Brass", 0, 0.05, 0, 0.26, 0.1, 0.26), p("Steel", 0, 0.33, 0, 0.36, 0.36, 0.08) },
	ParcelFragile = { p("Copper", 0, 0.1, 0, 0.26, 0.2, 0.26), p("Leaf", 0, 0.34, 0, 0.26, 0.28, 0.26) },
}

for low, like in { GearScrapDial = "GearMk2", GearDualCoil = "GearMk3", GearRivetline = "GearLinekeeper", GearShockCrate = "GearCradle", GearRailHarness = "GearFreight", GearRailPack = "GearFreightPack", GearTether = "GearWindrunner", GearTetherRings = "GearWindrunnerRings" } do
	PIECES[low] = PIECES[like] -- the same silhouette on the other side of the city
end

local PlainGear = {}

function PlainGear.has(assetName: any): boolean
	return PIECES[assetName] ~= nil
end

-- The parts of a piece, each with its place relative to the model's own origin. Not parented yet.
function PlainGear.parts(assetName: string): { Part }
	local parts = {}
	for _, piece in PIECES[assetName] do
		local look = LOOKS[piece.look]
		local part = Instance.new("Part")
		part.Name = "Plain" .. piece.look
		part.Shape = piece.shape or Enum.PartType.Block
		part.Size = piece.size
		part.Color = look.color
		part.Material = look.material
		part.Transparency = look.transparency or 0
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Anchored, part.Massless = true, true
		part.CFrame = CFrame.new(piece.at)
		table.insert(parts, part)
	end
	return parts
end

-- Hangs them on an origin, in the place of the drawn model.
function PlainGear.hang(origin: BasePart): { Instance }
	local scale = origin:GetAttribute("Scale")
	local fit = if typeof(scale) == "Vector3" then scale elseif type(scale) == "number" then Vector3.one * scale else Vector3.one
	local parts: { Instance } = {}
	for _, part in PlainGear.parts(origin:GetAttribute("Asset") :: string) do
		local place = CFrame.new(part.Position * fit)
		part.Size *= fit
		part.CFrame = origin.CFrame * place
		part.Anchored = false
		local weld = Instance.new("Weld")
		weld.Name = "ArtWeld"
		weld.Part0, weld.Part1 = origin, part
		weld.C0 = place
		weld.Parent = part
		part.Parent = origin.Parent
		table.insert(parts, part)
	end
	return parts
end

return PlainGear
