--!strict
-- CloudSea: the clouds that Gravity Town floats among (boards 01 MASTER and 02 VIEWS): banks around and under the rim of the island,
-- where the waterfalls end, great cumulus far around it, and a few small ones that drift. The sky behind them is SkyPaint's.
--
-- Each one is a card with the picture of a cloud (tools/blender/sky.py, clouds.bin), cut close to its outline. A card stays upright
-- in the world and turns about its own axis to the camera, slowly, so it holds when the camera is upside down; those that are
-- seen from straight above lie flat and never turn. All pictures share one texture and every picture has one mesh, so the engine
-- can draw equal ones together. Nobody can touch a cloud, it casts no shadow, and it melts away before the camera is in it.
-- The same places on every client, drawn on this one only.

local AssetService = game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local MeshFiller = require(script.Parent.MeshFiller)
local Quality = require(script.Parent.Quality)
local SkyCodec = require(script.Parent.SkyCodec)
local SkyPaint = require(script.Parent.SkyPaint)
local UptownArt = require(script.Parent.UptownArt)

local CENTRE = Vector3.new(0, 0, -480) -- of the island: a crescent that is open to the north
local SUN_AZIMUTH = 214.1 -- degrees from north (-z) over east: as in the pictures
local GONE_BELOW = -400 -- studs: whoever goes down into the chasm has rock around them, not clouds
local TINT = Color3.fromRGB(222, 224, 228) -- the light of the pictures is in them already: the sun of the engine comes on top
local CLEAR = 0.02 -- how much one sees through a card: more than 0, or the engine cuts the soft edge hard
local FADE_FROM, FADE_TO = 150, 25 -- studs from the camera: there it begins to melt, and here it is gone
local EDGE_FROM, EDGE_TO = 0.18, 0.06 -- the same for one that lies flat, by how steeply the camera looks at it (a sine)
local CARDS_AT_ONCE = 8 -- that are looked after in a frame
local TURN_PACE = 0.9 -- radians in a second
local STILL_STUDS = 60 -- a card does not turn after a camera that passes right over it
local SWAY_SECONDS = 540 -- there and back
local BOW = 0.07 -- how far a card bends away at its sides, in parts of its width
local MESH_WIDE = 100
local RANK = { LOW = 1, BALANCED = 2, HIGH = 3 }
local CHECK_SECONDS = 0.5

export type Card = { cell: { number }, top: { number }, low: { number } }
export type Place = {
	picture: string, -- a picture of the atlas; against the light its dusk one takes over (CloudSea.sideOf)
	azimuth: number, -- degrees from north over east, seen from the centre of the island
	reach: number, -- studs from there
	y: number, -- of the middle of the card
	wide: number, -- studs
	level: number, -- drawn from this quality on: 1 LOW, 2 BALANCED, 3 HIGH
	sway: number?, -- degrees that it drifts to each side
	turn: number?, -- degrees, for those that lie flat
}
type Cloud = { part: MeshPart, place: Place, flat: boolean, back: boolean, yaw: number, clear: number, phase: number, last: number }

local CloudSea = {}

