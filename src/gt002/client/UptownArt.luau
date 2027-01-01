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
-- the art comes from, so moving to uploaded ids later changes only this module. A client that cannot draw it gets
-- PlainTown instead.

local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ArtDecoder = require(script.Parent.ArtDecoder)
local ArtPost = require(script.Parent.ArtPost)
local MeshFiller = require(script.Parent.MeshFiller)
local SyncGate = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("SyncGate"))
local PlainGear = require(script.Parent.PlainGear)
local PlainTown = require(script.Parent.PlainTown)
local Side = require(script.Parent.Side)
local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("WorldRegistry"))
local Regions = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Regions"))

export type GroupInfo = {
	pieces: number,
	center: { number },
	material: string,
	texture: string?,
	color: { number }?,
	pivot: { number }?,
	transparency: number?,
	cut: boolean?, -- its texture has holes: leaves, seen from both sides
	relief: string?, -- the family of its surface (Relief)
	far: boolean?, -- part of the horizon: no shadows
	near: boolean?, -- small things nobody misses from afar: no shadows, and LookControl shows them from near only
}
export type Surface = { pieces: number, metal: number, texture: string?, shade: number? }
type AssetInfo = { groups: { [string]: GroupInfo }, attachments: { [string]: { number } } }
type Index = { version: number, assets: { [string]: AssetInfo }, textures: { [string]: number }, sky: { [string]: number }?, reliefs: { [string]: Surface }, wards: { [string]: number }, later: { string }, shelf: { string }, home: { string } }

local ORIGIN_TAG = "UptownArtOrigin"
local SLICE_SHARE = 0.25 -- building may use this much of each frame: as much of a second on a slow device as on a quick one
local SLICE_SECONDS = NumberRange.new(0.004, 0.01) -- and never less or more than this
local SLICE_BEFORE_CONTROL = 0.014 -- while the player's controls are still off (SyncGate) nobody feels a longer frame
local SLICE_COVERED = 0.022 -- while a still picture hides the town (ChoiceScreen) nobody sees one either
local EDITABLE_PATIENCE_SECONDS = 10
local PIECES_IN_WORK = 12 -- decoded pieces held in memory at the same time
local HORIZON = 10000 -- farther than anything else: what is horizon and nothing more
local HEART = "^Heart" -- of that, what stands in the middle of the view from the first square (ArtShelf sends it first)
local OPENING_SECONDS, OPENING_SHARE = 20, 0.42 -- once one can walk, the town around the first square is still arriving
local EDITABLES_IN_WORK = 3
local CARGO_ASSETS = { CrateMedium = true, CargoBoxRoof7 = true } -- the boxes of the contracts: they always show, if only as a plain box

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
-- The models that the server keeps until this client asks for them (ArtShelf).
local onShelf: { [string]: boolean } = {}
for _, assetName in index.shelf do
	onShelf[assetName] = true
end
local ofFoundingBlock: { [string]: boolean } = {} -- drawn for couriers of Uptown only
for _, assetName in index.home do
	ofFoundingBlock[assetName] = true
end
local dressed: { [BasePart]: { Instance } } = {}
-- To see and test the town of a client that is not allowed to build meshes: every build fails, as it would there.
local blocked = ReplicatedStorage:WaitForChild("GravityTown"):GetAttribute("PlainTown") == true
local ready = false
local failures = 0
local drawnHandlers: { (MeshPart, GroupInfo) -> () } = {}

-- Time slicing: heavy steps call breathe(), which lets the frame go once building has used its share of it. A step between
-- two calls must be short, whatever the size of the model: the frame waits for it.
local frame, sliceFrame, sliceStartedAt, slice = 0, -1, 0, SLICE_SECONDS.Min
local covered = false
local usualFrame, openFor = 1 / 60, 0
RunService.Heartbeat:Connect(function(deltaTime)
	frame += 1
	usualFrame += (math.min(deltaTime, 0.1) - usualFrame) * 0.05
	if SyncGate.isOpen() then
		openFor += deltaTime
	end
	local share = if openFor < OPENING_SECONDS then OPENING_SHARE else SLICE_SHARE
	slice = if covered then SLICE_COVERED elseif openFor > 0 then math.clamp(usualFrame * share, SLICE_SECONDS.Min, SLICE_SECONDS.Max) else SLICE_BEFORE_CONTROL
end)
local function breathe()
	while true do
		if sliceFrame ~= frame then
			sliceFrame, sliceStartedAt = frame, os.clock()
		end
		if os.clock() - sliceStartedAt < slice then
			return
		end
		task.wait()
	end
end

-- The screen in front of the town says when it comes and when it goes.
function UptownArt.setCovered(value: boolean)
	covered = value
end

UptownArt.breathe = breathe -- placing a ward shares the same part of the frame: the two together never take twice as much

