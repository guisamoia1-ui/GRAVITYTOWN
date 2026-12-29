--!strict
-- Short taps (GT-001-B1), server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(1, { suite = "TAPS" })              every tap must arrive
--   StudioTestService:ExecuteMultiplayerTestAsync(1, { suite = "TAPS", load = true })  the server stalls 80 to 140 ms, over
--                                                                                     and over: nine taps in ten must
-- A real client taps HOLD ON for one frame and for 50 ms. This half reads the button on every simulation step, as the
-- game does, and counts what arrived. Takes about a minute.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "TAPS" then
	return
end

local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

type Tap = { kind: string, at: number, registered: boolean }

local STALL_SECONDS = NumberRange.new(0.08, 0.14)
local STALL_EVERY = NumberRange.new(0.12, 0.35)
local ARRIVES_WITHIN = 0.62 -- the client gives a press up after 0.6 s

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

local folder = Instance.new("Folder")
folder.Name = "TapTest"
local report = Instance.new("RemoteFunction")
report.Name = "Report"
report.Parent = folder
folder.Parent = ReplicatedStorage

local function rootOf(player: Player?): BasePart?
	local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

ServerStorage:WaitForChild("GravityLabDev"):SetAttribute("DownSeconds", 200) -- gravity stays DOWN for the whole suite

local arrived: { number } = {} -- when the server read a new press
local down = false
RunService:BindToSimulation(function()
	local root = rootOf(Players:GetPlayers()[1])
	local held = root ~= nil and bit32.btest(root:GetAttribute("GT_Held") :: number? or 0, 1)
	if held and not down then
		table.insert(arrived, time())
	end
	down = held
end, Enum.StepFrequency.Hz60)

if args.load then
	local random, nextAt = Random.new(7), os.clock() + 3
	RunService.Heartbeat:Connect(function()
		if os.clock() < nextAt then
			return
		end
		local untilAt = os.clock() + random:NextNumber(STALL_SECONDS.Min, STALL_SECONDS.Max)
		while os.clock() < untilAt do
		end
		nextAt = os.clock() + random:NextNumber(STALL_EVERY.Min, STALL_EVERY.Max)
	end)
end

local longest = 0 -- pause of the server since it was last asked
RunService.Heartbeat:Connect(function(delta)
	longest = math.max(longest, delta)
end)

local done = false
report.OnServerInvoke = function(player: Player, kind: any, value: any): any
	local root = rootOf(player)
	if kind == "place" and root then
		root.CFrame = CFrame.new(value :: Vector3)
		root.AssemblyLinearVelocity = Vector3.zero
	elseif kind == "state" and root then
		return root:GetAttribute("GT_State")
	elseif kind == "pause" then
		local was = longest
		longest = 0
		return was
	elseif kind == "check" then
		check(value.id, value.name, value.pass, value.detail)
	elseif kind == "taps" then
		task.wait(1)
		local used: { [number]: boolean } = {}
		local sent, seen = {} :: { [string]: number }, {} :: { [string]: number }
		local unseen = 0 -- by the client's own engine
		for _, tap in value :: { Tap } do
			if not tap.registered then
				unseen += 1
				continue
			end
			sent[tap.kind] = (sent[tap.kind] or 0) + 1
			seen[tap.kind] = seen[tap.kind] or 0
			for index, at in arrived do
				if not used[index] and at > tap.at - 0.06 and at < tap.at + ARRIVES_WITHIN then
					used[index] = true
					seen[tap.kind] += 1
					break
				end
			end
		end
		for tapKind, count in sent do
			local needed = if args.load then math.floor(count * 0.9) else count
			check("B1", `taps of {tapKind} reach the server`, seen[tapKind] >= needed, `{seen[tapKind]} of {count}, at least {needed} wanted`)
		end
		-- Under load this says how busy the test computer was, not how the game did.
		check("B1", "the client registers its own taps", args.load == true or unseen <= 3, `{unseen} of {#value} were over between two frames`)
		local spare = 0
		for index in arrived do
			spare += if used[index] then 0 else 1
		end
		check("B1", "no tap counts twice", spare == 0, `{spare} presses more than the taps`)
	elseif kind == "done" then
		done = true
	end
	return nil
end

local deadline = os.clock() + 110
while not done and os.clock() < deadline do
	task.wait(0.1)
end
check("SETUP", "the client finished", done, "")
local failed = 0
for _, entry in checks do
	failed += if entry.pass then 0 else 1
end
local result = { total = #checks, failed = failed, checks = checks, problems = problems }
print("[TAPS] " .. HttpService:JSONEncode(result))
StudioTestService:EndTest(result)
