--!strict
-- Phase 4 suite, server half: one courier of each side of the city on the ground between them.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "WORLD", scenes = "DIVIDE" })
-- Scenes, one or more with commas between them, played in this order by both clients together: see WorldClient.
-- `side` = "UPTOWN" makes both couriers of that side; without it there is one of each.
-- `half` is the length of a phase of gravity in seconds, 0 for the real clock. A scene says when it starts, and every wait
-- of one client for the other ends after a minute at the latest, with its name in the result.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "WORLD" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local ProfileService = require(town:WaitForChild("Profile"):WaitForChild("ProfileService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local ROLES = { "ABOVE", "BELOW", "LATE" }
local KEYS = { ABOVE = "User_1", BELOW = "User_2", LATE = "User_3" }
local PATIENCE = 60

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local measures: { [string]: any } = {}
local diary: { string } = {}
local began = os.clock()
local function check(id: string, name: string, pass: boolean, detail: string?)
	table.insert(checks, { id = id, name = name, pass = pass, detail = detail or "" })
	if not pass then
		table.insert(diary, string.format("%.0f s FAIL %s %s: %s", os.clock() - began, id, name, detail or ""))
	end
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

local folder = Instance.new("Folder")
folder.Name = "WorldTest"
folder:SetAttribute("Scenes", args.scenes or "DIVIDE")
folder:SetAttribute("Side", args.side) -- both couriers of this side of the city; nil is one of each
if args.side then -- the store of a session outlives a run: these are other people
	KEYS = { ABOVE = "User_11", BELOW = "User_12", LATE = "User_13" }
end
local signals = Instance.new("Folder")
signals.Name = "Signals"
signals.Parent = folder
folder:SetAttribute("Real", args.half == 0) -- the clock of the game, which no scene may set: every wait for a turn is longer
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
local ask = Instance.new("RemoteFunction")
ask.Name = "Ask"
ask.Parent = folder

local byRole: { [string]: Player } = {}
report.OnServerEvent:Connect(function(player, kind, a, b, c, d)
	local role = tostring(player:GetAttribute("TestRole"))
	if kind == "check" then
		check(a, `{role}: {b}`, c == true, tostring(d))
	elseif kind == "mark" then
		local signal = signals:FindFirstChild(`{role}_{a}`) or Instance.new("Configuration") -- one thing for each: the attributes of one instance have 1024 bytes
		signal.Name = `{role}_{a}`
		signal:SetAttribute("Value", if b == nil then true else b) -- a "no" is an answer too
		signal.Parent = signals
	elseif kind == "measure" then
		measures[a] = b
	elseif kind == "diary" then
		table.insert(diary, string.format("%.0f s %s %s", os.clock() - began, role, a))
		print(`[WORLD] {role} {a}`)
	elseif kind == "problem" then
		table.insert(problems, `{role}: {a}`)
	end
end)

local function rootOf(player: Player?): BasePart?
	return if player and player.Character then player.Character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- What a scene may ask of the server. Nothing here exists outside this suite.
local answers: { [string]: (player: Player, value: any) -> any } = {}
function answers.place(player, value)
	local root = rootOf(player)
	if root then
		root.CFrame = CFrame.new(value)
		root.AssemblyLinearVelocity = Vector3.zero
	end
end
function answers.truth(player)
	local root, account = rootOf(player), ProfileService.getAccount(player)
	return {
		snapshot = CourierService.getSnapshot(player),
		faction = account and account.faction,
		credits = account and account.credits,
		reputation = account and account.reputation,
		side = player:GetAttribute("Side"),
		position = root and root.Position,
		motion = root and root:GetAttribute("GT_State"),
		recoveries = root and root:GetAttribute("GT_RecoverCount"),
		group = root and root.CollisionGroup,
	}
end
function answers.die(player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Health = 0
	end
end
function answers.late()
	StudioTestService:AddPlayers(1)
end
function answers.stored(player)
	local raw = ProfileService.getStore().backend:read(KEYS[tostring(player:GetAttribute("TestRole"))])
	return raw and raw.data
end
function answers.clock(_, value)
	if args.half == 0 then
		return
	end
	dev:SetAttribute("DownSeconds", value.down)
	dev:SetAttribute("UpSeconds", value.up)
	dev:SetAttribute("Enabled", value.down > 0)
end
function answers.phase()
	return GravityState.resolve(time())
end
-- Scenes of later milestones bring their own questions (WorldHands).
local hands = script.Parent:FindFirstChild("WorldTestHands")
if hands then
	require(hands :: ModuleScript)(answers, check, byRole)
end
ask.OnServerInvoke = function(player: Player, what: string, value: any): any
	return if answers[what] then answers[what](player, value) else nil
end

local joined = 0
local function assignRole(player: Player)
	if player:GetAttribute("TestRole") then
		return
	end
	joined += 1
	byRole[ROLES[joined]] = player
	player:SetAttribute("TestRole", ROLES[joined])
end
ProfileService.setKeyOf(function(player: Player): string
	assignRole(player)
	return KEYS[tostring(player:GetAttribute("TestRole"))]
end)
Players.PlayerAdded:Connect(assignRole)
for _, player in Players:GetPlayers() do
	assignRole(player)
end

-- Every balance the server ever had, so that a double payment cannot hide.
local balances: { [string]: { number } } = { ABOVE = {}, BELOW = {}, LATE = {} }
RunService.PostSimulation:Connect(function()
	for role, player in byRole do
		local state = CourierService.getSnapshot(player)
		local list = balances[role]
		if state and list[#list] ~= state.credits then
			table.insert(list, state.credits)
		end
	end
end)

local half = args.half or 14
if half > 0 then
	dev:SetAttribute("DownSeconds", half)
	dev:SetAttribute("UpSeconds", half)
	dev:SetAttribute("Enabled", true)
end
folder.Parent = ReplicatedStorage

task.spawn(function()
	local limit = os.clock() + (args.seconds or 900)
	local quiet, last = os.clock(), 0
	while signals:FindFirstChild("ABOVE_end") == nil or (byRole.BELOW and byRole.BELOW.Parent and signals:FindFirstChild("BELOW_end") == nil) do
		local marks = #signals:GetChildren()
		if marks + #checks + #diary ~= last then
			quiet, last = os.clock(), marks + #checks + #diary
		end
		if os.clock() - quiet > PATIENCE * (if args.half == 0 then 4 else 1.5) or os.clock() > limit then
			check("SETUP", "the scenes ran to their end", false, `nothing was heard for {math.floor(os.clock() - quiet)} s; {table.concat(diary, " / ", math.max(1, #diary - 5))}`)
			break
		end
		task.wait(0.1)
	end
	for role, list in balances do
		measures[`balances.{role}`] = table.concat(list, " ")
	end
	local seen, said = {}, {}
	for _, problem in problems do
		if not seen[problem] then
			seen[problem] = true
			table.insert(said, problem)
		end
	end
	check("X01", "no error and no warning", #said == 0, table.concat(said, "; ", 1, math.min(5, #said)))
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = said, measures = measures, diary = diary })
end)
