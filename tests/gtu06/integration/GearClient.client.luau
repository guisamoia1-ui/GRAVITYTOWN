--!strict
-- GT-U06 suite, client half. Waits for the folder that only the server half creates. Requests are the ones the board, the
-- counters and the equipment panel send; the stick and the ring key are pressed through the same InputActions as a person's.
-- Only where a step starts is set by the server.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("GTU06Test", 5)
if folder == nil then
	return
end

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown:WaitForChild("Atlas"))
local CargoRules = require(GravityTown:WaitForChild("CargoRules"))
local Chapter = require(GravityTown:WaitForChild("Chapter"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Gear = require(GravityTown:WaitForChild("Gear"))
local GearStats = require(GravityLab:WaitForChild("GearStats"))
local GravityState = require(GravityLab:WaitForChild("GravityState")) :: any
local PlayerTraversal = require(GravityLab:WaitForChild("Simulation"):WaitForChild("PlayerTraversal"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local net = GravityTown:WaitForChild("Net")
local request = net:WaitForChild("Request") :: RemoteEvent
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local player = Players.LocalPlayer
local scripts = player:WaitForChild("PlayerScripts")
local lab = scripts:WaitForChild("GravityLabClient")
local town = scripts:WaitForChild("GravityTownClient")
local SyncGate = require(lab:WaitForChild("SyncGate")) :: any
local DisplayClock = require(lab:WaitForChild("DisplayClock")) :: any
local Courier = require(town:WaitForChild("Courier")) :: any
local GearPanel = require(town:WaitForChild("GearPanel")) :: any
local LedgerPanel = require(town:WaitForChild("LedgerPanel")) :: any
local TownMenu = require(town:WaitForChild("TownMenu")) :: any
local HIP = Vector3.new(0, 3, 0)

local function check(id: string, name: string, pass: any, detail: any?)
	report:FireServer("check", id, name, pass and true or false, tostring(detail or ""))
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError and not string.find(message, "CoreGui", 1, true) and not string.find(message, "Script Context", 1, true) then
		report:FireServer("problem", message)
	end
end)

local refusals: { string } = {}
local notices: { { kind: string, data: any } } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	else
		table.insert(notices, { kind = kind, data = data })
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
local recoverBinding = scripted(player:WaitForChild("GravityLabContext"):WaitForChild("RecoverAction"))

local function root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end
local function stateOf(): string
	return tostring(root():GetAttribute("GT_State"))
end
local function clock(): any
	return GravityState.resolve(DisplayClock.now())
end
local function truth(): any
	return ask:InvokeServer("truth")
end
local function push(direction: Vector3)
	if direction.Magnitude < 0.01 then
		moveBinding:Fire(Vector2.zero)
		return
	end
	local camera = workspace.CurrentCamera.CFrame
	local forward = (camera.LookVector * Vector3.new(1, 0, 1)).Unit
	local right = (camera.RightVector * Vector3.new(1, 0, 1)).Unit
	moveBinding:Fire(Vector2.new(direction.Unit:Dot(right), direction.Unit:Dot(forward)))
end
local function press(binding: any)
	binding:Fire(true)
	task.wait(0.05)
	binding:Fire(false)
	task.wait(0.05)
end
local function waitUntil(seconds: number, ready: () -> any): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if ready() then
			return true
		end
		task.wait()
	end
	return false
end
-- How much longer an answer may take on a slow network. Nothing on a normal one: there the limits stay as they were.
local function slow(): number
	local ping = game:GetService("Players").LocalPlayer:GetNetworkPing()
	return if ping > 0.08 then 1.2 else 0
end

local function place(point: Vector3)
	ask:InvokeServer("place", point)
	local near = 6 + slow() * 12 -- a falling avatar is seen here some studs later
	waitUntil(2, function()
		return (root().Position - point).Magnitude < near
	end)
	task.wait(0.35)
end
local function counter(id: string): Vector3
	return (Terminals.getPart(id) :: BasePart).Position + HIP
end
local function atCounter(id: string)
	place(counter(id))
	waitUntil(3, function()
		return truth().motion == "GROUNDED"
	end)
end
-- Until this phase has at least so many seconds left.
local function waitPhase(phase: string, seconds: number)
	waitUntil(40, function()
		local now = clock()
		return now and now.phase == phase and now.remaining > seconds and now.remaining < 15
	end)
end
local function send(action: any, id: any): string
	local since = #refusals
	request:FireServer(action, id)
	waitUntil(0.8 + slow(), function()
		return #refusals > since
	end)
	return refusals[since + 1] or ""
end
local function contractOf(): any
	local snapshot = Courier.getSnapshot()
	return snapshot and snapshot.contract
end
local function waitStatus(status: string?): boolean
	return waitUntil(2.5 + slow(), function()
		local contract = contractOf()
		return (if contract then contract.status else nil) == status
	end)
end
local function take(id: string): boolean
	atCounter(DeliveryConfig.Templates[id].origin)
	request:FireServer("ACCEPT", id)
	if not waitStatus("ACCEPTED") then
		return false
	end
	request:FireServer("PICK_UP", contractOf().id)
	return waitStatus("IN_TRANSIT")
end
local function deliver(): any
	local contract = contractOf()
	atCounter(DeliveryConfig.Templates[contract.templateId].destination)
	local since = #notices
	for _ = 1, 3 do
		request:FireServer("DELIVER", contract.id)
	end
	waitStatus(nil)
	task.wait(0.4)
	for index = since + 1, #notices do
		if notices[index].kind == "RECEIPT" then
			return notices[index].data
		end
	end
	return nil
end
local function credits(): number
	return Courier.getSnapshot().credits
end
local function modelOf(owner: Player, gearId: string): Model?
	for _, item in if owner.Character then owner.Character:GetDescendants() else {} do
		if item:IsA("Model") and item:GetAttribute("Gear") == gearId then
			return item
		end
	end
	return nil
end
local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-3
end

-- A place in the open where nothing is above for a long way, and gravity is not held still.
local function openSky(): Vector3
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character :: any }
	local best, most = Vector3.new(0.5, 3.2, -5), 0
	for _, chart in Atlas.map.charts :: any do
		for _, node in chart.nodes do
			local from = node + HIP
			if not WorldRegistry.isStable(from) and not WorldRegistry.isStable(from + Vector3.new(0, 30, 0)) then
				local hit = workspace:Blockcast(CFrame.new(from), Vector3.new(7, 4, 7), Vector3.new(0, 90, 0), params)
				local free = if hit then hit.Distance else 90
				if free > most then
					best, most = from, free
				end
			end
		end
	end
	return best
end

-- The steady speed of a rise into the open, studs over seconds, and the seconds from rest to 15 studs/s sideways.
local function flight(point: Vector3): (number, number)
	waitPhase("UP", 6)
	place(point)
	task.wait(0.6) -- at full speed by now
	local low, from = root().Position.Y, time()
	task.wait(1)
	local rise = (root().Position.Y - low) / (time() - from)
	local startedAt, reached = 0, math.huge
	place(point + Vector3.new(0, 12, 0))
	waitUntil(0.6, function()
		return stateOf() == "FREE" and (root().AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < 0.5
	end)
	startedAt = time()
	waitUntil(1.2, function()
		push(Vector3.xAxis)
		if (root().AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude >= 15 then
			reached = time() - startedAt
			return true
		end
		return false
	end)
	push(Vector3.zero)
	return rise, reached
end

-- A floor from which a ring is farther than a plain line reaches and near enough for the Linekeeper.
local function farRing(): (Vector3?, string?)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character :: any }
	for _, anchor in WorldRegistry.getAnchors() do
		for turn = 0, 15 do
			local side = CFrame.Angles(0, turn * math.pi / 8, 0).LookVector
			for _, out in { 13, 12, 10.5 } do
				local hit = workspace:Raycast(anchor.position + side * out, Vector3.new(0, -12, 0), params)
				local stand = if hit and hit.Normal.Y > 0.95 then hit.Position + Vector3.new(0, 3.05, 0) else nil
				if stand and (stand - anchor.position).Magnitude > 12.6 and (stand - anchor.position).Magnitude < 14.4 then
					local plain, far = PlayerTraversal.findAnchor(stand, 12), PlayerTraversal.findAnchor(stand, 15)
					if plain == nil and far and far.id == anchor.id and workspace:Blockcast(CFrame.new(stand), Vector3.new(3, 4, 3), Vector3.new(0, 0.1, 0), params) == nil then
						return stand, anchor.id
					end
				end
			end
		end
	end
	return nil, nil
end

-- Roles ----------------------------------------------------------------------------------------------------

-- Fragile, heavy and express, by somebody who now owns everything.
local function cargo()
	local sky = openSky()
	ask:InvokeServer("grant")
	request:FireServer("SYNC")
	atCounter("DISPATCH_GROUND")
	for _, id in { "MK3", "LINEKEEPER", "WINDRUNNER" } do
		send("EQUIP", id)
	end
	atCounter("DISPATCH_GROUND")
	send("EQUIP", "FRAGILE_CRADLE")
	local nets = ask:InvokeServer("nets")
	check("C01", "every net of the city is soft", nets.nets > 10 and #nets.hard == 0, `{nets.nets} nets; {table.concat(nets.hard, ", ")}`)
	for _, case in { { id = "POTTED_HERBS", loss = 8 }, { id = "SEEDLINGS", loss = 15 } } do
		check("C01", `{case.id} is on the way`, take(case.id) and contractOf().condition == 100, refusals[#refusals])
		check("G04", `with {case.id} in hand nothing is changed`, send("UNEQUIP", "MK3") == "GEAR_BUSY", refusals[#refusals])
		local carried = (player.Character :: Model):FindFirstChild("CarriedCargo", true)
		check("C01", `{case.id} is seen on the back`, carried ~= nil, "")
		waitPhase("DOWN", 6)
		task.wait(0.5)
		local base = contractOf().condition
		waitUntil(1, function()
			push(Vector3.xAxis)
			return false
		end)
		push(Vector3.zero)
		check("C02", `{case.id}: walking and brushing past things costs nothing`, contractOf().condition == base, contractOf().condition)
		place(sky + Vector3.new(0, 14, 0))
		check("C02", `{case.id}: a hard landing costs {case.loss}, once`, waitUntil(4, function()
			return contractOf().condition ~= base
		end) and contractOf().condition == base - case.loss, contractOf().condition)
		task.wait(1)
		check("C02", `{case.id}: standing there costs no more`, contractOf().condition == base - case.loss, contractOf().condition)
		local hud = player.PlayerGui.CourierHud:FindFirstChild("Cargo", true) :: TextLabel?
		check("U02", "the card says so", hud and string.find(hud.Text, tostring(base - case.loss), 1, true), hud and hud.Text)
		local condition, before = contractOf().condition, credits()
		local receipt = deliver()
		local template = DeliveryConfig.Templates[case.id]
		local worth = (CargoRules.payout(template.credits, "FRAGILE", condition, false))
		check("C03", `{case.id} pays {worth} of {template.credits}, once`, receipt and receipt.credits == worth and receipt.condition == condition and credits() == before + worth, `{before} -> {credits()}`)
		if case.id == "POTTED_HERBS" then
			atCounter("DISPATCH_GROUND")
			send("UNEQUIP", "FRAGILE_CRADLE")
		end
	end

	-- Heavy, without the harness and with it.
	for _, case in { { worn = false, control = 0.75 }, { worn = true, control = 0.9 } } do
		if case.worn then
			atCounter("DISPATCH_GROUND")
			send("EQUIP", "FREIGHT_HARNESS")
		end
		check("C04", `HARBOR_FLOUR {if case.worn then "with" else "without"} the harness: control x{case.control}`, take("HARBOR_FLOUR") and near(truth().stats.CargoControl, case.control), truth().stats.CargoControl)
		check("C04", "and the other numbers as the equipment says", near(truth().stats.AirControl, 1.3) and near(truth().stats.RiseSpeedCap, 30), "")
		if case.worn then
			request:FireServer("CANCEL", contractOf().id)
			waitStatus(nil)
			check("C04", "a cancelled cargo weighs nothing any more", near(truth().stats.CargoControl, 1), truth().stats.CargoControl)
			check("C04", "again", take("HARBOR_FLOUR"), refusals[#refusals])
			local count = truth().recoverCount
			press(recoverBinding)
			waitUntil(4, function()
				return truth().recoverCount > count and contractOf() == nil
			end)
			check("C04", "Back to Safety ends the contract and its weight", contractOf() == nil and near(truth().stats.CargoControl, 1), truth().stats.CargoControl)
		else
			local receipt = deliver()
			check("C04", "it pays as before, and the weight is gone", receipt and receipt.credits == 230 and near(truth().stats.CargoControl, 1), truth().stats.CargoControl)
		end
	end

	-- Express, late and in time.
	ask:InvokeServer("express", 1)
	check("C05", "SKY_LETTER is on the way with its time", take("SKY_LETTER") and contractOf().expressUntil ~= nil, "")
	task.wait(1.2)
	local late = deliver()
	check("C05", "late pays the plain price", late and late.credits == 210 and late.bonus == 0, late and late.credits)
	ask:InvokeServer("express", 60)
	take("SKY_LETTER")
	local left = contractOf().expressUntil - workspace:GetServerTimeNow()
	check("C05", "the time shown is the server's", left > 50 and left <= 60.5, left)
	local first = contractOf().expressUntil
	send("PICK_UP", contractOf().id)
	check("C05", "asking again does not start it again", math.abs(contractOf().expressUntil - first) < 0.2, contractOf().expressUntil - first)
	local inTime = deliver()
	check("C05", "in time pays a fifth more", inTime and inTime.credits == 252 and inTime.bonus == 42, inTime and inTime.credits)
end

local roles: { [string]: () -> () } = {}

function roles.COURIER()
	local snapshot = Courier.getSnapshot()
	check("G01", "a profile of build J: nothing is charged", snapshot.credits == 9000 and snapshot.reputation == 120, `{snapshot.credits} Credits`)
	check("G01", "the Mk II that was owned is worn", snapshot.loadout.CONTROL == "MK2" and near(truth().stats.AirControl, 1.15), truth().stats.AirControl)
	check("L01", "its deliveries are recognised: all licences, in one go", waitUntil(3, function()
		local held = Courier.getSnapshot().licenses
		return held.GARDEN_RUNNER and held.HARBOR_COURIER and held.CAPITAL_COURIER
	end), "")
	check("G02", "the Mk II is on the wrist", waitUntil(8, function()
		return modelOf(player, "MK2")
	end), "")

	-- The panel and its button.
	GearPanel.open("LINEKEEPER")
	local gui = player.PlayerGui.CourierHud
	task.wait(0.3)
	local button = gui.GearPanel.Button :: TextButton
	check("U01", "far from the counter the panel shows the way instead of a price", button.Text == UptownStrings.get("gear.lead"), button.Text)
	local picture = gui.GearPanel.Picture:FindFirstChildWhichIsA("ViewportFrame", true) :: Instance
	check("U01", "and a picture of the real model", waitUntil(20, function() -- the city may still be on its way in
		return #picture:GetDescendants() > 3 and picture:FindFirstChildWhichIsA("MeshPart", true) ~= nil
	end), #picture:GetDescendants())
	GearPanel.close()

	-- Six purchases, each at its own counter.
	for _, id in Gear.Order do
		if id == "MK2" then
			continue
		end
		local item = Gear.List[id]
		local seller = DeliveryConfig.sellerOf(id) :: string
		atCounter("DISPATCH_GROUND")
		check("G03", `{id} is not sold elsewhere`, send("BUY", id) == "WRONG_PLACE", refusals[#refusals])
		atCounter(seller)
		local before = credits()
		for _ = 1, 5 do
			request:FireServer("BUY", id)
		end
		check("G03", `{id} is bought once at {seller} for {item.price}`, waitUntil(2, function()
			return Courier.getSnapshot().upgrades[id]
		end) and waitUntil(1, function()
			return credits() == before - item.price
		end), `{before} -> {credits()}`)
		task.wait(0.8)
		check("G03", `{id} is not charged again`, send("BUY", id) == "OWNED" and credits() == before - item.price, `{refusals[#refusals]}, {credits()}`)
		local taken = id == "MK3" or id == "FREIGHT_HARNESS"
		check("G04", if taken then `{id} waits: its slot is taken` else `{id} goes straight into its empty slot`, Gear.isWorn(Courier.getSnapshot().loadout, id) ~= taken, "")
		if taken then
			local other = Courier.getSnapshot().loadout[item.slot]
			check("G04", `{id} replaces {other}`, send("EQUIP", id) == "" and Gear.isWorn(Courier.getSnapshot().loadout, id) and Courier.getSnapshot().upgrades[other], refusals[#refusals])
			check("G04", `{other} is off the body`, waitUntil(3, function()
				return modelOf(player, other) == nil
			end), "")
		end
		check("G05", `{id} is seen on the body`, waitUntil(6, function()
			return modelOf(player, id) ~= nil
		end), "")
		local expected, real = Gear.stats(Courier.getSnapshot().loadout) :: any, truth().stats
		local wrong = {}
		for field in GearStats.Limits do
			if not near(real[field], expected[field]) or not near((GearStats.read(root()) :: any)[field], expected[field]) then
				table.insert(wrong, `{field} {real[field]}`)
			end
		end
		check("G06", `{id}: server and prediction move by the same numbers`, #wrong == 0, table.concat(wrong, ", "))
	end
	check("G03", "all six cost exactly their price", credits() == 9000 - 650 - 1100 - 1300 - 1800 - 2800, credits())

	-- What it does in the air, with and without.
	local sky = openSky()
	local windRise, controlled = flight(sky)
	atCounter("DISPATCH_GROUND")
	check("G07", "the core comes off", send("UNEQUIP", "WINDRUNNER") == "" and near(truth().stats.RiseSpeedCap, 26) and near(truth().stats.AirSpeed, 20), refusals[#refusals])
	local plainRise = flight(sky)
	atCounter("DISPATCH_GROUND")
	send("UNEQUIP", "MK3")
	local _, bare = flight(sky)
	report:FireServer("measure", "flight", string.format("rise %.1f with the core, %.1f without; 15 studs/s sideways after %.3f s with the Mk III, %.3f s without", windRise, plainRise, controlled, bare))
	check("G07", "the Windrunner rises faster than without it, as 30 is to 26", windRise > 29 and windRise < 32 and plainRise > 25 and plainRise < 28 and math.abs(windRise / plainRise - 30 / 26) < 0.04, string.format("%.1f and %.1f", windRise, plainRise))
	check("G07", "with the Mk III the turn is sooner", controlled < bare * 0.9, string.format("%.3f and %.3f s", controlled, bare))
	atCounter("DISPATCH_GROUND")
	send("EQUIP", "MK3")
	send("EQUIP", "WINDRUNNER")

	-- The line.
	local stand, ringId = farRing()
	check("G08", "the city has a ring between 12 and 15 studs from a floor", stand ~= nil, ringId)
	if stand then
		local function reaches(): boolean
			waitPhase("DOWN", 5)
			place(stand)
			press(anchorBinding)
			local held = waitUntil(1.2, function()
				return root():GetAttribute("GT_State") == "ANCHORED"
			end)
			if held then
				local confirmed = truth().motion == "ANCHORED"
				press(anchorBinding)
				return confirmed
			end
			return false
		end
		check("G08", "with the Linekeeper it is reached", reaches(), `{ringId}, {(stand - WorldRegistry.getAnchor(ringId :: string).position).Magnitude} studs`)
		atCounter("DISPATCH_GROUND")
		send("UNEQUIP", "LINEKEEPER")
		check("G08", "without it the same ring is too far", not reaches(), ringId)
		atCounter("DISPATCH_GROUND")
		check("G08", "and back on the belt", send("EQUIP", "LINEKEEPER") == "" and near(truth().stats.AnchorRange, 15), "")
	end

	-- When it may be changed.
	waitPhase("DOWN", 6)
	place(sky + Vector3.new(0, 50, 0))
	check("G04", "nothing is changed in the air", send("UNEQUIP", "MK3") == "GEAR_AIR", refusals[#refusals])
	report:FireServer("done", "dressed")
	-- A new avatar in the middle of a heavy delivery.
	atCounter("DISPATCH_GROUND")
	send("EQUIP", "FREIGHT_HARNESS")
	take("HARBOR_FLOUR")
	ask:InvokeServer("reset")
	task.wait(1.5)
	check("G09", "a new avatar has lost the cargo, not the equipment", waitUntil(8, function()
		return contractOf() == nil and modelOf(player, "MK3") and modelOf(player, "LINEKEEPER") and modelOf(player, "WINDRUNNER") and modelOf(player, "FREIGHT_HARNESS")
	end), "")
	local stats = truth().stats
	check("G09", "and moves by it, without the weight", near(stats.AirControl, 1.3) and near(stats.CargoControl, 1) and near(stats.AnchorRange, 15) and near(stats.RiseSpeedCap, 30), "")
	report:FireServer("done", "route")
	waitUntil(150, function()
		return folder:GetAttribute("Leave")
	end)
	StudioTestService:LeaveTest()
end

function roles.RIVAL()
	atCounter("DISPATCH_GROUND")
	check("F01", "without money there is no Mk II", send("BUY", "MK2") == "NOT_ENOUGH", refusals[#refusals])
	for _, id in { "LINEKEEPER", "MK3", "FRAGILE_CRADLE", "FREIGHT_HARNESS", "WINDRUNNER" } do
		atCounter(DeliveryConfig.sellerOf(id) :: string)
		check("F01", `{id} asks for its licence first`, send("BUY", id) == "NEEDS_LICENSE", refusals[#refusals])
	end
	check("F01", "what is not owned is not worn", send("EQUIP", "WINDRUNNER") == "NOT_OWNED" and send("UNEQUIP", "MK3") == "NOT_WORN", refusals[#refusals])
	check("F01", "what does not exist is refused", send("BUY", "JETPACK") ~= "" and send("EQUIP", "JETPACK") == "UNKNOWN", refusals[#refusals])
	for _, nonsense in { 0 / 0, math.huge, -1, {}, true, string.rep("x", 5000) } :: { any } do
		request:FireServer("EQUIP", nonsense)
		request:FireServer("BUY", nonsense)
		task.wait(0.3)
	end
	root().Parent:SetAttribute("GT_AirControl", 9)
	root().Parent:SetAttribute("GT_RiseSpeedCap", 900)
	root().Parent:SetAttribute("GT_AnchorRange", 500)
	task.wait(0.5)
	local real = truth()
	check("F02", "numbers written by a client change nothing on the server", near(real.stats.AirControl, 1) and near(real.stats.RiseSpeedCap, 26) and near(real.stats.AnchorRange, 12), real.stats.AirControl)
	check("F02", "and even this client keeps to the limits", GearStats.read(root()).AirControl <= 1.5 and GearStats.read(root()).RiseSpeedCap <= 30, "")
	check("F02", "it still owns nothing", next(real.state.upgrades) == nil and next(real.state.loadout) == nil and real.state.credits == 0, real.state.credits)

	-- The shelf of drawings gives nothing but drawings, once, and only of places that are near (GT-U07).
	atCounter("MILL")
	task.wait(1)
	local art = net:WaitForChild("Art") :: RemoteEvent
	local box = player.PlayerGui:WaitForChild("ArtShelf", 10)
	local index = HttpService:JSONDecode((ReplicatedStorage.GT002ArtData.Index :: StringValue).Value)
	waitUntil(45 + slow() * 40, function() -- what this client asked for on its way here has come: about 22 s of drawings
		return #box:GetChildren() == 0
	end)
	local seenThere: { [string]: number } = {}
	box.ChildAdded:Connect(function(child: Instance)
		seenThere[child.Name] = (seenThere[child.Name] or 0) + 1
	end)
	for _, odd in { "Index", "GravityTownServer", "../Index", "", string.rep("A", 5000), 7, true, 0 / 0, {} } :: { any } do
		art:FireServer("WANT", odd)
		art:FireServer("GOT", odd)
	end
	-- Near enough for the server, and just too far for this client to be asking by itself
	local asked, abroad = "ShellRIGGERS_REST", {}
	for ward in index.wards do
		if Atlas.distanceTo(ward, root().Position) > 600 then
			abroad[`Shell{ward}`] = true
			art:FireServer("WANT", `Shell{ward}`)
		end
	end
	for _ = 1, 60 do
		art:FireServer("WANT", asked)
	end
	waitUntil(10 + slow() * 40, function() -- there the nearer wards come first, one window at a time
		return seenThere[asked] ~= nil
	end)
	task.wait(1)
	local names, taken = {}, {}
	for name in abroad do
		if seenThere[name] then
			table.insert(taken, name)
		end
	end
	check("F03", "a ward at the other end of the city is not given, whoever asks", next(abroad) ~= nil and #taken == 0, table.concat(taken, ", "))
	for name, count in seenThere do
		if not table.find(index.shelf, name) or (name == asked and count > 1) then
			table.insert(names, `{name} x{count}`)
		end
	end
	check("F03", "the shelf gives a model once, however often it is asked, and nothing else", seenThere[asked] == 1 and #names == 0, `{seenThere[asked]} of {asked} {table.concat(names, ", ")}`)
	art:FireServer("GOT", asked)
	check("F03", "and takes it back when it has arrived", waitUntil(5, function()
		return box:FindFirstChild(asked) == nil
	end), asked)
	cargo()
	waitUntil(200, function()
		return folder:GetAttribute("Dressed")
	end)
	atCounter("DISPATCH_GROUND")
	check("G05", "sees what COURIER wears", waitUntil(6 + slow() * 5, function()
		for _, somebody in Players:GetPlayers() do -- LATE may be here already
			if somebody ~= player and modelOf(somebody, "MK3") and modelOf(somebody, "LINEKEEPER") and modelOf(somebody, "WINDRUNNER") and modelOf(somebody, "FREIGHT_HARNESS") then
				return true
			end
		end
		return false
	end), "")
	report:FireServer("done", "route")
end

function roles.LATE()
	local seen = waitUntil(20, function()
		for _, somebody in Players:GetPlayers() do
			if somebody ~= player and modelOf(somebody, "MK3") and modelOf(somebody, "LINEKEEPER") and modelOf(somebody, "WINDRUNNER") then
				return true
			end
		end
		return false
	end)
	check("G05", "who joins later sees it too", seen, "")
	report:FireServer("done", "route")
end

function roles.RETURNED()
	local snapshot = Courier.getSnapshot()
	check("G09", "back again: the loadout, the purchases and no charge", snapshot.loadout.CONTROL == "MK3" and snapshot.loadout.ANCHOR == "LINEKEEPER" and snapshot.loadout.CARGO == "FREIGHT_HARNESS" and snapshot.loadout.CORE == "WINDRUNNER" and snapshot.upgrades.FRAGILE_CRADLE, "")
	check("G09", "on the body, and in the numbers", waitUntil(8, function()
		return modelOf(player, "WINDRUNNER") ~= nil
	end) and near(truth().stats.AirControl, 1.3) and near(truth().stats.AnchorCooldown, 0.65), "")
	check("L01", "no licence is celebrated twice", (function()
		for _, notice in notices do
			if notice.kind == "LICENSE" then
				return false
			end
		end
		return true
	end)(), "")
	TownMenu.toggle()
	task.wait(0.5)
	local line = player.PlayerGui.CourierHud.TownMenu:FindFirstChild("License") :: TextLabel
	check("U03", "the menu names the last licence", line.Text == UptownStrings.get("license.CAPITAL_COURIER"), line.Text)
	TownMenu.toggle()

	-- The ledger, open and shut, says what the last state of the server says.
	local book = player.PlayerGui.CourierHud:WaitForChild("LedgerPanel") :: Frame
	local heading, body = book:FindFirstChild("Heading") :: TextLabel, book:FindFirstChild("Body") :: TextLabel
	LedgerPanel.show("LICENCES")
	task.wait(0.4)
	check("U03", "the ledger opens at the last licence, held", heading.Text == UptownStrings.get("license.CAPITAL_COURIER") and string.find(body.Text, UptownStrings.get("ledger.held"), 1, true), body.Text)
	LedgerPanel.show("STORY")
	task.wait(0.4)
	local record = { delivered = snapshot.delivered, licenses = snapshot.licenses, flags = snapshot.flags }
	local written, open = Chapter.progress(record)
	check("U03", "the story opens at the first page that is not written, with something to do", open and heading.Text == UptownStrings.get(`ledger.{open.id}`) and string.find(body.Text, UptownStrings.get("ledger.blank"), 1, true) and Chapter.need(record, open) ~= nil, `{written} written; {body.Text}`)
	check("U03", "every line of it is inside the plate", body.TextFits and heading.TextFits, tostring(body.TextBounds))
	LedgerPanel.close()
	report:FireServer("done", "route")
end

root()
while player:GetAttribute("TestRole") == nil do
	task.wait()
end
local role = player:GetAttribute("TestRole") :: string
while not SyncGate.isOpen() or Courier.getSnapshot() == nil do
	task.wait()
end
if role == "COURIER" or role == "RIVAL" then
	report:FireServer("done", "ready")
	while folder:GetAttribute("Started") == nil do
		task.wait()
	end
end
task.wait(0.5)
local ok, message = xpcall(roles[role], debug.traceback)
if not ok then
	check("SETUP", "client script ran to the end", false, message)
	report:FireServer("done", "dressed")
	report:FireServer("done", "route")
end
push(Vector3.zero)
