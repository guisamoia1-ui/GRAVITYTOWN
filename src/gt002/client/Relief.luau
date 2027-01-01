--!strict
-- Relief: gives the drawn town the relief and the gloss of its materials: joints of paving, bricks, slates, planks, hammered
-- iron, worn bronze. The build packs each family as slopes and roughness (tools/art/Relief.cs). This client unfolds them
-- into maps that live in its own memory and hangs them on the parts: nothing is uploaded and no asset id is used. The colour of a part stays what
-- UptownArt gave it, so a device that shows no relief sees the same town with plainer surfaces.
--
-- The maps come after the town itself, one family at a time, so nobody waits longer to play. At LOW there are none.

local AssetService = game:GetService("AssetService")

local ArtDecoder = require(script.Parent.ArtDecoder)
local Quality = require(script.Parent.Quality)
local UptownArt = require(script.Parent.UptownArt)

local ATTRIBUTE = "Relief" -- on a part: its family (UptownArt.buildPart)
local PAINTED = "Painted" -- on a part: it has a colour of its own (UptownArt.paint), with maps and without
local NAME = "ReliefMaps"
local START_SECONDS = 1.5 -- after the town is ready
local METAL_POINTS = 4 -- how metallic a family is, the same everywhere: the smallest picture will do

local KEPT_AT = Vector3.new(0, -380, 0) -- below everything

local Relief = {}

local looks: { [string]: SurfaceAppearance } = {}
local shades: { [string]: Color3 } = {} -- of the families whose colour is in their vertices: as dark as their grain made them
local early: { [string]: { Instance } } = {} -- drawn before the maps of their family came
local images: { EditableImage } = {} -- the maps are read from these for as long as they are shown
local keepers: Folder? = nil
local started = false

local function wanted(): boolean
	return Quality.getLook().relief
end

-- Puts the maps of its family on a part, or takes them away: whatever this device shows now. Cheap when nothing changes.
function Relief.refresh(part: Instance)
	local family = part:GetAttribute(ATTRIBUTE)
	if type(family) ~= "string" then
		return
	end
	local look = if wanted() then looks[family] else nil
	local now = part:FindFirstChild(NAME)
	local shaded = shades[family] and not part:GetAttribute(PAINTED)
	if look and now == nil then
		if shaded then
			(part :: BasePart).Color = shades[family]
		end
		look:Clone().Parent = part
	elseif look == nil and now then
		now:Destroy()
		if shaded then
			(part :: BasePart).Color = Color3.new(1, 1, 1)
		end
	elseif look == nil and wanted() then
		early[family] = early[family] or {}
		table.insert(early[family], part)
	end
end

local function image(size: Vector2, pixels: buffer): EditableImage?
	local ok, result = pcall(function()
		return AssetService:CreateEditableImage({ Size = size })
	end)
	if not ok or result == nil then
		return nil
	end
	result:WritePixelsBuffer(Vector2.zero, size, pixels)
	table.insert(images, result)
	return result
end

-- With maps on it a part shows either a picture or the colours of its vertices, not both. Paving and bricks bring the
-- picture; iron, wood, plaster and roofs of many colours keep their vertices, as dark as their grain would have made them.
local function build(family: string, surface: UptownArt.Surface): SurfaceAppearance?
	local data = UptownArt.relief(family)
	if data == nil then
		return nil
	end
	local maps = ArtDecoder.relief(data, UptownArt.breathe)
	local normal = image(maps.normalSize, maps.normal)
	UptownArt.breathe()
	local rough = image(maps.roughSize, maps.rough)
	if normal == nil or rough == nil then
		return nil
	end
	local content: { [string]: Content } = { NormalMap = Content.fromObject(normal), RoughnessMap = Content.fromObject(rough) }
	if surface.texture then
		local pixels, size = UptownArt.pixels(surface.texture)
		local colour = image(size, pixels)
		if colour == nil then
			return nil
		end
		content.ColorMap = Content.fromObject(colour)
		UptownArt.breathe()
	end
	if surface.metal > 0 then
		local pixels, level = buffer.create(METAL_POINTS * METAL_POINTS * 4), math.round(surface.metal * 255)
		for at = 0, buffer.len(pixels) - 4, 4 do
			buffer.writeu32(pixels, at, bit32.bor(level, level * 0x100, level * 0x10000, 0xFF000000))
		end
		local map = image(Vector2.one * METAL_POINTS, pixels)
		if map then
			content.MetalnessMap = Content.fromObject(map)
		end
	end
	local look = (AssetService :: any):CreateSurfaceAppearanceAsync(content) :: SurfaceAppearance
	look.Name = NAME
	if surface.shade then
		shades[family] = Color3.new(surface.shade, surface.shade, surface.shade)
	end
	return look
end

-- The engine throws the maps of a live image away once no part in the world wears them, and never fetches them again: a lawn
-- came back white after a walk through a ward without one. One speck of every family, out of sight, keeps them.
local function keep(family: string, look: SurfaceAppearance)
	local folder = keepers
	if folder == nil then
		folder = Instance.new("Folder");
		(folder :: Folder).Name = "ReliefKeepers";
		(folder :: Folder).Parent = workspace
		keepers = folder
	end
	local speck = Instance.new("MeshPart")
	speck.Name = family
	speck.Size = Vector3.one * 0.05
	speck.Anchored, speck.CanCollide, speck.CanQuery, speck.CanTouch, speck.CastShadow = true, false, false, false, false
	speck.Position = KEPT_AT
	look:Clone().Parent = speck
	speck.Parent = folder
end

-- Everything that stands in the world now.
local function refreshAll()
	for _, name in { "WardDress", "GT002Art" } do
		local town = workspace:FindFirstChild(name)
		for i, part in if town then town:GetDescendants() else {} do
			if part:IsA("MeshPart") then
				Relief.refresh(part)
			end
			if i % 64 == 0 then
				UptownArt.breathe()
			end
		end
	end
end

local function load()
	if started or not wanted() then
		return
	end
	started = true
	while not UptownArt.isReady() do
		task.wait(0.5)
	end
	task.wait(START_SECONDS)
	local families, surfaces = UptownArt.reliefs()
	for _, family in families do
		local ok, look = pcall(build, family, surfaces[family])
		if ok and look then
			looks[family] = look
			keep(family, look)
			for i, part in early[family] or {} do
				Relief.refresh(part)
				if i % 64 == 0 then
					UptownArt.breathe()
				end
			end
			early[family] = nil
		else
			warn(`[Relief] {family} stays plain: {if ok then "no data or no memory" else look}`)
		end
	end
end

function Relief.start()
	UptownArt.onDrawn(function(part)
		Relief.refresh(part)
	end)
	Quality.onChanged(function()
		load()
		refreshAll()
	end)
	task.spawn(load)
end

return Relief
