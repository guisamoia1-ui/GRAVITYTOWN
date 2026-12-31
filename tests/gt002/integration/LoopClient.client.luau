--!strict
-- GT-002 delivery suite, client half. Waits for the folder that only the server half creates. COURIER only uses the
-- interface: its key presses go through the same InputActions as a person's. RIVAL also sends requests by hand.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("GT002LoopTest", 5)
if folder == nil then
	return
end

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local net = GravityTown:WaitForChild("Net")
local request = net:WaitForChild("Request") :: RemoteEvent
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local player = Players.LocalPlayer
local scripts = player:WaitForChild("PlayerScripts")
local SyncGate = require(scripts:WaitForChild("GravityLabClient"):WaitForChild("SyncGate")) :: any
local Courier = require(scripts:WaitForChild("GravityTownClient"):WaitForChild("Courier")) :: any
local ContractBoard = require(scripts.GravityTownClient:WaitForChild("ContractBoard")) :: any

local function check(id: string, name: string, pass: boolean, detail: string?)
	report:FireServer("check", id, name, pass, detail or "")
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local notices: { { kind: string, data: any } } = {}
Courier.onNotice(function(kind: string, data: any)
	table.insert(notices, { kind = kind, data = data })
end)
local statesSeen = 0;
(net:WaitForChild("State") :: RemoteEvent).OnClientEvent:Connect(function()
	statesSeen += 1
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
local rowBindings = { scripted(courierContext:WaitForChild("BoardAction1")), scripted(courierContext:WaitForChild("BoardAction2")), scripted(courierContext:WaitForChild("BoardAction3")), scripted(courierContext:WaitForChild("BoardAction4")) }
local MK2_ROW = 4 -- after the contracts; it was 3 until GT-U01 added one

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

local function truth(role: string?): any
	return ask:InvokeServer("truth", role)
end

-- The last refusal after the first `since` notices, or "".
local function refusalSince(since: number): string
	for index = #notices, since + 1, -1 do
		if notices[index].kind == "REFUSED" then
			return notices[index].data.reason
		end
	end
	return ""
end

-- Sends one request by hand and returns the reason it was refused, or "" if it was not within half a second.
local function send(action: any, id: any): string
	local since = #notices
	request:FireServer(action, id)
	drive(0.5 + slow(), function()
		return refusalSince(since) ~= ""
	end)
	return refusalSince(since)
end

local function hud(name: string): string
	local card = player.PlayerGui:FindFirstChild("CourierHud") and player.PlayerGui.CourierHud:FindFirstChild("Card")
	local label = card and card:FindFirstChild(name)
	return if label and label.Visible then label.Text else ""
end

local lastTake = "" -- how far taking a contract got, for the report
-- Opens the board here, takes the offer in this row and picks the cargo up, all with key presses.
local function takeContract(row: number, templateId: string): boolean
	local since, button = #notices, player.PlayerGui.CourierHud.InteractButton.Text
	press(interactBinding)
	local opened = drive(1, function()
		return ContractBoard.isOpen()
	end)
	task.wait(0.1)
	press(rowBindings[row])
	local accepted = waitStatus("ACCEPTED")
	lastTake = `button {button}, board opened {opened}, accepted {accepted}, refused {refusalSince(since)}`
	if not accepted or contractOf().templateId ~= templateId then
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

-- Roles ----------------------------------------------------------------------------------------------------

local function courier()
	local startedAt = time()
	check("D01", "the first objective points at Dispatch", hud("Objective") == UptownStrings.get("objective.first"), hud("Objective"))

	-- LOCAL, gravity DOWN
	goTo(-6, 5)
	local button = player.PlayerGui.CourierHud.InteractButton
	check("D12", "the action button shows up at the counter", drive(1, function()
		return button.Visible and string.find(button.Text, "CONTRACTS", 1, true) ~= nil
	end), button.Text)
	local took = takeContract(1, "LOCAL")
	report:FireServer("measure", "secondsToFirstPickup", time() - startedAt)
	local cargo = player.Character and player.Character:FindFirstChild("CarriedCargo")
	check("D01", "takes LOCAL with the interface alone; the lock closes", took and cargo ~= nil and drive(1, function()
		return cargo:GetAttribute("LockState") == "LOCKED"
	end), `status {contractOf() and contractOf().status} lock {cargo and cargo:GetAttribute("LockState")}, {lastTake}`)
	check("D12", "the plate says LOCKED and where to go", drive(0.5, function()
		return string.find(hud("Cargo"), "LOCKED", 1, true) ~= nil and hud("Objective") == UptownStrings.get("objective.deliver.MARA_GROUND")
	end), `{hud("Cargo")} / {hud("Objective")}`)
	goTo(-6, -5)
	task.wait(0.3)
	check("D02", "standing at the destination pays nothing by itself", contractOf() ~= nil and Courier.getSnapshot().credits == 0, `{Courier.getSnapshot().credits} Credits`)
	check("D01", "LOCAL delivered with gravity DOWN", deliver() and Courier.getSnapshot().credits == 100 and Courier.getSnapshot().reputation == 1, `{hud("Wallet")}`)
	report:FireServer("measure", "secondsToFirstPay", time() - startedAt)

	-- UPPER: pick up, wait at Launch, ride UP
	goTo(-6, 5)
	check("D09", "takes UPPER", takeContract(2, "UPPER"), `{contractOf() and contractOf().status}`)
	goTo(-34, 0)
	waitUntil(phaseStart(2) - 1)
	check("D12", "the hint counts down to UP while waiting", string.find(hud("Hint"), "UP in", 1, true) ~= nil, hud("Hint"))
	waitUntil(phaseStart(2))
	local landed = drive(8, function()
		local y = root().Position.Y
		if y > 63 then
			steer(Vector3.new(-1, 0, 4.8), 1)
		elseif y > 12 and y < 50 then
			steer(Vector3.new(-34, 0, if y < 31 then 60 else -60), 1)
		end
		return y > 55 and stateOf() == "GROUNDED"
	end)
	goTo(-1, 4.8, 3)
	check("D09", "rides UP to Roof 7 with one visible cargo", landed and truth().cargo == 1 and contractOf() ~= nil, `y={math.round(root().Position.Y)}`)
	check("D09", "UPPER delivered on Roof 7", deliver() and Courier.getSnapshot().credits == 240 and Courier.getSnapshot().reputation == 3, hud("Wallet"))

	-- RETURN: drop back when DOWN
	check("D10", "takes RETURN at Roof 7", takeContract(1, "RETURN"), `{contractOf() and contractOf().status}, {lastTake}`)
	waitUntil(phaseStart(3) + 0.1)
	drive(9, function()
		local y = root().Position.Y
		if y > 55 then
			steer(Vector3.new(-31, 0, 0), 1)
		end
		return y < 6 and stateOf() == "GROUNDED"
	end)
	goTo(-6, 5)
	check("D10", "RETURN delivered after dropping to the street", deliver() and Courier.getSnapshot().credits == 380 and Courier.getSnapshot().reputation == 5, hud("Wallet"))
	report:FireServer("measure", "secondsToThreeDeliveries", time() - startedAt)

	-- Mk II, bought from the board, twice
	press(interactBinding)
	task.wait(0.25)
	press(rowBindings[MK2_ROW])
	drive(1.5, function()
		return Courier.getSnapshot().upgrades.MK2 == true
	end)
	report:FireServer("measure", "secondsToUpgrade", time() - startedAt)
	press(rowBindings[MK2_ROW])
	press(rowBindings[MK2_ROW])
	check("D07", "buying again by hand is refused", send("BUY", "MK2") == "OWNED", refusalSince(0))
	local mine = truth()
	check("D11", "Mk II bought once: 80 Credits left, one wrist, the bonus is on", mine.state.credits == 80 and mine.wrists == 1 and mine.airControl == 1.15,
		`{mine.state.credits} Credits, {mine.wrists} wrists, air control {mine.airControl}`)
	if ContractBoard.isOpen() then
		press(interactBinding)
	end

	-- Fly with the Mk II and a cargo, then Back to Safety in flight
	local took2 = takeContract(2, "UPPER")
	local lost = contractOf()
	goTo(-34, 0)
	waitUntil(phaseStart(4))
	drive(6, function()
		local y = root().Position.Y
		if y > 12 then
			steer(Vector3.new(-34, 0, if y < 31 then 60 else -60), 1)
		end
		return y > 50
	end)
	press(recoverBinding)
	local dropped = waitStatus(nil, 2)
	local inFlight = send("DELIVER", if lost then lost.id else "")
	mine = truth()
	check("D04", "Back to Safety in flight ends the contract, unpaid, with no cargo left", took2 and dropped and mine.cargo == 0 and mine.state.contract == nil and mine.state.credits == 80,
		`{mine.state.credits} Credits, {mine.cargo} cargo`)
	drive(3, function()
		return stateOf() == "GROUNDED"
	end)
	task.wait(0.4) -- this client runs a moment ahead of the server
	local afterwards = send("DELIVER", if lost then lost.id else "")
	check("D04", "the lost contract can no longer be delivered", inFlight ~= "" and afterwards == "NO_CONTRACT", `{inFlight}, then {afterwards}`)

	-- Reset with a cargo: money and equipment stay, the contract does not
	-- The last safe place may be either level.
	local above = root().Position.Y > 30
	local reached = if above then goTo(-1, 4.8) else goTo(-6, 5)
	local took3 = takeContract(1, if above then "RETURN" else "LOCAL")
	local before3 = `reached {reached}, {contractOf() and contractOf().status}, at {root().Position}, {stateOf()}, last refusal {refusalSince(0)}`
	local old = player.Character
	ask:InvokeServer("kill")
	-- 1.5 s until the avatar is back in this suite, and CourierService waits up to 5 s more for the body the avatar service
	-- sends, because the pieces are cut to its limbs.
	local killedAt = os.clock()
	drive(8, function()
		return player.Character ~= old and player.Character ~= nil and player.Character:FindFirstChild("HumanoidRootPart") ~= nil and truth().wrists == 1
	end)
	report:FireServer("measure", "secondsToGearAfterReset", os.clock() - killedAt)
	mine = truth()
	check("D04", "a reset with a cargo ends the contract, unpaid", took3 and mine.cargo == 0 and mine.state.contract == nil and mine.state.credits == 80, `{mine.state.credits} Credits, {mine.cargo} cargo; before: {before3}`)
	check("D11", "the Mk II is back on the new avatar", mine.wrists == 1 and mine.airControl == 1.15, `{mine.wrists} wrists, air control {mine.airControl}`)
	report:FireServer("done", "route")
end

local function rival()
	-- From the spawn point, out of reach of every counter
	check("D02", "nothing can be accepted from a distance", send("ACCEPT", "LOCAL") == "WRONG_PLACE", refusalSince(0))
	check("D07", "nothing can be bought from a distance", send("BUY", "MK2") == "WRONG_PLACE", refusalSince(0))
	check("D02", "an invented contract cannot be delivered", send("DELIVER", "free-money") == "NO_CONTRACT", refusalSince(0))
	request:FireServer()
	request:FireServer(123)
	request:FireServer("ACCEPT", {})
	request:FireServer("ACCEPT", string.rep("A", 5000))
	request:FireServer("SET_CREDITS", 999999)
	task.wait(2)
	goTo(-6, 5)
	check("D02", "RETURN is not offered at Dispatch", send("ACCEPT", "RETURN") == "WRONG_PLACE", refusalSince(0))
	check("D06", "the Mk II needs the Credits", send("BUY", "MK2") == "NOT_ENOUGH" and truth().state.credits == 0, `{truth().state.credits} Credits`)
	check("D01", "accepts LOCAL", send("ACCEPT", "LOCAL") == "" and waitStatus("ACCEPTED"), refusalSince(0))
	check("D02", "only one contract at a time", send("ACCEPT", "UPPER") == "BUSY" and contractOf().templateId == "LOCAL", refusalSince(0))
	task.wait(1)
	check("D02", "no delivery without a pickup", send("DELIVER", contractOf().id) == "NOT_READY", refusalSince(0))
	local other = truth("COURIER").state.contract
	check("D03", "another courier's contract is refused", send("PICK_UP", if other then other.id else "someone-elses") == "WRONG_CONTRACT", refusalSince(0))
	send("PICK_UP", contractOf().id)
	waitStatus("IN_TRANSIT")
	check("D02", "no delivery at the wrong counter", send("DELIVER", contractOf().id) == "WRONG_PLACE" and truth().state.credits == 0, refusalSince(0))

	-- Cancel with the board: the first press only asks
	press(interactBinding)
	task.wait(0.3)
	press(rowBindings[1])
	task.wait(0.3)
	local still = contractOf() ~= nil
	press(rowBindings[1])
	local gone = waitStatus(nil)
	check("D04", "cancelling takes two presses, pays nothing and removes the cargo", still and gone and truth().cargo == 0 and truth().state.credits == 0, `asked first: {still}, cancelled: {gone}`)
	if ContractBoard.isOpen() then
		press(interactBinding)
	end

	-- LOCAL with gravity UP, and a delivery sent five times at once
	waitUntil(phaseStart(2) + 0.3)
	check("D08", "takes LOCAL with gravity UP", takeContract(1, "LOCAL"), `{contractOf() and contractOf().status}`)
	goTo(-6, -5)
	local id = contractOf() and contractOf().id
	for _ = 1, 5 do
		request:FireServer("DELIVER", id)
	end
	waitStatus(nil)
	task.wait(0.3)
	check("D03", "five deliveries at once pay once", truth().state.credits == 100 and truth().state.reputation == 1, `{truth().state.credits} Credits`)
	check("D08", "LOCAL works with gravity UP", truth().state.deliveries == 1, "")
	check("D03", "the same contract cannot be delivered again later", send("DELIVER", id) == "ALREADY_DONE", refusalSince(0))
	goTo(-6, 5)
	check("D08", "Mara's next order waits for the flip", send("ACCEPT", "LOCAL") == "NOT_YET", refusalSince(0))

	-- Flood
	task.wait(1)
	local before = statesSeen
	for _ = 1, 300 do
		request:FireServer("SYNC")
	end
	task.wait(1.5)
	local answered = statesSeen - before
	check("D07", "a flood of 300 requests is mostly dropped", answered >= 1 and answered <= 20, `{answered} answered`)
	-- What a client writes on its own avatar stays there
	root().Parent:SetAttribute("GT_AirControl", 1.5)
	task.wait(0.3)
	check("D07", "a client cannot give itself the bonus", truth().airControl == 1, `server has {truth().airControl}`)

	-- UPPER the official way: hold the anchor through the flip, with the cargo on
	waitUntil(phaseStart(3) + 0.5)
	check("D09", "takes UPPER", takeContract(2, "UPPER"), `{contractOf() and contractOf().status}`)
	goTo(-28, 3)
	press(anchorBinding)
	local held = drive(1, function()
		return stateOf() == "ANCHORED"
	end)
	waitUntil(phaseStart(4) + 0.6)
	check("D09", "holds on through the flip with a cargo", held and stateOf() == "ANCHORED" and truth().cargo == 1, stateOf())
	press(anchorBinding)
	local landed = drive(7, function()
		local y = root().Position.Y
		if y > 63 then
			steer(Vector3.new(-1, 0, 4.8), 1)
		else
			steer(Vector3.new(-34, 0, 0), 1)
		end
		return y > 55 and stateOf() == "GROUNDED"
	end)
	goTo(-1, 4.8, 3)
	local arrived = `at {root().Position}, {stateOf()}, server {truth().at}, button "{player.PlayerGui.CourierHud.InteractButton.Text}", board {ContractBoard.isOpen()}`
	local since = #notices
	local paid = landed and deliver()
	check("D09", "lets go, rises and delivers on Roof 7", paid and truth().state.credits == 240,
		`{truth().state.credits} Credits; landed {landed}, {arrived}, delivered {paid}, refused {refusalSince(since)}, then server {truth().at}`)

	-- Wait with a cargo for the late client, then leave with it
	check("D10", "takes RETURN", takeContract(1, "RETURN"), `{contractOf() and contractOf().status}`)
	report:FireServer("done", "route")
	while folder:GetAttribute("RivalMayLeave") ~= true do
		task.wait(0.1)
	end
	StudioTestService:LeaveTest()
end

local function late()
	-- Real seconds: a late client's time() jumps to the server's when it synchronizes, and a deadline on it would pass at once.
	local deadline = os.clock() + 10
	while Courier.getSnapshot() == nil and os.clock() < deadline do
		task.wait()
	end
	local snapshotReady = Courier.getSnapshot() ~= nil
	local own = Courier.getSnapshot()
	check("D01", "a late client starts with its own empty state", snapshotReady and own.credits == 0 and own.contract == nil and next(own.upgrades) == nil,
		if own then `{own.credits} Credits, {own.reputation} Rep, upgrades {next(own.upgrades)}, contract {own.contract and own.contract.templateId}, user {player.UserId}` else "no state")
	local function other(role: string): Player?
		for _, candidate in Players:GetPlayers() do
			if candidate:GetAttribute("TestRole") == role then
				return candidate
			end
		end
		return nil
	end
	local rivalPlayer, courierPlayer = other("RIVAL"), other("COURIER")
	local cargo
	drive(10, function()
		cargo = rivalPlayer and rivalPlayer.Character and rivalPlayer.Character:FindFirstChild("CarriedCargo")
		return cargo ~= nil and cargo:GetAttribute("LockState") == "LOCKED"
	end)
	check("A06", "the late client sees RIVAL's cargo, LOCKED", cargo ~= nil and cargo:GetAttribute("LockState") == "LOCKED", if cargo then tostring(cargo:GetAttribute("LockState")) else "no cargo")
	check("A06", "and COURIER's wrist, without a cargo", courierPlayer ~= nil and courierPlayer.Character ~= nil and courierPlayer.Character:FindFirstChild("GravityControllerMkII") ~= nil
		and courierPlayer.Character:FindFirstChild("CarriedCargo") == nil, "")
	check("A06", "its own plate shows no cargo", hud("Cargo") == "", hud("Cargo"))
	while not SyncGate.isOpen() do
		task.wait()
	end
	goTo(-6, 5)
	check("D01", "the late client can take a contract at once", takeContract(1, "LOCAL"), `{contractOf() and contractOf().status}`)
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
	-- Nobody walks to a counter behind the cover of the arrival; until it opens the drawings take most of each frame.
	local openAt = os.clock()
	while player.PlayerGui:FindFirstChild("ChoiceScreen") do
		task.wait()
	end
	report:FireServer("measure", `secondsBehindTheCover{role}`, os.clock() - openAt)
	report:FireServer("done", "ready")
	while folder:GetAttribute("StartedAt") == nil do
		task.wait()
	end
end
local ok, message = xpcall(if role == "COURIER" then courier elseif role == "RIVAL" then rival else late, debug.traceback)
if not ok then
	check("SETUP", "client script ran to the end", false, message)
	report:FireServer("done", "route")
end
stop()
