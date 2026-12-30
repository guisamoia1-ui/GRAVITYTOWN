--!strict
-- FieldArt: draws the things of the field that the server only names (server/Field/Props): lost parcels, the great cargo at
-- its post, the car of the freight lift and its gates, the machine of the salvage yard, loose pages; and the line of a
-- tether. All of it is a picture that moves by the shared time (FieldMotion). A client that cannot build a model shows a
-- plain box in its place, so nothing is ever invisible.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local FieldConfig = require(GravityTown:WaitForChild("FieldConfig"))
local FieldMotion = require(GravityTown:WaitForChild("FieldMotion"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local Chimes = require(script.Parent.Chimes)
local UiKit = require(script.Parent.UiKit)
local UptownArt = require(script.Parent.UptownArt)

local SHOW_STUDS = 330
local GATE_STUDS, GATE_SECONDS = 11, 0.6
local SIDES = { UPTOWN = Color3.fromRGB(70, 210, 190), DOWNTOWN = Color3.fromRGB(255, 80, 70) }
local WAITS, WORKS = Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 245, 215)
local DONE_SECONDS, HEARD_STUDS = 1.6, 90
local GLOWS: { [string]: any } = {
	WEIGHT = { at = { Vector3.new(0, -166, 24), Vector3.new(0, -166, -24) }, range = 60, bright = 2.4 },
	ALARM = { at = { Vector3.new(0, -2.4, 0) }, range = 26, bright = 1.6 },
}
local LAMPS = { PATROL = Color3.fromRGB(255, 190, 90), ALERT = Color3.fromRGB(255, 60, 40), REST = Color3.fromRGB(150, 120, 90), STUNNED = Color3.fromRGB(120, 190, 255) }

type Thing = {
	part: BasePart,
	folder: Folder?, -- while it is drawn
	pieces: { [BasePart]: CFrame },
	lamps: { BasePart },
	ring: BasePart?, -- on the floor around the machine
	gate: number, -- how far a gate is open, from 0 to 1
	doneAt: number, -- the last work at a station that was heard
	glows: { PointLight }, -- what the weight and the alarm of a Convergence throw on the things around them
}

local FieldArt = {}

local things: { [BasePart]: Thing } = {}
local lines: { [Model]: BasePart } = {}
local shelf: Folder

local function plain(size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Material = Enum.Material.SmoothPlastic
	part.Size, part.Color = size, color
	return part
end

local function assetOf(part: BasePart): string
	local asset = part:GetAttribute("Asset")
	return if type(asset) == "string" then asset else "GateClosed"
end

local function hide(thing: Thing)
	if thing.folder then
		thing.folder:Destroy()
		thing.folder = nil
	end
	table.clear(thing.pieces)
	table.clear(thing.lamps)
	table.clear(thing.glows)
	thing.ring = nil
end

local function show(thing: Thing)
	local part, asset = thing.part, assetOf(thing.part)
	local folder = Instance.new("Folder")
	folder.Name = asset
	folder.Parent = shelf
	thing.folder = folder
	local isGate = part:GetAttribute("Asset") == nil
	local stand: Part? = nil
	if not isGate then
		stand = plain(part.Size, part.Color)
		thing.pieces[stand :: Part] = if asset == "Reclaimer" then CFrame.new(0, part.Size.Y / 2, 0) else CFrame.identity;
		(stand :: Part).Parent = folder
	end
	if part:GetAttribute("Beacon") then
		local sign = Instance.new("BillboardGui")
		sign.Size, sign.StudsOffsetWorldSpace = UDim2.fromOffset(26, 26), Vector3.new(0, 3.2, 0)
		sign.MaxDistance, sign.LightInfluence, sign.AlwaysOnTop = 110, 0, false
		sign.Adornee = part
		local mark = UiKit.text(sign, "Mark", 24, true, UiKit.Colors.gold)
		mark.Size, mark.TextXAlignment, mark.Text = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, "◆"
		sign.Parent = folder
	end
	if part:GetAttribute("Rule") == "WATCH" then
		local ring = plain(Vector3.new(0.12, 2, 2), LAMPS.PATROL)
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Transparency = 0.8
		ring.Parent = folder
		thing.ring = ring
	end
	local around = GLOWS[part:GetAttribute("Rule")]
	for _, offset in if around then around.at else {} do
		local holder = plain(Vector3.one, part.Color)
		holder.Transparency = 1
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Shadows = around.range, around.bright, false
		light.Parent = holder
		holder.Parent = folder
		thing.pieces[holder] = CFrame.new(offset)
		table.insert(thing.glows, light)
	end
	task.spawn(function()
		local ok, meshes = pcall(UptownArt.getMeshes, asset)
		if not ok or thing.folder ~= folder then
			return
		end
		if stand then
			thing.pieces[stand] = nil
			stand:Destroy()
		end
		local scale = part:GetAttribute("Scale")
		local size = if type(scale) == "number" then scale else 1
		for _, mesh in meshes do
			local piece = mesh:Clone()
			piece.Size *= size
			thing.pieces[piece] = CFrame.new(mesh.Position * size) * mesh.CFrame.Rotation
			if piece.Material == Enum.Material.Neon then
				table.insert(thing.lamps, piece)
			end
			piece.Parent = folder
		end
	end)
end

local function add(part: Instance)
	if part:IsA("BasePart") and part:IsDescendantOf(workspace) and things[part] == nil then
		things[part] = { part = part, folder = nil, pieces = {}, lamps = {}, ring = nil, gate = if part:GetAttribute("Open") then 1 else 0, doneAt = 0, glows = {} }
	end
end

local function remove(part: Instance)
	local thing = things[part :: BasePart]
	if thing then
		things[part :: BasePart] = nil
		hide(thing)
	end
end

local function drawMachine(thing: Thing, at: CFrame)
	local mode = thing.part:GetAttribute("Mode")
	local color = LAMPS[mode] or LAMPS.PATROL
	local blink = mode ~= "ALERT" or (os.clock() * 6) % 1 < 0.6
	for _, lamp in thing.lamps do
		lamp.Color = if blink then color else LAMPS.REST
	end
	local ring = thing.ring
	if ring then
		local reach = if mode == "ALERT" then FieldConfig.Yard.ReachStuds else FieldConfig.Yard.SightStuds
		ring.Size = Vector3.new(0.12, reach * 2, reach * 2)
		ring.CFrame = CFrame.new(at.Position + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		ring.Color = color
		ring.Transparency = if mode == "ALERT" then 0.55 elseif mode == "PATROL" then 0.86 else 1
	end
end

-- A Convergence: the ring over a station turns, quicker while somebody works there, and shows for a moment whose work was done.
local function drawStation(thing: Thing, at: CFrame, heard: boolean): CFrame
	local part = thing.part
	local busy, doneAt, side = part:GetAttribute("Busy"), part:GetAttribute("DoneAt"), part:GetAttribute("DoneBy")
	local age = if type(doneAt) == "number" then workspace:GetServerTimeNow() - doneAt else math.huge
	if type(doneAt) == "number" and doneAt ~= thing.doneAt then
		thing.doneAt = doneAt
		if heard and age < DONE_SECONDS then
			Chimes.play("LOCK")
		end
	end
	local done = age < DONE_SECONDS and SIDES[side] ~= nil
	local color = if done then SIDES[side] elseif busy then WORKS else WAITS
	for _, lamp in thing.lamps do
		lamp.Color = color
	end
	local turn = os.clock() * (if busy then 5 else 1.1)
	return at * CFrame.new(0, math.sin(os.clock() * 1.6) * 0.25, 0) * CFrame.Angles(0, turn, 0)
end

local COLD, HOT = Color3.fromRGB(110, 225, 205), Color3.fromRGB(255, 70, 35)
local function drawWeight(thing: Thing)
	local calm = thing.part:GetAttribute("Calm")
	local share = if type(calm) == "number" then calm else 0
	local throb = 0.75 + 0.25 * math.sin(os.clock() * (6 - 5 * share))
	for _, lamp in thing.lamps do
		lamp.Color = HOT:Lerp(COLD, share):Lerp(Color3.new(0, 0, 0), 1 - throb)
	end
	for _, light in thing.glows do
		light.Color, light.Brightness = HOT:Lerp(COLD, share), GLOWS.WEIGHT.bright * throb
	end
end

local function drawAlarm(thing: Thing)
	local bright = 0.35 + 0.65 * math.max(0, math.sin(os.clock() * 4))
	for _, lamp in thing.lamps do
		lamp.Color = Color3.new(0.12, 0.02, 0.01):Lerp(HOT, bright)
	end
	for _, light in thing.glows do
		light.Color, light.Brightness = HOT, GLOWS.ALARM.bright * bright
	end
end

-- The line of a tether, for a moment after the server said what it caught.
local function drawTethers(now: number)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local at, point = if character then character:GetAttribute("FieldTetherAt") else nil, if character then character:GetAttribute("FieldTether") else nil
		if character == nil then
			continue
		end
		local age = if type(at) == "number" then now - at else math.huge
		if root and root:IsA("BasePart") and typeof(point) == "Vector3" and age >= 0 and age < FieldConfig.Tools.TetherSeconds then
			local line = lines[character]
			if line == nil then
				line = plain(Vector3.one, Color3.fromRGB(150, 225, 255))
				line.Material = Enum.Material.Neon
				line.Parent = shelf
				lines[character] = line
			end
			local from = root.Position + Vector3.new(0, 1, 0)
			line.Size = Vector3.new(0.16, 0.16, (point - from).Magnitude)
			line.CFrame = CFrame.lookAt(from:Lerp(point, 0.5), point)
		elseif lines[character] then
			lines[character]:Destroy()
			lines[character] = nil
		end
	end
	for character, line in lines do
		if not character:IsDescendantOf(workspace) then
			line:Destroy()
			lines[character] = nil
		end
	end
end

function FieldArt.start()
	shelf = Instance.new("Folder")
	shelf.Name = "FieldArt"
	shelf.Parent = workspace
	for _, tag in { FieldConfig.PROP_TAG, "LiftGate" } do
		for _, part in CollectionService:GetTagged(tag) do
			add(part)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(add)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(remove)
	end
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		local now = DisplayClock.now()
		local clock = GravityState.resolve(now)
		for part, thing in things do
			local at = FieldMotion.at(part, now, clock)
			local near = camera ~= nil and (camera.CFrame.Position - at.Position).Magnitude < SHOW_STUDS
			if near and thing.folder == nil then
				show(thing)
			elseif not near and thing.folder then
				hide(thing)
			end
			if thing.folder then
				if part:GetAttribute("Asset") == nil then -- a gate: it goes up out of the way
					local step = deltaTime / GATE_SECONDS
					thing.gate = math.clamp(thing.gate + (if part:GetAttribute("Open") then step else -step), 0, 1)
					local turn = if part.Size.X < part.Size.Z then math.pi / 2 else 0
					at = CFrame.new(part.Position + Vector3.new(0, thing.gate * GATE_STUDS - part.Size.Y / 2, 0)) * CFrame.Angles(0, turn, 0)
				elseif part:GetAttribute("Rule") == "WATCH" then
					drawMachine(thing, at)
				elseif part:GetAttribute("Rule") == "STATION" then
					at = drawStation(thing, at, (camera.CFrame.Position - at.Position).Magnitude < HEARD_STUDS)
				elseif part:GetAttribute("Rule") == "WEIGHT" then
					drawWeight(thing)
				elseif part:GetAttribute("Rule") == "ALARM" then
					drawAlarm(thing)
				end
				for piece, offset in thing.pieces do
					piece.CFrame = at * offset
				end
			end
		end
		drawTethers(now)
	end)
end

return FieldArt
