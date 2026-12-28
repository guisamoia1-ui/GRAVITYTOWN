--!strict
-- GT-U07-E2: the rule by which a tap counts as let fall by the engine. The real thing needs a real keyboard: see the QA.

return function(t: any)
	local KeyTap = require(game.StarterPlayer.StarterPlayerScripts.GravityLabClient.KeyTap)
	local test, expect = t.test, t.expect

	test("a press the action has spoken about is never handed on again", function()
		expect.equal(KeyTap.wasMissed(100, 101), false) -- as usual: the key first, the action a frame later
		expect.equal(KeyTap.wasMissed(100, 100), false)
		expect.equal(KeyTap.wasMissed(100, 99), false)
	end)

	test("a tap the action never spoke about is", function()
		expect.equal(KeyTap.wasMissed(100, -math.huge), true)
		expect.equal(KeyTap.wasMissed(100, 60), true) -- it spoke about an earlier one
	end)
end
