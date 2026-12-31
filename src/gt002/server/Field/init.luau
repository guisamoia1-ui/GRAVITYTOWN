--!strict
-- Field: the work beyond the counters. Each module is one kind of it and knows only CourierService, which stays the only
-- writer of contracts, money and gear. All of it lives in the memory of this server: whoever leaves or dies ends their
-- part of it, and nothing of it is saved but what was paid.

local RunService = game:GetService("RunService")

local Crew = require(script.Crew)
local FreightLift = require(script.FreightLift)
local Invites = require(script.Invites)
local Operation = require(script.Operation)
local Rescue = require(script.Rescue)
local SalvageYard = require(script.SalvageYard)

local Realm = require(game:GetService("ReplicatedStorage"):WaitForChild("GravityTown").Realm)

local TICK = 0.1

local Field = {}

function Field.start()
	if not Realm.Divide then
		return -- its places lie in The Divide, which this world does not have
	end
	Invites.start()
	Rescue.start()
	Crew.start()
	FreightLift.start()
	SalvageYard.start()
	Operation.start()
	local nextTick = 0
	RunService.PostSimulation:Connect(function()
		local now = time()
		Rescue.watch()
		FreightLift.step(now)
		if now >= nextTick then
			nextTick = now + TICK
			Invites.step(now)
			Rescue.step(now)
			Crew.step(now)
			SalvageYard.step(now)
			Operation.step(now)
		end
	end)
	require(script.Parent.CourierService).hook("left", function(player: Player)
		Invites.forget(player)
	end)
end

return Field
