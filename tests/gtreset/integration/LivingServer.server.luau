--!strict
-- GT-RESET-03 living island suite, server half: two players in the chamber of the Institute, each with a session of their own,
-- and the Orbital Pulse with both of them, one of them late.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "LIVING" })
-- Everything a player asks for goes through the remote of the game and everything they see is read from the client; only where
-- they stand is set here, and the Pulse is not waited for. The store is the in-memory one. About two minutes.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "LIVING" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local Adventure = town:WaitForChild("Adventure")
local Fields = require(Adventure:WaitForChild("Fields"))
local OrbitalPulse = require(Adventure:WaitForChild("OrbitalPulse"))
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ExplorationRules = require(GravityTown:WaitForChild("ExplorationRules"))
local PulseRules = require(GravityTown:WaitForChild("PulseRules"))
local SessionPlan = require(GravityTown:WaitForChild("SessionPlan"))
local TrainingRules = require(GravityTown:WaitForChild("TrainingRules"))

local HIP = Vector3.new(0, 3, 0)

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
folder.Name = "LivingTest"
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

local function send(player: Player, action: any, id: any?): string
	return ask:InvokeClient(player, "SEND", action, id)
end
local function view(player: Player): any
	return ask:InvokeClient(player, "VIEW")
end
local function chamber(player: Player): any -- { mode, pieces, kept, solid, shadows, lamps }
	return ask:InvokeClient(player, "CHAMBER")
end
local function notes(player: Player): any
	return ask:InvokeClient(player, "NOTES")
end
local function has(list: any, kind: string, event: string): number
	local count = 0
	for _, note in list do
		count += if note.kind == kind and note.event == event then 1 else 0
	end
	return count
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
local function graduate(player: Player)
	local account = CourierService.accountOf(player) :: any
	account.flags["asc.step"], account.flags["asc.dash"], account.flags["asc.hook"] = 7, 1, 1
	CourierService.refresh(player)
end
local function shows(player: Player, mode: string?): boolean
	local wanted = #SessionPlan.modules(mode)
	return waitUntil(4, function()
		local seen = chamber(player)
		return seen.mode == (mode or "") and seen.pieces == wanted
	end)
end

