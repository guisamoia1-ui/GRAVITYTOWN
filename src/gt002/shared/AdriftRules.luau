--!strict
-- AdriftRules: the floating cargo of the Bonded Stores (GT-M03-S06.1). Three crates with an engine for a heart have drifted off
-- their dock: two lie on plates that hang in the chasm, one behind the other, each a hook further out; the third has come to rest
-- on the ceiling over the dock, where only who falls UP can take it. They go back one at a time, on the back of whoever fetched
-- them: into the ring of the dock. Everybody has crates of their own; nothing of it pays credits.
--
-- Pure: where things are, and who stands where.

export type Crate = { at: Vector3, up: boolean }

local AdriftRules = {}

AdriftRules.VERSION = "AD-1"
AdriftRules.ID = "ADRIFT"
AdriftRules.Dock = Vector3.new(222, 163.4, -412)
AdriftRules.DOCK_STUDS = 7.3 -- the ring of light
AdriftRules.HAND_STUDS = 6
AdriftRules.LIFT = 1.9 -- of the middle of a crate over where it floats
AdriftRules.AGAIN = 300 -- seconds after the third until they drift off again
AdriftRules.NEAR = 170 -- studs around the dock in which one is reminded of the rest

-- `at`: on the floor below it, or on the ceiling it lies against.
AdriftRules.Crates = {
	{ at = Vector3.new(150, 170, -350), up = false },
	{ at = Vector3.new(132, 188, -366), up = false },
	{ at = Vector3.new(222, 183.4, -412), up = true },
} :: { Crate }

-- Where each lies once it is back.
AdriftRules.Sockets = { Vector3.new(222, 163.8, -416), Vector3.new(218.54, 163.8, -410), Vector3.new(225.46, 163.8, -410) }

local function flat(offset: Vector3): number
	return Vector3.new(offset.X, 0, offset.Z).Magnitude
end

function AdriftRules.middle(crate: Crate): Vector3
	return crate.at + Vector3.new(0, if crate.up then -AdriftRules.LIFT else AdriftRules.LIFT, 0)
end

-- The crate within reach of somebody whose root is here. That they stand is for the server to see.
function AdriftRules.crateAt(position: Vector3, done: { boolean }?): number?
	for index, crate in AdriftRules.Crates do
		local offset = position - crate.at
		local off = if crate.up then -offset.Y else offset.Y
		if off > 1 and off < 6 and flat(offset) <= AdriftRules.HAND_STUDS and not (done and done[index]) then
			return index
		end
	end
	return nil
end

-- On the floor of the dock, within its ring: not on the ceiling over it.
function AdriftRules.isDocked(position: Vector3): boolean
	local offset = position - AdriftRules.Dock
	return offset.Y > 1 and offset.Y < 6 and flat(offset) <= AdriftRules.DOCK_STUDS
end

function AdriftRules.count(done: { boolean }?): number
	local count = 0
	for index in AdriftRules.Crates do
		count += if done and done[index] then 1 else 0
	end
	return count
end

return AdriftRules
