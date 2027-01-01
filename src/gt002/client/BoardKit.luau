--!strict
-- BoardKit: the plates of board GT-P03-UI-01 for the pages of the adventure: deep navy with notched corners in a double line of
-- gold, a round crest on the middle of the upper edge, a title between two short lines, drawn signs instead of words, and the
-- wide cream button of the next step. Drawn by BrassKit from frames and paths: nothing is uploaded, sharp on every screen.

local clients = script.Parent.Parent
local BrassKit = require(clients:WaitForChild("GravityLabClient"):WaitForChild("BrassKit"))
local UiKit = require(script.Parent.UiKit)

local BoardKit = {}

BoardKit.NAVY = Color3.fromHex("0f2a37")
BoardKit.NAVY_LIGHT = Color3.fromHex("1b4351")
BoardKit.GLOW = Color3.fromHex("5fe6d4")
BoardKit.CREST = 20 -- its radius: so much stands over the upper edge
local CORNER = 15

export type Look = "CREAM" | "DARK" | "LIT"
export type State = "LIT" | "CARD" | "EMPTY"
-- `show`: what it says, how it looks and the sign behind the words; it is drawn again only when one of them has changed.
export type Key = { button: TextButton, show: (text: string, look: Look, sign: string?) -> () }
type Theme = BrassKit.Theme

-- Signs ------------------------------------------------------------------------------------------------------------------

local function ring(x: number, y: number, wide: number, high: number, turn: number, from: number?, to: number?): { Vector2 }
	local points, lean = {}, math.rad(turn)
	local first, last = math.rad(from or 0), math.rad(to or 360)
	local steps = math.max(6, math.ceil((last - first) / 0.3))
	for step = 0, steps do
		local a = first + (last - first) * step / steps
		local u, v = math.cos(a) * wide, math.sin(a) * high
		table.insert(points, Vector2.new(x + u * math.cos(lean) - v * math.sin(lean), y + u * math.sin(lean) + v * math.cos(lean)))
	end
	return points
end
BoardKit.ring = ring

