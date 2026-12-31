--!strict
-- BrassKit: the instruments of the display (board GT-B01-HUD-03): enamel and cream plates in scalloped brass frames, the
-- dial, the round button, the parcel and the hand. Everything is drawn from frames, strokes and paths at the size it is
-- shown, so it is sharp on every screen and nothing has to be uploaded.
--
-- The lower city uses the same instruments in iron, copper and wine. Which side the player is on is an attribute that the
-- town writes; the lab has none and stays in brass.

local Players = game:GetService("Players")

export type Theme = {
	cream: Color3,
	creamShade: Color3,
	ink: Color3,
	teal: Color3,
	tealDeep: Color3,
	metalDark: Color3,
	metal: Color3,
	metalLight: Color3,
	wine: Color3,
	wineDeep: Color3,
	wineLight: Color3,
	gold: Color3,
	alarm: Color3,
	good: Color3,
	muted: Color3,
	disabled: Color3,
	stone: Color3, -- the plate of the gravity instrument
	fall: Color3, -- everything that says DOWN
	rise: Color3, -- everything that says UP
	slate: Color3, -- the open air on the maps
	slateLight: Color3,
	land: Color3, -- the rock of an island
	shore: Color3, -- and its edge
	street: Color3,
	streetLow: Color3, -- a street further down
	stair: Color3,
	house: Color3,
	lawn: Color3,
	water: Color3,
	cover: Color3, -- a covered way
	line: Color3, -- dark edges
}

local hex = Color3.fromHex

local THEMES: { [string]: Theme } = {
	UPTOWN = {
		cream = hex("f0e2c0"),
		creamShade = hex("d8c394"),
		ink = hex("2a1b14"),
		teal = hex("123c3c"),
		tealDeep = hex("0a2526"),
		metalDark = hex("6e4c1e"),
		metal = hex("b8893c"),
		metalLight = hex("f0cf80"),
		wine = hex("5a1820"),
		wineDeep = hex("3a0e14"),
		wineLight = hex("8c2c32"),
		gold = hex("f2bd45"),
		alarm = hex("c4342a"),
		good = hex("2f7350"),
		muted = hex("c9c1a6"),
		disabled = hex("3d4b49"),
		stone = hex("1f4c51"),
		fall = hex("74cbd6"),
		rise = hex("f6a93b"),
		slate = hex("2d5c6b"),
		slateLight = hex("386b7a"),
		land = hex("6f7a58"),
		shore = hex("d8c394"),
		street = hex("e2d1ab"),
		streetLow = hex("8f8c72"),
		stair = hex("c3a677"),
		house = hex("a8674f"),
		lawn = hex("86a45c"),
		water = hex("7accd8"),
		cover = hex("2e8580"),
		line = hex("1d1e22"),
	},
	DOWNTOWN = {
		cream = hex("e2cfac"),
		creamShade = hex("bfa67c"),
		ink = hex("1f1512"),
		teal = hex("2a282b"),
		tealDeep = hex("161517"),
		metalDark = hex("4c2a1a"),
		metal = hex("a4623a"),
		metalLight = hex("e2a476"),
		wine = hex("4a1220"),
		wineDeep = hex("2c0a13"),
		wineLight = hex("7c2436"),
		gold = hex("eba44c"),
		alarm = hex("c8402a"),
		good = hex("3f6b55"),
		muted = hex("bfb09a"),
		disabled = hex("45403f"),
		stone = hex("2c2a2e"),
		fall = hex("74cbd6"),
		rise = hex("f6a93b"),
		slate = hex("232126"),
		slateLight = hex("312e34"),
		land = hex("4a403d"),
		shore = hex("7c5a45"),
		street = hex("b39c82"),
		streetLow = hex("665a53"),
		stair = hex("97795c"),
		house = hex("7c4a3a"),
		lawn = hex("5d6b4a"),
		water = hex("3f7f80"),
		cover = hex("2f6f70"),
		line = hex("151316"),
	},
}

local FAMILY = "rbxasset://fonts/families/Merriweather.json"
local SCALLOP_ROW = 2 -- px: height of the strips that fill a plate beside its cut corners
local ARC_STEP = 18 -- degrees between the points of a drawn corner

local BrassKit = {}

BrassKit.Bold = Font.new(FAMILY, Enum.FontWeight.Bold)
BrassKit.Regular = Font.new(FAMILY, Enum.FontWeight.Regular)

function BrassKit.themeOf(side: string?): Theme
	return THEMES[side or "UPTOWN"] or THEMES.UPTOWN
end

local function sideNow(): string?
	local side = Players.LocalPlayer:GetAttribute("Side")
	return if type(side) == "string" then side else nil
