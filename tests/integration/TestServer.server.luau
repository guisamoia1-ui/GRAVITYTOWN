--!strict
-- GT-001 integration suite, server half. It does nothing unless Studio started the session with
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "GT001" })
-- Two clients play different roles at the same time over five short cycles; a third joins in the middle of UP.
-- Returns { checks = { { id, name, pass, detail } }, ... } through EndTest.
-- With quick = true it plays one cycle and the late join only: the two checks that need many rounds (GT-001-Q1).

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "GT001" then
	return
end

local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab.GravityConfig)
local GravityState = require(GravityLab.GravityState)
local ZoneRules = require(GravityLab.ZoneRules)
local snapshot = GravityLab.ClockSnapshot
local dev = ServerStorage.GravityLabDev
local arena = workspace.GravityLab

local QUICK = args.quick == true
local DOWN_SECONDS, UP_SECONDS, PHASES = 6, 6, if QUICK then 2 else 10
local VALID_STATES = { GROUNDED = true, FREE = true, ANCHORED = true, RECOVERING = true }

Players.RespawnTime = 1.5

type Check = { id: string, name: string, pass: boolean, detail: string }
local checks: { Check } = {}
local problems: { string } = {}
local timeline: { string } = {} -- every state change, as the server and as each client saw it

local function check(id: string, name: string, pass: boolean, detail: string?)
	table.insert(checks, { id = id, name = name, pass = pass, detail = detail or "" })
end

LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

-- Test-only channel. It exists only inside this session.
local folder = Instance.new("Folder")
folder.Name = "GT001Test"
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
local ask = Instance.new("RemoteFunction")
ask.Name = "Ask"
ask.Parent = folder
folder:SetAttribute("Quick", QUICK)
folder.Parent = ReplicatedStorage

local clientFlips: { [string]: { any } } = {}
local ready: { [Player]: boolean } = {}

report.OnServerEvent:Connect(function(player, kind, a, b, c, d)
	if kind == "check" then
		check(a, `{player:GetAttribute("TestRole")}: {b}`, c == true, tostring(d))
	elseif kind == "ready" then
		ready[player] = true
	elseif kind == "flips" then
		clientFlips[player:GetAttribute("TestRole") :: string] = a
	elseif kind == "state" then
		table.insert(timeline, `client {player:GetAttribute("TestRole")} {a}`)
	elseif kind == "problem" then
		table.insert(problems, `{player:GetAttribute("TestRole")}: {a}`)
	end
end)

local function rootOf(player: Player): BasePart?
	return if player.Character then player.Character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

ask.OnServerInvoke = function(player: Player, request: string, value: any): any
	local root = rootOf(player)
	if request == "kill" then
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	elseif request == "place" and root then
		root.CFrame = CFrame.new(value)
		root.AssemblyLinearVelocity = Vector3.zero
	elseif request == "truth" and root then
		return {
			state = root:GetAttribute("GT_State"),
			recoverCount = root:GetAttribute("GT_RecoverCount"),
			position = root.Position,
			phaseId = snapshot:GetAttribute("PhaseId"),
			endsAt = snapshot:GetAttribute("PhaseEndsAt"),
			now = time(),
		}
	end
	return nil
end

-- Observers ------------------------------------------------------------------------------------------------

local phaseLog: { { id: number, at: number, startedAt: number } } = {}
snapshot:GetAttributeChangedSignal("PhaseId"):Connect(function()
	table.insert(phaseLog, {
		id = snapshot:GetAttribute("PhaseId") :: number,
		at = time(),
		startedAt = snapshot:GetAttribute("PhaseStartedAt") :: number,
	})
end)

local fixed: { [BasePart]: CFrame } = {}
for _, part in arena:GetDescendants() do
	if part:IsA("BasePart") and part.Anchored then
		fixed[part] = part.CFrame
	end
end

local ride = { rise = 0, samples = 0 } -- the rider in the air while gravity is UP, as the server has it
local extremes = { rise = 0, fall = 0, fallAt = "", outsideSeconds = 0, badStates = 0, samples = 0 }
local outsideSince: { [Player]: number } = {}
local crates = { looseMax = -math.huge, looseMin = math.huge, tiedMax = -math.huge }
local looseCrate, tiedCrate = arena.Props.CrateLoose, arena.Props.CrateTied
local observing = false
local lastState: { [Player]: string } = {}

