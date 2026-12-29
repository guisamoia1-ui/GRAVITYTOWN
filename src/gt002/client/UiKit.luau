--!strict
-- UiKit: the look of the panels of the town (petrol enamel in a brass frame, cream text, oxblood) and small constructors for
-- it. The instruments of the display itself are drawn by BrassKit; this gives the same materials to lists and buttons. In
-- the lower city they are iron, copper and wine: `setSide` changes the colours, also of what is already there.

local BrassKit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("BrassKit"))

local UiKit = {}

UiKit.Colors = {
	plate = Color3.fromHex("123c3c"),
	plateLight = Color3.fromHex("24595a"),
	copper = Color3.fromHex("a8622f"),
	cream = Color3.fromHex("f0e2c0"),
	muted = Color3.fromHex("c9c1a6"),
	gold = Color3.fromHex("f2c45a"),
	green = Color3.fromHex("2f7350"),
	greenText = Color3.fromHex("a9dda0"),
	red = Color3.fromHex("8c2c32"),
	redText = Color3.fromHex("ffa48c"),
	disabled = Color3.fromHex("3d4b49"),
}

local LOWER = {
	plate = Color3.fromHex("2a282b"),
	plateLight = Color3.fromHex("4b4144"),
	copper = Color3.fromHex("a4623a"),
	cream = Color3.fromHex("e8d6b4"),
	muted = Color3.fromHex("bfb09a"),
	gold = Color3.fromHex("eba44c"),
	green = Color3.fromHex("3f6b55"),
	greenText = Color3.fromHex("a9d1a8"),
	red = Color3.fromHex("7c2436"),
	redText = Color3.fromHex("ff9c84"),
	disabled = Color3.fromHex("45403f"),
}
local UPPER = table.clone(UiKit.Colors)

UiKit.Bold = BrassKit.Bold
UiKit.Medium = BrassKit.Regular

local made: { GuiObject | UIStroke } = {} -- everything that wears these colours, until the side is known
local known = false

local function wears(instance: GuiObject | UIStroke)
	if not known then
		table.insert(made, instance)
	end
end

-- For the side of this courier, once it is known: the same table, so whoever kept it sees the change, and what is already on
-- the screen changes with it.
function UiKit.setSide(side: string)
	local colors: { [string]: Color3 } = UiKit.Colors :: any
	local new: { [string]: Color3 } = {} -- by the old colour
	local source: { [string]: Color3 } = (if side == "DOWNTOWN" then LOWER else UPPER) :: any
	for name, color in source do
		new[colors[name]:ToHex()] = color
		colors[name] = color
	end
	local metal = BrassKit.metalOf(BrassKit.themeOf(side))
	for _, instance in made do
		if instance:IsA("UIStroke") then
			local shade = instance:FindFirstChildOfClass("UIGradient")
			if shade then
				shade.Color = metal
			end
		elseif instance:IsA("GuiObject") then
			instance.BackgroundColor3 = new[instance.BackgroundColor3:ToHex()] or instance.BackgroundColor3
			if instance:IsA("TextLabel") or instance:IsA("TextButton") then
				instance.TextColor3 = new[instance.TextColor3:ToHex()] or instance.TextColor3
			end
		end
	end
	made, known = {}, true
end

function UiKit.round(parent: Instance, radius: number)
	BrassKit.round(parent, radius)
end

-- The brass frame of a plate that changes its size: strokes only, so lists inside are not disturbed.
function UiKit.frame(parent: GuiObject, thickness: number, inner: boolean?): UIStroke
	local edge = BrassKit.edge(parent, BrassKit.theme(), thickness)
	wears(edge)
	if inner then
		local line = BrassKit.edge(parent, BrassKit.theme(), 1, thickness + 2)
		line.Name = "Inner"
		wears(line)
	end
	return edge
end

function UiKit.plate(parent: Instance, name: string): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	wears(frame)
	frame.BackgroundColor3 = UiKit.Colors.plate
	frame.BackgroundTransparency = 0.06
	frame.BorderSizePixel = 0
	UiKit.round(frame, 7)
	UiKit.frame(frame, 2.5, true)
	frame.Parent = parent
	return frame
end

function UiKit.text(parent: Instance, name: string, size: number, bold: boolean, color: Color3?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	wears(label)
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
	wears(button)
	button.FontFace = UiKit.Bold
	button.TextSize = size
	button.TextColor3 = UiKit.Colors.cream
	button.BackgroundColor3 = UiKit.Colors.plateLight
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Text = ""
	UiKit.round(button, 5)
	UiKit.frame(button, 1.5).ZIndex = 0 -- under the edge that marks a choice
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
