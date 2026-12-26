--!strict
-- Runs the GT-U02.A unit cases with the GT-001 runner. On the server during Play:
--   require(game.ServerStorage.UnitTestGTU02A.Run)()

local runner = game:GetService("ServerStorage").UnitTest.RunUnitTest:Clone()
runner.Parent = script.Parent -- the runner looks for Cases next to itself
return require(runner) :: any
