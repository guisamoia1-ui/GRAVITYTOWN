--!strict
-- The Gravity Index and what an encounter asks for: earned by what somebody did, and never one sum against one number.

return function(t: any)
	local GravityTown = game.ReplicatedStorage.GravityTown
	local EncounterRules = require(GravityTown.EncounterRules)
	local Preparation = require(GravityTown.Preparation)
	local test, expect = t.test, t.expect

	local function axes(force: number, control: number, endurance: number): any
		return { force = force, control = control, endurance = endurance, index = math.floor(force * 0.35 + control * 0.4 + endurance * 0.25 + 0.5) }
	end

	test("a newcomer starts low, and only deeds raise it", function()
		local new = Preparation.of({ flags = {}, upgrades = {}, deliveries = 0 })
		expect.equal(new.control, 0)
		expect.equal(new.index, 12)
		local before = new.index
		local flags: { [string]: number } = {}
		for _, deed in { "asc.dash", "asc.hook", "tr.flight.runs", "tr.flight.clean", "tr.vectors.runs", "tr.vectors.clean", "asc.saved", "fight.driftling", "fight.guardian.solo", "fight.guardian.team" } do
			flags[deed] = 1
			local now = Preparation.of({ flags = flags, upgrades = {}, deliveries = 0 }).index
			expect.truthy(now >= before)
			before = now
		end
		expect.truthy(before > 40)
	end)

	test("nothing goes over the top, however often it is done", function()
		local flags = {
			["asc.step"] = 7, ["asc.dash"] = 1, ["asc.hook"] = 1, ["asc.saved"] = 900, ["tr.flight.runs"] = 900, ["tr.flight.clean"] = 900, ["tr.vectors.runs"] = 900,
			["tr.vectors.clean"] = 900, ["orbit.mk1"] = 1, ["fight.driftling"] = 900, ["fight.guardian.solo"] = 900, ["fight.guardian.team"] = 900,
		}
		local most = Preparation.of({ flags = flags, upgrades = { A = true, B = true, C = true, D = true, E = true, F = true }, deliveries = 900 })
		expect.equal(math.max(most.force, most.control, most.endurance) <= 100, true)
		expect.equal(most.index <= 100, true)
		expect.near(Preparation.strike(axes(100, 0, 0)), 1.4, 1e-9)
		expect.near(Preparation.guard(axes(0, 0, 100)), 0.65, 1e-9)
	end)

	test("the same index does not mean the same readiness", function()
		local fit, lopsided = axes(38, 45, 28), axes(100, 10, 0)
		expect.truthy(lopsided.index >= fit.index)
		expect.equal(EncounterRules.read("GUARDIAN", { fit }).band, "READY")
		local reading = EncounterRules.read("GUARDIAN", { lopsided })
		expect.equal(reading.band, "PREPARE")
		expect.equal(reading.advice, "endurance")
	end)

	test("a crowd of the unprepared does not add up to a team", function()
		local weak = axes(20, 10, 20)
		for count = 1, 4 do
			local team = table.create(count, weak)
			local reading = EncounterRules.read("GUARDIAN", team)
			expect.equal(reading.band, "PREPARE")
			expect.equal(#reading.members, count)
		end
	end)

	test("one who still learns is welcome in a team that can carry it", function()
		local strong, learner = axes(60, 60, 50), axes(20, 10, 20)
		expect.equal(EncounterRules.read("GUARDIAN", { learner }).band, "PREPARE")
		local pair = EncounterRules.read("GUARDIAN", { strong, learner })
		expect.equal(pair.band, "READY")
		expect.equal(pair.members[2].band, "PREPARE")
		expect.equal(EncounterRules.read("GUARDIAN", { strong, learner, learner }).band, "PREPARE")
	end)

	test("what is not known is said so", function()
		expect.equal(EncounterRules.read("GUARDIAN", { axes(90, 90, 90), false }).band, "UNKNOWN")
	end)

	test("a bigger team meets a bigger guardian, and less of it each", function()
		local last = EncounterRules.versionFor("GUARDIAN", 1)
		for count = 2, 4 do
			local now = EncounterRules.versionFor("GUARDIAN", count)
			expect.truthy(now.health > last.health)
			expect.truthy(now.health / count < last.health / math.max(count - 1, 1))
			last = now
		end
	end)

	test("a part is earned by striking, drawing or helping, not by standing there", function()
		local function part(dealt: number, dodges: number, helps: number): any
			return { dealt = dealt, dodges = dodges, helps = helps, downs = 0 }
		end
		expect.equal(EncounterRules.tookPart(part(0, 0, 0), 1550, 2), false)
		expect.equal(EncounterRules.tookPart(part(40, 1, 0), 1550, 2), false)
		expect.equal(EncounterRules.tookPart(part(200, 0, 0), 1550, 2), true)
		expect.equal(EncounterRules.tookPart(part(0, 2, 0), 1550, 2), true)
		expect.equal(EncounterRules.tookPart(part(0, 0, 1), 1550, 2), true)
	end)

	test("alone it is lost at the third fall, together when nobody stands", function()
		expect.equal(EncounterRules.isLost(1, 0, 2), false)
		expect.equal(EncounterRules.isLost(1, 0, 3), true)
		expect.equal(EncounterRules.isLost(2, 1, 5), false)
		expect.equal(EncounterRules.isLost(2, 0, 1), true)
	end)
end
