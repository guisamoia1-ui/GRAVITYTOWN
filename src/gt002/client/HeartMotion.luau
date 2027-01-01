--!strict
-- HeartMotion: the three great hoops around the Orbital Heart. They lean, and slowly swing around the heart like tops, each at
-- its own pace; in the last seconds before gravity turns they gather speed, and when it has turned they swing the other way.
-- A soft light stands around the heart, breathes, and grows with that haste.
-- A picture on this client, the same for everybody: it is worked out from the city's clock and the time of the server.

local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local UptownArt = require(script.Parent.UptownArt)

local TAG = "HeartHoop"
local HASTE_SECONDS, HASTE = 10, 9 -- before the turn, and how much faster then

-- lean: degrees from level; towards: degrees around from east by north, where it leans at rest; up: studs above the heart;
-- swing: degrees a second around the heart; spin: degrees a second around itself
type Hoop = { lean: number, towards: number, up: number, swing: number, spin: number, start: number }
local HOOPS: { [string]: Hoop } = {
	HeartHoopA = { lean = 12, towards = 115, up = 0, swing = 1.9, spin = -1.4, start = 0 },
	HeartHoopB = { lean = 17, towards = 62, up = 0, swing = -1.3, spin = 1.0, start = 0 },
	HeartHoopC = { lean = 19, towards = 135, up = 40, swing = 0.8, spin = 0, start = 60 },
}

local GLOW_STUDS, GLOW_SIZE = 430, 256 -- how wide the light around the heart is, and the picture of it
local GLOW_CLEAR = 0.24 -- how much one sees through it at rest, in the middle
local RAYS = { { 9, 0.4, 0.34 }, { 14, 2.1, 0.22 }, { 5, 1.3, 0.3 } } -- fine rays, uneven like those of a star: how many pairs, from where, how strong
local GLOW_BEFORE = 68 -- studs in front of the middle: it lies over the cut stone and the petals of its shell like the glare of a lamp
local GLOW_WARM, GLOW_COOL = Color3.fromRGB(255, 222, 158), Color3.fromRGB(176, 224, 255)

-- The globe of the Institute (tools/art/Institute.cs): the lamp at its foot shines through the glass.
local GLOBE, GLOBE_STUDS, GLOBE_BEFORE = Vector3.new(440, 303, -568), 74, 9
local GLOBE_COLOR, GLOBE_REACH = Color3.fromRGB(255, 226, 168), 520

local HeartMotion = {}

-- Where a hoop is, from the middle of the heart, after `way` seconds of its swing. Pure.
function HeartMotion.pose(hoop: Hoop, way: number): CFrame
	local towards = math.rad(hoop.towards + hoop.swing * way)
	local axis = Vector3.new(-math.sin(towards), 0, -math.cos(towards))
	return CFrame.new(0, hoop.up, 0) * CFrame.fromAxisAngle(axis, math.rad(hoop.lean)) * CFrame.Angles(0, math.rad(hoop.start + hoop.spin * way), 0)
end

-- The light at `far` from the middle (1: the edge of the picture), towards `angle`: its colour, and how much there is of it.
-- A wide warm shine, through which the cut stone is seen, and rays. Pure.
function HeartMotion.glow(far: number, angle: number?): (Color3, number)
	local left = math.clamp(1 - far, 0, 1)
	local much = math.exp(-((far / 0.12) ^ 2)) * 0.16 + left ^ 2.6 * 0.56
	if angle then
		for _, ray in RAYS do
			much += math.abs(math.cos(angle * ray[1] + ray[2])) ^ 34 * left ^ 1.7 * ray[3]
		end
	end
	return GLOW_WARM:Lerp(GLOW_COOL, math.clamp(far * 1.5 - 0.5, 0, 1)), math.clamp(much, 0, 1)
end

