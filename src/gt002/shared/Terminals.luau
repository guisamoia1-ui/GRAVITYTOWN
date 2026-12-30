--!strict
-- Terminals: where contracts are accepted and delivered. Found by tag and by the "Id" attribute, never by the name of a
-- decorative object. The point is on the floor in front of a counter.

local CollectionService = game:GetService("CollectionService")

local DeliveryConfig = require(script.Parent.DeliveryConfig)

local INTERACTION = DeliveryConfig.Interaction
local STANDING_HEIGHT = 3 -- the centre of an avatar above its feet

local Terminals = {}

-- A city has dozens of counters and every client asks each frame: they are listed once, and again when one appears.
local parts: { [string]: BasePart }? = nil

local function list(): { [string]: BasePart }
	local known = parts
	if known == nil then
		known = {}
		for _, part in CollectionService:GetTagged(DeliveryConfig.TerminalTag) do
			local id = part:GetAttribute("Id")
			if part:IsA("BasePart") and type(id) == "string" and part:IsDescendantOf(workspace) then
				(known :: any)[id] = part
			end
		end
		parts = known
	end
	return known :: any
end

local function forget()
	parts = nil
end
CollectionService:GetInstanceAddedSignal(DeliveryConfig.TerminalTag):Connect(forget)
CollectionService:GetInstanceRemovedSignal(DeliveryConfig.TerminalTag):Connect(forget)

function Terminals.getPart(id: string): BasePart?
	return list()[id]
end

-- Every counter that is there, by id. Not to be changed.
function Terminals.all(): { [string]: BasePart }
	return list()
end

-- The terminal that `position` (the centre of an avatar) can use, or nil. The closest one wins. The server passes
-- `asServer`: its reach is a little wider, because it sees every avatar slightly later than its owner does.
function Terminals.at(position: Vector3, asServer: boolean?): string?
	local best: string?, bestDistance = nil, if asServer then INTERACTION.ServerRange else INTERACTION.Range
	local heightRange = if asServer then INTERACTION.ServerHeightRange else INTERACTION.HeightRange
	for id, part in list() do
		if DeliveryConfig.Terminals[id] then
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
