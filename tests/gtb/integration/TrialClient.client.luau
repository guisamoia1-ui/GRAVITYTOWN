--!strict
-- Trial suite, client half: see TrialServer. The requests are the ones the buttons send; the avatar is put at each place.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("TrialTest", 5)
if folder == nil then
	return
end

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local TrialRules = require(GravityTown:WaitForChild("TrialRules"))
local request = GravityTown:WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local player = Players.LocalPlayer
local scripts = player:WaitForChild("PlayerScripts")
local SyncGate = require(scripts:WaitForChild("GravityLabClient"):WaitForChild("SyncGate")) :: any
local town = scripts:WaitForChild("GravityTownClient")
local Courier = require(town:WaitForChild("Courier")) :: any
local Descent = require(town:WaitForChild("Descent")) :: any
local ChoiceScreen = require(town:WaitForChild("ChoiceScreen")) :: any
local PlayerInput = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Simulation"):WaitForChild("PlayerInput")) :: any

local function check(id: string, name: string, pass: boolean, detail: any)
	report:FireServer("check", id, name, pass, tostring(detail))
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local refused: { string } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refused, `{data.action} {data.reason}`)
	end
end)

local function untilTrue(seconds: number, what: () -> any): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if what() then
			return true
		end
		task.wait()
	end
	return false
end
local function root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end
local function save(): any
	return Courier.getSave()
end
local function beat(): number
	return if save().trial then save().trial.beat else -1
end
local function carries(): boolean
	return player.Character ~= nil and (player.Character :: Model):FindFirstChild("CarriedCargo") ~= nil
end
local function stand(at: Vector3)
	ask:InvokeServer("place", at + Vector3.new(0, 3, 0))
	untilTrue(8, function()
		return (root().Position - at).Magnitude < 5 and root():GetAttribute("GT_State") == "GROUNDED"
	end)
	task.wait(0.4)
end
-- One beat, the way its button does it. Returns whether exactly one more is behind this courier.
local function play(step: string): boolean
	local before = beat()
	local now = TrialRules.Beats[before + 1]
	if now and now.at then
		stand(now.at)
	end
	request:FireServer("TRIAL", step)
	return untilTrue(5, function()
		return beat() == before + 1 or save().choice ~= "TRIAL"
	end)
end
local function arrive()
	untilTrue(40, function()
		return (save().choice ~= nil or Courier.getSnapshot() ~= nil) and player.Character ~= nil and SyncGate.isOpen()
	end)
end
local function describe(): string
	return `choice {save().choice}, beat {beat()}, answers {table.concat(if save().trial then save().trial.picks else save().picks or {}, "/")}, side {player:GetAttribute("Side")}, carries {carries()}, refused {table.concat(refused, ", ")}`
end

local roles: { [string]: () -> () } = {}

