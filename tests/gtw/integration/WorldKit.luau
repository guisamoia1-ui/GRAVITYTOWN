--!strict
-- WorldKit: what the scenes of WorldClient share. Work goes through the requests of the game; only where a step starts is
-- set by the server.

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local player = Players.LocalPlayer
local town = player:WaitForChild("PlayerScripts"):WaitForChild("GravityTownClient")
local ChoiceScreen = require(town:WaitForChild("ChoiceScreen")) :: any
local Courier = require(town:WaitForChild("Courier")) :: any

local folder = ReplicatedStorage:WaitForChild("WorldTest")
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local request = GravityTown:WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent

local T = {}
T.HIP = Vector3.new(0, 3, 0)
T.Courier = Courier
T.player = player
T.town = town
T.refusals = {} :: { string }
T.answers = {} :: { { action: string, reason: string } }
T.states = 0
T.slow = if folder:GetAttribute("Real") then 4 else 1
T.receipts = {} :: { any }
T.notices = {} :: { { kind: string, data: any, at: number } }

-- A stick that only this suite moves.
local moveBinding: any = Instance.new("InputBinding")
moveBinding.Name = "TestBinding"
moveBinding.Type = Enum.InputBindingType.Scriptable
moveBinding.Parent = player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction")
local function push(direction: Vector3)
	local camera, flat = workspace.CurrentCamera.CFrame, direction * Vector3.new(1, 0, 1)
	if flat.Magnitude < 0.01 then
		moveBinding:Fire(Vector2.zero)
		return
	end
	local forward, right = (camera.LookVector * Vector3.new(1, 0, 1)).Unit, (camera.RightVector * Vector3.new(1, 0, 1)).Unit
	moveBinding:Fire(Vector2.new(flat.Unit:Dot(right), flat.Unit:Dot(forward)))
end

local role = player:GetAttribute("TestRole")
while role == nil do
	task.wait()
	role = player:GetAttribute("TestRole")
end
T.role = role :: string
T.other = if role == "ABOVE" then "BELOW" else "ABOVE"
T.side = folder:GetAttribute("Side") or (if role == "BELOW" then "DOWNTOWN" else "UPTOWN")

LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)
local stateEvent = GravityTown.Net:WaitForChild("State") :: RemoteEvent
stateEvent.OnClientEvent:Connect(function()
	T.states += 1
end)
Courier.onNotice(function(kind: string, data: any)
	table.insert(T.notices, { kind = kind, data = data, at = os.clock() })
	if kind == "REFUSED" then
		table.insert(T.refusals, data.reason)
		table.insert(T.answers, { action = data.action, reason = data.reason })
	elseif kind == "RECEIPT" then
		table.insert(T.receipts, data)
	end
end)

function T.check(id: string, name: string, pass: any, detail: any?)
	report:FireServer("check", id, name, pass and true or false, tostring(if detail == nil then "" else detail))
end
function T.say(text: string)
	report:FireServer("diary", text)
end
function T.measure(name: string, value: any)
	report:FireServer("measure", name, value)
end
function T.ask(what: string, value: any?): any
	return ask:InvokeServer(what, value)
end
function T.until_(seconds: number, ready: () -> any): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if ready() then
			return true
		end
		task.wait()
	end
	return false
end

-- Marks: how the two clients wait for each other.
-- Signals between the clients. They belong to the scene that is played: two scenes may use the same word.
T.scene = ""
local function signal(name: string): string
	return if T.scene == "" then name else `{T.scene}.{name}`
end
function T.mark(name: string, value: any?)
	report:FireServer("mark", signal(name), value)
end
function T.heard(key: string): any
	local came = folder:WaitForChild("Signals"):FindFirstChild(key)
	return came and came:GetAttribute("Value")
end
function T.await(name: string, seconds: number?): any
	local key = `{T.other}_{signal(name)}`
	local limit = (seconds or 60) * T.slow
	local came = T.until_(limit, function()
		return T.heard(key) ~= nil
	end)
	if not came then
		T.check("SETUP", `"{T.other} {name}" in time`, false, `within {limit} s`)
	end
	return T.heard(key)
end
function T.meet(name: string, seconds: number?)
	T.mark(name)
	T.await(name, seconds)
end

