--!strict
-- UptownSignals: the mechanical warnings of the couriers (RailSignaler of the tapes). Ten seconds before the turn a red
-- flag goes up; in the last five a hammer strikes the bell on every half second; after the turn the flag falls again.
-- It says without colour and without sound what the HUD, the boards and the tower say, from the same snapshot.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))

local TAG = "UptownSignal"
local FLAG_DOWN, HAMMER_BACK = math.rad(-80), math.rad(35)
local RAISE_SECONDS, STAY_SECONDS = 0.6, 2.5
local STRIKE_FROM, STRIKE_PERIOD = 5, 0.5
local LAMP_COLOR, LAMP_OFF = Color3.fromRGB(214, 112, 44), Color3.fromRGB(92, 64, 44)

type Piece = { part: BasePart, rest: CFrame }

local UptownSignals = {}

local pieces: { Piece } = {}

-- How far the flag is up, from 0 to 1. Pure.
function UptownSignals.flag(elapsed: number, remaining: number, phaseId: number): number
	local warning = GravityConfig.Cycle.WarningSeconds
	if remaining <= warning then
		return math.clamp((warning - remaining) / RAISE_SECONDS, 0, 1)
	elseif phaseId > 1 and elapsed < STAY_SECONDS + RAISE_SECONDS then
		return math.clamp((STAY_SECONDS + RAISE_SECONDS - elapsed) / RAISE_SECONDS, 0, 1)
	end
	return 0
end

-- How far the hammer is back from the bell, from 0 to 1. Pure.
function UptownSignals.hammer(remaining: number): number
	if remaining > STRIKE_FROM or remaining <= 0 then
		return 0
	end
	local beat = (remaining % STRIKE_PERIOD) / STRIKE_PERIOD
	return math.sin(beat * math.pi)
end

local function adopt(origin: Instance)
	local holder = origin.Parent
	if holder == nil then
		return
	end
	local function add(part: Instance)
		if part:IsA("MeshPart") and part.Name ~= "Box" then
			table.insert(pieces, { part = part, rest = part.CFrame })
		end
	end
	holder.ChildAdded:Connect(add)
	for _, part in holder:GetChildren() do
		add(part)
	end
end

local function update()
	local clock = GravityState.resolve(DisplayClock.now())
	if clock == nil or #pieces == 0 then
		return
	end
	local flag = UptownSignals.flag(clock.elapsed, clock.remaining, clock.phaseId)
	local hammer = UptownSignals.hammer(clock.remaining)
	local lit = flag > 0 and (clock.remaining > STRIKE_FROM or hammer < 0.7)
	for _, piece in pieces do
		local part = piece.part
		local pivot = part.PivotOffset
		if part.Name == "Flag" then
			part.CFrame = piece.rest * pivot * CFrame.Angles((1 - flag) * FLAG_DOWN, 0, 0) * pivot:Inverse()
		elseif part.Name == "Hammer" then
			part.CFrame = piece.rest * pivot * CFrame.Angles(0, 0, -hammer * HAMMER_BACK) * pivot:Inverse()
		else
			part.Color = if lit then LAMP_COLOR else LAMP_OFF
		end
	end
end

function UptownSignals.start()
	CollectionService:GetInstanceAddedSignal(TAG):Connect(adopt)
	for _, origin in CollectionService:GetTagged(TAG) do
		adopt(origin)
	end
	RunService.RenderStepped:Connect(update)
end

return UptownSignals
