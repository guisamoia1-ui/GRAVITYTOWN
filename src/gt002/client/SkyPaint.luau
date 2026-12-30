--!strict
--!native
--!optimize 2
-- SkyPaint: the sky of Uptown, painted by this client: a blue that is not cyan, a cream horizon, banks of cumulus far away and
-- brushed cirrus above them (GT-B02-WORLD-04 A, HUD-03 A). It also decides the colour of every reflection and of every shadow,
-- because the engine lights the town with it. Six pictures, made once from the direction of each point, so no edge shows between them.
-- Downtown keeps the engine's own dusk: the painted sky goes when its light takes over (LookControl).

local AssetService = game:GetService("AssetService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local LookControl = require(script.Parent.LookControl)
local UptownArt = require(script.Parent.UptownArt)

local SIDE_SIZE, UP_SIZE, BELOW_SIZE = 320, 256, 32
local AWAY_DUSK = 0.45 -- how much of Downtown's light sends the painted sky away
local CHECK_SECONDS = 0.5

-- By the sine of the height over the horizon.
local STOPS = {
	{ at = -1, color = Color3.fromRGB(206, 204, 198) },
	{ at = -0.08, color = Color3.fromRGB(226, 218, 203) },
	{ at = 0, color = Color3.fromRGB(240, 226, 202) },
	{ at = 0.09, color = Color3.fromRGB(222, 221, 211) },
	{ at = 0.24, color = Color3.fromRGB(170, 197, 212) },
	{ at = 0.52, color = Color3.fromRGB(116, 160, 197) },
	{ at = 1, color = Color3.fromRGB(78, 124, 172) },
}
local SUNLIT, SHADED, GOLD = Color3.fromRGB(255, 248, 234), Color3.fromRGB(176, 187, 204), Color3.fromRGB(255, 219, 164)

-- The direction of the middle of a face, and where its right and its lower edge lie (measured in Studio 0.751).
local FACES = {
	{ name = "SkyboxFrontContent", middle = Vector3.new(0, 0, -1), right = Vector3.xAxis, down = -Vector3.yAxis },
	{ name = "SkyboxLeftContent", middle = Vector3.new(1, 0, 0), right = Vector3.zAxis, down = -Vector3.yAxis },
	{ name = "SkyboxBackContent", middle = Vector3.new(0, 0, 1), right = -Vector3.xAxis, down = -Vector3.yAxis },
	{ name = "SkyboxRightContent", middle = Vector3.new(-1, 0, 0), right = -Vector3.zAxis, down = -Vector3.yAxis },
	{ name = "SkyboxUpContent", middle = Vector3.new(0, 1, 0), right = -Vector3.zAxis, down = -Vector3.xAxis },
	{ name = "SkyboxDownContent", middle = Vector3.new(0, -1, 0), right = -Vector3.zAxis, down = Vector3.xAxis },
}

local SkyPaint = {}

local function smooth(from: number, to: number, value: number): number
	local t = math.clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

local function layered(x: number, y: number, z: number, octaves: number): number
	local sum, weight = 0, 0.5
	for _ = 1, octaves do
		sum += math.noise(x, y, z) * weight
		x, y, z, weight = x * 2.03 + 11.7, y * 2.03 + 5.3, z * 2.03 - 7.9, weight * 0.5
	end
	return sum
end

-- The colour of the sky in this direction; `sun` points to the sun. Pure.
function SkyPaint.at(direction: Vector3, sun: Vector3): Color3
	local height = direction.Y
	local color = STOPS[#STOPS].color
	for i = 2, #STOPS do
		if height <= STOPS[i].at then
			color = STOPS[i - 1].color:Lerp(STOPS[i].color, (height - STOPS[i - 1].at) / (STOPS[i].at - STOPS[i - 1].at))
			break
		end
	end
	local toSun = math.max(0, direction:Dot(sun))
	color = color:Lerp(GOLD, 0.5 * toSun ^ 6 * (1 - 0.5 * smooth(0, 0.9, height)))
	if height < -0.02 then
		return color
	end
	-- cirrus: long strokes high up, thinner towards the zenith
	local reach = 1 / (height + 0.22)
	local wx, wz = direction.X * reach, direction.Z * reach
	local stroke = layered(wx * 0.75 + wz * 0.35, 3.1, wz * 2.4 - wx * 0.5, 4)
	color = color:Lerp(SUNLIT, 0.42 * smooth(0.06, 0.4, stroke) * smooth(0.1, 0.34, height))
	-- cumulus: banks that stand on the haze, lit from the side of the sun
	if height < 0.42 then
		local bank = layered(direction.X * 2.6, height * 5.2, direction.Z * 2.6, 5) + 0.5 * math.noise(direction.X * 1.1 + 9, 0.5, direction.Z * 1.1)
		local rise = 0.24 - 1.15 * math.abs(height - 0.1) - height * 0.35
		local body = smooth(0, 0.15, bank + rise - 0.06)
		if body > 0 then
			local toward = direction + sun * 0.05 + Vector3.new(0, 0.035, 0)
			local behind = layered(toward.X * 2.6, toward.Y * 5.2, toward.Z * 2.6, 5) + 0.5 * math.noise(toward.X * 1.1 + 9, 0.5, toward.Z * 1.1)
			local lit = smooth(-0.13, 0.15, bank - behind)
			local cloud = SHADED:Lerp(SUNLIT, lit):Lerp(GOLD, 0.35 * toSun ^ 4)
			color = color:Lerp(cloud, body * 0.92 * smooth(-0.02, 0.1, height))
		end
	end
	return color
end

local function paint(face: any, size: number, sun: Vector3): Content
	local pixels = buffer.create(size * size * 4)
	for y = 0, size - 1 do
		local down = face.middle + face.down * ((y + 0.5) / size * 2 - 1)
		for x = 0, size - 1 do
			local color = SkyPaint.at((down + face.right * ((x + 0.5) / size * 2 - 1)).Unit, sun)
			local grain = ((x * 7 + y * 13) % 16) / 16 -- a little unevenness instead of bands
			buffer.writeu32(pixels, (y * size + x) * 4, bit32.bor(
				math.min(255, math.floor(color.R * 255 + grain)),
				math.min(255, math.floor(color.G * 255 + grain)) * 0x100,
				math.min(255, math.floor(color.B * 255 + grain)) * 0x10000,
				0xFF000000
			))
		end
		UptownArt.breathe()
	end
	local image = assert(AssetService:CreateEditableImage({ Size = Vector2.one * size }), "no memory for the sky")
	image:WritePixelsBuffer(Vector2.zero, Vector2.one * size, pixels)
	local status, content = AssetService:CreateDataModelContentAsync(Content.fromObject(image))
	image:Destroy()
	assert(status == Enum.CreateContentResult.Success and content, `the engine refused the sky: {status.Name}`)
	return content
end

function SkyPaint.start()
	task.spawn(function()
		while not UptownArt.isReady() do
			task.wait(0.25)
		end
		local startedAt = os.clock()
		local sky = Instance.new("Sky")
		sky.Name = "UptownSky"
		local sun = Vector3.new(0.5, 0.42, 0.5).Unit
		if not LookControl.dusk() or LookControl.dusk() == 0 then
			sun = Lighting:GetSunDirection()
		end
		local ok, message = pcall(function()
			for _, face in FACES do
				local content = paint(face, if face.middle.Y < 0 then BELOW_SIZE elseif face.middle.Y > 0 then UP_SIZE else SIDE_SIZE, sun);
				(sky :: any)[face.name] = content
			end
		end)
		if not ok then
			warn(`[SkyPaint] the engine's own sky stays: {message}`)
			sky:Destroy()
			return
		end
		sky.SunAngularSize = 14
		sky.StarCount = 0
		if RunService:IsStudio() then
			print(string.format("[SkyPaint] painted in %.2f s", os.clock() - startedAt))
		end
		while true do
			local away = (LookControl.dusk() or 0) > AWAY_DUSK
			local parent = if away then nil else Lighting
			if sky.Parent ~= parent then
				sky.Parent = parent
			end
			task.wait(CHECK_SECONDS)
		end
	end)
end

return SkyPaint
