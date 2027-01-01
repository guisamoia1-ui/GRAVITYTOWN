--!strict
-- LookControl: applies the level of Quality to the drawn town. Three things follow it: goods on shelves and stalls,
-- which are only shown from near; the shadows of the buildings; and how many lamps light their surroundings. Where no
-- shadow is drawn the sun is turned down, or every room of the town would be as bright as the street.
-- And one thing holds at every level: of the wards one is not in, only what makes the city is drawn from afar, which is
-- walls, roofs, lit windows and landmarks. With every ward open that is what keeps a view from the rooftops affordable.
-- Colliders, rings, signs, boards, nets and terminals are never touched, so the game is the same at every level.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Atlas = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Atlas"))
local CityMap = require(ReplicatedStorage.GravityTown:WaitForChild("CityMap"))
local Regions = require(ReplicatedStorage.GravityTown:WaitForChild("Regions"))
local HomeWard = require(ReplicatedStorage.GravityTown:WaitForChild("HomeWard"))
local Quality = require(script.Parent.Quality)
local Side = require(script.Parent.Side)
local UptownArt = require(script.Parent.UptownArt)

local CHECK_SECONDS = 0.25
local HYSTERESIS_STUDS = 8 -- what is shown stays a little longer, so nothing flickers at the limit
local FLAT_CHECKS = 6 -- checks in a row without a shadow before the light follows
local FLAT_SUN, FLAT_EXPOSURE = 0.56, -0.7 -- the engine draws no shadows at its lower graphics levels
local OPEN_SUN = 0.75 -- the engine draws shadows, but LOW keeps the buildings out of them (both: parts of the full sun)
-- The two halves of the city have two lights. On the neutral ground between them the one becomes the other with the depth.
-- Downtown lies in a chasm: little sky, mist the colour of slate and soot, and lamps that do the work of the sun (REF-002 A).
local BELOW: { [string]: { [string]: any } } = {
	Lighting = {
		Ambient = Color3.new(0.36, 0.31, 0.3),
		OutdoorAmbient = Color3.new(0.5, 0.45, 0.46),
		Brightness = 1.7,
		ColorShift_Top = Color3.new(0.12, 0.06, 0.02),
		ClockTime = 17.75,
		ExposureCompensation = 0.3,
	},
	Atmosphere = { Color = Color3.new(0.55, 0.45, 0.39), Decay = Color3.new(0.35, 0.24, 0.2), Density = 0.36, Haze = 2.2, Glare = 0.2, Offset = 0 },
}

local DUSK_TOP, DUSK_BOTTOM = -60, -290 -- the light of Uptown down to the first, that of Downtown from the second
local DUSK_PACE = 0.35 -- of the whole way, in a second

type Near = { part: BasePart, low: Vector3, high: Vector3, shown: boolean }
type Fitting = { part: BasePart, ward: string?, shown: boolean }

local LookControl = {}

-- Small things and the fittings of the houses are drawn up to this many studs, and less far when they stand in another ward
-- than the avatar.
LookControl.ABROAD_STUDS = 100
LookControl.AWAY = "Away" -- on a part that another shape of the same thing stands in for just now (WardArt)
local OWN_STUDS = 140
local FITTINGS = { Metals = true, Bronzes = true, Boughs = true, BoughsB = true, FarBoughs = true, Shade = true, Foliage = true, Paint = true, Woods = true, Glazing = true, CanvasStripeTeal = true, CanvasStripeCopper = true, LowCloths = true }
local LANDMARKS = { ClockTower = true, Ironwork = true, SquareNet = true, Airship = true }
local TRINKET_STUDS = 14 -- the longest side of a small thing

local near: { Near } = {}
local fittings: { Fitting } = {}
local here: string? = nil
local casters: { [BasePart]: boolean } = {}
local lamps: { PointLight } = {}
local flatChecks = 0
local flat = false
local fullSun, fullExposure = Lighting.Brightness, Lighting.ExposureCompensation
local above: { [string]: { [string]: any } } = {} -- what the place itself says, for the same properties
local dusk: number? = nil -- how much of BELOW is applied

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

-- The ward that a drawn piece belongs to.
local function wardOf(part: BasePart): string?
	if part:IsDescendantOf(workspace.GT002Art) then
		return HomeWard.id
	end
	local folder = part.Parent
	return if folder and folder.Parent and folder.Parent.Name == "WardDress" then folder.Name else Atlas.wardAt(part.Position)
