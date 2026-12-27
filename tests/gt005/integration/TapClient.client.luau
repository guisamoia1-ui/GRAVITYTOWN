--!strict
-- Short taps (GT-001-B1), client half: see TapServer. It presses through the same InputActions as the key and the screen
-- button.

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

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TAPS_OF_EACH = 26
local APART = 0.72 -- longer than the longest press the client keeps up
local RING = Vector3.new(-28, 3, 3) -- on the ground, within reach of the first ring

local player = Players.LocalPlayer
local report = ReplicatedStorage:WaitForChild("TapTest"):WaitForChild("Report") :: RemoteFunction
local SyncGate = require(player:WaitForChild("PlayerScripts"):WaitForChild("GravityLabClient"):WaitForChild("SyncGate"))

local function scripted(name: string): any
	local binding = Instance.new("InputBinding")
	binding.Name = "TestBinding"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = player:WaitForChild("GravityLabContext"):WaitForChild(name)
	return binding
end
local anchorBinding, recoverBinding = scripted("AnchorAction"), scripted("RecoverAction")
local anchorAction = player.GravityLabContext.AnchorAction :: InputAction

-- seconds == 0 is one frame
local function tap(binding: any, seconds: number)
	binding:Fire(true)
	task.wait(seconds)
	binding:Fire(false)
end

local function root(): BasePart
	return (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart") :: BasePart
end

local function check(name: string, pass: boolean, detail: string)
	report:InvokeServer("check", { id = "B1", name = name, pass = pass, detail = detail })
end

root()
while not SyncGate.isOpen() do
	task.wait()
end
task.wait(1)

local kinds: { string } = {}
for _ = 1, TAPS_OF_EACH do
	table.insert(kinds, "one frame")
	table.insert(kinds, "50 ms")
end
Random.new(3):Shuffle(kinds)
-- A tap shorter than one frame of this client can be over before its engine looks at the button. No game can see that one,
-- so it is reported but not counted as lost on the way.
local registered = 0
anchorAction.Pressed:Connect(function()
	registered += 1
end)
local taps = {}
for _, kind in kinds do
	local from = os.clock()
	local before, at = registered, time()
	tap(anchorBinding, if kind == "50 ms" then 0.05 else 0)
	while os.clock() - from < APART do
		task.wait()
	end
	table.insert(taps, { kind = kind, at = at, registered = registered > before })
end
report:InvokeServer("taps", taps)

if not args.load then
	-- What the player sees: one quick tap holds the ring for good, another lets go, and a third goes back to safety
	report:InvokeServer("place", RING)
	task.wait(1)
	report:InvokeServer("pause") -- forget the pauses until here
	local unseen, longest = 0, 0
	local watch = RunService.Heartbeat:Connect(function(delta)
		longest = math.max(longest, delta)
	end)
	-- A tap this engine never registered is made again, as above; one that it registered must do its work.
	local function ringTap()
		for _ = 1, 3 do
			local before = registered
			tap(anchorBinding, 0)
			task.wait(0.2)
			if registered > before then
				break
			end
			unseen += 1
		end
		task.wait(0.8)
	end
	if report:InvokeServer("state") == "ANCHORED" then
		ringTap()
	end
	local held, freed = 0, 0
	for _ = 1, 4 do
		ringTap()
		held += if report:InvokeServer("state") == "ANCHORED" and root():GetAttribute("GT_State") == "ANCHORED" then 1 else 0
		ringTap()
		freed += if report:InvokeServer("state") ~= "ANCHORED" and root():GetAttribute("GT_State") ~= "ANCHORED" then 1 else 0
	end
	watch:Disconnect()
	local pauses = string.format("%d over between two frames, longest pause %.2f s here, %.2f s on the server", unseen, longest, report:InvokeServer("pause"))
	check("a one-frame tap holds the ring, on both sides", held == 4, `{held} of 4; {pauses}`)
	check("another one lets go, on both sides", freed == 4, `{freed} of 4; {pauses}`)
	local before = root():GetAttribute("GT_RecoverCount") :: number
	local asked = 0
	local recoverAction = player.GravityLabContext.RecoverAction :: InputAction
	recoverAction.Pressed:Connect(function()
		asked += 1
	end)
	local tries = 0
	repeat
		tries += 1
		tap(recoverBinding, 0)
		task.wait(1)
	until asked > 0 or tries == 3
	check("a one-frame tap on Back to Safety works, once", asked == 1 and root():GetAttribute("GT_RecoverCount") == before + 1, `{before} to {root():GetAttribute("GT_RecoverCount")}; {tries - asked} over between two frames`)
end
report:InvokeServer("done")
