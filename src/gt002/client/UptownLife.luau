--!strict
-- UptownLife: small signs that somebody lives here. Steam leaves the chimneys and Mara's coffee machine, and it obeys
-- the city's gravity: it always climbs away from the ground that is "down" right now, so it rises in DOWN and sinks in
-- UP. An airship goes round the town, far beyond the edge of play. A newspaper left on a bench of the square rises to the
-- net in every UP minute and sinks back in DOWN, and the crates of the gravity trial wear boards, straps and brass.
-- Decoration only: it reads the same clock as the HUD and changes nothing.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local Quality = require(script.Parent.Quality)
local UptownArt = require(script.Parent.UptownArt)

local TAG = "UptownVent"
local CHECK_SECONDS = 0.5
local AIRSHIP_TAG = "UptownAirship"
local AIRSHIP_CENTER = Vector3.new(0, 0, -500) -- of the island
local AIRSHIP_LAP_SECONDS = 420
local LIFT = { DOWN = Vector3.new(0.5, 1.2, 0.2), UP = Vector3.new(0.5, -3.2, 0.2) }
local PAPER_TAG = "UptownPaper"
local PAPER_RISE = 70 -- studs from the bench to where nobody makes it out any more
local BODY_TAG = "GravityBody"
local BODY_RANGE = 170 -- studs from the camera; farther crates keep still

local UptownLife = {}

local emitters: { [Instance]: ParticleEmitter } = {}

local function addSteam(vent: Instance)
	if not vent:IsA("BasePart") or emitters[vent] then
		return
	end
	local scale = vent:GetAttribute("Scale")
	local size = if type(scale) == "number" then scale else 1
	local steam = Instance.new("ParticleEmitter")
	steam.Name = "Steam"
	steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	steam.Color = ColorSequence.new(Color3.fromRGB(244, 226, 208))
	steam.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * size), NumberSequenceKeypoint.new(1, 4.5 * size) })
	steam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, 0.72),
		NumberSequenceKeypoint.new(1, 1),
	})
	steam.Lifetime = NumberRange.new(3.5 * math.sqrt(size), 5 * math.sqrt(size))
	steam.Speed = NumberRange.new(1.6 * size, 2.4 * size)
	steam.SpreadAngle = Vector2.new(10, 10)
	steam.Rotation = NumberRange.new(0, 360)
	steam.RotSpeed = NumberRange.new(-12, 12)
	steam.Rate = 3
	steam.LightInfluence = 0.8
	steam.Acceleration = LIFT.DOWN * size
	steam.Parent = vent
	emitters[vent] = steam
end

-- Flies the airship's meshes on a circle, nose first. Its origin part says how far, how high and from where it starts.
local function flyAirship(origin: BasePart)
	local from = origin.Position - AIRSHIP_CENTER
	local radius, height, startAngle = Vector3.new(from.X, 0, from.Z).Magnitude, origin.Position.Y, math.atan2(from.Z, from.X)
	RunService.RenderStepped:Connect(function()
		local holder = origin.Parent
		if holder == nil then
			return
		end
		local now = workspace:GetServerTimeNow() % AIRSHIP_LAP_SECONDS
		local angle = startAngle + now / AIRSHIP_LAP_SECONDS * 2 * math.pi
		local bob = 1.5 * math.sin(now * 2 * math.pi / 14)
		local place = AIRSHIP_CENTER + Vector3.new(math.cos(angle) * radius, height + bob, math.sin(angle) * radius)
		local ahead = Vector3.new(-math.sin(angle), 0, math.cos(angle))
		local frame = CFrame.lookAlong(place, ahead) * CFrame.Angles(0, -math.pi / 2, 0) -- the model's tail is at +X
		for _, part in holder:GetChildren() do
			if part:IsA("MeshPart") then
				local rest = part:GetAttribute("Rest")
				if rest == nil then
					rest = origin.CFrame:ToObjectSpace(part.CFrame)
					part:SetAttribute("Rest", rest)
				end
				part.CFrame = frame * (rest :: CFrame)
			end
		end
	end)
