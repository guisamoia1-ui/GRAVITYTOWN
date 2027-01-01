--!strict
-- Mood: the light of a region, on this client and in this lab only. It lets a discovery be judged under a sky like the one
-- of its board. No asset, no change to the place: what is made here at run time dies with the session. Gravity Town keeps
-- the light of the place, so every other sky can be compared with a neutral one.

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local Mood = {}

type Air = { clock: number, bright: number, outdoor: string, ambient: string, exposure: number, density: number, haze: number, color: string, decay: string, cover: number, cloud: string }

local AIR: { [string]: Air } = {
	["Verdant Crown"] = { clock = 9.6, bright = 2.3, outdoor = "#8C9B86", ambient = "#6E7868", exposure = 0, density = 0.26, haze = 1.4, color = "#CDE0C2", decay = "#7FA685", cover = 0.55, cloud = "#F4FAF0" },
	["Azure Sanctum"] = { clock = 11.2, bright = 2.4, outdoor = "#8AA2A8", ambient = "#6F8288", exposure = 0, density = 0.22, haze = 1.0, color = "#C4EAEC", decay = "#6FB4C0", cover = 0.45, cloud = "#FFFFFF" },
	["Sunfall"] = { clock = 16.4, bright = 2.5, outdoor = "#A18F80", ambient = "#857264", exposure = 0, density = 0.28, haze = 2.0, color = "#F2D0A4", decay = "#CC9464", cover = 0.35, cloud = "#FFE6C6" },
	["Tempest Veil"] = { clock = 17.2, bright = 2.4, outdoor = "#8A84AE", ambient = "#56516C", exposure = 0.1, density = 0.40, haze = 4.0, color = "#8F86BC", decay = "#6A609A", cover = 0.86, cloud = "#8A83AE" },
	["Frostveil"] = { clock = 8.8, bright = 2.2, outdoor = "#8C9DB2", ambient = "#6C7A8C", exposure = 0, density = 0.30, haze = 1.8, color = "#DCE8F4", decay = "#9CB8D4", cover = 0.66, cloud = "#EEF4FA" },
}

local function own(class: string, parent: Instance): any
	local found = parent:FindFirstChildOfClass(class :: any)
	if not found then
		found = Instance.new(class :: any)
		found.Name = "CF_Mood"
		if class == "Clouds" then
			found.Cover, found.Density, found.Color = 0, 0, Color3.new(1, 1, 1)
		end
		found.Parent = parent
	end
	return found
end

local plain: { [Instance]: { [string]: any } } = {} -- the light of the place, kept before the first change
local now = "Gravity Town"

function Mood.set(name: string)
	if name == now then
		return
	end
	now = name
	local air = AIR[name]
	local goals: { [Instance]: { [string]: any } }
	local sky, clouds = own("Atmosphere", Lighting), own("Clouds", workspace.Terrain)
	if air then
		goals = {
			[Lighting] = { ClockTime = air.clock, Brightness = air.bright, OutdoorAmbient = Color3.fromHex(air.outdoor), Ambient = Color3.fromHex(air.ambient), ExposureCompensation = air.exposure },
			[sky] = { Density = air.density, Haze = air.haze, Color = Color3.fromHex(air.color), Decay = Color3.fromHex(air.decay) },
			[clouds] = { Cover = air.cover, Density = 0.7, Color = Color3.fromHex(air.cloud) },
		}
		for thing, goal in goals do
			if not plain[thing] then
				plain[thing] = {}
				for key in goal do
					plain[thing][key] = (thing :: any)[key]
				end
			end
		end
	else
		goals = plain
	end
	for thing, goal in goals do
		TweenService:Create(thing, TweenInfo.new(0.8), goal):Play()
	end
end

return Mood
