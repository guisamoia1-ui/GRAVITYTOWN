--!strict
-- ScreenFit: how the displays share a screen. One place, so the clock, the courier's card and the messages can never
-- disagree about who is where. It looks only at the size of the screen, never at the kind of input: a tablet with a
-- keyboard is large, a phone with a gamepad is small.
--
-- Small ("compact") screens put the clock in the free part of the engine's top bar, where nothing else can be, and use
-- one column for messages: beside the card in landscape, under it in portrait.

local GuiService = game:GetService("GuiService")

export type Fit = {
	compact: boolean,
	portrait: boolean,
	size: Vector2,
	bar: Rect?, -- compact only: the free part of the top bar, in the coordinates of a gui below it
	map: Rect?, -- the round map, once the display has placed it
}

local COMPACT_BELOW = 440 -- the shorter side of the area below the top bar
local MIN_BAR = Vector2.new(150, 28)
local COUNTDOWN_WIDTH = 10.9 -- of "Gravity DOWN in 00:00", in multiples of its text size
local CARD_LEAST, CARD_MOST = 230, 420 -- width of the card on a large screen
local COLUMN_LEAST = 200 -- a message narrower than this has too many lines
local TALL_SCREEN = 1000
local MAP = { least = 64, compact = 104, large = 176, tall = 208, right = 22 } -- side of the round map; `right`: room for its level strip

local ScreenFit = {}

ScreenFit.CARD = { X = 12, Y = 4, WIDTH = 236 } -- of the courier's card on a compact screen
ScreenFit.MENU = 44 -- side of the menu button beside it
ScreenFit.GAP = 8
ScreenFit.CLOCK_ICON = 30 -- room for the arrow at the left of a compact clock
ScreenFit.GAUGE = Vector2.new(336, 78) -- the gravity gauge on a large screen, at the top centre
ScreenFit.GAUGE_TOP = 6
ScreenFit.ALERT = 30 -- height of the line under the gauge in the last seconds

function ScreenFit.isCompact(size: Vector2): boolean
	return math.min(size.X, size.Y) < COMPACT_BELOW
end

function ScreenFit.of(gui: ScreenGui): Fit
	local size = gui.AbsoluteSize
	local compact = ScreenFit.isCompact(size)
	local bar: Rect? = nil
	if compact then
		local free = GuiService.TopbarInset
		local inset = GuiService:GetGuiInset()
		if free.Width >= MIN_BAR.X and free.Height >= MIN_BAR.Y then
			bar = Rect.new(free.Min - inset, free.Max - inset)
		end
	end
	return { compact = compact, portrait = size.Y > size.X, size = size, bar = bar }
end

-- Text size of the countdown in a compact clock plate this wide, so that its last digit is never cut. Pure.
function ScreenFit.clockText(width: number): number
	return math.clamp(math.floor((width - ScreenFit.CLOCK_ICON - 6) / COUNTDOWN_WIDTH), 9, 15)
end

-- Side of the round Grip button. Pure.
function ScreenFit.grip(size: Vector2, touch: boolean): number
	return if ScreenFit.isCompact(size) then 84 elseif touch then 108 else 104
end

-- The square of the round map in the upper right corner: as large as the gauge beside it and the thumb's buttons under it
-- allow. `buttonsTop` is where those begin. Pure.
function ScreenFit.map(size: Vector2, compact: boolean, buttonsTop: number?): Rect
	local side, top
	if compact then
		top = 12
		side = math.clamp((buttonsTop or size.Y) - ScreenFit.GAP - top, MAP.least, MAP.compact)
	else
		top = 16
		local most = if size.Y >= TALL_SCREEN then MAP.tall else MAP.large
		side = math.clamp(size.X / 2 - ScreenFit.GAUGE.X / 2 - ScreenFit.GAP - MAP.right, MAP.compact, most)
	end
	side = math.floor(side)
	return Rect.new(size.X - MAP.right - side, top, size.X - MAP.right, top + side)
end

-- Where the courier's card stands, how wide it may be, and whether it had to go under the gauge. Pure.
function ScreenFit.card(size: Vector2, compact: boolean, map: Rect): (Vector2, number, boolean)
	local card, gap = ScreenFit.CARD, ScreenFit.GAP
	if compact then
		-- Held upright, the card and the map share the first row, and the menu button goes under the map.
		local room = if size.Y > size.X then map.Min.X - gap - card.X else size.X - ScreenFit.MENU - gap - 24
		return Vector2.new(card.X, card.Y), math.min(card.WIDTH, room), false
	end
	local beside = size.X / 2 - ScreenFit.GAUGE.X / 2 - card.X - ScreenFit.MENU - 2 * gap
	if beside >= CARD_LEAST then
		return Vector2.new(card.X, 8), math.min(beside, CARD_MOST), false
	end
	local top = ScreenFit.GAUGE_TOP + ScreenFit.GAUGE.Y + ScreenFit.ALERT + gap
	return Vector2.new(card.X, top), math.min(map.Min.X - card.X - ScreenFit.MENU - 2 * gap, CARD_MOST), true
