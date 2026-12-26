--!strict
-- UptownArt: draws the original UPtown models on this client, from data inside the place and without uploaded assets.
--
-- A MeshPart made from an uploaded mesh would need a permanent asset id, which this project is not authorized to
-- create. So the place carries the meshes and colour textures as compact text, and each client builds them once.
-- The server only replicates small invisible "origin" parts, tagged UptownArtOrigin, that say which model goes where.
-- The first version built the meshes on the server: sending them to a client that had just joined starved the
-- simulation for several seconds, and that player's first grab was lost (GT-001 G02 and G03).
--
-- Everything here is decoration: no collision, no queries, no gameplay state. This is the one place that knows where
-- the art comes from, so moving to uploaded ids later changes only this module.

local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ArtDecoder = require(script.Parent.ArtDecoder)

type GroupInfo = {
	pieces: number,
	center: { number },
	material: string,
	texture: string?,
	color: { number }?,
	pivot: { number }?,
	transparency: number?,
	far: boolean?, -- part of the horizon: no shadows
}
type AssetInfo = { groups: { [string]: GroupInfo }, attachments: { [string]: { number } } }
type Index = { version: number, assets: { [string]: AssetInfo }, textures: { [string]: number } }

local ORIGIN_TAG = "UptownArtOrigin"
local SLICE_SECONDS = 0.004 -- building may use this much of a frame
local EDITABLE_PATIENCE_SECONDS = 10

local LOCK_ASSET = "CargoLock"
local DRUM_ANGLE = { OFF = 0, OPEN = 0, LOCKED = 180 } -- degrees about X, from the model's manifest
local LOCK_LAMPS = {
	OFF = { LampOff = true },
	OPEN = { LampRed = true, LampRedGlow = true },
	LOCKED = { LampGreen = true, LampGreenGlow = true },
}
local ALL_LAMPS = { "LampOff", "LampRed", "LampRedGlow", "LampGreen", "LampGreenGlow" }

local UptownArt = {}

local data = ReplicatedStorage:WaitForChild("GT002ArtData")
local index: Index = HttpService:JSONDecode((data:WaitForChild("Index") :: StringValue).Value)
local dressed: { [BasePart]: { Instance } } = {}
local ready = false

-- Time slicing: heavy steps call breathe(), which lets the frame go once building has used its share of it.
local frame, sliceFrame, sliceStartedAt = 0, -1, 0
RunService.Heartbeat:Connect(function()
	frame += 1
end)
local function breathe()
	while true do
		if sliceFrame ~= frame then
			sliceFrame, sliceStartedAt = frame, os.clock()
		end
		if os.clock() - sliceStartedAt < SLICE_SECONDS then
			return
		end
		task.wait()
	end
end

-- Builds a value once per name. Callers that arrive meanwhile wait for it; a failure is an error for each of them.
local function once<T>(build: (string) -> T): (string) -> T
	local values: { [string]: T } = {}
	local inWork: { [string]: boolean } = {}
	return function(name)
		while inWork[name] do
			task.wait()
		end
		if values[name] == nil then
			inWork[name] = true
			local ok, result = pcall(build, name)
			inWork[name] = nil
			assert(ok, result)
			values[name] = result
		end
		return values[name]
	end
end

local function vector(values: { number }): Vector3
	return Vector3.new(values[1], values[2], values[3])
end

local function readBlob(name: string, pieces: number): buffer
	local text = table.create(pieces)
	for i = 1, pieces do
		text[i] = (data:WaitForChild(`{name}.{i}`) :: StringValue).Value
	end
	return EncodingService:Base64Decode(buffer.fromstring(table.concat(text)))
end

-- Fills an editable object and keeps only the stored result of it. Clients have a strict memory budget for editable
-- objects, so there is one at a time, and a refusal is tried again: something else may be using the budget.
local editing = false
local function store(create: () -> any, fill: (any) -> ()): Content
	while editing do
		task.wait()
	end
	editing = true
	local object: any
	local ok, result = pcall(function()
		local deadline = os.clock() + EDITABLE_PATIENCE_SECONDS
		object = create()
		while object == nil and os.clock() < deadline do
			task.wait(0.25)
			object = create()
		end
		assert(object, "no memory for an editable object")
		breathe()
		fill(object)
		local status, content = AssetService:CreateDataModelContentAsync(Content.fromObject(object))
		assert(status == Enum.CreateContentResult.Success and content, `the engine refused the content: {status.Name}`)
		return content
	end)
	if object then
		object:Destroy()
	end
	editing = false
	assert(ok, result)
	return result :: Content
