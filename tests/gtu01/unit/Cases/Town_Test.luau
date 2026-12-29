--!strict
-- The new contracts, what the HUD says about them, and the tower's clock and bell.

return function(t: any)
	local DeliveryConfig = require(game.ReplicatedStorage.GravityTown.DeliveryConfig)
	local Objective = require(game.ReplicatedStorage.GravityTown.Objective)
	local Regions = require(game.ReplicatedStorage.GravityTown.Regions)
	local Strings = require(game.ReplicatedStorage.GravityTown.UptownStrings)
	local TowerClock = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.TowerClock)
	local test, expect = t.test, t.expect

	local function snapshot(deliveries: number, delivered: any, contract: any): any
		return { credits = 0, reputation = 0, deliveries = deliveries, upgrades = {}, deliveredInPhase = delivered, contract = contract }
	end
	local function situation(nearest: string, phase: string): any
		return { terminalId = nil, nearestBoard = nearest, height = 3, heights = {}, phase = phase, phaseId = 4, anchored = false }
	end

	test("a new courier is sent to Dispatch from anywhere, and later to the nearest open counter", function()
		local first = Objective.current(snapshot(0, {}, nil), situation("MARKET_PIP", "DOWN"))
		expect.equal(first.target, Regions.of(nil).firstTerminal)
		expect.equal(first.titleKey, "objective.first")
		expect.equal(first.hintKey, "hint.first.far")
		expect.equal(Objective.current(snapshot(0, {}, nil), situation("DISPATCH_GROUND", "DOWN")).hintKey, "hint.first")
		local later = Objective.current(snapshot(1, {}, nil), situation("MARKET_PIP", "DOWN"))
		expect.equal(later.target, "MARKET_PIP")
		expect.truthy(Strings.has(later.titleKey) and Strings.has("hint.first.far"))
	end)

	test("a counter whose only contract is spent is not suggested again in this phase", function()
		expect.equal(Objective.hasOpenOffer(snapshot(1, {}, nil), "MARKET_PIP", 4), true)
		expect.equal(Objective.hasOpenOffer(snapshot(1, { PRODUCE = 4 }, nil), "MARKET_PIP", 4), false)
		expect.equal(Objective.hasOpenOffer(snapshot(1, { PRODUCE = 3 }, nil), "MARKET_PIP", 4), true)
		expect.equal(Objective.hasOpenOffer(snapshot(1, { LOCAL = 4, TOWER = 4 }, nil), "DISPATCH_GROUND", 4), true)
		expect.equal(Objective.hasOpenOffer(snapshot(1, {}, nil), "TOWER_CLOCK", 4), false)
	end)

	test("a level contract shows the open way in DOWN and the covered way in UP", function()
		for id, template in DeliveryConfig.Templates do
			if template.levelHints then
				expect.equal(template.route, "LEVEL")
				local contract = { id = "x", templateId = id, status = "IN_TRANSIT" }
				for phase, key in template.levelHints do
					expect.truthy(Strings.has(key))
					expect.equal(Objective.current(snapshot(1, {}, contract), situation("DISPATCH_GROUND", phase)).hintKey, key)
				end
				if template.license == nil and template.region ~= "NEUTRAL" then -- the square has an open street; a ward further on may be covered all the way
					expect.truthy(template.levelHints.DOWN ~= template.levelHints.UP)
				end
			end
		end
	end)

	test("every counter still offers the GT-002 contracts first, in the same order", function()
		local dispatch = DeliveryConfig.Terminals.DISPATCH_GROUND
		expect.equal(table.concat(dispatch.offers, ",", 1, 3), "LOCAL,UPPER,TOWER") -- wards add theirs after these
		expect.equal(DeliveryConfig.Terminals.ROOF7_UPPER.offers[1], "RETURN")
	end)

	test("the tower's hand makes one turn per phase and jumps once a second", function()
		expect.equal(TowerClock.handAngle(0, 60), 0)
		expect.near(TowerClock.handAngle(15.5, 60), math.pi / 2, 1e-6)
		expect.near(TowerClock.handAngle(30.9, 60), math.pi, 1e-6)
		expect.near(TowerClock.handAngle(30.2, 60), TowerClock.handAngle(30.8, 60), 1e-6)
		expect.near(TowerClock.handAngle(59.9, 60), 2 * math.pi * 59 / 60, 1e-6)
		expect.near(TowerClock.handAngle(6.5, 12), math.pi, 1e-6) -- a phase of another length
	end)

	test("the bell swings in the last ten seconds and settles after the flip", function()
		expect.equal(TowerClock.bellSwing(30, 30, 2), 0)
		expect.equal(TowerClock.bellSwing(49.9, 10.1, 2), 0)
		expect.equal(TowerClock.bellSwing(55, 5, 2), 1)
		expect.near(TowerClock.bellSwing(1.5, 58.5, 2), 0.5, 1e-6)
		expect.equal(TowerClock.bellSwing(4, 56, 2), 0)
		expect.equal(TowerClock.bellSwing(0.5, 59.5, 1), 0) -- the first phase has no flip before it
	end)
end
