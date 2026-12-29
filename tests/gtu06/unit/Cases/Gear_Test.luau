--!strict
-- K2: the six pieces of equipment. One catalogue, one place for the numbers, hard limits, one piece for each slot, bought
-- once with Credits, and a save that carries them over from every earlier version.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local Lab = game.ReplicatedStorage.GravityLab
	local Server = game.ServerScriptService.GravityTownServer
	local HttpService = game:GetService("HttpService")
	local CargoRules = require(Town.CargoRules)
	local DeliveryConfig = require(Town.DeliveryConfig)
	local Gear = require(Town.Gear)
	local GearStats = require(Lab.GearStats)
	local GravityConfig = require(Lab.GravityConfig)
	local GravityMotion = require(Lab.GravityMotion)
	local Ledger = require(Server.Ledger)
	local ProfileSchema = require(Server.Profile.ProfileSchema)
	local Strings = require(Town.UptownStrings)
	local GearArt = require(Server.GearArt)
	local test, expect = t.test, t.expect

	local PRICES = { MK2 = 300, LINEKEEPER = 650, MK3 = 1100, FRAGILE_CRADLE = 1300, FREIGHT_HARNESS = 1800, WINDRUNNER = 2800 }
	local SELLERS = { MK2 = "DISPATCH_GROUND", LINEKEEPER = "HALYARD", MK3 = "APOTHECARY", FRAGILE_CRADLE = "SEED_STORE", FREIGHT_HARNESS = "WAREHOUSE_NINE", WINDRUNNER = "OBSERVATORY" }

	test("six pieces, each with its price, one real counter, a slot and its words", function()
		expect.equal(#Gear.Order, 6)
		for _, id in Gear.Order do
			local item = Gear.List[id]
			expect.equal(item.id, id)
			expect.equal(item.price, PRICES[id])
			expect.truthy(table.find(Gear.Slots, item.slot))
			expect.equal(DeliveryConfig.sellerOf(id), SELLERS[id])
			for _, key in { `gear.{id}`, `gear.{id}.about`, `gear.{id}.trade`, `gear.slot.{item.slot}`, `terminal.{SELLERS[id]}` } do
				if not Strings.has(key) then
					error(key)
				end
			end
			local counters = 0
			for _, terminal in DeliveryConfig.Terminals do
				counters += if table.find(terminal.shop, id) then 1 else 0
			end
			expect.equal(counters, 1)
		end
	end)

	test("a shop never sells what the licence of its own district does not cover", function()
		for _, id in Gear.Order do
			local item = Gear.List[id]
			expect.truthy(item.license == nil or require(Town.Licenses).List[item.license])
		end
	end)

	test("each piece changes exactly the numbers it was approved for", function()
		local bare = Gear.stats({})
		for field, limit in GearStats.Limits do
			expect.equal((bare :: any)[field], limit.base)
		end
		expect.near(Gear.stats({ CONTROL = "MK2" }).AirControl, 1.15)
		expect.near(Gear.stats({ CONTROL = "MK3" }).AirControl, 1.3)
		local line = Gear.stats({ ANCHOR = "LINEKEEPER" })
		expect.equal(line.AnchorRange, 15)
		expect.near(line.AnchorCooldown, 0.65)
		local wind = Gear.stats({ CORE = "WINDRUNNER" })
		expect.equal(wind.RiseSpeedCap, 30)
		expect.equal(wind.AirSpeed, 18)
		expect.near(Gear.stats({}, CargoRules.HEAVY_CONTROL).CargoControl, 0.75)
		expect.near(Gear.stats({ CARGO = "FREIGHT_HARNESS" }, CargoRules.HEAVY_CONTROL).CargoControl, 0.9)
		expect.equal(Gear.stats({ CARGO = "FREIGHT_HARNESS" }).CargoControl, 1) -- nothing to hold
		expect.near(Gear.stats({ CARGO = "FRAGILE_CRADLE" }, CargoRules.HEAVY_CONTROL).CargoControl, 0.75)
		expect.equal(Gear.impact({ CARGO = "FRAGILE_CRADLE" }), 0.5)
		expect.equal(Gear.impact({ CARGO = "FREIGHT_HARNESS" }), 1)
		-- And what must not change is not even in the list.
		expect.equal(GravityConfig.Anchor.Range, 12)
		expect.equal(GravityConfig.Anchor.BreakDistance, 18)
		expect.equal(GravityConfig.Anchor.HoldDistance, 3.5)
	end)

	test("one piece for each slot, so two controllers never add up", function()
		local account = Ledger.new()
		account.credits, account.licenses = 5000, { CERTIFIED = 1, GARDEN_RUNNER = 1 }
		expect.equal(Ledger.buy(account, "MK2"), nil)
		expect.equal(Ledger.buy(account, "MK3"), nil)
		expect.equal(Ledger.equip(account, "MK2"), nil)
		expect.equal(Ledger.equip(account, "MK3"), nil)
		expect.equal(account.loadout.CONTROL, "MK3")
		expect.near(Gear.stats(account.loadout).AirControl, 1.3)
		expect.equal(account.upgrades.MK2, true) -- still owned
		expect.equal(Ledger.unequip(account, "MK2"), "NOT_WORN")
		expect.equal(Ledger.unequip(account, "MK3"), nil)
		expect.equal(Gear.stats(account.loadout).AirControl, 1)
	end)

	test("numbers out of range, NaN, infinite or of another type are never obeyed", function()
		for field, limit in GearStats.Limits do
			for _, wrong in { 0 / 0, math.huge, -math.huge, "9", true, {} } :: { any } do
				expect.equal(GearStats.clean(field, wrong), limit.base)
			end
			expect.equal(GearStats.clean(field, 1e9), limit.max)
			expect.equal(GearStats.clean(field, -1e9), limit.min)
			expect.truthy(limit.base >= limit.min and limit.base <= limit.max)
		end
		local part = Instance.new("Part")
		part:SetAttribute("GT_AirControl", 0 / 0)
		part:SetAttribute("GT_RiseSpeedCap", 900)
		part:SetAttribute("GT_AnchorRange", "far")
		local stats = GearStats.read(part)
		expect.equal(stats.AirControl, 1)
		expect.equal(stats.RiseSpeedCap, 30)
		expect.equal(stats.AnchorRange, 12)
		GearStats.write(part, Gear.stats({}))
		expect.equal(part:GetAttribute("GT_AirControl"), 1)
		expect.equal(part:GetAttribute("GT_RiseSpeedCap"), 26)
		part:Destroy()
	end)

	test("a heavy cargo weighs after the limit of the controller, not before", function()
		expect.near(GravityMotion.airAcceleration(60, 1.3, 0.75), 60 * 1.3 * 0.75)
		expect.near(GravityMotion.airAcceleration(60, 99, 0.75), 60 * 1.5 * 0.75)
		expect.near(GravityMotion.airAcceleration(60, 1, 0.9), 54)
		expect.near(GravityMotion.airAcceleration(60, nil, nil), 60)
		expect.near(GravityMotion.airAcceleration(60, 1, 0), 60 * GravityMotion.MIN_CARGO_CONTROL)
		expect.near(GravityMotion.airAcceleration(60, 1, 0 / 0), 60)
	end)

	test("a loadout that makes no sense is taken off, and nothing owned is lost", function()
		local owned = { MK2 = true, LINEKEEPER = true }
		expect.equal(next(Gear.sanitize("oops", owned)), nil)
		expect.equal(next(Gear.sanitize(nil, owned)), nil)
		local clean = Gear.sanitize({ CONTROL = "LINEKEEPER", ANCHOR = "LINEKEEPER", CORE = "WINDRUNNER", CARGO = 5, HEAD = "MK2" }, owned)
		expect.equal(clean.CONTROL, nil) -- wrong slot
		expect.equal(clean.ANCHOR, "LINEKEEPER")
		expect.equal(clean.CORE, nil) -- not owned
		expect.equal(clean.CARGO, nil)
		expect.equal(clean.HEAD, nil)
	end)

	test("bought once, in its order: known, new, licensed, paid", function()
		local account = Ledger.new()
		expect.equal(Ledger.buy(account, "NOPE"), "UNKNOWN")
		expect.equal(Ledger.buy(account, "WINDRUNNER"), "NEEDS_LICENSE")
		account.licenses.CAPITAL_COURIER = 1
		account.credits = 2799
		expect.equal(Ledger.buy(account, "WINDRUNNER"), "NOT_ENOUGH")
		account.credits = 2800
		expect.equal(Ledger.buy(account, "WINDRUNNER"), nil)
		expect.equal(account.credits, 0)
		account.credits = 9000
		expect.equal(Ledger.buy(account, "WINDRUNNER"), "OWNED")
		expect.equal(account.credits, 9000)
		expect.equal(Ledger.equip(account, "MK3"), "NOT_OWNED")
		expect.equal(Ledger.equip(account, "NOPE"), "UNKNOWN")
		expect.equal(Ledger.equip(account, "WINDRUNNER"), nil)
		expect.equal(Ledger.equip(account, "WINDRUNNER"), "WORN")
	end)

	-- A profile exactly as build J wrote it.
	local function savedByJ(): any
		return {
			schema = 1, revision = 41, savedAt = 1_766_000_000,
			data = {
				credits = 2210, reputation = { UPTOWN = 44, SOMEWHERE = 3 }, upgrades = { MK2 = true, UNKNOWN_THING = true }, deliveries = 31,
				delivered = { LOCAL = 4, UPPER = 3, RETURN = 2, ROPE_LOFT = 1, FLOUR = 1, HOOPS = 1 }, lastPaid = { LOCAL = 1_766_000_000 },
				licenses = { CERTIFIED = 1_765_000_000 }, lessons = { CLIP = true }, flags = { q_three_simples = 2 }, shiftSkipped = false,
				receipts = { { contractId = "a", templateId = "LOCAL", credits = 100, reputation = 1 } }, invented = { by = "somebody" },
			},
		}
	end

	test("a profile of build J comes over whole: the Mk II is worn, nothing is charged, nothing is lost", function()
		local record, problem = ProfileSchema.read(HttpService:JSONDecode(HttpService:JSONEncode(savedByJ())))
		expect.equal(problem, nil)
		local account = ProfileSchema.decode((record :: any).data)
		expect.equal(account.credits, 2210)
		expect.equal(account.reputation, 44)
		expect.equal(account.loadout.CONTROL, "MK2")
		expect.equal(account.deliveries, 31)
		expect.equal(account.delivered.LOCAL, 4)
		expect.equal(account.flags.q_three_simples, 2)
		expect.equal(account.receipts.a.credits, 100)
		expect.equal(table.concat(Ledger.license(account), " "), "GARDEN_RUNNER")
		local again = HttpService:JSONDecode(HttpService:JSONEncode(ProfileSchema.encode(account, (record :: any).data)))
		expect.equal((record :: any).schema, ProfileSchema.VERSION)
		expect.equal(again.loadout.CONTROL, "MK2")
		expect.equal(again.upgrades.UNKNOWN_THING, true)
		expect.equal(again.reputation.SOMEWHERE, 3)
		expect.equal(again.invented.by, "somebody")
		-- And a second trip changes nothing more: taking the Mk II off stays off.
		Ledger.unequip(account, "MK2")
		local later = ProfileSchema.read({ schema = 2, revision = 42, savedAt = 0, data = ProfileSchema.encode(account, again) })
		expect.equal(ProfileSchema.decode((later :: any).data).loadout.CONTROL, nil)
		expect.equal(ProfileSchema.decode((later :: any).data).upgrades.MK2, true)
	end)

	test("version 0 goes through every step; a version of the future is refused", function()
		local record = ProfileSchema.read({ credits = 540, reputation = 9, upgrades = { MK2 = true }, receipts = {}, deliveries = 6 })
		expect.equal((record :: any).schema, ProfileSchema.VERSION)
		expect.equal(ProfileSchema.decode((record :: any).data).loadout.CONTROL, "MK2")
		local none, problem = ProfileSchema.read({ schema = ProfileSchema.VERSION + 1, revision = 1, savedAt = 0, data = savedByJ().data })
		expect.equal(none, nil)
		expect.equal(problem, "NEWER")
	end)

	test("an illegal loadout in a file is taken off without harm to the rest", function()
		local raw = savedByJ()
		raw.schema = 2
		raw.data.loadout = { CONTROL = "MK3", CORE = "WINDRUNNER", FUTURE = "THING" }
		local record, problem = ProfileSchema.read(raw)
		expect.equal(problem, nil)
		local account = ProfileSchema.decode((record :: any).data)
		expect.equal(next(account.loadout), nil)
		expect.equal(account.upgrades.MK2, true)
		expect.equal(account.credits, 2210)
		expect.equal(ProfileSchema.encode(account, (record :: any).data).loadout.FUTURE, "THING")
	end)

	test("every model has no collision, no mass and no shadow of its own on the physics", function()
		for _, id in Gear.Order do
			local model = GearArt.new(id, Vector3.new(1, 1, 1))
			local parts = 0
			for _, part in model:GetDescendants() do
				if part:IsA("BasePart") then
					parts += 1
					expect.equal(part.CanCollide, false)
					expect.equal(part.CanQuery, false)
					expect.equal(part.CanTouch, false)
					expect.equal(part.Massless, true)
				end
			end
			expect.truthy(parts > 0)
			model:Destroy()
		end
	end)
end
