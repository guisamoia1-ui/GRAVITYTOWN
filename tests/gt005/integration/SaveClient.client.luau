--!strict
-- GT-005 suite, client half. Waits for the folder that only the server half creates. Every step is a key press or a push
-- of the stick, through the same InputActions as a person's; only FORGER talks to the server directly.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("GT005Test", 5)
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
local ShiftGuide = require(town:WaitForChild("ShiftGuide")) :: any
local TownMenu = require(town:WaitForChild("TownMenu")) :: any
local lastWalk = "" -- how the last walk went, for the report
local function check(id: string, name: string, pass: boolean, detail: string?)
	report:FireServer("check", id, name, pass, if pass then detail or "" else `{detail}; {lastWalk}`)
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local refusals: { string } = {}
local licences: { string } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	elseif kind == "LICENSE" then
		table.insert(licences, data.licenseId)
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

-- The time() of a client that has just joined jumps to the server's when it synchronizes. A wait on it alone would be over at
-- once, so it is over only when both clocks say so. `lastDrive` keeps them for the report.
local lastDrive = ""
local function drive(seconds: number, step: () -> boolean?): boolean
	local from, gameFrom = os.clock(), time()
	local done = false
	while not done and (os.clock() - from < seconds or time() - gameFrom < seconds) do
		done = step() == true
		if not done then
			task.wait()
		end
	end
	stop()
	lastDrive = string.format("%.1f s, %.1f s on the game's clock", os.clock() - from, time() - gameFrom)
	return done
end

-- A picture that comes too seldom lets the stick overshoot its goal again and again: the report says how it went.
local function goTo(x: number, z: number, seconds: number?): boolean
	local target, from, frames, last, longest = Vector3.new(x, 0, z), os.clock(), 0, os.clock(), 0
	local trace, nearest = {}, math.huge
	local there = drive(seconds or 8, function()
		local now, at = os.clock(), root().Position
		frames, longest, last = frames + 1, math.max(longest, now - last), now
		nearest = math.min(nearest, ((at - target) * Vector3.new(1, 0, 1)).Magnitude)
		if frames % 20 == 1 and #trace < 24 then
			table.insert(trace, string.format("%.0f,%.0f", at.X, at.Z))
		end
		return steer(target, 1.2)
	end)
	lastWalk = string.format("walk to %.0f,%.0f there %s in %.1f s, %d frames, longest %.2f s, nearest %.1f, %s, by %s", x, z, tostring(there), os.clock() - from, frames, longest, nearest, stateOf(), table.concat(trace, " "))
	return there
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

local lastTake = "" -- how far taking a contract got, for the report
local function takeContract(row: number, templateId: string): boolean
	local since, at = #refusals, root().Position
	press(interactBinding)
	local opened = drive(1, function()
		return ContractBoard.isOpen()
	end)
	task.wait(0.1)
	press(rowBindings[row])
	local accepted = waitStatus("ACCEPTED")
	lastTake = `took {templateId} at {at}: board opened {opened}, accepted {accepted} after {lastDrive}, refused {refusals[since + 1]}`
	if not accepted or contractOf().templateId ~= templateId then
		return false
	end
	task.wait(0.1)
	press(interactBinding)
	local taken = waitStatus("IN_TRANSIT", 2.5)
	lastTake ..= `, in transit {taken}`
	return taken
end

-- The last report must be out before this client is gone; on a slow network that takes a moment.
local function leave()
	task.wait(slow() / 2)
	StudioTestService:LeaveTest()
end

local function deliver(): boolean
	press(interactBinding)
	return waitStatus(nil)
end

local function credits(): number
	return Courier.getSnapshot().credits
end

-- Roles ----------------------------------------------------------------------------------------------------

local function truth(): any
	return ask:InvokeServer("truth")
end
local function menu(name: string): string
	local panel = player.PlayerGui.CourierHud.TownMenu
	local label = panel:FindFirstChild(name)
	return if label and label.Visible then label.Text else ""
end
local function saved(seconds: number): boolean
	return drive(seconds, function()
		local save = Courier.getSave()
		return save.saved and save.status == "READY"
	end)
end
local function describe(): string
	local save, snapshot = Courier.getSave(), Courier.getSnapshot()
	local contract = snapshot and snapshot.contract
	return `{save.status}, saved {save.saved}, {snapshot and snapshot.credits} Credits, contract {if contract then `{contract.templateId} {contract.status}` else "none"}, board {if ContractBoard.isOpen() then "open" else "shut"}, {stateOf()} at {root().Position}`
end
local function arrivedSafe(): boolean
	local start: BasePart? = nil -- each side of the city has one
	for _, pad in game:GetService("CollectionService"):GetTagged("GravityCheckpoint") do
		start = if pad:GetAttribute("Id") == "CP_GROUND" then pad else start
	end
	return start ~= nil and ((root().Position - start.Position) * Vector3.new(1, 0, 1)).Magnitude < 8 and stateOf() == "GROUNDED"
