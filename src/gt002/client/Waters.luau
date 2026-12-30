--!strict
--!native
-- Waters: makes the drawn water of the city move. A drawing names its surfaces: "Water" lies in a basin or a canal and gets
-- two nets of light that drift over each other, "Fall" runs down and gets streaks that do, with a little mist where a small
-- one lands. Both pictures are made once by this client; nothing is uploaded. What nobody is near stands still.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local Quality = require(script.Parent.Quality)
local UptownArt = require(script.Parent.UptownArt)

local WATER, FALL = "Water", "Fall"
local SIZE = 256
local CELLS = 26 -- of the net of light on a surface
local MOVE_STUDS = 170 -- farther away it stands still
local CHECK_SECONDS = 0.5
local SURFACES = { -- studs from one repetition to the next, how much one sees through it, how fast it drifts
	{ tile = 11, clear = 0.66, u = 0.5, v = 0.3 },
	{ tile = 7.3, clear = 0.78, u = -0.38, v = 0.45 },
}
local FALL_TILE, FALL_STUDS, FALL_CLEAR = 7, 13, 0.12
local SIDES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
local MIST_WIDE, MIST_HIGH = 34, 5 -- studs: a fall that is wider belongs to a canal of a whole ward, a lower one splashes nobody
local MIST = "rbxasset://textures/particles/smoke_main.dds"

type Drift = { texture: Texture, u: number, v: number }
type Body = { part: BasePart, drifts: { Drift }, mist: ParticleEmitter?, foot: BasePart?, near: boolean }

local Waters = {}

local pictures: { [string]: Content } = {}
local bodies: { [Instance]: Body } = {}

-- How bright the net of light is at a point of the picture, 0 to 1. It repeats without an edge. Pure.
function Waters.net(u: number, v: number, points: { Vector2 }): number
	local x = (u + 0.02 * math.sin(v * math.pi * 6)) % 1
	local y = (v + 0.02 * math.sin(u * math.pi * 6)) % 1
	local first, second = 9, 9
	for _, point in points do
		local dx, dy = math.abs(x - point.X), math.abs(y - point.Y)
		dx, dy = math.min(dx, 1 - dx), math.min(dy, 1 - dy)
		local far = math.sqrt(dx * dx + dy * dy)
		if far < first then
			first, second = far, first
		elseif far < second then
			second = far
		end
	end
	return math.clamp(1 - (second - first) * 9, 0, 1)
end

local function streak(u: number, v: number): number
	local turn = v * 2 * math.pi
	local slow = math.noise(u * 26, math.cos(turn) * 0.9, math.sin(turn) * 0.9)
	local fast = math.noise(u * 71 + 40, math.cos(turn) * 2.1, math.sin(turn) * 2.1)
	return math.clamp((slow * 0.75 + fast * 0.6 + 0.22) * 1.7, 0, 1)
end

local function paint(shade: (u: number, v: number) -> (number, number)): Content?
	local ok, result = pcall(function()
		local image = AssetService:CreateEditableImage({ Size = Vector2.one * SIZE })
		local pixels = buffer.create(SIZE * SIZE * 4)
		for y = 0, SIZE - 1 do
			for x = 0, SIZE - 1 do
				local colour, alpha = shade((x + 0.5) / SIZE, (y + 0.5) / SIZE)
				buffer.writeu32(pixels, (y * SIZE + x) * 4, bit32.bor(colour, math.round(alpha) * 0x1000000))
			end
			UptownArt.breathe()
		end
		image:WritePixelsBuffer(Vector2.zero, image.Size, pixels)
		local status, content = (AssetService :: any):CreateDataModelContentAsync(Content.fromObject(image))
		image:Destroy()
		return if status == Enum.CreateContentResult.Success then content else nil
	end)
	return if ok then result else nil
end

local function texture(part: BasePart, face: Enum.NormalId, picture: Content, u: number, v: number, clear: number): Texture
	local result = Instance.new("Texture")
	result.Face = face;
	(result :: any).ColorMapContent = picture
	result.StudsPerTileU, result.StudsPerTileV = u, v
	result.Transparency = clear
	result.OffsetStudsU, result.OffsetStudsV = (part.Position.X * 0.37) % u, (part.Position.Z * 0.37) % v
	result.Parent = part
	return result
end

