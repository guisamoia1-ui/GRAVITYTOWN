--!strict
-- GT-RESET-01 party suite, client half: does what the server half asks, through the remote and the view of the game itself.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("PartyTest", 5)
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

local told: { { kind: string, event: string } } = {}
local refusals: { string } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	else
		table.insert(told, { kind = kind, event = if type(data) == "table" and data.event then data.event else "" })
	end
end)

ask.OnClientInvoke = function(what: string, action: any, id: any): any
	if what == "SEND" then
		local since = #refusals
		request:FireServer(action, if id == nil then "" else id) -- as Courier.request does
		local deadline = os.clock() + 0.7
		while #refusals == since and os.clock() < deadline do
			task.wait()
		end
		return refusals[since + 1] or ""
	elseif what == "STRIKE" then
		request:FireServer("STRIKE", "")
	elseif what == "NOTES" then
		local list = told
		told = {}
		return list
	elseif what == "VIEW" then
		local snapshot = Courier.view().snapshot
		local field = snapshot and snapshot.field or {}
		return { party = field.party, encounter = field.encounter, ascension = field.ascension, rescue = field.rescue }
	end
	return nil
end
report.OnClientEvent:Connect(function(what)
	if what == "LEAVE" then
		StudioTestService:LeaveTest()
	end
end)
report:FireServer("ready")
