--!strict
-- DisplayClock: the time to use for anything shown to the player. After a hitch the predicted clock can step back
-- a few frames; right at a flip that would show the old phase again for an instant. This one never goes back.
--
-- Whoever joins a running server starts with a clock of their own, near zero, and it jumps to the server's a moment
-- later (measured: up to 1.6 s). Until then this one shows the server's time.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState"))

local MAX_HOLD_SECONDS = 2 -- a larger step back is a real change of clock, so follow it

local DisplayClock = {}

local shown = 0

function DisplayClock.now(): number
	local now = time()
	local lead = GravityState.getLead()
	if lead and lead < -MAX_HOLD_SECONDS then
		now -= lead
	end
	if now > shown or shown - now > MAX_HOLD_SECONDS then
		shown = now
	end
	return shown
end

return DisplayClock
