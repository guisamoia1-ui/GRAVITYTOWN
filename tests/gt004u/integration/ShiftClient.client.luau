--!strict
-- GT-004-U suite, client half. Waits for the folder that only the server half creates. Every step is a key press or a
-- push of the stick, through the same InputActions as a person's.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local CollectionService = game:GetService("CollectionService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild("GT004UTest", 5)
if folder == nil then
	return
end

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local request = GravityTown:WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local player = Players.LocalPlayer
local scripts = player:WaitForChild("PlayerScripts")
local lab = scripts:WaitForChild("GravityLabClient")
local town = scripts:WaitForChild("GravityTownClient")
local SyncGate = require(lab:WaitForChild("SyncGate")) :: any
local DisplayClock = require(lab:WaitForChild("DisplayClock")) :: any
local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState")) :: any
local Courier = require(town:WaitForChild("Courier")) :: any
local ContractBoard = require(town:WaitForChild("ContractBoard")) :: any
local Dialogue = require(town:WaitForChild("Dialogue")) :: any
local PlainTown = require(town:WaitForChild("PlainTown")) :: any
local Quality = require(town:WaitForChild("Quality")) :: any
local ShiftGuide = require(town:WaitForChild("ShiftGuide")) :: any
local UptownArt = require(town:WaitForChild("UptownArt")) :: any
local Vista = require(town:WaitForChild("Vista")) :: any
local function check(id: string, name: string, pass: boolean, detail: string?)
	report:FireServer("check", id, name, pass, detail or "")
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

-- How wrong the time on the screen has been since this client joined, against the server's own.
local worstClock, clockFrames = 0, 0
local clockWatch: RBXScriptConnection
clockWatch = RunService.PreRender:Connect(function()
	local lead = GravityState.getLead()
	if SyncGate.isOpen() then
		clockWatch:Disconnect()
	elseif lead then
		clockFrames += 1
		worstClock = math.max(worstClock, math.abs(DisplayClock.now() - (time() - lead)))
	end
end)

local refusals: { string } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	end
end)

-- Pilot ----------------------------------------------------------------------------------------------------

local function scripted(action: Instance): any
	local binding = Instance.new("InputBinding")
	binding.Name = "TestBinding"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	return binding
end

