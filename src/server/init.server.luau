--!strict
-- GravityLabServer: starts the server side in a fixed order. Clock first, then props, then the simulation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")

local GravityService = require(script.GravityService)
local PropService = require(script.PropService)
local Simulation = require(GravityLab.Simulation)

GravityService.start()
PropService.start()
Simulation.start()
