--!strict
-- UptownAsset: prepares a model from assets/uptown after the 3D Importer (Edit mode, command bar or plugin).
-- It reads the asset manifest (<Name>.json) and sets pivots, collision boxes, attachments, tags and motion data.
-- It has no gameplay: state, ownership and gravity belong to the game code.
--
--   local UptownAsset = require(path.UptownAsset)
--   UptownAsset.apply(workspace.CargoBoxRoof7, manifestJson)            -- imported Model + text of the .json
--   UptownAsset.dress(workspace.MarasKiosk, manifestJson, surfaceAppearancesFolder)  -- tiled assets only
--   UptownAsset.place(libraryFolder, placementsJson, originCFrame, parent) -- text of <Name>.placements.json

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")

local UptownAsset = {}

local function vec(t: { number }): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

local function decode(source: any): any
	return if type(source) == "string" then HttpService:JSONDecode(source) else source
end

local function hiddenPart(name: string, size: Vector3, cf: CFrame, collide: boolean, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = collide
	part.CanTouch = false
	part.CanQuery = collide
	part.CastShadow = false
	part.Parent = parent
	return part
end

-- Finds the asset origin from the imported meshes: the manifest stores the centre of every mesh relative to it.
local function findOrigin(meshes: { [string]: MeshPart }, manifest: any): CFrame
	for _, c in manifest.components do
		local part = meshes[c.name]
		if part then
			return part.CFrame * CFrame.new(-vec(c.centerFromAssetOrigin))
		end
	end
	error("No component of " .. manifest.name .. " was found in the model")
end

-- Returns the list of problems found (empty when the model matches the manifest).
function UptownAsset.apply(model: Model, source: any): { string }
	local manifest = decode(source)
	local problems: { string } = {}
	local meshes: { [string]: MeshPart } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			meshes[d.Name] = d
		end
	end
	local origin = findOrigin(meshes, manifest)

	for _, old in { "Collision", "Origin" } do
		local found = model:FindFirstChild(old)
		if found then
			found:Destroy()
		end
	end
	local root = hiddenPart("Origin", Vector3.one * 0.2, origin, false, model)
	model.PrimaryPart = root

	for _, c in manifest.components do
		local part = meshes[c.name]
		if not part then
			table.insert(problems, "missing mesh " .. c.name)
			continue
		end
		local size = vec(c.sizeStuds)
		if (part.Size - size):Abs():Max(Vector3.zero).Magnitude > 0.05 + size.Magnitude * 0.01 then
			table.insert(problems, `{c.name}: size {part.Size} but the manifest says {size} (check Scale Unit = Studs)`)
		end
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.DoubleSided = c.doubleSided == true
		part.PivotOffset = CFrame.new(vec(c.pivotFromMeshCenter))
		part:SetAttribute("Component", c.component)
		if c.kind == "neon" then
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromHex(c.colorSrgb)
		elseif c.kind == "glass" then
			part.Material = Enum.Material.Glass
			part.Color = Color3.fromHex(c.colorSrgb)
			part.Transparency = c.transparency
		elseif c.kind == "text" or c.kind == "textLit" or c.kind == "plain" then
			part.Material = Enum.Material.SmoothPlastic
			part.Color = Color3.fromHex(c.colorSrgb)
		end
		local motion = manifest.motion[c.component]
		if motion then
			part:SetAttribute("MotionType", motion.type)
			part:SetAttribute("MotionAxis", vec(motion.axis))
			part:SetAttribute("MotionMin", motion.min)
			part:SetAttribute("MotionMax", motion.max)
		end
	end

	local boxes = manifest.collision and manifest.collision.boxes or {}
	if #boxes > 0 then
		local folder = Instance.new("Folder")
		folder.Name = "Collision"
		for i, b in boxes do
			local q = b.quaternion
			local turn = if q then CFrame.new(0, 0, 0, q[1], q[2], q[3], q[4]) else CFrame.identity
			hiddenPart(`Box{i}`, vec(b.size), origin * CFrame.new(vec(b.center)) * turn, true, folder)
		end
		folder.Parent = model
	end

	for name, at in manifest.attachments do
		local a = Instance.new("Attachment")
		a.Name = name
		a.Position = vec(at)
		a.Parent = root
	end
	for _, tag in manifest.tags do
		CollectionService:AddTag(model, tag)
	end
	model:SetAttribute("AssetId", manifest.id)
	model:SetAttribute("AssetVersion", manifest.version)
	return problems
end

-- Dresses the tiled meshes. `materials` is a folder with one SurfaceAppearance per folder of assets/uptown/materials
-- (BrickRed, WoodCrate...). The mesh UVs already repeat at the right size. Returns the names that were not found.
function UptownAsset.dress(model: Model, source: any, materials: Instance): { string }
	local manifest = decode(source)
	local missing: { [string]: boolean } = {}
	for _, c in manifest.components do
		local part = if c.material then model:FindFirstChild(c.name, true) else nil
		if part and part:IsA("MeshPart") and (c.kind == "tile" or c.kind == "net" or c.kind == "window") then
			local name = string.sub(c.material, 5) -- drops the "UPT_" prefix
			local look = materials:FindFirstChild(name)
			if look then
				local old = part:FindFirstChildOfClass("SurfaceAppearance")
				if old then
					old:Destroy()
				end
				part.Color = Color3.new(1, 1, 1)
				look:Clone().Parent = part
			else
				missing[name] = true
			end
		end
	end
	local list = {}
	for name in missing do
		table.insert(list, name)
	end
	return list
end

-- Clones library models at the transforms of a placements file. Every library model must already have gone through apply().
-- originCFrame is the origin of the scene that owns the placements. Returns how many copies were made and what is missing.
function UptownAsset.place(library: Instance, source: any, originCFrame: CFrame, parent: Instance): (number, { string })
	local data = decode(source)
	local count, missing = 0, {}
	for _, item in data.items do
		local model = library:FindFirstChild(item.asset) :: Model?
		if not model then
			table.insert(missing, item.asset)
			continue
		end
		-- a kit component is placed by its own pivot; a whole asset by its origin
		local piece = Instance.new("Model")
		piece.Name = item.component or item.asset
		local pivot = model:GetPivot()
		for _, d in model:GetDescendants() do
			if d:IsA("MeshPart") and (item.component == nil or d:GetAttribute("Component") == item.component) then
				if item.component then
					pivot = d:GetPivot()
				end
				d:Clone().Parent = piece
			end
		end
		piece.WorldPivot = pivot
		if #piece:GetChildren() == 0 then
			table.insert(missing, `{item.asset}/{item.component}`)
			continue
		end
		for i, t in item.at do
			local copy = piece:Clone()
			local target = originCFrame * CFrame.new(t[1], t[2], t[3], t[4], t[5], t[6], t[7])
			local scale = Vector3.new(t[8], t[9], t[10])
			for _, p in copy:GetChildren() do
				if p:IsA("MeshPart") then
					local rel = pivot:ToObjectSpace(p.CFrame)
					p.Size *= scale -- kit components share the pivot axes, so a per-axis scale is safe
					p.CFrame = target * (rel.Rotation + rel.Position * scale)
				end
			end
			copy.Parent = parent
			count += 1
			if i % 200 == 0 then
				task.wait()
			end
		end
	end
	return count, missing
end

return UptownAsset