end

local roles: { [string]: () -> () } = {}

function roles.COURIER()
	check("P01", "the first visit starts from zero", credits() == 0 and Courier.getSave().status == "READY", describe())
	goTo(-6, 5)
	takeContract(1, "LOCAL")
	goTo(-6, -5)
	check("P01", "delivered and paid", deliver() and credits() == 100, `{describe()}; {lastTake}`)
	check("P01", "\"saved\" appears", saved(8), describe())
	local record = ask:InvokeServer("stored")
	check("P01", "and by then the store really has it", record.data.credits == 100 and record.data.delivered.LOCAL == 1 and record.session ~= nil, `{record.data.credits} Credits, revision {record.revision}`)

	-- Three requests in a row fail, one of them after it was written.
	goTo(-6, 5)
	takeContract(3, "TOWER")
	ask:InvokeServer("faults", { "BEFORE", "AFTER" })
	drive(12, function()
		return steer(Vector3.new(-56, 0, -2), 1.5)
	end)
	drive(6, function()
		return steer(Vector3.new(-70, 0, -5), 1.5)
	end)
	goTo(-72, -8.4)
	press(interactBinding)
	local paid = waitStatus(nil)
	check("P02", "paid at once although the store is failing", paid and credits() == 220, describe())
	report:FireServer("done", "route")
	leave() -- the same moment: nothing on this client waits for the save
end

function roles.RETURNED()
	drive(12, function()
		return Courier.getSave().status == "WAITING" and SyncGate.isOpen()
	end)
	check("P01", "while the last server holds the profile this one says so and shows no money", Courier.getSave().status == "WAITING" and Courier.getSnapshot() == nil, `{Courier.getSave().status}`)
	local waitedFor = lastDrive
	local shown = drive(3, function()
		return hud("Objective") == UptownStrings.get("save.WAITING")
	end)
	check("P01", "on the screen too", shown, `{hud("Objective")}; state after {waitedFor}, screen after {lastDrive}`)
	goTo(-6, 5)
	check("P01", "one can walk, but contracts wait for the profile", send("ACCEPT", "LOCAL") == "LOADING", `{refusals[#refusals]} at {root().Position}`)
	report:FireServer("done", "waiting")
	check("P01", "then everything earned before is back", drive(10, function()
		return Courier.getSnapshot() ~= nil
	end) and credits() == 220 and Courier.getSnapshot().deliveries == 2, describe())
	local _, count = ShiftGuide.status()
	check("P01", "and the first shift goes on instead of starting over", count == 2, `{count} steps`)
	takeContract(2, "UPPER")
	check("P01", "work goes on", contractOf() ~= nil and contractOf().templateId == "UPPER", `{contractOf() and contractOf().status}; {lastTake}`)
	report:FireServer("done", "route")
end

function roles.FORGER()
	goTo(-6, 5)
	local before = truth().state
	for _, forged in
		{
			{ "PROFILE", { credits = 1e6 } },
			{ "SAVE", "User_1" },
			{ "LOAD", "User_1" },
			{ "LICENSE", "CERTIFIED" },
			{ "SHIFT", "DONE" },
			{ "SHIFT", { credits = 5 } },
			{ "DELIVER", "" },
			{ "BUY", "MK2" },
			{ "BUY", "__index" },
		} :: { { any } }
	do
		request:FireServer(forged[1], forged[2])
		task.wait(0.25)
	end
	task.wait(1)
	local after = truth().state
	check("P03", "no request gives money, licence, equipment or steps of the shift", after.credits == 0 and after.reputation == 0 and next(after.licenses) == nil and next(after.upgrades) == nil and next(after.lessons) == nil and after.shiftSkipped == before.shiftSkipped,
		`{after.credits} Credits, skipped {after.shiftSkipped}`)
	-- The one choice that is a request: kept by the server, and worth nothing.
	ShiftGuide.setSkipped(true)
	check("P03", "skipping the shift is remembered and pays nothing", drive(2, function()
		return Courier.getSnapshot().shiftSkipped == true
	end) and credits() == 0, `{credits()} Credits`)
	ShiftGuide.setSkipped(false)
	task.wait(0.5)
	report:FireServer("done", "forged")
	while folder:GetAttribute("Takeover") ~= true do
		task.wait(0.1)
	end
	ask:InvokeServer("takeover")
	goTo(-6, 5)
	ShiftGuide.setSkipped(true) -- any change: the next save finds out
	check("P02", "a courier whose profile another server took is told", drive(12, function()
		return Courier.getSave().status == "LOST"
	end) and drive(1, function()
		return hud("Saving") == UptownStrings.get("save.LOST.card")
	end), `{Courier.getSave().status}; {hud("Saving")}`)
	check("P02", "and earns nothing more here", send("ACCEPT", "LOCAL") == "ELSEWHERE" and contractOf() == nil, `{refusals[#refusals]}`)
	report:FireServer("done", "lost")
