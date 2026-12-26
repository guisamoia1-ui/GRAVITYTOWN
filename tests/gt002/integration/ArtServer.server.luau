--!strict
-- GT-002 art suite, server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "GT002ART" })
-- Checks that every client draws all the art, that the boards agree with the HUD through a flip, and
-- that the carried pieces show the right owner and leave nothing behind. A third client joins in the middle.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "GT002ART" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local CargoArt = require(ServerScriptService:WaitForChild("GravityTownServer"):WaitForChild("CargoArt"))

local dev = ServerStorage:WaitForChild("GravityLabDev")
dev:SetAttribute("DownSeconds", 14)
dev:SetAttribute("UpSeconds", 14)
dev:SetAttribute("Enabled", true)

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local function check(id: string, name: string, pass: boolean, detail: string?)
	table.insert(checks, { id = id, name = name, pass = pass, detail = detail or "" })
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

local folder = Instance.new("Folder")
folder.Name = "GT002ArtTest"
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
folder.Parent = ReplicatedStorage

local done: { [Player]: { [string]: boolean } } = {}
report.OnServerEvent:Connect(function(player, kind, a, b, c, d)
	if kind == "check" then
		check(a, `{player.Name}: {b}`, c == true, tostring(d))
	elseif kind == "done" then
		done[player] = done[player] or {}
		done[player][a] = true
	elseif kind == "problem" then
		table.insert(problems, `{player.Name}: {a}`)
	end
end)

local function waitFor(step: string, count: number, seconds: number): boolean
	local deadline = os.clock() + seconds
	repeat
		local ready = 0
		for _, steps in done do
			ready += if steps[step] then 1 else 0
		end
		if ready >= count then
			return true
		end
		task.wait(0.1)
	until os.clock() > deadline
	check("SETUP", `{count} clients finished "{step}"`, false, `within {seconds} s`)
	return false
end

local function give(player: Player, assetName: string, label: string?, state: any): Model
	local character = player.Character or player.CharacterAdded:Wait()
	local torso = character:WaitForChild("UpperTorso") :: BasePart
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local before = root.AssemblyMass
	local cargo = CargoArt.newCarry(assetName, torso.Size, label)
	CargoArt.attach(torso, cargo)
	CargoArt.setLockState(cargo, state)
	check("A04", `{player.Name}: {assetName} adds no mass`, math.abs(root.AssemblyMass - before) < 1e-3, `{before} -> {root.AssemblyMass}`)
	return cargo
end

local function run()
	while #Players:GetPlayers() < 2 do
		task.wait()
	end
	waitFor("art", 2, 40)

	local list = Players:GetPlayers()
	local first = give(list[1], "CargoBoxRoof7", nil, "LOCKED")
	local second = give(list[2], "CrateMedium", "MARA'S", "OPEN")
	local states = { [list[1].Name] = "LOCKED", [list[2].Name] = "OPEN" }
	report:FireAllClients("cargo", states)
	waitFor("cargo", 2, 15)

	StudioTestService:AddPlayers(1)
	waitFor("art", 3, 40) -- the late client draws the same art, and the cargo that was there before it
	for _, player in Players:GetPlayers() do
		if not table.find(list, player) then
			report:FireClient(player, "cargo", states)
		end
	end
	waitFor("cargo", 3, 15)
	first:Destroy()
	second:Destroy()
	task.wait(1)
	report:FireAllClients("empty")
	waitFor("empty", 3, 15)
	waitFor("boards", 3, 45)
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
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems })
end)
