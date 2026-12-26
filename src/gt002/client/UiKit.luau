--!strict
-- UiKit: the look of the GT-002 displays (enamel plates of the tapes: petrol, copper edge, cream text) and small
-- constructors for it. Matches the sizes and fonts of the GT-001 HUD.

local UiKit = {}

UiKit.Colors = {
	plate = Color3.fromRGB(22, 52, 54),
	plateLight = Color3.fromRGB(31, 95, 99),
	copper = Color3.fromRGB(200, 124, 72),
	cream = Color3.fromRGB(250, 240, 220),
	muted = Color3.fromRGB(190, 200, 188),
	gold = Color3.fromRGB(245, 196, 104),
	green = Color3.fromRGB(70, 160, 96),
	greenText = Color3.fromRGB(140, 226, 158),
	red = Color3.fromRGB(196, 72, 54),
	redText = Color3.fromRGB(255, 150, 128),
	disabled = Color3.fromRGB(62, 78, 78),
}

UiKit.Bold = Font.fromEnum(Enum.Font.GothamBold)
UiKit.Medium = Font.fromEnum(Enum.Font.GothamMedium)

function UiKit.round(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

function UiKit.plate(parent: Instance, name: string): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = UiKit.Colors.plate
	frame.BackgroundTransparency = 0.1
	frame.BorderSizePixel = 0
	UiKit.round(frame, 10)
	local edge = Instance.new("UIStroke")
	edge.Color = UiKit.Colors.copper
	edge.Thickness = 2
	edge.Parent = frame
	frame.Parent = parent
	return frame
end

function UiKit.text(parent: Instance, name: string, size: number, bold: boolean, color: Color3?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.FontFace = if bold then UiKit.Bold else UiKit.Medium
	label.TextSize = size
	label.TextColor3 = color or UiKit.Colors.cream
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.Text = ""
	label.Size = UDim2.new(1, 0, 0, size + 4)
	label.Parent = parent
	return label
end

function UiKit.button(parent: Instance, name: string, size: number): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.FontFace = UiKit.Bold
	button.TextSize = size
	button.TextColor3 = UiKit.Colors.cream
	button.BackgroundColor3 = UiKit.Colors.plateLight
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Text = ""
	UiKit.round(button, 8)
	button.Parent = parent
	return button
end

function UiKit.pad(parent: Instance, horizontal: number, vertical: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, horizontal), UDim.new(0, horizontal)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, vertical), UDim.new(0, vertical)
	padding.Parent = parent
end

function UiKit.stack(parent: Instance, gap: number, direction: Enum.FillDirection?): UIListLayout
	local list = Instance.new("UIListLayout")
	list.FillDirection = direction or Enum.FillDirection.Vertical
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, gap)
	list.Parent = parent
	return list
end

return UiKit