CloudSea.Layers = {
	-- Low outside the rim, 150 to 450 studs under the streets: none of these is higher than y = 0.
	{
		{ picture = "bank", azimuth = 3, reach = 680, y = -125, wide = 620, level = 1 }, -- in the mouth of the bay
		{ picture = "bank", azimuth = 27, reach = 800, y = -160, wide = 540, level = 2 },
		{ picture = "bank", azimuth = 48, reach = 780, y = -120, wide = 620, level = 1 }, -- a waterfall ends here
		{ picture = "bank", azimuth = 82, reach = 715, y = -105, wide = 600, level = 2 },
		{ picture = "bank", azimuth = 110, reach = 750, y = -150, wide = 560, level = 1 },
		{ picture = "bank", azimuth = 141, reach = 680, y = -125, wide = 540, level = 2 },
		{ picture = "bank", azimuth = 177, reach = 700, y = -130, wide = 600, level = 1 },
		{ picture = "bank", azimuth = 217, reach = 640, y = -165, wide = 520, level = 3 },
		{ picture = "bank", azimuth = 240, reach = 715, y = -120, wide = 580, level = 2 },
		{ picture = "bank", azimuth = 266, reach = 785, y = -125, wide = 600, level = 1 }, -- and here
		{ picture = "bank", azimuth = 298, reach = 790, y = -105, wide = 600, level = 2 },
		{ picture = "bank", azimuth = 331, reach = 755, y = -145, wide = 580, level = 1 },
	} :: { Place },
	-- Flat under and around the island: what one sees from its edge straight down, in the bay under the Orbital Heart, and through
	-- the open floor of the Institute.
	{
		{ picture = "field", azimuth = 0, reach = 175, y = -235, wide = 720, level = 1, turn = -12 },
		{ picture = "field", azimuth = 80, reach = 450, y = -215, wide = 640, level = 1, turn = 12 },
		{ picture = "field", azimuth = 33, reach = 860, y = -245, wide = 780, level = 1, turn = -20 },
		{ picture = "field", azimuth = 120, reach = 760, y = -230, wide = 800, level = 1, turn = 8 },
		{ picture = "field", azimuth = 172, reach = 740, y = -255, wide = 860, level = 1, turn = -10 },
		{ picture = "field", azimuth = 221, reach = 720, y = -225, wide = 760, level = 2, turn = 24 },
		{ picture = "field", azimuth = 270, reach = 860, y = -250, wide = 820, level = 1, turn = -16 },
		{ picture = "field", azimuth = 319, reach = 830, y = -220, wide = 780, level = 2, turn = 18 },
		{ picture = "field", azimuth = 5, reach = 1380, y = -330, wide = 1150, level = 2, turn = 6 },
		{ picture = "field", azimuth = 82, reach = 1420, y = -345, wide = 1200, level = 3, turn = -14 },
		{ picture = "field", azimuth = 196, reach = 1400, y = -340, wide = 1200, level = 2, turn = 15 },
		{ picture = "field", azimuth = 295, reach = 1420, y = -335, wide = 1150, level = 3, turn = -8 },
	} :: { Place },
	-- Great ones far away, in groups with open sky between them. The two that rule the painted sky (310 and 98) stay free.
	{
		{ picture = "greatA", azimuth = 342, reach = 1780, y = 40, wide = 900, level = 1, sway = 2 },
		{ picture = "greatB", azimuth = 330, reach = 2150, y = 50, wide = 1080, level = 2, sway = 2 },
		{ picture = "greatB", azimuth = 14, reach = 1450, y = -80, wide = 560, level = 2, sway = 3 },
		{ picture = "greatB", azimuth = 40, reach = 1980, y = 60, wide = 920, level = 1, sway = 2 },
		{ picture = "greatA", azimuth = 64, reach = 1540, y = -70, wide = 520, level = 3, sway = 3 },
		{ picture = "greatA", azimuth = 126, reach = 1780, y = 40, wide = 900, level = 1, sway = 2 },
		{ picture = "greatB", azimuth = 141, reach = 2150, y = 60, wide = 1080, level = 2, sway = 2 },
		{ picture = "greatA", azimuth = 168, reach = 1600, y = -70, wide = 560, level = 3, sway = 3 },
		{ picture = "greatA", azimuth = 192, reach = 2000, y = 50, wide = 940, level = 1, sway = 2 },
		{ picture = "greatB", azimuth = 223, reach = 1780, y = 0, wide = 720, level = 2, sway = 2 },
		{ picture = "greatA", azimuth = 249, reach = 2150, y = 60, wide = 1050, level = 1, sway = 2 },
		{ picture = "greatA", azimuth = 284, reach = 1880, y = 10, wide = 760, level = 3, sway = 2 },
	} :: { Place },
	-- Small ones in the free air outside the rim, that drift.
	{
		{ picture = "puff", azimuth = 22, reach = 960, y = 30, wide = 190, level = 2, sway = 13 },
		{ picture = "puff", azimuth = 74, reach = 980, y = 150, wide = 160, level = 3, sway = 12 },
		{ picture = "puff", azimuth = 134, reach = 940, y = 60, wide = 210, level = 2, sway = 13 },
		{ picture = "puff", azimuth = 203, reach = 900, y = 200, wide = 150, level = 3, sway = 15 },
		{ picture = "puff", azimuth = 258, reach = 1040, y = 90, wide = 220, level = 2, sway = 12 },
		{ picture = "puff", azimuth = 316, reach = 980, y = 240, wide = 170, level = 3, sway = 14 },
	} :: { Place },
}

