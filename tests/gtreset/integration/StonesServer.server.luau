--!strict
-- GT-M03-S04 suite, server half: two players and the six stones that project an orbit (ExplorationRules.Stones).
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "STONES" })
-- Everything a player asks for goes through the remote of the game and what they see is read from the client; only where they
-- stand is set here. That one gets to a stone by running, hooking and leaping is another test. In-memory store. One and a half
-- to two minutes: the ceiling waits for the clock of the town.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "STONES" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local Fields = require(town:WaitForChild("Adventure"):WaitForChild("Fields")) :: any
local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState")) :: any
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local Preparation = require(GravityTown:WaitForChild("Preparation"))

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
folder.Name = "StonesTest"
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

local function send(player: Player, action: string, id: any): string
	return ask:InvokeClient(player, "SEND", action, id)
end
local function told(player: Player, kind: string, id: string): number
	return ask:InvokeClient(player, "TOLD", kind, id)
end
local function light(player: Player): any -- { orbits, gold, hoops, solid, lit }
	return ask:InvokeClient(player, "LIGHT")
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
	part.CFrame = CFrame.new(point)
	part.AssemblyLinearVelocity = Vector3.zero
end
local function stands(player: Player): boolean
	return waitUntil(4, function()
		return root(player):GetAttribute("GT_State") == "GROUNDED"
	end)
end
local function account(player: Player): any
	return CourierService.accountOf(player)
end
local function has(player: Player, id: string): boolean
	return (account(player).flags[ExplorationRules.key(id)] or 0) == 1
end
local function index(player: Player): number
	local of = account(player)
	return Preparation.of({ flags = of.flags, upgrades = of.upgrades or {}, deliveries = of.deliveries or 0 }).index
end

