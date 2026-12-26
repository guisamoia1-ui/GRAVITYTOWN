--!strict
-- GT-004-U suite, server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "GT004U" })
-- ROOKIE follows the first shift from the welcome to the ring of the square. VETERAN skips it, works, resumes it, goes to
-- Roof 7 before the shift asks for it and loses the avatar there. LATE joins in the middle, on a client that cannot
-- draw the art. Takes about a minute and a half.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "GT004U" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local clockSnapshot = ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("ClockSnapshot")
local request = GravityTown:WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local CourierService = require(ServerScriptService:WaitForChild("GravityTownServer"):WaitForChild("CourierService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local DOWN_SECONDS, UP_SECONDS = 30, 22
local ROLES = { "ROOKIE", "VETERAN", "LATE" }
-- SHIFT, since GT-005, only tells the server to remember that the player skipped or resumed the guide.
local KNOWN_REQUESTS = { SYNC = true, ACCEPT = true, PICK_UP = true, DELIVER = true, SHIFT = true }

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local measures: { [string]: any } = {}
local function check(id: string, name: string, pass: boolean, detail: string?)
	table.insert(checks, { id = id, name = name, pass = pass, detail = detail or "" })
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

local folder = Instance.new("Folder")
folder.Name = "GT004UTest"
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
local ask = Instance.new("RemoteFunction")
ask.Name = "Ask"
ask.Parent = folder

local byRole: { [string]: Player } = {}
local done: { [string]: boolean } = {}
report.OnServerEvent:Connect(function(player, kind, a, b, c, d)
	local role = tostring(player:GetAttribute("TestRole"))
	if kind == "check" then
		check(a, `{role}: {b}`, c == true, tostring(d))
	elseif kind == "done" then
		done[`{role}/{a}`] = true
	elseif kind == "measure" then
		measures[`{role} {a}`] = b
	elseif kind == "problem" then
		table.insert(problems, `{role}: {a}`)
	end
end)

ask.OnServerInvoke = function(player: Player, what: string): any
	if what == "kill" and player.Character then
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	elseif what == "truth" then
		return CourierService.getSnapshot(player)
	end
	return nil
end

-- Everything the clients ask of the server: the shift itself must never ask for anything.
local asked: { [string]: { [string]: number } } = { ROOKIE = {}, VETERAN = {}, LATE = {} }
request.OnServerEvent:Connect(function(player, action)
	local list = asked[tostring(player:GetAttribute("TestRole"))]
	if list then
		list[tostring(action)] = (list[tostring(action)] or 0) + 1
	end
end)

local balances: { [string]: { number } } = { ROOKIE = {}, VETERAN = {}, LATE = {} }
RunService.PostSimulation:Connect(function()
	for role, player in byRole do
		local state = CourierService.getSnapshot(player)
		local list = balances[role]
		if state and list[#list] ~= state.credits then
			table.insert(list, state.credits)
		end
	end
end)

local joined = 0
local function assignRole(player: Player)
	joined += 1
	byRole[ROLES[joined]] = player
	player:SetAttribute("TestRole", ROLES[joined])
end
Players.PlayerAdded:Connect(assignRole)
for _, player in Players:GetPlayers() do
	assignRole(player)
end
folder.Parent = ReplicatedStorage

local function waitFor(key: string, seconds: number)
	local deadline = os.clock() + seconds
	while not done[key] do
		if os.clock() > deadline then
			check("SETUP", `"{key}" in time`, false, `within {seconds} s`)
			return
		end
		task.wait(0.1)
	end
end

local function run()
	waitFor("ROOKIE/ready", 60)
	waitFor("VETERAN/ready", 30)
	dev:SetAttribute("DownSeconds", DOWN_SECONDS)
	dev:SetAttribute("UpSeconds", UP_SECONDS)
	dev:SetAttribute("Enabled", true)
	task.wait()
	local startedAt = (clockSnapshot:GetAttribute("PhaseEndsAt") :: number) - DOWN_SECONDS
	folder:SetAttribute("DownSeconds", DOWN_SECONDS)
	folder:SetAttribute("UpSeconds", UP_SECONDS)
	folder:SetAttribute("StartedAt", startedAt)
	waitFor("ROOKIE/route", 80)
	GravityTown:SetAttribute("PlainTown", true) -- read by a client when it starts: only LATE sees it
	StudioTestService:AddPlayers(1)
	waitFor("VETERAN/route", 60)
	waitFor("LATE/route", 60)

	local phaseId = clockSnapshot:GetAttribute("PhaseId") :: number
	local expected = startedAt + math.ceil(phaseId / 2) * DOWN_SECONDS + math.floor(phaseId / 2) * UP_SECONDS
	local ends = clockSnapshot:GetAttribute("PhaseEndsAt") :: number
	check("S07", "the clock of the town was never stopped, sped up or restarted for anybody", phaseId >= 2 and math.abs(ends - expected) < 0.1, string.format("phase %d ends %.2f s from the plan", phaseId, ends - expected))
	for role, wanted in { ROOKIE = "0 100 220", VETERAN = "0 100 240", LATE = "0 100" } do
		local got = table.concat(balances[role], " ")
		check("S06", `{role} was paid once for each delivery and nothing for the lessons`, got == wanted, got)
	end
	local strange = {}
	for role, list in asked do
		for action, count in list do
			if not KNOWN_REQUESTS[action] then
				table.insert(strange, `{role} {action} x{count}`)
			end
		end
	end
	check("S06", "the shift asks nothing of the server but to remember that it was skipped", #strange == 0, table.concat(strange, ", "))
end

task.spawn(function()
	local ok, message = xpcall(run, debug.traceback)
	if not ok then
		check("SETUP", "suite ran to the end", false, message)
	end
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems, measures = measures })
end)
