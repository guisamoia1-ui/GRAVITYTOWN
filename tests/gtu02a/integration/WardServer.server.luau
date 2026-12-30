--!strict
-- Ward suite, server half. It knows no ward by name: every ward that a plan and a module make is tested the same way.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "WARD", ward = "ROOFLINE" })
-- COURIER does every contract of the ward on foot and through the air, following the streets the guide knows, while
-- gravity turns every `half` seconds (25 unless given). WANDERER is put on the floors of the ward one after the other and pushes
-- outwards, through the same turns. LATE joins at the end, straight into the ward.
-- Two to four minutes, by the length of the ward's work.
--   StudioTestService:ExecuteMultiplayerTestAsync(1, { suite = "TOUR" })
-- One courier walks from Dispatch to every ward that is open, one after the other, and back. About a minute for each ward.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "JOURNEY", gear = "BOTH" }) -- one buys, the other never does; with one client, gear = true or false
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "ROUTES" }) -- the special cargo, DOWN and UP, bare and with all equipment
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "ROUTES", cycle = true, only = "HARBOR_FLOUR" }) -- one of them under the real clock, by the guide and under cover
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "LINKS" }) -- every gate between two wards with each kind of cargo, while gravity turns
-- One courier starts with nothing and works up to the last licence under the real clock, buying equipment on the way or
-- (gear = false) never. Nothing is granted. Half an hour or more; the diary is in the result, line by line.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or (args.suite ~= "WARD" and args.suite ~= "TOUR" and args.suite ~= "JOURNEY" and args.suite ~= "ROUTES" and args.suite ~= "LINKS") then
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
local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("WorldRegistry"))
local Gear = require(GravityTown:WaitForChild("Gear"))
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local Licenses = require(GravityTown:WaitForChild("Licenses"))
local Quests = require(GravityTown:WaitForChild("Quests"))
local Wards = require(GravityTown:WaitForChild("Wards"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local side = args.faction or CityMap.regionOf(args.ward) or "UPTOWN"
local wardId = args.ward or (if side == "DOWNTOWN" then "TIN_BAZAAR" else "ROOFLINE")
local Ladder = Licenses.of(side)
local ward = assert(Wards.byId[wardId], `no ward {wardId}`)
local half = args.half or 25
local journey = args.suite == "JOURNEY"
local routes = args.suite == "ROUTES"
local links = args.suite == "LINKS"
local touring = args.suite == "TOUR" or journey
local ROLES = { "COURIER", "WANDERER", "LATE" }

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local measures: { [string]: any } = {}
local diary: { string } = {}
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
local only = Instance.new("StringValue") -- LINKS: these gates alone
only.Name = "Only"
only.Value = args.only or ""
only.Parent = folder
local jobs = Instance.new("StringValue") -- JOURNEY: only these contracts, one after the other, for `minutes`; an attribute holds 50 letters at most
jobs.Name = "Jobs"
jobs.Value = args.jobs or ""
jobs.Parent = folder
folder:SetAttribute("Minutes", args.minutes or 90)
folder:SetAttribute("Touring", touring)
folder:SetAttribute("Journey", journey)
folder:SetAttribute("Routes", routes)
folder:SetAttribute("Cycle", routes and args.cycle == true)
folder:SetAttribute("Links", links)
folder:SetAttribute("Gear", if args.gear == "BOTH" then "BOTH" else args.gear == true) -- BOTH: the first client buys, the second never does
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
	elseif kind == "journey" then
		table.insert(diary, `{role} | {a}`)
		print(`[JOURNEY] {role} | {a}`)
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
	elseif request == "checkpoints" then -- all of them: a client knows those of the far wards when it comes near
		local list = {}
		for _, checkpoint in WorldRegistry.getCheckpoints() do
			table.insert(list, checkpoint.part.Position)
		end
		return list
	elseif request == "everything" then -- all licences, and all equipment for whoever asks for it
		local account = ProfileService.getAccount(player)
		if account then
			for _, id in Ladder.Order do
				account.licenses[id] = os.time()
			end
			for _, id in if value then Gear.orderOf(side) else {} do
				account.upgrades[id] = true
			end
			ProfileService.changed(player)
		end
	elseif request == "phase" then
		return (GravityState.resolve(time()) :: any).phaseId
	elseif request == "quest" then -- what this quest asks for before it opens
		local account, quest = ProfileService.getAccount(player), Quests.List[value]
		if account and quest then
			if quest.needs.delivered then
				account.delivered[quest.needs.delivered] = math.max(1, account.delivered[quest.needs.delivered] or 0)
			end
			for _, other in Quests.before(value) do
				local before = Quests.List[other]
				account.flags[before.key] = #before.steps + 1
			end
		end
		return true
	elseif request == "license" then
		local account = ProfileService.getAccount(player)
		if account then
			-- The rank this ward's work asks for, with every rank below it: nobody can hold one without the others (GT-U06).
			local highest = 0
			for _, contract in ward.contracts do
				highest = math.max(highest, if contract.license then table.find(Ladder.Order, contract.license) :: number else 0)
			end
			for index = 1, highest do
				account.licenses[Ladder.Order[index]] = os.time()
			end
			ProfileService.changed(player)
			return true
		end
	end
	return nil
end

-- Where everybody was in the seconds before each recovery: a journey that ends well may still have holes.
local trails: { [string]: { string } } = { COURIER = {}, WANDERER = {}, LATE = {} }
local recoveries: { [string]: number } = {}
local lastStep = 0
RunService.PostSimulation:Connect(function()
	local step = os.clock() - lastStep > 0.25
	lastStep = if step then os.clock() else lastStep
	for role, player in byRole do
		local root, trail = rootOf(player), trails[role]
		if root == nil then
			continue
		end
		local count = root:GetAttribute("GT_RecoverCount") or 0
		if count > (recoveries[role] or 0) then
			local text = `RECOVERED {role} after {table.concat(trail, " ")}`
			table.insert(diary, text)
			print(`[JOURNEY] {text}`)
			table.clear(trail)
		end
		recoveries[role] = count
		if step then
			local at, state = root.Position, GravityState.resolve(time()) :: any
			table.insert(trail, string.format("(%.0f,%.0f,%.0f)%s%s", at.X, at.Y - 3, at.Z, string.sub(state.phaseId, 1, 1), string.sub(tostring(root:GetAttribute("GT_State")), 1, 1)))
			if #trail > 40 then
				table.remove(trail, 1)
			end
		end
	end
end)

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

local delivered: { { id: string, worth: number } } = {} -- contracts and quests, in the order they were paid

local function run()
	waitFor("COURIER/ready", 60)
	local alone = links and byRole.WANDERER == nil -- one client crosses with half the cargos
	if not alone and (not touring or args.gear == "BOTH") then
		waitFor("WANDERER/ready", 30)
	end
	task.wait(1)
	if links or (routes and args.cycle) then
		if links then
			dev:SetAttribute("DownSeconds", half)
			dev:SetAttribute("UpSeconds", half)
			dev:SetAttribute("Enabled", true)
		end
		folder:SetAttribute("Started", true)
		waitFor("COURIER/route", 2400)
		if not alone then
			waitFor("WANDERER/route", 900)
		end
		return
	end
	if routes then
		dev:SetAttribute("DownSeconds", 3000)
		dev:SetAttribute("UpSeconds", 3000)
		dev:SetAttribute("Enabled", true)
		task.wait(0.5)
		folder:SetAttribute("Started", true)
		for _, phase in { "DOWN", "UP" } do
			if phase == "UP" then
				dev:SetAttribute("DownSeconds", 2)
				task.wait(4)
			end
			folder:SetAttribute("Phase", phase)
			waitFor(`COURIER/{phase}`, 900)
			waitFor(`WANDERER/{phase}`, 300)
		end
		return
	end
	if not journey or args.half then -- a journey runs under the real clock unless it is told otherwise
		dev:SetAttribute("DownSeconds", half)
		dev:SetAttribute("UpSeconds", half)
		dev:SetAttribute("Enabled", true)
	end
	task.wait()
	folder:SetAttribute("Started", true)
	if journey then
		waitFor("COURIER/route", 5600)
		if args.gear == "BOTH" then
			waitFor("WANDERER/route", 1800)
		end
		return
	end
	if touring then
		waitFor("COURIER/route", 1800)
		check("T03", "nobody is paid for walking", table.concat(balances.COURIER, " ") == "0", table.concat(balances.COURIER, " "))
		return
	end
	waitFor("COURIER/route", 420)
	waitFor("WANDERER/route", 200)
	local expected = { "0" }
	local sum = 0
	for _, entry in delivered do
		sum += entry.worth
		table.insert(expected, tostring(sum))
	end
	check("W05", "COURIER was paid once for each delivery, and nothing else", table.concat(balances.COURIER, " ") == table.concat(expected, " "), `{table.concat(balances.COURIER, " ")}, expected {table.concat(expected, " ")}`)
	check("W05", "WANDERER, who carried nothing, was paid nothing", table.concat(balances.WANDERER, " ") == "0", table.concat(balances.WANDERER, " "))
	StudioTestService:AddPlayers(1)
	waitFor("LATE/route", 80)
end

report.OnServerEvent:Connect(function(player, kind, id, worth)
	if kind == "delivered" and player:GetAttribute("TestRole") == "COURIER" then
		table.insert(delivered, { id = id, worth = worth or Quests.List[id].credits })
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
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems, measures = measures, diary = diary })
end)