end

-- How high the newspaper is over its bench. Pure: every client sees the same.
function UptownLife.paperHeight(phase: string, elapsed: number, phaseId: number): number
	local way = 0.11 * elapsed * elapsed + 0.5 * elapsed
	if phase == "UP" then
		return math.min(PAPER_RISE, way)
	end
	return if phaseId <= 1 then 0 else math.max(0, PAPER_RISE - way)
end

local function flyPaper(origin: BasePart)
	RunService.RenderStepped:Connect(function()
		local holder = origin.Parent
		local sheet = if holder then holder:FindFirstChildWhichIsA("MeshPart") else nil
		local clock = GravityState.resolve(DisplayClock.now())
		if sheet == nil or clock == nil then
			return
		end
		local height = UptownLife.paperHeight(clock.phase, clock.elapsed, clock.phaseId)
		local air = math.min(1, height / 3)
		sheet.Transparency = math.clamp((height - PAPER_RISE + 16) / 14, 0, 1) -- it is lost in the sky
		local t = clock.elapsed
		local drift = Vector3.new(math.sin(t * 0.9) * 1.6, height, math.cos(t * 0.7) * 1.1) * Vector3.new(air, 1, air)
		sheet.CFrame = CFrame.new(origin.Position + drift)
			* CFrame.Angles(math.rad(-88) + math.sin(t * 1.7) * 0.55 * air, 0.5 + t * 0.5 * air, math.sin(t * 1.3) * 0.5 * air)
	end)
end

-- Lays the drawn crate over the plain box that the rules move.
local function dressBody(body: Instance)
	if not body:IsA("BasePart") or not UptownArt.has(body.Name) then
		return
	end
	local ok, meshes = pcall(UptownArt.getMeshes, body.Name)
	if not ok then
		return -- the plain box stays
	end
	local parts, frames = {}, {}
	for i, mesh in meshes do
		local part = mesh:Clone()
		part.CFrame = body.CFrame * CFrame.new(mesh.Position)
		part.Parent = workspace:WaitForChild("UptownDress")
		parts[i], frames[i] = part, CFrame.new(mesh.Position)
	end
	body.LocalTransparencyModifier = 1
	RunService.PreRender:Connect(function()
		local camera = workspace.CurrentCamera
		if camera and (camera.CFrame.Position - body.Position).Magnitude < BODY_RANGE then
			local places = table.create(#parts)
			for i, frame in frames do
				places[i] = body.CFrame * frame
			end
			workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

function UptownLife.start()
	local dress = Instance.new("Folder")
	dress.Name = "UptownDress"
	dress.Parent = workspace
	for _, body in CollectionService:GetTagged(BODY_TAG) do
		task.spawn(dressBody, body)
	end
	for _, origin in CollectionService:GetTagged(PAPER_TAG) do
		flyPaper(origin :: BasePart)
	end
	for _, origin in CollectionService:GetTagged(AIRSHIP_TAG) do
		flyAirship(origin :: BasePart)
	end
	CollectionService:GetInstanceAddedSignal(AIRSHIP_TAG):Connect(function(origin)
		flyAirship(origin :: BasePart)
	end)
	CollectionService:GetInstanceAddedSignal(TAG):Connect(addSteam)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(vent)
		emitters[vent] = nil
	end)
	for _, vent in CollectionService:GetTagged(TAG) do
		addSteam(vent)
	end
	task.spawn(function()
		while true do
			local clock = GravityState.resolve(DisplayClock.now())
			local lift = if clock and clock.phase == "UP" then LIFT.UP else LIFT.DOWN
			local extras = Quality.getLook().extras
			for vent, steam in emitters do
				steam.Enabled = extras
				local scale = vent:GetAttribute("Scale")
				steam.Acceleration = lift * (if type(scale) == "number" then scale else 1)
			end
			task.wait(CHECK_SECONDS)
		end
	end)
end

return UptownLife