-- Which picture a cloud at this azimuth shows, and whether its back: all pictures have the sun on their left. Pure.
function CloudSea.sideOf(picture: string, azimuth: number): (string, boolean)
	if picture == "field" then
		return picture, false
	end
	local right = (SUN_AZIMUTH - azimuth + 180) % 360 - 180 -- where the sun stands for somebody who looks at it, degrees to the right
	local name = picture
	if math.abs(right) < 85 then -- against the light
		name = if string.sub(picture, 1, 5) == "great" then "greatDusk" else `{picture}Dusk`
	end
	return name, right > 0
end

-- The mesh of a picture: its outline in columns, MESH_WIDE for the whole cell, around its own middle and seen from both sides. The
-- normals point up in the world, for one that stands and for one that lies, so the light on a card stays when it turns. Pure.
function CloudSea.meshOf(card: Card, side: number, flat: boolean)
	local x0, y0, wide, high = card.cell[1], card.cell[2], card.cell[3], card.cell[4]
	local columns = #card.top - 1
	local positions, normals, uvs, triangles = {} :: { Vector3 }, {} :: { Vector3 }, {} :: { Vector2 }, {} :: { { number } }
	local normal = if flat then Vector3.zAxis else Vector3.yAxis
	local lowest, highest = Vector3.one * math.huge, Vector3.one * -math.huge
	for j = 0, columns do
		local u = j / columns
		local z = -BOW * MESH_WIDE * (2 * u - 1) ^ 2
		for _, v in { card.top[j + 1], card.low[j + 1] } do
			local position = Vector3.new((u - 0.5) * MESH_WIDE, (0.5 - v) * MESH_WIDE * high / wide, z)
			lowest, highest = lowest:Min(position), highest:Max(position)
			table.insert(positions, position)
			table.insert(normals, normal)
			table.insert(uvs, Vector2.new((x0 + u * wide) / side, (y0 + v * high) / side))
		end
	end
	local middle = (lowest + highest) / 2
	for i, position in positions do
		positions[i] = position - middle
	end
	for j = 1, columns do
		local a = j * 2 - 1 -- upper left; then lower left, upper right, lower right
		table.insert(triangles, { a, a + 1, a + 3 })
		table.insert(triangles, { a, a + 3, a + 2 })
		table.insert(triangles, { a, a + 3, a + 1 })
		table.insert(triangles, { a, a + 2, a + 3 })
	end
	return { positions = positions, normals = normals, uvs = uvs, triangles = triangles }
end

local function buildPart(name: string, card: Card, side: number, texture: Content): MeshPart
	local content = SkyCodec.keep(function()
		return AssetService:CreateEditableMesh()
	end, function(mesh)
		MeshFiller.fill(mesh, CloudSea.meshOf(card, side, name == "field"), SkyCodec.breathe)
	end)
	local part = AssetService:CreateMeshPartAsync(content, {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise,
	})
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Massless = true
	part.Material = Enum.Material.SmoothPlastic
	part.Color = TINT
	part.Transparency = CLEAR
	part.TextureContent = texture
	return part
end

-- Where a cloud is now.
local function positionOf(cloud: Cloud, now: number): Vector3
	local place = cloud.place
	local azimuth = place.azimuth
	if place.sway then
		azimuth += place.sway * math.sin(now / SWAY_SECONDS * 2 * math.pi + cloud.phase)
	end
	local a = math.rad(azimuth)
	return CENTRE + Vector3.new(math.sin(a) * place.reach, place.y, -math.cos(a) * place.reach)
end