-- A sign by its middle. What it is, in a drawing of 40 by 40: FORCE a fist, CONTROL a target, ENDURANCE a pulse, FLIGHT a wing,
-- VECTORS four ways, HOOK, GUARDIAN an eye in four shells, and the small ones for headings.
function BoardKit.sign(layer: Instance, kind: string, x: number, y: number, size: number, color: Color3, order: number?)
	local z, unit = order or 1, size / 40
	local function at(px: number, py: number): Vector2
		return Vector2.new(x + px * unit, y + py * unit)
	end
	local function line(points: { { number } }, thick: number, tint: Color3?)
		local list = {}
		for _, point in points do
			table.insert(list, at(point[1], point[2]))
		end
		BrassKit.line(layer, list, math.max(1, thick * unit), tint or color, z)
	end
	local function round(px: number, py: number, radius: number, thick: number, tint: Color3?)
		BrassKit.line(layer, ring(x + px * unit, y + py * unit, radius * unit, radius * unit, 0), math.max(1, thick * unit), tint or color, z)
	end
	local function dot(px: number, py: number, radius: number, tint: Color3?)
		BrassKit.disc(layer, x + px * unit, y + py * unit, radius * unit, tint or color, z)
	end
	if kind == "FORCE" then
		local function block(px: number, py: number, wide: number, high: number, above: number)
			local part = BrassKit.bar(layer, x + px * unit, y + py * unit, wide * unit, high * unit, 0, color, z + above)
			BrassKit.round(part, math.max(1, math.floor(2.6 * unit)))
			local edge = Instance.new("UIStroke")
			edge.Thickness, edge.Color = math.max(1, 1.3 * unit), BoardKit.NAVY
			edge.Parent = part
		end
		block(0, 6, 26, 17, 0)
		for finger = 0, 3 do
			block(-10.5 + finger * 7, -6, 7, 15, 1)
		end
		block(-3, 4.5, 20, 7.5, 2)
	elseif kind == "CONTROL" then
		round(0, 0, 14, 2.6)
		round(0, 0, 7.5, 2.2)
		dot(0, 0, 2.8)
		for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			line({ { way[1] * 11.5, way[2] * 11.5 }, { way[1] * 19, way[2] * 19 } }, 2.4)
		end
	elseif kind == "ENDURANCE" then
		line({ { -19, 2 }, { -10, 2 }, { -6, -6 }, { -1, 14 }, { 5, -15 }, { 9.5, 6 }, { 12, 2 }, { 19, 2 } }, 3)
	elseif kind == "FLIGHT" then
		line({ { -16, 13 }, { -12, 2 }, { -3, -7 }, { 8, -12 }, { 19, -14 } }, 4.4)
		line({ { -12, 13 }, { -4, 4 }, { 6, -1 }, { 16, -4 } }, 3.8)
		line({ { -9, 14 }, { -1, 9 }, { 12, 4.5 } }, 3.4)
		line({ { -5, 15.5 }, { 7, 12 } }, 3)
	elseif kind == "VECTORS" then
		for _, way in { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } } do
			local a, b = way[1], way[2]
			line({ { a * 5, b * 5 }, { a * 16, b * 16 } }, 3.2)
			line({ { a * 11 + b * 6, b * 11 - a * 6 }, { a * 18, b * 18 }, { a * 11 - b * 6, b * 11 + a * 6 } }, 3.2)
		end
	elseif kind == "HOOK" then
		round(1, -14.5, 4, 2.6)
		line({ { 1, -10 }, { 1, 2 } }, 4)
		BrassKit.line(layer, BrassKit.arcPoints(x - 4.5 * unit, y + 6.5 * unit, 10 * unit, 62, 262), math.max(1, 4 * unit), color, z)
		line({ { -18.5, 5 }, { -14.5, -1.5 }, { -9.5, 4 } }, 3)
	elseif kind == "GUARDIAN" then
		for quarter = 0, 3 do
			BrassKit.line(layer, ring(x, y, 16 * unit, 16 * unit, 0, quarter * 90 + 14, quarter * 90 + 76), math.max(1, 5 * unit), color, z)
		end
		dot(0, 0, 8)
		dot(0, 0, 4.6, BoardKit.GLOW)
		dot(0, 0, 1.8, BoardKit.NAVY)
	elseif kind == "COMPASS" then
		round(0, 0, 16, 2)
		for turn = 0, 1 do
			local long, short = if turn == 0 then 15 else 10, if turn == 0 then 3.4 else 2.6
			local lean = turn * 45
			for quarter = 0, 3 do
				local angle = math.rad(lean + quarter * 90)
				local dx, dy = math.sin(angle), -math.cos(angle)
				line({ { dx * long, dy * long }, { -dy * short, dx * short } }, 1.8)
				line({ { dx * long, dy * long }, { dy * short, -dx * short } }, 1.8)
			end
		end
		dot(0, 0, 2.2)
	elseif kind == "PEOPLE" then
		dot(0, -8, 5.2)
		line({ { -9, 13 }, { -8, 4 }, { -3, 0.5 }, { 3, 0.5 }, { 8, 4 }, { 9, 13 } }, 3)
		for _, side in { -1, 1 } do
			dot(side * 13, -3.5, 3.8)
			line({ { side * 12, 4 }, { side * 16, 6 }, { side * 18, 13 } }, 2.4)
		end
	elseif kind == "BOOK" then
		for _, side in { -1, 1 } do
			line({ { 0, -7 }, { side * 7, -11 }, { side * 17, -9 }, { side * 17, 10 }, { side * 7, 8 }, { 0, 12 } }, 2.4)
			line({ { side * 5, -3.5 }, { side * 13, -3 } }, 1.6)
			line({ { side * 5, 2 }, { side * 13, 2.5 } }, 1.6)
		end
		line({ { 0, -7 }, { 0, 12 } }, 2.4)
	elseif kind == "CHECK" then
		line({ { -11, 1 }, { -3, 9 }, { 12, -9 } }, 5.4)
	elseif kind == "PLACE" then -- a pin on a map
		BrassKit.line(layer, BrassKit.arcPoints(x, y - 5 * unit, 10 * unit, -125, 125), math.max(1, 3 * unit), color, z)
		line({ { -8.2, 1 }, { 0, 16 }, { 8.2, 1 } }, 3)
		dot(0, -5, 3.6)
	elseif kind == "FIND" then -- an eye
		line({ { -18, 0 }, { -9, -8 }, { 0, -10.5 }, { 9, -8 }, { 18, 0 }, { 9, 8 }, { 0, 10.5 }, { -9, 8 }, { -18, 0 } }, 2.4)
		dot(0, 0, 5)
	elseif kind == "STONE" then -- an orbit
		BrassKit.line(layer, ring(x, y, 17 * unit, 7 * unit, -28), math.max(1, 2.4 * unit), color, z)
		dot(0, 0, 5.4)
		dot(14, -9, 2.8)
	elseif kind == "TRIAL" then -- a medal
		round(0, -4, 10, 2.6)
		dot(0, -4, 4.4)
		line({ { -6, 6 }, { -9, 17 }, { -2, 12.5 } }, 2.4)
		line({ { 6, 6 }, { 9, 17 }, { 2, 12.5 } }, 2.4)
	elseif kind == "MEETING" then -- two blades of light that meet
		line({ { -14, -14 }, { 14, 14 } }, 3)
		line({ { 14, -14 }, { -14, 14 } }, 3)
		dot(0, 0, 5)
	elseif kind == "HEART" then -- somebody who was brought home
		line({ { 0, 14 }, { -13, 1 }, { -14, -7 }, { -7, -12 }, { 0, -5 }, { 7, -12 }, { 14, -7 }, { 13, 1 }, { 0, 14 } }, 3)
	elseif kind == "NEXT" then
		line({ { -7, -14 }, { 8, 0 }, { -7, 14 } }, 6)
	elseif kind == "RESET" then
		BrassKit.line(layer, BrassKit.arcPoints(x, y, 12 * unit, 70, 358), math.max(1.2, 4 * unit), color, z)
		line({ { -4, -21 }, { 6, -12 }, { -4, -3 } }, 4)
	end
