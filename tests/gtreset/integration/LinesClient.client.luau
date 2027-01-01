--!strict
-- GT-M03-S02 SkyLine suite, client half: presses the real actions of the game when the server half asks for it.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("LinesTest", 5)
if folder == nil then
	return
end
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Do") :: RemoteFunction
local player = Players.LocalPlayer
local PlayerInput = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Simulation"):WaitForChild("PlayerInput"))
local walking = player:WaitForChild("InputContexts"):WaitForChild("CharacterContext")

LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local hands: { [string]: any } = {}
local function hand(action: string): any
	local binding = hands[action]
	if binding == nil then
		binding = Instance.new("InputBinding")
		binding.Name = "TestBinding"
		binding.Type = Enum.InputBindingType.Scriptable
		local context = if action == "JumpAction" or action == "MoveAction" then walking else player:WaitForChild(PlayerInput.CONTEXT_NAME)
		binding.Parent = context:WaitForChild(action)
		hands[action] = binding
		task.wait(0.4)
	end
	return binding
end

local steer: any = 0
RunService.PreSimulation:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if steer == 0 or not (root and root:IsA("BasePart")) then
		return
	end
	local way = root:GetAttribute("GT_AirVelocity")
	if root:GetAttribute("GT_State") ~= "GLIDING" or typeof(way) ~= "Vector3" or way.Magnitude < 1 then
		if steer ~= "BACK" then
			hand("MoveAction"):Fire(Vector2.zero)
		end
		return
	end
	local want = if steer == "BACK" then (player:GetAttribute("TestBack") or -way.Unit) :: Vector3 else way.Unit:Cross(Vector3.yAxis) * steer
	if steer == "BACK" and player:GetAttribute("TestBack") == nil then
		player:SetAttribute("TestBack", want)
	end
	local camera = workspace.CurrentCamera.CFrame
	local flat = Vector3.new(1, 0, 1)
	hand("MoveAction"):Fire(Vector2.new(want:Dot((camera.RightVector * flat).Unit), want:Dot((camera.LookVector * flat).Unit)))
end)

ask.OnClientInvoke = function(what: string, value: any): any
	if what == "PRESS" then
		local binding = hand(value)
		binding:Fire(true)
		task.wait(0.25) -- a window in the background draws few frames
		binding:Fire(false)
	elseif what == "STEER" then
		player:SetAttribute("TestBack", nil)
		hand("MoveAction")
		steer = value
		if value == 0 then
			hand("MoveAction"):Fire(Vector2.zero)
		end
	elseif what == "LOOK" then
		local root = (player.Character :: Model):WaitForChild("HumanoidRootPart") :: BasePart
		local camera = workspace.CurrentCamera
		local eye = root.Position + Vector3.new(0, 1.5, 0)
		local way = (value - eye).Unit
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(eye - way * 9, eye)
		task.wait(0.25)
		task.delay(1, function()
			camera.CameraType = Enum.CameraType.Custom
		end)
	end
	return nil
end
report.OnClientEvent:Connect(function(what)
	if what == "LEAVE" then
		StudioTestService:LeaveTest()
	end
end)
if not player.Character then
	player.CharacterAdded:Wait()
end
-- Three Studios share one computer while they build the city: a press counts from when this window runs evenly again (that no
-- press is lost to a player who walks in while it is being built is asked by the ENTRY suite).
local even, until_ = 0, os.clock() + 60
while even < 45 and os.clock() < until_ do
	even = if RunService.PreSimulation:Wait() < 0.1 then even + 1 else 0
end
report:FireServer("ready")
