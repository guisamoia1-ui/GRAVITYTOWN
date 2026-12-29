--!strict
-- Saved progress: the shape of a profile, what is refused, and what happens when requests fail or two servers want the
-- same courier. The store is the in-memory one: these cases prove the logic, not Roblox's data stores.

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

	-- A clock whose waits pass at once.
	local function newClock(): any
		local clock = { at = 1_800_000_000, waited = {} }
		clock.now = function()
			return clock.at
		end
		clock.wait = function(seconds: number)
			table.insert(clock.waited, seconds)
			clock.at += math.ceil(seconds)
		end
		clock.random = function()
			return 0.5
		end
		return clock
	end
	local function deliver(account: any, templateId: string, id: string?): any
		local contract = ContractRules.new(id or HttpService:GenerateGUID(false), DeliveryConfig.Templates[templateId], 0)
		contract.status = "DELIVERED"
		return Ledger.pay(account, contract)
	end
	local function worked(): any
		local account = Ledger.new("UPTOWN")
		for _, id in { "LOCAL", "TOWER", "PRODUCE", "UPPER", "RETURN" } do
			deliver(account, id)
		end
		Ledger.license(account)
		Ledger.buy(account, "MK2")
		account.lessons.CLIP = true
		account.shiftSkipped = true
		return account
	end
	local function throughJson(value: any): any
		return HttpService:JSONDecode(HttpService:JSONEncode(value))
	end
	local function record(data: any, fields: any?): any
		local value: any = { schema = 1, revision = 3, savedAt = 5, data = data }
		for key, entry in fields or {} do
			value[key] = entry
		end
		return value
	end

	test("P01 an account comes back complete after a trip through the store", function()
		local account = worked()
		local back = ProfileSchema.decode(throughJson(ProfileSchema.encode(account, nil)))
		expect.equal(back.credits, 320)
		expect.equal(back.reputation, 7)
		expect.equal(back.deliveries, 5)
		expect.equal(back.upgrades.MK2, true)
		expect.equal(back.delivered.UPPER, 1)
		expect.equal(back.licenses.CERTIFIED, account.licenses.CERTIFIED)
		expect.equal(back.lessons.CLIP, true)
		expect.equal(back.shiftSkipped, true)
		expect.equal(#back.history, 5)
	end)

	test("P01 a new player gets an empty profile of this version", function()
		local fresh, problem = ProfileSchema.read(nil)
		expect.equal(problem, nil)
		expect.equal((fresh :: any).schema, ProfileSchema.VERSION)
		expect.equal(ProfileSchema.decode((fresh :: any).data).credits, 0)
	end)

	test("version 0, the session account of the earlier builds, is migrated without inventing anything", function()
		local old = { credits = 540, reputation = 9, upgrades = { MK2 = true }, receipts = {}, deliveries = 6 }
		local migrated, problem = ProfileSchema.read(old)
		expect.equal(problem, nil)
		local account = ProfileSchema.decode((migrated :: any).data)
		expect.equal(account.credits, 540)
		expect.equal(account.reputation, 9)
		expect.equal(account.deliveries, 6)
		expect.equal(account.upgrades.MK2, true)
		expect.equal(#Ledger.license(account), 0) -- nobody knows which contracts those six were
	end)

	test("broken values are refused, never repaired", function()
		local good = ProfileSchema.encode(worked(), nil)
		expect.truthy(ProfileSchema.isValid(good))
		local bad: { [string]: any } = {
			negative = { credits = -1 },
			fraction = { credits = 10.5 },
			overflow = { credits = 2 ^ 60 },
			infinite = { credits = math.huge },
			notANumber = { credits = 0 / 0 },
			text = { credits = "100" },
			missing = { reputation = false },
			reputation = { reputation = { UPTOWN = -3 } },
			upgrades = { upgrades = { MK2 = 1 } },
			list = { upgrades = { "MK2" } },
			delivered = { delivered = { LOCAL = 0.5 } },
			receipts = { receipts = { { contractId = 5 } } },
			license = { licenses = { CERTIFIED = true } },
		}
		for name, change in bad do
			local data = table.clone(good)
			for key, value in change do
				data[key] = value
			end
			local got, problem = ProfileSchema.read(record(data))
			if got ~= nil or problem ~= "UNREADABLE" then
				error(`{name} was accepted`)
			end
		end
		for name, raw in { word = "oops", number = 5, noData = { schema = 1, revision = 1, savedAt = 0 }, badLock = record(good, { session = "me" }), brokenOld = { credits = 5 } } :: { [string]: any } do
			local got, problem = ProfileSchema.read(raw)
			if got ~= nil or problem ~= "UNREADABLE" then
				error(`{name} was accepted`)
			end
		end
	end)

	test("a profile of a newer version is left alone", function()
		local got, problem = ProfileSchema.read({ schema = ProfileSchema.VERSION + 1, revision = 1, savedAt = 0, data = { anything = true } })
		expect.equal(got, nil)
		expect.equal(problem, "NEWER")
	end)

	test("ids and fields this version does not know survive a save", function()
		local data = ProfileSchema.encode(worked(), nil)
		data.upgrades.MK7 = true
		data.reputation.DOWNTOWN = 4
		data.delivered.ROOFLINE_1 = 2
		data.regions = { ROOFLINE = 12 }
		local account = ProfileSchema.decode(throughJson(data))
		local again = throughJson(ProfileSchema.encode(account, data))
		expect.equal(again.upgrades.MK7, true)
		expect.equal(again.reputation.DOWNTOWN, 4)
		expect.equal(again.reputation.UPTOWN, 7)
		expect.equal(again.delivered.ROOFLINE_1, 2)
		expect.equal(again.regions.ROOFLINE, 12)
	end)

	test("P03 a contract is paid once, also after its profile was closed and opened again", function()
		local account = Ledger.new("UPTOWN")
		expect.truthy(deliver(account, "LOCAL", "one"))
		expect.equal(deliver(account, "LOCAL", "one"), nil)
		local back = ProfileSchema.decode(throughJson(ProfileSchema.encode(account, nil)))
		expect.equal(deliver(back, "LOCAL", "one"), nil)
		expect.equal(back.credits, 100)
	end)

	test("P03 the history of receipts stays short and the money right", function()
		local account = Ledger.new("UPTOWN")
		for _ = 1, 200 do
			deliver(account, "LOCAL")
		end
		expect.equal(#account.history, Ledger.HISTORY)
		local receipts = 0
		for _ in account.receipts do
			receipts += 1
		end
		expect.equal(receipts, Ledger.HISTORY)
		expect.equal(account.credits, 20000)
		expect.equal(account.delivered.LOCAL, 200)
		expect.truthy(#HttpService:JSONEncode(ProfileSchema.encode(account, nil)) < 12000) -- of 4 million allowed
	end)

	test("money stops at its limit instead of overflowing", function()
		local account = Ledger.new("UPTOWN")
		account.credits = Ledger.MAX_CREDITS - 10
		deliver(account, "LOCAL")
		expect.equal(account.credits, Ledger.MAX_CREDITS)
		expect.truthy(ProfileSchema.isValid(ProfileSchema.encode(account, nil)))
	end)

	test("the lock and the data are written in one request, and closing gives the lock up", function()
		local backend = MemoryBackend.new()
		local store = ProfileStore.new(backend :: any, "A", newClock())
		local handle = store:acquire("k", { 7 })
		expect.equal(backend:read("k").session.server, "A")
		local account = ProfileSchema.decode(handle.data)
		deliver(account, "LOCAL")
		expect.equal(store:save(handle, ProfileSchema.encode(account, handle.data)), nil)
		expect.equal(backend:read("k").data.credits, 100)
		expect.equal(store:save(handle, ProfileSchema.encode(account, handle.data), true), nil)
		expect.equal(backend:read("k").session, nil)
		expect.equal(store:save(handle, ProfileSchema.encode(Ledger.new("UPTOWN"), nil)), "LOST") -- closed is closed
		expect.equal(backend:read("k").data.credits, 100)
	end)

	test("two servers: the second waits for the first, then sees its work", function()
		local backend, clock = MemoryBackend.new(), newClock()
		local first, second = ProfileStore.new(backend :: any, "A", clock), ProfileStore.new(backend :: any, "B", clock)
		local held = first:acquire("k", {})
		local none, refusal = second:acquire("k", {})
		expect.equal(none, nil)
		expect.equal(refusal, "LOCKED")
		local account = ProfileSchema.decode(held.data)
		deliver(account, "UPPER")
		first:save(held, ProfileSchema.encode(account, held.data), true)
		local taken = second:acquire("k", {})
		expect.equal(taken.data.credits, 140)
	end)

	test("two servers: a server that died loses the lock, and its old copy can never overwrite", function()
		local backend, clock = MemoryBackend.new(), newClock()
		local dead, alive = ProfileStore.new(backend :: any, "A", clock), ProfileStore.new(backend :: any, "B", clock)
		local old = dead:acquire("k", {})
		clock.at += ProfileConfig.LockSeconds - 1
		expect.equal(select(2, alive:acquire("k", {})), "LOCKED")
		clock.at += 1
		local new = alive:acquire("k", {})
		local account = ProfileSchema.decode(new.data)
		deliver(account, "LOCAL")
		alive:save(new, ProfileSchema.encode(account, new.data))
		expect.equal(dead:save(old, ProfileSchema.encode(Ledger.new("UPTOWN"), nil)), "LOST")
		expect.equal(dead:save(old, ProfileSchema.encode(Ledger.new("UPTOWN"), nil), true), "LOST")
		expect.equal(backend:read("k").data.credits, 100)
		expect.equal(backend:read("k").session.server, "B")
	end)

	test("a save renews the lock before it can run out", function()
		expect.truthy(ProfileConfig.AutosaveSeconds * 2 < ProfileConfig.LockSeconds)
		local backend, clock = MemoryBackend.new(), newClock()
		local a, b = ProfileStore.new(backend :: any, "A", clock), ProfileStore.new(backend :: any, "B", clock)
		local handle = a:acquire("k", {})
		for _ = 1, 5 do
			clock.at += ProfileConfig.AutosaveSeconds
			expect.equal(a:save(handle, handle.data), nil)
			expect.equal(select(2, b:acquire("k", {})), "LOCKED")
		end
	end)

	test("P02 a read that fails is tried again, later each time, and never becomes an empty profile", function()
		local backend, clock = MemoryBackend.new(), newClock()
		backend:write("k", record(ProfileSchema.encode(worked(), nil)))
		local stored = backend.values.k
		local store = ProfileStore.new(backend :: any, "A", clock)
		backend.faults = { "BEFORE", "BEFORE", "BEFORE", "BEFORE", "BEFORE" }
		local handle, refusal = store:acquire("k", {})
		expect.equal(handle, nil)
		expect.equal(refusal, "UNAVAILABLE")
		expect.equal(backend.values.k, stored)
		expect.equal(#clock.waited, ProfileConfig.Attempts - 1)
		for index = 2, #clock.waited do
			expect.truthy(clock.waited[index] > clock.waited[index - 1])
		end
		backend.faults = { "BEFORE", "BEFORE" }
		expect.equal(store:acquire("k", {}).data.credits, 320)
	end)

	test("P02 a write that fails keeps the old data, and the same account is saved by a later try", function()
		local backend = MemoryBackend.new()
		local store = ProfileStore.new(backend :: any, "A", newClock())
		local handle = store:acquire("k", {})
		local account = ProfileSchema.decode(handle.data)
		deliver(account, "LOCAL")
		backend.faults = { "BEFORE", "BEFORE", "BEFORE", "BEFORE", "BEFORE" }
		expect.equal(store:save(handle, ProfileSchema.encode(account, handle.data), true), "UNAVAILABLE")
		expect.equal(backend:read("k").data.credits, 0)
		expect.equal(store:save(handle, ProfileSchema.encode(account, handle.data), true), nil)
		expect.equal(backend:read("k").data.credits, 100)
	end)

	test("a write reported as failed that was written after all is recognised, not repeated", function()
		local backend = MemoryBackend.new()
		local store = ProfileStore.new(backend :: any, "A", newClock())
		backend.faults = { "AFTER" }
		local handle = store:acquire("k", {})
		local account = ProfileSchema.decode(handle.data)
		deliver(account, "LOCAL")
		local before = backend.writes
		backend.faults = { "AFTER" }
		expect.equal(store:save(handle, ProfileSchema.encode(account, handle.data), true), nil)
		expect.equal(backend.writes - before, 1)
		expect.equal(backend:read("k").data.credits, 100)
		expect.equal(backend:read("k").session, nil)
	end)

	test("a transform that the store runs twice changes nothing twice", function()
		local backend = MemoryBackend.new()
		local store = ProfileStore.new(backend :: any, "A", newClock())
		backend.faults = { "TWICE" }
		local handle = store:acquire("k", {})
		local revision = backend:read("k").revision
		backend.faults = { "TWICE" }
		expect.equal(store:save(handle, handle.data), nil)
		expect.equal(backend:read("k").revision, revision + 1)
	end)

	test("an unreadable or newer profile is refused and stays byte by byte as it was", function()
		local backend = MemoryBackend.new()
		local store = ProfileStore.new(backend :: any, "A", newClock())
		for name, raw in { UNREADABLE = { schema = 1, revision = 1, savedAt = 0, data = "oops" }, NEWER = { schema = 9, revision = 1, savedAt = 0, data = {} } } :: { [string]: any } do
			backend:write(name, raw)
			local stored = backend.values[name]
			local handle, refusal = store:acquire(name, {})
			expect.equal(handle, nil)
			expect.equal(refusal, name)
			expect.equal(backend.values[name], stored)
		end
	end)

	test("requests of one profile run one after the other, in order", function()
		local backend = MemoryBackend.new(0.05)
		local store = ProfileStore.new(backend :: any, "A")
		local handle = store:acquire("k", {})
		local finished = {}
		for index = 1, 4 do
			task.spawn(function()
				local account = Ledger.new("UPTOWN")
				account.credits = index
				store:save(handle, ProfileSchema.encode(account, nil))
				table.insert(finished, `{index}:{backend:read("k").data.credits}`)
			end)
		end
		local deadline = os.clock() + 3
		while #finished < 4 and os.clock() < deadline do
			task.wait()
		end
		expect.equal(table.concat(finished, " "), "1:1 2:2 3:3 4:4")
	end)

	test("the wait between tries grows, has a limit and is never the same for everybody", function()
		expect.truthy(ProfileStore.backoff(2, 0) > ProfileStore.backoff(1, 0))
		expect.equal(ProfileStore.backoff(30, 1), ProfileConfig.RetryCapSeconds)
		expect.truthy(ProfileStore.backoff(1, 1) > ProfileStore.backoff(1, 0))
	end)

	test("saving fits the request budget of the platform", function()
		local perMinute = 60 / ProfileConfig.MinSaveGapSeconds -- the busiest player there can be
		expect.truthy(perMinute <= 10)
		expect.truthy(ProfileConfig.CloseSeconds < 30)
	end)
end
