--!strict
-- Ward suite, server half. It knows no ward by name: every ward that a plan and a module make is tested the same way.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "WARD", ward = "ROOFLINE" })
-- COURIER does every contract of the ward on foot and through the air, following the streets the guide knows, while
-- gravity turns every `half` seconds (25 unless given). WANDERER is put on the floors of the ward one after the other and pushes
-- outwards, through the same turns. LATE joins at the end, straight into the ward.
-- Two to four minutes, by the length of the ward's work.
--   StudioTestService:ExecuteMultiplayerTestAsync(1, { suite = "TOUR" })
-- One courier walks from Dispatch to every ward that is open, one after the other, and back. About a minute for each ward.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or (args.suite ~= "WARD" and args.suite ~= "TOUR") then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Server = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(Server:WaitForChild("CourierService"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local ProfileService = require(Server:WaitForChild("Profile"):WaitForChild("ProfileService"))
local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState"))
local Quests = require(GravityTown:WaitForChild("Quests"))
local Wards = require(GravityTown:WaitForChild("Wards"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local wardId = args.ward or "ROOFLINE"
local ward = assert(Wards.byId[wardId], `no ward {wardId}`)
local half = args.half or 25
local touring = args.suite == "TOUR"
local ROLES = { "COURIER", "WANDERER", "LATE" }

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
folder.Name = "WardTest"
folder:SetAttribute("Ward", wardId)
folder:SetAttribute("Only", args.only or "")
folder:SetAttribute("Touring", touring)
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
	elseif request == "phase" then
		return (GravityState.resolve(time()) :: any).phaseId
	elseif request == "quest" then -- what this quest asks for before it opens
		local account, quest = ProfileService.getAccount(player), Quests.List[value]
		if account and quest then
			if quest.needs.delivered then
				account.delivered[quest.needs.delivered] = math.max(1, account.delivered[quest.needs.delivered] or 0)
			end
			if quest.needs.quest then
				local before = Quests.List[quest.needs.quest]
				account.flags[before.key] = #before.steps + 1
			end
		end
		return true
	elseif request == "license" then
		local account = ProfileService.getAccount(player)
		if account then
			for _, contract in ward.contracts do
				if contract.license then
					account.licenses[contract.license] = os.time()
				end
			end
			ProfileService.changed(player)
			return true
		end
	end
	return nil
end

-- Every balance the server ever had, so that a double payment cannot hide.
local balances: { [string]: { number } } = { COURIER = {}, WANDERER = {}, LATE = {} }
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

local delivered: { string } = {} -- contracts and quests, in the order they were paid

local function run()
	waitFor("COURIER/ready", 60)
	if not touring then
		waitFor("WANDERER/ready", 30)
	end
	task.wait(1)
	dev:SetAttribute("DownSeconds", half)
	dev:SetAttribute("UpSeconds", half)
	dev:SetAttribute("Enabled", true)
	task.wait()
	folder:SetAttribute("Started", true)
	if touring then
		waitFor("COURIER/route", 1800)
		check("T03", "nobody is paid for walking", table.concat(balances.COURIER, " ") == "0", table.concat(balances.COURIER, " "))
		return
	end
	waitFor("COURIER/route", 420)
	waitFor("WANDERER/route", 200)
	local expected = { "0" }
	local sum = 0
	for _, id in delivered do
		local template = DeliveryConfig.Templates[id]
		if template then
			sum += template.credits
			table.insert(expected, tostring(sum))
		elseif Quests.List[id] then
			sum += Quests.List[id].credits
			table.insert(expected, tostring(sum))
		end
	end
	check("W05", "COURIER was paid once for each delivery, and nothing else", table.concat(balances.COURIER, " ") == table.concat(expected, " "), `{table.concat(balances.COURIER, " ")}, expected {table.concat(expected, " ")}`)
	check("W05", "WANDERER, who carried nothing, was paid nothing", table.concat(balances.WANDERER, " ") == "0", table.concat(balances.WANDERER, " "))
	StudioTestService:AddPlayers(1)
	waitFor("LATE/route", 80)
end

report.OnServerEvent:Connect(function(player, kind, id)
	if kind == "delivered" and player:GetAttribute("TestRole") == "COURIER" then
		table.insert(delivered, id)
	end
end)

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
