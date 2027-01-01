--!strict
-- GT-M03-S02: the SkyLines, as pure rules (SkyLine) and as what the build wrote down for this island (SkyLines).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local SkyLine = require(GravityLab:WaitForChild("SkyLine"))
local data = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("SkyLines"))

return function(t: any)
	local test, expect = t.test, t.expect
	local config = GravityConfig.Line
	local net = SkyLine.new(data, config)
	local STEP = 1 / 60
	local function open(): boolean
		return false
	end
	local function flatWay(ride: SkyLine.Ride): Vector3
		local _, way = SkyLine.place(ride.line, ride.s, ride.code, config)
		return (way * Vector3.new(1, 0, 1)).Unit * (if ride.v < 0 then -1 else 1)
	end
	-- Rides until it arrives: `push` is what the player does, by the ride and the time. Returns the dock, the seconds, the
	-- greatest speed and the widest jump between two steps.
	local function go(ride: SkyLine.Ride, push: (SkyLine.Ride, number) -> Vector3, closed: ((string) -> boolean)?, most: number?): (SkyLine.Node?, number, number, number)
		local now, fastest, widest = 0, 0, 0
		local last = SkyLine.place(ride.line, ride.s, ride.code, config)
		while now < (most or 60) do
			now += STEP
			local arrived = SkyLine.advance(ride, push(ride, now), 1, closed or open, now, STEP, config)
			local at = SkyLine.place(ride.line, ride.s, ride.code, config)
			fastest, widest = math.max(fastest, math.abs(ride.v)), math.max(widest, (at - last).Magnitude)
			last = at
			if arrived then
				return arrived, now, fastest, widest
			end
		end
		return nil, now, fastest, widest
	end
	local function idle(): Vector3
		return Vector3.zero
	end
	local function to(side: number): (SkyLine.Ride, number) -> Vector3
		return function(ride)
			return flatWay(ride):Cross(Vector3.yAxis) * side
		end
	end

	test("every line of the island hangs between two nodes and every dock has one line or two", function()
		expect.equal(#net.docks, 8)
		for _, line in net.lines do
			expect.truthy((line.points[1] - line.from.at).Magnitude < 0.01 and (line.points[#line.points] - line.to.at).Magnitude < 0.01)
			for index = 2, #line.points do
				expect.truthy((line.points[index] - line.points[index - 1]).Magnitude < 6)
			end
		end
		for _, dock in net.docks do
			expect.truthy(#dock.lines == 1 or #dock.lines == 2)
		end
	end)

	test("where two lines leave, the one in sight is taken, and both ways lead on", function()
		local twice = 0
		for _, dock in net.docks do
			if #dock.lines == 2 then
				twice += 1
				for _, line in dock.lines do
					local sight = SkyLine.outwards(line, dock)
					expect.truthy(math.abs(sight.Magnitude - 1) < 0.01)
					expect.equal(SkyLine.lineOf(dock, sight), line)
					expect.equal(SkyLine.lineOf(dock, (sight + Vector3.new(0, -0.6, 0)).Unit), line)
					local reached = SkyLine.reaches(line, dock)
					expect.equal(#reached, 1)
					expect.equal((go(SkyLine.board(dock, 0, config, sight), idle)), reached[1])
				end
			end
		end
		expect.equal(twice, 3)
	end)

	test("the lines of S06.1 climb from the Archive over the roofs and the north to the port, and back", function()
		local way = { "ARCH", "ROOF", "REFUGE", "TOWER", "PORT" }
		for index = 1, #way - 1 do
			local from, onwards = net.nodes[way[index]], net.nodes[way[index + 1]]
			local look = (onwards.at - from.at).Unit
			expect.equal((go(SkyLine.board(from, 0, config, look), idle)), onwards)
			expect.equal((go(SkyLine.board(onwards, 0, config, -look), idle)), from)
		end
		expect.truthy(net.nodes.ROOF.at.Y - net.nodes.ARCH.at.Y > 150)
	end)

	test("a dock knows who stands on its platform and nobody else", function()
		local dock = net.nodes.HIGH
		expect.equal(SkyLine.dockAt(net, dock.stand + Vector3.new(0, 3, 0), config), dock)
		expect.equal(SkyLine.dockAt(net, dock.stand + Vector3.new(0, -3, 0), config), nil)
		expect.equal(SkyLine.dockAt(net, dock.stand + Vector3.new(14, 3, 0), config), nil)
	end)

	test("without a hand on the stick a ride goes straight on and arrives", function()
		local arrived, seconds, fastest, widest = go(SkyLine.board(net.nodes.HIGH, 0, config), idle)
		expect.equal(arrived, net.nodes.INSTITUTE)
		expect.truthy(seconds > 6 and seconds < 16)
		expect.truthy(fastest <= config.Cruise + 0.01)
		expect.truthy(widest < config.Cruise * STEP * 1.25)
	end)

	test("to the right at the fork it goes to the Bonded Stores, and back by the left", function()
		expect.equal((go(SkyLine.board(net.nodes.HIGH, 0, config), to(1))), net.nodes.BOND)
		expect.equal((go(SkyLine.board(net.nodes.INSTITUTE, 0, config), to(-1))), net.nodes.BOND)
		expect.equal((go(SkyLine.board(net.nodes.INSTITUTE, 0, config), idle)), net.nodes.HIGH)
		expect.equal((go(SkyLine.board(net.nodes.BOND, 0, config), to(-1))), net.nodes.HIGH)
		expect.equal((go(SkyLine.board(net.nodes.BOND, 0, config), to(1))), net.nodes.INSTITUTE)
	end)

	test("no fork makes a rider jump, whichever way it is taken", function()
		for _, dock in net.docks do
			for _, side in { -1, 0, 1 } do
				local arrived, _, fastest, widest = go(SkyLine.board(dock, 0, config), function(ride, now)
					return flatWay(ride) * 0.8 + to(side)(ride, now) * 0.6
				end)
				expect.truthy(arrived ~= nil and arrived ~= dock)
				expect.truthy(fastest <= config.Fast + 0.01)
				expect.truthy(widest < config.Fast * STEP * 1.25)
			end
		end
	end)

	test("forwards is quicker, and never quicker than the most", function()
		local _, calm = go(SkyLine.board(net.nodes.HIGH, 0, config), idle)
		local _, quick, fastest = go(SkyLine.board(net.nodes.HIGH, 0, config), flatWay)
		expect.truthy(quick < calm)
		expect.truthy(fastest > config.Cruise and fastest <= config.Fast + 0.01)
	end)

	test("a stick that points more to a side than back turns off and does not brake", function()
		local slowest = math.huge
		local arrived = go(SkyLine.board(net.nodes.HIGH, 0, config), function(ride, at)
			if at < 2.5 then
				return Vector3.zero
			end
			slowest = if ride.line.id == "CHASM" then math.min(slowest, math.abs(ride.v)) else slowest
			return (flatWay(ride):Cross(Vector3.yAxis) * 0.85 - flatWay(ride) * 0.5).Unit
		end)
		expect.equal(arrived, net.nodes.BOND)
		expect.truthy(slowest > config.TurnSpeed * 0.9)
	end)
	test("back brakes, stands for a breath, and only then goes back", function()
		local ride = SkyLine.board(net.nodes.HIGH, 0, config)
		local stood, turned = 0, false
		local away = flatWay(ride)
		local arrived = go(ride, function(now: SkyLine.Ride, at: number)
			if at < 3 then
				return Vector3.zero
			end
			if math.abs(now.v) < 0.5 then
				stood += STEP
			end
			turned = turned or now.v < -1
			return -away
		end)
		expect.truthy(turned)
		expect.truthy(stood >= config.PauseSeconds)
		expect.equal(arrived, net.nodes.HIGH)
	end)

	test("a closed line is no way: the fork shows one way less, and with none left it turns round", function()
		local function shut(id: string): boolean
			return id == "STAR"
		end
		expect.equal((go(SkyLine.board(net.nodes.HIGH, 0, config), idle, shut)), net.nodes.BOND)
		local function all(id: string): boolean
			return id ~= "CHASM"
		end
		expect.equal((go(SkyLine.board(net.nodes.HIGH, 0, config), idle, all)), net.nodes.HIGH)
	end)

	test("the sign names what is taken", function()
		local ride: SkyLine.Ride = { line = net.byId.CHASM, s = net.byId.CHASM.length - 40, v = 30, code = 0, wait = 0 }
		local exits, set = SkyLine.fork(ride, open, config)
		expect.equal(#(exits :: any), 2)
		expect.equal((set :: any).node, net.nodes.INSTITUTE)
		expect.equal((exits :: any)[2].node, net.nodes.BOND)
		ride.code = 1
		local _, other = SkyLine.fork(ride, open, config)
		expect.equal((other :: any).node, net.nodes.BOND)
		ride.s = 20
		expect.equal((SkyLine.fork(ride, open, config)), nil)
	end)

	test("a ring takes over the speed along the cable and nothing more", function()
		for _, ring in net.rings do
			local at, way = SkyLine.sample(ring.line, ring.s)
			expect.truthy((at - ring.hold - Vector3.new(0, config.Hang, 0)).Magnitude < 0.01)
			expect.truthy(math.abs(SkyLine.nearest(ring.line, at) - ring.s) < 0.5)
			local slow = SkyLine.catch(ring.line, ring.s, Vector3.zero, way, 0, config)
			expect.equal(slow.v, config.CatchSpeed)
			local wild = SkyLine.catch(ring.line, ring.s, way * 500, way, 0, config)
			expect.equal(wild.v, config.Fast)
			expect.truthy(SkyLine.catch(ring.line, ring.s, Vector3.zero, -way, 0, config).v < 0)
		end
	end)

	test("letting go keeps no more than a dash leaves", function()
		local kept = SkyLine.keep(Vector3.new(54, 40, 54), config)
		expect.truthy((kept * Vector3.new(1, 0, 1)).Magnitude <= config.KeepSpeed + 0.01)
		expect.equal(kept.Y, config.KeepRise)
		expect.equal(SkyLine.keep(Vector3.new(0, -90, 0), config).Y, -config.KeepFall)
	end)
end
