--!strict
-- TerminalLife: what moves in the Grand Dispatch Terminal (GT-B01-WORLD-01 A). Parcels ride the belt from the sorting
-- machine to the counter, the round sorter turns, the train of the outer track leaves and comes back, and the morning sun
-- falls through the east windows. Decoration only: it is drawn on this client, nothing here collides or is asked for by a
-- rule, and the outer track lies behind a closed grille. It rests with reduced motion and when nobody is near.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Quality = require(script.Parent.Quality)

local CENTRE = Vector3.new(0, 10, 70)
local RANGE = 230 -- studs from the camera to the middle of the hall
local BELT_TOP, BELT_SPEED = 3.06, 2.6
local TURN_SPEED = math.rad(7)
local FADE_STUDS = 1.4 -- a parcel sinks behind the counter over this way

-- The outer train: a round of so many seconds, most of it standing at the platform.
local ROUND, STANDS, LEAVES, AWAY = 64, 26, 14, 8
local GONE_STUDS = 235

local TerminalLife = {}

-- The line of the belt, the same as BeltPath in tools/art/GrandTerminal.cs, from the machine to the counter.
function TerminalLife.beltPath(): { Vector3 }
	local path = {}
	for z = 12.6, 34, 3.05 do
		table.insert(path, Vector3.new(-7, 0, z))
	end
	for i = 0, 10 do
		local a = math.pi / 2 * i / 10
		table.insert(path, Vector3.new(-1 - 6 * math.cos(a), 0, 34 + 6 * math.sin(a)))
	end
	for i = 1, 10 do
		local a = math.pi / 2 * i / 10
		table.insert(path, Vector3.new(-1 + 6 * math.sin(a), 0, 46 - 6 * math.cos(a)))
	end
	for z = 49, 66, 3 do
		table.insert(path, Vector3.new(5, 0, z))
	end
	local turned = table.create(#path)
	for i = #path, 1, -1 do
		table.insert(turned, path[i])
	end
	return turned
end

-- Point and direction after `way` studs on a line of points; `marks` are the lengths up to each point. Pure.
function TerminalLife.along(path: { Vector3 }, marks: { number }, way: number): (Vector3, Vector3)
	for i = 2, #path do
		if way <= marks[i] or i == #path then
			local from, to = path[i - 1], path[i]
			local share = math.clamp((way - marks[i - 1]) / (marks[i] - marks[i - 1]), 0, 1)
			return from:Lerp(to, share), (to - from).Unit
		end
	end
	return path[1], Vector3.zAxis
end

-- How far the outer train is from its platform at a time of the round. Pure.
function TerminalLife.trainOffset(time: number): number
	local now = time % ROUND
	local function pull(t: number): number -- starts gently, like something heavy
		return t * t * (1.6 - 0.6 * t)
	end
	if now < STANDS then
		return 0
	elseif now < STANDS + LEAVES then
		return GONE_STUDS * pull((now - STANDS) / LEAVES)
	elseif now < STANDS + LEAVES + AWAY then
		return GONE_STUDS
	end
	local left = 1 - (now - STANDS - LEAVES - AWAY) / (ROUND - STANDS - LEAVES - AWAY)
	return GONE_STUDS * pull(left)
end

type Piece = { origin: BasePart, parts: { BasePart }, rests: { CFrame }, shown: boolean }

local pieces: { [string]: { Piece } } = { TerminalParcel = {}, TerminalTrain = {}, TerminalTurn = {} }

local function adopt(tag: string, origin: Instance)
	if not origin:IsA("BasePart") or origin.Parent == nil then
		return
	end
	local piece: Piece = { origin = origin, parts = {}, rests = {}, shown = true }
	table.insert(pieces[tag], piece)
	local function add(part: Instance)
		if part:IsA("MeshPart") then
			table.insert(piece.parts, part)
			table.insert(piece.rests, origin.CFrame:ToObjectSpace(part.CFrame))
		end
	end
	local function drop(part: Instance)
		local index = table.find(piece.parts, part :: BasePart)
		if index then
			table.remove(piece.parts, index)
			table.remove(piece.rests, index)
		end
	end
	origin.Parent.ChildAdded:Connect(add)
	origin.Parent.ChildRemoved:Connect(drop)
	for _, part in origin.Parent:GetChildren() do
		add(part)
	end
end

local function show(piece: Piece, shown: boolean)
	if piece.shown ~= shown then
		piece.shown = shown
		for _, part in piece.parts do
			part.Transparency = if shown then 0 else 1
		end
	end
end

local shafts: { Beam | ParticleEmitter } = {}

-- The golden haze of the board: a few large, faint clouds before the clock tower and behind the windows beside it.
local function buildHaze()
	for index, place in { { at = Vector3.new(0, 48, 104), size = Vector3.new(66, 44, 8) }, { at = Vector3.new(0, 40, 160), size = Vector3.new(90, 60, 6) } } do
		local cloud = Instance.new("Part")
		cloud.Name = "TerminalHaze"
		cloud.Anchored, cloud.CanCollide, cloud.CanQuery, cloud.CanTouch, cloud.CastShadow = true, false, false, false, false
		cloud.Size, cloud.Position, cloud.Transparency = place.size, place.at, 1
		local haze = Instance.new("ParticleEmitter")
		haze.Texture = "rbxasset://textures/particles/smoke_main.dds"
		haze.Color = ColorSequence.new(Color3.fromRGB(255, 208, 138))
		haze.LightEmission, haze.LightInfluence = 0.6, 0
		haze.Size = NumberSequence.new(30, 42)
		haze.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, if index == 1 then 0.93 else 0.86),
			NumberSequenceKeypoint.new(0.7, if index == 1 then 0.93 else 0.86),
			NumberSequenceKeypoint.new(1, 1),
		})
		haze.Lifetime = NumberRange.new(16, 20)
		haze.Rate = 0.5
		haze.Speed = NumberRange.new(0.2, 0.5)
		haze.Rotation, haze.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-3, 3)
		haze.Parent = cloud
		cloud.Parent = workspace
		table.insert(shafts, haze)
	end
