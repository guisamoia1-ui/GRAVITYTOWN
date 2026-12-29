--!strict
-- Borders: shows what the engine does at the edges of the neutral ground (server/Crowd). For a courier of the side behind it
-- a border is open and there is nothing to see. For the others there is a closed grille with a board that says why, and that
-- their own way home is behind them.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))
local Side = require(script.Parent.Side)

local TAG = "SideBorder"
local IRON, BRASS = Color3.fromRGB(43, 46, 49), Color3.fromRGB(184, 138, 72)
local BANNERS = { UPTOWN = Color3.fromRGB(31, 95, 85), DOWNTOWN = Color3.fromRGB(106, 39, 48) }
local BAR_STEP = 1.4

local Borders = {}

local shown: { [Instance]: Folder } = {}

local function piece(parent: Instance, frame: CFrame, size: Vector3, color: Color3, material: Enum.Material): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CFrame = frame
	part.Size = size
	part.Color = color
	part.Material = material
	part.Parent = parent
	return part
end

local function board(part: BasePart, face: Enum.NormalId, side: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.4
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -20, 1, -8)
	label.Position = UDim2.fromOffset(10, 4)
	label.Font = Enum.Font.Antique
	label.TextColor3 = Color3.fromRGB(243, 234, 214)
	label.TextScaled = true
	label.TextWrapped = true
	label.Text = UptownStrings.get(`border.{side}`)
	label.Parent = gui
end

local function show(border: BasePart)
	local side = border:GetAttribute("Side")
	if shown[border] or type(side) ~= "string" or side == Side.get() then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Border"
	shown[border] = folder
	-- The thin axis of the part is the way through it.
	local alongX = border.Size.Z < border.Size.X
	local wide = if alongX then border.Size.X else border.Size.Z
	local frame = if alongX then border.CFrame else border.CFrame * CFrame.Angles(0, math.rad(90), 0)
	local high = border.Size.Y
	local count = math.floor(wide / BAR_STEP)
	for i = 0, count do
		piece(folder, frame * CFrame.new(-wide / 2 + (i + 0.5) * wide / (count + 1), 0, 0), Vector3.new(0.3, high, 0.3), IRON, Enum.Material.Metal)
	end
	for _, height in { -high / 2 + 0.6, 0, high / 2 - 0.6 } do
		piece(folder, frame * CFrame.new(0, height, 0), Vector3.new(wide, 0.4, 0.5), BRASS, Enum.Material.Metal)
	end
	local plate = piece(folder, frame * CFrame.new(0, -high / 2 + 6.2, 0), Vector3.new(math.min(wide - 0.6, 8), 2.4, 0.7), BANNERS[side] or IRON, Enum.Material.Wood)
	board(plate, Enum.NormalId.Front, side)
	board(plate, Enum.NormalId.Back, side)
	folder.Parent = workspace
end

local function hide(border: Instance)
	if shown[border] then
		shown[border]:Destroy()
		shown[border] = nil
	end
end

function Borders.start()
	task.spawn(function()
		Side.await()
		CollectionService:GetInstanceAddedSignal(TAG):Connect(show :: any)
		CollectionService:GetInstanceRemovedSignal(TAG):Connect(hide)
		for _, border in CollectionService:GetTagged(TAG) do
			show(border :: BasePart)
		end
	end)
end

return Borders