end

local getTexture = once(function(name: string): Content
	local pixels, size = ArtDecoder.texture(readBlob(`t.{name}`, index.textures[name]), breathe)
	return store(function()
		return AssetService:CreateEditableImage({ Size = size })
	end, function(image: EditableImage)
		image:WritePixelsBuffer(Vector2.zero, size, pixels)
	end)
end)

local function fillMesh(mesh: EditableMesh, source: ArtDecoder.Mesh)
	local vertexIds = mesh:BatchAdd(Enum.MeshAttribute.Vertex, source.positions)
	local normalIds = mesh:BatchAdd(Enum.MeshAttribute.Normal, source.normals)
	local uvIds = mesh:BatchAdd(Enum.MeshAttribute.UV, source.uvs)
	local colorIds = if source.colors
		then (mesh :: any):BatchAdd(Enum.MeshAttribute.Color, source.colors, source.alphas)
		else nil

	local function corners(ids: { number }): { { number } }
		local result = table.create(#source.triangles)
		for i, triangle in source.triangles do
			result[i] = { ids[triangle[1]], ids[triangle[2]], ids[triangle[3]] }
		end
		return result
	end
	local faceIds = mesh:BatchAdd(Enum.MeshAttribute.Face, corners(vertexIds))
	mesh:BatchSetFaceAttributes(faceIds, corners(normalIds))
	mesh:BatchSetFaceAttributes(faceIds, corners(uvIds))
	if colorIds then
		mesh:BatchSetFaceAttributes(faceIds, corners(colorIds))
	end
end

local function buildPart(assetName: string, groupName: string, info: GroupInfo): MeshPart
	breathe()
	local source = ArtDecoder.mesh(readBlob(`m.{assetName}.{groupName}`, info.pieces))
	local content = store(function()
		return AssetService:CreateEditableMesh()
	end, function(mesh: EditableMesh)
		fillMesh(mesh, source)
	end)
	local part = AssetService:CreateMeshPartAsync(content, {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise, -- merged pieces lose whole windows at a lower detail
	})
	part.Name = groupName
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CFrame = CFrame.new(vector(info.center))
	part.Material = (Enum.Material :: any)[info.material]
	part.Color = if info.color then Color3.fromRGB(info.color[1], info.color[2], info.color[3]) else Color3.new(1, 1, 1)
	part.Transparency = info.transparency or 0
	part.CastShadow = part.Material ~= Enum.Material.Neon and part.Transparency == 0 and not info.far
	if info.texture then
		part.TextureContent = getTexture(info.texture)
	end
	if info.pivot then
		part.PivotOffset = CFrame.new(vector(info.pivot) - vector(info.center))
	end
	return part
end

-- The meshes of a model, each placed relative to the model's own origin. Built on first use; yields only until then.
-- Clone them; never change them.
local getMeshes = once(function(assetName: string): { MeshPart }
	local info = index.assets[assetName]
	assert(info, `unknown art asset "{assetName}"`)
	-- The slow part is waiting for the engine to store each piece, so all pieces wait together.
	local meshes: { MeshPart } = {}
	local waiting, failure = 0, nil :: string?
	for groupName, group in info.groups do
		waiting += 1
		task.spawn(function()
			local ok, result = pcall(buildPart, assetName, groupName, group)
			if ok then
				table.insert(meshes, result :: MeshPart)
			else
				failure = tostring(result)
			end
			waiting -= 1
		end)
	end
	while waiting > 0 do
		task.wait()
	end
	assert(failure == nil, failure)
	return meshes
end)
UptownArt.getMeshes = getMeshes

function UptownArt.has(assetName: string): boolean
	return index.assets[assetName] ~= nil
end

-- True once every placement that was in the world when this client started is drawn.
function UptownArt.isReady(): boolean
	return ready
end

-- Shows a lock state on the meshes of one lock. The drum is posed from the base each time, never from its last pose.
function UptownArt.poseLock(meshes: { Instance }, state: string)
	local visible = LOCK_LAMPS[state] or LOCK_LAMPS.OFF
	for _, mesh in meshes do
		if table.find(ALL_LAMPS, mesh.Name) then
			(mesh :: MeshPart).Transparency = if visible[mesh.Name] then 0 else 1
		elseif mesh.Name == "Drum" then
			local weld = mesh:FindFirstChild("ArtWeld") :: Weld
			local pivot = (mesh :: MeshPart).PivotOffset
			local turn = pivot * CFrame.Angles(math.rad(DRUM_ANGLE[state] or 0), 0, 0) * pivot:Inverse()
			weld.C1 = turn:Inverse()
		end
	end
end

-- Hangs a model's meshes on its origin part: fixed in the world, or welded without weight to an avatar's rig.
-- The origin's attributes choose the model (Asset), some of its groups (Groups, optional) and its size (Scale, optional).
function UptownArt.dress(origin: BasePart)
	local assetName = origin:GetAttribute("Asset")
	if type(assetName) ~= "string" or dressed[origin] then
		return
	end
	local parts: { Instance } = {}
	dressed[origin] = parts
	local groups = origin:GetAttribute("Groups")
	local wanted = if type(groups) == "string" then string.split(groups, ",") else nil
	local scale = origin:GetAttribute("Scale")
	local size = if type(scale) == "number" then scale else 1
	local meshes = getMeshes(assetName)
	if dressed[origin] ~= parts or not origin:IsDescendantOf(workspace) then -- it left while the model was being built
		return
	end
	for _, mesh in meshes do
		if wanted == nil or table.find(wanted, mesh.Name) then
			local part = mesh:Clone()
			local place = CFrame.new(mesh.Position * size) * mesh.CFrame.Rotation
			part.Size *= size
			part.PivotOffset = CFrame.new(mesh.PivotOffset.Position * size) * mesh.PivotOffset.Rotation
			part.CFrame = origin.CFrame * place
			if not origin.Anchored then
				part.Anchored = false
				local weld = Instance.new("Weld")
				weld.Name = "ArtWeld"
				weld.Part0 = origin
				weld.Part1 = part
				weld.C0 = place
				weld.Parent = part
			end
			part.Parent = origin.Parent
			table.insert(parts, part)
		end
	end
	if assetName == LOCK_ASSET and origin.Parent and not origin.Anchored then
		local rig = origin.Parent
		local function show()
			UptownArt.poseLock(parts, tostring(rig:GetAttribute("LockState")))
		end
		rig:GetAttributeChangedSignal("LockState"):Connect(show)
		show()
	end
end

local function undress(origin: BasePart)
	local parts = dressed[origin]
	dressed[origin] = nil
	for _, part in parts or {} do
		part:Destroy()
	end
end

local function tryDress(origin: Instance)
	if origin:IsA("BasePart") and origin:IsDescendantOf(workspace) then
		local ok, message = pcall(UptownArt.dress, origin)
		if not ok then
			warn(`[UptownArt] {origin:GetFullName()} stays undressed: {message}`)
		end
	end
end

-- Dresses every origin in the world, now and from now on, and builds the models that only avatars carry in advance.
function UptownArt.start()
	local startedAt = os.clock()
	CollectionService:GetInstanceAddedSignal(ORIGIN_TAG):Connect(tryDress)
	CollectionService:GetInstanceRemovedSignal(ORIGIN_TAG):Connect(function(origin)
		undress(origin :: BasePart)
	end)
	task.spawn(function()
		local waiting = 0
		local function together(callback: (any) -> (), argument: any)
			waiting += 1
			task.spawn(function()
				callback(argument)
				waiting -= 1
			end)
		end
		for _, origin in CollectionService:GetTagged(ORIGIN_TAG) do
			together(tryDress, origin)
		end
		for assetName in index.assets do
			together(function(name)
				pcall(getMeshes, name) -- whoever needs the model reports the failure
			end, assetName)
		end
		while waiting > 0 do
			task.wait()
		end
		ready = true
		if RunService:IsStudio() then
			print(string.format("[UptownArt] drawn in %.2f s", os.clock() - startedAt))
		end
	end)
end

return UptownArt
