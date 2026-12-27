--!strict
-- Crowd suite, server half: two couriers who want the same place at the same time.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "CROWD" })
-- FIRST and SECOND are put on the same spot of a counter, then one walks through the other in the street, then one falls on
-- the other. About 25 seconds.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "CROWD" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local COUNTER = Vector3.new(0.5, 3.2, -5) -- in front of Dispatch
local STREET = Vector3.new(-20, 3.2, 0) -- the middle of the first street
local BEFORE = Vector3.new(-10, 3.2, 0)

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

ServerStorage:WaitForChild("GravityLabDev"):SetAttribute("DownSeconds", 200) -- gravity stays DOWN for the whole suite

local folder = Instance.new("Folder")
folder.Name = "CrowdTest"
local ask = Instance.new("RemoteFunction")
ask.Name = "Ask"
ask.Parent = folder
folder.Parent = ReplicatedStorage

local ready: { [Player]: boolean } = {}
ask.OnServerInvoke = function(player: Player)
	ready[player] = true
	return nil
end

local function rootOf(player: Player): BasePart
	return (player.Character :: Model):WaitForChild("HumanoidRootPart") :: BasePart
end

local function put(player: Player, place: Vector3)
	local root = rootOf(player)
	root.CFrame = CFrame.lookAt(place, place - Vector3.xAxis)
	root.AssemblyLinearVelocity = Vector3.zero
end

local function flat(offset: Vector3): number
	return (offset * Vector3.new(1, 0, 1)).Magnitude
end

local function standing(player: Player, place: Vector3): (boolean, string)
	local root = rootOf(player)
	local state = tostring(root:GetAttribute("GT_State"))
	return state == "GROUNDED" and math.abs(root.Position.Y - 3) < 0.7 and flat(root.Position - place) < 1.5, `{state} at {root.Position}`
end

local function run()
	local deadline = os.clock() + 40
	local pair: { Player } = {}
	repeat
		task.wait(0.1)
		pair = {}
		for player in ready do
			if player.Parent then
				table.insert(pair, player)
			end
		end
	until #pair == 2 or os.clock() > deadline
	check("SETUP", "two couriers are here", #pair == 2, tostring(#pair))
	if #pair < 2 then
		return
	end
	local first, second = pair[1], pair[2]

	put(first, COUNTER)
	put(second, COUNTER)
	task.wait(1.5)
	for name, player in { FIRST = first, SECOND = second } do
		local good, detail = standing(player, COUNTER)
		check("C1", `{name} stands on the ground at the counter they share`, good, detail)
		check("C1", `{name} can open its board`, ask:InvokeClient(player, "board") == true)
	end

	put(first, STREET)
	put(second, BEFORE)
	task.wait(1)
	local stood = rootOf(first).Position
	local furthest, aside = 0, 0
	local watch = RunService.Heartbeat:Connect(function()
		local at = rootOf(second).Position
		furthest = math.max(furthest, BEFORE.X - at.X)
		aside = math.max(aside, math.abs(at.Z - BEFORE.Z))
	end)
	local seconds = ask:InvokeClient(second, "walk", 20)
	watch:Disconnect()
	check("C2", "SECOND walks straight through FIRST, at walking pace", furthest >= 17 and aside < 0.5 and seconds < 1.8, string.format("%.1f studs in %.2f s, %.2f aside", furthest, seconds, aside))
	check("C2", "and FIRST is not moved by it", (rootOf(first).Position - stood).Magnitude < 0.3, `{(rootOf(first).Position - stood).Magnitude} studs`)

	put(first, STREET)
	put(second, STREET + Vector3.new(0, 7, 0))
	task.wait(2)
	for name, player in { FIRST = first, SECOND = second } do
		local good, detail = standing(player, STREET)
		check("C3", `after a fall on somebody, {name} stands on the street`, good, detail)
	end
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
