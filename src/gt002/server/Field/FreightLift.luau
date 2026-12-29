--!strict
-- FreightLift: the public lift of The Divide, between the Lift Exchange and Bridge Market. REF-006 A and REF-008.
--
--   DOCKED -> BOARDING -> CLOSING -> MOVING -> DOCKED (at the other end)
--
-- The car is a picture (Carriage says why). At a dock one stands on the floor of the dock itself, behind the shaft's gate;
-- when the gate is shut the server gives everybody inside a seat, and the seats bring them up or down. The gate of a dock
-- is open only while the car is there, so nobody falls into the shaft; and both docks are stable ground, so the turn of
-- gravity changes nothing for anybody in the car. The stairs beside it always work.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Carriage = require(ReplicatedStorage:WaitForChild("GravityLab").Carriage)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local FieldConfig = require(GravityTown.FieldConfig)
local Spots = require(GravityTown.Spots)
local CourierService = require(script.Parent.Parent.CourierService)
local Props = require(script.Parent.Props)

local LIFT = FieldConfig.Lift
local BUTTON = LIFT.Button + FieldConfig.SLACK_STUDS

type Dock = "LOW" | "HIGH"

local FreightLift = {}

local car: Part
local model: Model
local gates: { [string]: Part } = {}
local floor: Part -- of the upper dock: there only while the car is
local state: "DOCKED" | "BOARDING" | "CLOSING" | "MOVING" = "DOCKED"
local dock: Dock = "LOW"
local till = 0
local trip = 0

local function floorOf(at: Dock): Vector3
	return if at == "LOW" then LIFT.Low else LIFT.High
end

local function solid(name: string, at: Vector3, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanTouch, part.CanQuery, part.CastShadow = false, false, false
	part.Transparency = 1
	part.Position, part.Size = at, size
	part.Parent = model
	return part
end

local function publish()
	car:SetAttribute("State", state)
	car:SetAttribute("Dock", dock)
	car:SetAttribute("Till", till)
	local here = state == "DOCKED" or state == "BOARDING"
	for name, gate in gates do
		gate.CanCollide = not (here and name == dock)
		gate:SetAttribute("Open", not gate.CanCollide)
	end
	floor.CanCollide = dock == "HIGH" and state ~= "MOVING"
end

-- Stands somebody inside the shaft at this dock?
local function isInside(position: Vector3, at: Dock): boolean
	local offset = position - floorOf(at)
	return math.abs(offset.X) <= LIFT.Half and math.abs(offset.Z) <= LIFT.Half and offset.Y > 0 and offset.Y < 11
end

local function board()
	for _, player in game:GetService("Players"):GetPlayers() do
		local avatar = CourierService.avatarOf(player)
		if avatar and isInside(avatar.root.Position, dock) then
			local offset = avatar.root.Position - floorOf(dock)
			Carriage.board(avatar.root, LIFT.Id, trip, Vector3.new(math.clamp(offset.X, -LIFT.Seat, LIFT.Seat), math.clamp(offset.Y, 1, 5), math.clamp(offset.Z, -LIFT.Seat, LIFT.Seat)))
		end
	end
end

local function start(now: number)
	if state == "DOCKED" then
		state, till = "BOARDING", now + LIFT.BoardSeconds
		publish()
	end
end

-- Runs every step.
function FreightLift.step(now: number)
	if state == "DOCKED" or now < till then
		return
	elseif state == "BOARDING" then
		state, till = "CLOSING", now + LIFT.CloseSeconds
	elseif state == "CLOSING" then
		trip += 1
		local from, to = floorOf(dock), floorOf(if dock == "LOW" then "HIGH" else "LOW")
		car:SetAttribute("From", from)
		car:SetAttribute("To", to)
		car:SetAttribute("StartAt", now)
		car:SetAttribute("Duration", LIFT.Seconds)
		car:SetAttribute("Trip", trip)
		board()
		state, till = "MOVING", now + LIFT.Seconds
	elseif state == "MOVING" then
		dock = if dock == "LOW" then "HIGH" else "LOW"
		state, till = "DOCKED", now + LIFT.RestSeconds
	end
	publish()
end

function FreightLift.start()
	-- Whoever rides is predicted on their own machine, so the car and its gates are there wherever a client looks from.
	model = Instance.new("Model")
	model.Name = "FreightLift"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = Props.home()
	car = Props.new("LiftCar", CFrame.new(LIFT.Low), Vector3.new(11, 0.4, 11), Color3.fromRGB(110, 78, 50), { Motion = "LIFT", Id = LIFT.Id, From = LIFT.Low, To = LIFT.Low, StartAt = 0, Duration = 0, Trip = 0 })
	car.Parent = model
	CollectionService:AddTag(car, Carriage.TAG)
	gates.LOW = solid("LiftGateLow", LIFT.Low + Vector3.new(0, 5.5, 7), Vector3.new(12, 11, 0.5))
	gates.HIGH = solid("LiftGateHigh", LIFT.High + Vector3.new(7, 5.5, 0), Vector3.new(0.5, 11, 12))
	floor = solid("LiftFloorHigh", LIFT.High + Vector3.new(0, -0.6, 0), Vector3.new(14, 1.2, 14))
	for name, gate in gates do
		gate:SetAttribute("Dock", name)
		CollectionService:AddTag(gate, "LiftGate")
	end
	publish()

	-- Inside: the lever. Outside: the bell, which brings the car from the other end.
	CourierService.register("LIFT_GO", function(_, avatar)
		if state ~= "DOCKED" or not isInside(avatar.root.Position, dock) then
			return "LIFT_AWAY"
		elseif time() < till then
			return "NOT_READY"
		end
		start(time())
		return nil
	end)
	CourierService.register("LIFT_CALL", function(_, avatar, at)
		if at ~= "LOW" and at ~= "HIGH" then
			return "UNKNOWN"
		elseif not Spots.isAt(avatar.root.Position, Spots.get(`LIFT_{at}`), BUTTON) then
			return "WRONG_PLACE"
		elseif state ~= "DOCKED" or dock == at then
			return "LIFT_AWAY"
		end
		start(time())
		return nil
	end)
end

-- For the suites.
function FreightLift.state(): (string, string)
	return state, dock
end

return FreightLift
