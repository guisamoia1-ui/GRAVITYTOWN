--!strict
-- Assist: whether this player wants more words on the screen: the name and the distance over the next corner, and hints that
-- stay. Off at first, because the map, the route and the signs lead on their own. It is a choice of the display on this
-- device and changes nothing about the work.

local Assist = {}

local on = false

function Assist.isOn(): boolean
	return on
end

function Assist.toggle()
	on = not on
end

return Assist
