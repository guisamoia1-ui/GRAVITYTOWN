--!strict
-- FieldGauge: takes the place of the gravity instrument while this player is in a training field (LocalField), so there is
-- never more than one answer to "where do things fall". It says the same three things in the same places: the pull now
-- (the large arrow, seen from where the camera looks), the pull that comes next (the small one) and how long until then.
-- It is framed in gold and carries the word TRAINING, because the city outside keeps its own clock.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local LocalField = require(GravityLab.LocalField)
local Strings = require(GravityLab.Strings)
local BrassKit = require(script.Parent.BrassKit)

local URGENT = 2 -- seconds
local LEAST = 0.42 -- an arrow that points into the picture is drawn this small, never as nothing

type Needle = { frame: Frame, scale: UIScale }

local FieldGauge = {}

FieldGauge.title = nil :: TextLabel? -- whose field it is, for whoever gives another one than the training

local function newNeedle(layer: Frame, x: number, y: number, size: number, color: Color3, order: number): Needle
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(x, y)
	frame.Size = UDim2.fromOffset(size, size)
	frame.ZIndex = order
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	BrassKit.arrow(frame, size / 2, size / 2, size, true, color, order)
	frame.Parent = layer
	return { frame = frame, scale = scale }
end

-- How a direction of the world looks on the screen: degrees clockwise from up, and how much of it lies in the picture. Pure.
function FieldGauge.seen(camera: CFrame, direction: Vector3): (number, number)
	local right, up = direction:Dot(camera.RightVector), direction:Dot(camera.UpVector)
	local flat = math.sqrt(right * right + up * up)
	return if flat < 1e-3 then 0 else math.deg(math.atan2(right, up)), flat
end

local function wordOf(pull: Vector3): string
	return Strings.get(if pull.Y < -0.5 then "field.DOWN" elseif pull.Y > 0.5 then "field.UP" else "field.SIDE")
end

-- Builds the gauge in `gui`, over the place of `panel`. The returned function shows a field, or hides it with nil.
function FieldGauge.new(gui: ScreenGui, panel: Frame): (field: LocalField.Field?) -> ()
	local plate = Instance.new("Frame")
	plate.Name = "FieldPanel"
	plate.BackgroundTransparency = 1
	plate.Visible = false
	plate.Parent = gui
	local function follow()
		plate.AnchorPoint, plate.Position, plate.Size = panel.AnchorPoint, panel.Position, panel.Size
	end
	panel:GetPropertyChangedSignal("Position"):Connect(follow)
	panel:GetPropertyChangedSignal("Size"):Connect(follow)
	follow()

	local theme = BrassKit.theme()
	local title = BrassKit.text(plate, "Title", 12, theme.gold)
	local word = BrassKit.text(plate, "Word", 17, theme.cream)
	local left = BrassKit.text(plate, "Left", 26, theme.cream)
	for _, label in { title, word, left } do
		label.ZIndex = 9
		label.TextXAlignment = Enum.TextXAlignment.Left
	end
	left.TextXAlignment = Enum.TextXAlignment.Right
	title.Text = Strings.get("field.title")
	FieldGauge.title = title
	local now: Needle?, coming: Needle?, fill: Frame?, length = nil, nil, nil, 0
	BrassKit.skin(plate, function(layer, size, colors)
		local full = size.Y >= 60
		local radius = if full then 38 else math.floor(size.Y / 2) - 1
		local small = math.floor(radius * 0.62)
		local x, y = radius + 1, size.Y / 2
		local far = size.X - small - 2
		local top, tall = if full then 9 else 2, if full then size.Y - 18 else size.Y - 4
		BrassKit.plate(layer, x, top, far - x, tall, colors.teal, colors, { corner = if full then 8 else 5, thickness = if full then 2.5 else 1.5, plain = not full })
		for _, spot in { { x, radius, colors.gold }, { far, small, colors.metal } } do
			local at, wide, rim = spot[1] :: number, spot[2] :: number, spot[3] :: Color3
			BrassKit.disc(layer, at, y, wide, colors.line, 4)
			BrassKit.disc(layer, at, y, wide - 1, rim, 4)
			BrassKit.disc(layer, at, y, wide - (if full then 5 else 3), colors.tealDeep, 5)
			BrassKit.disc(layer, at, y, 3, rim, 6)
		end
		now = newNeedle(layer, x, y, math.floor(radius * 1.3), colors.cream, 7)
		coming = newNeedle(layer, far, y, math.floor(small * 1.25), colors.rise, 7)
		local from = x + radius + (if full then 10 else 5)
		length = far - small - (if full then 10 else 4) - from
		local thick = if full then 6 else 3
		local track = BrassKit.box(layer, from, top + tall - (if full then 14 else 6), length, thick, colors.line, 4)
		track.ClipsDescendants = true
		BrassKit.round(track, 3)
		fill = BrassKit.box(track, 0, 0, 0, thick, colors.gold, 2)
		local function put(label: TextLabel, dy: number, wide: number, high: number, text: number, dx: number?)
			label.Position, label.Size, label.TextSize = UDim2.fromOffset(from + (dx or 0), top + dy), UDim2.fromOffset(wide, high), text
		end
		if full then
			put(title, 3, length, 14, 12)
			put(word, 18, length * 0.66, 24, 17)
			put(left, 16, length * 0.34, 27, 26, length * 0.66)
		else
			title.Visible = false
			put(word, 1, length * 0.68, tall - 8, 10)
			put(left, 1, length * 0.32, tall - 8, 15, length * 0.68)
		end
	end)

	local function point(needle: Needle?, camera: CFrame, pull: Vector3, beat: number)
		if needle then
			local degrees, flat = FieldGauge.seen(camera, pull)
			needle.frame.Rotation = degrees
			needle.scale.Scale = (LEAST + (1 - LEAST) * flat) * beat
		end
	end

	return function(field)
		plate.Visible = field ~= nil
		panel.Visible = field == nil
		local camera = workspace.CurrentCamera
		if field == nil or camera == nil then
			return
		end
		local soon = field.remaining < URGENT
		local beat = if soon and not GuiService.ReducedMotionEnabled then 1 + 0.16 * math.abs(math.sin(field.remaining * math.pi * 2)) else 1
		point(now, camera.CFrame, field.pull, 1)
		point(coming, camera.CFrame, field.coming, beat)
		word.Text = wordOf(field.pull)
		local steady = field.remaining == math.huge
		left.Text = if steady then "" else string.format("%.1f", math.max(field.remaining, 0))
		left.TextColor3 = if soon then theme.rise else theme.cream
		if fill then
			fill.Size = UDim2.new(0, if steady then 0 else math.floor(length * math.clamp(field.elapsed / math.max(field.elapsed + field.remaining, 1e-3), 0, 1)), 1, 0)
		end
	end
end

return FieldGauge
