--!strict
-- Adrift: the floating cargo of the Bonded Stores (AdriftRules), as the server runs it. Each player has three crates of their own;
-- what they have brought back is kept for this visit, and the third one is written into their account as something found. A crate
-- on a back is a picture without weight: it carries itself. Whoever falls off the island, dies or leaves has lost nothing but the
-- way: the crate floats where it was.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AdriftRules = require(GravityTown.AdriftRules)
local CourierService = require(script.Parent.Parent.CourierService)
local Props = require(script.Parent.Parent.Field.Props)
local Discovery = require(script.Parent.Discovery)

local BACK = CFrame.new(0, 0.35, 1.75)
local SCALE = 0.72

type Work = { done: { boolean }, carrying: number?, rig: Model?, character: Model?, againAt: number }

local Adrift = {}

local works: { [Player]: Work } = {}

local function workOf(player: Player): Work
	local work = works[player]
	if work == nil then
		work = { done = { false, false, false }, carrying = nil, rig = nil, character = nil, againAt = 0 }
		works[player] = work
	end
	return work :: Work
end

local function letGo(player: Player, work: Work)
	if work.rig then
		work.rig:Destroy()
	end
	work.carrying, work.rig, work.character = nil, nil, nil
	if player.Parent == Players then
		CourierService.dress(player)
	end
end

local function step(player: Player, work: Work, now: number)
	local index = work.carrying
	if index == nil then
		if work.againAt > 0 and now >= work.againAt then
			work.done, work.againAt = { false, false, false }, 0
			CourierService.refresh(player)
		end
		return
	end
	local avatar = CourierService.avatarOf(player)
	local state = if avatar then avatar.root:GetAttribute("GT_State") else nil
	if avatar == nil or avatar.character ~= work.character or state == "RECOVERING" then
		letGo(player, work)
		CourierService.tell(player, "ADRIFT", { event = "LOST" })
		CourierService.refresh(player)
	elseif state == "GROUNDED" and AdriftRules.isDocked(avatar.root.Position) then
		letGo(player, work)
		work.done[index] = true
		local count, all = AdriftRules.count(work.done), #AdriftRules.Crates
		CourierService.tell(player, "ADRIFT", { event = if count < all then "BACK" else "DONE", count = count, all = all })
		if count == all then
			work.againAt = now + AdriftRules.AGAIN
			local account = CourierService.accountOf(player)
			if account then
				Discovery.found(player, account, AdriftRules.ID, "FIND")
			end
		end
		CourierService.refresh(player)
	end
end

function Adrift.start()
	CourierService.register("ADRIFT", function(player, avatar, id, account)
		local work = workOf(player)
		if id == "LEAVE" then
			if work.carrying == nil then
				return "NOT_READY"
			end
			letGo(player, work)
			CourierService.refresh(player)
			return nil
		end
		local index = AdriftRules.crateAt(avatar.root.Position, work.done)
		if index == nil or tostring(index) ~= id then
			return "WRONG_PLACE"
		elseif not CourierService.isFree(player) or work.carrying then
			return "BUSY"
		elseif avatar.root:GetAttribute("GT_State") ~= "GROUNDED" or not Discovery.mayExplore(account) then
			return "NOT_READY"
		end
		work.carrying, work.character = index, avatar.character
		work.rig = Props.hang(avatar.character, "FloatCrate", "UpperTorso", BACK, SCALE)
		CourierService.tell(player, "ADRIFT", { event = "TAKEN" })
		CourierService.refresh(player)
		return nil
	end)
	CourierService.hook("busy", function(player: Player): string?
		local work = works[player]
		return if work and work.carrying then "ADRIFT" else nil
	end)
	CourierService.addState("adrift", function(player)
		local work = works[player]
		if work == nil or (work.carrying == nil and AdriftRules.count(work.done) == 0) then
			return nil
		end
		return { done = work.done, carrying = work.carrying }
	end)
	CourierService.hook("left", function(player: Player)
		local work = works[player]
		if work then
			letGo(player, work)
			works[player] = nil
		end
	end)
	RunService.PostSimulation:Connect(function()
		local now = time()
		for player, work in table.clone(works) do
			step(player, work, now)
		end
	end)
end

return Adrift
