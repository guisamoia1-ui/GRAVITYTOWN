--!strict
-- When the doves of the squares are up, and when they come down again.

return function(t: any)
	local Birds = require(game.StarterPlayer.StarterPlayerScripts.GravityTownClient.Birds)
	local test, expect = t.test, t.expect

	test("doves leave for somebody who comes close, and before every turn", function()
		expect.equal(Birds.leaves(40, "DOWN", 30), false)
		expect.equal(Birds.leaves(5, "DOWN", 30), true)
		expect.equal(Birds.leaves(40, "DOWN", 5), true)
		expect.equal(Birds.leaves(40, "UP", 50), true)
	end)

	test("they come down when it is calm, never into the next turn", function()
		expect.equal(Birds.returns(40, "DOWN", 50, 12), true)
		expect.equal(Birds.returns(40, "DOWN", 50, 2), false)
		expect.equal(Birds.returns(14, "DOWN", 50, 12), false)
		expect.equal(Birds.returns(40, "UP", 50, 12), false)
		expect.equal(Birds.returns(40, "DOWN", 10, 12), false)
		-- what brings them down does not send them up again at once
		expect.equal(Birds.leaves(Birds.CALM + 1, "DOWN", Birds.AHEAD + 7), false)
	end)
end
