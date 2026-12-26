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

return ScreenFit
