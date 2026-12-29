--!strict
-- Runs the GT-B01 (build T1) unit cases with the GT-001 runner. On the server during Play:
--   require(game.ServerStorage.UnitTestGTB.Run)()

local runner = game:GetService("ServerStorage").UnitTest.RunUnitTest:Clone()
runner.Parent = script.Parent -- the runner looks for Cases next to itself
return require(runner) :: any
