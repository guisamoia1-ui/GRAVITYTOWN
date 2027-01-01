--!strict
-- GT-M03-S02 SkyLine suite, server half: two players ride together, take both ways of the fork, let go, take a ring, are
-- stopped by something in the way, fall out of the game on the cable, and try what is not allowed.
--   StudioTestService:ExecuteMultiplayerTestAsync(2, { suite = "LINES" })
-- Everything is pressed with the real actions of the game on the client; only where somebody stands is set here, and every
-- answer is read from the server's own avatars. About a minute.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local StudioTestService = game:GetService("StudioTestService")
local okArgs, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not okArgs or type(args) ~= "table" or args.suite ~= "LINES" then
	return
end

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local town = ServerScriptService:WaitForChild("GravityTownServer")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local SkyLine = require(GravityLab:WaitForChild("SkyLine"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local AscensionRules = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("AscensionRules"))
local CourierService = require(town:WaitForChild("CourierService"))
local LineWatch = require(town:WaitForChild("LineWatch"))

local config = GravityConfig.Line
local HIP = Vector3.new(0, 3, 0)
local HANG = Vector3.new(0, config.Hang, 0)

local checks: { { id: string, name: string, pass: boolean, detail: string } } = {}
local problems: { string } = {}
local measures: { [string]: any } = {}
local function check(id: string, name: string, pass: any, detail: any?)
	table.insert(checks, { id = id, name = name, pass = pass and true or false, detail = tostring(detail or "") })
end
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(problems, `server: {message}`)
	end
end)

local folder = Instance.new("Folder")
folder.Name = "LinesTest"
local report = Instance.new("RemoteEvent")
report.Name = "Report"
report.Parent = folder
local ask = Instance.new("RemoteFunction")
ask.Name = "Do"
ask.Parent = folder
local ready: { [Player]: boolean } = {}
report.OnServerEvent:Connect(function(player, kind, what)
	if kind == "ready" then
		ready[player] = true
	elseif kind == "problem" then
		table.insert(problems, `client: {what}`)
	end
end)
folder.Parent = ReplicatedStorage

local function waitUntil(seconds: number, isSo: () -> any): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if isSo() then
			return true
		end
		task.wait(0.05)
	end
	return false
end
local function root(player: Player): BasePart
	return ((player.Character :: Model):WaitForChild("HumanoidRootPart", 10) :: any) :: BasePart
end
local function state(player: Player): string
	local character = player.Character
	local part = character and character:FindFirstChild("HumanoidRootPart")
	return if part then tostring(part:GetAttribute("GT_State")) else ""
end
local function place(player: Player, at: Vector3)
	(player.Character :: Model):PivotTo(CFrame.new(at))
	root(player).AssemblyLinearVelocity = Vector3.zero
end
local function press(player: Player, action: string)
	ask:InvokeClient(player, "PRESS", action)
end
local function ground(at: Vector3): Vector3
	local hit = workspace:Raycast(at, Vector3.new(0, -60, 0))
	return (if hit then hit.Position else at) + HIP
end

