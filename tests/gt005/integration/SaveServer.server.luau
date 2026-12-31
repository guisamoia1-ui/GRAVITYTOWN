--!strict
-- GT-005 suite, server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "GT005" })
-- Real clients leave and come back. The store is the in-memory one, which this script also reads, breaks and hands to
-- "another server": it proves the game's side of saving, not Roblox's data stores.
--
--   COURIER   first visit: delivers, sees "saved", survives failed writes, leaves the moment after a delivery
--   FORGER    asks for money, licences and saves in every way it can; later another server takes its profile
--   RETURNED  COURIER again, in the UP phase, while its old lock is still there
--   VETERAN   a stored profile one delivery short of the licence: earns it, buys, leaves with a cargo in hand
--   VETERAN2  VETERAN again
--   DAMAGED   a profile that cannot be read
-- Takes about a minute and a half.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "GT005" then
	return
end

local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local clockSnapshot = ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("ClockSnapshot")
local GravityState = require(ReplicatedStorage.GravityLab.GravityState)
local town = ServerScriptService:WaitForChild("GravityTownServer")
local CourierService = require(town:WaitForChild("CourierService"))
local ProfileService = require(town:WaitForChild("Profile"):WaitForChild("ProfileService"))
local dev = ServerStorage:WaitForChild("GravityLabDev")

local DOWN_SECONDS, UP_SECONDS = 60, 45
local ROLES = { "COURIER", "FORGER", "RETURNED", "VETERAN", "VETERAN2", "DAMAGED" }
local KEYS = { COURIER = "User_1", RETURNED = "User_1", FORGER = "User_2", VETERAN = "User_3", VETERAN2 = "User_3", DAMAGED = "User_4" }
local EXPECTED_WARNING = "[Profile]" -- this suite breaks saves on purpose

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local function check(id: string, name: string, pass: boolean, detail: string?)
	table.insert(checks, { id = id, name = name, pass = pass, detail = detail or "" })
end
LogService.MessageOut:Connect(function(message, kind)
	if (kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning) and not string.find(message, EXPECTED_WARNING, 1, true) then
		table.insert(problems, `server: {message}`)
	end
end)

local folder = Instance.new("Folder")
folder.Name = "GT005Test"
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
local ask = Instance.new("RemoteFunction")
ask.Name = "Ask"
ask.Parent = folder

-- How long the server stood still, and when: a computer busy with something else shows here, and not as a fault of the game.
local PAUSE_SECONDS, RECENT_SECONDS = 0.25, 12
local began, last = os.clock(), os.clock()
local pauses: { { at: number, long: number } } = {}
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now - last >= PAUSE_SECONDS then
		table.insert(pauses, { at = now, long = now - last })
	end
	last = now
end)
local function pausesSince(from: number): string
	local count, longest, sum = 0, 0, 0
	for _, pause in pauses do
		if pause.at >= from then
			count, longest, sum = count + 1, math.max(longest, pause.long), sum + pause.long
		end
	end
	return string.format("%d pauses of the server, the longest %.1f s, %.1f s in all", count, longest, sum)
end

local byRole: { [string]: Player } = {}
local done: { [string]: boolean } = {}
report.OnServerEvent:Connect(function(player, kind, a, b, c, d)
	local role = tostring(player:GetAttribute("TestRole"))
	if kind == "check" then
		local detail = tostring(d)
		if c ~= true then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			detail ..= `; for the server at {root and root.Position}, after {pausesSince(os.clock() - RECENT_SECONDS)}`
		end
		check(a, `{role}: {b}`, c == true, detail)
	elseif kind == "done" then
		done[`{role}/{a}`] = true
	elseif kind == "problem" then
		table.insert(problems, `{role}: {a}`)
	end
end)

local function backend(): any
	return ProfileService.getStore().backend
end
local function stored(role: string): any
	return backend():read(KEYS[role])
end

ask.OnServerInvoke = function(player: Player, what: string, value: any): any
	local role = tostring(player:GetAttribute("TestRole"))
	if what == "truth" then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		return { state = CourierService.getSnapshot(player), save = ProfileService.getState(player), airControl = root and root.Parent:GetAttribute("GT_AirControl") }
	elseif what == "stored" then
		return stored(role)
	elseif what == "faults" then
		backend().faults = value
	elseif what == "takeover" then
		local raw = stored(role)
		raw.session = { id = "somebody", server = "ANOTHER", at = os.time() }
		raw.data.credits = 77
		backend():write(KEYS[role], raw)
	end
	return nil
end

local joined = 0
local function assignRole(player: Player)
	if player:GetAttribute("TestRole") then
		return
	end
	joined += 1
	byRole[ROLES[joined]] = player
	player:SetAttribute("TestRole", ROLES[joined])
end
ProfileService.setKeyOf(function(player: Player): string
	assignRole(player)
	return KEYS[tostring(player:GetAttribute("TestRole"))]
end)
Players.PlayerAdded:Connect(assignRole)
for _, player in Players:GetPlayers() do
	assignRole(player)
end
folder.Parent = ReplicatedStorage

-- How much longer a route may take when a player's network is slow. Nothing on a normal one.
local function slow(): number
	for _, player in Players:GetPlayers() do
		if player:GetNetworkPing() > 0.08 then
			return 40
		end
	end
	return 0
end

local function waitFor(key: string, seconds: number)
	local deadline = os.clock() + seconds + slow()
	while not done[key] do
		if os.clock() > deadline then
			check("SETUP", `"{key}" in time`, false, `within {seconds} s`)
			return
		end
		task.wait(0.1)
	end
end
local function waitGone(role: string)
	local deadline = os.clock() + 15 + slow()
	while byRole[role] and byRole[role].Parent and os.clock() < deadline do
		task.wait(0.05)
	end
	task.wait(0.5)