local function frameOf(cloud: Cloud, position: Vector3): CFrame
	if cloud.flat then -- the upper edge of its picture points north, as when it was painted
		return CFrame.new(position) * CFrame.Angles(0, cloud.yaw, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
	end
	return CFrame.new(position) * CFrame.Angles(0, if cloud.back then cloud.yaw + math.pi else cloud.yaw, 0)
end

-- Looks after one card: where it drifts to, how it stands to the camera, how much of it is left close by.
local function tend(cloud: Cloud, eye: Vector3, now: number)
	local part = cloud.part
	local position = positionOf(cloud, now)
	local away = eye - position
	if not cloud.flat and Vector3.new(away.X, 0, away.Z).Magnitude > STILL_STUDS then
		local gap = (math.atan2(away.X, away.Z) - cloud.yaw + math.pi) % (2 * math.pi) - math.pi
		local most = if cloud.last < 0 then math.pi else TURN_PACE * math.max(0, now - cloud.last)
		cloud.yaw += math.clamp(gap, -most, most)
	end
	cloud.last = now
	local frame = frameOf(cloud, position)
	part.CFrame = frame
	local size = part.Size / 2
	local left = 1
	if away.Magnitude < size.Magnitude + FADE_FROM then
		local seen = frame:PointToObjectSpace(eye)
		local distance = (seen - seen:Max(-size):Min(size)).Magnitude
		left = math.clamp((distance - FADE_TO) / (FADE_FROM - FADE_TO), 0, 1)
	end
	if cloud.flat then
		left *= math.clamp((math.abs(away.Y) / math.max(1, away.Magnitude) - EDGE_TO) / (EDGE_FROM - EDGE_TO), 0, 1)
	end
	local clear = 1 - (1 - CLEAR) * left
	if clear ~= cloud.clear then
		cloud.clear = clear
		part.Transparency = clear
	end
end

local function build(): { Cloud }
	local data = assert(UptownArt.sky("clouds", SkyCodec.breathe), "this build has no clouds")
	local picture = SkyCodec.decode(SkyCodec.unpack(data), SkyCodec.breathe)
	local notes = HttpService:JSONDecode(picture.notes :: string)
	local texture = SkyCodec.picture(picture.pixels, picture.width, picture.height)
	local patterns: { [string]: MeshPart } = {}
	local clouds: { Cloud } = {}
	for _, layer in CloudSea.Layers do
		for i, place in layer do
			local name, back = CloudSea.sideOf(place.picture, place.azimuth)
			local pattern = patterns[name] or buildPart(name, notes.cards[name], notes.side, texture)
			patterns[name] = pattern
			local part = pattern:Clone()
			part.Size = pattern.Size * (place.wide / MESH_WIDE)
			table.insert(clouds, {
				part = part,
				place = place,
				flat = place.picture == "field",
				back = back,
				yaw = math.rad(place.turn or 0),
				clear = CLEAR,
				phase = i * 2.4,
				last = -1,
			})
			SkyCodec.breathe()
		end
	end
	for _, pattern in patterns do
		pattern:Destroy()
	end
	return clouds
end

local function live(folder: Folder, clouds: { Cloud })
	local function now(): number -- the same for everybody, and small enough to count in thousandths; a day is a whole number of sways
		return workspace:GetServerTimeNow() % 86400
	end
	local function eye(): Vector3
		local camera = workspace.CurrentCamera
		return if camera then camera.CFrame.Position else CENTRE
	end
	local function choose(level: Quality.Level)
		for _, cloud in clouds do
			local wanted = cloud.place.level <= RANK[level]
			if wanted and cloud.part.Parent == nil then
				cloud.last = -1 -- it turns to the camera before anybody sees it
				tend(cloud, eye(), now())
			end
			cloud.part.Parent = if wanted then folder else nil
		end
	end
	choose(Quality.getLevel())
	Quality.onChanged(choose)
	folder.Parent = workspace
	local at, since = 0, 0
	RunService.Heartbeat:Connect(function(deltaTime)
		local from = eye()
		since += deltaTime
		if since >= CHECK_SECONDS then
			since = 0
			local parent = if from.Y > GONE_BELOW then workspace else nil
			if folder.Parent ~= parent then
				folder.Parent = parent
			end
		end
		if folder.Parent == nil then
			return
		end
		local moment = now()
		for _ = 1, math.min(CARDS_AT_ONCE, #clouds) do
			at = at % #clouds + 1
			if clouds[at].part.Parent then
				tend(clouds[at], from, moment)
			end
		end
	end)
end

function CloudSea.start()
	task.spawn(function()
		while not SkyPaint.isDone() do -- the sky itself comes first
			task.wait(0.1)
		end
		local startedAt = os.clock()
		local ok, result = pcall(build)
		if not ok then -- the painted sky has its own sea far below
			warn(`[CloudSea] no clouds around the island: {result}`)
			return
		end
		local folder = Instance.new("Folder")
		folder.Name = "CloudSea"
		live(folder, result)
		if RunService:IsStudio() then
			print(string.format("[CloudSea] %d clouds after %.2f s", #result, os.clock() - startedAt))
		end
	end)
end

return CloudSea
