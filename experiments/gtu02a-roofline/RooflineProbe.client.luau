--!strict
-- RooflineProbe: walks and flies the grey-box with the player's own controls and writes down times and heights.
-- EXPERIMENT (GT-U02.A preflight). It starts only when a person at Studio sets the attribute RooflineRun of the player:
--   OUT_DOWN  the whole crossing on foot with a real cargo, and back by The Drop
--   OUT_UP    the crossing in UP under roofs and by The Drop, back by the stair, and the delivery on Roof 7
--   WARD      the three addresses, the stairs and the raised walk, in the phase the run starts in
--   SAFETY    enters The Drop in both phases and steers to every side
--   LEAKS     in UP, pushes against every edge of the dock, the bridge, the street, the courts and the station
--   TURN      the same, with the gravity turning in mid-flight (use short phases)
-- It writes the attributes RooflineLog and RooflineDone of the player, on this client only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local Layout = require(ReplicatedStorage:WaitForChild("RooflineLayout"))
local player = Players.LocalPlayer
local scripts = player:WaitForChild("PlayerScripts")
local lab = scripts:WaitForChild("GravityLabClient")
local DisplayClock = require(lab:WaitForChild("DisplayClock")) :: any
local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityState")) :: any
local GravityConfig = require(ReplicatedStorage.GravityLab:WaitForChild("GravityConfig")) :: any
local Courier = require(scripts:WaitForChild("GravityTownClient"):WaitForChild("Courier")) :: any
local request = ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Net"):WaitForChild("Request") :: RemoteEvent
local place = ReplicatedStorage:WaitForChild("RooflinePlace") :: RemoteEvent
GravityConfig.Bounds.HalfX, GravityConfig.Bounds.HalfZ, GravityConfig.Bounds.MaxY = 450, 190, 170

local P = Layout.Points
local moveBinding = Instance.new("InputBinding") :: any
moveBinding.Name, moveBinding.Type = "RooflineProbe", Enum.InputBindingType.Scriptable
moveBinding.Parent = player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction")

local lines: { string } = {}
local function log(text: string)
	table.insert(lines, text)
	player:SetAttribute("RooflineLog", table.concat(lines, "\n"))
end

local function root(): BasePart
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("HumanoidRootPart") :: BasePart
end

local function feet(): Vector3
	return root().Position - Vector3.new(0, 3, 0)
end

local function clock(): any
	return GravityState.resolve(DisplayClock.now())
end

local function stop()
	moveBinding:Fire(Vector2.zero)
end

local function steer(target: Vector3, near: number): boolean
	local offset = (target - root().Position) * Vector3.new(1, 0, 1)
	if offset.Magnitude < near then
		return true
	end
	local camera = workspace.CurrentCamera.CFrame
	local forward = (camera.LookVector * Vector3.new(1, 0, 1)).Unit
	local right = (camera.RightVector * Vector3.new(1, 0, 1)).Unit
	moveBinding:Fire(Vector2.new(offset.Unit:Dot(right), offset.Unit:Dot(forward)))
	return false
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait()
	end
	return false
end

-- Follows points on foot or in the air. Says where it stopped when a point is not reached in time.
local function follow(points: { Vector3 }, near: number?): boolean
	for index, point in points do
		local reached = waitFor(math.max(4, (point - root().Position).Magnitude / 9), function()
			return steer(point, near or 1.4)
		end)
		if not reached then
			stop()
			local at = feet()
			log(string.format("  STUCK on the way to point %d (%.0f, %.0f, %.0f): stands at (%.1f, %.1f, %.1f)", index, point.X, point.Y, point.Z, at.X, at.Y, at.Z))
			return false
		end
	end
	stop()
	return true
end

local function timed(name: string, points: { Vector3 }, expectY: number?): boolean
	local from, phase = os.clock(), clock().phase
	local reached = follow(points)
	task.wait(0.15)
	local at = feet()
	local level = expectY == nil or math.abs(at.Y - expectY) < 2
	log(string.format("%s %-44s %5.1f s  %s->%s  at (%.0f, %.1f, %.0f)", if reached and level then "OK  " else "FAIL", name, os.clock() - from, phase, clock().phase, at.X, at.Y, at.Z))
	return reached and level
end

local function putAt(point: Vector3)
	place:FireServer(point + Vector3.new(0, 3.2, 0))
	waitFor(2, function()
		return (root().Position - point).Magnitude < 6
	end)
	task.wait(0.4)
end

local function untilPhase(phase: string, leftAtLeast: number)
	waitFor(200, function()
		local now = clock()
		return now ~= nil and now.phase == phase and now.remaining >= leftAtLeast
	end)