function T.root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end
function T.humanoid(): Humanoid
	return (player.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
end
function T.motion(): string
	return tostring(T.root():GetAttribute("GT_State"))
end
function T.place(point: Vector3): boolean
	T.ask("place", point)
	return T.until_(2.5, function()
		return (T.root().Position - point).Magnitude < 6
	end) and T.until_(3, function()
		return T.motion() == "GROUNDED"
	end)
end
-- Dies, and waits for the new avatar to stand.
function T.die(): boolean
	local old = player.Character
	T.ask("die")
	return T.until_(15, function()
		local new = player.Character
		local humanoid = if new and new ~= old then new:FindFirstChildOfClass("Humanoid") else nil
		return humanoid ~= nil and humanoid.Health > 0 and (new :: Model):FindFirstChild("HumanoidRootPart") ~= nil and T.motion() == "GROUNDED"
	end)
end
-- When the field last said this to this courier.
function T.told(key: string): number?
	for index = #T.notices, 1, -1 do
		local notice = T.notices[index]
		if notice.kind == "FIELD" and notice.data.key == key then
			return notice.at
		end
	end
	return nil
end
function T.at(terminal: string): Vector3
	T.until_(20, function() -- the world arrives piece by piece
		return Terminals.getPart(terminal) ~= nil
	end)
	return (Terminals.getPart(terminal) :: BasePart).Position + T.HIP
end
-- Walks towards a point in a straight line. Returns whether it came within `near`.
function T.walk(point: Vector3, seconds: number, near: number?): boolean
	local reached = false
	local deadline = os.clock() + seconds
	while os.clock() < deadline and not reached do
		local offset = (point - T.root().Position) * Vector3.new(1, 0, 1)
		reached = offset.Magnitude < (near or 3)
		push(if reached then Vector3.zero else offset.Unit)
		RunService.PreRender:Wait()
	end
	push(Vector3.zero)
	return reached
end

-- The refusal of this very request, or "". Every answer ends with a state, and a refusal comes before it: a state that
-- belongs to something else is told apart by waiting a moment longer.
function T.send(action: string, id: any): string
	local since, states = #T.answers, T.states
	request:FireServer(action, id)
	local function refusal(): string?
		for index = since + 1, #T.answers do
			if T.answers[index].action == action then
				return T.answers[index].reason
			end
		end
		return nil
	end
	T.until_(4, function()
		return refusal() ~= nil or T.states > states
	end)
	T.until_(0.5, function()
		return refusal() ~= nil
	end)
	return refusal() or ""
end
function T.fire(action: string, id: any?)
	request:FireServer(action, id)
end
function T.snapshot(): any
	return Courier.getSnapshot()
end
function T.contract(): any
	local snapshot = Courier.getSnapshot()
	return snapshot and snapshot.contract
end
function T.status(status: string?, seconds: number?): boolean
	return T.until_(seconds or 2.5, function()
		local contract = T.contract()
		return (if contract then contract.status else nil) == status
	end)
end
function T.phase(): any
	return GravityState.resolve(time())
end
function T.awaitPhase(phase: string, seconds: number, left: number?)
	T.until_(seconds * T.slow, function()
		local clock = T.phase()
		return clock and clock.phase == phase and clock.remaining > (left or 0)
	end)
end
-- Takes a contract where it starts, and holds it.
function T.take(id: string): any
	T.place(T.at(DeliveryConfig.Templates[id].origin))
	T.until_(40, function() -- some orders come once in each phase
		request:FireServer("ACCEPT", id)
		return T.status("ACCEPTED", 0.8)
	end)
	local contract = T.contract()
	if contract then
		request:FireServer("PICK_UP", contract.id)
		T.status("IN_TRANSIT")
	end
	return contract
end
-- The whole of it, delivered three times over. Returns whether exactly its pay came.
function T.work(id: string): boolean
	local template, before = DeliveryConfig.Templates[id], T.snapshot()
	local contract = T.take(id)
	if contract == nil then
		return false
	end
	T.place(T.at(template.destination))
	for _ = 1, 3 do
		request:FireServer("DELIVER", contract.id)
	end
	T.status(nil)
	task.wait(0.4)
	local after = T.snapshot()
	return after.credits == before.credits + template.credits and after.reputation == before.reputation + template.reputation
end

-- A new courier chooses a side; then the home ward is there.
function T.arrive()
	T.until_(30, function()
		return Courier.getSave().choice == "OPEN" or Courier.getSnapshot() ~= nil
	end)
	if Courier.getSnapshot() == nil then
		ChoiceScreen.pick(T.side)
		ChoiceScreen.join()
	end
	T.check("A01", `a new courier of {T.side} arrives`, T.until_(25, function()
		return Courier.getSnapshot() ~= nil and player.Character and player:GetAttribute("Side") == T.side
	end), player:GetAttribute("Side"))
	T.until_(10, function()
		return T.motion() == "GROUNDED"
	end)
	-- Whoever has just chosen Downtown sees the fall. Until it is over the camera is not theirs, and neither is the avatar.
	local Descent = require(T.town:WaitForChild("Descent")) :: any
	if T.side == "DOWNTOWN" and T.until_(2, Descent.isPlaying) then
		local before = T.root().Position
		for _ = 1, 30 do
			push(Vector3.xAxis)
			task.wait()
		end
		push(Vector3.zero)
		T.check("A02", "nobody walks blindly while the fall is shown", (T.root().Position - before).Magnitude < 1, (T.root().Position - before).Magnitude)
		Descent.skip()
		T.check("A02", "the fall can be skipped, and gives the camera back", T.until_(20, function()
			return not Descent.isPlaying() and workspace.CurrentCamera.CameraType == Enum.CameraType.Custom
		end), workspace.CurrentCamera.CameraType)
		local from = T.root().Position
		T.check("A02", "and the avatar", T.until_(3, function()
			push(-Vector3.xAxis)
			return (T.root().Position - from).Magnitude > 3
		end))
		push(Vector3.zero)
	end
	if T.role ~= "LATE" then
		T.meet("arrived", 60)
	end
end

return T
