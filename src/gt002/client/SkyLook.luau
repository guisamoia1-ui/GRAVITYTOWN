--!strict
-- SkyLook: the SkyLines as they are seen: the cables, the curved rails of a fork, the rings, and the trolley that somebody
-- hangs from, with its strap to the belt. Only a picture on this client: where a rider is comes from the state the
-- simulation keeps on the avatar (PlayerTraversal, GLIDING), and the trolley stands over the body as it is drawn. Cables
-- are never touched again once they hang; only who rides costs anything in a frame.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local SkyLine = require(GravityLab:WaitForChild("SkyLine"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local Audio = require(script.Parent.Audio)
local UptownArt = require(script.Parent.UptownArt)
local Quality = require(script.Parent.Quality)
local WardArt = require(script.Parent.WardArt)

type Drawn = { [BasePart]: CFrame } -- the pieces of one model, about its origin
type Rider = { trolley: Drawn?, folder: Folder, strap: Beam, top: Attachment, belt: Attachment?, rides: boolean, rolled: number, last: Vector3 }

local CABLE = { thick = 0.46, color = Color3.fromRGB(92, 66, 38), material = Enum.Material.Metal }
local RAIL = { thick = 0.3, color = Color3.fromRGB(150, 108, 54), material = Enum.Material.Metal }
local STRAIGHT = 0.05 -- studs a piece of cable may miss its curve by
local LONGEST = 16
local BEHIND, BESIDE = 9, 4.5 -- studs: the cable behind the own trolley is not seen by a camera that is this near to it
local LENS = 9 -- studs: nor is a ring that the camera passes through
local PASSED, LET_GO = 6, 1.5 -- studs, seconds: right after letting go the camera comes past the cable, and it stays a shadow
local FADE = 0.9
local SEEN_FROM = 320 -- studs: a trolley with its rider
local DRESS_STUDS = { LOW = 260, BALANCED = 420, HIGH = 620 } -- rings and waiting trolleys; from further away only the cable is seen
local DRESS_SECONDS = 0.5
local REACH = 5 -- studs along the line between the state and the drawn body that are believed
local WAITING = 7 -- a trolley that waits in a tower is the one that the next rider takes
local TICK_STUDS = 9 -- the wheels run over the lay of the rope
local STRAP = Color3.fromRGB(44, 38, 34)

local SkyLook = {}

local config = GravityConfig.Line
local riders: { [Player]: Rider } = {}
local waiting: { { drawn: Drawn, at: Vector3, hidden: boolean } } = {}
local folder: Folder
local hasArt = false
local pieces: { [string]: { BasePart } } = {} -- of each line
local ringParts: { BasePart } = {}
local dressed: { { drawn: Drawn, at: Vector3, shown: boolean } } = {}
local dressedAt = 0
local faded: { [BasePart]: number } = {}
local rodeAt = -math.huge -- when this player was last on a line

local function piece(from: Vector3, to: Vector3, look: typeof(CABLE)): BasePart
	local part = Instance.new("Part")
	part.Name = "Cable"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new((to - from).Magnitude + look.thick * 0.3, look.thick, look.thick)
	part.CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to) * CFrame.Angles(0, math.rad(90), 0)
	part.Color, part.Material = look.color, look.material
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Parent = folder
	return part
end

-- As few straight pieces as the curve allows.
local function hang(points: { Vector3 }, look: typeof(CABLE)): { BasePart }
	local first, hung = 1, {}
	while first < #points do
		local last = first + 1
		while last < #points do
			local a, b = points[first], points[last + 1]
			local way = (b - a).Unit
			local off = 0
			for index = first + 1, last do
				local offset = points[index] - a
				off = math.max(off, (offset - way * offset:Dot(way)).Magnitude)
			end
			if off > STRAIGHT or (b - a).Magnitude > LONGEST then
				break
			end
			last += 1
		end
		table.insert(hung, piece(points[first], points[last], look))
		first = last
	end
	return hung
end

-- The camera of whoever rides is often right under the cable: what hangs between the two is then only a shadow of itself.
local function clear(trolley: CFrame?, lineId: string?, eye: Vector3, deltaTime: number)
	local wanted: { [BasePart]: boolean } = {}
	rodeAt = if trolley then os.clock() else rodeAt
	if trolley == nil and os.clock() - rodeAt < LET_GO then
		for _, hung in pieces do
			for _, part in hung do
				local offset = part.CFrame:PointToObjectSpace(eye) -- a cylinder lies along its X
				local past = math.max(math.abs(offset.X) - part.Size.X / 2, 0)
				if Vector3.new(past, offset.Y, offset.Z).Magnitude < PASSED then
					wanted[part] = true
				end
			end
		end
	end
	if trolley and lineId then
		local back = -trolley.LookVector
		local offset = eye - trolley.Position
		local along = offset:Dot(back)
		if along > 0 and (offset - back * along).Magnitude < BESIDE then
			for id, hung in pieces do
				for _, part in hung do
					local far = (part.Position - trolley.Position):Dot(back)
					local near = (part.Position - eye).Magnitude
					if near < part.Size.X / 2 + BEHIND or id == lineId and far > 1 and far < along + part.Size.X then
						wanted[part] = true
					end
				end
			end
		end
	end
	if trolley then
		for _, part in ringParts do
			wanted[part] = if (part.Position - eye).Magnitude < LENS then true else nil
		end
	end
	for part in wanted do
		faded[part] = math.min((faded[part] or 0) + deltaTime * 8, 1)
	end
	for part, share in faded do
		if not wanted[part] then
			share = math.max(share - deltaTime * 4, 0)
			faded[part] = if share > 0 then share else nil
		end
		part.LocalTransparencyModifier = share * FADE
	end
end

-- The curved rails over which a trolley changes from one cable to another.
local function rails(node: SkyLine.Node)
	for index, line in node.lines do
		for other = index + 1, #node.lines do
			local points = {}
			for _, half in { { line, 1 + other }, { node.lines[other], 1 + index } } do
				local on, code = half[1] :: SkyLine.Line, half[2] :: number
				local some = {}
				for step = 0, 4 do
					local gap = config.CurveStuds * (1 - step / 4)
					table.insert(some, (SkyLine.place(on, if on.to == node then on.length - gap else gap, code, config)))
				end
				if #points == 0 then
					points = some
				else
					for step = 4, 1, -1 do
						table.insert(points, some[step])
					end
				end
			end
			hang(points, RAIL)
		end
	end
end

local function draw(model: string, parent: Instance): Drawn?
	local ok, meshes = pcall(UptownArt.getMeshes, model)
	if not ok then
		return nil
	end
	local drawn: Drawn = {}
	for _, mesh in meshes do
		local part = mesh:Clone()
		part.CastShadow = false
		part.Parent = parent
		drawn[part] = CFrame.new(mesh.Position)
	end
	return drawn
end

local function put(drawn: Drawn, frame: CFrame)
	for part, at in drawn do
		part.CFrame = frame * at
	end
end

local function updateDress(eye: Vector3)
	local reach = DRESS_STUDS[Quality.getLevel()]
	for _, entry in dressed do
		local shown = (entry.at - eye).Magnitude < reach + (if entry.shown then 20 else 0)
		if shown ~= entry.shown then
			entry.shown = shown
			for part in entry.drawn do
				part.Parent = if shown then folder else nil
			end
		end
	end
end

-- What needs the models: they come with the quarter that the lines start from.
local function dress(net: SkyLine.Net)
	for _, ring in net.rings do
		local drawn = draw("SkyRing", folder)
		if drawn then
			local at, way = SkyLine.sample(ring.line, ring.s)
			put(drawn, CFrame.lookAt(at, at + way))
			for part in drawn do
				table.insert(ringParts, part)
			end
			table.insert(dressed, { drawn = drawn, at = at, shown = true })
		end
	end
	for _, dock in net.docks do
		local line = dock.lines[1]
		local drawn = if line then draw("SkyTrolley", folder) else nil
		if drawn then
			local at, way = SkyLine.sample(line, if line.from == dock then 0 else line.length)
			put(drawn, CFrame.lookAt(at, at + way))
			table.insert(waiting, { drawn = drawn, at = at, hidden = false })
			table.insert(dressed, { drawn = drawn, at = at, shown = true })
		end
	end
end

local function riderOf(player: Player): Rider
	local rider = riders[player]
	if rider then
		return rider
	end
	local own = Instance.new("Folder")
	own.Name = "SkyTrolley"
	local pin = Instance.new("Part")
	pin.Name = "Pin"
	pin.Size, pin.Transparency, pin.Anchored = Vector3.one * 0.2, 1, true
	pin.CanCollide, pin.CanQuery, pin.CanTouch, pin.CastShadow = false, false, false, false
	pin.Parent = own
	local top = Instance.new("Attachment")
	top.Parent = pin
	local strap = Instance.new("Beam")
	strap.Attachment0 = top
	strap.Width0, strap.Width1 = 0.16, 0.16
	strap.Color = ColorSequence.new(STRAP)
	strap.FaceCamera, strap.Segments, strap.LightInfluence = true, 6, 1
	strap.CurveSize0, strap.CurveSize1 = 0, 0
	strap.Enabled = false
	strap.Parent = own
	local new: Rider = { trolley = nil, folder = own, strap = strap, top = top, belt = nil, rides = false, rolled = 0, last = Vector3.zero }
	riders[player] = new
	return new
end

local function leave(rider: Rider)
	rider.rides, rider.strap.Enabled = false, false
	rider.folder.Parent = nil
end

-- Where the trolley of a rider is: on the cable, over the body as this client sees it.
local function frameOf(root: BasePart, line: SkyLine.Line, hold: Vector3): CFrame
	local at, way = SkyLine.place(line, hold.X, hold.Z, config)
	local behind = (root.Position + Vector3.new(0, config.Hang, 0) - at):Dot(way)
	if math.abs(behind) < REACH then
		at, way = SkyLine.place(line, math.clamp(hold.X + behind, 0, line.length), hold.Z, config)
	end
	return CFrame.lookAt(at, at + way * (if hold.Y < 0 then -1 else 1))
end

local function show(player: Player, root: BasePart, net: SkyLine.Net): CFrame?
	local hold = root:GetAttribute("GT_HoldPoint")
	local line = net.byId[tostring(root:GetAttribute("GT_AnchorId"))]
	local rider = riderOf(player)
	if line == nil or typeof(hold) ~= "Vector3" then
		leave(rider)
		return nil
	end
	local isSelf = player == Players.LocalPlayer
	local frame = frameOf(root, line, hold)
	if not rider.rides then
		rider.rides, rider.last, rider.rolled = true, frame.Position, 0
		rider.folder.Parent = workspace
		Audio.at("LINE_CLIP", frame.Position, isSelf)
	end
	if rider.trolley == nil and hasArt then
		rider.trolley = {} -- it is being drawn
		task.spawn(function()
			rider.trolley = draw("SkyTrolley", rider.folder)
		end)
	end
	if rider.trolley then
		put(rider.trolley, frame)
	end
	if rider.belt == nil or not rider.belt:IsDescendantOf(root) then
		local belt = Instance.new("Attachment")
		belt.Name = "SkyBelt"
		belt.Position = Vector3.new(0, -0.55, 0.62)
		belt.Parent = root
		rider.belt, rider.strap.Attachment1 = belt, belt
	end
	(rider.top.Parent :: BasePart).CFrame = frame * CFrame.new(0, -1.1, 0)
	rider.strap.Enabled = true
	local gone = (frame.Position - rider.last).Magnitude
	rider.last = frame.Position
	rider.rolled += gone
	if rider.rolled > TICK_STUDS then
		rider.rolled = 0
		Audio.at("LINE_ROLL", frame.Position, isSelf, math.clamp(math.abs(hold.Y) / config.Fast, 0.25, 1))
	end
	return frame
end

-- Flat, unit, where a rider is carried, and how fast; nil for anybody else. For the pose of the body (Stride).
function SkyLook.rideOf(player: Player, root: BasePart): (Vector3?, number)
	local net = WorldRegistry.getLines()
	if net == nil or root:GetAttribute("GT_State") ~= "GLIDING" then
		return nil, 0
	end
	local hold, line = root:GetAttribute("GT_HoldPoint"), net.byId[tostring(root:GetAttribute("GT_AnchorId"))]
	if line == nil or typeof(hold) ~= "Vector3" then
		return nil, 0
	end
	local _, way = SkyLine.place(line, hold.X, hold.Z, config)
	local flat = Vector3.new(way.X, 0, way.Z)
	return (if flat.Magnitude > 0.01 then flat.Unit else Vector3.zAxis) * (if hold.Y < 0 then -1 else 1), math.abs(hold.Y)
end

function SkyLook.start()
	local net = WorldRegistry.getLines()
	if net == nil or #net.lines == 0 then
		return
	end
	folder = Instance.new("Folder")
	folder.Name = "SkyLines"
	folder.Parent = workspace
	for _, line in net.lines do
		pieces[line.id] = hang(line.points, CABLE)
	end
	for _, node in net.nodes do
		if node.kind == "FORK" then
			rails(node)
		end
	end
	WardArt.onShown(function(_, isShown)
		if isShown and not hasArt and WorldRegistry.getLines() then
			local ok = pcall(UptownArt.getMeshes, "SkyTrolley")
			if ok and not hasArt then
				hasArt = true
				dress(net)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local rider = riders[player]
		if rider then
			riders[player] = nil
			rider.folder:Destroy()
		end
	end)
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		if os.clock() - dressedAt > DRESS_SECONDS then
			dressedAt = os.clock()
			updateDress(camera.CFrame.Position)
		end
		local taken: { Vector3 } = {}
		local own, ownLine = nil :: CFrame?, nil :: string?
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and root:GetAttribute("GT_State") == "GLIDING" and (root.Position - camera.CFrame.Position).Magnitude < SEEN_FROM then
				local frame = show(player, root, net)
				table.insert(taken, riders[player].last)
				if player == Players.LocalPlayer then
					own, ownLine = frame, tostring(root:GetAttribute("GT_AnchorId"))
				end
			elseif riders[player] and riders[player].rides then
				leave(riders[player])
				if root and root:IsA("BasePart") then
					Audio.at("LINE_FREE", root.Position, player == Players.LocalPlayer)
				end
			end
		end
		if own or next(faded) or os.clock() - rodeAt < LET_GO then
			clear(own, ownLine, camera.CFrame.Position, deltaTime)
		end
		for _, idle in waiting do
			local hidden = false
			for _, at in taken do
				hidden = hidden or (at - idle.at).Magnitude < WAITING
			end
			if hidden ~= idle.hidden then
				idle.hidden = hidden
				for part in idle.drawn do
					part.LocalTransparencyModifier = if hidden then 1 else 0
				end
			end
		end
	end)
end

return SkyLook
