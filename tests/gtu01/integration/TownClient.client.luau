--!strict
-- GT-U01 suite, client half. Waits for the folder that only the server half creates. Every step is a key press or a
-- push of the stick, through the same InputActions as a person's.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild("GTU01Test", 5)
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
local UptownArt = require(town:WaitForChild("UptownArt")) :: any

local function check(id: string, name: string, pass: boolean, detail: string?)
	report:FireServer("check", id, name, pass, detail or "")
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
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

local function waitStatus(status: string?, seconds: number?): boolean
	return drive(seconds or 2, function()
		local contract = contractOf()
		return (if contract then contract.status else nil) == status
	end)
end

-- Walks through the points, one after the other. False if one of them is not reached in time.
local legs: { number } = {}
local function follow(points: { Vector2 }, seconds: number): boolean
	local deadline = time() + seconds
	table.clear(legs)
	for _, point in points do
		table.insert(legs, math.round((deadline - time()) * 10) / 10)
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
	drive(0.6, function()
		return #refusals > since
	end)
	return refusals[since + 1] or ""
end

local function takeContract(row: number, templateId: string): boolean
	press(interactBinding)
	drive(1, function()
		return ContractBoard.isOpen()
	end)
	task.wait(0.1)
	press(rowBindings[row])
	if not waitStatus("ACCEPTED") or contractOf().templateId ~= templateId then
		return false
	end
	task.wait(0.1)
	press(interactBinding)
	return waitStatus("IN_TRANSIT", 2.5)
end

local function deliver(): boolean
	press(interactBinding)
	return waitStatus(nil)
end

local function credits(): number
	return Courier.getSnapshot().credits
end

-- Roles ----------------------------------------------------------------------------------------------------

