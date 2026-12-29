--!strict
-- The small quests: complete in the plans, moved only by their own steps, paid once, and kept with the profile.

return function(t: any)
	local ServerScriptService = game:GetService("ServerScriptService")
	local GravityLab = game.ReplicatedStorage.GravityLab
	local GravityTown = game.ReplicatedStorage.GravityTown
	local Atlas = require(GravityTown.Atlas)
	local ContractRules = require(GravityTown.ContractRules)
	local DeliveryConfig = require(GravityTown.DeliveryConfig)
	local FieldConfig = require(GravityTown.FieldConfig)
	local Licenses = require(GravityTown.Licenses)
	local Quests = require(GravityTown.Quests)
	local Spots = require(GravityTown.Spots)
	local Strings = require(GravityTown.UptownStrings)
	local Terminals = require(GravityTown.Terminals)
	local Wards = require(GravityTown.Wards)
	local Wayfinder = require(GravityTown.Wayfinder)
	local WorldRegistry = require(GravityLab.WorldRegistry)
	local server = ServerScriptService:FindFirstChild("Ledger", true).Parent
	local Ledger = require(server.Ledger) :: any
	local ProfileSchema = require(server.Profile.ProfileSchema) :: any
	local test, expect = t.test, t.expect
	WorldRegistry.start()
	Atlas.applyLimits()

	local canTalk: { [string]: boolean } = {}
	for _, terminal in DeliveryConfig.Terminals do
		if terminal.host then
			canTalk[terminal.host] = true
		end
	end
	for _, ward in Wards.list do
		for person in ward.folk or {} do
			canTalk[person] = true
		end
	end

	local function need(key: string)
		if not Strings.has(key) then
			error(`no text for {key}`)
		end
	end

	test("every quest can be told, reached and finished in both phases", function()
		expect.truthy(#Quests.Order > 0)
		for _, id in Quests.Order do
			local quest = Quests.List[id]
			need(`quest.{id}`)
			need(`quest.{id}.say.0`)
			expect.truthy(quest.credits % 10 == 0 and quest.credits > 0 and quest.reputation >= 1)
			expect.truthy(quest.needs.license == nil or Licenses.of(quest.region).List[quest.needs.license :: string])
			for _, other in Quests.before(id) do
				expect.truthy(Quests.List[other] and other ~= id)
			end
			expect.truthy(quest.needs.delivered == nil or DeliveryConfig.Templates[quest.needs.delivered :: string])
			local from = Quests.whereIs(quest.giver) :: Vector3
			expect.truthy(from and canTalk[quest.giver])
			for index, step in quest.steps do
				need(`quest.{id}.todo.{index}`)
				expect.equal((if step.talk then 1 else 0) + (if step.deliver then 1 else 0) + (if step.field then 1 else 0), 1)
				local to: Vector3
				if step.talk then
					local asked: { string }? = nil -- from a question on, every answer has its own words
					for at = 1, index do
						asked = quest.steps[at].decide or asked
					end
					for _, answer in asked or { "" } do
						need(if asked then `quest.{id}.say.{index}.{answer}` else `quest.{id}.say.{index}`)
					end
					if not canTalk[step.talk :: string] then
						error(`{id}: nobody can talk to {step.talk}`)
					end
					to = Quests.whereIs(step.talk :: string) :: Vector3
				elseif step.field then
					local place = FieldConfig.Places[step.field :: string]
					need(`contract.{step.field}`)
					need(`spot.{place.spot}`)
					to = Spots.get(place.spot) :: Vector3
				else
					to = (Terminals.getPart(DeliveryConfig.Templates[step.deliver :: string].destination) :: BasePart).Position
				end
				expect.truthy(to)
				for _, phase in { "DOWN", "UP" } do
					local way = Wayfinder.to(Atlas.map, to, phase :: any) :: any
					expect.truthy(Wayfinder.step(Atlas.map, way, from + Vector3.new(0, 3, 0)))
				end
				from = to
			end
		end
	end)

	test("a quest opens with what it needs, moves only by its own steps and is paid once", function()
		for _, id in Quests.Order do
			local quest = Quests.List[id]
			local account = Ledger.new(quest.region)
			local other = Ledger.new(if quest.region == "UPTOWN" then "DOWNTOWN" else "UPTOWN")
			other.licenses, other.delivered = setmetatable({}, { __index = function() return 1 end }) :: any, setmetatable({}, { __index = function() return 1 end }) :: any
			expect.equal(Quests.isOpen(other, id), quest.region == "NEUTRAL" and Quests.missing(other, id) == nil) -- nobody of the other side hears of it, unless it is told on neutral ground
			if quest.needs.license then
				expect.equal(Quests.isOpen(account, id), false)
				account.licenses[quest.needs.license] = 1
			end
			if quest.needs.delivered then
				expect.equal(Quests.isOpen(account, id), false)
				account.delivered[quest.needs.delivered] = 1
			end
			for _, other in Quests.before(id) do
				expect.equal(Quests.isOpen(account, id), false)
				local before = Quests.List[other]
				account.flags[before.key] = #before.steps + 1
			end
			expect.equal(Quests.isOpen(account, id), true)
			expect.equal(Ledger.advance(account, id), false)
			expect.equal(Quests.isOpen(account, id), false)
			for index, step in quest.steps do
				local now, at = Quests.step(account, id)
				expect.equal(at, index)
				expect.equal(now, step)
				expect.equal(account.credits, 0) -- nothing before the end
				if step.talk then
					expect.equal(Quests.matterOf(account, step.talk), id)
				else
					expect.truthy(table.find(Quests.waitingFor(account, step.deliver or step.field :: any), id))
				end
				expect.equal(Ledger.advance(account, id), index == #quest.steps)
			end
			expect.equal(account.credits, quest.credits)
			expect.equal(account.reputation, quest.reputation)
			for _ = 1, 3 do
				expect.equal(Ledger.advance(account, id), false)
			end
			expect.equal(account.credits, quest.credits)
			expect.equal(Quests.isDone(account, id), true)
			expect.equal(Quests.isOpen(account, id), false)
		end
	end)

	test("work done before a quest asks for it does not count for it", function()
		for _, id in Quests.Order do
			for _, step in Quests.List[id].steps do
				if step.deliver then
					local account = Ledger.new()
					local contract = ContractRules.new("early", DeliveryConfig.Templates[step.deliver :: string], 0)
					contract.status = "DELIVERED"
					Ledger.pay(account, contract)
					expect.equal(#Quests.waitingFor(account, step.deliver :: string), 0)
				end
			end
		end
	end)

	test("quests are kept with the profile, and a profile from before them is still good", function()
		local account = Ledger.new()
		local id = Quests.Order[1]
		Ledger.advance(account, id)
		account.flags["FROM_LATER.v3"] = 2 -- written by a newer version
		local data = ProfileSchema.encode(account, nil)
		expect.truthy(ProfileSchema.isValid(data))
		local back = ProfileSchema.decode(data)
		expect.equal(back.flags[Quests.List[id].key], 1)
		expect.equal(back.flags["FROM_LATER.v3"], 2)
		data.flags = nil
		expect.truthy(ProfileSchema.isValid(data))
		expect.equal(next(ProfileSchema.decode(data).flags), nil)
		for _, bad in { { X = -1 }, { X = 0.5 }, { X = true }, { "X" }, 5 } :: { any } do
			data.flags = bad
			expect.equal(ProfileSchema.isValid(data), false)
		end
	end)
end
