--!strict
-- Realm: which parts of the old city this build holds. GT-RESET-01 builds the first island alone; the lower city and the
-- neutral ground keep their code and their plans (art/legacy/below) and are simply not here. Nothing asks for a build by
-- its name: it asks what is in the atlas.

local WardAtlas = require(script.Parent:WaitForChild("WardAtlas")) :: any

local institute = WardAtlas.GRAVITY_INSTITUTE ~= nil

return {
	Downtown = WardAtlas.DROPGATE ~= nil,
	Divide = WardAtlas.LIFT_EXCHANGE ~= nil,
	Institute = institute,
	FirstShift = not institute, -- the first shift of the couriers leads only where there is no First Ascension
}
