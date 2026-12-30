--!strict
-- Contract of the change of sides (GT-B02 / T2.A-X, C): a prototype against a store in memory. It is switched off, and no part
-- of the game reaches it.

return function(t: any)
	local ServerStorage = game:GetService("ServerStorage")
	local dev = ServerStorage:WaitForChild("GravityLabDev")
	local profile = nil
	for _, item in game:GetService("ServerScriptService"):GetDescendants() do
		profile = profile or (if item.Name == "FactionTransfer" then item.Parent else nil)
	end
	local FactionTransfer = require(profile.FactionTransfer)
	local MemoryBackend = require(profile.MemoryBackend)
	local ProfileSchema = require(profile.ProfileSchema)
	local test, expect = t.test, t.expect

	local KEY, NOW = "courier", 1_800_000_000
	local FREE = { atHub = true, contract = false, cargo = false, round = false, crew = false, trial = false }

	local function newStore(change: ((any) -> ())?): any
		local record = ProfileSchema.newRecord()
		local data = record.data
		data.factionId = "UPTOWN"
		data.credits, data.deliveries = 1234, 40
		data.reputation = { UPTOWN = 77, DOWNTOWN = 5 }
		data.upgrades = { MK2 = true, WINDRUNNER = true, SCRAP_DIAL = true }
		data.loadout = { CONTROL = "MK2", CORE = "WINDRUNNER" }
		data.licenses = { CERTIFIED = 1 }
		data.flags = { CHAPTER_UP = 3 }
		data.future = { something = "from a newer version" }
		if change then
			change(record)
		end
		local backend = MemoryBackend.new()
		backend:write(KEY, record)
		return backend
	end

	local function ask(id: string, to: string?): any
		return { id = id, to = to or "DOWNTOWN", confirmed = true }
	end

	-- Every case runs with the switch on and leaves it off.
	local function case(name: string, run: () -> ())
		test(name, function()
			dev:SetAttribute("FactionTransfer", true)
			local ok, message = pcall(run)
			dev:SetAttribute("FactionTransfer", nil)
			if not ok then
				error(message, 0)
			end
		end)
	end

	test("it is off", function()
		local store = newStore()
		expect.equal(FactionTransfer.ENABLED, false)
		expect.equal(FactionTransfer.isOn(), false)
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW), "OFF")
		expect.equal(store.requests, 0)
	end)

	case("a change keeps everything that was earned", function()
		local store = newStore()
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW), nil)
		local data = store:read(KEY).data
		expect.equal(data.factionId, "DOWNTOWN")
		expect.equal(data.credits, 1234)
		expect.equal(data.deliveries, 40)
		expect.equal(data.reputation.UPTOWN, 77)
		expect.equal(data.reputation.DOWNTOWN, 5)
		expect.equal(data.licenses.CERTIFIED, 1)
		expect.equal(data.flags.CHAPTER_UP, 3)
		expect.equal(data.future.something, "from a newer version")
		expect.truthy(ProfileSchema.isValid(data))
	end)

	case("the other workshop's equipment is taken off, not away, and is on again after the way back", function()
		local store = newStore()
		local preview = FactionTransfer.preview(store:read(KEY).data, "DOWNTOWN")
		expect.equal(table.concat(preview.off, ","), "MK2,WINDRUNNER")
		expect.equal(preview.reputation, 5)
		FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW)
		local data = store:read(KEY).data
		expect.equal(next(data.loadout), nil)
		expect.truthy(data.upgrades.MK2 and data.upgrades.WINDRUNNER and data.upgrades.SCRAP_DIAL)
		local later = NOW + FactionTransfer.COOLDOWN_SECONDS
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("b", "UPTOWN"), FREE, later), nil)
		data = store:read(KEY).data
		expect.equal(data.loadout.CONTROL, "MK2")
		expect.equal(data.loadout.CORE, "WINDRUNNER")
	end)

	case("the same request again changes nothing more", function()
		local store = newStore()
		FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW)
		local revision = store:read(KEY).revision
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW + 5), nil)
		expect.equal(store:read(KEY).revision, revision)
		expect.equal(#store:read(KEY).data.transfers, 1)
	end)

	case("of two requests at once one counts", function()
		local store = newStore()
		store.latency = 0.05
		local results, done = {}, 0
		for _, id in { "a", "b" } do
			task.spawn(function()
				results[id] = FactionTransfer.run(store, KEY, nil, ask(id), FREE, NOW) or "DONE"
				done += 1
			end)
		end
		while done < 2 do
			task.wait()
		end
		expect.truthy((results.a == "DONE") ~= (results.b == "DONE"))
		expect.equal(#store:read(KEY).data.transfers, 1)
	end)

	case("a failing store leaves the old side or the new one, and the same request ends well", function()
		for _, fault in { "BEFORE", "AFTER" } do
			local store = newStore()
			store.faults = { fault }
			expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW), "UNAVAILABLE")
			local data = store:read(KEY).data
			expect.equal(data.factionId, if fault == "BEFORE" then "UPTOWN" else "DOWNTOWN")
			expect.equal(data.credits, 1234)
			expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW + 1), nil)
			expect.equal(store:read(KEY).data.factionId, "DOWNTOWN")
			expect.equal(#store:read(KEY).data.transfers, 1)
		end
		local store = newStore()
		store.faults = { "TWICE" }
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW), nil)
		expect.equal(#store:read(KEY).data.transfers, 1)
	end)

	case("not on the way, not with others, not somewhere, not without a yes", function()
		local store = newStore()
		for name, wanted in { contract = "BUSY", cargo = "BUSY", round = "BUSY", crew = "BUSY", trial = "BUSY" } do
			local now: any = table.clone(FREE)
			now[name] = true
			expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), now, NOW), wanted)
		end
		local away: any = table.clone(FREE)
		away.atHub = false
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("a"), away, NOW), "NOT_AT_HUB")
		expect.equal(FactionTransfer.run(store, KEY, nil, { id = "a", to = "DOWNTOWN", confirmed = false }, FREE, NOW), "NOT_CONFIRMED")
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("a", "UPTOWN"), FREE, NOW), "SAME_SIDE")
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("a", "DIVIDE"), FREE, NOW), "BAD_REQUEST")
		expect.equal(FactionTransfer.run(store, KEY, nil, ask(""), FREE, NOW), "BAD_REQUEST")
		expect.equal(store:read(KEY).data.factionId, "UPTOWN")
		expect.equal(store.writes, 0)
	end)

	case("not twice in a short time, and never in place of the first choice", function()
		local store = newStore()
		FactionTransfer.run(store, KEY, nil, ask("a"), FREE, NOW)
		expect.equal(FactionTransfer.run(store, KEY, nil, ask("b", "UPTOWN"), FREE, NOW + FactionTransfer.COOLDOWN_SECONDS - 1), "TOO_SOON")
		local new = newStore(function(record)
			record.data.factionId = nil
		end)
		expect.equal(FactionTransfer.run(new, KEY, nil, ask("a"), FREE, NOW), "NO_SIDE")
	end)

	case("a profile that somebody else has open, or that cannot be read, is left alone", function()
		local held = newStore(function(record)
			record.session = { id = "other", server = "s", at = NOW }
		end)
		expect.equal(FactionTransfer.run(held, KEY, nil, ask("a"), FREE, NOW), "IN_USE")
		expect.equal(FactionTransfer.run(held, KEY, "other", ask("a"), FREE, NOW), nil)
		local newer = newStore(function(record)
			record.schema = 99
		end)
		expect.equal(FactionTransfer.run(newer, KEY, nil, ask("a"), FREE, NOW), "UNREADABLE")
		expect.equal(newer.writes, 0)
	end)
end
