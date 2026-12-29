--!strict
-- Spots: named places of the work in the field, from the plans of the wards (`spot`). Found by tag and by the "Id"
-- attribute, like the terminals. The point is on the floor.

local CollectionService = game:GetService("CollectionService")

local FieldConfig = require(script.Parent.FieldConfig)

local Spots = {}

local parts: { [string]: BasePart }? = nil

local function forget()
	parts = nil
end
CollectionService:GetInstanceAddedSignal(FieldConfig.SPOT_TAG):Connect(forget)
CollectionService:GetInstanceRemovedSignal(FieldConfig.SPOT_TAG):Connect(forget)

function Spots.get(id: string): Vector3?
	local known = parts
	if known == nil then
		known = {}
		for _, part in CollectionService:GetTagged(FieldConfig.SPOT_TAG) do
			local name = part:GetAttribute("Id")
			if part:IsA("BasePart") and type(name) == "string" and part:IsDescendantOf(workspace) then
				(known :: any)[name] = part
			end
		end
		parts = known
	end
	local part = (known :: any)[id]
	return if part then part.Position else nil
end

-- Is an avatar with its centre at `position` at this place? Along the floor, and on the same floor.
function Spots.isAt(position: Vector3, point: Vector3?, studs: number): boolean
	if point == nil then
		return false
	end
	local offset = position - point
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= studs and offset.Y > -3 and offset.Y < 9
end

function Spots.within(box: { min: Vector3, max: Vector3 }, position: Vector3): boolean
	return position:Max(box.min) == position and position:Min(box.max) == position
end

return Spots