end

-- Ways ---------------------------------------------------------------------------------------------------------------

local function v(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end
local function ward(u: number, y: number, w: number): Vector3
	return Layout.WardFrame * Vector3.new(u, y, w)
end
local function reversed(points: { Vector3 }): { Vector3 }
	local result = {}
	for i = #points, 1, -1 do
		table.insert(result, points[i])
	end
	return result
end
local function join(...: { Vector3 }): { Vector3 }
	local result = {}
	for _, list in { ... } do
		for _, point in list do
			table.insert(result, point)
		end
	end
	return result
end

local STREET_WAY = { v(0.5, 0, -4), v(-40, 0, 0), v(-56, 0, -4), v(-78, 0, -7.5), v(-84, 0, -7.5) }
local COVERED_WAY = { v(4, 0, -3), v(8, 0, -12), v(8, 0, -21.5), v(4.6, 0, -24.6), v(3, 0, -28.8), v(-43, 0, -28.8), v(-45.5, 0, -33), v(-50.5, 0, -33), v(-52.4, 0, -28.6), v(-57, 0, -28), v(-72, 0, -26), v(-72, 0, -17), v(-80, 0, -16), v(-84, 0, -13) }
local SE, SW, NW, NE = { -103.5, -16 }, { -120.5, -16 }, { -120.5, -33 }, { -103.5, -33 }
local function stair(first: number, last: number): { Vector3 }
	local corners, result = { SE, SW, NW, NE }, {}
	for step = first, last do
		local corner = corners[step % 4 + 1]
		table.insert(result, v(corner[1], step * 7.5, corner[2]))
	end
	return result
end
local TO_TOWER = { v(-84, 0, -19), v(-98, 0, -19) }
local TOP_TO_DOCK = { v(-114, 90, -15.5), v(-115, 90, -24), v(-130, 90, -24) }
local DOCK_TO_BRIDGE = { v(-138, 90, -24), ward(4, 0, 0) }
local BRIDGE = { ward(32, 0, 0), ward(102, 0, 0), ward(121, 6, 0) }
local STREET = { ward(150, 6, 0), ward(200, 6, 0), ward(248, 6, 0), ward(258, 6, 0) }

local function roll(name: string, up: boolean, points: { Vector3 }, y: number?): boolean
	untilPhase(if up then "UP" else "DOWN", 5)
	return timed(name, points, y)
end

local function pickUp()
	putAt(P.DISPATCH)
	request:FireServer("ACCEPT", "UPPER")
	task.wait(0.8)
	local snapshot = Courier.getSnapshot()
	if snapshot and snapshot.contract then
		request:FireServer("PICK_UP", snapshot.contract.id)
	end
	waitFor(3, function()
		local now = Courier.getSnapshot()
		return now ~= nil and now.contract ~= nil and now.contract.status == "IN_TRANSIT"
	end)
	local now = Courier.getSnapshot()
	log(`contract in hand: {now and now.contract and now.contract.templateId} {now and now.contract and now.contract.status}`)
end

local function outDown()
	-- 1. Walking, gravity DOWN, with a box for Roof 7 on the back
	untilPhase("DOWN", 40)
	pickUp()
	local began = os.clock()
	timed("street -> garden walk", STREET_WAY, 0)
	timed("covered: garden walk -> dock, by the stair", join(TO_TOWER, stair(0, 12), TOP_TO_DOCK), 90)
	timed("dock -> bridge -> Ridge Street", join(DOCK_TO_BRIDGE, BRIDGE), 96)
	timed("Ridge Street -> Rooflight Station", STREET, 96)
	log(string.format("== Dispatch to the end of the ward on foot: %.1f s", os.clock() - began))

	-- 2. Back by The Drop, DOWN
	untilPhase("DOWN", 32)
	began = os.clock()
	timed("station -> dock", join(reversed(STREET), reversed(BRIDGE), reversed(DOCK_TO_BRIDGE), { P.DOCK_GATE }), 90)
	local top, fell = root().Position, os.clock()
	follow({ v(-116, 0, 6) }, 2)
	waitFor(5, function()
		return root().Position.Y < 5
	end)
	log(string.format("fell %.0f studs in %.2f s", top.Y - root().Position.Y, os.clock() - fell))
	timed("net -> garden walk -> Dispatch", join({ v(-90, 0, 6), v(-84, 0, 4), v(-84, 0, -7.5) }, reversed(STREET_WAY)), 0)
	log(string.format("== end of the ward to Dispatch by The Drop: %.1f s", os.clock() - began))
end

local function outUp()
	-- UP: out by The Drop, under roofs before and after it
	untilPhase("DOWN", 5)
	pickUp()
	untilPhase("UP", 40)
	local began = os.clock()
	timed("covered, UP: Dispatch -> garden walk", COVERED_WAY, 0)
	timed("garden walk -> the gate of The Drop", { v(-84, 0, -7.5), v(-84, 0, 6) }, 0)
	local from, rose = root().Position, os.clock()
	follow({ v(-128, 0, 6) }, 1.5)
	waitFor(6, function()
		return root():GetAttribute("GT_State") == "GROUNDED"
	end)
	log(string.format("rose %.0f studs and stood on the dock after %.2f s, %s", root().Position.Y - from.Y, os.clock() - rose, tostring(root():GetAttribute("GT_State"))))
	timed("dock -> bridge -> Ridge Street, UP", join(DOCK_TO_BRIDGE, BRIDGE), 96)
	-- the street itself is open: the arcade is the way in UP
	timed("arcade -> Rooflight Station, UP", { ward(125, 6, 9.5), ward(244, 6, 9.5), ward(256, 6, 2) }, 96)
	log(string.format("== Dispatch to the end of the ward in UP: %.1f s", os.clock() - began))

	-- 4. UP, all the way back under roofs, to Roof 7 through the gallery, and the delivery there
	untilPhase("UP", 15)
	began = os.clock()
	timed("station -> dock, UP", join({ ward(244, 6, 9.5), ward(125, 6, 9.5) }, reversed(BRIDGE), reversed(DOCK_TO_BRIDGE)), 90)
	timed("dock -> down the stair to level 60", join(reversed(TOP_TO_DOCK), reversed(stair(8, 12))), 60)
	timed("gallery -> lookout -> Roof 7", { v(-98, 60, -16), v(-82, 60, -16), v(-66, 60, -16), v(-50, 60, -16) }, 60)
	log(string.format("== end of the ward to the edge of Roof 7 under roofs, UP: %.1f s", os.clock() - began))
	follow({ v(-46, 60, -16.2), v(-30, 60, -18.5), v(-20, 60, -18.5), v(-20, 60, -8), v(-3, 60, 3), v(-1, 60, 5.5) })
	local now = Courier.getSnapshot()
	log(`the box after the whole trip: {now and now.contract and now.contract.templateId} {now and now.contract and now.contract.status}`)
	if now and now.contract then
		request:FireServer("DELIVER", now.contract.id)
		task.wait(1)
	end
	log(string.format("delivered on Roof 7: %d Credits, at (%.0f, %.0f, %.0f)", Courier.getSnapshot().credits, root().Position.X, root().Position.Y, root().Position.Z))
end

local function wardTour()
	for _, up in { clock().phase == "UP" } do
		local tag = if up then "UP" else "DOWN"
		untilPhase(if up then "UP" else "DOWN", 45)
		putAt(P.BRIDGE_START)
		timed(`Halyard's counter, {tag}`, { ward(32, 0, 0), ward(32, 0, 17) }, 90)
		putAt(ward(125, 6, 9.5))
		timed(`No. 3, Cooper's Cut, {tag}`, { ward(164, 6, 9.5), ward(164, 6, 37), ward(152, 6, 37), ward(152, 6, 45) }, 96)
		timed(`Cooper's Cut -> stair -> raised walk, {tag}`, { ward(152, 6, 37), ward(244, 6, 37), ward(243, 6, 31), ward(236, 6, 31), ward(189, 32, 31), ward(189, 32, 0) }, 122)
		timed(`raised walk -> Laundry Court -> Net Loft, {tag}`, { ward(189, 32, -31), ward(236, 6, -31), ward(243, 6, -31), ward(244, 6, -37), ward(164, 6, -37), ward(164, 6, -47) }, 96)
		if up then
			putAt(ward(189, 6, 0))
			timed("skylight: street -> raised walk, UP", { ward(181, 6, 0), ward(189, 32, 0) })
			waitFor(3, function()
				return root():GetAttribute("GT_State") == "GROUNDED"
			end)
			log(string.format("  stands at height %.1f of the ward (the walk is 32)", feet().Y - 90))
		else
			putAt(P.WALK)
			timed("skylight: raised walk -> street, DOWN", { ward(181, 32, 0) })
			waitFor(3, function()
				return root():GetAttribute("GT_State") == "GROUNDED"
			end)
			log(string.format("  stands at height %.1f of the ward (the street is 6)", feet().Y - 90))
		end
	end
end

-- Puts the avatar somewhere, pushes the stick one way and follows it until it rests. Nobody may get past a net: below
-- `low`, above `high`, or in the hands of the recovery.
local escaped, who = 0, ""
local function push(name: string, start: Vector3, direction: Vector3, low: number, high: number, patience: number?)
	putAt(start)
	local out = false
	local deadline, resting = os.clock() + (patience or 8), 0
	while os.clock() < deadline and resting < 0.5 and not out do
		-- Standing on its feet, the avatar has arrived: pushing on would only walk it away.
		if root():GetAttribute("GT_State") == "GROUNDED" then
			stop()
		else
			steer(root().Position + direction * 50, 0.1)
		end
		local passed = task.wait()
		local y = root().Position.Y
		out = y < low or y > high or root():GetAttribute("GT_State") == "RECOVERING"
		resting = if root().AssemblyLinearVelocity.Magnitude < 1 then resting + passed else 0
	end
	stop()
	local at = feet()
	if out then
		escaped += 1
		who ..= ` {name};`
	end
	log(string.format("%s %-34s rests at (%.0f, %.1f, %.0f) %s, now %s", if out then "OUT " else "OK  ", name, at.X, at.Y, at.Z, tostring(root():GetAttribute("GT_State")), clock().phase))
end

local DROP_LOW, DROP_HIGH = -3, 106
local GATE, EDGE = v(-93, 0, 6), v(-121, 88, 6)
local WAYS: { [string]: Vector3 } = { W = v(-1, 0, 0), E = v(1, 0, 0), N = v(0, 0, -1), S = v(0, 0, 1), NW = v(-1, 0, -1).Unit, SW = v(-1, 0, 1).Unit, NE = v(1, 0, -1).Unit, SE = v(1, 0, 1).Unit }

local function verdict(what: string)
	log(`== {what}: {if escaped == 0 then "nobody escaped" else `{escaped} escaped:{who}`}`)
	escaped, who = 0, ""
end

local function safety()
	untilPhase("DOWN", 30)
	for name, direction in WAYS do
		push(`DOWN from the dock, stick {name}`, EDGE, direction, DROP_LOW, DROP_HIGH)
	end
	untilPhase("UP", 40)
	for name, direction in WAYS do
		push(`UP from the gate, stick {name}`, GATE, direction, DROP_LOW, DROP_HIGH)
	end
	verdict("The Drop, 16 ways")
end

local function turning()
	local function at(phase: string, left: number)
		waitFor(200, function()
			local now = clock()
			return now.phase == phase and now.remaining <= left and now.remaining > left - 0.3
		end)
	end
	for _, name in { "W", "E", "S" } do
		at("UP", 2.2) -- it takes 0.4 s to be put in place: half of the climb is left
		push(`UP, turning in mid-flight, {name}`, GATE, WAYS[name], DROP_LOW, DROP_HIGH)
		at("DOWN", 1.3)
		push(`DOWN, turning in mid-fall, {name}`, EDGE, WAYS[name], DROP_LOW, DROP_HIGH)
	end
	verdict("The Drop, gravity turning in the air")
end

local function leaks()
	untilPhase("UP", 60)
	local places = {
		{ "dock", v(-128, 91, 6) },
		{ "north balcony", ward(60, 0, 8) },
		{ "south balcony", ward(40, 0, -8) },
		{ "Ridge Street east", ward(140, 6, 0) },
		{ "skylight", ward(180, 6, 0) },
		{ "Ridge Street west", ward(230, 6, 0) },
		{ "Cooper's Cut", ward(200, 6, 50) },
		{ "Laundry Court", ward(200, 6, -48) },
		{ "station north", ward(258, 6, 22) },
		{ "station south", ward(258, 6, -22) },
	}
	for _, place in places do
		for _, name in { "N", "S", "E", "W" } do
			push(`UP, {place[1]}, {name}`, place[2] :: Vector3, WAYS[name], 86, 141, 5)
		end
	end
	verdict("the ward in UP, 40 pushes")
end

local RUNS: { [string]: () -> () } = { OUT_DOWN = outDown, OUT_UP = outUp, WARD = wardTour, SAFETY = safety, LEAKS = leaks, TURN = turning }

local function run()
	local what = RUNS[tostring(player:GetAttribute("RooflineRun"))]
	if what == nil then
		return
	end
	table.clear(lines)
	player:SetAttribute("RooflineDone", nil)
	player.CameraMaxZoomDistance = 40
	local ok, problem = pcall(what)
	if not ok then
		log(`ERROR {problem}`)
	end
	stop()
	player:SetAttribute("RooflineDone", true)
end
player:GetAttributeChangedSignal("RooflineRun"):Connect(run)
run()
