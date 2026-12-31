--!strict
-- Handover: what a pickup and a delivery look like to the hands. The lock of a cargo shuts with a click, a lamp and a small
-- ring; a parcel that was delivered goes over to whoever receives it, who holds out a hand, and a slip gets its stamp.
--
-- It begins only with what the server has already said (the lock state on the rig, the receipt), once for each receipt. It
-- holds nobody, asks nothing and changes no balance: a courier who runs off at once misses the picture and nothing else.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local HandoverRules = require(GravityTown:WaitForChild("HandoverRules"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Chimes = require(script.Parent.Chimes)
local Courier = require(script.Parent.Courier)
local Quality = require(script.Parent.Quality)
local Stride = require(script.Parent.Stride)
local Townsfolk = require(script.Parent.Townsfolk)
local UiKit = require(script.Parent.UiKit)
local UptownArt = require(script.Parent.UptownArt)

type Show = {
	began: number,
	folder: Folder,
	way: HandoverRules.Way,
	turn: CFrame,
	pieces: { [BasePart]: { offset: CFrame, clear: number } },
	slip: UIScale,
	stamp: Frame,
	press: UIScale,
	burst: ParticleEmitter,
	stamped: boolean,
}

local PAPER_NEAR, PAPER_FULL = 7, 11 -- studs from the camera: nearer than this the paper would only cover the view
local JUST_NOW = 1.5 -- seconds: a parcel that was on the back this recently is the one of the receipt
local LATE = 0.6 -- a model that is not there by then does not fly any more
local LOCK_SECONDS = 0.42
local LOCK_COLOR = Color3.fromRGB(140, 226, 158)
local PAPER, INK = Color3.fromRGB(244, 236, 214), Color3.fromRGB(74, 62, 52)
local STAMP_COLOR = Color3.fromRGB(178, 40, 32)

local Handover = {}

local shows: { Show } = {}
local seen = HandoverRules.newMemory()
local last: { rig: Instance, asset: string, scale: number, goneAt: number? }? = nil

-- The lock ------------------------------------------------------------------------------------------------------------

local function ringAt(lock: BasePart)
	local still = GuiService.ReducedMotionEnabled
	local sign = Instance.new("BillboardGui")
	sign.Name = "LockRing"
	sign.Size = UDim2.fromScale(2.4, 2.4) -- studs
	sign.LightInfluence, sign.MaxDistance = 0, 60
	sign.Adornee = lock
	local ring = Instance.new("Frame")
	ring.AnchorPoint, ring.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(if still then 0.6 else 0.16, if still then 0.6 else 0.16)
	ring.BackgroundTransparency = 1
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = ring
	local line = Instance.new("UIStroke")
	line.Color, line.Thickness, line.Transparency = LOCK_COLOR, 3, 0.1
	line.Parent = ring
	ring.Parent = sign
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = LOCK_COLOR, 6, 1.6, false
	lamp.Parent = lock
	sign.Parent = lock
	local style = TweenInfo.new(LOCK_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	if not still then
		TweenService:Create(ring, style, { Size = UDim2.fromScale(0.86, 0.86) }):Play()
	end
	TweenService:Create(line, style, { Transparency = 1 }):Play()
	TweenService:Create(lamp, style, { Brightness = 0 }):Play()
	task.delay(LOCK_SECONDS + 0.05, function()
		sign:Destroy()
		lamp:Destroy()
	end)
end

-- What of a rig on an avatar is a parcel, and how large it is drawn there.
local function parcelOf(rig: Instance): (string?, number)
	for _, mark in rig:GetChildren() do
		local asset = mark:GetAttribute("Asset")
		if HandoverRules.isParcel(asset) then
			local scale = mark:GetAttribute("Scale")
			return asset :: string, if type(scale) == "number" then scale else 1
		end
	end
	return nil, 1
end

local function watchRig(rig: Instance, isSelf: boolean)
	local was = rig:GetAttribute("LockState")
	rig:GetAttributeChangedSignal("LockState"):Connect(function()
		local now = rig:GetAttribute("LockState")
		if was == "OPEN" and now == "LOCKED" then
			local lock = rig:FindFirstChild("CargoLockOrigin")
			if lock and lock:IsA("BasePart") and (isSelf or Quality.getLook().extras) then
				ringAt(lock)
			end
			if isSelf then
				Chimes.play("LOCK")
			end
		end
		was = now
	end)
end

local function watchAvatar(character: Model, isSelf: boolean)
	local function add(rig: Instance)
		if not rig:IsA("Model") then
			return
		end
		if rig.Name == "CarriedCargo" then
			watchRig(rig, isSelf)
		end
		if isSelf then
			local function look()
				local asset, scale = parcelOf(rig)
				if asset and rig.Parent == character then
					last = { rig = rig, asset = asset, scale = scale, goneAt = nil }
				end
			end
			look()
			rig.ChildAdded:Connect(look) -- its marks may come after it
		end
	end
	character.ChildAdded:Connect(add)
	for _, rig in character:GetChildren() do
		add(rig)
	end
	if isSelf then
		character.ChildRemoved:Connect(function(rig)
			if last and last.rig == rig then -- by now it may be empty
				last.goneAt = os.clock()
			end
		end)
	end
end

local function watchPlayer(player: Player)
	local isSelf = player == Players.LocalPlayer
	player.CharacterAdded:Connect(function(character)
		watchAvatar(character, isSelf)
	end)
	if player.Character then
		watchAvatar(player.Character, isSelf)
	end
end

-- The slip ------------------------------------------------------------------------------------------------------------

local function label(parent: Instance, text: string, at: UDim2, size: UDim2, bold: boolean, color: Color3): TextLabel
	local line = UiKit.text(parent, "Line", 14, bold, color)
	line.Position, line.Size, line.TextScaled, line.TextWrapped = at, size, true, false
	line.TextXAlignment = Enum.TextXAlignment.Center
	line.Text = text
	return line
end

local function newSlip(stand: BasePart, receipt: any): (UIScale, Frame, UIScale)
	local sign = Instance.new("BillboardGui")
	sign.Name = "Receipt"
	sign.Size = UDim2.fromScale(2.7, 1.8) -- studs
	sign.LightInfluence, sign.MaxDistance = 0.15, 70
	sign.Adornee = stand
	local paper = Instance.new("Frame")
	paper.Name = "Paper"
	paper.AnchorPoint, paper.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	paper.Size, paper.Rotation = UDim2.fromScale(0.86, 0.8), -4
	paper.BackgroundColor3, paper.BorderSizePixel = PAPER, 0
	UiKit.round(paper, 3)
	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = paper
	paper.Parent = sign
	local title = `contract.{receipt.templateId}`
	label(paper, if UptownStrings.has(title) then UptownStrings.get(title) else "", UDim2.fromScale(0.06, 0.08), UDim2.fromScale(0.88, 0.2), true, INK)
	for row = 0, 2 do -- what else is written on it, too small to read
		local line = Instance.new("Frame")
		line.Position, line.Size = UDim2.fromScale(0.1, 0.4 + row * 0.12), UDim2.fromScale(if row == 2 then 0.45 else 0.8, 0.02)
		line.BackgroundColor3, line.BackgroundTransparency, line.BorderSizePixel = INK, 0.6, 0
		line.Parent = paper
	end
	label(paper, UptownStrings.get("reward", { credits = tostring(receipt.credits), reputation = tostring(receipt.reputation) }), UDim2.fromScale(0.06, 0.76), UDim2.fromScale(0.88, 0.17), false, INK)

	local stamp = Instance.new("Frame")
	stamp.Name = "Stamp"
	stamp.AnchorPoint, stamp.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.54, 0.52)
	stamp.Size, stamp.Rotation = UDim2.fromScale(0.78, 0.34), -11
	stamp.BackgroundColor3, stamp.BackgroundTransparency = PAPER, 0.35
	stamp.Visible = false
	UiKit.round(stamp, 5)
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = STAMP_COLOR, 3
	edge.Parent = stamp
	label(stamp, UptownStrings.get("toast.receipt"), UDim2.fromScale(0.06, 0.14), UDim2.fromScale(0.88, 0.72), true, STAMP_COLOR)
	local press = Instance.new("UIScale")
	press.Parent = stamp
	stamp.Parent = paper
	sign.Parent = stand
	return scale, stamp, press
end

local function newBurst(stand: BasePart): ParticleEmitter
	local burst = Instance.new("ParticleEmitter")
	burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	burst.Color = ColorSequence.new(Color3.fromRGB(255, 214, 130), UiKit.Colors.copper)
	burst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(1, 0) })
	burst.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
	burst.Lifetime = NumberRange.new(0.35, 0.7)
	burst.Speed = NumberRange.new(2.5, 5)
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Drag = 4
	burst.LightEmission = 0.5
	burst.Rate = 0
	burst.Parent = stand
	return burst
