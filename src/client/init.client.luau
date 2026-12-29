--!strict
-- GravityLabClient: starts prediction, then the displays. Displays only READ state; they never change it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")

local AnchorHighlight = require(script.AnchorHighlight)
local HookSight = require(script.HookSight)
local HudController = require(script.HudController)
local PressLatch = require(script.PressLatch)
local SyncGate = require(script.SyncGate)
local WorldLabels = require(script.WorldLabels)
local Simulation = require(GravityLab:WaitForChild("Simulation"))

SyncGate.start()
Simulation.start()
task.spawn(PressLatch.start)
WorldLabels.start()
AnchorHighlight.start()
HookSight.start()
HudController.start()
