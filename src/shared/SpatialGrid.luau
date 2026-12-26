--!strict
-- SpatialGrid: finds the few boxes near a point without looking at all of them. Pure.
-- The city is divided into square columns; every box is listed in each column it touches. Lists keep the order in which
-- the boxes were given, so both sides of the network see the same order.

export type Grid<T> = { [number]: { T } }

local CELL = 48
local ROW = 65536 -- columns from west to east before the next row; far more than a place can have

local EMPTY = {}

local SpatialGrid = {}

local function key(column: number, row: number): number
	return row * ROW + column
end

-- `extent` gives the middle of an entry and half its size on the world's axes.
function SpatialGrid.build<T>(entries: { T }, extent: (T) -> (Vector3, Vector3)): Grid<T>
	local grid: Grid<T> = {}
	for _, entry in entries do
		local centre, half = extent(entry)
		local low, high = centre - half, centre + half
		for row = low.Z // CELL, high.Z // CELL do
			for column = low.X // CELL, high.X // CELL do
				local list = grid[key(column, row)]
				if list == nil then
					list = {}
					grid[key(column, row)] = list
				end
				table.insert(list, entry)
			end
		end
	end
	return grid
end

-- Everything that may contain `point`. Never change the list.
function SpatialGrid.at<T>(grid: Grid<T>, point: Vector3): { T }
	return grid[key(point.X // CELL, point.Z // CELL)] or EMPTY :: any
end

-- Half the size, on the world's axes, of a box that may be turned.
function SpatialGrid.halfOf(cframe: CFrame, size: Vector3): Vector3
	local half = size / 2
	local x, y, z = cframe.XVector * half.X, cframe.YVector * half.Y, cframe.ZVector * half.Z
	return x:Abs() + y:Abs() + z:Abs()
end

return SpatialGrid
