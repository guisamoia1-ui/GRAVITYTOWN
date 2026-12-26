--!strict
-- Terminals: where contracts are accepted and delivered. Found by tag and by the "Id" attribute, never by the name of a
-- decorative object. The point is on the floor in front of a counter.

local CollectionService = game:GetService("CollectionService")

local DeliveryConfig = require(script.Parent.DeliveryConfig)

local INTERACTION = DeliveryConfig.Interaction
local STANDING_HEIGHT = 3 -- the centre of an avatar above its feet

local Terminals = {}

function Terminals.getPart(id: string): BasePart?
	for _, part in CollectionService:GetTagged(DeliveryConfig.TerminalTag) do
		if part:IsA("BasePart") and part:GetAttribute("Id") == id and part:IsDescendantOf(workspace) then
			return part
		end
	end
	return nil
end

-- The terminal that `position` (the centre of an avatar) can use, or nil. The closest one wins. The server passes
-- `asServer`: its reach is a little wider, because it sees every avatar slightly later than its owner does.
function Terminals.at(position: Vector3, asServer: boolean?): string?
	local best: string?, bestDistance = nil, if asServer then INTERACTION.ServerRange else INTERACTION.Range
	local heightRange = if asServer then INTERACTION.ServerHeightRange else INTERACTION.HeightRange
	for id in DeliveryConfig.Terminals do
		local part = Terminals.getPart(id)
		if part then
			local offset = position - part.Position
			local distance = Vector3.new(offset.X, 0, offset.Z).Magnitude
			if distance <= bestDistance and math.abs(offset.Y - STANDING_HEIGHT) <= heightRange then
				best, bestDistance = id, distance
			end
		end
	end
	return best
end

return Terminals