local moveBinding = scripted(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
local anchorBinding = scripted(player:WaitForChild("GravityLabContext"):WaitForChild("AnchorAction"))
local recoverBinding = scripted(player.GravityLabContext:WaitForChild("RecoverAction"))
local courierContext = GravityTown:WaitForChild("CourierContext")
local interactBinding = scripted(courierContext:WaitForChild("InteractAction"))
local rowBindings = {}
for row = 1, 4 do
	rowBindings[row] = scripted(courierContext:WaitForChild(`BoardAction{row}`))
end

local function root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end

local function stateOf(): string
	return tostring(root():GetAttribute("GT_State"))
end

local function press(binding: any)
	binding:Fire(true)
	task.wait(0.05)
	binding:Fire(false)
	task.wait(0.05)
end

local function stop()
	moveBinding:Fire(Vector2.zero)
end

local function steer(target: Vector3, near: number): boolean
	local offset = (target - root().Position) * Vector3.new(1, 0, 1)
	if offset.Magnitude < near then
		stop()
		return true
	end
	local camera = workspace.CurrentCamera.CFrame
	local forward = (camera.LookVector * Vector3.new(1, 0, 1)).Unit
	local right = (camera.RightVector * Vector3.new(1, 0, 1)).Unit
	moveBinding:Fire(Vector2.new(offset.Unit:Dot(right), offset.Unit:Dot(forward)))
	return false
end

local function phaseStart(phaseId: number): number
	local down, up = folder:GetAttribute("DownSeconds") :: number, folder:GetAttribute("UpSeconds") :: number
	local before = phaseId - 1
	return (folder:GetAttribute("StartedAt") :: number) + math.ceil(before / 2) * down + math.floor(before / 2) * up
end

local function waitUntil(moment: number)
	while time() < moment do
		task.wait()
	end
end

-- The time() of a client that has just joined jumps to the server's when it synchronizes. A wait on it alone would be over at
-- once, so it is over only when both clocks say so.
local function drive(seconds: number, step: () -> boolean?): boolean
	local deadline, realDeadline = time() + seconds, os.clock() + seconds
	while time() < deadline or os.clock() < realDeadline do
		if step() then
			stop()
			return true
		end
		task.wait()
	end
	stop()
	return false
end

local function goTo(x: number, z: number, seconds: number?): boolean
	return drive(seconds or 8, function()
		return steer(Vector3.new(x, 0, z), 1.2)
	end)
end

local function contractOf(): any
	local snapshot = Courier.getSnapshot()
	return snapshot and snapshot.contract
end

-- How much longer an answer may take on a slow network. Nothing on a normal one: there the limits stay as they were.
local function slow(): number
	local ping = game:GetService("Players").LocalPlayer:GetNetworkPing()
	return if ping > 0.08 then 1.2 else 0
end

local function waitStatus(status: string?, seconds: number?): boolean
	return drive((seconds or 2) + slow(), function()
		local contract = contractOf()
		return (if contract then contract.status else nil) == status
	end)
end

local function follow(points: { Vector2 }, seconds: number): boolean
	local deadline = time() + seconds
	for _, point in points do
		if not goTo(point.X, point.Y, math.max(0, deadline - time())) then
			return false
		end
	end
	return true
end

local function hud(name: string): string
	local card = player.PlayerGui:FindFirstChild("CourierHud") and player.PlayerGui.CourierHud:FindFirstChild("Card")
	local label = card and card:FindFirstChild(name)
	return if label and label.Visible then label.Text else ""
end

local function send(action: any, id: any): string
	local since = #refusals
	request:FireServer(action, id)
	drive(0.6 + slow(), function()
		return #refusals > since
	end)
	return refusals[since + 1] or ""
end

local lastTake = "" -- which step of taking a contract was reached, for the report
local function takeContract(row: number, templateId: string): boolean
	local before = `at {root().Position}, {stateOf()}, scene {Vista.isPlaying()}`
	press(interactBinding)
	local opened = drive(1, function()
		return ContractBoard.isOpen()
	end)
	lastTake = `{before}, board opened {opened}`
	task.wait(0.1)
	local since = #refusals
	press(rowBindings[row])
	local accepted = waitStatus("ACCEPTED")
	lastTake ..= `, accepted {accepted}, refused {refusals[since + 1]}`
	if not accepted or contractOf().templateId ~= templateId then
		return false
	end
	task.wait(0.1)
	since = #refusals
	press(interactBinding)
	local taken = waitStatus("IN_TRANSIT", 2.5)
	lastTake ..= `; board open {ContractBoard.isOpen()}, taken {taken}, refused {refusals[since + 1]}`
	return taken
end

local function deliver(): boolean
	press(interactBinding)
	return waitStatus(nil)
end

local function credits(): number
	return Courier.getSnapshot().credits
end

-- Roles ----------------------------------------------------------------------------------------------------

local function says(key: string): boolean
	return drive(1.5, function()
		return hud("Objective") == UptownStrings.get(key)
	end)
end

local function progress(): string
	local status, count, total = ShiftGuide.status()
	return `{status} {count}/{total}`
end

local function guidance(): any
	local view = Courier.view()
	return view and view.guidance
end

-- What the rules of the game need, seen from this client. It must not depend on how much is drawn.
local function playable(): string
	local colliders, solid, rings, terminals, signs = 0, 0, 0, 0, 0
	for _, part in workspace.GT002Art:GetDescendants() do
		if part:IsA("BasePart") and part.Name == "Collider" then
			colliders += 1
			solid += if part.CanCollide then 1 else 0
		end
	end
	for _, anchor in CollectionService:GetTagged("GravityAnchor") do
		rings += if anchor:IsDescendantOf(workspace) then 1 else 0
	end
	for _, sign in CollectionService:GetTagged("UptownSign") do
		local gui = sign:FindFirstChildWhichIsA("SurfaceGui", true)
		signs += if gui == nil or gui.Enabled then 1 else 0
	end
	for _, terminal in CollectionService:GetTagged("DeliveryTerminal") do
		terminals += if terminal:IsDescendantOf(workspace) then 1 else 0
	end
	return `{colliders} colliders, {solid} solid, {rings} rings, {signs} signs, {terminals} counters`
end

local function rookie()
	local spoken = {}
	Dialogue.onSpoken(function()
		table.insert(spoken, Dialogue.current())
	end)
	check("S01", "the shift starts at Dispatch with nothing done", progress() == "ACTIVE 0/7" and says("shift.take.LOCAL"), `{progress()}; {hud("Objective")}`)
	goTo(-6, 5)
	check("S01", "the first step gives the controls back from the arrival scene", not Vista.isPlaying() and workspace.CurrentCamera.CameraType == Enum.CameraType.Custom, tostring(root().Position))
	check("S02", "takes the recommended contract, Local Dispatch", guidance().recommend == "LOCAL" and takeContract(1, "LOCAL"), `{contractOf() and contractOf().templateId}; {lastTake}`)
	local id = contractOf() and contractOf().id
	goTo(-6, -5)
	check("S02", "delivered: one step done and the tower is next", deliver() and credits() == 100 and progress() == "ACTIVE 1/7" and says("shift.take.TOWER"), `{progress()}; {hud("Objective")}`)
	for _ = 1, 12 do
		request:FireServer("DELIVER", id)
	end
	task.wait(0.4)
	check("S06", "asking twelve times for the same reward changes neither money nor shift", credits() == 100 and progress() == "ACTIVE 1/7", `{credits()} Credits; {progress()}`)

	goTo(-6, 5)
	check("S02", "takes Clock Parts", takeContract(3, "TOWER"), `{contractOf() and contractOf().templateId}`)
	follow({ Vector2.new(0, 0), Vector2.new(-40, 0), Vector2.new(-56, -2), Vector2.new(-70, -5), Vector2.new(-72, -8.4) }, 9)
	check("S03", "the Keeper has something to show after the delivery", deliver() and credits() == 220 and says("shift.clock"), `{progress()}; {hud("Objective")}`)
	press(interactBinding)
	local looked = drive(1, Vista.isPlaying)
	drive(9, function()
		return not Vista.isPlaying()
	end)
	check("S03", "looks up at the clock and gets the camera back", looked and progress() == "ACTIVE 3/7" and workspace.CurrentCamera.CameraType == Enum.CameraType.Custom, progress())
	check("S03", "the lesson pays nothing", credits() == 220, `{credits()} Credits`)
	check("S04", "the ring is next", says("shift.clip"), hud("Objective"))
	goTo(-78, -6, 3)
	press(anchorBinding)
	waitUntil(phaseStart(2) + 1)
	check("S04", "holds the ring through the turn: the lesson is done", stateOf() == "ANCHORED" and progress() == "ACTIVE 4/7" and says("shift.clip.stay"), `{stateOf()}; {progress()}; {hud("Objective")}`)
	press(anchorBinding)
	drive(4, function()
		return root().Position.Y > 36
	end)
	check("S04", "lets go and rises over the open square: its net is gone since GT-B02", root().Position.Y > 36 and stateOf() == "FREE", `{root().Position}; {stateOf()}`)
	press(recoverBinding)
	check("S04", "Back to Safety returns to the tower, with everything kept", drive(2, function()
		return (root().Position * Vector3.new(1, 0, 1) - Vector3.new(-72, 0, -8.5)).Magnitude < 6 and stateOf() == "GROUNDED"
	end) and progress() == "ACTIVE 4/7" and credits() == 220, `{root().Position}; {progress()}`)
	check("S04", "Fresh Fruit is next", says("shift.take.PRODUCE"), hud("Objective"))
	check("S02", "whoever receives a box has a word for the courier, once", #string.split(table.concat(spoken, " "), "say.receive.LOCAL") == 2, table.concat(spoken, ", "))
	report:FireServer("done", "route")
	-- still here while the others play: nobody else's work may move this shift
	task.wait(24)
	check("S05", "the others' work has not moved this shift", progress() == "ACTIVE 4/7", progress())
end

local function veteran()
	ShiftGuide.setSkipped(true)
	check("S08", "skipped, the ordinary objective is back", ShiftGuide.status() == "SKIPPED" and says("objective.first"), hud("Objective"))
	goTo(-6, 5)
	takeContract(1, "LOCAL")
	goTo(-6, -5)
	check("S08", "contracts work as always without the shift", deliver() and credits() == 100, `{credits()} Credits; {lastTake}`)
	ShiftGuide.setSkipped(false)
	check("S08", "resumed, it knows what was done in between", progress() == "ACTIVE 1/7" and says("shift.take.TOWER"), `{progress()}; {hud("Objective")}`)

	goTo(-6, 5)
	check("S09", "takes the Upper Courier before the shift asks for it", takeContract(2, "UPPER") and says("objective.deliver.ROOF7_UPPER"), hud("Objective"))
	goTo(-15, 3.4)
	press(anchorBinding)
	check("S09", "and is told to hold until UP", drive(1.5, function()
		return hud("Hint") == UptownStrings.get("shift.up.held", { seconds = "" }) or string.find(guidance() and guidance().stage or "", "HELD", 1, true) ~= nil
	end), `{guidance() and guidance().stage}; {hud("Hint")}`)
	local levels = {}
	for _, level in { "LOW", "HIGH", "BALANCED" } do
		Quality.choose(level)
		task.wait(0.6)
		table.insert(levels, playable())
	end
	Quality.choose("AUTO")
	check("S10", "rings, counters, signs and walls are the same at every level of quality", levels[1] == levels[2] and levels[2] == levels[3], levels[1])
	waitUntil(phaseStart(2) + 0.6)
	press(anchorBinding)
	local landed = drive(9, function()
		local y = root().Position.Y
		if y > 63 then
			steer(Vector3.new(-1, 0, 4.8), 1)
		elseif y < 25 then
			steer(Vector3.new(-36, 0, 7), 0.5)
		elseif y < 48 then
			steer(Vector3.new(-36, 0, -7), 0.5)
		else
			steer(Vector3.new(-31, 0, 0), 0.5)
		end
		return y > 55 and stateOf() == "GROUNDED"
	end)
	goTo(-1, 4.8, 3)
	check("S09", "delivers on Roof 7; the view comes first there", landed and deliver() and credits() == 240 and says("shift.look"), `{root().Position}; {hud("Objective")}`)
	press(interactBinding)
	drive(1, Vista.isPlaying)
	goTo(-8, 4.8, 2)
	check("S09", "a step ends the look at once and it still counts", not Vista.isPlaying() and says("shift.take.RETURN"), hud("Objective"))
	goTo(-1, 4.8, 2)
	check("S09", "takes the Return Courier", takeContract(1, "RETURN"), `{contractOf() and contractOf().templateId}`)

	local old = player.Character
	ask:InvokeServer("kill")
	drive(9, function()
		return player.Character ~= old and player.Character ~= nil and player.Character:FindFirstChild("HumanoidRootPart") ~= nil
	end)
	drive(3, function()
		return contractOf() == nil and stateOf() == "GROUNDED"
	end)
	local truth = ask:InvokeServer("truth")
	check("S11", "a lost avatar loses the cargo and no money", truth.contract == nil and truth.credits == 240, `{truth.credits} Credits`)
	check("S11", "and the shift goes on where it was, with the same two steps done", drive(2, function()
		return progress() == "ACTIVE 2/7" and guidance() ~= nil
	end), `{progress()}; {hud("Objective")}`)
	report:FireServer("done", "route")
end

local function late()
	drive(30, function()
		return UptownArt.isReady() and Courier.getSnapshot() ~= nil and SyncGate.isOpen()
	end)
	check("S05", "whoever joins late is shown the right time from the first moment", worstClock < 2.1 and clockFrames > 0, string.format("off by at most %.2f s in %d frames", worstClock, clockFrames))
	check("S12", "a client without editable meshes shows the plain town", PlainTown.isShown(), playable())
	local visible = 0
	for _, part in workspace.GT002Art:GetDescendants() do
		visible += if part:IsA("BasePart") and part.Name == "Collider" and part.Transparency == 0 then 1 else 0
	end
	check("S12", "its walls, counters and rings can be seen", visible > 150 and CollectionService:GetTagged("GravityAnchor")[1].Transparency < 1, `{visible} plain parts`)
	check("S05", "whoever joins late has a whole shift ahead, whatever the others did", progress() == "ACTIVE 0/7" and says("shift.take.LOCAL"), `{progress()}; {hud("Objective")}`)
	goTo(-6, 5)
	local button = player.PlayerGui.CourierHud.InteractButton
	drive(3, function()
		return button.Visible and string.find(button.Text, "CONTRACTS", 1, true) ~= nil
	end)
	local seen = `{button.Text} at {root().Position}, {stateOf()}`
	local took = takeContract(1, "LOCAL")
	local cargo = player.Character and player.Character:FindFirstChild("CarriedCargo")
	check("S12", "and can work: the box in the arms is a plain one", took and cargo ~= nil and cargo:FindFirstChild("PlainBox", true) ~= nil, `{contractOf() and contractOf().status}; {seen}; board {ContractBoard.isOpen()}; {refusals[#refusals]}`)
	goTo(-6, -5)
	check("S12", "delivered and paid", deliver() and credits() == 100 and progress() == "ACTIVE 1/7", `{credits()} Credits; {progress()}`)
	report:FireServer("done", "route")
end

root()
while player:GetAttribute("TestRole") == nil do
	task.wait()
end
local role = player:GetAttribute("TestRole")
if role ~= "LATE" then
	while not SyncGate.isOpen() or Courier.getSnapshot() == nil or not UptownArt.isReady() do
		task.wait()
	end
	report:FireServer("done", "ready")
	while folder:GetAttribute("StartedAt") == nil do
		task.wait()
	end
end
local ok, message = xpcall(if role == "ROOKIE" then rookie elseif role == "VETERAN" then veteran else late, debug.traceback)
if not ok then
	check("SETUP", "client script ran to the end", false, message)
	report:FireServer("done", "route")
end
stop()
