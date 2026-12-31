--!strict
-- What every open ward owes the player, checked for all of them alike, and the proof that a ward is only content: an
-- example that no file of the game mentions becomes counters, work, words and a place on the map.

return function(t: any)
	local CollectionService = game:GetService("CollectionService")
	local GravityLab = game.ReplicatedStorage.GravityLab
	local GravityTown = game.ReplicatedStorage.GravityTown
	local Atlas = require(GravityTown.Atlas)
	local CityMap = require(GravityTown.CityMap)
	local DeliveryConfig = require(GravityTown.DeliveryConfig)
	local GravityConfig = require(GravityLab.GravityConfig)
	local Licenses = require(GravityTown.Licenses)
	local Strings = require(GravityTown.UptownStrings)
	local Terminals = require(GravityTown.Terminals)
	local Wards = require(GravityTown.Wards)
	local Wayfinder = require(GravityTown.Wayfinder)
	local WorldRegistry = require(GravityLab.WorldRegistry)
	local test, expect = t.test, t.expect
	WorldRegistry.start()
	Atlas.applyLimits()

	local CARGO = { CrateMedium = true, CrateGlass = true, CargoBoxRoof7 = true } -- what CargoArt can carry

	local function need(key: string)
		if not Strings.has(key) then
			error(`no text for {key}`)
		end
	end
	local function wardOf(point: Vector3): string?
		return Atlas.wardAt(point + Vector3.new(0, 3, 0))
	end
	local function personOf(name: string): BasePart?
		for _, origin in CollectionService:GetTagged("UptownFolk") do
			if origin:IsDescendantOf(workspace) and origin.Parent and origin.Parent.Name == name then
				return origin :: BasePart
			end
		end
		return nil
	end

	test("a ward that is open can be entered, has an address, work and a safe place", function()
		for _, ward in Wards.list do
			need(`ward.{ward.id}`)
			need(`ward.{ward.id}.about`)
			expect.equal(CityMap.isOpen(ward.id), true)
			local gates, checkpoints, addresses, work = 0, 0, 0, 0
			for _, gate in Atlas.map.gates do
				gates += if gate.from == ward.id or gate.to == ward.id then 1 else 0
			end
			for _, checkpoint in WorldRegistry.getCheckpoints() do
				if wardOf(checkpoint.part.Position) == ward.id then
					checkpoints += 1
					expect.truthy(WorldRegistry.isStable(checkpoint.part.Position + Vector3.new(0, 3.5, 0)))
				end
			end
			local counters = table.clone(ward.counters)
			for id in DeliveryConfig.Terminals do -- the first square has the counters of the founding block
				local part = Terminals.getPart(id)
				if part and wardOf(part.Position) == ward.id then
					counters[id] = true
				end
			end
			for id in counters do
				local part = Terminals.getPart(id)
				if part == nil or wardOf(part.Position) ~= ward.id then
					error(`the counter {id} does not stand in {ward.id}`)
				end
				need(`terminal.{id}`)
				expect.truthy(WorldRegistry.isStable(part.Position + Vector3.new(0, 3, 0)))
				addresses += 1
			end
			for _, template in DeliveryConfig.Templates do
				work += if counters[template.origin] or counters[template.destination] then 1 else 0
			end
			if ward.id == "GRAVITY_INSTITUTE" then -- one comes here to train, not to carry
				addresses, work = 1, 1
			end
			if gates < 1 or checkpoints < 1 or addresses < 1 or work < 1 then
				error(`{ward.id}: {gates} gates, {checkpoints} checkpoints, {addresses} addresses, {work} contracts`)
			end
		end
	end)

	test("whoever stands at a counter is there, close by, and has something to say", function()
		for _, ward in Wards.list do
			for id, counter in ward.counters do
				if counter.host then
					local person = personOf(counter.host)
					local part = Terminals.getPart(id) :: BasePart
					if person == nil or (person.Position - part.Position).Magnitude > 9 then
						error(`{counter.host} is not at {id}`)
					end
					need(`speaker.{counter.host}`)
					need(`say.{string.lower(counter.host)}.talk1`)
				end
			end
			for name, lines in ward.folk or {} do
				if personOf(name) == nil then
					error(`{name} is not in the city`)
				end
				need(`speaker.{name}`)
				for index = 1, lines do
					need(`say.{string.lower(name)}.talk{index}`)
				end
			end
		end
	end)

	test("every contract of a ward is complete, honest about its licence and can be done in both phases", function()
		for _, ward in Wards.list do
			for id in ward.contracts do
				local template = DeliveryConfig.Templates[id]
				expect.truthy(template.origin ~= template.destination)
				expect.truthy(CARGO[template.cargo.asset])
				expect.truthy(template.credits > 0 and template.credits % 10 == 0 and template.reputation >= 1)
				need(`contract.{id}`)
				need(`contract.{id}.about`)
				if template.cargo.labelKey then
					need(template.cargo.labelKey)
				end
				need(`objective.pickup.{template.origin}`)
				need(`objective.deliver.{template.destination}`)
				need(`say.receive.{id}`)
				if template.license then
					expect.truthy(Licenses.of(template.region).List[template.license])
				end
				for _, phase in { "DOWN", "UP" } do
					if template.levelHints then
						need((template.levelHints :: any)[phase])
					end
					local from, to = Terminals.getPart(template.origin) :: BasePart, Terminals.getPart(template.destination) :: BasePart
					expect.truthy(from and to)
					local way = Wayfinder.to(Atlas.map, to.Position, phase) :: any
					expect.truthy(Wayfinder.step(Atlas.map, way, from.Position + Vector3.new(0, 3, 0)))
				end
				local offered = false
				for terminalId, terminal in DeliveryConfig.Terminals do
					if table.find(terminal.offers, id) then
						offered = true
						expect.equal(terminalId, template.origin) -- it is picked up where it is accepted
					end
				end
				expect.truthy(offered)
			end
		end
	end)

	test("no ward pays much more for a minute than another", function()
		-- Studs of the covered way, which is there in both phases, walked at normal speed, plus the handling at both ends.
		local covered = {}
		for id, chart in Atlas.map.charts do
			covered[id] = { limits = chart.limits, gates = chart.gates, shortcuts = {}, nodes = chart.nodes, edges = chart.edges, phases = chart.phases }
		end
		local map = Wayfinder.new(covered)
		local lines, best, free = {}, 0, 0
		for id, template in DeliveryConfig.Templates do
			local from, to = Terminals.getPart(template.origin) :: BasePart, Terminals.getPart(template.destination) :: BasePart
			local way = Wayfinder.to(map, to.Position, "UP") :: any
			local step = Wayfinder.step(map, way, from.Position + Vector3.new(0, 3, 0)) :: any
			if step then
				local seconds = step.left / GravityConfig.Motion.WalkSpeed + 6
				local perMinute = template.credits / seconds * 60
				table.insert(lines, string.format("%s %d studs %.0f s %.0f/min", id, step.left, seconds, perMinute))
				if template.license then
					best = math.max(best, perMinute)
				else
					free = math.max(free, perMinute)
				end
			end
		end
		table.sort(lines)
		print(`[Wards_Test] pay on the covered way: {table.concat(lines, "; ")}`)
		expect.truthy(best < 1.5 * free) -- farther work pays more in all, never much more for the time
	end)

	test("a new ward is only content: streets and one module, and the whole game knows it", function()
		local copy = GravityTown:Clone()
		local example = script.Parent.Parent.ExampleWard:Clone()
		for _, module in copy.Wards:GetChildren() do
			module:Destroy()
		end
		example.Name = "OBSERVATORY_QUAY"
		example.Parent = copy.Wards
		copy.Parent = game:GetService("ServerStorage")
		local ok, message = pcall(function()
			local streets = require(copy.WardAtlas) :: any -- a plan would have written this
			table.clear(streets)
			streets.OBSERVATORY_QUAY = {
				limits = { { cframe = CFrame.new(-1100, 490, 100), size = Vector3.new(160, 60, 200) } },
				gates = { { id = "EXAMPLE", from = "CLOCKGATE", to = "OBSERVATORY_QUAY", a = Vector3.new(-90, 0, -19), b = Vector3.new(-1030, 480, 100) } },
				shortcuts = {},
				nodes = { Vector3.new(-1040, 480, 100), Vector3.new(-1090, 480, 100), Vector3.new(-1090, 480, 150) },
				edges = { 1, 2, 2, 3 },
			}
			local config = require(copy.DeliveryConfig) :: any
			local strings = require(copy.UptownStrings) :: any
			local map = require(copy.CityMap) :: any
			local rules = require(copy.ContractRules) :: any
			local ways = require(copy.Wayfinder) :: any
			local atlas = require(copy.Atlas) :: any
			expect.equal(config.Terminals.EXAMPLE_DOOR.offers[1], "EXAMPLE_HOME")
			expect.truthy(table.find(config.Terminals.DISPATCH_GROUND.offers, "EXAMPLE_OUT"))
			expect.equal(config.Templates.EXAMPLE_OUT.license, "CERTIFIED")
			expect.equal(rules.new("x", config.Templates.EXAMPLE_HOME, 0).status, "ACCEPTED")
			expect.equal(map.isOpen("OBSERVATORY_QUAY"), true)
			expect.equal(map.isOpen("ROOFLINE"), false) -- not built in this copy: never shown as open
			expect.equal((map.countOpen()), 2)
			expect.truthy(strings.has("objective.deliver.EXAMPLE_LOFT"))
			expect.equal(strings.get("ward.OBSERVATORY_QUAY"), "Example Quay")
			expect.equal(atlas.wardAt(Vector3.new(-1090, 483, 150)), "OBSERVATORY_QUAY")
			local step = ways.step(atlas.map, ways.to(atlas.map, Vector3.new(-1090, 480, 150), "DOWN"), Vector3.new(0.5, 3, -6.8))
			expect.truthy(step and step.left > 1000)
		end)
		copy:Destroy()
		if not ok then
			error(message, 0)
		end
	end)
end