end

-- A sign in a thin ring of gold.
function BoardKit.badge(layer: Instance, kind: string, x: number, y: number, radius: number, color: Color3, theme: Theme, order: number?)
	local z = order or 1
	BrassKit.disc(layer, x, y, radius, theme.line, z)
	BrassKit.gradient(BrassKit.disc(layer, x, y, radius - 0.5, Color3.new(1, 1, 1), z), BrassKit.metalOf(theme), 55)
	BrassKit.disc(layer, x, y, radius - math.max(1.5, radius * 0.1), BoardKit.NAVY, z)
	BoardKit.sign(layer, kind, x, y, radius * 1.26, color, z + 1)
end

-- Plates -----------------------------------------------------------------------------------------------------------------

-- A page. `crest`: the sign on its upper edge. Its contents go into `inside`, which leaves the frame free.
function BoardKit.page(parent: Instance, name: string, crest: string): (Frame, Frame)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = parent
	BrassKit.skin(frame, function(layer, size, theme)
		local scale = size.X / math.max(frame.Size.X.Offset, 1) -- a page that is scaled keeps its proportions
		BrassKit.plate(layer, 0, 0, size.X, size.Y, BoardKit.NAVY, theme, { cut = "SLANT", corner = math.round(CORNER * scale), thickness = 2.5 })
		for _, side in { -1, 1 } do -- the line swells towards the crest
			BrassKit.round(BrassKit.bar(layer, size.X / 2 + side * 46 * scale, 0, 54 * scale, 5 * scale, 0, theme.metal, 3))
		end
		BoardKit.badge(layer, crest, size.X / 2, 0, BoardKit.CREST * scale, theme.cream, theme, 4)
	end)
	local inside = Instance.new("Frame")
	inside.Name = "Inside"
	inside.BackgroundTransparency = 1
	inside.Position, inside.Size = UDim2.fromOffset(16, 14), UDim2.new(1, -32, 1, -28)
	inside.Parent = frame
	return frame, inside
end