-- One picture that always looks at the camera; what stands before the heart covers it.
local function glowAt(origin: BasePart): ImageLabel?
	local ok, picture = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.one * GLOW_SIZE })
	end)
	if not ok or picture == nil then
		return nil -- no memory for pictures: the heart shines without it
	end
	local pixels, half = buffer.create(GLOW_SIZE * GLOW_SIZE * 4), GLOW_SIZE / 2
	for y = 0, GLOW_SIZE - 1 do
		if y % 16 == 15 then
			task.wait() -- a little of it in every frame
		end
		for x = 0, GLOW_SIZE - 1 do
			local colour, much = HeartMotion.glow(math.sqrt((x + 0.5 - half) ^ 2 + (y + 0.5 - half) ^ 2) / half, math.atan2(y + 0.5 - half, x + 0.5 - half))
			local at = (y * GLOW_SIZE + x) * 4
			buffer.writeu8(pixels, at, math.round(colour.R * 255))
			buffer.writeu8(pixels, at + 1, math.round(colour.G * 255))
			buffer.writeu8(pixels, at + 2, math.round(colour.B * 255))
			buffer.writeu8(pixels, at + 3, math.round(much * 255))
		end
	end
	picture:WritePixelsBuffer(Vector2.zero, picture.Size, pixels)
	local gui = Instance.new("BillboardGui")
	gui.Name = "HeartGlow"
	gui.Size = UDim2.fromScale(GLOW_STUDS, GLOW_STUDS)
	gui.StudsOffset = Vector3.new(0, 0, GLOW_BEFORE)
	gui.LightInfluence = 0
	gui.Brightness = 1.25
	gui.MaxDistance = math.huge
	gui.Adornee = origin
	local label = Instance.new("ImageLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.ImageTransparency = GLOW_CLEAR
	label.ImageContent = Content.fromObject(picture)
	label.Parent = gui
	gui.Parent = origin
	local foot = Instance.new("Part")
	foot.Name = "GlobeLamp"
	foot.Anchored, foot.Transparency, foot.Size, foot.Position = true, 1, Vector3.one, GLOBE
	foot.CanCollide, foot.CanQuery, foot.CanTouch, foot.CastShadow = false, false, false, false
	local lamp = gui:Clone()
	lamp.Name, lamp.Size, lamp.StudsOffset, lamp.MaxDistance = "GlobeGlow", UDim2.fromScale(GLOBE_STUDS, GLOBE_STUDS), Vector3.new(0, 0, GLOBE_BEFORE), GLOBE_REACH
	lamp.Adornee = foot;
	(lamp:FindFirstChildOfClass("ImageLabel") :: ImageLabel).ImageColor3 = GLOBE_COLOR
	lamp.Parent = foot
	foot.Parent = workspace
	return label
end

function HeartMotion.start()
	local glow: ImageLabel? = nil
	local asked = false
	local rests: { [Instance]: CFrame } = {}
	local way = workspace:GetServerTimeNow() % 3600
	RunService.PreRender:Connect(function(deltaTime)
		local origins = CollectionService:GetTagged(TAG)
		if #origins == 0 then
			return
		end
		local clock = GravityState.resolve(DisplayClock.now())
		local sense, haste = 1, 1
		if clock then
			sense = if clock.phase == "UP" then -1 else 1
			haste = 1 + (HASTE - 1) * math.clamp(1 - clock.remaining / HASTE_SECONDS, 0, 1) ^ 2
			sense *= math.min(1, 0.15 + clock.elapsed / 4) -- it comes to rest at the turn and starts again
		end
		if not GuiService.ReducedMotionEnabled then
			way += deltaTime * sense * haste
		end
		if glow then
			glow.ImageTransparency = GLOW_CLEAR - 0.22 * (haste - 1) / (HASTE - 1) + 0.05 * math.sin(workspace:GetServerTimeNow() % 3600 * 0.7)
		end
		for _, origin in origins do
			local asset = origin:GetAttribute("Asset")
			local hoop = if type(asset) == "string" then HOOPS[asset] else nil
			if hoop and hoop.up == 0 and not asked and origin:IsA("BasePart") then
				asked = true
				task.spawn(function()
					glow = glowAt(origin)
				end)
			end
			if hoop and origin:IsA("BasePart") then
				local scale = origin:GetAttribute("Scale")
				local frame = origin.CFrame * CFrame.new(0, hoop.up * ((if type(scale) == "number" then scale else 1) - 1), 0) * HeartMotion.pose(hoop, way)
				for _, part in UptownArt.partsOf(origin) do
					if part:IsA("BasePart") then
						local rest = rests[part]
						if rest == nil then
							rest = origin.CFrame:ToObjectSpace(part.CFrame)
							rests[part] = rest
						end
						part.CFrame = frame * rest
					end
				end
			end
		end
	end)
end

return HeartMotion
