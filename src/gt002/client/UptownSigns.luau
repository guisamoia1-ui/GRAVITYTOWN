--!strict
-- UptownSigns: localized text on the enamel plates that are not part of an original model.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Language = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Language"))
local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))

local TAG = "UptownSign"
local GOLD, CREAM = Color3.fromRGB(226, 190, 118), Color3.fromRGB(240, 228, 200)

-- The boards of the Grand Dispatch Terminal: gold letters with serifs, first line large, on a plate the model draws.
local function engrave(gui: SurfaceGui, words: string, style: string)
	local lines = string.split(words, "\n")
	local top = 0
	for number, line in lines do
		local tall = if #lines == 1 then 1 elseif style == "letters" then (if number == 1 then 0.42 else 0.58) else (if number == 1 then 0.56 else 0.44)
		local text = Instance.new("TextLabel")
		text.Name = "Line" .. number
		text.Size = UDim2.fromScale(0.94, tall * 0.9)
		text.Position = UDim2.fromScale(0.03, top + tall * 0.05)
		text.BackgroundTransparency = 1
		text.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", if number == 1 or style == "letters" then Enum.FontWeight.Bold else Enum.FontWeight.Regular)
		text.TextColor3 = if number == 1 or style == "letters" then GOLD else CREAM
		text.TextScaled = true
		text.Text = line
		text.Parent = gui
		top += tall
	end
end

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

	local style = sign:GetAttribute("Style")
	if type(style) == "string" then
		gui.MaxDistance = 260
		gui.PixelsPerStud = if style == "letters" then 34 else 60
		if style == "floor" then -- words one walks over
			gui.Face = Enum.NormalId.Top
			gui.MaxDistance = 110
		elseif style == "way" then -- the arm of a signpost: there are many, and each is for who stands in that square
			gui.MaxDistance = 75
		end
		engrave(gui, UptownStrings.get(key), style)
		gui.Parent = sign
		return
	end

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
	Language.onChanged(function() -- every sign is painted again
		for _, sign in CollectionService:GetTagged(TAG) do
			local old = sign:FindFirstChild("SignGui")
			if old then
				old:Destroy()
			end
			decorate(sign)
		end
	end)
end

return UptownSigns
