--!strict
-- GT-RESET-01 return suite, server half: a newcomer is lifted, dies, leaves in the middle and comes back, brings somebody
-- home and finishes, while another player looks on and asks for things that are not theirs.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "RETURN" })
-- The first step is really gone through. The steps between it and the rescue have suites and drives of their own, so the
-- number of the step is set here. The client half is that of the party suite. The store is the in-memory one: it proves the
-- game's side of saving, not Roblox's data stores. One to two minutes: the fall at the end waits for gravity DOWN.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "RETURN" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local ProfileService = require(town:WaitForChild("Profile"):WaitForChild("ProfileService"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AscensionRules = require(GravityTown:WaitForChild("AscensionRules"))
local RescueRules = require(GravityTown:WaitForChild("RescueRules"))
local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState"))

local HIP = Vector3.new(0, 3, 0)
local ROLES = { "NEWCOMER", "WITNESS", "RETURNED" }
local KEYS = { NEWCOMER = "User_1", WITNESS = "User_2", RETURNED = "User_1" }

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local function check(id: string, name: string, pass: any, detail: any?)
	table.insert(checks, { id = id, name = name, pass = pass and true or false, detail = tostring(detail or "") })
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

local folder = Instance.new("Folder")
folder.Name = "PartyTest"
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
local ask = Instance.new("RemoteFunction")
ask.Name = "Do"
ask.Parent = folder
local ready: { [Player]: boolean } = {}
report.OnServerEvent:Connect(function(player, kind, what)
	if kind == "ready" then
		ready[player] = true
	elseif kind == "problem" then
		table.insert(problems, `client: {what}`)
	end
end)

local joined, byRole = 0, {} :: { [string]: Player }
local function assignRole(player: Player)
	if player:GetAttribute("TestRole") == nil then
		joined += 1
		byRole[ROLES[joined]] = player
		player:SetAttribute("TestRole", ROLES[joined])
	end
end
ProfileService.setKeyOf(function(player: Player): string
	assignRole(player)
	return KEYS[tostring(player:GetAttribute("TestRole"))]
end)
Players.PlayerAdded:Connect(assignRole)
for _, player in Players:GetPlayers() do
	assignRole(player)
end
folder.Parent = ReplicatedStorage

local function send(player: Player, action: any, id: any?): string
	return ask:InvokeClient(player, "SEND", action, id)
end
local function view(player: Player): any
	return ask:InvokeClient(player, "VIEW")
end
local function count(player: Player, kind: string, event: string): number
	local found = 0
	for _, note in ask:InvokeClient(player, "NOTES") do
		found += if note.kind == kind and (event == "" or note.event == event) then 1 else 0
	end
	return found
end
local function waitUntil(seconds: number, isSo: () -> any): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if isSo() then
			return true
		end
		task.wait(0.05)
	end
	return false
end
local function root(player: Player): BasePart
	return (player.Character :: Model):WaitForChild("HumanoidRootPart") :: BasePart
end
local function place(player: Player, point: Vector3)
	local part = root(player)
	part.CFrame = CFrame.new(point + HIP)
	part.AssemblyLinearVelocity = Vector3.zero
end
local function accountOf(player: Player): any
	return CourierService.accountOf(player)
end
local function stored(role: string): any
	return ProfileService.getStore().backend:read(KEYS[role])
end
local function backOf(player: Player): boolean -- is somebody on their back?
	for _, part in (player.Character :: Model):GetChildren() do
		if part:IsA("Model") and string.find(part.Name, "Citizen", 1, true) then
			return true
		end
	end
	return false
end

local function run()
	check("SETUP", "two players are here", waitUntil(60, function()
		return byRole.NEWCOMER and byRole.WITNESS and ready[byRole.NEWCOMER] and ready[byRole.WITNESS] and accountOf(byRole.NEWCOMER) and accountOf(byRole.WITNESS)
	end))
	local a, b = byRole.NEWCOMER, byRole.WITNESS
	task.wait(1.5)

	-- Somebody new ----------------------------------------------------------------------------------------------------------
	local seen = view(a).ascension
	check("R01", "a newcomer begins with the first step and without a tool", seen and seen.id == "LIFT" and not a:GetAttribute("CanDash") and not a:GetAttribute("CanHook"), seen and seen.id)
	check("R02", "they stand on the first square", AscensionRules.isOnPlaza(root(a).Position), root(a).Position)
	local refused = {}
	for _, try in { { "TRIALS", "" }, { "TRAIN", "FLIGHT" }, { "GUARDIAN", "SOLO" }, { "CARRY", "WEST" }, { "CARRY_LEAVE", "" } } do
		local answer = send(a, try[1], try[2])
		if answer == "" then
			table.insert(refused, `{try[1]} went through`)
		end
	end
	send(a, "STRIKE")
	check("R03", "nothing is given to whoever only asks for it from the square", #refused == 0 and accountOf(a).credits == 0 and (accountOf(a).flags[AscensionRules.KEY] or 0) == 0, table.concat(refused, "; "))

	-- Lifted ----------------------------------------------------------------------------------------------------------------
	count(a, "", "")
	place(a, (AscensionRules.Steps[1].marks[1] :: any).at)
	local highest = 0
	local lifted = waitUntil(25, function()
		highest = math.max(highest, root(a).Position.Y - 123)
		return (accountOf(a).flags[AscensionRules.KEY] or 0) >= 1
	end)
	check("R04", "the personal turn lifts them and sets them down again", lifted and highest > 8, string.format("%.1f studs up", highest))
	task.wait(0.4)
	check("R05", "the dash is theirs after it, told once, and not the hook", a:GetAttribute("CanDash") == true and not a:GetAttribute("CanHook") and count(a, "ASCENSION", "STEP") == 1)
	check("R06", "the other one was not touched by any of it", (accountOf(b).flags[AscensionRules.KEY] or 0) == 0 and not b:GetAttribute("CanDash") and root(b).Position.Y < 130, root(b).Position)
	check("R07", "it is stored", waitUntil(4, function()
		return (stored("NEWCOMER").data.flags or {})[AscensionRules.KEY] == 1
	end))

	-- Death -----------------------------------------------------------------------------------------------------------------
	local first = a.Character
	;((first :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	local back = waitUntil(15, function()
		return a.Character and a.Character ~= first and a.Character:FindFirstChild("HumanoidRootPart") and CourierService.avatarOf(a)
	end)
	task.wait(1)
	check("R08", "after a death they stand up on safe ground with what they had", back and a:GetAttribute("CanDash") == true and view(a).ascension.id == "DASH" and root(a).Position.Y > 100, root(a).Position)

	-- Somebody to bring home, and gone with them ------------------------------------------------------------------------------
	for _, player in { a, b } do
		accountOf(player).flags[AscensionRules.KEY] = 5
		accountOf(player).flags[AscensionRules.DASH], accountOf(player).flags[AscensionRules.HOOK] = 1, 1
		ProfileService.changed(player, true)
	end
	local west, north = RescueRules.Places[1], RescueRules.Places[2]
	place(a, west.at + Vector3.new(3, 0, 0))
	place(b, west.at + Vector3.new(-3, 0, 0))
	task.wait(1.2)
	check("R09", "somebody in need is taken on the back", send(a, "CARRY", west.id) == "" and waitUntil(2, function()
		return CourierService.isFree(a) == false
	end))
	check("R10", "nobody else can take the same person", send(b, "CARRY", west.id) == "NOT_READY")
	check("R11", "and nobody carries two", send(a, "CARRY", north.id) ~= "")
	report:FireClient(a, "LEAVE")
	local gone = waitUntil(15, function()
		return a.Parent == nil
	end)
	task.wait(2.6)
	check("R12", "whoever leaves gives them back to the ruin, for others to help", gone and send(b, "CARRY", west.id) == "" and backOf(b))

	-- Back again --------------------------------------------------------------------------------------------------------------
	StudioTestService:AddPlayers(1)
	local returned = waitUntil(45, function()
		local c = byRole.RETURNED
		return c and ready[c] and accountOf(c) and CourierService.avatarOf(c)
	end)
	check("R13", "the same account comes back", returned)
	local c = byRole.RETURNED
	task.wait(1.5)
	check("R14", "with its step and both tools, and nobody on the back", view(c).ascension.id == "RESCUE" and c:GetAttribute("CanDash") == true and c:GetAttribute("CanHook") == true and not backOf(c) and accountOf(c).credits == 0, view(c).ascension.id)

	-- A death on the way --------------------------------------------------------------------------------------------------------
	local way = RescueRules.Shelter + Vector3.new(-16, 0, -14)
	place(b, west.at + Vector3.new(4, 0, 6))
	task.wait(1)
	local before = b.Character
	;((before :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	waitUntil(15, function()
		return b.Character and b.Character ~= before and CourierService.avatarOf(b)
	end)
	task.wait(1)
	local rescue = view(b).rescue
	check("R15", "whoever dies finds them where both last stood", rescue and rescue.waiting == west.id and (rescue.at - west.at).Magnitude < 12, rescue and rescue.at)

	-- Home, once ---------------------------------------------------------------------------------------------------------------
	place(c, north.at + Vector3.new(3, 0, 0))
	task.wait(1.2)
	count(c, "", "")
	local taken = send(c, "CARRY", north.id)
	place(c, way)
	task.wait(0.8)
	local early = accountOf(c).credits
	place(c, RescueRules.Shelter)
	local home = waitUntil(6, function()
		return accountOf(c).flags[AscensionRules.KEY] == 6
	end)
	task.wait(0.6)
	local paid = accountOf(c).credits
	check("R16", "at the shelter, and only there, the rescue counts and pays once", taken == "" and home and early == 0 and paid > 0 and count(c, "RECEIPT", "") == 1 and not backOf(c), `{early} then {paid} Credits`)
	place(c, west.at)
	task.wait(0.6)
	place(c, RescueRules.Shelter)
	task.wait(1)
	check("R17", "walking in again pays nothing", accountOf(c).credits == paid)

	-- The last look -------------------------------------------------------------------------------------------------------------
	check("R18", "the trials are not opened from afar", send(c, "TRIALS") == "WRONG_PLACE")
	place(c, (AscensionRules.Steps[7].at :: Vector3) + Vector3.new(0, 0, 4))
	task.wait(1)
	send(c, "TRIALS")
	task.wait(0.6)
	local over = accountOf(c).credits
	send(c, "TRIALS")
	task.wait(0.6)
	check("R19", "the First Ascension ends with one receipt", view(c).ascension.id == "DONE" and over > paid and accountOf(c).credits == over, `{paid} then {over} Credits`)
	check("R20", "and all of it is stored", waitUntil(4, function()
		local data = stored("RETURNED").data
		return data.credits == over and data.flags[AscensionRules.KEY] == 7
	end))

	-- Over the edge -------------------------------------------------------------------------------------------------------------
	local off = Vector3.new(0, 153, -420) -- over the bay, just past the northern rim of Orbit Square: nothing below
	local below = workspace:Raycast(off, Vector3.new(0, -400, 0))
	waitUntil(75, function() -- in the other half of the cycle one rises from here instead of falling
		local clock = GravityState.resolve(time())
		return clock ~= nil and clock.phase == "DOWN" and clock.remaining > 24
	end)
	place(c, off)
	local lowest = math.huge
	local caught = waitUntil(20, function()
		local at = root(c).Position
		lowest = math.min(lowest, at.Y)
		return lowest < 100 and at.Y > 110 and root(c):GetAttribute("GT_State") == "GROUNDED"
	end)
	check("R21", "whoever falls off the island is brought back to firm ground", below == nil and caught, `nothing below {below == nil}, fell to {math.round(lowest)}, stands at {root(c).Position}`)
end

task.spawn(function()
	local ok, message = xpcall(run, debug.traceback)
	if not ok then
		check("SETUP", "suite ran to the end", false, message)
	end
	local seen, wrong = {}, {}
	for _, problem in problems do
		if not seen[problem] then
			seen[problem] = true
			table.insert(wrong, problem)
		end
	end
	check("R99", "no error and no warning", #wrong == 0, table.concat(wrong, "; ", 1, math.min(5, #wrong)))
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = wrong })
end)
