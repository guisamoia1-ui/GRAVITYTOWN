--!strict
-- GT-RESET-01 party suite, server half: two players ask, decline, wait, go together, face the guardian and part again.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "PARTY" })
-- Everything a player asks for goes through the same remote as in the game; only where they stand and how healthy they are
-- is set here. The store is the in-memory one. About two minutes, one of them the fight.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "PARTY" then
	return
end

local CollectionService = game:GetService("CollectionService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local Encounters = require(town:WaitForChild("Adventure"):WaitForChild("Encounters"))
local Party = require(town.Adventure:WaitForChild("Party"))
local CreatureRules = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("CreatureRules"))
local EncounterRules = require(ReplicatedStorage.GravityTown:WaitForChild("EncounterRules"))
local PartyRules = require(ReplicatedStorage.GravityTown:WaitForChild("PartyRules"))

local encounter = EncounterRules.List.GUARDIAN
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
folder.Parent = ReplicatedStorage

-- What a client does: SEND an action (the refusal, or ""), VIEW (what it knows), NOTES (what it was told since the last time).
local function send(player: Player, action: any, id: any?): string
	return ask:InvokeClient(player, "SEND", action, id)
end
local function view(player: Player): any
	return ask:InvokeClient(player, "VIEW")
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
	part.CFrame = CFrame.lookAt(point, Vector3.new(encounter.arena.X, point.Y, encounter.arena.Z))
	part.AssemblyLinearVelocity = Vector3.zero
