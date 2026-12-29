--!strict
-- GravityTownClient: the GT-002 displays. They only READ state and send requests; nothing here decides anything.
-- The courier's HUD starts first and never waits for the art.

local CameraWalls = require(script.CameraWalls)
local ChoiceScreen = require(script.ChoiceScreen)
local Courier = require(script.Courier)
local CourierHud = require(script.CourierHud)
local GearLook = require(script.GearLook)
local GravityBoards = require(script.GravityBoards)
local LookControl = require(script.LookControl)
local QaLabels = require(script.QaLabels)
local Quality = require(script.Quality)
local QuestMarks = require(script.QuestMarks)
local ShiftGuide = require(script.ShiftGuide)
local TowerClock = require(script.TowerClock)
local Townsfolk = require(script.Townsfolk)
local UptownArt = require(script.UptownArt)
local UptownLife = require(script.UptownLife)
local UptownSignals = require(script.UptownSignals)
local UptownSigns = require(script.UptownSigns)
local WardArt = require(script.WardArt)

require(game:GetService("ReplicatedStorage"):WaitForChild("GravityTown"):WaitForChild("Atlas")).applyLimits() -- the same volumes as on the server
Courier.start()
ChoiceScreen.start()
Quality.start()
CourierHud.start()
CameraWalls.start()
UptownSigns.start()
GravityBoards.start()
QaLabels.start()
LookControl.start()
UptownLife.start()
UptownSignals.start()
TowerClock.start()
Townsfolk.start()
UptownArt.start()
GearLook.start()
WardArt.start()
ShiftGuide.start()
QuestMarks.start()

-- Drawing the town takes frame time that says nothing about showing it, so the measuring starts a little later.
task.spawn(function()
	while not UptownArt.isReady() do
		task.wait(0.5)
	end
	task.wait(3)
	Quality.measure()
end)
