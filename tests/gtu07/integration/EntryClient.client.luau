--!strict
-- Entry suite (GT-U07), client half: see EntryServer. The stick and the ring key go through the same InputActions as a
-- person's, from the first moment on, and nothing here waits for the town to be drawn.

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
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local folder = ReplicatedStorage:WaitForChild("EntryTest")
local report = folder:WaitForChild("Report") :: RemoteFunction
local seconds, burn = folder:GetAttribute("Seconds") :: number, (folder:GetAttribute("Burn") :: number) / 1000
while player:GetAttribute("JoinedAtMs") == nil do
	task.wait()
end
local joinedAt = player:GetAttribute("JoinedAtMs") :: number
local function since(): number
	return (DateTime.now().UnixTimestampMillis - joinedAt) / 1000
end
local scriptAt = since()

LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:InvokeServer("problem", message)
	end
end)

-- Frames, from here on -------------------------------------------------------------------------------------------
local frames: { { at: number, delta: number } } = {}
local memory: { number } = {}
local lastFrame, currentWorst = os.clock(), 0
RunService.PreRender:Connect(function()
	local now = os.clock()
	local delta = now - lastFrame
	lastFrame = now
	currentWorst = math.max(currentWorst, delta)
	table.insert(frames, { at = since(), delta = delta })
	if #frames % 30 == 0 then
		table.insert(memory, Stats:GetTotalMemoryUsageMb())
	end
	if burn > 0 then -- a slower machine: this much of every frame is gone
		local untilAt = os.clock() + burn
		while os.clock() < untilAt do
		end
	end
end)

