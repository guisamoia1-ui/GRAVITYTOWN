--!strict
-- GravityTownClient: GT-002 art and displays. They only READ state, like the GT-001 ones.

local GravityBoards = require(script.GravityBoards)
local UptownArt = require(script.UptownArt)
local UptownSigns = require(script.UptownSigns)

UptownSigns.start()
GravityBoards.start()
UptownArt.start()