local function run()
	waitUntil(60, function()
		return #Players:GetPlayers() >= 2
	end)
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	check("X00", "both are in the town", waitUntil(90, function()
		return ready[a] and ready[b] and CourierService.avatarOf(a) and CourierService.avatarOf(b) and account(a) and account(b)
	end))
	local stones = ExplorationRules.Stones
	local first = stones[1]

	-- Somebody who has just begun.
	place(b, first.at + Vector3.new(3, 3.2, 0))
	stands(b)
	task.wait(0.4)
	local early = send(b, "READ_STONE", first.id)
	check("X01", "a stone waits for the first lessons", early == "NOT_READY" and not has(b, first.id), `{early}, {root(b):GetAttribute("GT_State")}, {root(b).Position - first.at}`)
	for _, player in { a, b } do
		local of = account(player)
		of.flags["asc.step"], of.flags["asc.dash"], of.flags["asc.hook"] = 7, 1, 1
		CourierService.refresh(player)
	end
	local credits, before = account(a).credits, index(a)
	check("X02", "nothing is read from afar, and nothing that does not exist", send(a, "READ_STONE", first.id) == "WRONG_PLACE" and send(a, "READ_STONE", "STONE_X") == "WRONG_PLACE" and not has(a, first.id))
	send(a, "READ_STONE", 7)
	check("X02b", "a number for a name changes nothing", ExplorationRules.count(account(a).flags, "STONE") == 0)

	-- The five one stands at.
	local missed, silent = {}, {}
	for _, stone in stones do
		if stone.up then
			continue
		end
		place(a, stone.at + Vector3.new(3, 3.2, 0))
		task.wait(0.5)
		stands(a)
		local said = send(a, "READ_STONE", stone.id)
		if said ~= "" or not has(a, stone.id) then
			table.insert(missed, `{stone.id}: {said}, {root(a):GetAttribute("GT_State")}, {root(a).Position - stone.at}`)
		elseif not waitUntil(2, function()
			return told(a, "FOUND", stone.id) == 1
		end) then
			table.insert(silent, stone.id)
		end
	end
	check("X03", "each of the five that stand is read where it is", #missed == 0, table.concat(missed, "; "))
	check("X04", "and says so once", #silent == 0, table.concat(silent, " "))
	local pier = stones[5]
	check("X05", "reading it again only says its words again", send(a, "READ_STONE", pier.id) == "" and has(a, pier.id) and told(a, "FOUND", pier.id) == 1 and waitUntil(2, function()
		return told(a, "LOOKED", pier.id) == 2
	end))
	check("X06", "one stone does not count for another", send(a, "READ_STONE", stones[6].id) == "WRONG_PLACE")
	local seen = light(a)
	local asked = os.clock()
	check("X07", "its orbit is drawn in gold for who has read it, and nothing of it is solid", waitUntil(45, function() -- the art of the town is still being built
		seen = light(a)
		return seen.orbits == 1 and seen.gold == 1
	end) and seen.solid == 0, `{seen.orbits} drawn, {seen.gold} gold, {seen.solid} solid`)

	measures.drawnAfter = os.clock() - asked

	-- Past it in the air.
	place(a, pier.at + Vector3.new(3, 5.2, 0))
	local falling = send(a, "READ_STONE", pier.id)
	measures.inTheAir = falling

	-- The one on the ceiling.
	local deep = stones[6]
	local below = Vector3.new(deep.at.X + 2, deep.at.Y - 15 + 3.2, deep.at.Z)
	place(a, below)
	task.wait(0.5)
	check("X08", "from the floor under it the one on the ceiling cannot be read", stands(a) and send(a, "READ_STONE", deep.id) == "WRONG_PLACE" and not has(a, deep.id), tostring(root(a).Position))
	local function pulls(way: string): any
		local clock = GravityState.resolve(time())
		return clock and clock.phase == way and clock
	end
	-- On the clock of the town, whatever it says now: up to a minute and a half.
	waitUntil(62, function()
		local clock = pulls("UP")
		return not clock or clock.remaining > 15
	end)
	waitUntil(62, function()
		return pulls("UP")
	end)
	check("X09", "who falls UP stands on that ceiling", waitUntil(6, function()
		return root(a).Position.Y > deep.at.Y - 4.5 and root(a):GetAttribute("GT_State") == "GROUNDED"
	end), `{root(a).Position}, {root(a):GetAttribute("GT_State")}`)
	local upside = send(a, "READ_STONE", deep.id)
	check("X10", "and reads it there", upside == "" and has(a, deep.id), `{upside} at {root(a).Position}`)
	check("X10b", "nobody else holds that field, and it says when it ends", Fields.ownerOf(a) == "UNDERCROFT" and type(a:GetAttribute("GT_FieldAt")) == "number")
	place(a, Vector3.new(-22, 142, -393))
	task.wait(0.6)
	check("X10c", "over the gap of the gallery the ceiling carries as well", stands(a) and math.abs(root(a).Position.Y - 142) < 1, tostring(root(a).Position))
	place(a, Vector3.new(deep.at.X + 3, 142, deep.at.Z))
	check("X11", "six orbits burn around the old map", waitUntil(6, function()
		seen = light(a)
		return seen.hoops == 6
	end), seen.hoops)
	waitUntil(62, function()
		return pulls("DOWN")
	end)
	check("X12", "when the pull turns DOWN again one is back on the floor of the gallery, unhurt", waitUntil(6, function()
		return math.abs(root(a).Position.Y - below.Y) < 1.5 and root(a):GetAttribute("GT_State") == "GROUNDED"
	end) and Fields.ownerOf(a) == nil and (a.Character :: any).Humanoid.Health == 100, `{root(a).Position}, {root(a):GetAttribute("GT_State")}`)
	local theirs = light(b)
	check("X13", "the other has read none of them, and sees their own in pale light", not has(b, first.id) and theirs.hoops == 0 and theirs.gold == 0 and ExplorationRules.count(account(b).flags, "STONE") == 0, `{ExplorationRules.count(account(b).flags, "STONE")} read, {theirs.hoops} hoops, {theirs.gold} gold`)
	check("X14", "it pays nothing and makes nobody stronger", account(a).credits == credits and index(a) == before, `{credits} > {account(a).credits}, {before} > {index(a)}`)
	check("X15", "whoever read all six has a word for it", ExplorationRules.title(account(a).flags) == "title.ORBITS")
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
	check("X99", "no error and no warning", #wrong == 0, table.concat(wrong, "; ", 1, math.min(5, #wrong)))
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = wrong, measures = measures })
end)
