--!strict
--!native
--!optimize 2
-- Builder: turns the packed meshes and texture planes into parts, on the client, a little in every frame.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("CreatureForge")
local Data = ReplicatedStorage:WaitForChild("CreatureForgeData")
local Codec = require(Shared:WaitForChild("Codec"))

local Builder = {}

local BUDGET = 0.006 -- seconds of a frame
local AT_ONCE = 512
local PATIENCE = 20

export type Piece = {
	part: MeshPart, joint: number, offset: CFrame, look: string, channel: string?, dormant: boolean, glow: number,
	bones: { { bone: Bone, joint: number, rest: CFrame } }?, base: Color3,
}
export type Level = { folder: Folder, pieces: { Piece }, tris: number }

local clock = os.clock()
function Builder.breathe()
	if os.clock() - clock > BUDGET then
		task.wait()
		clock = os.clock()
	end
end
local breathe = Builder.breathe

local busy = false
-- One editable object at a time: clients have a small budget for them.
local function store(create: () -> any, fill: (any) -> ()): Content
	while busy do
		task.wait()
	end
	busy = true
	local object: any
	local ok, result = pcall(function()
		local deadline = os.clock() + PATIENCE
		object = create()
		while object == nil and os.clock() < deadline do
			task.wait(0.25)
			object = create()
		end
		assert(object, "no memory for an editable object")
		fill(object)
		local status, content = (AssetService :: any):CreateDataModelContentAsync(Content.fromObject(object))
		assert(status == Enum.CreateContentResult.Success and content, `the engine refused the content: {status}`)
		return content
	end)
	if object then
		object:Destroy()
	end
	busy = false
	assert(ok, result)
	return result :: Content
end

local looks: { [string]: SurfaceAppearance | boolean } = {}
local images: { EditableImage } = {} -- the maps of a SurfaceAppearance must be live images; they stay referenced here
local keeper: Folder? = nil

-- The maps of one material. Made once; the template stays in the world on a speck, or the engine would let go of them.
function Builder.look(texture: string): SurfaceAppearance?
	local known = looks[texture]
	if known == true then
		repeat
			task.wait()
		until looks[texture] ~= true
		known = looks[texture]
	end
	if known ~= nil then
		return if known == false then nil else known :: SurfaceAppearance
	end
	looks[texture] = true
	local ok, result = pcall(function()
		local textures = Data:WaitForChild("Textures")
		local info = Codec.json(textures, "index")
		local size = info.size
		local maps = Codec.texture(Codec.open(textures, texture), size, info.looks[texture], breathe)
		local content: { [string]: any } = {}
		for i, name in { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" } do
			if name ~= "MetalnessMap" or info.looks[texture].metal > 0 then
				local image = AssetService:CreateEditableImage({ Size = Vector2.new(size, size) })
				assert(image, "no memory for an image")
				image:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), maps[i])
				table.insert(images, image)
				content[name] = Content.fromObject(image)
				breathe()
			end
		end
		local look = (AssetService :: any):CreateSurfaceAppearanceAsync(content) :: SurfaceAppearance
		look.Name = "CF_" .. texture;
		(look :: any).AlphaMode = Enum.AlphaMode.Overlay
		return look
	end)
	if not ok then
		warn(`[CreatureForge] {texture}: {result}`)
		looks[texture] = false
		return nil
	end
	if not keeper then
		local folder = Instance.new("Folder")
		folder.Name = "CF_Keepers"
		folder.Parent = workspace
		keeper = folder
	end
	local speck = Instance.new("MeshPart")
	speck.Name = texture
	speck.Size = Vector3.one * 0.05
	speck.Anchored, speck.CanCollide, speck.CanQuery, speck.CanTouch = true, false, false, false
	speck.Position = Vector3.new(0, -60, 0);
	(result :: SurfaceAppearance).Parent = speck
	speck.Parent = keeper
	looks[texture] = result
	return result
end

local function portion<T>(list: { T }, from: number, to: number): { T }
	return table.move(list, from, to, 1, table.create(to - from + 1))
end