-- Lets `width` callers through at a time, in the order in which they came. Returns enter and leave.
local function newGate(width: number): (() -> (), () -> ())
	local inside, line = 0, {} :: { thread }
	return function()
		if inside < width then
			inside += 1
		else
			table.insert(line, coroutine.running())
			coroutine.yield()
		end
	end, function()
		local following = table.remove(line, 1)
		if following then
			task.defer(following) -- it takes this caller's place
		else
			inside -= 1
		end
	end
end
local enterWork, leaveWork = newGate(PIECES_IN_WORK)
local enterEditing, leaveEditing = newGate(EDITABLES_IN_WORK)

-- Builds a value once per name. Callers that arrive meanwhile wait for it; a failure is an error for each of them. The
-- second function forgets a value, so that it is built again when somebody asks.
local function once<T>(build: (string) -> T): ((string) -> T, (string) -> T?)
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
	end, function(name)
		local value = values[name]
		values[name] = nil
		return value
	end
end

local function vector(values: { number }): Vector3
	return Vector3.new(values[1], values[2], values[3])
end

-- Each piece is a whole number of Base64 groups (tools/build-art.ps1), so the pieces are decoded one by one.
local function readBlob(name: string, pieces: number, parcel: { [string]: string }?, pause: (() -> ())?): buffer
	local parts, size = table.create(pieces), 0
	for i = 1, pieces do
		local piece = `{name}.{i}`
		local text = if parcel then parcel[piece] else (data:WaitForChild(piece) :: StringValue).Value
		parts[i] = EncodingService:Base64Decode(buffer.fromstring(text))
		size += buffer.len(parts[i]);
		(pause or breathe)()
	end
	if pieces == 1 then
		return parts[1]
	end
	local whole, at = buffer.create(size), 0
	for _, part in parts do
		buffer.copy(whole, at, part)
		at += buffer.len(part)
	end
	return whole
end

-- Fills an editable object and keeps only the stored result of it. Clients have a strict memory budget for editable
-- objects, so there are few at a time, and a refusal is tried again: something else may be using the budget.
local function store(create: () -> any, fill: (any) -> ()): Content
	enterEditing()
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
	leaveEditing()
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

-- One of the pictures of the place that the build put among the textures, or nil. Yields until it is built.
function UptownArt.picture(name: string): Content?
	if blocked or index.textures[name] == nil then
		return nil
	end
	local ok, content = pcall(getTexture, name)
	return if ok then content else nil
end

