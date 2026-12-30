--!strict
-- GT-001 integration suite, client half. Waits for the folder that only the server half creates, so it does
-- nothing in a normal session. It plays through the same InputActions as a person, using scripted bindings.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local folder = ReplicatedStorage:WaitForChild("GT001Test", 5)
if folder == nil then
	return
end

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab.GravityConfig)
local GravityState = require(GravityLab.GravityState)
local report = folder:WaitForChild("Report") :: RemoteEvent
local ask = folder:WaitForChild("Ask") :: RemoteFunction
local player = Players.LocalPlayer
local clientScript = player:WaitForChild("PlayerScripts"):WaitForChild("GravityLabClient")
local DisplayClock = require(clientScript:WaitForChild("DisplayClock")) :: any
local SyncGate = require(clientScript:WaitForChild("SyncGate")) :: any

local MOTION, ANCHOR = GravityConfig.Motion, GravityConfig.Anchor

local function check(id: string, name: string, pass: boolean, detail: string?)
	report:FireServer("check", id, name, pass, detail or "")
end

LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError then
		report:FireServer("problem", message)
	end
end)

-- What this client saw, frame by frame
local flips: { any } = {}
local lastPhase = 0
local tampering = false
local lastLabel = ""
RunService.PreRender:Connect(function()
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if body and folder:GetAttribute("StartedAt") and not tampering then
		local label = `{body:GetAttribute("GT_State")} {body:GetAttribute("GT_AnchorId")}`
		if label ~= lastLabel then
			lastLabel = label
			report:FireServer("state", string.format("%.3f %s y=%.1f", time(), label, body.Position.Y))
		end
	end
	local clock = GravityState.resolve(DisplayClock.now()) -- the phase the HUD is showing
	if clock and clock.phaseId ~= lastPhase and not tampering then
		if lastPhase ~= 0 then
			table.insert(flips, { id = clock.phaseId, at = time(), startedAt = clock.startedAt })
		end
		lastPhase = clock.phaseId
	end
end)

-- The neighbouring wards are built in the first seconds after somebody joins, and each large model costs a long frame. That is
-- measured elsewhere; a key held for three frames and speeds taken between two samples need a client that has finished.
local CALM_SECONDS, LONG_FRAME, PATIENCE_SECONDS = 4, 0.025, 60
local function settle()
	local startedAt, calmSince, last = os.clock(), os.clock(), os.clock()
	while os.clock() - calmSince < CALM_SECONDS and os.clock() - startedAt < PATIENCE_SECONDS do
		RunService.Heartbeat:Wait()
		local now = os.clock()
		if now - last > LONG_FRAME or (ReplicatedStorage:FindFirstChild("GravityTown") and workspace:FindFirstChild("WardDress") == nil) then
			calmSince = now
		end
		last = now
	end
end

-- Pilot ----------------------------------------------------------------------------------------------------

local function scripted(action: Instance): any
	local binding = Instance.new("InputBinding")
	binding.Name = "TestBinding"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	return binding
end