task.spawn(function()
	if not waitUntil(60, function()
		return #Players:GetPlayers() >= 2 and ready[Players:GetPlayers()[1]] and ready[Players:GetPlayers()[2]]
	end) then
		StudioTestService:EndTest({ checks = checks, problems = { "the two clients never came" }, measures = measures })
		return
	end
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	local net = WorldRegistry.getLines() :: SkyLine.Net
	local high, institute, bond = net.nodes.HIGH, net.nodes.INSTITUTE, net.nodes.BOND
	task.wait(3)

	-- How far the server's own avatars ever are from the cable they ride on, and how fast they go.
	local worst, fastest, rode = 0, 0, { [a] = 0, [b] = 0 }
	RunService.PostSimulation:Connect(function()
		for _, player in { a, b } do
			if player.Parent and state(player) == "GLIDING" then
				local part = root(player)
				local hold = part:GetAttribute("GT_HoldPoint") :: Vector3
				local line = net.byId[tostring(part:GetAttribute("GT_AnchorId"))]
				if line and math.abs(hold.Y) > 2 then
					local at = SkyLine.place(line, hold.X, hold.Z, config) - HANG
					worst = math.max(worst, (at - part.Position).Magnitude)
					fastest = math.max(fastest, part.AssemblyLinearVelocity.Magnitude)
					rode[player] += 1
				end
			end
		end
	end)

	-- Together over the chasm, each to another place.
	place(a, high.stand + HIP + Vector3.new(1.5, 0, 0))
	place(b, high.stand + HIP - Vector3.new(1.5, 0, 0))
	task.wait(1)
	check("L01", "nobody rides without pressing", state(a) ~= "GLIDING" and state(b) ~= "GLIDING")
	press(a, "AnchorAction")
	check("L02", "one press on the platform begins a ride", waitUntil(1, function()
		return state(a) == "GLIDING"
	end), state(a))
	press(b, "AnchorAction")
	check("L03", "and another one right behind it is not in its way", waitUntil(1, function()
		return state(b) == "GLIDING"
	end) and state(a) == "GLIDING", `{state(a)} {state(b)} {root(b):GetAttribute("GT_RejectReason")}`)
	ask:InvokeClient(b, "STEER", 1)
	local began = os.clock()
	check("L04", "without a hand on the stick it goes to the Institute", waitUntil(20, function()
		return SkyLine.dockAt(net, root(a).Position, config) == institute and state(a) ~= "GLIDING"
	end), root(a).Position)
	measures.institute = math.round((os.clock() - began) * 10) / 10
	check("L05", "and to the right to the Bonded Stores", waitUntil(12, function()
		return SkyLine.dockAt(net, root(b).Position, config) == bond and state(b) ~= "GLIDING"
	end), root(b).Position)
	ask:InvokeClient(b, "STEER", 0)
	check("L06", "on the server the body never leaves the cable", worst < 2, string.format("%.2f studs", worst))
	check("L07", "and is never quicker than the line", fastest <= config.Fast + 3, string.format("%.1f studs/s", fastest))
	measures.worst = math.round(worst * 100) / 100
	measures.fastest = math.round(fastest * 10) / 10
	task.wait(1)
	check("L08", "whoever arrives stands on the platform", state(a) == "GROUNDED" and state(b) == "GROUNDED", `{state(a)} {state(b)}`)

	local finished = 0
	task.spawn(function() -- what follows is done by one while the other meets a wall
		-- Brake, stand, go back.
		press(a, "AnchorAction")
		task.wait(2.4)
		ask:InvokeClient(a, "STEER", "BACK")
		check("L09", "back brakes and then takes the rider home", waitUntil(14, function()
			return state(a) ~= "GLIDING" and SkyLine.dockAt(net, root(a).Position, config) == institute
		end), `{state(a)} {root(a).Position}`)
		ask:InvokeClient(a, "STEER", 0)

		-- Let go in the air: no more speed than a dash leaves, and the dash is there.
		task.wait(1)
		press(a, "AnchorAction")
		task.wait(1.9)
		press(a, "JumpAction")
		local loose = waitUntil(0.6, function()
			return state(a) == "FREE"
		end)
		local flat = root(a).AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		check("L10", "the jump lets go", loose, state(a))
		check("L11", "with the speed that a dash leaves and no more", flat.Magnitude <= config.KeepSpeed + 2, string.format("%.1f studs/s", flat.Magnitude))
		task.wait(1.5)

		-- What is not allowed.
		place(a, ground(high.stand + high.way * 16 + Vector3.new(0, 8, 0)))
		task.wait(0.6)
		press(a, "AnchorAction")
		task.wait(0.5)
		check("L12", "beside the tower there is no ride", state(a) ~= "GLIDING", state(a))
		local stores: SkyLine.Ring? = nil
		for _, ring in net.rings do
			stores = if ring.line.id == "STORES" then ring else stores
		end
		local under = ground((stores :: SkyLine.Ring).hold + Vector3.new(6, 0, 7))
		place(a, under)
		task.wait(0.5)
		ask:InvokeClient(a, "LOOK", (stores :: SkyLine.Ring).eye)
		press(a, "HookAction")
		task.wait(0.6)
		check("L13", "a ring is nothing for somebody without the hook", not a:GetAttribute("CanHook") and state(a) ~= "HOOKED" and state(a) ~= "GLIDING", `{state(a)} {root(a):GetAttribute("GT_RejectReason")}`)
		local flags = (CourierService.accountOf(a) :: any).flags
		flags[AscensionRules.KEY], flags[AscensionRules.DASH], flags[AscensionRules.HOOK] = 5, 1, 1
		waitUntil(5, function()
			return a:GetAttribute("CanHook")
		end)
		task.wait(1)
		ask:InvokeClient(a, "LOOK", (stores :: SkyLine.Ring).eye)
		press(a, "HookAction")
		check("L14", "with it the hook takes the ring and the trolley takes over", waitUntil(2, function()
			return state(a) == "GLIDING"
		end), `{state(a)} {root(a):GetAttribute("GT_RejectReason")}`)
		press(a, "JumpAction")
		task.wait(0.5)
		place(a, ground((stores :: SkyLine.Ring).hold + Vector3.new(0, 0, 44)))
		task.wait(0.4)
		ask:InvokeClient(a, "LOOK", (stores :: SkyLine.Ring).eye)
		press(a, "HookAction")
		task.wait(0.8)
		check("L15", "but not from farther than the cable of the hook is long", state(a) ~= "HOOKED" and state(a) ~= "GLIDING", state(a))

		finished += 1
	end)

	-- Something in the way.
	local chasm = net.byId.CHASM
	local wall = Instance.new("Part")
	wall.Name, wall.Anchored, wall.Size = "TestWall", true, Vector3.new(3, 14, 14)
	wall.CFrame = CFrame.new(SkyLine.sample(chasm, 70) - HANG)
	wall.Parent = workspace
	place(b, high.stand + HIP)
	task.wait(0.5)
	press(b, "AnchorAction")
	check("L16", "whoever meets a wall lets go of the line", waitUntil(6, function()
		return state(b) ~= "GLIDING" and root(b):GetAttribute("GT_RejectReason") == "LINE_BLOCKED"
	end), `{state(b)} {root(b):GetAttribute("GT_RejectReason")}`)
	check("L17", "the server sees the wall and closes the line", LineWatch.look(chasm) ~= nil and waitUntil(16, function()
		return WorldRegistry.isLineClosed("CHASM")
	end))
	place(b, high.stand + HIP)
	task.wait(0.6)
	press(b, "AnchorAction")
	task.wait(0.4)
	check("L18", "and says so at the dock", state(b) ~= "GLIDING" and root(b):GetAttribute("GT_RejectReason") == "LINE_CLOSED", root(b):GetAttribute("GT_RejectReason"))
	wall:Destroy()
	check("L19", "it opens again by itself", waitUntil(10, function()
		return not WorldRegistry.isLineClosed("CHASM")
	end))

	-- The end of a rider in the middle of a ride.
	press(b, "AnchorAction")
	task.wait(1.6)
	local was = state(b);
	((b.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	local old = b.Character
	check("L20", "a new avatar does not hang on the old line", was == "GLIDING" and waitUntil(12, function()
		return b.Character ~= old and b.Character ~= nil and (b.Character :: Model):FindFirstChild("HumanoidRootPart") and state(b) ~= "GLIDING" and state(b) ~= ""
	end), `{was} -> {state(b)}`)
	task.wait(1)
	place(b, high.stand + HIP)
	task.wait(0.8)
	press(b, "AnchorAction")
	task.wait(1.2)
	local riding = state(b) == "GLIDING"
	waitUntil(40, function()
		return finished == 1
	end)
	report:FireClient(b, "LEAVE")
	check("L21", "somebody who leaves on the cable leaves nothing behind", riding and waitUntil(10, function()
		return b.Parent == nil
	end) and state(a) ~= "")
	measures.steps = rode[a] + rode[b]
	task.wait(1)
	StudioTestService:EndTest({ checks = checks, problems = problems, measures = measures })
end)
