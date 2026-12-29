--!strict
-- Entry suite (GT-U07), server half: what the first minute of a player is like while the wards around the plaza are built.
--   StudioTestService:ExecuteMultiplayerTestAsync(1, { suite = "ENTRY" })
--   StudioTestService:ExecuteMultiplayerTestAsync(1, { suite = "ENTRY", burn = 18 }) -- a client that needs 18 ms more a frame
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "ENTRY", seconds = 40 })
-- Unlike the other suites it does not wait for a calm moment: the rush of the entry is the thing that is measured. Every
-- time is counted from the moment the server saw the player join.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "ENTRY" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Terminals = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Terminals"))

type Tap = { kind: string, at: number, since: number, registered: boolean, worst: number }

local ARRIVES_WITHIN = 0.62 -- the client gives a press up after 0.6 s
local LONGEST_ANSWER = 0.5 -- seconds that a message of the game may take there and back while the drawings travel
local LONGEST_ANSWER_SLOW = 1.2 -- the same on a slow network, where one lost packet alone costs two trips more
local FIRST_STEP = 12 -- seconds after joining: the clock needs up to 8 of them (SyncGate)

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

ServerStorage:WaitForChild("GravityLabDev"):SetAttribute("DownSeconds", 200) -- gravity stays DOWN: a tap never lifts anybody

type Watched = { index: number, joinedAt: number, start: Vector3?, movedAt: number?, down: boolean, arrived: { number }, done: boolean }
local watched: { [Player]: Watched } = {}
local joined = 0

local function join(player: Player)
	if watched[player] then
		return
	end
	joined += 1
	watched[player] = { index = joined, joinedAt = DateTime.now().UnixTimestampMillis, start = nil, movedAt = nil, down = false, arrived = {}, done = false }
	player:SetAttribute("JoinedAtMs", watched[player].joinedAt)
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end

RunService:BindToSimulation(function()
	for player, entry in watched do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root == nil or not root:IsA("BasePart") then
			continue
		end
		entry.start = entry.start or root.Position
		if entry.movedAt == nil and ((root.Position - (entry.start :: Vector3)) * Vector3.new(1, 0, 1)).Magnitude > 1 then
			entry.movedAt = (DateTime.now().UnixTimestampMillis - entry.joinedAt) / 1000
		end
		local held = bit32.btest(root:GetAttribute("GT_Held") :: number? or 0, 1)
		if held and not entry.down then
			table.insert(entry.arrived, time())
		end
		entry.down = held
	end
end, Enum.StepFrequency.Hz60)

local serverWorst, serverLong = 0, 0
RunService.Heartbeat:Connect(function(delta)
	serverWorst = math.max(serverWorst, delta)
	serverLong += if delta > 0.05 then 1 else 0
end)

local folder = Instance.new("Folder")
folder.Name = "EntryTest"
folder:SetAttribute("Seconds", args.seconds or 45)
folder:SetAttribute("Burn", args.burn or 0)
local report = Instance.new("RemoteFunction")
report.Name = "Report"
report.Parent = folder

report.OnServerInvoke = function(player: Player, kind: any, value: any): any
	local entry = watched[player]
	local name = `client {entry.index}`
	if kind == "problem" then
		table.insert(problems, `{name}: {value}`)
	elseif kind == "measures" then
		task.wait(1)
		local taps = value.taps :: { Tap }
		local used: { [number]: boolean } = {}
		local unseen, lost, longFrame = {} :: { string }, {} :: { string }, 0
		for _, tap in taps do
			if not tap.registered then
				table.insert(unseen, string.format("%s at %.1f s in a frame of %.0f ms", tap.kind, tap.since, tap.worst * 1000))
				continue
			end
			local arrived = false
			for index, at in entry.arrived do
				if not used[index] and at > tap.at - 0.06 and at < tap.at + ARRIVES_WITHIN then
					used[index], arrived = true, true
					break
				end
			end
			if not arrived then
				local nearest = math.huge -- of the presses that no tap has claimed yet
				for index, at in entry.arrived do
					nearest = if not used[index] and math.abs(at - tap.at) < math.abs(nearest) then at - tap.at else nearest
				end
				table.insert(lost, string.format("%s at %.1f s in a frame of %.0f ms, the nearest press %.3f s from it, %d taps and %d presses", tap.kind, tap.since, tap.worst * 1000, nearest, #taps, #entry.arrived))
			end
			longFrame += if tap.worst > 0.05 then 1 else 0
		end
		value.taps = nil
		value.firstStepOnServer = entry.movedAt
		value.tapsMade, value.tapsUnseenByTheEngine, value.tapsLost, value.tapsInALongFrame = #taps, unseen, lost, longFrame
		measures[name] = value
		check("E01", `{name}: the avatar walks soon after joining`, entry.movedAt ~= nil and (entry.movedAt :: number) < FIRST_STEP, string.format("%.1f s", entry.movedAt or -1))
		check("E02", `{name}: every press that the engine saw reaches the server`, #lost == 0, `{#taps - #unseen - #lost} of {#taps - #unseen}; {table.concat(lost, "; ")}`)
		local longest = if player:GetNetworkPing() > 0.08 then LONGEST_ANSWER_SLOW else LONGEST_ANSWER
		check("E03", `{name}: the game's messages do not wait behind the drawings`, value.answerWorst < longest, string.format("median %.0f ms, worst %.0f ms", value.answerMedian * 1000, value.answerWorst * 1000))
		check("E04", `{name}: a contract can be taken and carried while the town is still being drawn`, value.carriedAt ~= nil, string.format("carried %.1f s after joining, plaza drawn at %.1f s", value.carriedAt or -1, value.drawnAt or -1))
		entry.done = true
	elseif kind == "counter" then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local counter = Terminals.getPart(value) :: BasePart
		if root and root:IsA("BasePart") then
			local place = table.find(Players:GetPlayers(), player) or 1 -- side by side: put into one another, they push each other away
			root.CFrame = CFrame.new(counter.Position + Vector3.new((place - 2) * 3, 3, 0))
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
	return nil
end
folder.Parent = ReplicatedStorage

local wanted = args.clients or 1
local deadline = os.clock() + (args.seconds or 45) + 60
local function finished(): boolean
	local count = 0
	for _, entry in watched do
		count += if entry.done then 1 else 0
	end
	return count >= wanted
end
while not finished() and os.clock() < deadline do
	task.wait(0.1)
end
check("SETUP", "every client reported", finished(), "")
measures.server = { worstFrame = serverWorst, framesOver50ms = serverLong }
local failed = 0
for _, entry in checks do
	failed += if entry.pass then 0 else 1
end
StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems, measures = measures })
