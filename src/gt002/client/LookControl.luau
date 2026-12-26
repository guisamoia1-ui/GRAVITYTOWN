--!strict
-- LookControl: applies the level of Quality to the drawn town. Three things follow it: goods on shelves and stalls,
-- which are only shown from near; the shadows of the buildings; and how many lamps light their surroundings. Where no
-- shadow is drawn the sun is turned down, or every room of the town would be as bright as the street.
-- Colliders, rings, signs, boards, nets and terminals are never touched, so the game is the same at every level.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Quality = require(script.Parent.Quality)
local UptownArt = require(script.Parent.UptownArt)

local CHECK_SECONDS = 0.25
local HYSTERESIS_STUDS = 8 -- what is shown stays a little longer, so nothing flickers at the limit
local FLAT_CHECKS = 6 -- checks in a row without a shadow before the light follows
local FLAT_SUN, FLAT_EXPOSURE = 1.8, -0.7 -- the engine draws no shadows at its lower graphics levels
local OPEN_SUN = 2.4 -- the engine draws shadows, but LOW keeps the buildings out of them

type Near = { part: BasePart, low: Vector3, high: Vector3, shown: boolean }

local LookControl = {}

local near: { Near } = {}
local casters: { [BasePart]: boolean } = {}
local lamps: { PointLight } = {}
local flatChecks = 0
local flat = false
local fullSun, fullExposure = Lighting.Brightness, Lighting.ExposureCompensation

-- Distance from a point to a box, 0 inside. Pure.
function LookControl.distance(point: Vector3, low: Vector3, high: Vector3): number
	return (point - point:Max(low):Min(high)).Magnitude
end

-- Which of these distances are among the `count` smallest. Pure.
function LookControl.nearest(distances: { number }, count: number): { boolean }
	local order = table.create(#distances)
	for i in distances do
		order[i] = i
	end
	table.sort(order, function(a, b)
		return distances[a] < distances[b] or (distances[a] == distances[b] and a < b)
	end)
	local chosen = table.create(#distances, false)
	for rank = 1, math.min(count, #order) do
		chosen[order[rank]] = true
	end
	return chosen
end

local function update(eye: Vector3)
	local look = Quality.getLook()
	for i = #near, 1, -1 do
		local entry = near[i]
		if entry.part.Parent == nil then -- its ward is not drawn any more
			near[i] = near[#near]
			near[#near] = nil
			continue
		end
		local limit = look.detail + (if entry.shown then HYSTERESIS_STUDS else 0)
		local shown = LookControl.distance(eye, entry.low, entry.high) < limit
		if shown ~= entry.shown then
			entry.shown = shown
			entry.part.LocalTransparencyModifier = if shown then 0 else 1
		end
	end
	local distances = table.create(#lamps)
	for i, lamp in lamps do
		distances[i] = ((lamp.Parent :: BasePart).Position - eye).Magnitude
	end
	for i, lit in LookControl.nearest(distances, look.lights) do
		if lamps[i].Enabled ~= lit then
			lamps[i].Enabled = lit
		end
	end
end

local function applyLight()
	local sun = if flat then FLAT_SUN elseif Quality.getLook().shadows then fullSun else OPEN_SUN
	Lighting.Brightness = sun
	Lighting.ExposureCompensation = if flat then FLAT_EXPOSURE else fullExposure
end

-- The avatar always casts a shadow, so no shadow triangle at all means that the engine draws none on this device.
local function watchShadows()
	local ok, triangles = pcall(function(): number
		return (Stats :: any).ShadowsTriangleCount
	end)
	if not ok then
		return
	end
	flatChecks = if (triangles == 0) ~= flat then flatChecks + 1 else 0
	if flatChecks >= FLAT_CHECKS then
		flatChecks = 0
		flat = not flat
		applyLight()
	end
end

local function applyShadows()
	local shadows = Quality.getLook().shadows
	for part in casters do
		if part.Parent then
			part.CastShadow = shadows
		else
			casters[part] = nil
		end
	end
	applyLight()
end

function LookControl.start()
	UptownArt.onDrawn(function(part, group)
		if group.near then
			local half = part.Size / 2
			table.insert(near, { part = part, low = part.Position - half, high = part.Position + half, shown = true })
		elseif part.CastShadow and part.Anchored then
			casters[part] = true
			part.CastShadow = Quality.getLook().shadows
		end
	end)
	local function addLamp(light: Instance)
		if light:IsA("PointLight") then
			light.Enabled = false
			table.insert(lamps, light)
		end
	end
	for _, name in { "GT002Art", "UptownWards" } do
		local town = workspace:WaitForChild(name)
		town.DescendantAdded:Connect(addLamp) -- it may still be arriving
		for _, light in town:GetDescendants() do
			addLamp(light)
		end
	end
	Quality.onChanged(applyShadows)
	local since = CHECK_SECONDS
	RunService.PreRender:Connect(function(deltaTime)
		since += deltaTime
		local camera = workspace.CurrentCamera
		if since >= CHECK_SECONDS and camera then
			since = 0
			update(camera.CFrame.Position)
			watchShadows()
		end
	end)
end

return LookControl
