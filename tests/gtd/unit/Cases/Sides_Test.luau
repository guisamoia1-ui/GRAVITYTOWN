--!strict
-- Phase 3: two sides of one city. A profile gets its side once; whoever was here before stays in Uptown with everything;
-- and nothing of one side is offered, paid, sold or drawn for the other.

return function(t: any)
	local HttpService = game:GetService("HttpService")
	local Town = game.ReplicatedStorage.GravityTown
	local Atlas = require(Town.Atlas)
	local Chapter = require(Town.Chapter)
	local CityMap = require(Town.CityMap)
	local ContractRules = require(Town.ContractRules)
	local DeliveryConfig = require(Town.DeliveryConfig)
	local FieldConfig = require(Town.FieldConfig)
	local FirstShift = require(Town.FirstShift)
	local Gear = require(Town.Gear)
	local GearStats = require(game.ReplicatedStorage.GravityLab.GearStats)
	local Licenses = require(Town.Licenses)
	local Objective = require(Town.Objective)
	local Quests = require(Town.Quests)
	local Regions = require(Town.Regions)
	local Strings = require(Town.UptownStrings)
	local Terminals = require(Town.Terminals)
	local Wayfinder = require(Town.Wayfinder)
	local WorldRegistry = require(game.ReplicatedStorage.GravityLab.WorldRegistry)
	local Server = game.ServerScriptService.GravityTownServer
	local ArtShelf = require(Server.ArtShelf) :: any
	local Ledger = require(Server.Ledger)
	local ProfileSchema = require(Server.Profile.ProfileSchema)
	local test, expect = t.test, t.expect
	local Realm = require(game.ReplicatedStorage.GravityTown.Realm)
	local below = t.part(Realm.Downtown, "the lower city")
	local onDivide = t.part(Realm.Divide, "the neutral ground")
	WorldRegistry.start()

	local serial = 0
	local function deliver(account: any, templateId: string)
		serial += 1
		local contract = ContractRules.new(`side-{serial}`, DeliveryConfig.Templates[templateId], 0)
		contract.status = "DELIVERED"
		Ledger.pay(account, contract)
		for _, questId in Quests.waitingFor(account, templateId) do
			Ledger.advance(account, questId)
		end
		Ledger.license(account)
	end
	local function through(value: any): any
		return HttpService:JSONDecode(HttpService:JSONEncode(value))
	end
	local function same(a: any, b: any, at: string)
		if type(a) == "table" and type(b) == "table" then
			for key, value in a do
				same(value, b[key], `{at}.{key}`)
			end
			for key in b do
				if a[key] == nil then
					error(`{at}.{key} is gone`)
				end
			end
		elseif a ~= b then
			error(`{at}: {a} is not {b}`)
		end
	end
	local function need(key: string)
		if not Strings.has(key) then
			error(`no text for {key}`)
		end
	end

	test("D01 every older profile becomes one of Uptown, step by step, and nothing else in it changes", function()
		local data = {
			credits = 4321, reputation = { UPTOWN = 41, ELSEWHERE = 2 }, upgrades = { MK2 = true, UNKNOWN = true }, loadout = { CONTROL = "MK2", HAT = "TOP" }, deliveries = 30, delivered = { LOCAL = 4, SOMETHING = 1 },
			lastPaid = { LOCAL = 5 }, licenses = { CERTIFIED = 5, GARDEN_RUNNER = 6 }, lessons = { CLIP = true }, flags = { ["OLD_HOURS.v1"] = 2 }, shiftSkipped = true,
			receipts = { { contractId = "a", templateId = "LOCAL", credits = 100, reputation = 1 } }, invented = { 1, 2 },
		}
		local record, problem = ProfileSchema.read(through({ schema = 2, revision = 7, savedAt = 9, data = data }))
		expect.equal(problem, nil)
		expect.equal((record :: any).schema, 3)
		expect.equal((record :: any).revision, 7)
		local moved = through((record :: any).data)
		expect.equal(moved.factionId, "UPTOWN")
		moved.factionId = nil
		same(moved, through(data), "data")
		-- And from the very first shape of an account
		local first = ProfileSchema.read({ credits = 540, reputation = 9, upgrades = { MK2 = true }, receipts = {}, deliveries = 6 }) :: any
		expect.equal(first.schema, 3)
		expect.equal(first.data.factionId, "UPTOWN")
		expect.equal(ProfileSchema.decode(first.data).reputation, 9)
	end)

	below("D01 a new profile has no side, and the side it gets is the one it keeps", function()
		local record = ProfileSchema.read(nil) :: any
		expect.equal(record.data.factionId, nil)
		local account = ProfileSchema.decode(record.data)
		expect.equal(account.faction, nil)
		account.faction = "DOWNTOWN"
		deliver(account, "FIRST_DROP")
		local stored = through(ProfileSchema.encode(account, record.data))
		expect.equal(stored.factionId, "DOWNTOWN")
		expect.equal(stored.reputation.DOWNTOWN, 1)
		expect.equal(stored.reputation.UPTOWN, nil)
		local back = ProfileSchema.decode((ProfileSchema.read({ schema = 3, revision = 1, savedAt = 1, data = stored }) :: any).data)
		expect.equal(back.faction, "DOWNTOWN")
		expect.equal(back.reputation, 1)
	end)

	test("D01 a side that does not exist is refused, never corrected; a newer profile is left alone", function()
		for _, odd in { "", "uptown", "MIDTOWN", "UPTOWN ", 1, true, 0 / 0, {} } :: { any } do
			expect.equal(Regions.isFaction(odd), false)
			local data = ProfileSchema.encode(Ledger.new("UPTOWN"), nil)
			data.factionId = odd
			local got, problem = ProfileSchema.read({ schema = 3, revision = 1, savedAt = 1, data = data })
			expect.equal(got, nil)
			expect.equal(problem, "UNREADABLE")
		end
		expect.equal(Regions.isFaction(nil), false)
		local got, problem = ProfileSchema.read({ schema = 4, revision = 1, savedAt = 1, data = {} })
		expect.equal(got, nil)
		expect.equal(problem, "NEWER")
	end)

	test("every ward, contract, errand, piece and page belongs to exactly one side", function()
		for _, side in Regions.Order do
			local region = Regions.List[side]
			expect.equal(CityMap.regionOf(region.home), side)
			expect.equal(DeliveryConfig.Terminals[region.firstTerminal].region, side)
			local pad = WorldRegistry.resolveCheckpoint(region.checkpoint) :: any
			expect.truthy(pad and pad.part:IsA("SpawnLocation"))
			expect.truthy(WorldRegistry.isStable(pad.part.Position + Vector3.new(0, 3, 0)))
			for _, page in Chapter.pagesOf(side) do
				need(`ledger.{page.id}`)
				need(`ledger.{page.id}.page`)
				if page.quest then
					expect.equal(Quests.List[page.quest].region, side)
				end
			end
			for _, id in Gear.orderOf(side) do
				local item = Gear.List[id]
				expect.equal(Gear.isOf(item, side), true)
				expect.equal(Gear.isOf(item, if side == "UPTOWN" then "DOWNTOWN" else "UPTOWN"), false)
				need(`gear.{id}`)
				need(`gear.{id}.about`)
				need(`gear.{id}.trade`)
				local sold = 0
				for terminalId, terminal in DeliveryConfig.Terminals do
					if terminal.shop and table.find(terminal.shop, id) then
						sold += 1
						expect.equal(terminal.region, side)
					end
				end
				expect.equal(sold, 1)
				expect.truthy(item.license == nil or Licenses.of(side).List[item.license])
			end
			for _, id in Licenses.of(side).Order do
				local license = Licenses.of(side).List[id]
				need(`license.{id}`)
				if license.opens then
					need(`license.{id}.open`)
					need(`license.{id}.short`)
					expect.equal(CityMap.regionOf(license.opens), side)
					expect.equal(CityMap.isOpen(license.opens), true)
				end
			end
		end
		for id, template in DeliveryConfig.Templates do
			local from, to = DeliveryConfig.Terminals[template.origin], DeliveryConfig.Terminals[template.destination]
			if from.region ~= template.region or to.region ~= template.region then -- what crosses the Divide starts and ends on it
				error(`{id} crosses the Divide`)
			end
		end
	end)

	test("only the Divide joins the two sides: every ward is reached, and the way to the rival half leads over neutral ground", function()
		for _, side in Regions.Order do
			local start = Terminals.getPart(Regions.List[side].firstTerminal) :: BasePart
			for _, phase in { "DOWN", "UP" } do
				local way = Wayfinder.to(Atlas.map, start.Position, phase) :: any
				for index in Atlas.map.wards do
					expect.truthy(way.left[index] < math.huge)
				end
			end
		end
		for ward, chart in require(Town.WardAtlas) :: any do
			for _, gate in chart.gates do
				local from, to = CityMap.regionOf(gate.from), CityMap.regionOf(gate.to)
				if from ~= to and from ~= Regions.NEUTRAL and to ~= Regions.NEUTRAL then
					error(`{gate.id} in {ward} joins the two sides without the Divide`)
				end
			end
		end
	end)

	onDivide("neutral ground is a region and nobody's side", function()
		expect.equal(Regions.isFaction(Regions.NEUTRAL), false)
		expect.equal(table.find(Regions.Order, Regions.NEUTRAL), nil)
		expect.equal(Regions.List[Regions.NEUTRAL], nil)
		expect.equal(pcall(Regions.ofDistrict, "ELSEWHERE"), false) -- what nobody knows is never Uptown
		for _, side in Regions.Order do
			local other = if side == "UPTOWN" then "DOWNTOWN" else "UPTOWN"
			expect.equal(Regions.mayVisit(side, side), true)
			expect.equal(Regions.mayVisit(side, Regions.NEUTRAL), true)
			expect.equal(Regions.mayVisit(side, other), false)
			expect.equal(Regions.mayVisit(side, nil), false)
			expect.equal(#Regions.districtsOf(side), #Regions.List[side].districts + 1)
		end
		local data = ProfileSchema.encode(Ledger.new("UPTOWN"), nil)
		data.factionId = Regions.NEUTRAL
		local got = ProfileSchema.read({ schema = 3, revision = 1, savedAt = 1, data = data })
		expect.equal(got, nil)
	end)

	onDivide("neutral work: the same six contracts for both sides, paid like any other, once a phase and with a limit", function()
		local count = 0
		for id, template in DeliveryConfig.Templates do
			if template.region == Regions.NEUTRAL then
				count += 1
				expect.equal(template.oncePerPhase, true)
				expect.equal(template.license, nil)
				expect.truthy(template.credits >= 90 and template.credits <= 160 and template.reputation <= 2)
				need(`say.receive.{id}`)
				for _, side in Regions.Order do
					local account = Ledger.new(side)
					deliver(account, id)
					expect.equal(account.faction, side)
					expect.equal(account.reputation, template.reputation)
					expect.equal(account.credits, template.credits)
				end
			end
		end
		expect.equal(count, 6)
		local done = {}
		for id, template in DeliveryConfig.Templates do
			if template.region == Regions.NEUTRAL and Objective.neutralSpent(done, 7) == false then
				done[id] = 7
			end
		end
		local spent = 0
		for _ in done do
			spent += 1
		end
		expect.equal(spent, DeliveryConfig.NeutralPerPhase)
		expect.equal(Objective.neutralSpent(done, 8), false)
		for id, quest in Quests.List do
			if quest.region == Regions.NEUTRAL then
				for _, side in Regions.Order do
					expect.equal(Quests.isOpen(Ledger.new(side) :: any, id), Quests.missing(Ledger.new(side) :: any, id) == nil)
				end
				for index in quest.steps do
					need(`quest.{id}.todo.{index}`)
				end
			end
		end
		for _, page in Chapter.Shared do
			need(`ledger.{page.id}`)
			need(`ledger.{page.id}.page`)
			if page.quest then
				expect.equal(Quests.List[page.quest].region, Regions.NEUTRAL)
			else -- work in the field: either side may do it
				expect.truthy(FieldConfig.Places[page.delivered :: string])
			end
		end
	end)

	onDivide("each half of the city is outside the world for the other, and the Divide is inside for both", function()
		Atlas.applyLimits()
		local top, foot = Terminals.getPart("DISPATCH_GROUND") :: BasePart, Terminals.getPart("UNDERCOUNTER") :: BasePart
		local up = Vector3.yAxis * 3
		expect.equal(WorldRegistry.isOutside(top.Position + up, "UPTOWN"), false)
		expect.equal(WorldRegistry.isOutside(top.Position + up, "DOWNTOWN"), true)
		expect.equal(WorldRegistry.isOutside(foot.Position + up, "DOWNTOWN"), false)
		expect.equal(WorldRegistry.isOutside(foot.Position + up, "UPTOWN"), true)
		for id, terminal in DeliveryConfig.Terminals do
			if terminal.region == Regions.NEUTRAL then
				for _, side in Regions.Order do
					expect.equal(WorldRegistry.isOutside((Terminals.getPart(id) :: BasePart).Position + up, side), false)
				end
			end
		end
		-- Back to Safety never leads across: a checkpoint of the other side is answered with one's own start.
		expect.equal((WorldRegistry.resolveCheckpoint("CP_GROUND", "DOWNTOWN") :: any).id, "DROPGATE_ARRIVAL")
		expect.equal((WorldRegistry.resolveCheckpoint("DROPGATE_ARRIVAL", "UPTOWN") :: any).id, "CP_GROUND")
		expect.equal((WorldRegistry.resolveCheckpoint("CP_BRIDGE_MARKET", "DOWNTOWN") :: any).id, "CP_BRIDGE_MARKET")
		expect.equal((WorldRegistry.resolveCheckpoint("NOWHERE", "DOWNTOWN") :: any).id, "DROPGATE_ARRIVAL")
		local borders = game:GetService("CollectionService"):GetTagged("SideBorder")
		expect.equal(#borders, 3)
		for _, border in borders do
			expect.equal(Regions.isFaction(border:GetAttribute("Side")), true)
			expect.equal((border :: BasePart).CanQuery, false)
		end
	end)

	test("Downtown is worth what Uptown is: the same rungs, prices and effects", function()
		local up, down = Licenses.of("UPTOWN"), Licenses.of("DOWNTOWN")
		for index, id in down.Order do
			expect.equal(down.List[id].reputation, up.List[up.Order[index]].reputation)
		end
		for index, id in Gear.orderOf("DOWNTOWN") do
			local item = Gear.List[id]
			local like = nil
			for _, other in Gear.orderOf("UPTOWN") do
				like = if Gear.List[other].slot == item.slot and Gear.List[other].price == item.price then Gear.List[other] else like
			end
			expect.truthy(like)
			expect.equal(item.impact, (like :: any).impact)
			expect.equal(item.heavyControl, (like :: any).heavyControl)
			local mine, theirs = Gear.stats({ [item.slot] = id }), Gear.stats({ [item.slot] = (like :: any).id })
			for field, value in theirs :: any do
				expect.equal((mine :: any)[field], value)
			end
			expect.truthy(index <= 6 and GearStats.of(item.motion))
		end
	end)

	test("a piece of the other side cannot be bought, and a deal changes only its own account", function()
		local account = Ledger.new("DOWNTOWN")
		account.credits = 1000
		expect.equal(Ledger.buy(account, "MK2"), "UNKNOWN")
		expect.equal(account.credits, 1000)
		expect.equal(Ledger.buy(account, "SCRAP_DIAL"), nil)
		expect.equal(account.credits, 700)
		expect.equal(Ledger.buy(account, "RIVETLINE"), "NEEDS_LICENSE")
		local above = Ledger.new("UPTOWN")
		above.credits = 1000
		expect.equal(Ledger.buy(above, "SCRAP_DIAL"), "UNKNOWN")
	end)

	-- The first shift of Downtown, told by the same functions as the other one.
	local function situation(changes: any): any
		local base = { phase = "DOWN", remaining = 50, terminalId = nil, position = Vector3.new(300, -297, 30), anchored = false, floor = true }
		for key, value in changes do
			base[key] = value
		end
		return base
	end
	local function snapshotOf(account: any): any
		return {
			faction = account.faction, credits = account.credits, reputation = account.reputation, deliveries = account.deliveries, delivered = account.delivered, deliveredInPhase = {},
			upgrades = account.upgrades, loadout = account.loadout, licenses = account.licenses, lessons = account.lessons, flags = account.flags, contract = nil,
		}
	end

	below("the first shift below: seven steps in order, each with words and a real place, and then Smuggler", function()
		local shift = FirstShift.of("DOWNTOWN")
		local account, memory = Ledger.new("DOWNTOWN"), FirstShift.newMemory()
		local seen = {}
		for _ = 1, 20 do
			local now = shift.current(snapshotOf(account), situation({}), memory)
			if now == nil then
				break
			end
			table.insert(seen, now.step)
			need(now.titleKey)
			need(now.hintKey)
			local place = shift.Places[now.target]
			expect.truthy(place or DeliveryConfig.Terminals[now.target])
			if place then
				expect.truthy(WorldRegistry.getAnchor(place.anchorId))
			end
			if now.step == "BELL" then
				memory.read = true
			elseif now.step == "CLIP" then
				account.lessons.CLIP = true
			else
				expect.equal(now.recommend, now.step)
				expect.equal(DeliveryConfig.Templates[now.step].license, nil)
				need(`shift.pickup.{now.step}`)
				need(`say.receive.{now.step}`)
				deliver(account, now.step)
			end
		end
		expect.equal(table.concat(seen, " "), "FIRST_DROP BELL CLIP UNDER_COUNTER NIGHT_BREAD LONG_WAY_UP BELT_BUCKLES")
		expect.equal(shift.countDone(snapshotOf(account), memory), 7)
		expect.equal(account.reputation, 7)
		expect.truthy(account.licenses.SMUGGLER)
		expect.equal(account.licenses.CERTIFIED, nil)
		expect.equal(account.credits, 480)
	end)

	test("a new courier of each side is sent to the counter of that side, in that side's words", function()
		for side, terminal in { UPTOWN = "DISPATCH_GROUND", DOWNTOWN = "UNDERCOUNTER" } do
			local now = Objective.current(snapshotOf(Ledger.new(side)), situation({}))
			expect.equal(now.target, terminal)
			need(now.titleKey)
			need(now.hintKey)
		end
		Strings.setFaction("DOWNTOWN")
		local below = Strings.get("map.title")
		Strings.setFaction("UPTOWN")
		expect.equal(below, "DOWNTOWN")
		expect.equal(Strings.get("map.title"), "UPTOWN")
	end)

	below("whoever starts below never needs the drawings above, and the other way round", function()
		local index = HttpService:JSONDecode(game.ReplicatedStorage.GT002ArtData.Index.Value)
		local bytes: { [string]: number } = {}
		for _, piece in game.ServerStorage.GT002ArtShelf:GetChildren() do
			local name = ArtShelf.modelOf(piece.Name) :: string
			bytes[name] = (bytes[name] or 0) + #piece.Value
		end
		ArtShelf.load()
		local common = 0
		for _, piece in game.ReplicatedStorage.GT002ArtData:GetChildren() do
			common += #piece.Value
		end
		-- What the client asks for only when the home stands: the horizon (WardArt, UptownArt) and the relief (Relief).
		local function waits(name: string): boolean
			return string.find(name, "^Far") ~= nil or ArtShelf.isFinish(name)
		end
		expect.truthy(waits("IslandRock"))
		expect.truthy(waits("ReliefDeck"))
		expect.truthy(not waits("SquareNorth"))
		for _, side in Regions.Order do
			local home = Regions.List[side].home
			local entry = common
			for name, size in bytes do
				if not waits(name) then
					entry += if table.find(ArtShelf.wardsOf(name), home) then size else 0
				end
			end
			print(string.format("[Sides_Test] %s: %.1f MB until its home is drawn, %.1f of them common", side, entry / 1e6, common / 1e6))
			expect.truthy(entry < 25e6)
		end
		for _, name in index.home do
			expect.truthy(#ArtShelf.wardsOf(name) > 0)
			for _, ward in ArtShelf.wardsOf(name) do
				expect.equal(CityMap.regionOf(ward), "UPTOWN")
			end
		end
		for ward in index.wards do
			if CityMap.regionOf(ward) ~= "UPTOWN" then
				local pack = HttpService:JSONDecode((game.ReplicatedStorage.GT002ArtData:FindFirstChild(`Ward.{ward}`) :: StringValue).Value)
				local sum = bytes[`Shell{ward}`]
				for _, name in pack.modules do
					sum += bytes[name] or 0
				end
				print(string.format("[Sides_Test] %s: %.1f MB", ward, sum / 1e6))
				expect.truthy(sum < 6e6)
			end
		end
	end)
end
