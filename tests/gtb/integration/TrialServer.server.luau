--!strict
-- Trial suite (GT-B02 / T2.A-X, C), server half: whoever leaves in the middle of the Courier's Trial goes on where they were.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "TRIAL", faction = "ASK", trial = true })
-- The store is the in-memory one: it proves the game's side of saving, not Roblox's data stores.
--
--   FIRST    a new courier: four beats, one answer, and gone with the crate in hand
--   VETERAN  a courier from before the trial existed: must see neither trial nor choice
--   AGAIN    FIRST again: the other six beats, and gone before choosing
--   CHOOSER  FIRST again: the choice at once, takes Downtown and sees the fall
--   LAST     FIRST again: straight into Downtown, without trial, choice or fall
-- About two minutes.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "TRIAL" then
	return
end

local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local ProfileService = require(town:WaitForChild("Profile"):WaitForChild("ProfileService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")
dev:SetAttribute("DownSeconds", 300) -- gravity stays DOWN: this suite is about what is kept
dev:SetAttribute("Enabled", true)

local ROLES = { "FIRST", "VETERAN", "AGAIN", "CHOOSER", "LAST" }
local KEYS = { FIRST = "User_1", AGAIN = "User_1", CHOOSER = "User_1", LAST = "User_1", VETERAN = "User_2" }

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
folder.Name = "TrialTest"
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
	elseif kind == "problem" then
		table.insert(problems, `{role}: {a}`)
	end
end)
-- The way between the beats is walked in other tests. Here the server puts the avatar there, and the game's own rules decide.
ask.OnServerInvoke = function(player: Player, what: string, value: any): any
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if what == "place" and root then
		root.CFrame = CFrame.new(value)
		root.AssemblyLinearVelocity = Vector3.zero
		return true
	end
	return nil
end

local function backend(): any
	return ProfileService.getStore().backend
end
local function stored(role: string): any
	return backend():read(KEYS[role])
end

local joined = 0
local function assignRole(player: Player)
	if player:GetAttribute("TestRole") then
		return
	end
	joined += 1
	local role = ROLES[joined]
	byRole[role] = player
	player:SetAttribute("TestRole", role)
	if role == "VETERAN" then
		backend():write(KEYS.VETERAN, {
			schema = 1, revision = 8, savedAt = 1,
			data = {
				credits = 290, reputation = { UPTOWN = 6 }, upgrades = {}, deliveries = 3, delivered = { UPPER = 1, RETURN = 1, TOWER = 1 },
				lastPaid = {}, licenses = {}, lessons = { CLIP = true }, shiftSkipped = true, receipts = {},
			},
		})
	end
end
ProfileService.setKeyOf(function(player: Player): string
	assignRole(player)
	return KEYS[tostring(player:GetAttribute("TestRole"))]
end)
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
-- Gone, and the last save is through: its lock is free.
local function waitGone(role: string)
	local deadline = os.clock() + 20
	while byRole[role] and byRole[role].Parent and os.clock() < deadline do
		task.wait(0.05)
	end
	while (stored(role) == nil or stored(role).session ~= nil) and os.clock() < deadline do
		task.wait(0.05)
	end
end
local function flagsOf(role: string): string
	local record = stored(role)
	return if record then `{HttpService:JSONEncode(record.data.flags or {})}, side {record.data.factionId}, {record.data.credits} Credits` else "nothing stored"
end

task.spawn(function()
	waitFor("VETERAN/done", 90)
	waitFor("FIRST/done", 90)
	waitGone("FIRST")
	local data = (stored("FIRST") or { data = { flags = {} } }).data
	check("R01", "four beats and one answer are stored, no side and no money", data.flags.TRIAL == 4 and data.flags.TRIAL_1 == 2 and data.factionId == nil and data.credits == 0, flagsOf("FIRST"))

	StudioTestService:AddPlayers(1)
	waitFor("AGAIN/done", 100)
	waitGone("AGAIN")
	data = stored("AGAIN").data
	check("R02", "the whole trial is stored, still without a side", data.flags.TRIAL == 10 and data.flags.TRIAL_2 == 2 and data.flags.TRIAL_3 == 1 and data.factionId == nil and data.credits == 0, flagsOf("AGAIN"))

	StudioTestService:AddPlayers(1)
	waitFor("CHOOSER/done", 100)
	waitGone("CHOOSER")
	data = stored("CHOOSER").data
	check("R03", "the side is stored, and the trial paid nothing", data.factionId == "DOWNTOWN" and data.credits == 0, flagsOf("CHOOSER"))

	StudioTestService:AddPlayers(1)
	waitFor("LAST/done", 100)

	local failed = 0
	for _, one in checks do
		failed += if one.pass then 0 else 1
	end
	if #problems > 0 then
		failed += 1
		table.insert(checks, { id = "X01", name = "no error and no warning", pass = false, detail = table.concat(problems, " | ") })
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems, measures = {} })
end)