-- A smaller plate inside a page. `read` says whether it is the chosen one, one of them or an empty place; call what is
-- returned when that has changed.
function BoardKit.card(host: GuiObject, read: () -> State): () -> ()
	return BrassKit.skin(host, function(layer, size, theme)
		local state = read()
		local on = state == "LIT"
		local corner = math.round(math.min(size.X, size.Y) * 0.07)
		if state == "EMPTY" then
			BrassKit.line(layer, BrassKit.outline(0, 0, size.X, size.Y, "SLANT", corner, 0), 1, theme.metalDark, 1)
			return
		end
		if on then
			for step = 3, 1, -1 do
				BrassKit.line(layer, BrassKit.outline(0, 0, size.X, size.Y, "SLANT", corner, 0), 2 + step * 3, BoardKit.GLOW:Lerp(BoardKit.NAVY, 0.5 + step * 0.13), 1)
			end
		end
		BrassKit.plate(layer, 0, 0, size.X, size.Y, if on then BoardKit.NAVY_LIGHT else BoardKit.NAVY:Lerp(BoardKit.NAVY_LIGHT, 0.45), theme, { cut = "SLANT", corner = corner, thickness = if on then 2.5 else 1.5, plain = not on, order = 2 })
	end)
end

-- A title in the middle, between two short lines.
function BoardKit.heading(parent: Instance, name: string, size: number): (Frame, TextLabel)
	local row = Instance.new("Frame")
	row.Name = name
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, size + 6)
	row.Parent = parent
	local list = UiKit.stack(row, 9, Enum.FillDirection.Horizontal)
	list.HorizontalAlignment, list.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
	local label = UiKit.text(row, "Words", size, true)
	label.TextXAlignment, label.TextWrapped = Enum.TextXAlignment.Center, false
	label.AutomaticSize, label.Size, label.LayoutOrder = Enum.AutomaticSize.X, UDim2.new(0, 0, 1, 0), 2
	for side = 0, 1 do
		local line = Instance.new("Frame")
		line.Name = "Line"
		line.BorderSizePixel = 0
		line.BackgroundColor3 = UiKit.Colors.gold
		line.Size, line.LayoutOrder = UDim2.fromOffset(18, 1), 1 + side * 2
		line.Parent = row
	end
	return row, label
end

-- A button with notched corners: cream for the next step, dark for the others, lighter for the page that is open.
function BoardKit.key(parent: Instance, name: string, size: number): Key
	local look: Look, sign = "DARK", nil :: string?
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = ""
	button.BackgroundTransparency = 1
	button.AutoButtonColor = false
	button.Parent = parent
	local word = UiKit.text(button, "Word", size, true)
	word.TextXAlignment, word.ZIndex, word.TextWrapped = Enum.TextXAlignment.Center, 4, true
	local redraw = BrassKit.skin(button, function(layer, area, theme)
		local cream = look == "CREAM"
		BrassKit.plate(layer, 0, 0, area.X, area.Y, if cream then theme.cream elseif look == "LIT" then BoardKit.NAVY_LIGHT:Lerp(BoardKit.GLOW, 0.2) else BoardKit.NAVY_LIGHT, theme, { cut = "SLANT", corner = math.round(area.Y * 0.2), thickness = 2, plain = not cream })
		if sign then
			BoardKit.sign(layer, sign, area.X - area.Y * 0.46, area.Y / 2, area.Y * 0.42, if cream then theme.ink else theme.cream, 3)
		end
		word.TextColor3 = if cream then theme.ink else theme.cream
		word.Position = UDim2.fromScale(0.04, 0)
		word.Size = UDim2.fromScale(if sign then 0.96 - area.Y * 0.82 / area.X else 0.92, 1)
	end)
	local over = Instance.new("Frame") -- under the pointer, or chosen with the stick, it is lighter
	over.Name = "Over"
	over.BackgroundColor3 = Color3.new(1, 1, 1)
	over.BackgroundTransparency, over.BorderSizePixel, over.ZIndex = 1, 0, 5
	over.Position, over.Size = UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8)
	over.Parent = button
	button:GetPropertyChangedSignal("GuiState"):Connect(function()
		local state = button.GuiState
		over.BackgroundTransparency = if state == Enum.GuiState.Hover then 0.86 elseif state == Enum.GuiState.Press then 0.72 else 1
	end)
	return {
		button = button,
		show = function(text, newLook, newSign)
			word.Text = text
			if newLook ~= look or newSign ~= sign then
				look, sign = newLook, newSign
				redraw()
			end
		end,
	}
end

return BoardKit