-- Where a small fall lands: a part that nobody sees, with the mist of it.
local function mistOf(part: BasePart): (BasePart?, ParticleEmitter?)
	local size = part.Size
	if math.max(size.X, size.Z) > MIST_WIDE or size.Y < MIST_HIGH then
		return nil, nil
	end
	local foot = Instance.new("Part")
	foot.Name = "Mist"
	foot.Anchored, foot.CanCollide, foot.CanQuery, foot.CanTouch = true, false, false, false
	foot.Transparency = 1
	foot.Size = Vector3.new(size.X, 0.4, size.Z)
	foot.CFrame = part.CFrame * CFrame.new(0, -size.Y / 2 + 0.6, 0)
	local mist = Instance.new("ParticleEmitter")
	mist.Texture = MIST
	mist.Rate = math.clamp(math.max(size.X, size.Z) * 0.9, 4, 16)
	mist.Lifetime = NumberRange.new(0.9, 1.7)
	mist.Speed = NumberRange.new(0.6, 1.8)
	mist.SpreadAngle = Vector2.new(50, 50)
	mist.Rotation, mist.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-20, 20)
	mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 2.6) })
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.84), NumberSequenceKeypoint.new(1, 1) })
	mist.Color = ColorSequence.new(Color3.fromRGB(236, 244, 242))
	mist.LightEmission, mist.LightInfluence = 0.15, 1
	mist.Enabled = false
	mist.Parent = foot
	foot.Parent = part
	return foot, mist
end

local function adopt(part: BasePart)
	local picture = pictures[part.Name]
	if picture == nil or bodies[part] then
		return
	end
	local body: Body = { part = part, drifts = {}, mist = nil, foot = nil, near = false }
	if part.Name == WATER then
		for _, look in SURFACES do
			table.insert(body.drifts, { texture = texture(part, Enum.NormalId.Top, picture, look.tile, look.tile, look.clear), u = look.u, v = look.v })
		end
	else
		for _, side in SIDES do
			table.insert(body.drifts, { texture = texture(part, side, picture, FALL_TILE, FALL_STUDS, FALL_CLEAR), u = 0, v = -FALL_STUDS })
		end
		body.foot, body.mist = mistOf(part)
	end
	bodies[part] = body
	part.Destroying:Once(function()
		bodies[part] = nil
	end)
end

function Waters.start()
	local early: { BasePart } = {}
	UptownArt.onDrawn(function(part)
		if part.Name == WATER or part.Name == FALL then
			if pictures[part.Name] then
				adopt(part)
			else
				table.insert(early, part)
			end
		end
	end)
	task.spawn(function()
		while not UptownArt.isReady() do
			task.wait(0.5)
		end
		local random, points = Random.new(7), {}
		for _ = 1, CELLS do
			table.insert(points, Vector2.new(random:NextNumber(), random:NextNumber()))
		end
		local water = paint(function(u, v)
			local bright = Waters.net(u, v, points)
			return 0xE8F0D6, bright ^ 2.2 * 200
		end)
		local fall = paint(function(u, v)
			return 0xFBFBF4, streak(u, v) * 235
		end)
		if water == nil or fall == nil then
			return -- it stays what it is: still water
		end
		pictures[WATER], pictures[FALL] = water, fall
		for _, part in early do
			if part.Parent then
				adopt(part)
			end
		end
	end)
	local since = CHECK_SECONDS
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		since += deltaTime
		if since > CHECK_SECONDS then
			since = 0
			local eye, level = camera.CFrame.Position, Quality.getLevel()
			local clock = GravityState.resolve(DisplayClock.now())
			for part, body in bodies do
				local place = body.part
				local offset = place.CFrame:PointToObjectSpace(eye)
				local half = place.Size / 2
				local gap = Vector3.new(math.max(0, math.abs(offset.X) - half.X), math.max(0, math.abs(offset.Y) - half.Y), math.max(0, math.abs(offset.Z) - half.Z)).Magnitude
				body.near = gap < MOVE_STUDS and part.Parent ~= nil
				if body.mist then
					body.mist.Enabled = gap < 90 and level ~= "LOW" and not (clock and clock.phase == "UP")
				end
			end
		end
		for _, body in bodies do
			if body.near then
				for _, drift in body.drifts do
					local place = drift.texture
					place.OffsetStudsU = (place.OffsetStudsU + drift.u * deltaTime) % place.StudsPerTileU
					place.OffsetStudsV = (place.OffsetStudsV + drift.v * deltaTime) % place.StudsPerTileV
				end
			end
		end
	end)
end

return Waters
