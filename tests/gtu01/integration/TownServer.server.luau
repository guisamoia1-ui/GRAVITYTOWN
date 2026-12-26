--!strict
-- GT-U01 suite, server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "GTU01" })
-- WALKER carries the two new contracts through the block, one in the open in DOWN and one under the roofs in UP.
-- FLYER holds a ring of the square through the flip, rises into the net, falls back and visits the lookout. LATE joins
-- and reads the tower's clock. Takes about a minute and a quarter.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "GTU01" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local clockSnapshot = ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("ClockSnapshot")
local CourierService = require(ServerScriptService:WaitForChild("GravityTownServer"):WaitForChild("CourierService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local DOWN_SECONDS, UP_SECONDS = 18, 20
local ROLES = { "WALKER", "FLYER", "LATE" }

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
folder.Name = "GTU01Test"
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
		measures[a] = b
	elseif kind == "problem" then
		table.insert(problems, `{role}: {a}`)
	end
end)

local function rootOf(player: Player?): BasePart?
	return if player and player.Character then player.Character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

ask.OnServerInvoke = function(player: Player, request: string, value: any): any
	local root = rootOf(player)
	if request == "place" and root then
		root.CFrame = CFrame.new(value)
		root.AssemblyLinearVelocity = Vector3.zero
	elseif request == "truth" and root then
		return {
			position = root.Position,
			state = root:GetAttribute("GT_State"),
			recoverCount = root:GetAttribute("GT_RecoverCount"),
			courier = CourierService.getSnapshot(player),
		}
	end
	return nil
end

local balances: { [string]: { number } } = { WALKER = {}, FLYER = {}, LATE = {} }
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
	waitFor("WALKER/ready", 60)
	waitFor("FLYER/ready", 30)
	task.wait(1)
	dev:SetAttribute("DownSeconds", DOWN_SECONDS)
	dev:SetAttribute("UpSeconds", UP_SECONDS)
	dev:SetAttribute("Enabled", true)
	task.wait()
	folder:SetAttribute("DownSeconds", DOWN_SECONDS)
	folder:SetAttribute("UpSeconds", UP_SECONDS)
	folder:SetAttribute("StartedAt", (clockSnapshot:GetAttribute("PhaseEndsAt") :: number) - DOWN_SECONDS)
	waitFor("WALKER/route", 90)
	waitFor("FLYER/route", 60)
	check("U03", "WALKER was paid once for each delivery", table.concat(balances.WALKER, " ") == "0 120 240", table.concat(balances.WALKER, " "))
	check("U03", "FLYER, who carried nothing, was paid nothing", table.concat(balances.FLYER, " ") == "0", table.concat(balances.FLYER, " "))
	StudioTestService:AddPlayers(1)
	waitFor("LATE/route", 50)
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
