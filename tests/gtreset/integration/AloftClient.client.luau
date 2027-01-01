--!strict
-- GT-M03-S06.1 suite, client half: asks through the remote of the game, presses its inputs, and keeps what was told.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild("AloftTest", 5)
if folder == nil then
	return
end
local player = Players.LocalPlayer
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Do") :: RemoteFunction
local request = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local PlayerInput = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Simulation"):WaitForChild("PlayerInput")) :: any
local town = player:WaitForChild("PlayerScripts"):WaitForChild("GravityTownClient")
local Courier = require(town:WaitForChild("Courier")) :: any

LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local told: { [string]: any } = {}
local refusals: { string } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	elseif type(data) == "table" and data.event then
		told[`{kind} {data.event}`] = data
	end
end)

local hands: { [string]: any } = {}
local function hand(action: string): any
	local binding = hands[action]
	if binding == nil then
		binding = Instance.new("InputBinding")
		binding.Name = "TestBinding"
		binding.Type = Enum.InputBindingType.Scriptable
		binding.Parent = player:WaitForChild(PlayerInput.CONTEXT_NAME):WaitForChild(action)
		hands[action] = binding
		task.wait(0.4)
	end
	return binding
end

ask.OnClientInvoke = function(what: string, action: any, id: any): any
	if what == "SEND" then
		local since = #refusals
		request:FireServer(action, id)
		local deadline = os.clock() + 1.6 -- a request from a place the server has not seen yet waits there first
		while #refusals == since and os.clock() < deadline do
			task.wait()
		end
		return refusals[since + 1] or ""
	elseif what == "STRIKE" then
		request:FireServer("STRIKE", "")
	elseif what == "TOLD" then
		return told[`{action} {id}`]
	elseif what == "PRESS" then
		local binding = hand(action)
		binding:Fire(true)
		task.wait(0.25) -- a window in the background draws few frames
		binding:Fire(false)
	elseif what == "LOOK" then
		hand("AnchorAction")
		local root = (player.Character :: Model):WaitForChild("HumanoidRootPart") :: BasePart
		local camera = workspace.CurrentCamera
		local eye = root.Position + Vector3.new(0, 1.5, 0)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(eye - (action - eye).Unit * 9, eye)
		task.wait(0.25)
		task.delay(1.2, function()
			camera.CameraType = Enum.CameraType.Custom
		end)
	end
	return nil
end
if not player.Character then
	player.CharacterAdded:Wait()
end
report:FireServer("ready")
