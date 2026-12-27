--!strict
-- Crowd suite, client half: see CrowdServer. It uses the stick and the button of a person.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild("CrowdTest", 5)
if folder == nil then
	return
end

local player = Players.LocalPlayer
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local scripts = player:WaitForChild("PlayerScripts")
local SyncGate = require(scripts:WaitForChild("GravityLabClient"):WaitForChild("SyncGate")) :: any
local town = scripts:WaitForChild("GravityTownClient")
local ContractBoard = require(town:WaitForChild("ContractBoard")) :: any
local ShiftGuide = require(town:WaitForChild("ShiftGuide")) :: any
local Vista = require(town:WaitForChild("Vista")) :: any

local function scripted(action: Instance): any
	local binding = Instance.new("InputBinding")
	binding.Name = "TestBinding"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	return binding
end
local move = scripted(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
local interact = scripted(GravityTown:WaitForChild("CourierContext"):WaitForChild("InteractAction"))

local function root(): BasePart
	return (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart") :: BasePart
end

ask.OnClientInvoke = function(kind: string, amount: number?): any
	if kind == "board" then
		interact:Fire(true)
		task.wait(0.08)
		interact:Fire(false)
		local untilAt = os.clock() + 1.5
		while not ContractBoard.isOpen() and os.clock() < untilAt do
			task.wait()
		end
		return ContractBoard.isOpen()
	elseif kind == "walk" and amount then
		local from, began = root().Position, os.clock()
		while from.X - root().Position.X < amount and os.clock() - began < 5 do
			local camera = workspace.CurrentCamera.CFrame
			local ahead, right = (camera.LookVector * Vector3.new(1, 0, 1)).Unit, (camera.RightVector * Vector3.new(1, 0, 1)).Unit
			move:Fire(Vector2.new((-Vector3.xAxis):Dot(right), (-Vector3.xAxis):Dot(ahead)))
			task.wait()
		end
		move:Fire(Vector2.zero)
		return os.clock() - began
	end
	return nil
end

root()
while not SyncGate.isOpen() do
	task.wait()
end
ShiftGuide.setSkipped(true)
task.wait(2)
Vista.cancel()
ask:InvokeServer()
