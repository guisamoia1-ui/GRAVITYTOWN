--!strict
-- Phase 3 suite, client half. Waits for the folder that only the server half creates. The choice goes through the screen's
-- own functions, the work through the requests of the board; only where a step starts is set by the server.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("SidesTest", 5)
if folder == nil then
	return
end

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CityMap = require(GravityTown:WaitForChild("CityMap"))
local DeliveryConfig = require(GravityTown:WaitForChild("DeliveryConfig"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local Terminals = require(GravityTown:WaitForChild("Terminals"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local request = GravityTown:WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local player = Players.LocalPlayer
local town = player:WaitForChild("PlayerScripts"):WaitForChild("GravityTownClient")
local ArtPost = require(town:WaitForChild("ArtPost")) :: any
local ChoiceScreen = require(town:WaitForChild("ChoiceScreen")) :: any
local Courier = require(town:WaitForChild("Courier")) :: any
local WardArt = require(town:WaitForChild("WardArt")) :: any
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
local receipts: { any } = {}
Courier.onNotice(function(kind: string, data: any)
	if kind == "REFUSED" then
		table.insert(refusals, data.reason)
	elseif kind == "RECEIPT" then
		table.insert(receipts, data)
	end
end)

local function truth(): any
	return ask:InvokeServer("truth")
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
local function root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end
local function screen(): ScreenGui?
	return player.PlayerGui:FindFirstChild("ChoiceScreen") :: ScreenGui?
end
local function shown(name: string): boolean
	local gui = screen()
	local item = gui and (gui :: Instance):FindFirstChild(name, true)
	return item ~= nil and (item :: GuiObject).Visible
end
local function text(name: string): string
	local gui = screen()
	local item = gui and (gui :: Instance):FindFirstChild(name, true)
	return if item then (item :: TextLabel).Text else ""
end
local function pad(side: string): Vector3
	return (WorldRegistry.resolveCheckpoint(Regions.List[side].checkpoint) :: any).part.Position
end
local function place(point: Vector3)
	ask:InvokeServer("place", point)
	waitUntil(2, function()
		return (root().Position - point).Magnitude < 6
	end)
	waitUntil(3, function()
		return truth().motion == "GROUNDED"
	end)
end
local function atCounter(id: string)
	place((Terminals.getPart(id) :: BasePart).Position + HIP)
end
local function send(action: any, id: any): string
	local since = #refusals
	request:FireServer(action, id)
	waitUntil(0.8, function()
		return #refusals > since
	end)
	return refusals[since + 1] or ""
end
local function contractOf(): any
	local snapshot = Courier.getSnapshot()
	return snapshot and snapshot.contract
end
local function waitStatus(status: string?): boolean
	return waitUntil(2.5, function()
		local contract = contractOf()
		return (if contract then contract.status else nil) == status
	end)
end
local function work(id: string): boolean
	local template, before = DeliveryConfig.Templates[id], Courier.getSnapshot()
	atCounter(template.origin)
	waitUntil(30, function() -- some orders come once in each phase
		request:FireServer("ACCEPT", id)
		return waitStatus("ACCEPTED")
	end)
	local contract = contractOf()
	if contract == nil then
		return false
	end
	request:FireServer("PICK_UP", contract.id)
	waitStatus("IN_TRANSIT")
	atCounter(template.destination)
	for _ = 1, 3 do
		request:FireServer("DELIVER", contract.id)
	end
	waitStatus(nil)
	task.wait(0.4)
	local after = Courier.getSnapshot()
	return after.credits == before.credits + template.credits and after.reputation == before.reputation + template.reputation
end
-- Standing on one's own side, in one's own words, with the screen gone.
local function arrived(side: string)
	check("S05", `stands at the arrival of {side}`, waitUntil(12, function()
		return player.Character and player.Character:FindFirstChild("HumanoidRootPart") and (root().Position - pad(side)).Magnitude < 12
	end), player.Character and root().Position)
	local now = truth()
	check("S05", "the server says the same", now.side == side and now.faction == side and now.position and (now.position - pad(side)).Magnitude < 12, `{now.side} {now.faction} {now.position}`)
	check("S05", "and that place is in the home ward of the side", CityMap.regionOf(Regions.List[side].home) == side, "")
	check("S05", "the screen goes away", waitUntil(8, function()
		return screen() == nil
	end), "")
	check("S05", "the texts are those of the side", waitUntil(3, function()
		return UptownStrings.get("map.title") == side
	end), UptownStrings.get("map.title"))
	local began = os.clock()
	local drawn = waitUntil(30, function()
		return WardArt.isShown(Regions.List[side].home)
	end)
	check("S06", "the home ward is drawn", drawn or side == "UPTOWN", string.format("%.1f s", os.clock() - began))
	local received = ArtPost.count()
	report:FireServer("measure", `{player:GetAttribute("TestRole")}.receivedMB`, math.round(received / 1e5) / 10)
	local wrong = {}
	for id, ward in CityMap.Wards do
		if ward.region ~= side and WardArt.isShown(id) then
			table.insert(wrong, id)
		end
	end
	check("S06", "and nothing of the other side is", #wrong == 0, table.concat(wrong, ", "))
end

local function asked()
	check("S01", "a new courier is asked", waitUntil(25, function()
		return Courier.getSave().choice == "OPEN"
	end), Courier.getSave().choice)
	check("S01", "both sides are on the screen", waitUntil(3, function()
		return shown("Sheet")
	end) and not shown("Sure"), "")
	local now = truth()
	check("S01", "without an avatar, a side or an account to earn with", not now.character and now.side == nil and now.faction == nil and now.snapshot == nil, `{now.side} {now.faction}`)
end

local function below()
	asked()
	for _, try in { { "ACCEPT", "FIRST_DROP" }, { "ACCEPT", "LOCAL" }, { "BUY", "SCRAP_DIAL" }, { "TALK", "Sallow" }, { "SHIFT", "SKIP" }, { "SYNC", nil } } :: { any } do
		request:FireServer(try[1], try[2])
		task.wait(0.15)
	end
	local now = truth()
	check("S02", "nothing can be earned, bought or taken before the choice", now.snapshot == nil and now.credits == 0 and now.stored == nil, `{now.credits} {now.stored}`)
	for _, odd in { "MIDTOWN", "downtown", "UPTOWN ", "", 1, 0 / 0, math.huge, true, { "DOWNTOWN" }, string.rep("D", 5000) } :: { any } do
		request:FireServer("CHOOSE", odd)
		task.wait(0.12)
	end
	request:FireServer("CHOOSE")
	task.wait(0.4)
	now = truth()
	check("S02", "a side that does not exist is not taken", now.faction == nil and now.stored == nil and Courier.getSave().choice == "OPEN" and not now.character, `{now.faction} {Courier.getSave().choice}`)

	ChoiceScreen.pick("DOWNTOWN")
	check("S03", "it asks once more, by name", waitUntil(2, function()
		return shown("Sure") and string.find(text("Question"), UptownStrings.get("choice.DOWNTOWN"), 1, true)
	end), text("Question"))
	ChoiceScreen.pick(nil)
	check("S03", "and one may go back", waitUntil(2, function()
		return not shown("Sure")
	end) and Courier.getSave().choice == "OPEN", "")
	ask:InvokeServer("faults", 5)
	ChoiceScreen.pick("DOWNTOWN")
	ChoiceScreen.join()
	check("S04", "while it is stored the screen says so", waitUntil(3, function()
		return Courier.getSave().choice == "SAVING"
	end), Courier.getSave().choice)
	request:FireServer("CHOOSE", "UPTOWN") -- a second wish while the first is on its way
	check("S04", "a store that does not answer is told, and nothing was chosen", waitUntil(30, function()
		return Courier.getSave().choice == "FAILED"
	end), Courier.getSave().choice)
	now = truth()
	check("S04", "no avatar, no side, nothing stored", not now.character and now.side == nil and now.faction == nil and now.stored == nil, `{now.stored}`)
	task.wait(0.2)
	check("S04", "the button offers to try again", text("Join") == UptownStrings.get("choice.again"), text("Join"))
	ask:InvokeServer("faults", 0)
	ChoiceScreen.join()
	request:FireServer("CHOOSE", "UPTOWN")
	request:FireServer("CHOOSE", "UPTOWN")
	arrived("DOWNTOWN")
	now = truth()
	check("S04", "the first wish counts, and the store has it", now.stored == "DOWNTOWN" and now.schema == 3, `{now.stored} schema {now.schema}`)
	report:FireServer("done", "chosen")

	request:FireServer("CHOOSE", "UPTOWN")
	task.wait(0.4)
	now = truth()
	check("S04", "a choice is for good", now.faction == "DOWNTOWN" and now.stored == "DOWNTOWN" and now.side == "DOWNTOWN", now.faction)
	atCounter("DISPATCH_GROUND")
	check("S07", "Uptown has no work and no shop for a courier of Downtown", send("ACCEPT", "LOCAL") ~= "" and contractOf() == nil and send("BUY", "MK2") ~= "", refusals[#refusals])
	for _, id in { "FIRST_DROP", "UNDER_COUNTER", "NIGHT_BREAD", "LONG_WAY_UP", "BELT_BUCKLES" } do
		check("S07", `{id} is carried and paid once`, work(id), refusals[#refusals])
	end
	local snapshot = Courier.getSnapshot()
	check("S07", "the first shift earns the Smuggler licence and 480 Credits", snapshot.licenses.SMUGGLER ~= nil and snapshot.licenses.CERTIFIED == nil and snapshot.credits == 480 and snapshot.reputation == 7, `{snapshot.credits} Cr, {snapshot.reputation} Rep`)
	atCounter("UNDERCOUNTER")
	check("S08", "a piece of Uptown is not sold here", send("BUY", "MK2") ~= "" and Courier.getSnapshot().credits == 480, refusals[#refusals])
	for _ = 1, 3 do
		request:FireServer("BUY", "SCRAP_DIAL")
	end
	task.wait(0.8)
	snapshot = Courier.getSnapshot()
	check("S08", "the Scrap Dial is bought once and worn at once", snapshot.credits == 180 and snapshot.loadout.CONTROL == "SCRAP_DIAL", snapshot.credits)
	local model = nil
	waitUntil(6, function()
		for _, item in (player.Character :: Model):GetDescendants() do
			if item:IsA("Model") and item:GetAttribute("Gear") == "SCRAP_DIAL" then
				model = item
			end
		end
		return model
	end)
	check("S08", "and seen on the courier", model ~= nil, "")
	place(pad("DOWNTOWN") + Vector3.new(40, 3, 0))
	local old = player.Character
	ask:InvokeServer("die")
	check("S08", "a new avatar starts on the same side again, with the piece", waitUntil(15, function()
		return player.Character and player.Character ~= old and player.Character:FindFirstChild("HumanoidRootPart") and (root().Position - pad("DOWNTOWN")).Magnitude < 12
	end) and Courier.getSnapshot().loadout.CONTROL == "SCRAP_DIAL", root().Position)
	report:FireServer("done", "route")
end

local function above()
	asked()
	waitUntil(60, function()
		return folder:GetAttribute("Turn") == "ABOVE"
	end)
	check("S01", "somebody else's choice changes nothing here", Courier.getSave().choice == "OPEN" and screen() ~= nil, Courier.getSave().choice)
	ChoiceScreen.pick("UPTOWN")
	ChoiceScreen.join()
	ChoiceScreen.join()
	arrived("UPTOWN")
	local now = truth()
	check("S04", "the store has it", now.stored == "UPTOWN" and now.schema == 3, now.stored)
	check("S07", "Uptown's first contract is paid", work("LOCAL"), refusals[#refusals])
	atCounter("UNDERCOUNTER")
	check("S07", "Downtown has no work and no shop for a courier of Uptown", send("ACCEPT", "FIRST_DROP") ~= "" and contractOf() == nil and send("BUY", "SCRAP_DIAL") ~= "", refusals[#refusals])
	report:FireServer("done", "route")
end

local function legacy()
	arrived("UPTOWN")
	check("S09", "whoever was here before is not asked", Courier.getSave().choice == nil, Courier.getSave().choice)
	local snapshot = Courier.getSnapshot()
	check("S09", "and has everything", snapshot and snapshot.credits == 1770 and snapshot.reputation == 41 and snapshot.deliveries == 21 and snapshot.licenses.GARDEN_RUNNER and snapshot.loadout.CONTROL == "MK2", snapshot and snapshot.credits)
	request:FireServer("CHOOSE", "DOWNTOWN")
	task.wait(0.4)
	check("S09", "nor can it be changed", truth().faction == "UPTOWN", truth().faction)
	report:FireServer("done", "route")
end

local function returned()
	arrived("DOWNTOWN")
	local snapshot = Courier.getSnapshot()
	check("S10", "comes back to the same side with what was earned", Courier.getSave().choice == nil and snapshot and snapshot.credits == 180 and snapshot.reputation == 7 and snapshot.licenses.SMUGGLER ~= nil and snapshot.loadout.CONTROL == "SCRAP_DIAL", snapshot and snapshot.credits)
	local now = truth()
	check("S10", "Reputation is stored on the side where it was earned", now.storedReputation.DOWNTOWN == 7 and now.storedReputation.UPTOWN == nil, now.storedReputation.DOWNTOWN)
	report:FireServer("done", "route")
end

local role = player:GetAttribute("TestRole")
while role == nil do
	task.wait()
	role = player:GetAttribute("TestRole")
end
report:FireServer("done", "ready")
if role == "BELOW" or role == "ABOVE" then
	waitUntil(60, function()
		return folder:GetAttribute("Started")
	end)
end
local ok, message = xpcall(({ BELOW = below, ABOVE = above, LEGACY = legacy, RETURNED = returned } :: any)[role :: string], debug.traceback)
if not ok then
	check("SETUP", "the role ran to its end", false, message)
	report:FireServer("done", "chosen")
	report:FireServer("done", "route")
end
if role == "BELOW" then
	waitUntil(200, function()
		return folder:GetAttribute("Leave")
	end)
	StudioTestService:LeaveTest()
end