local function run()
	waitUntil(60, function()
		return #Players:GetPlayers() >= 2
	end)
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	local there = waitUntil(90, function()
		return ready[a] and ready[b] and CourierService.avatarOf(a) and CourierService.avatarOf(b) and CourierService.accountOf(a) and CourierService.accountOf(b)
	end)
	check("V00", "both are in the town", there)
	if not there then
		return
	end
	graduate(a)
	graduate(b)

	-- The chamber -----------------------------------------------------------------------------------------------------------
	check("V01", "nothing is prepared from the street", send(a, "TRAIN", "SET_FLIGHT") == "WRONG_PLACE")
	local entry = TrainingRules.Chamber.entry + HIP
	local flightStart = TrainingRules.Flight.start + HIP
	place(a, flightStart)
	place(b, TrainingRules.Chamber.centre + Vector3.new(0, 3, 104))
	task.wait(2)
	check("V02", "the chamber is empty for both on arrival", shows(a, nil) and shows(b, nil) and view(a).session == nil and view(b).session == nil)
	check("V03", "each prepares a trial of their own", send(a, "TRAIN", "SET_FLIGHT") == "" and send(b, "TRAIN", "SET_HOOK") == "" and shows(a, "FLIGHT") and shows(b, "HOOK"), `{chamber(a).mode} {chamber(a).pieces}, {chamber(b).mode} {chamber(b).pieces}`)
	local mine, theirs = chamber(a), chamber(b)
	check("V04", "the pieces are pictures: nothing solid, no shadow, two lamps at most", mine.solid == 0 and theirs.solid == 0 and mine.shadows == 0 and theirs.shadows == 0 and mine.lamps <= 2 and theirs.lamps <= 2, `solid {mine.solid}/{theirs.solid} shadows {mine.shadows}/{theirs.shadows}`)
	check("V05", "the server draws none of them", workspace:FindFirstChild("SessionModules") == nil)
	check("V06", "another trial takes the place of the first", send(b, "TRAIN", "SET_VECTORS") == "" and shows(b, "VECTORS") and chamber(a).mode == "FLIGHT")
	local odd = { send(b, "TRAIN", "SET_NOTHING"), send(b, "TRAIN", { mode = "FLIGHT" }), send(b, "TRAIN", "GOLD") }
	check("V07", "nonsense from a client changes nothing", odd[1] ~= "" and odd[3] ~= "" and view(b).session.mode == "VECTORS", table.concat(odd, " "))
	check("V08", "put away, the chamber is free again for one, and not for the other", send(b, "TRAIN", "CLEAR") == "" and shows(b, nil) and chamber(a).mode == "FLIGHT" and chamber(a).pieces == #SessionPlan.modules("FLIGHT"))

	local before = notes(a) and time()
	check("V09", "the flight begins with a pull of its own", send(a, "TRAIN", "FLIGHT") == "" and Fields.ownerOf(a) == "TRAINING" and Fields.ownerOf(b) == nil)
	check("V10", "a second beginning is refused", send(a, "TRAIN", "FLIGHT") == "NOT_READY")
	local highA, highB = 0, 0
	waitUntil(TrainingRules.Flight.warn + 3, function()
		highA, highB = math.max(highA, root(a).Position.Y - flightStart.Y), math.max(highB, math.abs(root(b).Position.Y - TrainingRules.Chamber.centre.Y - 3))
		return highA > 10
	end)
	check("V11", "who trains rises, who only looks stays where they are", highA > 8 and highB < 4, string.format("%.1f and %.1f studs", highA, highB))
	check("V12", "the spectator sees none of the rings", chamber(b).pieces == 0 and view(b).training == nil)
	check("V13", "breaking it off is always possible", send(a, "TRAIN", "STOP") == "" and waitUntil(2, function()
		return view(a).training == nil
	end))
	measures.flightSeconds = math.round((time() - before) * 10) / 10
	place(a, flightStart)
	task.wait(1)
	check("V14", "and so is beginning again", send(a, "TRAIN", "FLIGHT") == "" and view(a).session.mode == "FLIGHT")
	send(a, "TRAIN", "STOP")
	place(a, entry)
	task.wait(1)

	local most = 0
	for _ = 1, 4 do
		for _, mode in TrainingRules.Modes do
			send(a, "TRAIN", `SET_{mode}`)
			local seen = chamber(a)
			most = math.max(most, seen.pieces + seen.kept)
		end
	end
	local all, known = 0, {}
	for _, mode in TrainingRules.Modes do
		local count: { [string]: number } = {}
		for _, module in SessionPlan.modules(mode) do
			count[module.asset] = (count[module.asset] or 0) + 1
		end
		for asset, number in count do
			known[asset] = math.max(known[asset] or 0, number)
		end
	end
	for _, number in known do
		all += number
	end
	check("V15", "changing twelve times builds no more pieces than two sessions need", most <= all * 2, `{most} pieces, {all} kinds of them needed at once`)
	send(a, "TRAIN", "CLEAR")
	check("V16", "and leaves an empty chamber", shows(a, nil))

	send(b, "TRAIN", "SET_FLIGHT")
	send(a, "TRAIN", "SET_HOOK");
	((b.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	check("V17", "whoever falls away loses only what was prepared for them", waitUntil(14, function()
		return CourierService.avatarOf(b) ~= nil and view(b).session == nil and chamber(b).pieces == 0
	end) and view(a).session.mode == "HOOK")
	place(a, Vector3.new(0, 153, -300))
	check("V18", "walking off puts it away by itself", waitUntil(9, function()
		return view(a).session == nil and chamber(a).mode == ""
	end))

	-- The Orbital Pulse -----------------------------------------------------------------------------------------------------
	local deck = PulseRules.CENTRE
	place(a, deck + HIP)
	place(b, deck + Vector3.new(0, 3, 8))
	task.wait(1)
	check("V20", "there is nothing to join while it rests", OrbitalPulse.stateOf().phase ~= "IDLE" or send(a, "PULSE", "JOIN") == "PULSE_IDLE")
	waitUntil(PulseRules.Seconds.Active + 60, function()
		return OrbitalPulse.stateOf().phase == "IDLE"
	end)
	notes(a)
	notes(b)
	OrbitalPulse.hasten()
	check("V21", "it announces itself", waitUntil(2, function()
		return OrbitalPulse.stateOf().phase == "WARNING"
	end))
	check("V22", "one joins in time", send(a, "PULSE", "JOIN") == "" and Fields.ownerOf(a) == "PULSE" and Fields.ownerOf(b) == nil)
	OrbitalPulse.hasten()
	local state = OrbitalPulse.stateOf()
	check("V23", "then gravity beats, for who joined only", waitUntil(PulseRules.FLIP + 4, function()
		return state.up
	end) and Fields.ownerOf(b) == nil)
	check("V24", "the other comes late, while everything falls up", send(b, "PULSE", "JOIN") == "" and Fields.ownerOf(b) == "PULSE" and waitUntil(2, function()
		return state.most == 2
	end))
	local began = os.clock()
	while state.phase == "ACTIVE" and os.clock() - began < PulseRules.Seconds.Active do
		-- both go to an anchor that is not steady yet, on the floor of this moment
		local open = {}
		for index, entry in PulseRules.Anchors do
			if entry.up == state.up and state.charges[index] < 1 then
				table.insert(open, entry)
			end
		end
		for number, player in { a, b } do
			local target = open[math.min(number, #open)]
			if target and player.Character and state.flipAt - time() > 0.6 then
				local offset = root(player).Position - target.at
				if Vector3.new(offset.X, 0, offset.Z).Magnitude > PulseRules.REACH - 1.5 or math.abs(offset.Y) > 9 then
					place(player, target.at + Vector3.new(if number == 1 then 1.5 else -1.5, if state.up then -5 else 3.2, 0))
				end
			end
		end
		task.wait(0.15)
	end
	measures.pulseSeconds = math.round((os.clock() - began) * 10) / 10
	task.wait(1)
	local heardA, heardB = notes(a), notes(b)
	check("V25", "together they steady it", state.phase == "SUCCESS", `{state.phase}, {PulseRules.done(state)} of 3 in {measures.pulseSeconds} s`)
	check("V26", "each has it once, written into their account", has(heardA, "PULSE", "WON") == 1 and has(heardB, "PULSE", "WON") == 1 and (CourierService.accountOf(a) :: any).flags[ExplorationRules.PULSE] == 1 and (CourierService.accountOf(b) :: any).flags[ExplorationRules.PULSE] == 1)
	place(a, Vector3.new(268, 246, -852))
	place(b, Vector3.new(270, 246, -846))
	check("V27", "and nothing of it stays on them", waitUntil(PulseRules.Seconds.Result + 5, function()
		return view(a).pulse == nil and view(b).pulse == nil and Fields.ownerOf(a) == nil and Fields.ownerOf(b) == nil
	end))

	-- Once more: somebody leaves the game in the middle of it, and it fails.
	waitUntil(PulseRules.Seconds.Result + 4, function()
		return state.phase == "IDLE"
	end)
	OrbitalPulse.hasten()
	place(a, deck + HIP)
	place(b, deck + Vector3.new(0, 3, 8))
	waitUntil(3, function()
		return state.phase == "WARNING"
	end)
	check("V28", "it comes again, from the beginning", state.serial >= 2 and PulseRules.done(state) == 0 and send(a, "PULSE", "JOIN") == "" and send(b, "PULSE", "JOIN") == "", state.serial)
	OrbitalPulse.hasten()
	waitUntil(3, function()
		return state.phase == "ACTIVE"
	end)
	report:FireClient(b, "LEAVE")
	check("V29", "somebody leaves the game, the other goes on", waitUntil(12, function()
		return b.Parent == nil
	end) and state.phase == "ACTIVE" and Fields.ownerOf(a) == "PULSE" and view(a).pulse ~= nil)
	notes(a)
	OrbitalPulse.hasten()
	check("V30", "failing costs nothing and says so", waitUntil(3, function()
		return state.phase == "FAILURE"
	end) and waitUntil(2, function()
		return has(notes(a), "PULSE", "LOST") == 1
	end) and (CourierService.accountOf(a) :: any).flags[ExplorationRules.PULSE] == 1)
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
	check("V99", "no error and no warning", #wrong == 0, table.concat(wrong, "; ", 1, math.min(5, #wrong)))
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = wrong, measures = measures })
end)
