--!strict
-- Early-press suite (GT-U07-N2), server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(1, { suite = "EARLY" })
-- One courier asks for things while still running up to the counter, as on a slow network, where the server sees an avatar
-- some studs behind its owner. Takes about half a minute.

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
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local TIME_LIMIT = 90
local dev = ServerStorage:WaitForChild("GravityLabDev")
dev:SetAttribute("DownSeconds", 600) -- no turn in between
dev:SetAttribute("Enabled", true)

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

local finished = false
local folder = Instance.new("Folder")
folder.Name = "EarlyTest"
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
report.OnServerEvent:Connect(function(_, kind, name, pass, detail)
	if kind == "check" then
		table.insert(checks, { id = "N02", name = tostring(name), pass = pass == true, detail = tostring(detail) })
	elseif kind == "problem" then
		table.insert(problems, tostring(name))
	elseif kind == "done" then
		finished = true
	end
end)
folder.Parent = ReplicatedStorage

task.spawn(function()
	local deadline = os.clock() + TIME_LIMIT
	while not finished and os.clock() < deadline do
		task.wait(0.1)
	end
	if not finished then
		table.insert(checks, { id = "SETUP", name = "suite ran to the end", pass = false, detail = `within {TIME_LIMIT} s` })
	end
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems, measures = {} })
end)
