--!strict
-- LiveProps: single models of a ward that move: the sails of the mills on Windmill Rise, the hoops around the core of the
-- Institute. The plan says where one stands (`live`), its ward brings its drawing with the others (WardArt), and this module
-- puts one copy of it there and turns it every frame. All of it is a picture on this client; nothing stands on a live prop
-- and nothing asks where it is.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local UptownArt = require(script.Parent.UptownArt)
local WardArt = require(script.Parent.WardArt)

local TAG = "LiveProp"
local SHOW_STUDS = 260
local SAIL_SPEED = 0.42 -- radians a second in a steady wind

type Prop = { origin: BasePart, parts: { [BasePart]: CFrame }, folder: Folder, angle: number, speed: number }
type Mover = (prop: Prop, clock: any, deltaTime: number) -> CFrame -- from the origin

local LiveProps = {}

local props: { [BasePart]: Prop } = {}

-- A weight on a rod: it hangs where things fall, swings past it when that turns, and trembles before it does.
local movers: { [string]: Mover } = {
	PlumbBob = function(prop, clock, deltaTime)
		local rest = if clock and clock.phase == "UP" then math.pi else 0
		local step = math.min(deltaTime, 1 / 30)
		prop.speed += (math.sin(rest - prop.angle) * 9 + (rest - prop.angle) * 1.5 - prop.speed * 1.1) * step
		prop.angle += prop.speed * step
		local tremble = if clock and clock.remaining < 10 then math.sin(os.clock() * 23) * 0.03 * (1 - clock.remaining / 10) else 0
		return CFrame.Angles(0, 0, prop.angle + tremble)
	end,
	-- Sails turn with the wind and its gusts; when gravity turns, the draught over the island does too, and they run back.
	MillSails = function(prop, clock, deltaTime)
		local place, now = prop.origin.Position.X, os.clock()
		if prop.angle == 0 then
			prop.angle, prop.speed = place % (math.pi / 2), SAIL_SPEED
		end
		local gust = 1 + 0.35 * math.sin(now * 0.23 + place) + 0.15 * math.sin(now * 0.71 + place * 2)
		local wanted = SAIL_SPEED * gust * (if clock and clock.phase == "UP" then -1 else 1)
		prop.speed += (wanted - prop.speed) * (1 - math.exp(-0.5 * deltaTime))
		prop.angle += prop.speed * deltaTime
		return CFrame.Angles(0, 0, prop.angle)
	end,
	-- The hoops of the core lean to the side that pulls, tremble before it changes and swing over with it.
	InstituteHoops = function(prop, clock, deltaTime)
		local isUp = clock ~= nil and clock.phase == "UP"
		prop.speed += ((if isUp then -1 else 1) - prop.speed) * (1 - math.exp(-0.7 * deltaTime))
		prop.angle += prop.speed * 0.16 * deltaTime
		local tremble = if clock and clock.remaining < 10 then math.sin(os.clock() * 19) * 0.02 * (1 - clock.remaining / 10) else 0
		return CFrame.Angles(0.22 * prop.speed + tremble, prop.angle, 0.14 * prop.speed)
	end,
}

local function remove(origin: BasePart)
	local prop = props[origin]
	if prop then
		props[origin] = nil
		prop.folder:Destroy()
	end
end

local function put(origin: BasePart)
	local model = origin:GetAttribute("Model")
	if props[origin] or type(model) ~= "string" or movers[model] == nil then
		return
	end
	local ok, meshes = pcall(UptownArt.getMeshes, model)
	if not ok or props[origin] or not origin:IsDescendantOf(workspace) then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = model
	local prop: Prop = { origin = origin, parts = {}, folder = folder, angle = 0, speed = 0 }
	for _, mesh in meshes do
		local part = mesh:Clone()
		part.CastShadow = false
		part.Parent = folder
		prop.parts[part] = CFrame.new(mesh.Position)
	end
	folder.Parent = workspace
	props[origin] = prop
end

function LiveProps.start()
	WardArt.onShown(function(wardId, isShown)
		for _, origin in CollectionService:GetTagged(TAG) do
			if origin:IsA("BasePart") and origin:GetAttribute("Ward") == wardId then
				if isShown and WardArt.isDrawn(wardId) then
					put(origin)
				else
					remove(origin)
				end
			end
		end
	end)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(remove :: any)
	RunService.PreRender:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		local clock = GravityState.resolve(DisplayClock.now())
		for origin, prop in props do
			if camera and (camera.CFrame.Position - origin.Position).Magnitude < SHOW_STUDS then
				local frame = origin.CFrame * movers[origin:GetAttribute("Model") :: string](prop, clock, deltaTime)
				for part, at in prop.parts do
					part.CFrame = frame * at
				end
			end
		end
	end)
end

return LiveProps
