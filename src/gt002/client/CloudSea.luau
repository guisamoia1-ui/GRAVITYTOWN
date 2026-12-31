--!strict
-- CloudSea: the banks of cloud that the islands of Uptown float over (WORLD-04 A and B). They lie deep under the streets and
-- far around the city, never between a courier and a landing. The same places on every client, drawn on this one only.

local RunService = game:GetService("RunService")

local Quality = require(script.Parent.Quality)

local CENTRE = Vector3.new(0, 0, 120) -- of the island
local SECONDS = 20 -- the longest that a puff lives
local GONE_BELOW = -400 -- studs: whoever goes down into the chasm has rock around them, not clouds
local CHECK_SECONDS = 0.5
local SHARE = { LOW = 0.35, BALANCED = 0.7, HIGH = 1 } -- of the puffs

type Bank = { emitter: ParticleEmitter, rate: number }

local CloudSea = {}

local function puff(alpha: number, size: number): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Cloud"
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Lifetime = NumberRange.new(SECONDS)
	emitter.Speed = NumberRange.new(1, 3)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-1, 1)
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.8, size * 0.2), NumberSequenceKeypoint.new(1, size, size * 0.2) })
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, alpha),
		NumberSequenceKeypoint.new(0.8, alpha),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Color = ColorSequence.new(Color3.fromRGB(246, 249, 255))
	emitter.LightInfluence = 0.55
	emitter.LightEmission = 0.05
	emitter.Brightness = 1.35
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	return emitter
end

function CloudSea.start()
	local folder = Instance.new("Folder")
	folder.Name = "CloudSea"
	local banks: { Bank } = {}
	local random = Random.new(4)
	local function bank(angle: number, reach: number, y: number, size: Vector3, puffs: number, rate: number, alpha: number)
		local part = Instance.new("Part")
		part.Name = "Bank"
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Transparency = 1
		part.Size = size
		part.Position = CENTRE + Vector3.new(math.cos(angle) * reach, y, math.sin(angle) * reach)
		local emitter = puff(alpha, puffs)
		emitter.Parent = part
		part.Parent = folder
		table.insert(banks, { emitter = emitter, rate = rate })
	end
	for i = 1, 24 do -- around, out to the horizon
		bank(i / 24 * math.pi * 2, random:NextNumber(1050, 1900), random:NextNumber(-130, -20), Vector3.new(520, 60, 520), 250, 1.2, 0.3)
	end
	for i = 1, 8 do -- under the island and in its bay
		bank(i / 8 * math.pi * 2, 560, -120, Vector3.new(420, 40, 420), 210, 1.1, 0.35)
	end
	folder.Parent = workspace

	local shown, share = false, 0
	local since = CHECK_SECONDS
	RunService.Heartbeat:Connect(function(deltaTime)
		since += deltaTime
		local camera = workspace.CurrentCamera
		if since < CHECK_SECONDS or camera == nil then
			return
		end
		since = 0
		local wanted = camera.CFrame.Position.Y > GONE_BELOW
		local part = SHARE[Quality.getLevel()]
		if part ~= share then
			share = part
			for _, entry in banks do
				entry.emitter.Rate = entry.rate * share
			end
		end
		if wanted ~= shown then
			shown = wanted
			for _, entry in banks do
				entry.emitter.Enabled = shown
				if shown then
					entry.emitter:Emit(math.max(1, math.floor(entry.rate * share * SECONDS * 0.5)))
				else
					entry.emitter:Clear()
				end
			end
		end
	end)
end

return CloudSea
