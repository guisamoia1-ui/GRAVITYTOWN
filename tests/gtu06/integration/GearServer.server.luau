--!strict
-- GT-U06 suite, server half: equipment and the kinds of cargo, with real clients and the real counters.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "GTU06" })
--
--   COURIER   arrives with a profile exactly as build J stored it, buys all six pieces, uses them, is reset, leaves
--   RIVAL     has nothing: every request that would give it something is refused. Then it is given all of it and breaks a
--             fragile cargo, carries a heavy one and an express, in time and late. Sees what COURIER wears
--   LATE      joins afterwards and sees it too
--   RETURNED  COURIER again
-- The store is the in-memory one. About two minutes.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "GTU06" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Gear = require(GravityTown:WaitForChild("Gear"))
local GearStats = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GearStats"))
local Licenses = require(GravityTown:WaitForChild("Licenses"))
local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local LandingWatch = require(town:WaitForChild("LandingWatch"))
local ProfileService = require(town:WaitForChild("Profile"):WaitForChild("ProfileService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local ROLES = { "COURIER", "RIVAL", "LATE", "RETURNED" }
local KEYS = { COURIER = "User_1", RIVAL = "User_2", LATE = "User_3", RETURNED = "User_1" }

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
folder.Name = "GTU06Test"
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

ask.OnServerInvoke = function(player: Player, what: string, value: any): any
	local root = rootOf(player)
	if what == "place" and root then
		root.CFrame = CFrame.new(value)
		root.AssemblyLinearVelocity = Vector3.zero
	elseif what == "truth" and root then
		return { state = CourierService.getSnapshot(player), stats = GearStats.read(root), motion = root:GetAttribute("GT_State"), recoverCount = root:GetAttribute("GT_RecoverCount"), position = root.Position }
	elseif what == "reset" then
		player:LoadCharacterAsync()
	elseif what == "express" then -- only this session's copy, so that nobody has to wait for minutes
		DeliveryConfig.Templates.SKY_LETTER.express = value
	elseif what == "grant" then -- everything owned, nothing worn: the cargo part needs it and the gear part has proved the way there
		local account = ProfileService.getAccount(player)
		if account then
			for _, id in Licenses.Order do
				account.licenses[id] = os.time()
			end
			for _, id in Gear.Order do
				account.upgrades[id] = true
			end
			ProfileService.changed(player)
		end
	elseif what == "nets" then
		local nets, hard = 0, {}
		for _, part in workspace:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide and string.find(string.lower(part.Name), "net$") then
				nets += 1
				if not LandingWatch.isSoft(part, part.Position) then
					table.insert(hard, part:GetFullName())
				end
			end
		end
		return { nets = nets, hard = hard }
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

-- What build J would have stored for somebody who had done nearly everything: schema 1, no loadout, one licence.
local delivered = {}
for id in DeliveryConfig.Templates do
	delivered[id] = 1
end
(ProfileService.getStore().backend :: any):write("User_1", {
	schema = 1, revision = 40, savedAt = 1,
	data = {
		credits = 9000, reputation = { UPTOWN = 120 }, upgrades = { MK2 = true }, deliveries = 56, delivered = delivered,
		lastPaid = {}, licenses = { CERTIFIED = 5 }, lessons = {}, flags = {}, shiftSkipped = true, receipts = {},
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
	dev:SetAttribute("DownSeconds", 16)
	dev:SetAttribute("UpSeconds", 16)
	dev:SetAttribute("Enabled", true)
	waitFor("COURIER/ready", 60)
	waitFor("RIVAL/ready", 30)
	folder:SetAttribute("Started", true)
	waitFor("COURIER/dressed", 200)
	folder:SetAttribute("Dressed", true)
	StudioTestService:AddPlayers(1)
	waitFor("LATE/route", 80)
	waitFor("COURIER/route", 60)
	waitFor("RIVAL/route", 120)
	local leaving = byRole.COURIER
	folder:SetAttribute("Leave", true)
	local deadline = os.clock() + 15
	while leaving.Parent and os.clock() < deadline do
		task.wait(0.05)
	end
	task.wait(1)
	local raw = (ProfileService.getStore().backend :: any):read("User_1")
	check("G09", "the stored profile is of this version and holds the loadout", raw.schema == 3 and raw.data.factionId == "UPTOWN" and raw.data.loadout.CONTROL == "MK3" and raw.data.loadout.CORE == "WINDRUNNER" and raw.data.upgrades.MK2 == true, `schema {raw.schema}`)
	StudioTestService:AddPlayers(1)
	waitFor("RETURNED/route", 80)
	-- Nobody's equipment may weigh, collide or catch a ray.
	local bad, rigs = {}, 0
	for _, player in Players:GetPlayers() do
		for _, item in if player.Character then player.Character:GetDescendants() else {} do
			if item:HasTag("CourierGear") then
				rigs += 1
				for _, part in item:GetDescendants() do
					if part:IsA("BasePart") and (part.CanCollide or part.CanQuery or part.CanTouch or not part.Massless) then
						table.insert(bad, part:GetFullName())
					end
				end
			end
		end
	end
	check("G10", "no piece collides, weighs or catches a ray", rigs > 0 and #bad == 0, `{rigs} rigs; {table.concat(bad, ", ")}`)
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