end
local function waitJoined(count: number)
	local deadline = os.clock() + 40
	while joined < count and os.clock() < deadline do
		task.wait(0.05)
	end
end

local function run()
	waitFor("COURIER/ready", 60)
	waitFor("FORGER/ready", 30)
	dev:SetAttribute("DownSeconds", DOWN_SECONDS)
	dev:SetAttribute("UpSeconds", UP_SECONDS)
	dev:SetAttribute("Enabled", true)
	task.wait()
	folder:SetAttribute("StartedAt", (clockSnapshot:GetAttribute("PhaseEndsAt") :: number) - DOWN_SECONDS)

	check("P02", "Studio saves in memory and never claims that it lasts", backend().name == "MEMORY" and not ProfileService.getState(byRole.COURIER).durable, backend().name)

	-- FORGER's requests must leave no trace in the store either.
	waitFor("FORGER/forged", 30)
	local forged = stored("FORGER")
	check("P03", "the forger's stored profile is as empty as on arrival", forged.data.credits == 0 and (forged.data.reputation.UPTOWN or 0) == 0 and next(forged.data.upgrades) == nil and next(forged.data.licenses) == nil and #forged.data.receipts == 0,
		HttpService:JSONEncode(forged.data))

	-- COURIER delivers and is gone the same moment.
	waitFor("COURIER/route", 60)
	waitGone("COURIER")
	-- Two requests were told to fail, so the last save is still being tried again, for up to 3.6 s. Nobody else may read or
	-- write this profile before it is through: that is what its lock is for.
	local goneAt = os.clock()
	while stored("COURIER").session ~= nil and os.clock() - goneAt < 8 do
		task.wait()
	end
	local closedAfter = os.clock() - goneAt
	local left = stored("COURIER")
	check("P01", "paid a moment before leaving: the money is stored and the lock is free", left.data.credits == 220 and #left.data.receipts == 2 and left.session == nil,
		`{left.data.credits} Credits, {#left.data.receipts} receipts, lock {left.session ~= nil}, closed {string.format("%.1f", closedAfter)} s after the check began`)
	check("P01", "neither contract, position, anchor nor clock is stored", left.data.contract == nil and left.data.position == nil and left.data.anchor == nil and left.data.phase == nil, HttpService:JSONEncode(left.data))

	-- The old server "has not closed yet" when COURIER is back. VETERAN joins at the same time.
	left.session = { id = "late", server = "ANOTHER", at = os.time() }
	backend():write(KEYS.COURIER, left)
	backend():write(KEYS.VETERAN, {
		schema = 1, revision = 8, savedAt = 1,
		data = {
			credits = 290, reputation = { UPTOWN = 6 }, upgrades = {}, deliveries = 3, delivered = { UPPER = 1, RETURN = 1, TOWER = 1 },
			lastPaid = {}, licenses = {}, lessons = { CLIP = true }, shiftSkipped = true, receipts = {},
		},
	})
	StudioTestService:AddPlayers(1)
	waitJoined(3)
	StudioTestService:AddPlayers(1)
	waitFor("RETURNED/waiting", 40)
	local now = GravityState.resolve(time())
	left.session = nil
	backend():write(KEYS.COURIER, left)
	waitFor("RETURNED/route", 30)
	check("P01", "COURIER came back", now ~= nil, if now then `in {now.phase}` else "no clock")

	-- VETERAN is off with a cargo in hand; another one takes the FORGER's profile in the meantime.
	waitFor("VETERAN/route", 50)
	folder:SetAttribute("Takeover", true)
	waitGone("VETERAN")
	local veteran = stored("VETERAN")
	check("P01", "left with a cargo: licence, purchase and money are stored, the cargo is not", veteran.data.credits == 90 and veteran.data.upgrades.MK2 == true and type(veteran.data.licenses.CERTIFIED) == "number" and veteran.data.contract == nil and #veteran.data.receipts == 1,
		HttpService:JSONEncode(veteran.data))
	waitFor("FORGER/lost", 40)
	local taken = stored("FORGER")
	check("P02", "the profile the other server took is still the other server's", taken.session ~= nil and taken.session.server == "ANOTHER" and taken.data.credits == 77, HttpService:JSONEncode(taken.session))

	-- Back in the UP phase, and a courier whose file is damaged.
	local broken = '{"schema":1,"revision":4,"savedAt":9,"data":"damaged"}'
	backend().values[KEYS.DAMAGED] = broken
	dev:SetAttribute("DownSeconds", 5)
	local deadline = os.clock() + 70
	while os.clock() < deadline do
		local clock = GravityState.resolve(time())
		if clock and clock.phase == "UP" and clock.remaining > 25 then
			break
		end
		task.wait(0.1)
	end
	StudioTestService:AddPlayers(1)
	waitJoined(5)
	StudioTestService:AddPlayers(1)
	waitFor("VETERAN2/route", 50)
	waitFor("DAMAGED/route", 50)
	waitGone("DAMAGED")
	check("P02", "a damaged profile is still there byte by byte after the visit", backend().values[KEYS.DAMAGED] == broken, tostring(backend().values[KEYS.DAMAGED]))
end

task.spawn(function()
	local ok, message = xpcall(run, debug.traceback)
	if not ok then
		check("SETUP", "suite ran to the end", false, message)
	end
	local failed = 0
	for _, entry in checks do
		failed += if entry.pass then 0 else 1
	end
	StudioTestService:EndTest({ total = #checks, failed = failed, checks = checks, problems = problems, measures = { server = `{pausesSince(began)} within {math.round(os.clock() - began)} s` } })
end)