end

-- The parcel --------------------------------------------------------------------------------------------------------------

local function hold(show: Show, part: BasePart, offset: CFrame)
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.CFrame = CFrame.new(show.way.from) * show.turn * offset
	show.pieces[part] = { offset = offset, clear = part.Transparency }
	part.Parent = show.folder
end

local function bringParcel(show: Show, asset: string, scale: number)
	local ok, meshes = pcall(UptownArt.getMeshes, asset) -- it was drawn on the back a moment ago, so it is there
	if os.clock() - show.began > LATE or show.folder.Parent == nil then
		return
	end
	if not ok then
		local box = Instance.new("Part")
		box.Size, box.Color, box.Material = Vector3.new(1.3, 1, 1.3), Color3.fromRGB(150, 104, 62), Enum.Material.WoodPlanks
		hold(show, box, CFrame.identity)
		return
	end
	for _, mesh in meshes do
		local piece = mesh:Clone()
		piece.Size *= scale
		hold(show, piece, CFrame.new(mesh.Position * scale) * mesh.CFrame.Rotation)
	end
end

-- Who takes it: the host of the counter, or whoever stands nearest, or nobody, and then it goes down in front.
local function receiver(receipt: any, position: Vector3): string?
	local template = DeliveryConfig.Templates[receipt.templateId]
	local terminal = if template then template.destination else Terminals.at(position)
	local host = if terminal and DeliveryConfig.Terminals[terminal] then DeliveryConfig.Terminals[terminal].host else nil
	return host or Townsfolk.nearest(position, HandoverRules.REACH)
