--!strict
-- GT-M03-S04 suite, client half: asks through the remote of the game, and says what was told and what is drawn on this screen.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild("StonesTest", 5)
if folder == nil then
	return
end
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Do") :: RemoteFunction
local request = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local town = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("GravityTownClient")
local Courier = require(town:WaitForChild("Courier")) :: any

LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local told: { [string]: number } = {}
local refusals: { string } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	elseif type(data) == "table" and data.id then
		local key = `{kind} {data.id}`
		told[key] = (told[key] or 0) + 1
	end
end)

ask.OnClientInvoke = function(what: string, action: any, id: any): any
	if what == "SEND" then
		local since = #refusals
		request:FireServer(action, id)
		local deadline = os.clock() + 0.7
		while #refusals == since and os.clock() < deadline do
			task.wait()
		end
		return refusals[since + 1] or ""
	elseif what == "TOLD" then
		return told[`{action} {id}`] or 0
	elseif what == "LIGHT" then
		local seen = { orbits = 0, gold = 0, hoops = 0, solid = 0 }
		local shelf = workspace:FindFirstChild("OrbitStones")
		for _, rig in if shelf then shelf:GetChildren() else {} do
			local part = rig:FindFirstChildWhichIsA("BasePart")
			if part and rig.Name == "OrbitEcho" then
				seen.orbits += 1
				seen.gold += if part.Color.R > part.Color.B then 1 else 0
			elseif part then
				seen.hoops += 1
			end
			for _, piece in rig:GetChildren() do
				seen.solid += if piece:IsA("BasePart") and (piece.CanCollide or piece.CanQuery or piece.CanTouch) then 1 else 0
			end
		end
		return seen
	end
	return nil
end
report:FireServer("ready")
