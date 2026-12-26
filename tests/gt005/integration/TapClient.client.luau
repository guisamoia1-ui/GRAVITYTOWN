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
	if report:InvokeServer("state") == "ANCHORED" then
		tap(anchorBinding, 0)
		task.wait(1)
	end
	local held, freed = 0, 0
	for _ = 1, 4 do
		tap(anchorBinding, 0)
		task.wait(1)
		held += if report:InvokeServer("state") == "ANCHORED" and root():GetAttribute("GT_State") == "ANCHORED" then 1 else 0
		tap(anchorBinding, 0)
		task.wait(1)
		freed += if report:InvokeServer("state") ~= "ANCHORED" and root():GetAttribute("GT_State") ~= "ANCHORED" then 1 else 0
	end
	check("a one-frame tap holds the ring, on both sides", held == 4, `{held} of 4`)
	check("another one lets go, on both sides", freed == 4, `{freed} of 4`)
	local before = root():GetAttribute("GT_RecoverCount") :: number
	tap(recoverBinding, 0)
	task.wait(1)
	check("a one-frame tap on Back to Safety works, once", root():GetAttribute("GT_RecoverCount") == before + 1, `{before} to {root():GetAttribute("GT_RecoverCount")}`)
end
report:InvokeServer("done")
