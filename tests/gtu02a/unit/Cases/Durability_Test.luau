--!strict
-- What "saved" is worth (preflight of build D): a payment that the store confirmed is never lost and never paid twice,
-- whatever happens to servers and requests afterwards. What was not confirmed may be lost with its server, and the
-- player is told so until it is confirmed. Runs on the in-memory store: it proves the logic, not Roblox's data stores.

return function(t: any)
	local Server = game.ServerScriptService.GravityTownServer
	local ContractRules = require(game.ReplicatedStorage.GravityTown.ContractRules)
	local DeliveryConfig = require(game.ReplicatedStorage.GravityTown.DeliveryConfig)
	local HttpService = game:GetService("HttpService")
	local Ledger = require(Server.Ledger)
	local MemoryBackend = require(Server.Profile.MemoryBackend)
	local ProfileConfig = require(Server.Profile.ProfileConfig)
	local ProfileSchema = require(Server.Profile.ProfileSchema)
	local ProfileStore = require(Server.Profile.ProfileStore)
	local test, expect = t.test, t.expect

	local KEY = "User_7"

	-- Time shared by every server of a case; waits pass at once.
	local function newClock(random: Random?): any
		local clock = { at = 1_800_000_000 }
		clock.now = function()
			return math.floor(clock.at)
		end
		clock.wait = function(seconds: number)
			clock.at += seconds
		end
		clock.random = function()
			return if random then random:NextNumber() else 0.5
		end
		return clock
	end
	local function newContract(templateId: string): any
		local contract = ContractRules.new(HttpService:GenerateGUID(false), DeliveryConfig.Templates[templateId], 0)
		contract.status = "DELIVERED"
		return contract
	end
	-- One server with the courier's profile open.
	local function openOn(name: string, backend: any, clock: any): any
		local store = ProfileStore.new(backend, name, clock)
		local handle, refusal = store:acquire(KEY, {})
		return { store = store, handle = handle, refusal = refusal, account = if handle then ProfileSchema.decode(handle.data) else nil }
	end
	local function save(server: any, closing: boolean?): any
		return server.store:save(server.handle, ProfileSchema.encode(server.account, server.handle.data), closing)
	end
	local function stored(backend: any): any
		return ProfileSchema.decode(backend:read(KEY).data)
	end

	test("a server lost between payment and save: the confirmed pay stays, the other was never called saved", function()
		local backend, clock = MemoryBackend.new(), newClock()
		local first = openOn("A", backend, clock)
		local safe, late = newContract("LOCAL"), newContract("TOWER")
		Ledger.pay(first.account, safe)
		expect.equal(save(first), nil) -- confirmed
		Ledger.pay(first.account, late)
		-- The server is gone here, without a word.
		clock.at += ProfileConfig.LockSeconds - 1
		expect.equal(openOn("B", backend, clock).refusal, "LOCKED") -- nobody takes a profile that may still be in use
		clock.at += 1
		local second = openOn("B", backend, clock)
		expect.equal(second.account.credits, DeliveryConfig.Templates.LOCAL.credits)
		expect.equal(Ledger.pay(second.account, safe), nil) -- its receipt came along: never twice
		expect.equal(second.account.credits, DeliveryConfig.Templates.LOCAL.credits)
		-- The lost server comes back to life: its older account cannot replace the newer one.
		Ledger.pay(second.account, newContract("LOCAL"))
		expect.equal(save(second), nil)
		expect.equal(save(first), "LOST")
		expect.equal(stored(backend).credits, 2 * DeliveryConfig.Templates.LOCAL.credits)
	end)

	test("written but reported as failed: the retry recognises its own work and nothing is added twice", function()
		local backend, clock = MemoryBackend.new(), newClock()
		local server = openOn("A", backend, clock)
		Ledger.pay(server.account, newContract("LOCAL"))
		backend.faults = { "AFTER", "AFTER", "BEFORE", "TWICE" }
		expect.equal(save(server), nil)
		expect.equal(stored(backend).credits, DeliveryConfig.Templates.LOCAL.credits)
		expect.equal(#stored(backend).history, 1)
		expect.equal(backend:read(KEY).revision, server.handle.revision)
	end)

	test("a storm of faults, crashes and rejoins never loses or doubles a confirmed payment", function()
		local templates = { "LOCAL", "TOWER", "PRODUCE", "UPPER", "RETURN" }
		local kinds = { "BEFORE", "AFTER", "TWICE" }
		local crashes, refusals, confirmations = 0, 0, 0
		for seed = 1, 60 do
			local random = Random.new(seed)
			local backend, clock = MemoryBackend.new(), newClock(random)
			local server = openOn("S0", backend, clock)
			local confirmed = 0 -- credits the store confirmed last
			local possible = { [0] = true } -- balances that may be in the store: the confirmed one and what was tried after it
			for step = 1, 40 do
				local dice = random:NextNumber()
				if dice < 0.5 then
					expect.truthy(Ledger.pay(server.account, newContract(templates[random:NextInteger(1, #templates)])))
				elseif dice < 0.9 then
					backend.faults = {}
					for _ = 1, random:NextInteger(0, 7) do
						table.insert(backend.faults, kinds[random:NextInteger(1, #kinds)])
					end
					possible[server.account.credits] = true
					local closing = random:NextNumber() < 0.25
					local refusal = save(server, closing)
					backend.faults = {}
					if closing and refusal == "UNAVAILABLE" then
						refusal = save(server, true) -- as ProfileService.close does, until it is certain
						-- LOST here means that an earlier try was written and gave the lock up: this very account is stored.
						refusal = if refusal == "LOST" and stored(backend).credits == server.account.credits then nil else refusal
						expect.equal(refusal, nil)
					end
					if refusal == nil then
						confirmed = server.account.credits
						possible = { [confirmed] = true }
						confirmations += 1
						expect.equal(stored(backend).credits, confirmed)
						if closing then
							server = openOn(`S{step}`, backend, clock) -- at once: the lock was given up
							expect.equal(server.account.credits, confirmed)
						end
					else
						expect.equal(refusal, "UNAVAILABLE")
						refusals += 1
					end
				else
					crashes += 1
					clock.at += ProfileConfig.LockSeconds
					server = openOn(`S{step}`, backend, clock)
					expect.truthy(server.account)
					expect.truthy(server.account.credits >= confirmed)
					expect.truthy(possible[server.account.credits])
					confirmed = server.account.credits
					possible = { [confirmed] = true }
				end
				-- Money and receipts always tell the same story.
				local sum, seen = 0, {}
				for _, id in server.account.history do
					expect.equal(seen[id], nil)
					seen[id] = true
					sum += server.account.receipts[id].credits
				end
				expect.equal(#server.account.history, math.min(server.account.deliveries, Ledger.HISTORY))
				if server.account.deliveries <= Ledger.HISTORY then
					expect.equal(sum, server.account.credits)
				end
			end
		end
		expect.truthy(crashes > 100 and refusals > 20 and confirmations > 400) -- the storm really happened
	end)

	test("during an outage a full server stays far below the limit of the data stores", function()
		-- UpdateAsync counts as a read and as a write: 60 + 10 per player of each, per minute.
		local perRound = ProfileConfig.Attempts
		local round = 0
		for attempt = 1, ProfileConfig.Attempts - 1 do
			round += ProfileStore.backoff(attempt, 0) -- the shortest it can wait
		end
		local at, requests, failures = 0, 0, 0
		while at < 600 do
			requests += perRound
			failures += 1
			at += round + ProfileStore.rest(failures)
		end
		local players = 12
		expect.truthy(players * requests / 10 < 0.5 * (60 + 10 * players))
		expect.equal(ProfileStore.rest(1), 2 * ProfileConfig.MinSaveGapSeconds)
		expect.truthy(ProfileStore.rest(50) + round * 1.5 < ProfileConfig.LockSeconds) -- the lock is renewed in time
	end)

	test("while the store is out of reach the service rests between rounds, says so, and saves when it is back", function()
		local copy = Server:Clone()
		copy.Parent = game:GetService("ServerStorage")
		local config = require(copy.Profile.ProfileConfig) :: any
		config.MinSaveGapSeconds, config.RetryBaseSeconds, config.RetryCapSeconds, config.RestCapSeconds = 0.05, 0.001, 0.002, 0.8
		local backend = (require(copy.Profile.MemoryBackend) :: any).new()
		local service = require(copy.Profile.ProfileService) :: any
		service.start(backend, { now = os.time, wait = task.wait, random = math.random })
		copy.Parent = nil
		local player: any = { UserId = 7, Name = "Unit7" }
		service.open(player, function() end)
		task.wait(0.3)
		expect.equal(service.getState(player).status, "READY")
		local real, before = backend.update, backend.requests
		local failing = true
		backend.update = function(self: any, ...)
			if failing then
				self.requests += 1
				error("503: out of reach", 0)
			end
			return real(self, ...)
		end
		service.getAccount(player).credits = 130
		service.changed(player)
		task.wait(3)
		expect.equal(service.getState(player).status, "RETRYING")
		expect.equal(service.getState(player).saved, false)
		local asked = backend.requests - before
		expect.truthy(asked >= 2 * config.Attempts and asked <= 9 * config.Attempts) -- without rests: about 12 rounds
		failing = false
		local deadline = os.clock() + 3
		while not service.getState(player).saved and os.clock() < deadline do
			task.wait()
		end
		expect.equal(service.getState(player).saved, true)
		expect.equal(backend:read(KEY).data.credits, 130)
		service.close(player)
	end)
end