local function walker()
	goTo(-6, 5)
	check("U01", "Clock Parts is the third offer at Dispatch", takeContract(3, "TOWER"), `{contractOf() and contractOf().templateId}`)
	drive(1, function()
		return hud("Objective") == UptownStrings.get("objective.deliver.TOWER_CLOCK")
	end)
	check("U01", "the plate shows the open way while gravity is DOWN", hud("Hint") == UptownStrings.get("hint.tower.down"), hud("Hint"))
	local startedAt = time()
	local arrived = follow({ Vector2.new(0, 0), Vector2.new(-40, 0), Vector2.new(-56, -2), Vector2.new(-70, -5), Vector2.new(-72, -8.4) }, 9)
	report:FireServer("measure", "secondsToTower", time() - startedAt)
	check("U01", "walks from Dispatch to the keeper's counter down the street", arrived, tostring(root().Position))
	check("U01", "Clock Parts delivered: 120 Credits, 1 Rep", deliver() and credits() == 120 and Courier.getSnapshot().reputation == 1, hud("Wallet"))
	check("U03", "the same contract is refused until gravity flips", send("ACCEPT", "TOWER") ~= "", refusals[#refusals])
	check("U02", "the next objective is the nearest open counter, Pip's", drive(1, function()
		return hud("Objective") == UptownStrings.get("objective.next.MARKET_PIP")
	end), hud("Objective"))

	follow({ Vector2.new(-74, 0), Vector2.new(-74, 20), Vector2.new(-70, 30.6) }, 7)
	check("U02", "takes Fresh Fruit at the market", takeContract(1, "PRODUCE"), `{contractOf() and contractOf().templateId} at {root().Position}`)
	waitUntil(phaseStart(2) + 0.6)
	check("U02", "the plate shows the covered way once gravity is UP", drive(1, function()
		return hud("Hint") == UptownStrings.get("hint.produce.up")
	end), hud("Hint"))
	-- market, garden walk, tower, arcade, crossing, passage, shelter: all under a roof
	local lifted, highest = false, 0
	local watch = RunService.PostSimulation:Connect(function()
		lifted = lifted or stateOf() ~= "GROUNDED"
		highest = math.max(highest, root().Position.Y)
	end)
	startedAt = time()
	arrived = follow({
		Vector2.new(-80, 30), Vector2.new(-83, 25), Vector2.new(-83, -14), Vector2.new(-80, -16), Vector2.new(-72, -17), Vector2.new(-72, -26),
		Vector2.new(-57, -28), Vector2.new(-52.4, -28.6), Vector2.new(-50.5, -33), Vector2.new(-45.5, -33), Vector2.new(-43, -28.8), Vector2.new(3, -28.8), Vector2.new(4.6, -24.6), Vector2.new(8, -21.5), Vector2.new(8, -12),
		Vector2.new(5, -2.5), Vector2.new(-6, -4.6),
	}, 18)
	watch:Disconnect()
	report:FireServer("measure", "secondsUnderRoofs", time() - startedAt)
	check("U04", "walks from the market to Mara under the roofs while gravity is UP", arrived, `{root().Position}; seconds left at each corner: {table.concat(legs, " ")}`)
	check("U04", "and is never lifted on the way", not lifted and highest < 5.5, string.format("lifted %s, highest %.1f", tostring(lifted), highest))
	check("U02", "Fresh Fruit delivered in UP: 240 Credits", deliver() and credits() == 240, hud("Wallet"))
	report:FireServer("done", "route")
end

local function flyer()
	check("U03", "a contract of the market is refused at Dispatch", send("ACCEPT", "PRODUCE") == "WRONG_PLACE", refusals[#refusals])
	local reached = follow({ Vector2.new(-40, 2), Vector2.new(-56.5, -5) }, 8)
	check("U05", "walks to a ring of the square", reached, tostring(root().Position))
	check("U03", "a contract of Dispatch is refused in the square", send("ACCEPT", "TOWER") == "WRONG_PLACE", refusals[#refusals])
	waitUntil(phaseStart(2) - 1.5)
	press(anchorBinding)
	waitUntil(phaseStart(2) + 3)
	check("U05", "holds the ring through the flip", stateOf() == "ANCHORED" and root().Position.Y < 9, `{stateOf()} y={math.round(root().Position.Y)}`)
	press(anchorBinding)
	local before = ask:InvokeServer("truth").recoverCount
	local highest = 0
	drive(6, function()
		highest = math.max(highest, root().Position.Y)
		return false
	end)
	local position = root().Position
	check("U06", "rises, and the net over the square holds them", highest > 38 and highest < 46 and position.Y > 38, string.format("highest %.1f, now %.1f", highest, position.Y))
	waitUntil(phaseStart(3))
	local landed = drive(5, function()
		return stateOf() == "GROUNDED" and root().Position.Y < 6
	end)
	check("U06", "and falls back into the square when gravity is DOWN", landed and root().Position.X < -50, tostring(root().Position))
	check("U06", "without a recovery", ask:InvokeServer("truth").recoverCount == before, `{before} -> {ask:InvokeServer("truth").recoverCount}`)

	-- the porch of the tower is a checkpoint
	ask:InvokeServer("place", Vector3.new(-72, 4, -16))
	task.wait(0.5)
	follow({ Vector2.new(-72, -4.5), Vector2.new(-58, 0) }, 4)
	press(recoverBinding)
	check("U07", "after a visit to the tower, Back to Safety returns there", drive(2, function()
		return (root().Position * Vector3.new(1, 0, 1) - Vector3.new(-72, 0, -16)).Magnitude < 4
	end), tostring(root().Position))

	-- the lookout, by the bridge
	ask:InvokeServer("place", Vector3.new(-44, 64, -16))
	task.wait(0.4)
	local crossed = follow({ Vector2.new(-60, -16), Vector2.new(-65.6, -15), Vector2.new(-65.8, -9.8), Vector2.new(-74, -9.8) }, 6)
	check("U08", "crosses the bridge to the lookout, level with Roof 7", crossed and math.abs(root().Position.Y - 63) < 1.5, tostring(root().Position))
	waitUntil(phaseStart(4) + 2)
	check("U08", "and stands there in UP", stateOf() == "GROUNDED" and root().Position.Y < 65, `{stateOf()} y={math.round(root().Position.Y)}`)
	report:FireServer("done", "route")
end

local function late()
	local ready = drive(40, function()
		return UptownArt.isReady()
	end)
	check("U09", "the block is drawn for a late client", ready, "")
	local dials = workspace.GT002Art.ClockgateSquare.Clocks:GetChildren()
	local worst = 0
	for _ = 1, 20 do
		task.wait(0.05)
		local clock = GravityState.resolve(DisplayClock.now())
		for _, dial in dials do
			local needle = dial:FindFirstChild("Needle") :: BasePart
			local direction = dial.CFrame:VectorToObjectSpace(needle.CFrame.UpVector)
			local shown = (math.atan2(-direction.X, direction.Y) / (2 * math.pi)) % 1
			local real = clock.elapsed / (clock.endsAt - clock.startedAt)
			worst = math.max(worst, math.min(math.abs(real - shown), 1 - math.abs(real - shown)))
		end
	end
	local seconds = worst * (folder:GetAttribute("UpSeconds") :: number)
	check("U09", "and its four dials agree with the server's clock", #dials == 4 and seconds < 1.2, string.format("%d dials, at most %.2f s behind", #dials, seconds))
	local moved = 0
	for _, origin in game:GetService("CollectionService"):GetTagged("UptownFolk") do
		moved += if origin.Parent and #origin.Parent:GetChildren() > 1 then 1 else 0
	end
	check("U09", "the people of the block are there", moved >= 10, `{moved} people`)
	report:FireServer("done", "route")
end

root()
while player:GetAttribute("TestRole") == nil do
	task.wait()
end
local role = player:GetAttribute("TestRole")
if role ~= "LATE" then
	while not SyncGate.isOpen() or Courier.getSnapshot() == nil do
		task.wait()
	end
	report:FireServer("done", "ready")
	while folder:GetAttribute("StartedAt") == nil do
		task.wait()
	end
end
local ok, message = xpcall(if role == "WALKER" then walker elseif role == "FLYER" then flyer else late, debug.traceback)
if not ok then
	check("SETUP", "client script ran to the end", false, message)
	report:FireServer("done", "route")
end
stop()
