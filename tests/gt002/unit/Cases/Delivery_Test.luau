--!strict
-- Contracts, money, objectives and terminals: the rules, without players.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GravityConfig = require(ReplicatedStorage.GravityLab.GravityConfig)
local GravityMotion = require(ReplicatedStorage.GravityLab.GravityMotion)
local ZoneRules = require(ReplicatedStorage.GravityLab.ZoneRules)
local GravityTown = ReplicatedStorage.GravityTown
local ContractRules = require(GravityTown.ContractRules)
local DeliveryConfig = require(GravityTown.DeliveryConfig)
local Objective = require(GravityTown.Objective)
local Terminals = require(GravityTown.Terminals)
local UptownStrings = require(GravityTown.UptownStrings)
local Ledger = require(ServerScriptService.GravityTownServer.Ledger)

local LOCAL = DeliveryConfig.Templates.LOCAL
local LOCK = DeliveryConfig.Interaction.LockSeconds

return function(t: any)
	local test, expect = t.test, t.expect

	local function delivered(id: string, template: DeliveryConfig.Template): ContractRules.Contract
		local contract = ContractRules.new(id, template, 0)
		ContractRules.pickUp(contract, template.origin, 1)
		ContractRules.settle(contract, 1 + LOCK)
		ContractRules.deliver(contract, template.destination, 5)
		return contract
	end

	test("a contract goes from accepted to delivered in order", function()
		local contract = ContractRules.new("c1", LOCAL, 0)
		expect.equal(contract.status, "ACCEPTED")
		expect.equal(ContractRules.hasCargo(contract), false)
		expect.equal(ContractRules.deliver(contract, "MARA_GROUND", 1), "NOT_READY") -- no cargo yet
		expect.equal(ContractRules.pickUp(contract, "MARA_GROUND", 1), "WRONG_PLACE")
		expect.equal(ContractRules.pickUp(contract, nil, 1), "WRONG_PLACE")
		expect.equal(ContractRules.pickUp(contract, "DISPATCH_GROUND", 1), nil)
		expect.equal(ContractRules.pickUp(contract, "DISPATCH_GROUND", 1), "NOT_READY") -- only one cargo
		expect.equal(ContractRules.deliver(contract, "MARA_GROUND", 1.1), "NOT_READY") -- the lock is still open
		expect.equal(ContractRules.settle(contract, 1 + LOCK - 0.01), false)
		expect.equal(ContractRules.settle(contract, 1 + LOCK), true)
		expect.equal(ContractRules.settle(contract, 9), false)
		expect.equal(ContractRules.deliver(contract, "DISPATCH_GROUND", 3), "WRONG_PLACE")
		expect.equal(ContractRules.deliver(contract, "MARA_GROUND", 3), nil)
		expect.equal(contract.status, "DELIVERED")
	end)

	test("the final states never change", function()
		for _, status in { "FAILED", "CANCELLED" } do
			local contract = ContractRules.new("c", LOCAL, 0)
			expect.equal(ContractRules.close(contract, status :: any, "RESET", 1), true)
			expect.equal(ContractRules.close(contract, "CANCELLED", "X", 2), false)
			expect.equal(ContractRules.pickUp(contract, "DISPATCH_GROUND", 2), "ALREADY_DONE")
			expect.equal(ContractRules.deliver(contract, "MARA_GROUND", 2), "ALREADY_DONE")
			expect.equal(contract.status, status)
			expect.equal(contract.reason, "RESET")
		end
		local contract = delivered("d", LOCAL)
		expect.equal(ContractRules.close(contract, "FAILED", "RESET", 9), false)
		expect.equal(ContractRules.deliver(contract, "MARA_GROUND", 9), "ALREADY_DONE")
	end)

	test("a contract is paid once, and only when delivered", function()
		local account = Ledger.new()
		local contract = delivered("a", LOCAL)
		expect.equal((Ledger.pay(account, contract) :: any).credits, 100)
		for _ = 1, 5 do
			expect.equal(Ledger.pay(account, contract), nil)
		end
		expect.equal(account.credits, 100)
		expect.equal(account.reputation, 1)
		expect.equal(Ledger.pay(account, ContractRules.new("b", LOCAL, 0)), nil)
		expect.equal(account.credits, 100)
	end)

	test("an upgrade costs its price once and never leaves a debt", function()
		local account = Ledger.new()
		expect.equal(Ledger.buy(account, "MK2"), "NOT_ENOUGH")
		expect.equal(Ledger.buy(account, "MK9"), "UNKNOWN")
		expect.equal(account.credits, 0)
		account.credits = 299
		expect.equal(Ledger.buy(account, "MK2"), "NOT_ENOUGH")
		account.credits = 640
		expect.equal(Ledger.buy(account, "MK2"), nil)
		expect.equal(Ledger.buy(account, "MK2"), "OWNED")
		expect.equal(account.credits, 340)
	end)

	test("the first upgrade is within three deliveries", function()
		local T = DeliveryConfig.Templates
		expect.truthy(T.LOCAL.credits + T.UPPER.credits + T.RETURN.credits >= DeliveryConfig.Upgrades.MK2.price)
		expect.truthy(T.UPPER.credits > T.LOCAL.credits and T.RETURN.credits > T.LOCAL.credits)
	end)

	test("the air bonus is limited, and nonsense counts as none", function()
		expect.near(GravityMotion.airAcceleration(60, 1.15), 69)
		expect.equal(GravityMotion.airAcceleration(60, nil), 60)
		expect.equal(GravityMotion.airAcceleration(60, "9"), 60)
		expect.equal(GravityMotion.airAcceleration(60, 0 / 0), 60)
		expect.equal(GravityMotion.airAcceleration(60, 0.2), 60)
		expect.equal(GravityMotion.airAcceleration(60, 1e9), 60 * GravityMotion.MAX_AIR_CONTROL)
		for _, upgrade in DeliveryConfig.Upgrades do
			local control = upgrade.motion.AirControl
			expect.truthy(control == nil or control > 1 and control <= GravityMotion.MAX_AIR_CONTROL)
		end
	end)

	test("every contract, terminal and upgrade is complete and has its texts", function()
		for id, template in DeliveryConfig.Templates do
			expect.equal(template.id, id)
			expect.truthy(DeliveryConfig.Terminals[template.origin] and DeliveryConfig.Terminals[template.destination])
			expect.truthy(table.find(DeliveryConfig.Terminals[template.origin].offers, id))
			expect.truthy(UptownStrings.has(`contract.{id}`) and UptownStrings.has(`contract.{id}.about`))
			expect.truthy(UptownStrings.has(`objective.deliver.{template.destination}`))
			expect.truthy(UptownStrings.has(`objective.pickup.{template.origin}`))
			if template.cargo.labelKey then
				expect.truthy(UptownStrings.has(template.cargo.labelKey))
			end
		end
		for id, terminal in DeliveryConfig.Terminals do
			expect.equal(terminal.id, id)
			expect.truthy(UptownStrings.has(`terminal.{id}`))
			expect.truthy(#terminal.offers == 0 or UptownStrings.has(`objective.next.{id}`))
			local found = 0
			for _, part in CollectionService:GetTagged(DeliveryConfig.TerminalTag) do
				found += if part:IsDescendantOf(workspace) and part:GetAttribute("Id") == id then 1 else 0
			end
			expect.equal(found, 1)
		end
		for id in DeliveryConfig.Upgrades do
			expect.truthy(UptownStrings.has(`gear.{id}`) and UptownStrings.has(`gear.{id}.about`))
		end
	end)

	test("a terminal only serves someone standing at it", function()
		for id in DeliveryConfig.Terminals do
			local point = (Terminals.getPart(id) :: BasePart).Position
			expect.equal(Terminals.at(point + Vector3.new(0, 3, 0)), id)
			expect.equal(Terminals.at(point + Vector3.new(0, 3, 30)), nil)
			expect.equal(Terminals.at(point + Vector3.new(0, 20, 0)), nil)
			expect.equal(Terminals.at(point + Vector3.new(0, -20, 0)), nil)
		end
	end)

	test("the server reaches a little further than the client, but never two counters at once", function()
		local roof = (Terminals.getPart("ROOF7_UPPER") :: BasePart).Position
		local landing = roof + Vector3.new(0, 10.6, 0) -- where the server saw a courier whose client had already landed
		expect.equal(Terminals.at(landing), nil)
		expect.equal(Terminals.at(landing, true), "ROOF7_UPPER")
		expect.equal(Terminals.at(roof + Vector3.new(0, 3, 9), true), nil)
		local from = (Terminals.getPart("DISPATCH_GROUND") :: BasePart).Position
		local to = (Terminals.getPart("MARA_GROUND") :: BasePart).Position
		expect.equal(Terminals.at((from + to) / 2 + Vector3.new(0, 3, 0), true), nil)
	end)

	test("every terminal stands where gravity is always DOWN, so no contract needs a wait to be accepted", function()
		for id in DeliveryConfig.Terminals do
			local point = (Terminals.getPart(id) :: BasePart).Position + Vector3.new(0, 3, 0)
			local stable = false
			for _, zone in CollectionService:GetTagged(GravityConfig.Tags.StableZone) do
				if zone:IsA("BasePart") and zone:IsDescendantOf(workspace) then
					stable = stable or ZoneRules.contains({ cframe = zone.CFrame, size = zone.Size }, point)
				end
			end
			expect.truthy(stable)
		end
	end)

	test("the objective always names a real target and a real text", function()
		local heights = { DISPATCH_GROUND = 0, MARA_GROUND = 0, ROOF7_UPPER = 60 }
		for templateId, template in DeliveryConfig.Templates do
			for _, status in { "ACCEPTED", "PICKED_UP", "IN_TRANSIT" } do
				for _, phase in { "DOWN", "UP" } do
					for _, height in { 3, 30, 63 } do
						for _, anchored in { true, false } do
							local objective = Objective.current({
								credits = 0, reputation = 0, deliveries = 0, upgrades = {}, deliveredInPhase = {},
								contract = { id = "x", templateId = templateId, status = status :: any },
							}, {
								terminalId = nil, nearestBoard = "DISPATCH_GROUND", height = height, heights = heights,
								phase = phase :: any, phaseId = 1, anchored = anchored,
							})
							expect.equal(objective.target, if status == "ACCEPTED" then template.origin else template.destination)
							expect.truthy(UptownStrings.has(objective.titleKey) and UptownStrings.has(objective.hintKey))
						end
					end
				end
			end
		end
	end)

	test("the action button offers what the counter can do", function()
		local function snapshot(contract: any): any
			return { credits = 0, reputation = 0, deliveries = 0, upgrades = {}, deliveredInPhase = {}, contract = contract }
		end
		expect.equal(Objective.action(snapshot(nil), nil), nil)
		expect.equal(Objective.action(snapshot(nil), "DISPATCH_GROUND"), "OPEN_BOARD")
		expect.equal(Objective.action(snapshot(nil), "MARA_GROUND"), nil)
		local back = { id = "x", templateId = "RETURN", status = "ACCEPTED" }
		expect.equal(Objective.action(snapshot(back), "ROOF7_UPPER"), "PICK_UP")
		back.status = "IN_TRANSIT"
		expect.equal(Objective.action(snapshot(back), "DISPATCH_GROUND"), "DELIVER")
		expect.equal(Objective.action(snapshot(back), "ROOF7_UPPER"), "OPEN_BOARD") -- to cancel it
	end)
end