local moveBinding = scripted(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
local jumpBinding = scripted(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("JumpAction"))
local anchorBinding = scripted(player:WaitForChild("GravityLabContext"):WaitForChild("AnchorAction"))

local function root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end

local function stateOf(): string
	local value = root():GetAttribute("GT_State")
	return if type(value) == "string" then value else "NONE"
end

local function press()
	anchorBinding:Fire(true)
	task.wait(0.05)
	anchorBinding:Fire(false)
	task.wait(0.05)
end

local function stop()
	moveBinding:Fire(Vector2.zero)
end

-- One steering update. True once within `near` studs, measured horizontally.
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

local function phaseWindow(phaseId: number): (number, number)
	local start = folder:GetAttribute("StartedAt") :: number
	return start + (phaseId - 1) * 6, start + phaseId * 6
end

local function waitUntil(moment: number)
	while time() < moment do
		task.wait()
	end
end

-- Runs `step` every frame until it returns true or `deadline` passes.
local function drive(deadline: number, step: () -> boolean?): boolean
	while time() < deadline do
		if step() then
			stop()
			return true
		end
		task.wait()
	end
	stop()
	return false
end

local function goTo(target: Vector3, deadline: number): boolean
	return drive(deadline, function()
		return steer(target, 1.5)
	end)
end

-- Kills the avatar on the server and checks the replacement.
local function resetCheck(id: string, name: string)
	local old = player.Character
	ask:InvokeServer("kill")
	local deadline = time() + 4
	while (player.Character == old or player.Character == nil) and time() < deadline do
		task.wait()
	end
	local fresh = root()
	task.wait(0.6)
	local y0 = fresh.Position
	local moved = goTo(y0 + Vector3.new(5, 0, 0), time() + 1)
	local anchorId = fresh:GetAttribute("GT_AnchorId")
	check(id, name, player.Character ~= old and moved and stateOf() == "GROUNDED" and anchorId == "" and fresh.Position.Y < 6,
		string.format("state=%s y=%.1f moved=%s", stateOf(), fresh.Position.Y, tostring(moved)))
end

-- Roles ----------------------------------------------------------------------------------------------------

local function rider()
	local pad = Vector3.new(-34, 0, 0)

	local _, ends = phaseWindow(1)
	check("G04", "walks to the launch pad", goTo(pad, ends), "")

	-- UP: ride, steer, land on the upper dock
	local starts
	starts, ends = phaseWindow(2)
	waitUntil(starts)
	local maxRise, frames, over, highest = 0, 0, 0, ""
	local docked = drive(ends, function()
		local rise = root().AssemblyLinearVelocity.Y
		frames += 1
		over += if rise > MOTION.RiseSpeedCap + 0.05 then 1 else 0
		if rise > maxRise then
			maxRise, highest = rise, string.format("y=%.1f, %s, %.2f s into the ride", root().Position.Y, stateOf(), time() - starts)
		end
		local y = root().Position.Y
		if y > 63 then
			steer(Vector3.new(-1, 0, 0), 1.5)
		elseif y > 12 and y < 50 then
			-- Full stick one way, then the other: the hardest case for the steering limit.
			steer(Vector3.new(-34, 0, if y < 31 then 60 else -60), 1)
		end
		return stateOf() == "GROUNDED" and root().Position.Y > 55
	end)
	check("G04", "UP carries a loose avatar to the upper dock", docked, string.format("after %.1f s at y=%.1f", time() - starts, root().Position.Y))
	check("G04", "rise is capped on the client too", maxRise <= MOTION.RiseSpeedCap + 1,
		string.format("max rise %.1f (%s); above %.0f in %d of %d frames", maxRise, highest, MOTION.RiseSpeedCap, over, frames))
	if folder:GetAttribute("Quick") then
		return
	end

	-- DOWN: back through the opening to the ground
	starts, ends = phaseWindow(3)
	waitUntil(starts)
	local landed = drive(ends, function()
		steer(pad, 1)
		return stateOf() == "GROUNDED" and root().Position.Y < 6
	end)
	check("G04", "DOWN brings the avatar back to the ground", landed, string.format("after %.1f s", time() - starts))

	-- Resets in both phases
	starts = phaseWindow(4)
	waitUntil(starts + 1.5)
	check("G07", "is flying when reset", stateOf() == "FREE" and root().Position.Y > 10, string.format("y=%.1f", root().Position.Y))
	resetCheck("G07", "reset during UP gives a clean, walkable avatar")
	starts = phaseWindow(5)
	waitUntil(starts + 1)
	resetCheck("G07", "reset during DOWN gives a clean, walkable avatar")

	-- Upper limit during UP
	starts, ends = phaseWindow(6)
	waitUntil(starts + 0.5)
	check("G08", "a stable zone keeps gravity DOWN during UP", stateOf() == "GROUNDED", stateOf())
	ask:InvokeServer("place", Vector3.new(0, 118, 60))
	local recovering = drive(time() + 2, function()
		return stateOf() == "RECOVERING"
	end)
	local back = drive(ends, function()
		return stateOf() == "GROUNDED"
	end)
	local from = root().Position
	check("G08", "leaving the top recovers, and control comes back in UP", recovering and back and goTo(from + Vector3.new(4, 0, 0), time() + 1),
		string.format("recovering=%s y=%.1f", tostring(recovering), root().Position.Y))

	-- DOWN the shaft to the lower platform
	starts, ends = phaseWindow(7)
	waitUntil(starts)
	local low = drive(ends, function()
		steer(Vector3.new(34, 0, 0), 1)
		return stateOf() == "GROUNDED" and root().Position.Y < -60
	end)
	check("G04", "the shaft leads to the lower platform", low, string.format("after %.1f s at y=%.1f", time() - starts, root().Position.Y))
	goTo(Vector3.new(48, 0, 0), ends)

	-- UP under the ground slab: pressed against a ceiling, still steerable, never through it
	starts, ends = phaseWindow(8)
	waitUntil(starts + 3.4)
	local under = root().Position
	local slid = goTo(under + Vector3.new(0, 0, 10), starts + 5)
	check("G08", "pressed against a ceiling the avatar can still steer", slid and under.Y > -14 and root().Position.Y < -4,
		string.format("y=%.1f, slid %.1f studs", root().Position.Y, (root().Position - under).Magnitude))

	-- DOWN: walk off the lower platform and fall out of the world
	starts, ends = phaseWindow(9)
	waitUntil(starts)
	local count = root():GetAttribute("GT_RecoverCount") :: number
	drive(ends, function()
		steer(root().Position + Vector3.new(20, 0, 0), 1)
		return root():GetAttribute("GT_RecoverCount") ~= count
	end)
	local safe = drive(ends + 2, function()
		return stateOf() == "GROUNDED"
	end)
	check("G08", "a natural fall off the world recovers by itself", root():GetAttribute("GT_RecoverCount") == count + 1 and safe,
		string.format("state=%s y=%.1f checkpoint=%s", stateOf(), root().Position.Y, tostring(root():GetAttribute("GT_CheckpointId"))))
end

local function holder()
	local _, ends = phaseWindow(1)
	goTo(Vector3.new(-28, 0, 3), ends - 2)
	press()
	check("G03", "holds on before the flip", stateOf() == "ANCHORED", tostring(root():GetAttribute("GT_AnchorId")))
	if folder:GetAttribute("Quick") then
		return
	end
	task.wait(0.7) -- the avatar has settled on its hold point, with its feet close to the floor
	local rest, hop = root():GetAttribute("GT_HoldPoint") :: Vector3, 0
	jumpBinding:Fire(true)
	local slipped = drive(time() + 0.4, function()
		hop = math.max(hop, (root().Position - rest).Magnitude)
		return stateOf() ~= "ANCHORED"
	end)
	jumpBinding:Fire(false)
	check("G03", "a jump near the floor does not tug at the hold", not slipped and hop < 0.6, string.format("%s, moved %.2f studs", stateOf(), hop))

	local starts
	starts, ends = phaseWindow(2)
	waitUntil(starts)
	local hold = root():GetAttribute("GT_HoldPoint") :: Vector3
	local drift, lostAt, jumped = 0, 0, false
	drive(ends - 1.8, function()
		if stateOf() == "ANCHORED" then
			drift = math.max(drift, (root().Position - hold).Magnitude)
		elseif lostAt == 0 then
			lostAt = time() - starts
		end
		if not jumped and time() > starts + 2 then
			jumped = true
			jumpBinding:Fire(true)
			task.wait(0.1)
			jumpBinding:Fire(false)
		end
		return false
	end)
	check("G03", "stays put while gravity is UP, even when jumping", lostAt == 0 and jumped and drift < 0.75,
		string.format("hold lost %s, max drift while held %.2f studs, hold point %s", if lostAt == 0 then "never" else string.format("%.2f s after the flip", lostAt), drift, tostring(hold)))
	press()
	task.wait(1)
	check("G03", "letting go in UP lifts off", stateOf() == "FREE" and root().AssemblyLinearVelocity.Y > 10,
		string.format("state=%s vy=%.1f", stateOf(), root().AssemblyLinearVelocity.Y))

	-- Spam next to the anchor
	starts, ends = phaseWindow(3)
	drive(ends - 3.2, function()
		return stateOf() == "GROUNDED" and steer(Vector3.new(-28, 0, 3), 1.5)
	end)
	local changes, impossible, previous = 0, 0, stateOf()
	local spamEnds = time() + 2.5
	local down = false
	local jump, at = 0, root().Position
	while time() < spamEnds do
		down = not down
		anchorBinding:Fire(down)
		task.wait()
		local now = stateOf()
		changes += if now ~= previous then 1 else 0
		previous = now
		impossible += if (now == "ANCHORED") ~= (root():GetAttribute("GT_AnchorId") ~= "") then 1 else 0
		jump = math.max(jump, (root().Position - at).Magnitude)
		at = root().Position
	end
	anchorBinding:Fire(false)
	for _ = 1, 4 do -- a press within the cooldown of the last grab does nothing, as it should
		task.wait(ANCHOR.CooldownSeconds + 0.1)
		if stateOf() ~= "ANCHORED" then
			break
		end
		press()
	end
	local limit = 2 * math.ceil(2.5 / ANCHOR.CooldownSeconds) + 4
	check("G06", "spam cannot beat the cooldown or break the state", impossible == 0 and changes <= limit and changes > 2,
		`{changes} state changes (limit {limit}), {impossible} impossible`)
	check("G06", "spam never teleports", jump < 4, string.format("largest move in one frame %.2f studs", jump))

	-- Grab the high anchor in flight
	starts, ends = phaseWindow(4)
	waitUntil(starts)
	local grabbed = drive(ends - 0.5, function()
		steer(Vector3.new(-29, 0, 0), 1)
		if root().Position.Y > 56 and root().Position.Y < 72 then
			press()
		end
		return stateOf() == "ANCHORED"
	end)
	check("G04", "an anchor can be caught in flight", grabbed and root():GetAttribute("GT_AnchorId") == "ANCHOR_HIGH",
		string.format("%s y=%.1f", tostring(root():GetAttribute("GT_AnchorId")), root().Position.Y))

	-- Refused anchors
	starts, ends = phaseWindow(5)
	waitUntil(starts + 0.5)
	check("G03", "still holding after the flip back DOWN", not grabbed or stateOf() == "ANCHORED", stateOf())
	if stateOf() == "ANCHORED" then
		press()
	end
	ask:InvokeServer("place", Vector3.new(0, 4, -27))
	task.wait(0.4)
	local function refused(expected: string): (boolean, string)
		local before = root().Position
		press()
		task.wait(0.5)
		local reason = root():GetAttribute("GT_RejectReason")
		return stateOf() ~= "ANCHORED" and reason == expected and (root().Position - before).Magnitude < 1,
			`{reason}, state={stateOf()}`
	end
	local ok, detail = refused("BLOCKED")
	check("G05", "an anchor behind glass is refused", ok, detail)
	goTo(Vector3.new(-16, 0, -32), ends - 0.9)
	ok, detail = refused("NO_TARGET")
	check("G05", "a look-alike without the tag, and a distant anchor, are refused", ok, detail)

	-- A tampered client: everything it writes must stay on its own machine
	starts, ends = phaseWindow(6)
	waitUntil(starts + 1)
	local body = root()
	local clockInstance = GravityLab:FindFirstChild("ClockSnapshot") :: Instance
	local realEnd = clockInstance:GetAttribute("PhaseEndsAt")
	tampering = true
	body:SetAttribute("GT_State", "ANCHORED")
	body:SetAttribute("GT_RecoverCount", 99)
	body.CFrame = CFrame.new(60, 60, 60)
	clockInstance:SetAttribute("PhaseId", 99)
	clockInstance:SetAttribute("PhaseEndsAt", 9e9)
	task.wait(0.4)
	local truth = ask:InvokeServer("truth")
	check("G05", "client-side tampering never reaches the server",
		truth.recoverCount ~= 99 and truth.phaseId == 6 and truth.endsAt == realEnd and (truth.position - Vector3.new(60, 60, 60)).Magnitude > 20,
		string.format("server: phase %d, state %s, at (%.0f, %.0f, %.0f)", truth.phaseId, tostring(truth.state), truth.position.X, truth.position.Y, truth.position.Z))
	clockInstance:SetAttribute("PhaseId", 6)
	clockInstance:SetAttribute("PhaseEndsAt", realEnd)
	task.wait(0.5)
	tampering = false
	truth = ask:InvokeServer("truth")
	check("G15", "the client is corrected back to the server's position", (truth.position - root().Position).Magnitude < 12,
		string.format("apart by %.1f studs", (truth.position - root().Position).Magnitude))
end

local function late()
	local deadline = os.clock() + 10 -- real seconds: this client's time() is about to jump
	while GravityState.read() == nil and os.clock() < deadline do
		task.wait()
	end
	-- The time this player is shown. The engine's own time() is still near zero here and jumps to the server's a moment
	-- later: read raw, it names a phase of the past (GT-001-Q1).
	local clock = GravityState.resolve(DisplayClock.now())
	local sent = time()
	local truth = ask:InvokeServer("truth")
	while truth == nil and os.clock() < deadline do
		task.wait(0.1)
		sent = time()
		truth = ask:InvokeServer("truth")
	end
	check("G02", "a late join gets the running phase and the same end time",
		clock ~= nil and truth ~= nil and clock.phase == "UP" and clock.phaseId == truth.phaseId and math.abs(clock.endsAt - truth.endsAt) < 1e-3,
		if clock and truth then `phase {clock.phaseId} {clock.phase}, ends {clock.endsAt} vs {truth.endsAt}` else "no clock")
	while not SyncGate.isOpen() do
		task.wait()
	end
	check("G02", "its controls open once its clock is in sync", SyncGate.getWait() < 8, string.format("after %.1f s", SyncGate.getWait()))
	sent = time()
	truth = ask:InvokeServer("truth")
	check("G02", "its countdown matches the server's clock", truth ~= nil and truth.now > sent - 0.25 and truth.now < time() + 0.25,
		if truth then string.format("server %.3f, asked at %.3f, answered at %.3f", truth.now, sent, time()) else "")

	-- Step out of the shelter in UP, catch the first anchor, then disconnect while holding it
	local caught = drive(time() + 8, function()
		steer(Vector3.new(-24, 0, 4), 1)
		if root().Position.X < -12 then
			press()
		end
		return stateOf() == "ANCHORED"
	end)
	check("G02", "the late client can play at once", caught, stateOf())
	-- Right after joining, the client's clock is still settling. Leave only once the server has the grab too.
	local confirmed = drive(time() + 4, function()
		truth = ask:InvokeServer("truth")
		return truth ~= nil and truth.state == "ANCHORED"
	end)
	check("G02", "the server confirms the late client's anchor", confirmed, if truth then tostring(truth.state) else "no answer")
	local dropped = drive(time() + 3, function()
		return stateOf() ~= "ANCHORED"
	end)
	check("G03", "a grab made right after joining is not lost", caught and confirmed and not dropped, stateOf())
	sent = time()
	truth = ask:InvokeServer("truth")
	check("G02", "its clock settles on the server's", truth ~= nil and truth.now > sent - 0.25 and truth.now < time() + 0.25,
		if truth then string.format("server %.3f, asked at %.3f, answered at %.3f", truth.now, sent, time()) else "")
	StudioTestService:LeaveTest()
end

-- Run ------------------------------------------------------------------------------------------------------

root()
if player:GetAttribute("TestRole") ~= "LATE" then
	while not SyncGate.isOpen() do
		task.wait()
	end
	settle()
	report:FireServer("ready")
end
while player:GetAttribute("TestRole") == nil do
	task.wait()
end
local role = player:GetAttribute("TestRole")

if role ~= "LATE" then
	while folder:GetAttribute("StartedAt") == nil do
		task.wait()
	end
	table.clear(flips)
	lastPhase = 1
end

local ok, message = xpcall(if role == "RIDER" then rider elseif role == "HOLDER" then holder else late, debug.traceback)
if not ok then
	check("SETUP", "client script ran to the end", false, message)
end
stop()

if role ~= "LATE" then
	while folder:GetAttribute("CyclesDone") ~= true do
		task.wait()
	end
	local seen = {}
	for _, flip in flips do
		if flip.id <= 10 then
			table.insert(seen, flip)
		end
	end
	report:FireServer("flips", seen)
end