end

function BrassKit.theme(): Theme
	return BrassKit.themeOf(sideNow())
end

-- Light from the upper left, as on the board.
function BrassKit.metalOf(theme: Theme): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.metalLight),
		ColorSequenceKeypoint.new(0.35, theme.metal),
		ColorSequenceKeypoint.new(0.55, theme.metalLight),
		ColorSequenceKeypoint.new(1, theme.metalDark),
	})
end

local function gradient(parent: Instance, colors: ColorSequence, rotation: number)
	local shade = Instance.new("UIGradient")
	shade.Color, shade.Rotation = colors, rotation
	shade.Parent = parent
end
BrassKit.gradient = gradient

function BrassKit.round(parent: Instance, radius: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = if radius then UDim.new(0, radius) else UDim.new(1, 0)
	corner.Parent = parent
end

-- A metal edge round a frame. `inset` moves it inwards.
function BrassKit.edge(parent: Instance, theme: Theme, thickness: number, inset: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = thickness
	if inset then
		stroke.BorderOffset = UDim.new(0, -inset)
		stroke.ZIndex = 2
	end
	gradient(stroke, BrassKit.metalOf(theme), 60)
	stroke.Parent = parent
	return stroke
end

function BrassKit.box(parent: Instance, x: number, y: number, width: number, height: number, color: Color3, order: number?): Frame
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.Position, frame.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(width, height)
	frame.ZIndex = order or 1
	frame.Parent = parent
	return frame
end

-- A bar by its middle, turned clockwise.
function BrassKit.bar(parent: Instance, x: number, y: number, width: number, height: number, turn: number, color: Color3, order: number?): Frame
	local frame = BrassKit.box(parent, x, y, width, height, color, order)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Rotation = turn
	return frame
end

function BrassKit.disc(parent: Instance, x: number, y: number, radius: number, color: Color3, order: number?): Frame
	local frame = BrassKit.box(parent, x - radius, y - radius, radius * 2, radius * 2, color, order)
	BrassKit.round(frame)
	return frame
end

-- An empty area for a drawing.
function BrassKit.layer(parent: Instance, name: string, order: number?): Frame
	local layer = Instance.new("Frame")
	layer.Name = name
	layer.BackgroundTransparency = 1
	layer.Size = UDim2.fromScale(1, 1)
	layer.ZIndex = order or 0
	layer.Parent = parent
	return layer
end

function BrassKit.text(parent: Instance, name: string, size: number, color: Color3, regular: boolean?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.FontFace = if regular then BrassKit.Regular else BrassKit.Bold
	label.TextSize, label.TextColor3 = size, color
	label.Text = ""
	label.Parent = parent
	return label
end

-- A line through these points.
function BrassKit.line(parent: Instance, points: { Vector2 }, thickness: number, color: Color3 | ColorSequence, order: number?): Path2D
	local path = Instance.new("Path2D")
	path.Thickness = thickness
	path.ZIndex = order or 1
	if typeof(color) == "Color3" then
		path.Color3 = color
	else
		path.Color3 = Color3.new(1, 1, 1)
		gradient(path, color :: ColorSequence, 60)
	end
	local controls = table.create(#points)
	for _, point in points do
		table.insert(controls, Path2DControlPoint.new(UDim2.fromOffset(point.X, point.Y)))
	end
	path:SetControlPoints(controls)
	path.Parent = parent
	return path
end

-- Points on a circle, from one angle to another: degrees, clockwise from the top.
function BrassKit.arcPoints(x: number, y: number, radius: number, from: number, to: number): { Vector2 }
	local steps = math.max(1, math.ceil(math.abs(to - from) / ARC_STEP))
	local points = {}
	for step = 0, steps do
		local angle = math.rad(from + (to - from) * step / steps)
		table.insert(points, Vector2.new(x + math.sin(angle) * radius, y - math.cos(angle) * radius))
	end
	return points
end

export type Cut = "SCALLOP" | "SLANT"

-- How far a plate stands back at this height, from an edge with a cut corner. Pure.
function BrassKit.cutAt(cut: Cut, corner: number, fromEdge: number): number
	if fromEdge >= corner then
		return 0
	end
	return if cut == "SCALLOP" then math.sqrt(corner * corner - fromEdge * fromEdge) else corner - fromEdge
end

-- The outline of a plate with cut corners, moved inwards by `inset`. It starts in the middle of the top edge. Pure.
function BrassKit.outline(x: number, y: number, width: number, height: number, cut: Cut, corner: number, inset: number): { Vector2 }
	local points = { Vector2.new(x + width / 2, y + inset) }
	local function add(px: number, py: number)
		table.insert(points, Vector2.new(px, py))
	end
	-- Clockwise from the upper right corner: where it is, and where the corner is seen from.
	for index, at in { Vector2.new(x + width, y), Vector2.new(x + width, y + height), Vector2.new(x, y + height), Vector2.new(x, y) } do
		if cut == "SCALLOP" then
			local radius = corner + inset
			local reach = math.deg(math.asin(math.clamp(inset / radius, 0, 1))) -- where the arc meets the moved edge
			local from = 270 + 90 * (index - 1)
			for _, point in BrassKit.arcPoints(at.X, at.Y, radius, from - reach, from - 90 + reach) do
				add(point.X, point.Y)
			end
		else
			local inX, inY = if index <= 2 then -1 else 1, if index == 1 or index == 4 then 1 else -1
			local slide = inset * math.tan(math.rad(22.5)) -- the slanted edge moves in as far as the straight ones
			local along = Vector2.new(at.X + inX * (corner + slide), at.Y + inY * inset)
			local down = Vector2.new(at.X + inX * inset, at.Y + inY * (corner + slide))
			if index % 2 == 1 then
				add(along.X, along.Y)
				add(down.X, down.Y)
			else
				add(down.X, down.Y)
				add(along.X, along.Y)
			end
		end
	end
	table.insert(points, points[1])
	return points
end

-- A plate with cut corners in a double metal frame.
function BrassKit.plate(parent: Instance, x: number, y: number, width: number, height: number, color: Color3, theme: Theme, options: { cut: Cut?, corner: number?, order: number?, thickness: number?, plain: boolean? }?)
	local with = options or {} :: any
	local cut: Cut, corner, order = with.cut or "SCALLOP", with.corner or 8, with.order or 1
	local thickness = with.thickness or 2.5
	local function strip(top: number, tall: number, back: number)
		BrassKit.box(parent, x + back, y + top, width - 2 * back, tall, color, order)
	end
	strip(corner, height - 2 * corner, 0)
	for top = 0, corner - 1, SCALLOP_ROW do
		local tall = math.min(SCALLOP_ROW, corner - top)
		local back = math.ceil(BrassKit.cutAt(cut, corner, top + tall / 2))
		strip(top, tall, back)
		strip(height - top - tall, tall, back)
	end
	BrassKit.line(parent, BrassKit.outline(x, y, width, height, cut, corner, 0), thickness + 1.5, theme.line, order)
	BrassKit.line(parent, BrassKit.outline(x, y, width, height, cut, corner, 0), thickness, BrassKit.metalOf(theme), order + 1)
	if not with.plain then
		BrassKit.line(parent, BrassKit.outline(x, y, width, height, cut, corner, thickness + 1.5), 1, theme.metal, order + 1)
	end
end

-- A filled convex shape, from strips one pixel high. For small things that do not turn.
function BrassKit.shape(parent: Instance, points: { Vector2 }, color: Color3, order: number?)
	local top, bottom = math.huge, -math.huge
	for _, point in points do
		top, bottom = math.min(top, point.Y), math.max(bottom, point.Y)
	end
	local lastFrame: Frame?, lastLeft, lastRight = nil, 0, 0
	for row = math.floor(top), math.ceil(bottom) - 1 do
		local y = row + 0.5
		local left, right = math.huge, -math.huge
		for index, a in points do
			local b = points[index % #points + 1]
			if (a.Y <= y) ~= (b.Y <= y) then
				local x = a.X + (b.X - a.X) * (y - a.Y) / (b.Y - a.Y)
				left, right = math.min(left, x), math.max(right, x)
			end
		end
		left, right = math.round(left), math.round(right)
		if right > left then
			if lastFrame and left == lastLeft and right == lastRight then
				lastFrame.Size += UDim2.fromOffset(0, 1)
			else
				lastFrame, lastLeft, lastRight = BrassKit.box(parent, left, row, right - left, 1, color, order), left, right
			end
		end
	end
end

-- "RIGHT", "LEFT", "UP" or "DOWN": a small filled triangle by its middle.
function BrassKit.triangle(parent: Instance, x: number, y: number, size: number, way: string, color: Color3, order: number?)
	local half = size / 2
	local tip = if way == "RIGHT" then Vector2.new(half, 0) elseif way == "LEFT" then Vector2.new(-half, 0) elseif way == "UP" then Vector2.new(0, -half) else Vector2.new(0, half)
	local side = Vector2.new(tip.Y, tip.X) * 1.1
	local middle = Vector2.new(x, y)
	BrassKit.shape(parent, { middle + tip, middle - tip + side, middle - tip - side }, color, order)
end

-- The big arrow of the gravity plate.
function BrassKit.arrow(parent: Instance, x: number, y: number, height: number, up: boolean, color: Color3, order: number?)
	local head, shaft = height * 0.56, height * 0.27
	local tip = if up then y - height / 2 else y + height / 2
	local neck = if up then tip + head else tip - head
	BrassKit.shape(parent, { Vector2.new(x, tip), Vector2.new(x - head * 0.72, neck), Vector2.new(x + head * 0.72, neck) }, color, order)
	local tail = if up then y + height / 2 else y - height / 2
	BrassKit.box(parent, math.round(x - shaft / 2), math.min(neck, tail), math.round(shaft), math.abs(tail - neck), color, order)
end

-- A cardboard box with tape, seen from a corner, by its middle.
function BrassKit.parcel(parent: Instance, x: number, y: number, size: number, theme: Theme, order: number?)
	local z = order or 1
	local half, rise = size / 2, size * 0.27
	local top, bottom = y - half, y + half
	local function at(px: number, py: number): Vector2
		return Vector2.new(x + px, py)
	end
	local left, right, far, near, foot = at(-half, top + rise), at(half, top + rise), at(0, top), at(0, top + 2 * rise), at(0, bottom)
	local leftFoot, rightFoot = at(-half, bottom - rise), at(half, bottom - rise)
	BrassKit.shape(parent, { far, right, near, left }, theme.cream, z)
	BrassKit.shape(parent, { left, near, foot, leftFoot }, theme.creamShade, z)
	BrassKit.shape(parent, { near, right, rightFoot, foot }, theme.creamShade:Lerp(theme.ink, 0.28), z)
	-- The tape: over the lid from the left edge to the right one, and down the front.
	local tape, wide = theme.wine, 0.17
	local function on(a: Vector2, b: Vector2, share: number): Vector2
		return a:Lerp(b, share)
	end
	BrassKit.shape(parent, { on(left, far, 0.5 - wide), on(left, far, 0.5 + wide), on(near, right, 0.5 + wide), on(near, right, 0.5 - wide) }, tape, z + 1)
	BrassKit.shape(parent, { on(near, right, 0.5 - wide), on(near, right, 0.5 + wide), on(near, right, 0.5 + wide) + Vector2.new(0, size * 0.24), on(near, right, 0.5 - wide) + Vector2.new(0, size * 0.24) }, theme.wineDeep, z + 1)
	local line = math.max(1, size / 22)
	BrassKit.line(parent, { left, far, right, rightFoot, foot, leftFoot, left, near, right }, line, theme.ink, z + 2)
	BrassKit.line(parent, { near, foot }, line, theme.ink, z + 2)
end

-- A fist round an upright bar, by its middle.
function BrassKit.fist(parent: Instance, x: number, y: number, size: number, theme: Theme, order: number?)
	local z = order or 1
	local unit = size / 40
	local rod = BrassKit.bar(parent, x - 3 * unit, y, 6 * unit, 44 * unit, 0, Color3.new(1, 1, 1), z)
	BrassKit.round(rod, 2)
	gradient(rod, BrassKit.metalOf(theme), 0)
	-- The arm comes from the lower right, with its cuff.
	BrassKit.round(BrassKit.bar(parent, x + 13 * unit, y + 12 * unit, 13 * unit, 22 * unit, -42, theme.cream, z + 1), 3 * unit)
	BrassKit.round(BrassKit.bar(parent, x + 18 * unit, y + 17.5 * unit, 17 * unit, 8 * unit, -42, theme.creamShade, z + 2), 2 * unit)
	BrassKit.round(BrassKit.bar(parent, x + 2 * unit, y, 24 * unit, 24 * unit, 0, theme.cream, z + 2), 6 * unit)
	for finger = 0, 3 do -- closed over the bar
		local knuckle = BrassKit.bar(parent, x - 5 * unit, y + (finger - 1.5) * 6 * unit, 13 * unit, 5.6 * unit, 0, theme.cream, z + 3)
		BrassKit.round(knuckle)
		local shade = Instance.new("UIStroke")
		shade.Thickness = math.max(1, unit)
		shade.Color = theme.wineDeep
		shade.Parent = knuckle
	end
	BrassKit.round(BrassKit.bar(parent, x + 5 * unit, y - 8.5 * unit, 14 * unit, 5.6 * unit, -24, theme.cream, z + 4))
end

-- A hook on its rope: ring, shank and claw.
function BrassKit.hook(parent: Instance, x: number, y: number, size: number, theme: Theme, order: number?)
	local z = order or 1
	local unit = size / 40
	for pass, look in { { 9.5, theme.wineDeep }, { 6, theme.cream } } do
		local thick, color = look[1] * unit, look[2] :: Color3
		BrassKit.line(parent, BrassKit.arcPoints(x + 1 * unit, y - 15 * unit, 4.5 * unit, 0, 360), thick * 0.62, color, z + pass)
		BrassKit.line(parent, { Vector2.new(x + 1 * unit, y - 10 * unit), Vector2.new(x + 1 * unit, y + 2 * unit) }, thick, color, z + pass)
		BrassKit.line(parent, BrassKit.arcPoints(x - 5 * unit, y + 6 * unit, 10.5 * unit, 55, 262), thick, color, z + pass)
	end
	BrassKit.triangle(parent, x - 15.5 * unit, y + 1.5 * unit, 12 * unit, "UP", theme.cream, z + 3)
end

-- A blow of gravity: eight rays around a bright middle, long and short by turns.
function BrassKit.impact(parent: Instance, x: number, y: number, size: number, theme: Theme, order: number?)
	local z = order or 1
	local unit = size / 40
	local middle = Vector2.new(x, y)
	for pass, look in { { 9, theme.wineDeep }, { 5.4, theme.cream } } do
		for ray = 0, 7 do
			local angle = math.rad(ray * 45 + 22.5)
			local way = Vector2.new(math.cos(angle), math.sin(angle))
			BrassKit.line(parent, { middle + way * 10.5 * unit, middle + way * (if ray % 2 == 0 then 21 else 16) * unit }, (look[1] :: number) * unit, look[2] :: Color3, z + pass)
		end
	end
	BrassKit.disc(parent, x, y, 6 * unit, theme.gold, z + 3)
end

-- A burst: three chevrons that fly to the right, the last one the largest.
function BrassKit.dash(parent: Instance, x: number, y: number, size: number, theme: Theme, order: number?)
	local z = order or 1
	local unit = size / 40
	for pass, look in { { 8.5, theme.wineDeep }, { 5.2, theme.cream } } do
		for index = 0, 2 do
			local half, at = (8 + index * 4) * unit, x + (index * 11 - 13) * unit
			BrassKit.line(parent, { Vector2.new(at - half * 0.55, y - half), Vector2.new(at + half * 0.45, y), Vector2.new(at - half * 0.55, y + half) }, (look[1] :: number) * unit * (0.7 + index * 0.15), look[2] :: Color3, z + pass)
		end
	end
end

-- A layer under the contents of `host` that `draw` fills. It is drawn again when the size or the side of the city changes,
-- never otherwise. `order` puts it above some of them. Returns how to draw it again by hand.
local function scaleOf(host: GuiObject): number
	local scale, at = 1, host :: Instance?
	while at and not at:IsA("LayerCollector") do
		for _, child in at:GetChildren() do
			if child:IsA("UIScale") then
				scale *= child.Scale
			end
		end
		at = at.Parent
	end
	return math.max(scale, 0.01)
end

function BrassKit.skin(host: GuiObject, draw: (layer: Frame, size: Vector2, theme: Theme) -> (), order: number?): () -> ()
	local layer: Frame? = nil
	local drawn = Vector2.zero
	local function again()
		local size = Vector2.new(math.round(host.AbsoluteSize.X), math.round(host.AbsoluteSize.Y))
		if layer then
			layer:Destroy()
			layer = nil
		end
		drawn = size
		if size.X >= 8 and size.Y >= 8 then
			local fresh = BrassKit.layer(host, "Skin", order or 0)
			local scale = scaleOf(host)
			if math.abs(scale - 1) > 0.01 then -- drawn in real pixels: a panel that is scaled must not scale it again
				local undo = Instance.new("UIScale")
				undo.Scale = 1 / scale
				undo.Parent = fresh
				fresh.Size = UDim2.fromScale(scale, scale)
			end
			draw(fresh, size, BrassKit.theme())
			layer = fresh
		end
	end
	host:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if (host.AbsoluteSize - drawn).Magnitude >= 1 then
			again()
		end
	end)
	local recolour = Players.LocalPlayer:GetAttributeChangedSignal("Side"):Connect(again)
	host.Destroying:Once(function() -- a panel that is gone must not be drawn again, into nothing
		recolour:Disconnect()
	end)
	again()
	return again
end

-- Calls `apply` now and whenever the player's side becomes known or changes: for the colours of labels.
function BrassKit.onTheme(apply: (theme: Theme) -> ())
	Players.LocalPlayer:GetAttributeChangedSignal("Side"):Connect(function()
		apply(BrassKit.theme())
	end)
	apply(BrassKit.theme())
end

return BrassKit
