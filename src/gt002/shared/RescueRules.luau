--!strict
-- RescueRules: people whom a turn of gravity has left in the ruin on the cliff, and where they are safe. Pure data. They are
-- carried on the back, in sight of everybody; a fall costs nothing but the way, and nobody is ever lost for good.

export type Place = { id: string, at: Vector3, turn: number, person: string } -- `person` is a kind of citizen (tools/art/Citizens.cs)

local RescueRules = {}

RescueRules.Places = {
	{ id = "WEST", at = Vector3.new(587.2, 188, -310.8), turn = 155, person = "Citizen2" },
	{ id = "NORTH", at = Vector3.new(602, 188, -347.3), turn = 250, person = "Citizen5" },
	{ id = "SOUTH", at = Vector3.new(601.3, 188, -309.7), turn = 55, person = "Citizen11" },
} :: { Place }

-- The shelter: beside the pool of the Institute's court, where the way from the ruin comes in.
RescueRules.Shelter = Vector3.new(460, 190, -347)
RescueRules.SHELTER_STUDS = 6.5
RescueRules.HAND_STUDS = 7
RescueRules.BACK_SECONDS = 9 -- until somebody else needs help at the same place
RescueRules.WAITS_SECONDS = 60 -- somebody who was set down waits this long for the same helper

function RescueRules.isAt(position: Vector3, point: Vector3, studs: number): boolean
	local offset = position - point
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= studs and offset.Y > -3 and offset.Y < 9
end

return RescueRules
