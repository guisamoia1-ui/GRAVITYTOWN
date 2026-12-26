--!strict
-- The life of a profile around a player: join, work, trouble, leave, shutdown. Runs a second copy of the server's modules
-- with its own store, so the game that is running is not touched.

return function(t: any)
	local ServerStorage = game:GetService("ServerStorage")
	local test, expect = t.test, t.expect

	-- A separate server: its own services on the given backend.
	local function newServer(backend: any?): any
		local copy = game.ServerScriptService.GravityTownServer:Clone()
		copy.Name = "GT005UnitServer"
		copy.Parent = ServerStorage
		local config = require(copy.Profile.ProfileConfig) :: any
		config.MinSaveGapSeconds, config.RetryBaseSeconds, config.LockedRetrySeconds = 0.1, 0.02, 0.1
		config.RetryCapSeconds = 0.05
		local service = require(copy.Profile.ProfileService) :: any
		service.start(backend or (require(copy.Profile.MemoryBackend) :: any).new(0.02), {
			now = os.time,
			wait = function(seconds: number)
				task.wait(math.min(seconds, 0.1))
			end,
			random = math.random,
		})
		copy.Parent = nil
		return { service = service, backend = service.getStore().backend, store = service.getStore() }
	end
	local function newPlayer(id: number): any
		return { UserId = id, Name = `Unit{id}` }
	end
	local function waitFor(seconds: number, ready: () -> any): boolean
		local deadline = os.clock() + seconds
		while os.clock() < deadline do
			if ready() then
				return true
			end
			task.wait()
		end
		return false
	end
	local function join(server: any, player: any): any
		local log = {}
		server.service.open(player, function()
			table.insert(log, server.service.getState(player).status)
		end)
		return log
	end
	local function ready(server: any, player: any)
		expect.truthy(waitFor(3, function()
			return server.service.getState(player).status == "READY"
		end))
	end

	test("P01 join, earn, leave, come back", function()
		local server, player = newServer(), newPlayer(11)
		join(server, player)
		expect.equal(server.service.getAccount(player), nil) -- nothing to earn with before the profile is here
		expect.equal(server.service.getState(player).status, "LOADING")
		ready(server, player)
		server.service.getAccount(player).credits = 250
		server.service.changed(player)
		expect.equal(server.service.getState(player).saved, false)
		expect.truthy(waitFor(2, function()
			return server.service.getState(player).saved
		end))
		expect.equal(server.backend:read("User_11").data.credits, 250)
		server.service.getAccount(player).credits = 300
		server.service.changed(player)
		server.service.close(player) -- at once, before the next save would have come
		expect.equal(server.backend:read("User_11").data.credits, 300)
		expect.equal(server.backend:read("User_11").session, nil)
		join(server, player)
		ready(server, player)
		expect.equal(server.service.getAccount(player).credits, 300)
		server.service.close(player)
	end)

	test("P02 out of reach: the visit is a guest's, clearly marked, and nothing is written", function()
		local server, player = newServer(), newPlayer(12)
		server.backend:write("User_12", { schema = 1, revision = 1, savedAt = 0, data = "damaged" })
		local stored = server.backend.values.User_12
		join(server, player)
		expect.truthy(waitFor(2, function()
			return server.service.getState(player).status == "GUEST"
		end))
		server.service.getAccount(player).credits = 999
		server.service.changed(player)
		task.wait(0.4)
		expect.equal(server.service.getState(player).saved, false)
		server.service.close(player)
		expect.equal(server.backend.values.User_12, stored)
	end)

	test("P02 a save that keeps failing is announced, tried again and arrives once", function()
		local server, player = newServer(), newPlayer(13)
		local log = join(server, player)
		ready(server, player)
		server.backend.faults = { "BEFORE", "BEFORE", "BEFORE", "BEFORE", "BEFORE", "BEFORE" }
		server.service.getAccount(player).credits = 70
		server.service.changed(player)
		expect.truthy(waitFor(3, function()
			return table.find(log, "RETRYING") ~= nil
		end))
		expect.equal(server.service.getState(player).saved, false)
		expect.truthy(waitFor(3, function()
			return server.service.getState(player).saved
		end))
		expect.equal(server.service.getState(player).status, "READY")
		expect.equal(server.backend:read("User_13").data.credits, 70)
		server.service.close(player)
	end)

	test("leaving while saves fail still ends with everything stored", function()
		local server, player = newServer(), newPlayer(14)
		join(server, player)
		ready(server, player)
		server.service.getAccount(player).credits = 41
		server.service.changed(player)
		server.backend.faults = { "BEFORE", "AFTER", "BEFORE", "BEFORE", "BEFORE", "BEFORE", "BEFORE" }
		server.service.close(player)
		expect.equal(server.backend:read("User_14").data.credits, 41)
		expect.equal(server.backend:read("User_14").session, nil)
	end)

	test("leaving before the profile arrived leaves no lock behind", function()
		local server, player = newServer(), newPlayer(15)
		join(server, player)
		server.service.close(player)
		expect.truthy(waitFor(2, function()
			local raw = server.backend:read("User_15")
			return next(server.store.busy) == nil and (raw == nil or raw.session == nil)
		end))
	end)

	test("two servers: the second shows that it waits and opens when the first has closed", function()
		local first = newServer()
		local second = newServer(first.backend)
		first.store.serverId, second.store.serverId = "A", "B"
		local player = newPlayer(16)
		join(first, player)
		ready(first, player)
		join(second, player)
		expect.truthy(waitFor(2, function()
			return second.service.getState(player).status == "WAITING"
		end))
		expect.equal(second.service.getAccount(player), nil)
		first.service.getAccount(player).credits = 88
		first.service.changed(player)
		first.service.close(player)
		ready(second, player)
		expect.equal(second.service.getAccount(player).credits, 88)
		second.service.close(player)
	end)

	test("two servers: whoever lost the profile stops, says so and never writes again", function()
		local server, player = newServer(), newPlayer(17)
		join(server, player)
		ready(server, player)
		local taken = server.backend:read("User_17")
		taken.session = { id = "other", server = "OTHER", at = os.time() }
		taken.data.credits = 500
		server.backend:write("User_17", taken)
		local stored = server.backend.values.User_17
		server.service.getAccount(player).credits = 1
		server.service.changed(player)
		expect.truthy(waitFor(2, function()
			return server.service.getState(player).status == "LOST"
		end))
		server.service.changed(player)
		task.wait(0.3)
		server.service.close(player)
		expect.equal(server.backend.values.User_17, stored)
	end)

	test("a server that shuts down saves everybody at the same time", function()
		local server = newServer()
		local players = {}
		for index = 1, 8 do
			players[index] = newPlayer(100 + index)
			join(server, players[index])
		end
		for _, player in players do
			ready(server, player)
			server.service.getAccount(player).credits = player.UserId
			server.service.changed(player)
		end
		server.backend.latency = 0.3
		local began, left = os.clock(), #players
		for _, player in players do
			task.spawn(function()
				server.service.close(player)
				left -= 1
			end)
		end
		expect.truthy(waitFor(5, function()
			return left == 0
		end))
		expect.truthy(os.clock() - began < 2) -- eight in a row would take longer
		for _, player in players do
			local raw = server.backend:read(`User_{player.UserId}`)
			expect.equal(raw.data.credits, player.UserId)
			expect.equal(raw.session, nil)
		end
	end)

	test("Studio saves in memory only, in a namespace of its own", function()
		local copy = game.ServerScriptService.GravityTownServer:Clone()
		copy.Parent = ServerStorage
		local service = require(copy.Profile.ProfileService) :: any
		service.start() -- as the game does
		copy.Parent = nil
		expect.equal(service.getStore().backend.name, "MEMORY")
		expect.equal(service.getStore().backend.durable, false)
		local config = require(game.ServerScriptService.GravityTownServer.Profile.ProfileConfig) :: any
		expect.truthy(string.find(config.StoreName, "Test", 1, true))
		expect.equal(config.KeyPrefix, "User_")
	end)
end
