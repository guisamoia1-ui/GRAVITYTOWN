--!strict
-- Atlas: the map of this city, ready to ask: the founding block and every ward the build wrote. It also gives the
-- simulation the volumes in which a player may be (WorldRegistry), the same on the server and on every client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local CityMap = require(script.Parent.CityMap)
local HomeWard = require(script.Parent.HomeWard)
local Regions = require(script.Parent.Regions)
local WardAtlas = require(script.Parent:WaitForChild("WardAtlas")) :: any
local Wayfinder = require(script.Parent.Wayfinder)

local Atlas = {}

local function homeChart(): Wayfinder.Chart
	local bounds = GravityConfig.Bounds
	local chart: Wayfinder.Chart = {
		limits = {
			{
				cframe = CFrame.new(0, (bounds.MinY + bounds.MaxY) / 2, 0),
				size = Vector3.new(bounds.HalfX * 2, bounds.MaxY - bounds.MinY, bounds.HalfZ * 2),
			},
		},
		gates = {},
		shortcuts = HomeWard.shortcuts,
		nodes = {},
		edges = {},
		phases = {},
	}
	local indexes, names = {}, {}
	for name in HomeWard.places do
		table.insert(names, name)
	end
	table.sort(names)
	for index, name in names do
		indexes[name] = index
		table.insert(chart.nodes, HomeWard.places[name])
	end
	for _, way in HomeWard.ways do
		table.insert(chart.edges, indexes[way[1]])
		table.insert(chart.edges, indexes[way[2]])
		table.insert(chart.phases :: { string }, way[3] or "")
	end
	return chart
end

local charts: { [string]: Wayfinder.Chart } = table.clone(WardAtlas)
charts[HomeWard.id] = homeChart()

Atlas.map = Wayfinder.new(charts)

function Atlas.wardAt(point: Vector3): string?
	return Wayfinder.wardAt(Atlas.map, point)
end

-- How far a point is from the space of a ward, 0 inside. Pure.
function Atlas.distanceTo(wardId: string, point: Vector3): number
	local best = math.huge
	for _, volume in charts[wardId].limits do
		local at, half = volume.cframe:PointToObjectSpace(point), volume.size / 2
		best = math.min(best, (at - at:Max(-half):Min(half)).Magnitude)
	end
	return best
end

-- Call it on both sides before anybody plays. The space of a ward belongs to its side of the city: for a courier of the other
-- one it is outside the world, as the open air is. The neutral ground is inside for everybody.
function Atlas.applyLimits()
	local volumes = {}
	for ward, chart in charts do
		local region = CityMap.regionOf(ward)
		for _, volume in chart.limits do
			table.insert(volumes, { cframe = volume.cframe, size = volume.size, side = if region ~= Regions.NEUTRAL then region else nil })
		end
	end
	local homes = {}
	for side, region in Regions.List do
		homes[side] = region.checkpoint
	end
	WorldRegistry.setLimits(volumes, homes)
end

return Atlas
