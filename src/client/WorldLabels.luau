--!strict
-- WorldLabels: writes the localized text on tagged sign parts. The world stores a string key, not the text.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab.GravityConfig)
local Strings = require(GravityLab.Strings)

local WorldLabels = {}

local function decorate(sign: Instance)
	local key = sign:GetAttribute("LabelKey")
	if not sign:IsA("BasePart") or type(key) ~= "string" or sign:FindFirstChild("LabelGui") then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "LabelGui"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0

	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	text.TextColor3 = Color3.fromRGB(250, 240, 220)
	text.TextScaled = true
	text.Text = Strings.get(key)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.05, 0)
	padding.PaddingRight = UDim.new(0.05, 0)
	padding.PaddingTop = UDim.new(0.1, 0)
	padding.PaddingBottom = UDim.new(0.1, 0)
	padding.Parent = text

	text.Parent = gui
	gui.Parent = sign
end

function WorldLabels.start()
	CollectionService:GetInstanceAddedSignal(GravityConfig.Tags.Label):Connect(decorate)
	for _, sign in CollectionService:GetTagged(GravityConfig.Tags.Label) do
		decorate(sign)
	end
end

return WorldLabels