-- Air steering, measured where it is decided, while the RIDER flies free between the ground and the upper
-- platform: the largest horizontal speed change in one step, and the acceleration kept up over 0.3 s.
-- A busy server runs two simulation steps between two samples. Simulated time tells: the second step may add what the
-- configured acceleration gives in that time and no more, so the limit of a single step stays what it was (GT-001-Q1).
local STEER_WINDOW = 18
local STEER_STEP_LIMIT = 4 -- studs/s; an avatar without the limit goes from 0 to 20 within a few steps
local SIMULATION_STEP = 1 / 60
local steering = { max = 0, step = 0, raw = 0, rawSeconds = 0, samples = {} :: { { velocity: Vector3, at: number } } }

local function sampleSteering(root: BasePart, state: string)
	local y = root.Position.Y
	if state ~= "FREE" or y < 8 or y > 55 then
		table.clear(steering.samples)
		return
	end
	table.insert(steering.samples, { velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1), at = time() })
	if #steering.samples > 1 then
		local before = steering.samples[#steering.samples - 1]
		local latest = steering.samples[#steering.samples]
		local change, seconds = (latest.velocity - before.velocity).Magnitude, latest.at - before.at
		steering.step = math.max(steering.step, change - GravityConfig.Motion.AirAcceleration * math.max(0, seconds - SIMULATION_STEP))
		if change > steering.raw then
			steering.raw, steering.rawSeconds = change, seconds
		end
	end
	if #steering.samples > STEER_WINDOW + 1 then
		table.remove(steering.samples, 1)
	end
	if #steering.samples == STEER_WINDOW + 1 then
		local first, last = steering.samples[1], steering.samples[STEER_WINDOW + 1]
		steering.max = math.max(steering.max, (last.velocity - first.velocity).Magnitude / (last.at - first.at))
	end
end

RunService.PostSimulation:Connect(function()
	if not observing then
		return
	end
	crates.looseMax = math.max(crates.looseMax, looseCrate.Position.Y)
	crates.looseMin = math.min(crates.looseMin, looseCrate.Position.Y)
	crates.tiedMax = math.max(crates.tiedMax, tiedCrate.Position.Y)
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		local state = root and root:GetAttribute("GT_State")
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if root == nil or state == nil or humanoid == nil or humanoid.Health <= 0 then
			continue -- a dead avatar is a ragdoll without gravity forces until it is replaced
		end
		local label = `{state} {root:GetAttribute("GT_AnchorId")}`
		if lastState[player] ~= label then
			lastState[player] = label
			local at = root.Position
			table.insert(timeline, string.format("server %s %.3f %s at (%.1f, %.1f, %.1f) held=%s",
				tostring(player:GetAttribute("TestRole")), time(), label, at.X, at.Y, at.Z, tostring(root:GetAttribute("GT_Held"))))
		end
		if player:GetAttribute("TestRole") == "RIDER" then
			sampleSteering(root, state :: string)
			local clock = GravityState.resolve(time())
			if state == "FREE" and clock and clock.phase == "UP" and root.Position.Y > 8 then
				ride.samples += 1
				ride.rise = math.max(ride.rise, root.AssemblyLinearVelocity.Y)
			end
		end
		extremes.samples += 1
		extremes.rise = math.max(extremes.rise, root.AssemblyLinearVelocity.Y)
		if root.AssemblyLinearVelocity.Y < extremes.fall then
			extremes.fall = root.AssemblyLinearVelocity.Y
			extremes.fallAt = string.format("%s %s at y=%.1f, t=%.2f", tostring(player:GetAttribute("TestRole")), tostring(state), root.Position.Y, time())
		end
		if not VALID_STATES[state :: string] or (state == "ANCHORED") ~= (root:GetAttribute("GT_AnchorId") ~= "") then
			extremes.badStates += 1
		end
		if ZoneRules.outOfBounds(root.Position, GravityConfig.Bounds) then
			outsideSince[player] = outsideSince[player] or time()
			extremes.outsideSeconds = math.max(extremes.outsideSeconds, time() - outsideSince[player])
		else
			outsideSince[player] = nil
		end
	end
end)

-- Everything that could pile up: forces, constraints and the total number of world instances.
local function census(): { forces: number, instances: number }
	local forces, instances = 0, 0
	for _, item in workspace:GetDescendants() do
		if item:IsA("BodyMover") or item:IsA("VectorForce") or item:IsA("LinearVelocity") or item:IsA("AlignPosition") then
			forces += 1
		end
		if item:IsDescendantOf(arena) then
			instances += 1
		end
	end
	return { forces = forces, instances = instances }
end

local function waitForPlayers(count: number, timeout: number): boolean
	local deadline = os.clock() + timeout
	while #Players:GetPlayers() < count do
		if os.clock() > deadline then
			return false
		end
		task.wait(0.1)
	end
	return true
end

local function waitUntil(moment: number)
	while time() < moment do
		task.wait()
	end
end

-- Run ------------------------------------------------------------------------------------------------------

local ROLES = { "RIDER", "HOLDER", "LATE" }
local joined = 0
local function assignRole(player: Player)
	joined += 1
	player:SetAttribute("TestRole", ROLES[joined])
end
Players.PlayerAdded:Connect(assignRole)
for _, player in Players:GetPlayers() do
	assignRole(player)
end

local function run()
	check("SETUP", "two clients connected", waitForPlayers(2, 60), "")
	for _, player in Players:GetPlayers() do
		local deadline = os.clock() + 75
		while not ready[player] and os.clock() < deadline do
			task.wait(0.1)
		end
	end
	task.wait(2)

	-- Five cycles
	dev:SetAttribute("DownSeconds", DOWN_SECONDS)
	dev:SetAttribute("UpSeconds", UP_SECONDS)
	dev:SetAttribute("Enabled", true)
	task.wait()
	table.clear(phaseLog) -- the signal is deferred, so the first publish of phase 1 may be in the log
	observing = true
	local firstEnd = snapshot:GetAttribute("PhaseEndsAt") :: number
	local start = firstEnd - DOWN_SECONDS
	folder:SetAttribute("StartedAt", start)

	local censuses = {}
	for cycle = 1, PHASES / 2 do
		waitUntil(start + (cycle - 1) * (DOWN_SECONDS + UP_SECONDS) + DOWN_SECONDS - 0.3)
		table.insert(censuses, census())
	end
	-- Phase 10 (UP) becomes the long one the third client joins. Phase 11 never starts in this session.
	waitUntil(start + (PHASES - 1) * 6 + 5)
	folder:SetAttribute("CyclesDone", true)

	-- G01
	local inOrder, onTime, worst = true, true, 0
	for index, entry in phaseLog do
		inOrder = inOrder and entry.id == index + 1
		local late = entry.at - entry.startedAt
		worst = math.max(worst, late)
		onTime = onTime and late >= 0 and late < 0.1 and math.abs(entry.startedAt - (firstEnd + (index - 1) * 6)) < 1e-3
	end
	check("G01", "one published flip per phase id, in order", inOrder and #phaseLog == PHASES - 1, `{#phaseLog} flips`)
	check("G01", "flips land on schedule with no drift", onTime, string.format("latest publish %.3f s after the boundary", worst))

	-- G04, G06, G08 as the server saw them
	local motion = GravityConfig.Motion
	check("G04", "rise and fall speeds stay within the caps", extremes.rise <= 52 and extremes.fall >= -motion.FallSpeedCap - 5,
		string.format("max up %.1f (a normal jump starts at 50), max down %.1f (%s), %d samples", extremes.rise, extremes.fall, extremes.fallAt, extremes.samples))
	check("G04", "rise is capped on the server, where it counts", ride.samples > 60 and ride.rise <= motion.RiseSpeedCap + 1, string.format("max rise %.2f in %d samples", ride.rise, ride.samples))
	check("G04", "air steering is gradual", steering.max > motion.AirAcceleration * 0.5 and steering.max <= motion.AirAcceleration * 1.2 and steering.step <= STEER_STEP_LIMIT,
		string.format("%.1f studs/s2 over 0.3 s (configured %.0f), largest single step %.2f studs/s; largest between two samples %.2f in %.1f steps", steering.max, motion.AirAcceleration, steering.step, steering.raw, steering.rawSeconds / SIMULATION_STEP))
	check("G06", "no impossible state on the server", extremes.badStates == 0, `{extremes.badStates} bad samples`)
	check("G08", "nobody stays outside the limits", extremes.outsideSeconds < 0.2, string.format("longest %.3f s", extremes.outsideSeconds))

	-- G09
	local moved = 0
	for part, cframe in fixed do
		if part.CFrame ~= cframe then
			moved += 1
		end
	end
	check("G09", "architecture never moves", moved == 0, `{moved} of the anchored parts moved`)
	check("G09", if QUICK then "tied crate stops at its rope" else "loose crate travels, tied crate stops at its rope", (QUICK or (crates.looseMax > 80 and crates.looseMin < 3)) and crates.tiedMax < 14,
		string.format("loose %.1f..%.1f, tied max %.1f", crates.looseMin, crates.looseMax, crates.tiedMax))

	-- G14
	local steady = true
	local counts = {}
	for _, entry in censuses do
		steady = steady and entry.forces == censuses[1].forces and entry.instances == censuses[1].instances
		table.insert(counts, `{entry.forces}/{entry.instances}`)
	end
	check("G14", "no forces or instances pile up over five cycles", steady, `forces/instances per cycle: {table.concat(counts, " ")}`)

	-- G02 and G13: stretch the UP phase now running, so the join is certain to land inside it.
	local before = #Players:GetPlayers()
	dev:SetAttribute("UpSeconds", 45)
	StudioTestService:AddPlayers(1)
	local arrived = waitForPlayers(before + 1, 35)
	check("G02", "third client joined during UP", arrived and GravityState.resolve(time()).phase == "UP", "")
	local lateDone = false
	if arrived then
		local late: Player? = nil
		for _, player in Players:GetPlayers() do
			if player:GetAttribute("TestRole") == "LATE" then
				late = player
			end
		end
		local anchoredBeforeLeaving = false
		-- Under simulated delay the goodbye dies with the client's process, and the server only notices the silence.
		local patience = 20
		for _, player in Players:GetPlayers() do
			patience = if player:GetNetworkPing() > 0.08 then 60 else patience
		end
		local deadline = os.clock() + patience
		while os.clock() < deadline and late and late.Parent do
			local root = rootOf(late)
			if root and root:GetAttribute("GT_State") == "ANCHORED" then
				anchoredBeforeLeaving = true
			end
			task.wait()
		end
		lateDone = late ~= nil and late.Parent == nil
		check("G13", "client left while holding an anchor", lateDone and anchoredBeforeLeaving, `left={lateDone} anchored={anchoredBeforeLeaving}`)
	end
	task.wait(0.5)
	local others = 0
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if root and VALID_STATES[root:GetAttribute("GT_State") :: string] then
			others += 1
		end
	end
	check("G13", "the other clients keep playing", others == before, `{others} of {before}`)

	-- G12
	for _, role in { "RIDER", "HOLDER" } do
		local flips = clientFlips[role]
		local same, latest = flips ~= nil and #flips == #phaseLog, 0
		if flips then
			for index, flip in flips do
				local mine = phaseLog[index]
				same = same and mine ~= nil and mine.id == flip.id and math.abs(mine.startedAt - flip.startedAt) < 1e-3
				latest = math.max(latest, flip.at - flip.startedAt)
			end
		end
		check("G12", `{role} saw the same flips as the server`, same,
			string.format("%d flips, shown at most %.3f s after the boundary", if flips then #flips else 0, latest))
	end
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
	local result = { total = #checks, failed = failed, checks = checks, problems = problems, timeline = timeline }
	print("[GT001] " .. HttpService:JSONEncode(result))
	StudioTestService:EndTest(result)
end)
