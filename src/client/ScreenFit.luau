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
}

local COMPACT_BELOW = 440 -- the shorter side of the area below the top bar
local MIN_BAR = Vector2.new(150, 28)
local COUNTDOWN_WIDTH = 10.9 -- of "Gravity DOWN in 00:00", in multiples of its text size

local ScreenFit = {}

ScreenFit.CARD = { X = 12, Y = 4, WIDTH = 236 } -- of the courier's card on a compact screen
ScreenFit.MENU = 44 -- side of the menu button beside it
ScreenFit.GAP = 8
ScreenFit.CLOCK_ICON = 30 -- room for the arrow at the left of a compact clock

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

-- Where messages go on a compact screen. `cardBottom` is the lower edge of the courier's card.
function ScreenFit.messageArea(fit: Fit, cardBottom: number): Rect
	local card = ScreenFit.CARD
	if fit.portrait then
		return Rect.new(card.X, cardBottom + ScreenFit.GAP, fit.size.X - card.X, fit.size.Y)
	end
	return Rect.new(card.X + card.WIDTH + ScreenFit.MENU + 2 * ScreenFit.GAP, card.Y, fit.size.X - card.X, fit.size.Y)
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
