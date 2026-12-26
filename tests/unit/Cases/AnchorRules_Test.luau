--!strict
-- Contract: range, line of sight and explicit rejection (GT-001 step 4, TESTING.md G05).
return function(t: any)
	local AnchorRules = require(game.ReplicatedStorage.GravityLab.AnchorRules)
	local test, expect = t.test, t.expect

	local near = { id = "NEAR", position = Vector3.new(5, 0, 0) }
	local far = { id = "FAR", position = Vector3.new(9, 0, 0) }
	local function clear()
		return true
	end

	test("picks the nearest anchor in range, in any list order", function()
		expect.equal((AnchorRules.select(Vector3.zero, { far, near }, 12, clear) :: any).id, "NEAR")
		expect.equal((AnchorRules.select(Vector3.zero, { near, far }, 12, clear) :: any).id, "NEAR")
	end)

	test("range is inclusive, and just beyond it is refused", function()
		expect.equal((AnchorRules.select(Vector3.zero, { near }, 5, clear) :: any).id, "NEAR")
		local anchor, reason = AnchorRules.select(Vector3.zero, { near }, 4.99, clear)
		expect.equal(anchor, nil)
		expect.equal(reason, "NO_TARGET")
	end)

	test("a blocked anchor is refused with its own reason", function()
		local anchor, reason = AnchorRules.select(Vector3.zero, { near }, 12, function()
			return false
		end)
		expect.equal(anchor, nil)
		expect.equal(reason, "BLOCKED")
	end)

	test("a visible anchor wins over a nearer blocked one", function()
		local anchor = AnchorRules.select(Vector3.zero, { near, far }, 12, function(_, candidate)
			return candidate.id == "FAR"
		end)
		expect.equal((anchor :: any).id, "FAR")
	end)

	test("no anchors, or a broken position, is a refusal and not an error", function()
		expect.equal(select(2, AnchorRules.select(Vector3.zero, {}, 12, clear)), "NO_TARGET")
		local nan = Vector3.new(0 / 0, 0, 0)
		expect.equal(select(2, AnchorRules.select(nan, { near }, 12, clear)), "NO_TARGET")
	end)

	test("the hold point is on the line to the anchor and never pushes away", function()
		local hold = AnchorRules.holdPoint(Vector3.new(10, 0, 0), Vector3.zero, 3.5)
		expect.near((hold - Vector3.new(3.5, 0, 0)).Magnitude, 0, 1e-4)
		local close = Vector3.new(1, 0, 0)
		expect.equal(AnchorRules.holdPoint(close, Vector3.zero, 3.5), close)
		expect.equal(AnchorRules.holdPoint(Vector3.zero, Vector3.zero, 3.5), Vector3.zero)
	end)
end