local function summary(from: number, to: number): any
	local list: { number } = {}
	local over25, over33, over100 = 0, 0, 0
	for _, frame in frames do
		if frame.at >= from and frame.at < to then
			table.insert(list, frame.delta * 1000)
			over25 += if frame.delta > 0.025 then 1 else 0
			over33 += if frame.delta > 0.0334 then 1 else 0
			over100 += if frame.delta > 0.1 then 1 else 0
		end
	end
	table.sort(list)
	local function at(share: number): number
		return math.round((list[math.max(1, math.ceil(#list * share))] or 0) * 10) / 10
	end
	return { frames = #list, median = at(0.5), p95 = at(0.95), p99 = at(0.99), worst = at(1), over25 = over25, over33 = over33, over100 = over100 }
end

-- Input ------------------------------------------------------------------------------------------------------------
local scripts = player:WaitForChild("PlayerScripts")
local SyncGate = require(scripts:WaitForChild("GravityLabClient"):WaitForChild("SyncGate")) :: any
local town = scripts:WaitForChild("GravityTownClient")
local Courier = require(town:WaitForChild("Courier")) :: any
local UptownArt = require(town:WaitForChild("UptownArt")) :: any
local net = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net")
local request, stateEvent = net:WaitForChild("Request") :: RemoteEvent, net:WaitForChild("State") :: RemoteEvent

local function scripted(action: Instance): any
	local binding = Instance.new("InputBinding")
	binding.Name = "TestBinding"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	return binding
end
local moveBinding = scripted(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
local anchorAction = player:WaitForChild("GravityLabContext"):WaitForChild("AnchorAction") :: InputAction
local anchorBinding = scripted(anchorAction)

local drawnAt: number? = nil
task.spawn(function()
	while not UptownArt.isReady() do
		task.wait()
	end
	drawnAt = since()
end)

-- The stick is pushed from the start, as an impatient person does. When does the avatar follow?
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart") :: BasePart
local bodyAt = since()
local start, steppedAt = root.Position, nil :: number?
while steppedAt == nil and since() < 25 do
	moveBinding:Fire(Vector2.new(0, 1))
	RunService.PreRender:Wait()
	if ((root.Position - start) * Vector3.new(1, 0, 1)).Magnitude > 1 then
		steppedAt = since()
	end
end
moveBinding:Fire(Vector2.zero)

-- How long a message of the game takes there and back, twice a second.
local answers: { number } = {}
local askedAt: number? = nil
stateEvent.OnClientEvent:Connect(function()
	if askedAt then
		table.insert(answers, os.clock() - askedAt)
		askedAt = nil
	end
end)
task.spawn(function()
	while since() < seconds do
		if askedAt == nil then
			askedAt = os.clock()
			request:FireServer("SYNC")
		end
		task.wait(0.5)
	end
end)

-- A contract, taken and picked up as early as possible.
local carriedAt: number? = nil
local refused: { string } = {} -- every refusal, with where the avatar stood
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refused, string.format("%.1f s %s %s at %s", since(), data.action, data.reason, tostring(root.Position)))
	end
end)
task.spawn(function()
	while Courier.getSnapshot() == nil do
		task.wait()
	end
	local first = if player:GetAttribute("Side") == "DOWNTOWN" then { counter = "UNDERCOUNTER", contract = "FIRST_DROP" } else { counter = "DISPATCH_GROUND", contract = "LOCAL" }
	report:InvokeServer("counter", first.counter)
	local deadline = os.clock() + 20
	local placedAfter = 0
	while carriedAt == nil and os.clock() < deadline do
		local state = Courier.getSnapshot()
		local contract = state and state.contract
		local last = refused[#refused]
		if last and string.find(last, "WRONG_PLACE", 1, true) and #refused > placedAfter then
			placedAfter = #refused
			report:InvokeServer("counter", first.counter) -- the others who join pushed it away
		end
		if contract == nil then
			request:FireServer("ACCEPT", first.contract)
		elseif contract.status == "ACCEPTED" then
			request:FireServer("PICK_UP", contract.id)
		else
			carriedAt = since()
			return
		end
		task.wait(0.4)
	end
end)

-- Short taps all the way, one frame long and 50 ms long in turn.
while not SyncGate.isOpen() do
	task.wait()
end
local gateAt = since()
local registered = 0
anchorAction.Pressed:Connect(function()
	registered += 1
end)
local taps = {}
while since() < seconds do
	local kind = if #taps % 2 == 0 then "one frame" else "50 ms"
	local from, before, at, sinceJoin = os.clock(), registered, time(), since()
	currentWorst = 0
	anchorBinding:Fire(true)
	task.wait(if kind == "50 ms" then 0.05 else 0)
	anchorBinding:Fire(false)
	RunService.PreRender:Wait()
	local worst = currentWorst
	while os.clock() - from < 0.72 do -- longer than the longest press the client keeps up
		task.wait()
	end
	table.insert(taps, { kind = kind, at = at, since = sinceJoin, registered = registered > before, worst = worst })
end

table.sort(answers)
table.sort(memory)
local worstOfSecond: { [string]: number } = {}
for _, frame in frames do
	if frame.delta > 0.05 then
		local key = string.format("%02d", math.floor(frame.at))
		worstOfSecond[key] = math.max(worstOfSecond[key] or 0, math.round(frame.delta * 1000))
	end
end
local okPost, received = pcall(function()
	return (require(town:WaitForChild("ArtPost")) :: any).count()
end)
report:InvokeServer("measures", {
	scriptAt = scriptAt, bodyAt = bodyAt, gateAt = gateAt, firstStepHere = steppedAt, drawnAt = drawnAt, carriedAt = carriedAt, refused = refused,
	first30 = summary(0, 30), rest = summary(30, seconds), beforeDrawn = summary(0, drawnAt or 0), afterDrawn = summary(drawnAt or 0, 30),
	worstOfSecond = worstOfSecond,
	answerMedian = answers[math.ceil(#answers / 2)] or 99, answerWorst = answers[#answers] or 99, answers = #answers,
	memoryMedian = memory[math.ceil(#memory / 2)], memoryPeak = memory[#memory],
	artReceivedMB = if okPost then received / 1e6 else nil,
	taps = taps,
})
