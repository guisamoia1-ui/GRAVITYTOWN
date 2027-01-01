--!strict
-- Breeze: the wind in the leaves of this player's city (GT-M03-S06.1C, board S061-V06). One scheduler for everything that
-- grows: a tree keeps its trunk where it is and its two halves of leaves lean around the fork, each in a time of its own; tall
-- grass and flowers lean around their root. The gusts travel over the island with the wind of the place (Workspace.GlobalWind,
-- which also moves the grass of the terrain and the clouds) and are stronger high up. Only looks: nothing here collides, and
-- nothing far away, hidden or drawn in its simple shape is moved.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Quality = require(script.Parent.Quality)

export type Sway = {
	parts: { BasePart }, -- what moves
	rests: { CFrame }, -- where it belongs, seen from the pivot
	pivot: CFrame,
	lean: number, -- radians in a strong gust
	pace: number,
	phase: number,
	far: number?, -- studs from the eye, at the last look
}

local REACH = { LOW = 0, BALANCED = 62, HIGH = 105 } -- studs
local GATHER_SECONDS = 0.4
local MOST = 170 -- parts in one frame: the nearest ones
local GUST_STUDS, GUST_SPEED = 84, 15
local CALM_Y, WILD_Y = 130, 400
local KINDS: { { name: string, pivot: number, lean: number, pace: number } } = {
	{ name = "^WildGrass", pivot = 0, lean = 0.12, pace = 1.9 },
	{ name = "^WildFlowers", pivot = 0, lean = 0.1, pace = 1.7 },
	{ name = "Cypress", pivot = 0.08, lean = 0.022, pace = 0.9 },
	{ name = "Clipped", pivot = 0.4, lean = 0.012, pace = 1.2 },
	{ name = "^Tree", pivot = 0.36, lean = 0.036, pace = 1.05 },
	{ name = "^Wild[OLDR]", pivot = 0.36, lean = 0.04, pace = 1.1 },
}
local LEAVES = { Boughs = true, BoughsB = true }

local Breeze = {}

local now: { Sway } = {}

-- How strong the wind blows at a place at a moment, 0 to about 1.5. Pure.
function Breeze.strength(time: number, x: number, y: number, z: number, way: Vector3): number
	local along = (x * way.X + z * way.Z) / GUST_STUDS
	local front = time * GUST_SPEED / GUST_STUDS * 2 - along * 2
	local gust = 0.5 + 0.5 * math.noise(front, (x * way.Z - z * way.X) / 120, time * 0.05) * 1.7
	local height = math.clamp((y - CALM_Y) / (WILD_Y - CALM_Y), 0, 1)
	return math.clamp(0.24 + gust * 0.76, 0, 1.1) * (0.72 + 0.56 * height)
end

-- How far something leans along the wind and across it at that moment (radians). Pure.
function Breeze.lean(sway: Sway, time: number, strength: number, half: number): (number, number)
	local t = time * sway.pace * 2 + sway.phase + half * 1.9
	local along = strength * (0.42 + 0.36 * math.sin(t) + 0.16 * math.sin(t * 2.37 + 1.3))
	local across = strength * (0.3 * math.sin(t * 0.83 + 2.1 + half) + 0.1 * math.sin(t * 3.1))
	return sway.lean * along, sway.lean * across
end

-- The moving part of a plant that has just been put down, or nil if it has none.
function Breeze.of(name: string, parts: { BasePart }, frame: CFrame, size: Vector3): Sway?
	for _, kind in KINDS do
		if string.find(name, kind.name) then
			local moving, top = {}, 0
			for _, part in parts do
				if LEAVES[part.Name] then
					table.insert(moving, part)
					top = math.max(top, frame:PointToObjectSpace(part.Position).Y + part.Size.Y / 2)
				end
			end
			if #moving == 0 then
				return nil
			end
			local pivot = CFrame.new(frame.Position + frame.UpVector * top * kind.pivot)
			local rests = {}
			for i, part in moving do
				rests[i] = pivot:ToObjectSpace(part.CFrame)
			end
			local at = frame.Position
			return { parts = moving, rests = rests, pivot = pivot, lean = kind.lean / math.max(0.8, math.sqrt(size.Y)), pace = kind.pace, phase = (at.X * 0.37 + at.Z * 0.73) % 6.283 }
		end
	end
	return nil
end

-- `gather` names what stands within so many studs of the eye and is drawn now.
function Breeze.start(gather: (Vector3, number) -> { Sway })
	local since, turn = GATHER_SECONDS, 0
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		local reach = REACH[Quality.getLevel()]
		if camera == nil or reach == 0 or GuiService.ReducedMotionEnabled then
			return
		end
		local eye = camera.CFrame.Position
		since += deltaTime
		if since >= GATHER_SECONDS then
			since = 0
			now = gather(eye, reach)
			table.sort(now, function(a, b)
				return (a.far or 0) < (b.far or 0)
			end)
		end
		local wind = workspace.GlobalWind
		local way = if wind.Magnitude > 0.1 then wind.Unit else Vector3.xAxis
		local axis, cross = Vector3.yAxis:Cross(way), way
		local time = os.clock()
		turn = 1 - turn
		table.clear(parts)
		table.clear(frames)
		for i, sway in now do
			local near = (sway.far or 0) < reach * 0.4
			if near or i % 2 == turn then -- farther away every other frame is enough
				local at = sway.pivot.Position
				local strength = Breeze.strength(time, at.X, at.Y, at.Z, way)
				for k, part in sway.parts do
					local along, aside = Breeze.lean(sway, time, strength, k)
					table.insert(parts, part)
					table.insert(frames, sway.pivot * CFrame.fromAxisAngle(axis, along) * CFrame.fromAxisAngle(cross, aside) * sway.rests[k])
				end
				if #parts >= MOST then
					break
				end
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

-- For tests and measurements.
function Breeze.count(): number
	return #now
end

return Breeze
