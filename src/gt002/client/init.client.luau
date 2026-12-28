--!strict
-- GravityTownClient: the GT-002 displays. They only READ state and send requests; nothing here decides anything.
-- The courier's HUD starts first and never waits for the art.

local CameraWalls = require(script.CameraWalls)
local Courier = require(script.Courier)
local CourierHud = require(script.CourierHud)
local GravityBoards = require(script.GravityBoards)
local QaLabels = require(script.QaLabels)
local TowerClock = require(script.TowerClock)
local Townsfolk = require(script.Townsfolk)
local UptownArt = require(script.UptownArt)
local UptownLife = require(script.UptownLife)
local UptownSigns = require(script.UptownSigns)

Courier.start()
CourierHud.start()
CameraWalls.start()
UptownSigns.start()
GravityBoards.start()
QaLabels.start()
UptownLife.start()
TowerClock.start()
Townsfolk.start()
UptownArt.start()
