--!strict
-- Phase 3 suite, server half: two new couriers choose a side of the city, an old one is never asked, and one comes back.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "SIDES", faction = "ASK" })
--
--   BELOW     new. Tries to earn before the choice, sends nonsense, chooses Downtown while the store fails, tries again,
--             works the whole first shift, buys the first piece, dies once, leaves
--   ABOVE     new. Chooses Uptown and finds nothing of Downtown on offer
--   LEGACY    a profile as build L stored it (schema 2): not asked, nothing lost
--   RETURNED  BELOW again
-- The store is the in-memory one. About a minute and a half.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "SIDES" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local ProfileService = require(town:WaitForChild("Profile"):WaitForChild("ProfileService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local ROLES = { "BELOW", "ABOVE", "LEGACY", "RETURNED" }
local KEYS = { BELOW = "User_1", ABOVE = "User_2", LEGACY = "User_3", RETURNED = "User_1" }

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
folder.Name = "SidesTest"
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

local function backend(): any
	return ProfileService.getStore().backend
end
local function rootOf(player: Player?): BasePart?
	return if player and player.Character then player.Character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

ask.OnServerInvoke = function(player: Player, what: string, value: any): any
	local root = rootOf(player)
	if what == "place" and root then
		root.CFrame = CFrame.new(value)
		root.AssemblyLinearVelocity = Vector3.zero
	elseif what == "truth" then
		local account = ProfileService.getAccount(player)
		local raw = backend():read(KEYS[tostring(player:GetAttribute("TestRole"))])
		return {
			snapshot = CourierService.getSnapshot(player),
			faction = account and account.faction,
			credits = account and account.credits,
			save = ProfileService.getState(player),
			stored = raw and raw.data.factionId,
			storedReputation = raw and raw.data.reputation,
			schema = raw and raw.schema,
			character = player.Character ~= nil,
			side = player:GetAttribute("Side"),
			position = root and root.Position,
			motion = root and root:GetAttribute("GT_State"),
		}
	elseif what == "faults" then -- the next requests of the store fail, or none any more
		local faults = backend().faults
		table.clear(faults)
		for _ = 1, value do
			table.insert(faults, "BEFORE")
		end
	elseif what == "die" and player.Character then
		(player.Character:FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	end
	return nil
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
backend():write("User_3", {
	schema = 2, revision = 12, savedAt = 1,
	data = {
		credits = 1770, reputation = { UPTOWN = 41 }, upgrades = { MK2 = true }, loadout = { CONTROL = "MK2" }, deliveries = 21, delivered = { LOCAL = 3, TOWER = 2, PRODUCE = 4, UPPER = 2, RETURN = 2 },
		lastPaid = {}, licenses = { CERTIFIED = 5, GARDEN_RUNNER = 6 }, lessons = { CLIP = true }, flags = {}, shiftSkipped = false, receipts = {},
	},
})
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
	dev:SetAttribute("DownSeconds", 14)
	dev:SetAttribute("UpSeconds", 14)
	dev:SetAttribute("Enabled", true)
	waitFor("BELOW/ready", 60)
	waitFor("ABOVE/ready", 30)
	folder:SetAttribute("Started", true)
	waitFor("BELOW/chosen", 40)
	folder:SetAttribute("Turn", "ABOVE")
	waitFor("ABOVE/route", 60)
	waitFor("BELOW/route", 150)
	local leaving = byRole.BELOW
	folder:SetAttribute("Leave", true)
	local deadline = os.clock() + 15
	while leaving.Parent and os.clock() < deadline do
		task.wait(0.05)
	end
	StudioTestService:AddPlayers(1)
	waitFor("LEGACY/route", 60)
	StudioTestService:AddPlayers(1)
	waitFor("RETURNED/route", 60)
	local old = backend():read("User_3")
	local kept = old.data.factionId == "UPTOWN" and old.data.credits == 1770 and old.data.reputation.UPTOWN == 41 and old.data.licenses.GARDEN_RUNNER == 6 and old.data.upgrades.MK2 == true
	check("S09", "the old profile is stored with everything it had, whichever version it is in", kept, `schema {old.schema}`)
end

task.spawn(function()
	local ok, message = xpcall(run, debug.traceback)
	if not ok then
		check("SETUP", "suite ran to the end", false, message)
	end
	local seen, said = {}, {}
	for _, problem in problems do -- the same one may come with every frame
		if not seen[problem] then
			seen[problem] = true
			table.insert(said, problem)
		end
	end
	problems = said
	local wrong = {}
	for _, problem in problems do
		if not string.find(problem, "simulated failure", 1, true) then
			table.insert(wrong, problem)
		end
	end
	check("S11", "no error and no warning but the one that was asked for", #wrong == 0, table.concat(wrong, "; ", 1, math.min(5, #wrong)))
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems, measures = measures })
end)