end

-- Where messages go on a compact screen. `cardBottom` is the lower edge of the courier's card.
function ScreenFit.messageArea(fit: Fit, cardBottom: number): Rect
	local card, gap, map = ScreenFit.CARD, ScreenFit.GAP, fit.map
	if fit.portrait then
		if map then -- under the map too, and beside the menu button that hangs from it
			return Rect.new(card.X, math.max(cardBottom, map.Max.Y) + gap, fit.size.X - ScreenFit.MENU - 2 * gap, fit.size.Y)
		end
		return Rect.new(card.X, cardBottom + gap, fit.size.X - card.X, fit.size.Y)
	end
	local left, right = card.X + card.WIDTH + ScreenFit.MENU + 2 * gap, if map then map.Min.X - gap else fit.size.X - card.X
	if right - left < COLUMN_LEAST then -- the smallest phones: no room between the menu button and the map, so under the card
		return Rect.new(card.X, cardBottom + gap, card.X + card.WIDTH, fit.size.Y)
	end
	return Rect.new(left, card.Y, right, fit.size.Y)
end

-- Scale of a board that stands in the middle of the screen (`offsetY` below it), and how far it moves from there, so that
-- it leaves the thumb's buttons free. `buttons` is the area they take in the lower right corner, or nil without touch.
-- It goes beside them or above them, wherever it stays larger. Pure.
function ScreenFit.board(size: Vector2, compact: boolean, board: Vector2, offsetY: number, buttons: Rect?): (number, Vector2)
	local top = if compact then 4 else 72 -- the clock is above it
	local scale = if compact
		then math.clamp(math.min((size.Y - 8) / board.Y, (size.X - 16) / board.X), 0.5, 1)
		else math.clamp((size.Y - 72) / board.Y, 0.64, 1)
	local centre = size.Y / 2 + offsetY
	if buttons == nil or centre + board.Y * scale / 2 <= buttons.Min.Y - ScreenFit.GAP then
		return scale, Vector2.zero
	end
	local right, bottom = buttons.Min.X - ScreenFit.GAP, buttons.Min.Y - ScreenFit.GAP
	local beside, above = (right - ScreenFit.GAP) / board.X, (bottom - top) / board.Y
	if beside >= math.min(above, scale) then
		scale = math.clamp(beside, 0.5, scale)
		return scale, Vector2.new(math.min(0, right - (size.X + board.X * scale) / 2), 0)
	end
	scale = math.clamp(above, 0.5, scale)
	return scale, Vector2.new(0, math.min(0, bottom - board.Y * scale / 2 - centre))
end

-- Where the menu opens, and how wide. On a compact screen it takes the place of the card, which it hides: anywhere else it
-- would lie on the thumb's buttons. On a large one it hangs from its button, below the clock if it reaches that far. Pure.
function ScreenFit.menu(size: Vector2, compact: boolean, width: number, button: Vector2, side: number, clock: Vector2): (Vector2, number)
	if compact then
		return Vector2.new(ScreenFit.CARD.X, ScreenFit.CARD.Y), ScreenFit.CARD.WIDTH
	end
	local left = math.max(12, math.min(button.X, size.X - width - 12))
	local reachesClock = left + width > size.X / 2 - clock.X
	return Vector2.new(left, math.max(button.Y + side, if reachesClock then clock.Y else 0) + 6), width
end

-- The nearest place above or to the left of these areas for something with this half size. Pure.
function ScreenFit.clearOf(at: Vector2, half: Vector2, areas: { Rect }): Vector2
	for _ = 1, #areas do
		for _, area in areas do
			local left, top = area.Min.X - half.X - ScreenFit.GAP, area.Min.Y - half.Y - ScreenFit.GAP
			local right, bottom = area.Max.X + half.X + ScreenFit.GAP, area.Max.Y + half.Y + ScreenFit.GAP
			if at.X > left and at.X < right and at.Y > top and at.Y < bottom then
				at = if at.Y - top < at.X - left then Vector2.new(at.X, top) else Vector2.new(left, at.Y)
			end
		end
	end
	return at
end

return ScreenFit