end

local function begin(receipt: any)
	local root = LocalAvatar.getRoot()
	if root == nil then
		return
	end
	local now, position = os.clock(), root.Position
	local carried = last
	if carried and carried.goneAt and now - carried.goneAt > JUST_NOW then
		carried = nil
	end
	last = nil

	local name = receiver(receipt, position)
	local hands = if name then Townsfolk.handsOf(name, position) else nil
	if hands and (hands - position).Magnitude > HandoverRules.REACH then
		name, hands = nil, nil
	end
	local from = root.CFrame * Vector3.new(0, 0.3, -1.2)
	local to = hands or root.CFrame * Vector3.new(0, 0.2, -3.4)

	local folder = Instance.new("Folder")
	folder.Name = "Handover"
	local stand = Instance.new("Part")
	stand.Name = "Stand"
	stand.Anchored, stand.Transparency, stand.Size = true, 1, Vector3.one * 0.2
	stand.CanCollide, stand.CanQuery, stand.CanTouch, stand.CastShadow = false, false, false, false
	stand.Position = to + Vector3.new(0, 1.9 + 1.7 * #shows, 0)
	stand.Parent = folder
	local slip, stamp, press = newSlip(stand, receipt)
	local flat = (to - from) * Vector3.new(1, 0, 1)
	local show: Show = {
		began = now,
		folder = folder,
		way = { from = from, to = to, rise = if GuiService.ReducedMotionEnabled then 0 else 1.1 },
		turn = if flat.Magnitude > 0.1 then CFrame.lookAlong(Vector3.zero, flat.Unit) else CFrame.identity,
		pieces = {},
		slip = slip,
		stamp = stamp,
		press = press,
		burst = newBurst(stand),
		stamped = false,
	}
	folder.Parent = workspace
	table.insert(shows, show)

	if name then
		Townsfolk.receive(name)
	end
	if carried then
		Stride.give(HandoverRules.FLY_SECONDS)
		Chimes.play("PASS")
		task.delay(HandoverRules.FLY_SECONDS * 0.9, Chimes.play, "DROP")
		task.spawn(bringParcel, show, carried.asset, carried.scale)
	end
end

local function draw(show: Show, now: number)
	local frame, still = HandoverRules.frame(now - show.began), GuiService.ReducedMotionEnabled
	local at = CFrame.new(HandoverRules.point(show.way, if still then 1 else frame.parcel)) * show.turn
	for part, piece in show.pieces do
		part.CFrame = at * piece.offset
		part.Transparency = piece.clear + (1 - piece.clear) * frame.fade
	end
	local camera = workspace.CurrentCamera
	local away = if camera then (camera.CFrame.Position - show.way.to).Magnitude else PAPER_FULL
	show.slip.Scale = math.clamp((away - PAPER_NEAR) / (PAPER_FULL - PAPER_NEAR), 0, 1) * if still then (if frame.slip > 0 and frame.fade < 1 then 1 else 0) else frame.slip * (1 - frame.fade)
	show.stamp.Visible = frame.stamp > 0
	show.press.Scale = if still then 1 else 1.7 - 0.7 * frame.stamp
	if frame.stamp >= 1 and not show.stamped then
		show.stamped = true
		show.burst:Emit(if still then 0 elseif Quality.getLook().extras then 14 else 6)
		Chimes.play("STAMP")
		Chimes.play("PAID")
	end
end

function Handover.start()
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerAdded:Connect(watchPlayer)

	Courier.onNotice(function(kind, data)
		if kind == "RECEIPT" and UptownStrings.has(`stamp.{data.templateId}`) then
			Chimes.play("PAID") -- nothing changes hands: a rescue, a trial
		elseif kind == "RECEIPT" and HandoverRules.isNew(seen, data) then
			begin(data)
		elseif kind == "REFUSED" and (data.action == "DELIVER" or data.action == "PICK_UP") then
			Chimes.play("REFUSED") -- the reason is on the display
		end
	end)

	RunService.PreRender:Connect(function()
		local now = os.clock()
		for index = #shows, 1, -1 do
			local show = shows[index]
			if now - show.began > HandoverRules.SECONDS then
				table.remove(shows, index)
				show.folder:Destroy()
			else
				draw(show, now)
			end
		end
	end)
end

return Handover
