--!strict
-- The suites of GT-001, GT-002 and GT-U01 read the ordinary objectives from the HUD and steer from the first second.
-- They stay exactly as they were approved: for them, and only for them, the first shift starts skipped, as a player can
-- choose in the menu. The suite of GT-004-U plays with the shift.

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

-- And no suite but the one of the choice is asked for a side of the city: `faction` of the test says which, or the ward
-- it is about; Uptown when neither does.

local OLDER = { GT001 = true, GT002LOOP = true, GT002ART = true, GTU01 = true, WARD = true }

local ok, args = pcall(function()
	return game:GetService("StudioTestService"):GetTestArgs()
end)
local CityMap = require(game:GetService("ReplicatedStorage"):WaitForChild("GravityTown"):WaitForChild("CityMap"))
if ok and type(args) == "table" and args.suite and args.faction ~= "ASK" then
	game:GetService("ServerStorage"):WaitForChild("GravityLabDev"):SetAttribute("Faction", args.faction or CityMap.regionOf(args.ward) or "UPTOWN")
end
-- A new courier plays the Courier's Trial before the choice; a suite asks for it with `trial = true`.
if ok and type(args) == "table" and args.suite and not args.trial then
	game:GetService("ServerStorage"):WaitForChild("GravityLabDev"):SetAttribute("Trial", false)
end
if ok and type(args) == "table" and OLDER[args.suite] then
	game:GetService("ReplicatedStorage"):WaitForChild("GravityTown"):SetAttribute("FirstShift", false)
end
