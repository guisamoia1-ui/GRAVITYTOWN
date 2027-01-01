--!strict
-- GT-M03-S06.1 suite, server half: two players and what the living capital adds between the roofs: the four new SkyLines, the
-- floating cargo of the Bonded Stores (Adrift) and the Orbital Ray under the ceiling of the northern refuge (OrbitalRay).
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "ALOFT" })
-- Everything a player asks for goes through the remote or the input of the game; only where they stand is set here. That one
-- gets to these places by running, hooking and riding is another test. In-memory store. Four to five minutes: two turns UP.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "ALOFT" then
	return
end

local CollectionService = game:GetService("CollectionService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local lab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(lab:WaitForChild("GravityConfig")) :: any
local GravityState = require(lab:WaitForChild("GravityState")) :: any
local SkyLine = require(lab:WaitForChild("SkyLine")) :: any
local WorldRegistry = require(lab:WaitForChild("WorldRegistry")) :: any
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AdriftRules = require(GravityTown:WaitForChild("AdriftRules"))
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local RayRules = require(GravityTown:WaitForChild("RayRules"))

local HIP = Vector3.new(0, 3.2, 0)
local config = GravityConfig.Line

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local measures: { [string]: any } = {}
local function check(id: string, name: string, pass: any, detail: any?)
	table.insert(checks, { id = id, name = name, pass = pass and true or false, detail = tostring(detail or "") })
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

local folder = Instance.new("Folder")
folder.Name = "AloftTest"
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
folder.Parent = ReplicatedStorage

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
	return ((player.Character :: Model):WaitForChild("HumanoidRootPart", 10) :: any) :: BasePart
end
local function state(player: Player): string
	local character = player.Character
	local part = character and character:FindFirstChild("HumanoidRootPart")
	return if part then tostring(part:GetAttribute("GT_State")) else ""
end
local function place(player: Player, at: Vector3, towards: Vector3?)
	local part = root(player)
	part.CFrame = if towards then CFrame.lookAt(at, Vector3.new(towards.X, at.Y, towards.Z)) else CFrame.new(at)
	part.AssemblyLinearVelocity = Vector3.zero
end
local function stands(player: Player, at: Vector3, far: number?): boolean
	return waitUntil(5, function()
		return state(player) == "GROUNDED" and (root(player).Position - at).Magnitude < (far or 6)
	end)
end
local function send(player: Player, action: string, id: any): string
	return ask:InvokeClient(player, "SEND", action, id)
end
local function told(player: Player, kind: string, event: string): any -- what the last such word said, or nil
	return ask:InvokeClient(player, "TOLD", kind, event)
end
local function account(player: Player): any
	return CourierService.accountOf(player)
end
local function clock(): any
	return GravityState.resolve(time())
end
-- Until the town pulls this way and goes on doing so for as long.
local function phase(way: string, left: number): boolean
	return waitUntil(125, function()
		local now = clock()
		return now and now.phase == way and now.remaining > left and now.elapsed > 0.5
	end)
end

local net: any
local function ride(id: string, name: string, player: Player, from: string, to: string)
	local start, goal = net.nodes[from], net.nodes[to]
	place(player, start.stand + HIP)
	task.wait(0.7)
	ask:InvokeClient(player, "LOOK", goal.at)
	ask:InvokeClient(player, "PRESS", "AnchorAction")
	local rides = waitUntil(1.5, function()
		return state(player) == "GLIDING"
	end)
	local began = os.clock()
	local arrives = rides and waitUntil(24, function()
		return state(player) ~= "GLIDING" and SkyLine.dockAt(net, root(player).Position, config) == goal
	end)
	measures[name] = math.round((os.clock() - began) * 10) / 10
	check(id, `{from} to {to} on the line`, arrives and stands(player, goal.stand, 14), `{state(player)} {root(player).Position} {root(player):GetAttribute("GT_RejectReason")}`)
end

local function crate(index: number): Vector3
	local at = AdriftRules.Crates[index]
	return at.at + (if at.up then -HIP else HIP)
end
local function carried(player: Player): Instance?
	return (player.Character :: Model):FindFirstChild("FloatCrate", true)
end

-- All of it on the ground, by one of the two.
local function cargo(a: Player)
	local dock = AdriftRules.Dock + HIP
	place(a, dock + Vector3.new(14, 0, 0))
	task.wait(0.6)
	check("A10", "no crate is taken from afar", send(a, "ADRIFT", "1") == "WRONG_PLACE")
	place(a, crate(1))
	stands(a, crate(1))
	check("A11", "nor another one than the one here, nor one that is none", send(a, "ADRIFT", "2") == "WRONG_PLACE" and send(a, "ADRIFT", "9") == "WRONG_PLACE" and carried(a) == nil)
	check("A12", "the one here goes on the back", send(a, "ADRIFT", "1") == "" and carried(a) ~= nil)
	local heavy = 0
	local rig = carried(a)
	for _, part in if rig then rig:GetDescendants() else {} do
		heavy += if part:IsA("BasePart") and (part.CanCollide or not part.Massless) then 1 else 0
	end
	check("A13", "and weighs nothing and bumps into nothing", rig ~= nil and heavy == 0, heavy)
	place(a, crate(2))
	stands(a, crate(2))
	check("A14", "one at a time", send(a, "ADRIFT", "2") == "BUSY")
	place(a, dock)
	check("A15", "in the ring it is back, once", waitUntil(5, function()
		return carried(a) == nil and told(a, "ADRIFT", "BACK") ~= nil
	end) and told(a, "ADRIFT", "BACK").count == 1)
	place(a, crate(1))
	stands(a, crate(1))
	check("A16", "the same crate is not there twice", send(a, "ADRIFT", "1") == "WRONG_PLACE")
	place(a, crate(2))
	stands(a, crate(2))
	local took = send(a, "ADRIFT", "2") == ""
	local old = a.Character;
	((a.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	check("A17", "who dies with one has only lost the way", took and waitUntil(14, function()
		return a.Character ~= old and a.Character ~= nil and (a.Character :: Model):FindFirstChild("HumanoidRootPart") and CourierService.avatarOf(a) ~= nil
	end) and told(a, "ADRIFT", "LOST") ~= nil)
	task.wait(1)
	place(a, crate(2))
	stands(a, crate(2))
	check("A18", "it floats where it was", send(a, "ADRIFT", "2") == "")
	place(a, dock)
	check("A19", "and comes back as well", waitUntil(5, function()
		local word = told(a, "ADRIFT", "BACK")
		return word ~= nil and word.count == 2
	end))
end

local ray: BasePart
-- Strikes at it for so long, from right beside it. Gives back how much it lost by that.
local function strike(players: { Player }, seconds: number, over: () -> any): number
	local was = ray:GetAttribute("Health") :: number
	local deadline = os.clock() + seconds
	while os.clock() < deadline and not over() do
		for index, player in players do
			local here = ray.Position
			local beside = here + Vector3.new(if index == 1 then 5 else -5, 0, 0)
			local from = Vector3.new(beside.X, RayRules.CEILING.Y - HIP.Y, beside.Z)
			if RayRules.isInside(from) then
				place(player, from, here)
			end
		end
		task.wait(0.25)
		for _, player in players do
			ask:InvokeClient(player, "STRIKE")
		end
		task.wait(0.25)
	end
	return was - (ray:GetAttribute("Health") :: number)
end
local function isDown(): boolean -- under the ceiling, where it can be met
	local now = ray:GetAttribute("State")
	return now ~= "CRUISE" and now ~= "DIVE" and now ~= "FALLEN"
end

local function run()
	waitUntil(60, function()
		return #Players:GetPlayers() >= 2
	end)
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	check("A00", "both are in the town", waitUntil(90, function()
		return ready[a] and ready[b] and CourierService.avatarOf(a) and CourierService.avatarOf(b) and account(a) and account(b)
	end))
	net = WorldRegistry.getLines()
	for _, creature in CollectionService:GetTagged("GravityCreature") do
		if creature:GetAttribute("Kind") == "RAY" then
			ray = creature :: BasePart
		end
	end
	check("A01", "the ray is in the sky", ray ~= nil)
	check("A02", "every line of the town is open", #WorldRegistry.getLines().lines >= 7 and not WorldRegistry.isLineClosed("RISE") and not WorldRegistry.isLineClosed("NORTH") and not WorldRegistry.isLineClosed("OBS") and not WorldRegistry.isLineClosed("HARBOUR"), #WorldRegistry.getLines().lines)
	account(b).flags["asc.step"] = 0 -- a suite starts with the first lessons behind it
	place(b, crate(1))
	local there = stands(b, crate(1))
	local answer = send(b, "ADRIFT", "1")
	check("A03", "the cargo waits for the first lessons", answer == "NOT_READY" and carried(b) == nil, `{answer} {there} {state(b)} {root(b).Position}`)
	for _, player in { a, b } do
		local of = account(player)
		of.flags["asc.step"], of.flags["asc.dash"], of.flags["asc.hook"] = 7, 1, 1
		CourierService.refresh(player)
	end
	local credits = { [a] = account(a).credits, [b] = account(b).credits }

	-- While it pulls DOWN: one fetches cargo, the other rides to the refuge.
	phase("DOWN", 47)
	local done = 0
	task.spawn(function()
		local ok, message = xpcall(cargo, debug.traceback, a)
		if not ok then
			check("A1X", "the cargo ran to the end", false, message)
		end
		done += 1
	end)
	ride("A20", "rise", b, "ARCH", "ROOF")
	ride("A21", "north", b, "ROOF", "REFUGE")
	check("A30", "in its circle the ray is out of reach", ray:GetAttribute("State") == "CRUISE" and (ray.Position - root(b).Position).Magnitude > 50, `{ray:GetAttribute("State")} {ray.Position}`)
	waitUntil(40, function()
		return done == 1
	end)

	-- It turns UP: the third crate lies on the ceiling, and the ray comes down to whoever rose.
	place(a, AdriftRules.Dock + HIP)
	place(b, RayRules.REFUGE + Vector3.new(8, 3.2, 0))
	phase("UP", 30)
	check("A31", "who falls UP stands under the round ceiling", stands(b, RayRules.CEILING + Vector3.new(8, -3.2, 0), 9), root(b).Position)
	check("A22", "who falls UP over the dock stands by the third crate", stands(a, crate(3), 5) and send(a, "ADRIFT", "3") == "" and carried(a) ~= nil, root(a).Position)
	check("A32", "the ray comes down there", waitUntil(12, isDown), ray:GetAttribute("State"))
	local alone = ray:GetAttribute("Health") :: number
	check("A33", "made for one", alone == RayRules.health(1), alone)
	local lost = strike({ b }, 20, function()
		return (ray:GetAttribute("Health") :: number) <= alone - 90
	end)
	check("A34", "a strike beside it counts", lost > 0, lost)
	task.wait(0.5)
	place(b, RayRules.CEILING + Vector3.new(8, -3.2, 0))
	local wounded = ray:GetAttribute("Health") :: number
	local left = 0
	check("A35", "it is away again before the next turn", waitUntil(60, function()
		left = clock().remaining
		return ray:GetAttribute("State") == "CRUISE"
	end) and clock().phase == "UP", string.format("%.1f s left", left))
	check("A36", "and nobody is dead for having been there", state(b) ~= "RECOVERING" and ((b.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid).Health >= 10)
	phase("DOWN", 40)
	check("A37", "who was up there is back on the refuge, unhurt by the way", stands(b, RayRules.REFUGE + Vector3.new(8, 3.2, 0), 12), root(b).Position)
	check("A23", "the third crate falls home with its bearer, and the work is done", waitUntil(6, function()
		return told(a, "ADRIFT", "DONE") ~= nil
	end) and account(a).flags[ExplorationRules.key(AdriftRules.ID)] == 1 and carried(a) == nil, root(a).Position)
	check("A38", "it keeps its wounds", ray:GetAttribute("Health") == wounded, `{wounded} > {ray:GetAttribute("Health")}`)
	ride("A24", "tower", b, "REFUGE", "TOWER")
	ride("A25", "port", b, "TOWER", "PORT")

	-- The second time both are there.
	place(a, RayRules.REFUGE + Vector3.new(-8, 3.2, 0))
	place(b, RayRules.REFUGE + Vector3.new(8, 3.2, 0))
	phase("UP", 30)
	waitUntil(12, isDown)
	task.wait(0.3)
	check("A40", "for two it is stronger", ray:GetAttribute("MaxHealth") == RayRules.health(2), ray:GetAttribute("MaxHealth"))
	local began = os.clock()
	strike({ a, b }, 45, function()
		return ray:GetAttribute("State") == "FALLEN"
	end)
	measures.calmed = math.round((os.clock() - began) * 10) / 10
	check("A41", "two calm it in one turn", ray:GetAttribute("State") == "FALLEN", `{ray:GetAttribute("State")} {ray:GetAttribute("Health")}`)
	local words = { told(a, "RAY", "WON"), told(b, "RAY", "WON") }
	check("A42", "both hear that it was the first time, whoever struck last", words[1] and words[2] and words[1].first and words[2].first and words[1].together == 2)
	check("A43", "and both have it in their account, once", account(a).flags[RayRules.FLAG] == 1 and account(b).flags[RayRules.FLAG] == 1)
	check("A44", "then it flies in peace", waitUntil(12, function()
		return ray:GetAttribute("State") == "CRUISE" and ray:GetAttribute("Calm") == true
	end), `{ray:GetAttribute("State")} {ray:GetAttribute("Calm")}`)
	check("A45", "none of it pays credits", account(a).credits == credits[a] and account(b).credits == credits[b], `{account(a).credits} {account(b).credits}`)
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
	check("A99", "no error and no warning", #wrong == 0, table.concat(wrong, "; ", 1, math.min(5, #wrong)))
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = wrong, measures = measures })
end)
