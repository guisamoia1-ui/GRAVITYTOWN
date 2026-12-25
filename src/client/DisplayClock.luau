--!strict
-- DisplayClock: the time to use for anything shown to the player. After a hitch the predicted clock can step back
-- a few frames; right at a flip that would show the old phase again for an instant. This one never goes back.

local MAX_HOLD_SECONDS = 2 -- a larger step back is a real change of clock, so follow it

local DisplayClock = {}

local shown = 0

function DisplayClock.now(): number
	local now = time()
	if now > shown or shown - now > MAX_HOLD_SECONDS then
		shown = now
	end
	return shown
end

return DisplayClock