end

-- Four shafts of morning light, from the east windows down to the floor of the hall.
local function buildShafts()
	local holder = Instance.new("Part")
	holder.Name = "TerminalLight"
	holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow = true, false, false, false, false
	holder.Size, holder.Transparency = Vector3.one, 1
	for _, z in { 47, 71, 95, 118 } do
		for index, high in { 39, 33 } do
			local top, foot = Instance.new("Attachment"), Instance.new("Attachment")
			top.Parent, foot.Parent = holder, holder
			top.WorldPosition = Vector3.new(47, high, z + index * 1.5)
			foot.WorldPosition = top.WorldPosition + Vector3.new(-0.6, -0.486, -0.36) * (high * 1.9)
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = top, foot
			beam.Width0, beam.Width1 = 6, 12
			beam.FaceCamera = true
			beam.Segments = 1
			beam.LightInfluence, beam.LightEmission = 0, 0.85
			beam.Color = ColorSequence.new(Color3.fromRGB(255, 221, 160))
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.86),
				NumberSequenceKeypoint.new(0.5, 0.92),
				NumberSequenceKeypoint.new(1, 1),
			})
			beam.Parent = holder
			table.insert(shafts, beam)
		end
	end
	holder.Parent = workspace
end

local function light()
	local rich = Quality.getLook().shadows
	for _, beam in shafts do
		beam.Enabled = rich
	end
end

function TerminalLife.start()
	for tag in pieces do
		CollectionService:GetInstanceAddedSignal(tag):Connect(function(origin)
			adopt(tag, origin)
		end)
		for _, origin in CollectionService:GetTagged(tag) do
			adopt(tag, origin)
		end
	end
	buildShafts()
	buildHaze()
	light()
	Quality.onChanged(light)

	local path = TerminalLife.beltPath()
	local marks, length = { 0 }, 0
	for i = 2, #path do
		length += (path[i] - path[i - 1]).Magnitude
		table.insert(marks, length)
	end
	local ran = 0
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	RunService.PreRender:Connect(function(delta)
		local camera = workspace.CurrentCamera
		if camera == nil or (camera.CFrame.Position - CENTRE).Magnitude > RANGE or GuiService.ReducedMotionEnabled then
			return
		end
		ran += delta
		table.clear(parts)
		table.clear(frames)
		local riders = pieces.TerminalParcel
		for index, piece in riders do
			local way = (ran * BELT_SPEED + (index - 1) * length / #riders) % length
			local at, along = TerminalLife.along(path, marks, way)
			local sink = math.max(0, way - (length - FADE_STUDS)) / FADE_STUDS
			local frame = CFrame.lookAlong(at + Vector3.new(0, BELT_TOP - sink * 2.4, 0), along) * CFrame.Angles(0, (index % 5 - 2) * 0.14, 0)
			for i, part in piece.parts do
				table.insert(parts, part)
				table.insert(frames, frame * piece.rests[i])
			end
		end
		for _, piece in pieces.TerminalTurn do
			local frame = piece.origin.CFrame * CFrame.Angles(0, ran * TURN_SPEED, 0)
			for i, part in piece.parts do
				table.insert(parts, part)
				table.insert(frames, frame * piece.rests[i])
			end
		end
		local offset = TerminalLife.trainOffset(workspace:GetServerTimeNow()) -- the same for everybody in the hall
		for _, piece in pieces.TerminalTrain do
			show(piece, offset < GONE_STUDS - 1)
			local frame = piece.origin.CFrame + Vector3.new(0, 0, offset)
			for i, part in piece.parts do
				table.insert(parts, part)
				table.insert(frames, frame * piece.rests[i])
			end
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return TerminalLife
