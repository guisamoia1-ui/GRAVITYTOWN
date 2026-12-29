--!strict
-- Side: which side of the city this player's courier belongs to (Regions). The server writes it on the player as soon as it
-- knows; a new courier has none until the choice is made. It never changes after that.

local Players = game:GetService("Players")

local Side = {}

function Side.get(): string?
	local side = Players.LocalPlayer and Players.LocalPlayer:GetAttribute("Side")
	return if type(side) == "string" then side else nil
end

-- Yields until it is known.
function Side.await(): string
	while Side.get() == nil do
		task.wait()
	end
	return Side.get() :: string
end

return Side
