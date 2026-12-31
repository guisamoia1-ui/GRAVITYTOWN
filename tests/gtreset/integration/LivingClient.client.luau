--!strict
-- GT-RESET-03 living island suite, client half: does what the server half asks, through the remote and the view of the game
-- itself, and says what stands in the chamber of the Institute on this screen.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("LivingTest", 5)
if folder == nil then
	return
end
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Do") :: RemoteFunction
local request = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local town = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("GravityTownClient")
local Courier = require(town:WaitForChild("Courier")) :: any
local SessionModules = require(town:WaitForChild("SessionModules")) :: any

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
	elseif what == "NOTES" then
		local list = told
		told = {}
		return list
	elseif what == "VIEW" then
		local seen = Courier.view() -- nothing for a moment while an avatar is made
		local snapshot = if seen then seen.snapshot else nil
		local field = if snapshot then snapshot.field else {}
		return { session = field.session, training = field.training, pulse = field.pulse }
	elseif what == "CHAMBER" then
		local mode, pieces, kept = SessionModules.census()
		local solid, shadows, lamps = 0, 0, 0
		local shelf = workspace:FindFirstChild("SessionModules")
		for _, item in if shelf then shelf:GetDescendants() else {} do
			if item:IsA("BasePart") then
				solid += if item.CanCollide or item.CanTouch or item.CanQuery then 1 else 0
				shadows += if item.CastShadow then 1 else 0
			elseif item:IsA("PointLight") then
				lamps += if item.Enabled then 1 else 0
				shadows += if item.Shadows then 1 else 0
			end
		end
		return { mode = mode or "", pieces = pieces, kept = kept, solid = solid, shadows = shadows, lamps = lamps }
	end
	return nil
end
report.OnClientEvent:Connect(function(what)
	if what == "LEAVE" then
		StudioTestService:LeaveTest()
	end
end)
report:FireServer("ready")
