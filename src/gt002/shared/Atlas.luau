--!strict
-- Atlas: the map of this city, ready to ask: every ward the build wrote. It also gives the
-- simulation the volumes in which a player may be (WorldRegistry), the same on the server and on every client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local CityMap = require(script.Parent.CityMap)
local FieldConfig = require(script.Parent.FieldConfig)
local Realm = require(script.Parent.Realm)
local Regions = require(script.Parent.Regions)
local WardAtlas = require(script.Parent:WaitForChild("WardAtlas")) :: any
local Wayfinder = require(script.Parent.Wayfinder)

local SHAFT_HEAD = 12 -- studs above the upper dock of the freight lift that are still its shaft
local lift = FieldConfig.Lift

local Atlas = {}

local charts: { [string]: Wayfinder.Chart } = table.clone(WardAtlas)

-- The shaft of the freight lift belongs to the ward at its foot, all the way up. Past the middle the door that a rider will
-- leave by is the upper one, so there the space is also of the ward behind that door: the way on is asked for from its
-- streets, and not from a stair a hundred studs further down.
local function openShaft()
	local middle, top = (lift.Low.Y + lift.High.Y) / 2, lift.High.Y + SHAFT_HEAD
	for _, chart in table.clone(charts) do
		for _, gate in chart.gates do
			local upper = charts[gate.from]
			if gate.id == lift.Id and gate.a.Y > gate.b.Y and upper then
				local limits = table.clone(upper.limits)
				table.insert(limits, {
					cframe = CFrame.new(lift.High.X, (middle + top) / 2, lift.High.Z),
					size = Vector3.new(2 * lift.Half, top - middle, 2 * lift.Half),
				})
				local opened = table.clone(upper)
				opened.limits = limits
				charts[gate.from] = opened
				return
			end
		end
	end
end
if Realm.Divide then
	openShaft()
end

Atlas.map = Wayfinder.new(charts, if not Realm.Divide then {} else {
	{
		volume = {
			cframe = CFrame.new((lift.Low + lift.High) / 2 + Vector3.new(0, SHAFT_HEAD / 2, 0)),
			size = Vector3.new(2 * lift.Half, lift.High.Y - lift.Low.Y + SHAFT_HEAD, 2 * lift.Half),
		},
		low = lift.Low,
		high = lift.High,
	},
})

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
	local lines = script.Parent:FindFirstChild("SkyLines") -- of the build (isle.json); a place without an island has none
	WorldRegistry.setLines(if lines and lines:IsA("ModuleScript") then (require :: any)(lines) else nil)
end

return Atlas
