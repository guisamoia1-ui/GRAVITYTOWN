--!strict
-- Runs the GT-U01 unit cases with the GT-001 runner. On the server during Play:
--   require(game.ServerStorage.UnitTestGTU01.Run)()

local runner = game:GetService("ServerStorage").UnitTest.RunUnitTest:Clone()
runner.Parent = script.Parent -- the runner looks for Cases next to itself
return require(runner) :: any