end

function roles.VETERAN()
	drive(20, function()
		return Courier.getSnapshot() ~= nil and SyncGate.isOpen()
	end)
	check("P01", "a stored profile is loaded", credits() == 290 and Courier.getSnapshot().reputation == 6 and ShiftGuide.status() == "SKIPPED", `{describe()}, {(ShiftGuide.status())}`)
	TownMenu.toggle()
	check("L01", "the menu says what the next licence needs", drive(1, function()
		return string.find(menu("NextLicense"), "6/7", 1, true) ~= nil and string.find(menu("NextLicense"), "□ Local Dispatch", 1, true) ~= nil
	end), menu("NextLicense"))
	TownMenu.toggle()
	goTo(-6, 5)
	takeContract(1, "LOCAL")
	goTo(-6, -5)
	check("L01", "the seventh reputation, with all three routes made, brings the licence", deliver() and drive(1, function()
		return licences[1] == "CERTIFIED"
	end) and Courier.getSnapshot().licenses.CERTIFIED ~= nil, `{table.concat(licences, ",")}; {describe()}`)
	TownMenu.toggle()
	check("L01", "and the menu names the next one, with what it still takes", drive(1, function()
		return menu("License") == UptownStrings.get("license.CERTIFIED") and string.find(menu("NextLicense"), UptownStrings.get("license.GARDEN_RUNNER"), 1, true) ~= nil and string.find(menu("NextLicense"), "7/18", 1, true) ~= nil
	end), `{menu("License")}: {menu("NextLicense")}`)
	TownMenu.toggle()
	goTo(-6, 5)
	-- Eight purchases in one moment, with money for one; then gone, with a box in the arms.
	for _ = 1, 8 do
		request:FireServer("BUY", "MK2")
	end
	check("P03", "eight requests at once buy one controller", drive(2, function()
		return Courier.getSnapshot().upgrades.MK2 == true
	end) and credits() == 90 and refusals[#refusals] == "OWNED", `{describe()}; {refusals[#refusals]}`)
	task.wait(1.5) -- the request limit fills up again
	check("P01", "takes a cargo it will not deliver", takeContract(2, "UPPER"), `{contractOf() and contractOf().status}`)
	report:FireServer("done", "route")
	leave()
end

function roles.VETERAN2()
	drive(20, function()
		return Courier.getSnapshot() ~= nil and SyncGate.isOpen()
	end)
	local clock = GravityState.resolve(DisplayClock.now())
	check("P01", "back while gravity is UP, on the safe floor of the arrival", clock ~= nil and clock.phase == "UP" and arrivedSafe(), `{clock and clock.phase}, {stateOf()} at {root().Position}`)
	local snapshot = Courier.getSnapshot()
	check("P01", "money, licence and Mk II are back; the abandoned cargo is not", credits() == 90 and snapshot.licenses.CERTIFIED ~= nil and snapshot.upgrades.MK2 == true and snapshot.contract == nil and player.Character:FindFirstChild("CarriedCargo") == nil, describe())
	check("P01", "the Mk II is on the wrist and steers", drive(6, function()
		return player.Character:FindFirstChild("GravityControllerMkII") ~= nil
	end) and math.abs((truth().airControl or 0) - 1.15) < 0.001, `{truth().airControl}`)
	check("L01", "an old licence is not celebrated again", #licences == 0, table.concat(licences, ","))
	report:FireServer("done", "route")
end

function roles.DAMAGED()
	drive(20, function()
		return Courier.getSnapshot() ~= nil and SyncGate.isOpen()
	end)
	check("P02", "a profile that cannot be read: a visit as a guest, and it says so", Courier.getSave().status == "GUEST" and drive(2, function()
		return hud("Saving") == UptownStrings.get("save.GUEST.card")
	end), `{Courier.getSave().status}; {hud("Saving")}`)
	goTo(-6, 5)
	takeContract(1, "LOCAL")
	goTo(-6, -5)
	check("P02", "a guest can work, and nothing ever claims to be saved", deliver() and credits() == 100 and not Courier.getSave().saved, `{describe()}; {lastTake}`)
	report:FireServer("done", "route")
	leave()
end

root()
while player:GetAttribute("TestRole") == nil do
	task.wait()
end
local role = player:GetAttribute("TestRole")
if role == "COURIER" or role == "FORGER" then
	while not SyncGate.isOpen() or Courier.getSnapshot() == nil do
		task.wait()
	end
	report:FireServer("done", "ready")
	while folder:GetAttribute("StartedAt") == nil do
		task.wait()
	end
end
local ok, message = xpcall(roles[role], debug.traceback)
if not ok then
	check("SETUP", "client script ran to the end", false, message)
end
stop()
