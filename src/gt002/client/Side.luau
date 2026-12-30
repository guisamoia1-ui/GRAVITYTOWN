--!strict
-- Side: which side of the city this player's courier belongs to (Regions). The server writes it on the player as soon as it
-- knows; a new courier has none until the choice is made. It never changes after that.
--
-- During the Courier's Trial there is no side yet, but there is a place: the Grand Terminal. `world` is the side whose city is
-- drawn. It changes at most once, when somebody who played the trial in Uptown goes down.

local Players = game:GetService("Players")

local Side = {}

function Side.get(): string?
	local side = Players.LocalPlayer and Players.LocalPlayer:GetAttribute("Side")
	return if type(side) == "string" then side else nil
end

-- Is this a new courier in the middle of the trial?
function Side.isTrial(): boolean
	return Players.LocalPlayer ~= nil and Players.LocalPlayer:GetAttribute("Trial") == true
end

local tried = false -- the trial was played on this visit

function Side.wasTrial(): boolean
	tried = tried or Side.isTrial()
	return tried
end

function Side.world(): string?
	return Side.get() or (if Side.wasTrial() then "UPTOWN" else nil)
end

function Side.awaitWorld(): string
	while Side.world() == nil do
		task.wait()
	end
	return Side.world() :: string
end

-- Yields until it is known.
function Side.await(): string
	while Side.get() == nil do
		task.wait()
	end
	return Side.get() :: string
end

return Side
