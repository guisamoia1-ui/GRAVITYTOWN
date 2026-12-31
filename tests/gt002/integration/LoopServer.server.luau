--!strict
-- GT-002 delivery suite, server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "GT002LOOP" })
-- COURIER plays the whole loop through the real interface while RIVAL sends forged and repeated requests; LATE joins
-- while RIVAL carries a cargo, and RIVAL then disconnects with it. Takes about a minute and a half.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "GT002LOOP" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab.GravityConfig)
local clockSnapshot = GravityLab:WaitForChild("ClockSnapshot")
local CourierService = require(ServerScriptService:WaitForChild("GravityTownServer"):WaitForChild("CourierService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local DOWN_SECONDS, UP_SECONDS = 12, 9
local ROLES = { "COURIER", "RIVAL", "LATE" }
Players.RespawnTime = 1.5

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
folder.Name = "GT002LoopTest"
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

local function rootOf(player: Player): BasePart?
	return if player.Character then player.Character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

local function countNamed(character: Model?, name: string): number
	local count = 0
	for _, child in if character then character:GetChildren() else {} do
		count += if child.Name == name then 1 else 0
	end
	return count
end

ask.OnServerInvoke = function(player: Player, request: string, value: any): any
	local root = rootOf(player)
	if request == "kill" then
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	elseif request == "truth" then
		local target = if value then byRole[value] else player
		local targetRoot = if target then rootOf(target) else nil
		return {
			state = if target then CourierService.getSnapshot(target) else nil,
			airControl = if targetRoot then targetRoot.Parent:GetAttribute("GT_AirControl") else nil,
			at = if targetRoot then `{targetRoot.Position}, {targetRoot:GetAttribute("GT_State")}` else "nowhere",
			cargo = if target then countNamed(target.Character, "CarriedCargo") else 0,
			wrists = if target then countNamed(target.Character, "GravityControllerMkII") else 0,
		}
	end
	return nil
end

-- Observers: every change of balance, and the steering of each free flight with and without the Mk II ---------------

local balances: { [string]: { number } } = { COURIER = {}, RIVAL = {}, LATE = {} }
local WINDOW = 18
local steering: { [string]: { samples: { any }, values: { number }, speed: number } } = {}
local mostCargo = 0

RunService.PostSimulation:Connect(function()
	for role, player in byRole do
		local state = CourierService.getSnapshot(player)
		local list = balances[role]
		if state and list[#list] ~= state.credits then
			table.insert(list, state.credits)
		end
		mostCargo = math.max(mostCargo, countNamed(player.Character, "CarriedCargo"))
		local root = rootOf(player)
		if root and state then
			local key = if state.upgrades.MK2 then "with" else "without"
			local entry = steering[`{role}/{key}`] or { samples = {}, values = {}, speed = 0 }
			steering[`{role}/{key}`] = entry
			local y = root.Position.Y
			if root:GetAttribute("GT_State") ~= "FREE" or y < 8 or y > 55 then
				table.clear(entry.samples)
			else
				local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
				entry.speed = math.max(entry.speed, velocity.Magnitude)
				table.insert(entry.samples, { velocity = velocity, at = time() })
				if #entry.samples > WINDOW + 1 then
					table.remove(entry.samples, 1)
				end
				if #entry.samples == WINDOW + 1 then
					local first, last = entry.samples[1], entry.samples[WINDOW + 1]
					local change = last.velocity - first.velocity
					if change.Magnitude > 12 then -- the stick is pushing all the way through the window
						table.insert(entry.values, change.Magnitude / (last.at - first.at))
					end
				end
			end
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
Players.PlayerRemoving:Connect(function(player)
	local role = player:GetAttribute("TestRole")
	if type(role) == "string" then
		byRole[role] = nil
	end
end)
folder.Parent = ReplicatedStorage

local function waitFor(key: string, seconds: number): boolean
	local deadline = os.clock() + seconds
	while not done[key] do
		if os.clock() > deadline then
			check("SETUP", `"{key}" in time`, false, `within {seconds} s`)
			return false
		end
		task.wait(0.1)
	end
	return true
end

local function run()
	waitFor("COURIER/ready", 60)
	waitFor("RIVAL/ready", 30)
	task.wait(1)
	dev:SetAttribute("DownSeconds", DOWN_SECONDS)
	dev:SetAttribute("UpSeconds", UP_SECONDS)
	dev:SetAttribute("Enabled", true)
	task.wait()
	folder:SetAttribute("DownSeconds", DOWN_SECONDS)
	folder:SetAttribute("UpSeconds", UP_SECONDS)
	folder:SetAttribute("StartedAt", (clockSnapshot:GetAttribute("PhaseEndsAt") :: number) - DOWN_SECONDS)

	waitFor("COURIER/route", 75)
	waitFor("RIVAL/route", 40)
	check("D01", "COURIER's balance only moved by its three deliveries and one purchase", table.concat(balances.COURIER, " ") == "0 100 240 380 80", table.concat(balances.COURIER, " "))
	check("D03", "RIVAL's balance only moved by its two deliveries", table.concat(balances.RIVAL, " ") == "0 100 240", table.concat(balances.RIVAL, " "))
	check("D04", "nobody ever carried two cargos", mostCargo == 1, `{mostCargo} at most`)

	-- Late join while RIVAL waits on the upper dock with a cargo
	dev:SetAttribute("DownSeconds", 70)
	StudioTestService:AddPlayers(1)
	waitFor("LATE/route", 50)
	local rival = byRole.RIVAL
	folder:SetAttribute("RivalMayLeave", true)
	-- Under simulated delay the goodbye dies with the client's process, and the server only notices the silence.
	local deadline = os.clock() + (if rival and rival:GetNetworkPing() > 0.08 then 60 else 15)
	while rival and rival.Parent and os.clock() < deadline do
		task.wait(0.1)
	end
	task.wait(0.5)
	check("D05", "a courier who left with a cargo leaves nothing behind", rival ~= nil and rival.Parent == nil and CourierService.getSnapshot(rival) == nil
		and countNamed(rival.Character, "CarriedCargo") == 0, `left={rival ~= nil and rival.Parent == nil}`)
	check("D05", "and was not paid for it", table.concat(balances.RIVAL, " ") == "0 100 240", table.concat(balances.RIVAL, " "))

	-- D11
	local function sustained(key: string): (number, number, number)
		local entry = steering[key]
		if entry == nil or #entry.values == 0 then
			return 0, 0, 0
		end
		table.sort(entry.values)
		return entry.values[math.ceil(#entry.values / 2)], entry.speed, #entry.values
	end
	local base, baseSpeed, baseCount = sustained("COURIER/without")
	local with, withSpeed, withCount = sustained("COURIER/with")
	local motion = GravityConfig.Motion
	local gain = with / math.max(base, 0.01)
	check("D11", "Mk II steers about 15% harder in the air", gain > 1.08 and gain < 1.22,
		string.format("median over 0.3 s: %.1f -> %.1f studs/s2 (x%.3f), %d and %d windows", base, with, gain, baseCount, withCount))
	check("D11", "the air speed limit is the same", withSpeed <= motion.AirSpeed + 1 and baseSpeed <= motion.AirSpeed + 1,
		string.format("fastest %.1f with, %.1f without, limit %.0f", withSpeed, baseSpeed, motion.AirSpeed))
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