end

local function updateFittings(eye: Vector3, avatar: Vector3)
	here = Atlas.wardAt(avatar) or here
	for i = #fittings, 1, -1 do
		local entry = fittings[i]
		local part = entry.part
		if part.Parent == nil then
			fittings[i] = fittings[#fittings]
			fittings[#fittings] = nil
			continue
		end
		local at, half = part.CFrame:PointToObjectSpace(eye), part.Size / 2
		local reach = (if entry.ward == here then OWN_STUDS else LookControl.ABROAD_STUDS) + (if entry.shown then HYSTERESIS_STUDS else 0)
		local shown = LookControl.distance(at, -half, half) < reach
		if shown ~= entry.shown then
			entry.shown = shown
			part.LocalTransparencyModifier = if shown then 0 else 1
		end
	end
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
	local sun = fullSun * (if flat then FLAT_SUN elseif Quality.getLook().shadows then 1 else OPEN_SUN)
	Lighting.Brightness = sun
	Lighting.ExposureCompensation = fullExposure + if flat then FLAT_EXPOSURE else 0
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

-- How much of Downtown's light belongs to this height on the neutral ground. Pure.
function LookControl.duskAt(height: number): number
	return math.clamp((DUSK_TOP - height) / (DUSK_TOP - DUSK_BOTTOM), 0, 1)
end

-- How much of Downtown's light is on now, or nil before the first look.
function LookControl.dusk(): number?
	return dusk
end

local function mix(a: any, b: any, t: number): any
	return if typeof(a) == "Color3" then a:Lerp(b, t) else a + (b - a) * t
end

local function applyDusk(value: number)
	dusk = value
	for name, values in BELOW do
		local thing: any = if name == "Lighting" then Lighting else Lighting:FindFirstChildOfClass("Atmosphere")
		for property, below in if thing then values else {} :: any do
			thing[property] = mix(above[name][property], below, value)
		end
	end
	fullSun = mix(above.Lighting.Brightness, BELOW.Lighting.Brightness, value)
	fullExposure = mix(above.Lighting.ExposureCompensation, BELOW.Lighting.ExposureCompensation, value)
	applyLight()
end

-- Follows the avatar, a little at a time; the first time at once.
local function updateDusk(side: string, at: Vector3, deltaTime: number)
	local ward = Atlas.wardAt(at)
	local region = if ward then CityMap.regionOf(ward) else nil
	if region == nil and dusk ~= nil then
		return -- on the way back from outside the world
	end
	local wanted = if region == Regions.NEUTRAL then LookControl.duskAt(at.Y) elseif side == "DOWNTOWN" then 1 else 0
	local now = dusk or wanted
	local value = now + math.clamp(wanted - now, -DUSK_PACE * deltaTime, DUSK_PACE * deltaTime)
	if dusk == nil or math.abs(value - now) > 1e-4 then
		applyDusk(value)
	end
end

local function applyShadows()
	local shadows = Quality.getLook().shadows
	for part in casters do
		if part.Parent or part:GetAttribute(LookControl.AWAY) then
			part.CastShadow = shadows
		else
			casters[part] = nil
		end
	end
	applyLight()
end

function LookControl.start()
	UptownArt.onDrawn(function(part, group, furniture)
		if not (group.near or group.far or furniture or LANDMARKS[(part.Parent :: Instance).Name]) then
			if FITTINGS[part.Name] or math.max(part.Size.X, part.Size.Y, part.Size.Z) < TRINKET_STUDS then
				table.insert(fittings, { part = part, ward = wardOf(part), shown = true })
			end
		end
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
	for name, values in BELOW do
		local thing: any = if name == "Lighting" then Lighting else Lighting:FindFirstChildOfClass("Atmosphere")
		above[name] = {}
		for property, value in values do
			above[name][property] = if thing then thing[property] else value
		end
	end
	local since = CHECK_SECONDS
	RunService.PreRender:Connect(function(deltaTime)
		since += deltaTime
		local camera = workspace.CurrentCamera
		if since >= CHECK_SECONDS and camera then
			local side = Side.world()
			if side then
				updateDusk(side, UptownArt.focus(), since)
			end
			since = 0
			update(camera.CFrame.Position)
			updateFittings(camera.CFrame.Position, UptownArt.focus())
			watchShadows()
		end
	end)
end

return LookControl