function roles.FIRST()
	arrive()
	check("R01", "a new courier starts the trial at its first beat", save().choice == "TRIAL" and beat() == 0 and Courier.getSnapshot() == nil, describe())
	check("R01", "the desk hands over the pouch", play("STEP") and carries(), describe())
	request:FireServer("TRIAL", "STEP") -- a second press at the same place
	task.wait(1)
	check("R01", "pressing twice does not count twice", beat() == 1 and #refused == 1, describe())
	request:FireServer("TRIAL", "UNDERTOW")
	request:FireServer("CHOOSE", "DOWNTOWN")
	task.wait(1)
	check("R01", "no answer before its question, and no side before the end", beat() == 1 and save().choice == "TRIAL", describe())
	check("R01", "the porter takes it", play("STEP") and not carries(), describe())
	check("R01", "one answer", play("UNDERTOW"), describe())
	check("R01", "the crate up on the bridge", play("STEP") and carries() and beat() == 4, describe())
	report:FireServer("done", "done")
	StudioTestService:LeaveTest() -- the same moment: nothing here waits for a save
end

function roles.VETERAN()
	arrive()
	check("R05", "whoever played before the trial existed gets neither trial nor choice", untilTrue(10, function()
		return Courier.getSnapshot() ~= nil
	end) and save().choice == nil and player:GetAttribute("Side") == "UPTOWN" and Courier.getSnapshot().credits == 290, describe())
	request:FireServer("TRIAL", "STEP")
	request:FireServer("CHOOSE", "DOWNTOWN")
	task.wait(1.5)
	check("R05", "and cannot start one, or change sides, by asking", save().choice == nil and player:GetAttribute("Side") == "UPTOWN", describe())
	report:FireServer("done", "done")
end

function roles.AGAIN()
	arrive()
	check("R02", "back at the same beat, with the same answer", save().choice == "TRIAL" and beat() == 4 and save().trial.picks[1] == "UNDERTOW", describe())
	check("R02", "and with the crate still in hand", untilTrue(5, carries), describe())
	check("R02", "the Inspector takes it", play("STEP") and not carries(), describe())
	check("R02", "the second answer", play("UNDERTOW"), describe())
	check("R02", "the seal", play("STEP") and carries(), describe())
	local binding = Instance.new("InputBinding") :: any
	binding.Name, binding.Type = "TestBinding", Enum.InputBindingType.Scriptable
	binding.Parent = player:WaitForChild(PlayerInput.CONTEXT_NAME):WaitForChild("AnchorAction")
	stand(Vector3.new(-63.8, 0, 128.74)) -- under a ring of Station Square
	binding:Fire(true)
	check("R02", "a ring held counts by itself", untilTrue(5, function()
		return beat() == 8
	end), `{describe()}, {root():GetAttribute("GT_State")}`)
	binding:Fire(false)
	task.wait(0.5)
	check("R02", "up the Grand Ascent", play("STEP") and not carries(), describe())
	check("R02", "the last answer opens the choice", play("UNION") and untilTrue(3, function()
		return save().choice == "OPEN"
	end), describe())
	check("R02", "two answers of three lean to the Undertow, and nothing is decided", save().leaning == "DOWNTOWN" and player:GetAttribute("Side") == nil, `{save().leaning}, {describe()}`)
	report:FireServer("done", "done")
	StudioTestService:LeaveTest()
end

function roles.CHOOSER()
	arrive()
	check("R03", "the trial is not played again: the choice is open at once", save().choice == "OPEN" and save().trial == nil, describe())
	check("R03", "the answers and the advice are still known", save().leaning == "DOWNTOWN" and save().picks ~= nil and save().picks[3] == "UNION", `{save().leaning}, {describe()}`)
	ChoiceScreen.pick("DOWNTOWN")
	task.wait(0.5)
	ChoiceScreen.join()
	check("R03", "the choice is taken", untilTrue(10, function()
		return player:GetAttribute("Side") == "DOWNTOWN" and Courier.getSnapshot() ~= nil
	end), describe())
	check("R03", "and the fall is shown", untilTrue(15, Descent.isPlaying), describe())
	task.wait(3)
	Descent.skip()
	check("R03", "until it is skipped", untilTrue(20, function()
		return not Descent.isPlaying()
	end), describe())
	check("R03", "no money for the trial", Courier.getSnapshot().credits == 0, Courier.getSnapshot().credits)
	report:FireServer("done", "done")
	StudioTestService:LeaveTest()
end

function roles.LAST()
	arrive()
	local fell = untilTrue(10, Descent.isPlaying)
	check("R04", "the next visit starts in Downtown, without trial, choice or fall", not fell and save().choice == nil and player:GetAttribute("Side") == "DOWNTOWN" and Courier.getSnapshot() ~= nil, `{describe()}, fall {fell}`)
	request:FireServer("CHOOSE", "UPTOWN")
	task.wait(1.5)
	check("R04", "and the side is for good", player:GetAttribute("Side") == "DOWNTOWN", describe())
	report:FireServer("done", "done")
end

while player:GetAttribute("TestRole") == nil do
	task.wait()
end
local role = player:GetAttribute("TestRole") :: string
local ok, message = pcall(roles[role])
if not ok then
	check("SETUP", "the role ran to its end", false, message)
	report:FireServer("done", "done")
end
