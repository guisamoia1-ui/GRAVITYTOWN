--!strict
-- TowerClock: the clock tower tells the gravity of the town, not the time of day. One turn of the hand is one phase:
-- at the top, gravity flips. The last ten seconds of the dial are amber and the last five red, as in the HUD, and in
-- them the bell of the lookout swings (the "Bell Minute" of the masterplan, visual only: there is no sound yet).
-- It reads the same snapshot as the HUD and the boards and has no timer of its own.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))

local DIAL_TAG, BELL_TAG = "UptownClock", "UptownBell"
local TICK_SECONDS = 0.14 -- the hand jumps once a second, like a mechanical clock
local HAND_COLOR = Color3.fromRGB(38, 36, 33)
local WARNING_COLOR = Color3.fromRGB(176, 52, 32)
local BELL_ANGLE, BELL_PERIOD = math.rad(24), 1.5
local BELL_REST_SECONDS = 3 -- it swings on after the flip, less and less

local TowerClock = {}

type Hand = { dial: BasePart, needle: Part, tail: Part, hub: Part }
type Bell = { part: BasePart, rest: CFrame }
local hands: { [Instance]: Hand } = {}
local bells: { Bell } = {}

-- Radians clockwise from the top of the dial.
function TowerClock.handAngle(elapsed: number, duration: number): number
	local second = math.floor(elapsed)
	local shown = second - 1 + math.min(1, (elapsed - second) / TICK_SECONDS)
	return math.max(0, shown) / duration * 2 * math.pi
end

-- How far the bell swings, from 0 to 1.
function TowerClock.bellSwing(elapsed: number, remaining: number, phaseId: number): number
	local warning = GravityConfig.Cycle.WarningSeconds
	if remaining <= warning then
		return math.min(1, (warning - remaining) / 2)
	elseif phaseId > 1 and elapsed < BELL_REST_SECONDS then
		return 1 - elapsed / BELL_REST_SECONDS
	end
	return 0
end

local function newPart(dial: BasePart, name: string, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = HAND_COLOR
	part.Material = Enum.Material.Metal
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Parent = dial
	return part
end

local function addDial(dial: Instance)
	if not dial:IsA("BasePart") or hands[dial] then
		return
	end
	local radius = dial.Size.Y / 2
	local hub = newPart(dial, "Hub", Vector3.new(0.2, radius * 0.24, radius * 0.24))
	hub.Shape = Enum.PartType.Cylinder
	hub.CFrame = dial.CFrame * CFrame.Angles(0, math.pi / 2, 0)
	hands[dial] = {
		dial = dial,
		needle = newPart(dial, "Needle", Vector3.new(radius * 0.085, radius * 0.86, 0.1)),
		tail = newPart(dial, "Tail", Vector3.new(radius * 0.13, radius * 0.26, 0.1)),
		hub = hub,
	}
end

local function addBell(origin: Instance)
	local holder = origin.Parent
	if holder == nil then
		return
	end
	local function add(part: Instance)
		if part:IsA("MeshPart") then
			table.insert(bells, { part = part, rest = part.CFrame })
		end
	end
	holder.ChildAdded:Connect(add)
	for _, part in holder:GetChildren() do
		add(part)
	end
end

local function update()
	local clock = GravityState.resolve(DisplayClock.now())
	if clock == nil then
		return
	end
	local angle = TowerClock.handAngle(clock.elapsed, clock.endsAt - clock.startedAt)
	local color = if clock.remaining <= GravityConfig.Cycle.WarningSeconds then WARNING_COLOR else HAND_COLOR
	for _, hand in hands do
		local turn = hand.dial.CFrame * CFrame.Angles(0, 0, angle)
		hand.needle.CFrame = turn * CFrame.new(0, hand.needle.Size.Y / 2, 0)
		hand.tail.CFrame = turn * CFrame.new(0, -hand.tail.Size.Y / 2, 0)
		if hand.needle.Color ~= color then
			hand.needle.Color, hand.tail.Color = color, color
		end
	end
	local swing = TowerClock.bellSwing(clock.elapsed, clock.remaining, clock.phaseId)
	for _, bell in bells do
		-- the clapper follows the bell a little late
		local late = if bell.part.Name == "Clapper" then 0.22 else 0
		local tilt = swing * BELL_ANGLE * math.sin((os.clock() - late) * 2 * math.pi / BELL_PERIOD)
		local pivot = bell.part.PivotOffset
		bell.part.CFrame = bell.rest * pivot * CFrame.Angles(0, 0, tilt) * pivot:Inverse()
	end
end

function TowerClock.start()
	CollectionService:GetInstanceAddedSignal(DIAL_TAG):Connect(addDial)
	CollectionService:GetInstanceRemovedSignal(DIAL_TAG):Connect(function(dial)
		hands[dial] = nil
	end)
	for _, dial in CollectionService:GetTagged(DIAL_TAG) do
		addDial(dial)
	end
	CollectionService:GetInstanceAddedSignal(BELL_TAG):Connect(addBell)
	for _, bell in CollectionService:GetTagged(BELL_TAG) do
		addBell(bell)
	end
	RunService.RenderStepped:Connect(update)
end

return TowerClock
