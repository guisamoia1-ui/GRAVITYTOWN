--!strict
-- UptownSigns: localized text on the enamel plates that are not part of an original model.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))

local TAG = "UptownSign"

local UptownSigns = {}

local function decorate(sign: Instance)
	local key = sign:GetAttribute("TextKey")
	if not sign:IsA("BasePart") or type(key) ~= "string" or sign:FindFirstChild("SignGui") then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "SignGui"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.MaxDistance = 160 -- nobody reads it from farther away, and every sign costs a draw call or two
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0.35 -- readable in the shade of the shelter

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, -28, 1, -28)
	text.Position = UDim2.fromOffset(14, 14)
	text.BackgroundTransparency = 1
	text.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
	text.TextColor3 = Color3.fromRGB(233, 217, 182)
	text.TextScaled = true
	text.Text = UptownStrings.get(key)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0.08, 0), UDim.new(0.08, 0)
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0.04, 0), UDim.new(0.04, 0)
	padding.Parent = text
	local edge = Instance.new("UIStroke") -- the cream line around the enamel plates of the tapes
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Color = Color3.fromRGB(181, 103, 58)
	edge.Thickness = 5
	edge.Parent = text
	text.Parent = gui
	gui.Parent = sign
end

function UptownSigns.start()
	CollectionService:GetInstanceAddedSignal(TAG):Connect(decorate)
	for _, sign in CollectionService:GetTagged(TAG) do
		decorate(sign)
	end
end

return UptownSigns
