--!strict
-- Early-press suite (GT-U07-N2), client half: see EarlyServer. The requests are sent directly, so that they leave at a
-- known distance from the counter; the avatar is walked with the stick's own InputAction.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "EARLY" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local report = ReplicatedStorage:WaitForChild("EarlyTest"):WaitForChild("Report") :: RemoteEvent
local player = Players.LocalPlayer
local scripts = player:WaitForChild("PlayerScripts")
local SyncGate = require(scripts:WaitForChild("GravityLabClient"):WaitForChild("SyncGate")) :: any
local Courier = require(scripts:WaitForChild("GravityTownClient"):WaitForChild("Courier")) :: any

local DISPATCH, MARA = Vector3.new(0.5, 0, -6.8), Vector3.new(0, 0, 6.8)
local AHEAD = DeliveryConfig.Interaction.ServerRange + 2.5 -- out of the server's reach, on any network
local PATIENCE = 2.5

local function check(name: string, pass: boolean, detail: string?)
	report:FireServer("check", name, pass, detail or "")
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local refusals: { { reason: string, at: number } } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, { reason = data.reason, at = os.clock() })
	end
end)

local moveBinding = Instance.new("InputBinding")
moveBinding.Name = "TestBinding"
moveBinding.Type = Enum.InputBindingType.Scriptable
moveBinding.Parent = player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction")

local function root(): BasePart
	return (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart") :: BasePart
end

local function distance(target: Vector3): number
	return ((target - root().Position) * Vector3.new(1, 0, 1)).Magnitude
end

local function drive(seconds: number, step: () -> boolean?): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if step() then
			return true
		end
		task.wait()
	end
	return false
end

local function stop()
	(moveBinding :: any):Fire(Vector2.zero)
end

local function steer(target: Vector3)
	local offset = (target - root().Position) * Vector3.new(1, 0, 1)
	local camera = workspace.CurrentCamera.CFrame
	local forward, right = (camera.LookVector * Vector3.new(1, 0, 1)).Unit, (camera.RightVector * Vector3.new(1, 0, 1)).Unit;
	(moveBinding :: any):Fire(Vector2.new(offset.Unit:Dot(right), offset.Unit:Dot(forward)))
end

-- Walks until the avatar is this close to the point, and goes on walking.
local function walkUntil(target: Vector3, near: number): boolean
	return drive(12, function()
		steer(target)
		return distance(target) <= near
	end)
end

local function arrive(target: Vector3): boolean
	local arrived = walkUntil(target, 1.2)
	stop()
	return arrived
end

local function contract(): any
	local snapshot = Courier.getSnapshot()
	return snapshot and snapshot.contract
end

local function status(): string?
	local current = contract()
	return if current then current.status else nil
end

local function answered(count: number): boolean
	return drive(PATIENCE, function()
		return #refusals > count
	end)
end

local function reasons(from: number): string
	local list = {}
	for index = from + 1, #refusals do
		table.insert(list, refusals[index].reason)
	end
	return table.concat(list, " ")
end

local function run()
	arrive(MARA)
	task.wait(1) -- the server's avatar stands there too

	-- Standing still in the wrong place is refused at once: nobody is on the way.
	local before, asked = #refusals, os.clock()
	Courier.request("ACCEPT", "LOCAL")
	local came = answered(before)
	local slack = player:GetNetworkPing() * 2 + 0.25
	check("standing at the wrong counter is refused at once", came and refusals[before + 1].reason == "WRONG_PLACE" and refusals[before + 1].at - asked < slack,
		string.format("%s after %.2f s, limit %.2f", reasons(before), if came then refusals[before + 1].at - asked else -1, slack))

	-- Running up to Dispatch and asking too early
	walkUntil(DISPATCH, AHEAD)
	before = #refusals
	Courier.request("ACCEPT", "LOCAL")
	arrive(DISPATCH)
	local accepted = drive(PATIENCE, function()
		return status() == "ACCEPTED"
	end)
	check("a contract asked for on the run is taken on arrival", accepted and #refusals == before, `{status()}, refused "{reasons(before)}"`)

	-- What is asked while something waits comes after it, in order.
	arrive(MARA)
	walkUntil(DISPATCH, AHEAD)
	before = #refusals
	local current = contract()
	Courier.request("PICK_UP", if current then current.id else "")
	Courier.request("ACCEPT", "LOCAL")
	arrive(DISPATCH)
	local carried = drive(PATIENCE, function()
		return status() == "IN_TRANSIT"
	end)
	drive(1, function()
		return #refusals > before
	end)
	check("the box too; the request behind it is answered after it", carried and reasons(before) == "BUSY", `{status()}, refused "{reasons(before)}"`)

	-- Asking on the run and turning back brings nothing.
	walkUntil(MARA, AHEAD)
	before, asked = #refusals, os.clock()
	local credits = Courier.getSnapshot().credits
	current = contract()
	Courier.request("DELIVER", if current then current.id else "")
	arrive(DISPATCH)
	answered(before)
	check("whoever turns back before the counter is refused", reasons(before) == "WRONG_PLACE" and Courier.getSnapshot().credits == credits and status() == "IN_TRANSIT",
		string.format("%s after %.2f s, %s, %d Credits", reasons(before), if refusals[before + 1] then refusals[before + 1].at - asked else -1, tostring(status()), Courier.getSnapshot().credits))

	-- Three deliveries asked for on the run pay once.
	walkUntil(MARA, AHEAD)
	before = #refusals
	for _ = 1, 3 do
		Courier.request("DELIVER", if current then current.id else "")
	end
	arrive(MARA)
	local paid = drive(PATIENCE, function()
		return contract() == nil
	end)
	drive(1, function()
		return #refusals >= before + 2
	end)
	check("three deliveries asked for on the run pay once", paid and Courier.getSnapshot().credits == credits + DeliveryConfig.Templates.LOCAL.credits
		and reasons(before) == "ALREADY_DONE ALREADY_DONE", `{Courier.getSnapshot().credits} Credits, refused "{reasons(before)}"`)
end

root()
while not SyncGate.isOpen() or Courier.getSnapshot() == nil do
	task.wait()
end
task.wait(1)
local ok, message = xpcall(run, debug.traceback)
if not ok then
	check("client script ran to the end", false, message)
end
stop()
report:FireServer("done")