end
local function humanoid(player: Player): Humanoid
	return (player.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
end
local function guardian(): BasePart
	for _, creature in CollectionService:GetTagged(CreatureRules.TAG) do
		if creature:GetAttribute("Kind") == "GUARDIAN" and creature:IsDescendantOf(workspace) then
			return creature
		end
	end
	error("no guardian")
end
-- Past the lessons, with both tools: this suite is about what comes after them.
local function graduate(player: Player)
	local account = CourierService.accountOf(player) :: any
	account.flags["asc.step"], account.flags["asc.dash"], account.flags["asc.hook"] = 7, 1, 1
	CourierService.refresh(player)
end

local function run()
	waitUntil(60, function()
		return #Players:GetPlayers() >= 2
	end)
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	local there = waitUntil(90, function()
		return ready[a] and ready[b] and CourierService.avatarOf(a) and CourierService.avatarOf(b) and CourierService.accountOf(a) and CourierService.accountOf(b)
	end)
	check("P00", "both are in the town", there)
	if not there then
		return
	end
	graduate(a)
	graduate(b)
	local idA, idB = tostring(a.UserId), tostring(b.UserId)
	place(a, encounter.gate + HIP)
	place(b, encounter.gate + HIP + Vector3.new(5, 0, 0))
	task.wait(1.5)
	notes(a)
	notes(b)

	-- Asking ----------------------------------------------------------------------------------------------------------------
	check("P01", "nobody has a party before they ask for one", view(a).party == nil and view(b).party == nil)
	check("P02", "nobody asks themselves", send(a, "PARTY_INVITE", idA) == "UNKNOWN")
	check("P03", "nor somebody who is not here", send(a, "PARTY_INVITE", "12345") == "UNKNOWN")
	local odd = { send(a, "PARTY_INVITE", "x"), send(a, "PARTY_INVITE", { force = 100 }), send(a, "PARTY_LEAD", idB) }
	check("P04", "nonsense from a client changes nothing", view(a).party == nil and view(b).party == nil, table.concat(odd, " "))
	check("P05", "a question arrives", send(a, "PARTY_INVITE", idB) == "" and waitUntil(2, function()
		local party = view(b).party
		return party and party.asked and party.asked.id == a.UserId
	end))
	check("P06", "and does not make a party", #Party.membersOf(a) == 1 and #Party.membersOf(b) == 1)
	check("P07", "one question at a time", send(a, "PARTY_INVITE", idB) == "ASKED_NOW")
	check("P08", "no is no: the asker is told and cannot ask at once again", send(b, "PARTY_NO") == "" and waitUntil(2, function()
		return view(b).party == nil
	end) and has(notes(a), "PARTY", "DECLINED") == 1 and send(a, "PARTY_INVITE", idB) == "ASKED")
	check("P09", "a question can be taken back", send(b, "PARTY_INVITE", idA) == "" and send(b, "PARTY_CANCEL", idA) == "" and send(a, "PARTY_YES") == "GONE")
	check("P10", "a question nobody answers ends by itself", send(b, "PARTY_INVITE", idA) == "" and waitUntil(PartyRules.INVITE_SECONDS + 4, function()
		return view(a).party == nil and view(b).party == nil
	end) and has(notes(b), "PARTY", "EXPIRED") == 1 and send(a, "PARTY_YES") == "GONE")

	-- Together --------------------------------------------------------------------------------------------------------------
	check("P11", "a yes makes a party of two, led by the one who asked", send(b, "PARTY_INVITE", idA) == "" and send(a, "PARTY_YES") == "" and waitUntil(2, function()
		local mine, theirs = view(a).party, view(b).party
		return mine and theirs and #mine.members == 2 and #theirs.members == 2 and mine.leader == b.UserId
	end))
	local function told(player: Player, about: Player): any
		for _, member in view(player).party.members do
			if member.id == about.UserId then
				return member
			end
		end
		return nil
	end
	local axes, shown = Party.axesOf(a) :: any, told(b, a)
	check("P12", "the friend sees the numbers the server worked out", shown.index == axes.index and shown.force == axes.force and shown.control == axes.control and shown.endurance == axes.endurance, `GI {axes.index}`);
	(CourierService.accountOf(a) :: any).flags["tr.flight.runs"] = 1
	local later = Party.axesOf(a) :: any
	check("P13", "and sees them grow when something was learned", later.index > axes.index and waitUntil(3, function()
		return told(b, a).index == later.index
	end), `GI {axes.index} -> {later.index}`)
	check("P14", "whoever does not lead cannot ask or hand it over", send(a, "PARTY_INVITE", idB) ~= "" and send(a, "PARTY_LEAD", idB) == "NOT_LEADER")
	check("P15", "the leader can", send(b, "PARTY_LEAD", idA) == "" and waitUntil(2, function()
		return view(b).party.leader == a.UserId
	end))
	humanoid(b).Health = 0
	check("P16", "a new avatar keeps its party", waitUntil(12, function()
		return CourierService.avatarOf(b) ~= nil and humanoid(b).Health > 0
	end) and #Party.membersOf(b) == 2)
	task.wait(1)

	-- The guardian ----------------------------------------------------------------------------------------------------------
	place(b, encounter.gate + HIP + Vector3.new(5, 0, 0))
	place(a, encounter.gate + Vector3.new(0, 3, 60))
	task.wait(0.5)
	check("P17", "it is only called at its gate", send(a, "GUARDIAN", "TEAM") == "WRONG_PLACE")
	place(a, encounter.gate + HIP)
	task.wait(0.5)
	check("P18", "only the leader calls", send(b, "GUARDIAN", "TEAM") == "NOT_LEADER")
	check("P19", "nobody is taken into it without a yes", send(a, "GUARDIAN", "TEAM") == "" and waitUntil(2, function()
		local call = view(b).encounter
		return call and call.state == "CALL"
	end) and not Encounters.isFighting(b) and not Encounters.isFighting(a))
	check("P20", "with the yes they go in together", send(b, "GUARDIAN", "YES") == "" and send(a, "GUARDIAN", "GO") == "" and Encounters.isFighting(a) and Encounters.isFighting(b))
	local boss = guardian()
	check("P21", "and it is made for two", boss:GetAttribute("Health") == EncounterRules.versionFor("GUARDIAN", 2).health, boss:GetAttribute("Health"))
	check("P22", "nobody starts another one meanwhile", send(a, "GUARDIAN", "SOLO") ~= "")
	notes(a)
	notes(b)

	local before = { [a] = (CourierService.accountOf(a) :: any).credits, [b] = (CourierService.accountOf(b) :: any).credits }
	local began, fell, helped, pulses = os.clock(), false, false, 0
	local allNotes: { [Player]: any } = { [a] = {}, [b] = {} }
	local farthest, leaptAt = 0, 0
	local leaps, honest, lane, lanedAt = 0, 0, nil :: Vector3?, 0 -- where the lane on the floor ended, and since when it stood fast
	local lastState = ""
	local watching = RunService.PostSimulation:Connect(function()
		local state = tostring(boss:GetAttribute("State"))
		if state == "GATHER" and boss:GetAttribute("Locked") == true and lane == nil then
			lane, lanedAt = boss:GetAttribute("To") :: Vector3, time()
		elseif state == "LEAP" and lastState ~= "LEAP" then
			leaps += 1
			local to = boss:GetAttribute("To") :: Vector3
			honest += if lane and (lane - to).Magnitude < 0.01 and time() - lanedAt > 0.18 then 1 else 0
		end
		lane = if state == "GATHER" then lane else nil
		lastState = state
		local offset = boss.Position - encounter.arena
		farthest = math.max(farthest, Vector3.new(offset.X, 0, offset.Z).Magnitude)
		leaptAt = if boss:GetAttribute("State") == "LEAP" then math.max(leaptAt, offset.Y) else leaptAt
	end)
	while Encounters.isFighting(a) and os.clock() - began < 150 do
		local at = boss.Position
		local side = Vector3.new(6, 0, 0)
		local floor = encounter.arena.Y + 3
		if not a:GetAttribute("Down") then
			humanoid(a).Health = 100
		end
		if b:GetAttribute("Down") then
			if not fell then
				check("P23", "somebody who has had enough is down, not dead", humanoid(b).Health > 0 and Encounters.isFighting(b), humanoid(b).Health)
			end
			fell = true
			place(a, root(b).Position + Vector3.new(4, 0, 0))
		else
			if fell and not helped then
				helped = true
			end
			humanoid(b).Health = if fell then 100 else math.min(humanoid(b).Health, 26)
			if boss:GetAttribute("State") ~= "PULSE" then
				place(a, Vector3.new(at.X, floor, at.Z) + side)
				place(b, Vector3.new(at.X, floor, at.Z) - side)
			end
		end
		for _, player in { a, b } do
			ask:InvokeClient(player, "STRIKE")
			for _, note in notes(player) do
				table.insert(allNotes[player], note)
			end
		end
		task.wait(0.4)
	end
	watching:Disconnect()
	local kind = CreatureRules.Kinds.GUARDIAN
	check("P31", "the guardian stays over its terrace and leaps at the height of people", farthest <= kind.stay + 2 and leaptAt <= kind.hover + 0.5, string.format("%.1f studs out, %.1f up", farthest, leaptAt))
	check("P35", "every leap goes where the lane lay, which stood fast before it", leaps >= 3 and honest == leaps, `{honest} of {leaps}`)
	measures.fightSeconds = math.round((os.clock() - began) * 10) / 10
	task.wait(1.5)
	for _, player in { a, b } do
		for _, note in notes(player) do
			table.insert(allNotes[player], note)
		end
	end
	pulses = has(allNotes[a], "ENCOUNTER", "PULSE")
	for _, player in { a, b } do
		local words = {}
		for _, note in allNotes[player] do
			table.insert(words, if note.event == "" then note.kind else note.event)
		end
		measures[if player == a then "leader heard" else "friend heard"] = table.concat(words, " ")
	end
	check("P24", "a friend helps up sooner than the clock", fell and helped and has(allNotes[a], "ENCOUNTER", "HELPED") >= 1, `helped {has(allNotes[a], "ENCOUNTER", "HELPED")}`)
	check("P25", "it turned gravity twice, for both", pulses == 2 and has(allNotes[b], "ENCOUNTER", "PULSE") == 2, pulses)
	for _, player in { a, b } do
		local account = CourierService.accountOf(player) :: any
		local gain = account.credits - before[player]
		local name = if player == a then "leader" else "friend"
		check("P26", `the {name} won it once, with one receipt`, has(allNotes[player], "ENCOUNTER", "WON") == 1 and has(allNotes[player], "RECEIPT", "") == 1 and gain > 0 and account.flags["fight.guardian.team"] == 1 and account.flags["fight.guardian.solo"] == nil, `+{gain}, won {has(allNotes[player], "ENCOUNTER", "WON")}, receipts {has(allNotes[player], "RECEIPT", "")}`)
	end
	check("P27", "nothing of the fight stays on them", a:GetAttribute("Down") == nil and b:GetAttribute("Down") == nil and view(a).encounter == nil)
	check("P28", "it needs a rest", send(a, "GUARDIAN", "SOLO") == "GUARDIAN_BUSY" or send(a, "GUARDIAN", "SOLO") == "WRONG_PLACE")

	-- Parting ---------------------------------------------------------------------------------------------------------------
	report:FireClient(b, "LEAVE")
	check("P29", "when the friend leaves the game, the party is over and says so", waitUntil(12, function()
		return b.Parent == nil and view(a).party == nil
	end) and #Party.membersOf(a) == 1)
	check("P30", "who is alone cannot leave a party", send(a, "PARTY_LEAVE") == "GONE")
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
	check("P99", "no error and no warning", #wrong == 0, table.concat(wrong, "; ", 1, math.min(5, #wrong)))
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = wrong, measures = measures })
end)