local function buildPart(assetName: string, groupName: string, info: GroupInfo, parcel: { [string]: string }?): MeshPart
	breathe()
	local source = ArtDecoder.mesh(readBlob(`m.{assetName}.{groupName}`, info.pieces, parcel), breathe)
	local content = store(function()
		return AssetService:CreateEditableMesh()
	end, function(mesh: EditableMesh)
		MeshFiller.fill(mesh, source, breathe)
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
	part.CastShadow = part.Material ~= Enum.Material.Neon and part.Transparency == 0 and not info.far and not info.near
	if info.texture then
		part.TextureContent = getTexture(info.texture)
	end
	if info.cut then
		(part :: any).DoubleSided = true
	end
	if info.relief then
		part:SetAttribute("Relief", info.relief)
	end
	if info.pivot then
		part.PivotOffset = CFrame.new(vector(info.pivot) - vector(info.center))
	end
	return part
end

-- The meshes of a model, each placed relative to the model's own origin. Built on first use; yields only until then.
-- Clone them; never change them.
local getMeshes, forgetMeshes = once(function(assetName: string): { MeshPart }
	local info = index.assets[assetName]
	assert(info, `unknown art asset "{assetName}"`)
	assert(not blocked, "building meshes is switched off")
	local parcel = if onShelf[assetName] then ArtPost.fetch(assetName) else nil
	assert(parcel or not onShelf[assetName], `{assetName} did not arrive`)
	-- The slow part is waiting for the engine to store each piece, so several pieces wait together.
	local meshes: { MeshPart } = {}
	local waiting, failure = 0, nil :: string?
	for groupName, group in info.groups do
		waiting += 1
		task.spawn(function()
			enterWork()
			local ok, result = pcall(buildPart, assetName, groupName, group, parcel)
			leaveWork()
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

-- The families of surfaces that have a relief, those that fill the view first.
function UptownArt.reliefs(): ({ string }, { [string]: Surface })
	local list = {}
	for family in index.reliefs do
		table.insert(list, family)
	end
	table.sort(list, function(a, b)
		local x, y = index.reliefs[a].pieces, index.reliefs[b].pieces
		return x > y or (x == y and a < b)
	end)
	return list, index.reliefs
end

-- Paints one clone of a mesh: its shape and the shadows in its vertices stay shared with all the others. A picture would
-- hide the colour, so the part gives its own up; the relief of its family still gives it joints and tiles.
function UptownArt.paint(part: MeshPart, color: Color3)
	local family = part:GetAttribute("Relief")
	local surface = if type(family) == "string" then index.reliefs[family] else nil
	local shade = surface and surface.shade or 1
	part.TextureContent = Content.none
	part.Color = Color3.new(color.R * shade, color.G * shade, color.B * shade)
	part:SetAttribute("Painted", true)
end

-- The pixels of a texture of the place. Yields.
function UptownArt.pixels(name: string): (buffer, Vector2)
	return ArtDecoder.texture(readBlob(`t.{name}`, index.textures[name]), breathe)
end

-- One of the files of the sky (tools/blender/sky.py), still packed, or nil when this build has none. The painting of
-- the sky has its own share of a frame: `pause`. Yields.
function UptownArt.sky(name: string, pause: () -> ()): buffer?
	local pieces = if index.sky then index.sky[name] else nil
	return if pieces then readBlob(`s.{name}`, pieces, nil, pause) else nil
end

-- The packed relief of a family, or nil when it does not come. Yields.
function UptownArt.relief(family: string): buffer?
	local info = index.reliefs[family]
	local parcel = if info and not blocked then ArtPost.fetch(`Relief{family}`) else nil
	return if parcel then readBlob(`m.Relief{family}.Map`, info.pieces, parcel) else nil
end

-- Brings the data of these models here, without building anything. False when some of it does not come.
function UptownArt.bring(assetNames: { string }): boolean
	local waiting, complete = 0, true
	for _, assetName in assetNames do
		if onShelf[assetName] and not blocked then
			waiting += 1
			task.spawn(function()
				complete = ArtPost.fetch(assetName) ~= nil and complete
				waiting -= 1
			end)
		end
	end
	while waiting > 0 do
		task.wait()
	end
	return complete
end

-- The model is not needed for a while: its memory goes free. Clones of it that are still in the world keep working.
function UptownArt.release(assetName: string)
	for _, mesh in forgetMeshes(assetName) or {} do
		mesh:Destroy()
	end
end

-- What the build says about a model, or nil.
function UptownArt.info(assetName: string): AssetInfo?
	return index.assets[assetName]
end

-- The wards that have a pack to draw (WardArt).
function UptownArt.wards(): { string }
	local list = {}
	for id in index.wards do
		table.insert(list, id)
	end
	table.sort(list)
	return list
end

function UptownArt.pack(wardId: string): any
	return HttpService:JSONDecode((data:WaitForChild(`Ward.{wardId}`) :: StringValue).Value)
end

function UptownArt.has(assetName: string): boolean
	return index.assets[assetName] ~= nil
end

-- Calls back for every mesh placed in the world, after it has its place.
function UptownArt.onDrawn(handler: (MeshPart, GroupInfo, boolean?) -> ())
	table.insert(drawnHandlers, handler)
end

-- Tells the others about a mesh that somebody else placed. `furniture`: whoever placed it also takes it away with distance, or it is
-- seen from afar as a whole.
function UptownArt.announce(part: MeshPart, info: GroupInfo, furniture: boolean?)
	for _, handler in drawnHandlers do
		handler(part, info, furniture)
	end
end

-- True once every placement that was in the world when this client started is drawn.
-- Where the city is drawn for: what the camera looks at, or the place that somebody away from it will be shown next.
UptownArt.watched = nil :: Vector3?
function UptownArt.focus(): Vector3
	return UptownArt.watched or workspace.CurrentCamera.Focus.Position
end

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
-- The origin's attributes choose the model (Asset), some of its groups (Groups, optional) and its size (Scale, optional: a
-- number, or a Vector3 for what is stretched to a limb).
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
	local size = if typeof(scale) == "Vector3" then scale elseif type(scale) == "number" then Vector3.one * scale else Vector3.one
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
			if origin.Anchored then
				for _, handler in drawnHandlers do
					handler(part, index.assets[assetName].groups[part.Name])
				end
			end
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

-- The meshes that hang on an origin now; empty until they are built.
function UptownArt.partsOf(origin: BasePart): { Instance }
	return dressed[origin] or {}
end

function UptownArt.undress(origin: BasePart)
	local parts = dressed[origin]
	dressed[origin] = nil
	for _, part in parts or {} do
		part:Destroy()
	end
end

local function tryDress(origin: Instance)
	-- What stands in a ward beyond the founding block is drawn with that ward.
	if origin:IsA("BasePart") and origin:IsDescendantOf(workspace) and origin:GetAttribute("Ward") == nil then
		if origin.Anchored and Side.world() ~= "UPTOWN" then
			return -- the founding block, for somebody who is not there
		end
		local plain = PlainTown.isShown()
		local ok, message = true, nil :: any
		if not plain then
			ok, message = pcall(UptownArt.dress, origin)
		end
		if (plain or not ok) and not origin.Anchored then
			local assetName = origin:GetAttribute("Asset") :: any
			if CARGO_ASSETS[assetName] then
				dressed[origin] = { PlainTown.box(origin) }
			elseif PlainGear.has(assetName) then
				dressed[origin] = PlainGear.hang(origin)
			end
		end
		if not ok then
			failures += 1
			PlainTown.standIn(origin)
			warn(`[UptownArt] {origin:GetFullName()} stays undressed: {message}`)
		end
	end
end

-- The founding block goes, and the memory of its models: this courier has left it for the other side of the city.
function UptownArt.leaveHome()
	for _, origin in CollectionService:GetTagged(ORIGIN_TAG) do
		if origin:IsA("BasePart") and origin.Anchored and origin:GetAttribute("Ward") == nil then
			UptownArt.undress(origin)
			breathe()
		end
	end
	for assetName in ofFoundingBlock do
		UptownArt.release(assetName)
	end
end

-- How far a placed model stands from a point. Whole streets are one model with its origin at 0, so the middle of its
-- nearest piece counts, not the origin; the horizon comes after everything else.
local function distanceTo(origin: BasePart, from: Vector3): number
	local info = index.assets[origin:GetAttribute("Asset") :: any]
	local nearest = math.huge
	for _, group in if info then info.groups else {} do
		local distance = (origin.CFrame:PointToWorldSpace(vector(group.center)) - from).Magnitude
		nearest = math.min(nearest, if group.far then HORIZON + distance else distance)
	end
	return nearest
end

-- Dresses every origin in the world, now and from now on. The models that only avatars carry come first: they are small
-- and the first contract needs them within seconds. Then, for a courier of Uptown, the founding block, from where they start
-- outwards; its horizon, the rock it stands on above all, once the block stands. Everything else, Downtown's first ward
-- included, is drawn by WardArt.
function UptownArt.start()
	local startedAt = os.clock()
	CollectionService:GetInstanceAddedSignal(ORIGIN_TAG):Connect(tryDress)
	CollectionService:GetInstanceRemovedSignal(ORIGIN_TAG):Connect(function(origin)
		UptownArt.undress(origin :: BasePart)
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
		local common, lost = 0, 0
		local placed = {}
		for _, origin in CollectionService:GetTagged(ORIGIN_TAG) do
			if origin:IsA("BasePart") and origin:GetAttribute("Ward") == nil then
				placed[origin:GetAttribute("Asset")] = true
			end
		end
		for _, assetName in index.later do
			placed[assetName] = true -- the wards' own models wait until somebody comes near
		end
		-- What others wear and carry already: whoever comes later gets no signal for it.
		for _, origin in CollectionService:GetTagged(ORIGIN_TAG) do
			if origin:IsA("BasePart") and not origin.Anchored then
				together(tryDress, origin)
			end
		end
		for assetName in index.assets do
			if not placed[assetName] and not ofFoundingBlock[assetName] then
				common += 1
				together(function(name)
					if not pcall(getMeshes, name) then -- whoever needs the model reports the failure
						lost += 1
					end
				end, assetName)
			end
		end
		local side = Side.awaitWorld()
		startedAt = os.clock()
		local origins, distances = {}, {}
		if side == "UPTOWN" then
			local pad = WorldRegistry.resolveCheckpoint(Regions.of(side).checkpoint)
			local from = if pad then pad.part.Position else Vector3.zero
			for _, origin in CollectionService:GetTagged(ORIGIN_TAG) do
				if origin:IsA("BasePart") and origin.Anchored and origin:GetAttribute("Ward") == nil then
					table.insert(origins, origin)
					distances[origin] = distanceTo(origin, from)
				end
			end
			table.sort(origins, function(a, b)
				return distances[a] < distances[b]
			end)
		end
		local horizon = {}
		for _, origin in origins do
			if distances[origin] < HORIZON then
				together(tryDress, origin)
			else
				table.insert(horizon, origin)
			end
		end
		while waiting > 0 do
			task.wait()
		end
		if failures > #origins / 2 or lost > common / 2 then -- no permission or no memory for editable meshes
			PlainTown.show()
		end
		ready = true
		if RunService:IsStudio() then
			print(string.format("[UptownArt] drawn in %.2f s", os.clock() - startedAt))
		end
		for _, origin in horizon do
			if string.find(origin:GetAttribute("Asset"), HEART) then
				together(tryDress, origin)
			end
		end
		for _, origin in horizon do
			if not string.find(origin:GetAttribute("Asset"), HEART) then
				tryDress(origin)
			end
		end
	end)
end

return UptownArt