local function fill(mesh: any, source: Codec.Mesh, names: { string }?, places: { CFrame }?)
	local count = #source.positions
	local function add(kind: Enum.MeshAttribute, values: { any }, alphas: { number }?): { number }
		local ids = table.create(count)
		for from = 1, count, AT_ONCE do
			local to = math.min(count, from + AT_ONCE - 1)
			local added = if alphas then mesh:BatchAdd(kind, portion(values, from, to), portion(alphas, from, to)) else mesh:BatchAdd(kind, portion(values, from, to))
			table.move(added, 1, #added, from, ids)
			breathe()
		end
		return ids
	end
	local vertices = add(Enum.MeshAttribute.Vertex, source.positions)
	local others = { add(Enum.MeshAttribute.Normal, source.normals), add(Enum.MeshAttribute.UV, source.uvs), add(Enum.MeshAttribute.Color, source.colors, source.alphas) }
	local function corners(ids: { number }, from: number, to: number): { { number } }
		local result = table.create(to - from + 1)
		for i = from, to do
			local t = source.triangles[i]
			result[i - from + 1] = { ids[t[1]], ids[t[2]], ids[t[3]] }
		end
		return result
	end
	for from = 1, #source.triangles, AT_ONCE do
		local to = math.min(#source.triangles, from + AT_ONCE - 1)
		local faces = mesh:BatchAdd(Enum.MeshAttribute.Face, corners(vertices, from, to))
		for _, ids in others do
			mesh:BatchSetFaceAttributes(faces, corners(ids, from, to))
		end
		breathe()
	end
	if names and places and source.bones and source.weights then
		local ids = {}
		for i, name in names do
			ids[i] = mesh:AddBone({ Name = name, CFrame = places[i], Virtual = false })
		end
		for i, list in source.bones do
			local mine = table.create(#list)
			for k, b in list do
				mine[k] = ids[b]
			end
			mesh:SetVertexBones(vertices[i], mine)
			mesh:SetVertexBoneWeights(vertices[i], source.weights[i])
			if i % AT_ONCE == 0 then
				breathe()
			end
		end
	end
end

-- All parts of one level of detail, under a folder that is not in the world yet.
function Builder.level(info: any, lod: number, pivots: { Vector3 }): Level
	local data = Data:FindFirstChild(info.id) :: Instance
	local level = info.lods[lod + 1]
	local blob = Codec.open(data, `lod{lod}`)
	local folder = Instance.new("Folder")
	folder.Name = `LOD{lod}`
	local pieces: { Piece } = {}
	for _, row in level.rows :: { Codec.Row } do
		breathe()
		local look = info.looks[row.l]
		local source = Codec.mesh(blob, row, breathe)
		local centre = Vector3.new(row.c[1], row.c[2], row.c[3])
		local names, places
		if row.b then
			names, places = {}, {}
			for i, j in row.b :: { number } do
				(names :: any)[i] = info.joints[j + 1].n;
				(places :: any)[i] = CFrame.new(pivots[j + 1] - centre)
			end
		end
		local content = store(function()
			return AssetService:CreateEditableMesh()
		end, function(mesh)
			fill(mesh, source, names, places)
		end)
		local part = (AssetService :: any):CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise }) :: MeshPart
		part.Name = `{info.joints[row.j + 1].n}_{row.l}{if row.p then "_" .. row.p else ""}`
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = true, false, false, false, true
		local base = Color3.new(1, 1, 1)
		if look.glow > 0 then
			part.Material = Enum.Material.Neon
			base = Color3.fromRGB(look.colour[1], look.colour[2], look.colour[3])
			part.CastShadow = false
		else
			part.Material = Enum.Material.SmoothPlastic
			local template = if look.texture then Builder.look(look.texture) else nil
			if template then
				template:Clone().Parent = part
			end
			part.CastShadow = lod < 2 and row.nt >= 24
		end
		part.Color = base
		part.Transparency = 1 - look.alpha
		if look.alpha < 1 then
			(part :: any).DoubleSided = true
		end
		local bones
		if row.b then
			bones = {}
			for i, j in row.b :: { number } do
				local bone = Instance.new("Bone")
				bone.Name = (names :: any)[i]
				bone.CFrame = (places :: any)[i]
				bone.Parent = part
				table.insert(bones :: any, { bone = bone, joint = j + 1, rest = (places :: any)[i] })
			end
		end
		part.Parent = folder
		table.insert(pieces, {
			part = part, joint = row.j + 1, offset = CFrame.new(centre - pivots[row.j + 1]), look = row.l, channel = row.p, dormant = row.d == 1,
			glow = look.glow, bones = bones, base = base,
		})
	end
	return { folder = folder, pieces = pieces, tris = level.tris }
end

return Builder
