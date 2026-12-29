--!strict
-- L2: how much a server that dies takes along. The store is the one in memory: this proves when the game saves and what is in
-- one save, not how Roblox's data stores behave.

return function(t: any)
	local ServerStorage = game:GetService("ServerStorage")
	local ContractRules = require(game.ReplicatedStorage.GravityTown.ContractRules)
	local DeliveryConfig = require(game.ReplicatedStorage.GravityTown.DeliveryConfig)
	local HttpService = game:GetService("HttpService")
	local Server = game.ServerScriptService.GravityTownServer
	local ProfileConfig = require(Server.Profile.ProfileConfig)
	local ProfileService = require(Server.Profile.ProfileService) :: any
	local test, expect = t.test, t.expect

	-- A separate server with the times of the game, on the given backend.
	local function newServer(backend: any?, now: (() -> number)?): any
		local copy = Server:Clone()
		copy.Name = "GTU07UnitServer"
		copy.Parent = ServerStorage
		local service, ledger = require(copy.Profile.ProfileService) :: any, require(copy.Ledger) :: any
		service.start(backend or (require(copy.Profile.MemoryBackend) :: any).new(0.1), { now = now or os.time, wait = task.wait, random = math.random })
		copy.Parent = nil
		return { service = service, ledger = ledger, backend = service.getStore().backend, store = service.getStore() }
	end
	local function waitFor(seconds: number, ready: () -> any): number?
		local from = os.clock()
		while os.clock() - from < seconds do
			if ready() then
				return os.clock() - from
			end
			task.wait()
		end
		return nil
	end
	local function join(server: any, player: any)
		server.service.open(player, function() end)
		expect.truthy(waitFor(3, function()
			return server.service.getState(player).status == "READY"
		end))
		local account = server.service.getAccount(player)
		account.faction = account.faction or "UPTOWN" -- a courier with a side: Reputation is kept by side
	end
	local function deliver(server: any, player: any, templateId: string): any
		local contract = ContractRules.new(HttpService:GenerateGUID(false), DeliveryConfig.Templates[templateId], 0)
		contract.status = "DELIVERED"
		local receipt = server.ledger.pay(server.service.getAccount(player), contract)
		server.service.changed(player, true)
		return receipt
	end

	test("what was earned is stored within about a second, also right after another save", function()
		local server, player = newServer(), { UserId = 31, Name = "Unit31" }
		join(server, player)
		local slowest = 0
		for _ = 1, 3 do
			deliver(server, player, "LOCAL")
			local took = waitFor(4, function()
				return server.service.getState(player).saved
			end)
			expect.truthy(took)
			slowest = math.max(slowest, took or 99)
		end
		print(string.format("[Save_Test] slowest confirmation after a payment: %.2f s, with a store that takes 0.10 s", slowest))
		expect.truthy(slowest < ProfileConfig.QuickGapSeconds + 0.5)
		expect.equal(server.backend:read("User_31").data.credits, 300)
		server.service.close(player)
	end)

	test("a preference may wait, money may not, and nobody can write without end", function()
		expect.equal(ProfileService.isDue(1.2, false, 5), false)
		expect.equal(ProfileService.isDue(1.2, true, 5), true)
		expect.equal(ProfileService.isDue(0.5, true, 5), false)
		expect.equal(ProfileService.isDue(1.2, true, 0.9), false)
		expect.equal(ProfileService.isDue(6, false, 0), true)
		-- A courier who earns something every second for ten minutes
		local quick, last, writes = ProfileConfig.QuickSaves, 0, 0
		for now = 1, 600 do
			if ProfileService.isDue(now - last, true, quick) then
				quick, last, writes = ProfileService.quickAfter(quick, now - last), now, writes + 1
			end
		end
		expect.truthy(writes <= 600 / ProfileConfig.MinSaveGapSeconds + ProfileConfig.QuickSaves + 1)
		expect.truthy(writes / 10 < 20) -- what each player adds to the experience's writes a minute
	end)

	test("a server that dies loses the last second at most, and never half a delivery", function()
		local at = 1_800_000_000
		local function now(): number
			return at
		end
		local first, player = newServer(nil, now), { UserId = 32, Name = "Unit32" }
		join(first, player)
		deliver(first, player, "LOCAL")
		expect.truthy(waitFor(3, function()
			return first.service.getState(player).saved
		end))
		local receipt = deliver(first, player, "TOWER")
		-- It dies here: what the store holds is what the next server finds.
		local MemoryBackend = require(Server.Profile.MemoryBackend) :: any
		local left = MemoryBackend.new(0)
		left.values = table.clone(first.backend.values)
		at += ProfileConfig.LockSeconds
		local second = newServer(left, now)
		join(second, player)
		local account = second.service.getAccount(player)
		expect.equal(account.credits, 100) -- the first delivery whole
		expect.equal(account.delivered.LOCAL, 1)
		expect.equal(account.receipts[receipt.contractId], nil) -- the second not at all: it can be made again
		expect.equal(account.delivered.TOWER, nil)
		expect.equal(account.reputation, 1)
		-- And the one that was thought dead cannot write over what came after
		deliver(second, player, "PRODUCE")
		expect.truthy(waitFor(3, function()
			return second.service.getState(player).saved
		end))
		first.service.close(player)
		expect.equal(left:read("User_32").data.credits, 220)
		second.service.close(player)
	end)
end
