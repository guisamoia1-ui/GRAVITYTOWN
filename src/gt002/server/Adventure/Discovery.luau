--!strict
-- Discovery: writes down what somebody has found on Gravity Town (ExplorationRules), and runs the way over the roofs of the
-- west. It looks twice a second where every avatar is that the server simulates; a client can only ask to look at the old
-- map in the gallery or to read a stone, and the server looks where it stands. Nothing here pays credits or makes anybody
-- stronger.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local AscensionRules = require(GravityTown.AscensionRules)
local ExplorationRules = require(GravityTown.ExplorationRules)
local CourierService = require(script.Parent.Parent.CourierService)
local ProfileService = require(script.Parent.Parent.Profile.ProfileService)

local LOOK_SECONDS = 0.5
local STAY_LOOKS = 2 -- so many looks in a row on a square: nobody finds one by falling past it
local LESSONS = 2 -- the first steps of the Ascension come first
local HOOK_MEMORY = 1.1

type Run = { mark: number, till: number, begunAt: number, character: Model }
type Watch = { place: string?, looks: number, ledgeAt: number, run: Run? }

local Discovery = {}

local watches: { [Player]: Watch } = {}

local function watchOf(player: Player): Watch
	local watch = watches[player]
	if watch == nil then
		watch = { place = nil, looks = 0, ledgeAt = -math.huge, run = nil }
		watches[player] = watch
	end
	return watch :: Watch
end

local function found(player: Player, account: any, id: string, group: string, more: { [string]: any }?)
	if not ExplorationRules.note(account.flags, id) then
		return
	end
	ProfileService.changed(player, true)
	local count, all = ExplorationRules.count(account.flags, group)
	local data: { [string]: any } = { id = id, group = group, count = count, all = all }
	for name, value in more or {} do
		data[name] = value
	end
	CourierService.tell(player, "FOUND", data)
	CourierService.refresh(player)
end
Discovery.found = found

local function mayExplore(account: any): boolean
	return AscensionRules.count(account.flags) >= LESSONS or AscensionRules.isVeteran(account.flags, account.deliveries)
end
Discovery.mayExplore = mayExplore

local function look(player: Player)
	local account, avatar = CourierService.accountOf(player), CourierService.avatarOf(player)
	if account == nil or avatar == nil or not mayExplore(account) then
		return
	end
	local watch, place = watchOf(player), ExplorationRules.placeAt(avatar.root.Position)
	local id = if place then place.id else nil
	watch.looks = if id ~= nil and id == watch.place then watch.looks + 1 else 1
	watch.place = id
	if id and watch.looks >= STAY_LOOKS then
		found(player, account, id, "PLACE")
	end
end

-- The roofs: whoever hooks up to the first mark has begun, and has until `till` for the others, in their order.
local function runRoofs(player: Player, now: number)
	local avatar = CourierService.avatarOf(player)
	if avatar == nil then
		return
	end
	local roof, watch = ExplorationRules.Roof, watchOf(player)
	local root, run = avatar.root, watch.run
	local state = root:GetAttribute("GT_State")
	if state == "LEDGE" then
		watch.ledgeAt = now
	end
	if run and (run.character ~= avatar.character or now > run.till or state == "RECOVERING") then
		watch.run = nil
		if run.character == avatar.character then
			CourierService.tell(player, "ROOF", { event = "LATE" })
		end
		CourierService.refresh(player)
		return
	end
	local index = if run then run.mark else 1
	if (root.Position - roof.marks[index].at).Magnitude > 12 then
		return
	end
	local doing = { position = root.Position, dashing = false, standing = state == "GROUNDED", hooked = now - watch.ledgeAt <= HOOK_MEMORY }
	if not AscensionRules.takes(roof.marks[index], doing) then
		return
	end
	local account = CourierService.accountOf(player)
	if account == nil or not mayExplore(account) then
		return
	elseif run == nil then
		watch.run = { mark = 2, till = now + roof.seconds, begunAt = now, character = avatar.character }
		CourierService.tell(player, "ROOF", { event = "START" })
	elseif index < #roof.marks then
		run.mark += 1
		CourierService.tell(player, "ROOF", { event = "MARK", mark = index })
	else
		watch.run = nil
		CourierService.tell(player, "ROOF", { event = "DONE", seconds = now - run.begunAt })
		found(player, account, roof.id, "FIND")
	end
	CourierService.refresh(player)
end

function Discovery.start()
	CourierService.register("READ_MAP", function(player, avatar, id, account)
		if id ~= "STARMAP" then
			return "UNKNOWN"
		elseif (avatar.root.Position - ExplorationRules.StarMap.at).Magnitude > ExplorationRules.StarMap.reach + 2 then
			return "WRONG_PLACE"
		end
		CourierService.tell(player, "LOOKED", { id = id })
		found(player, account, id, "FIND")
		return nil
	end)
	-- A stone is read by whoever stands at it: on its floor, or on its ceiling when they fall UP. Reading it again only says
	-- its words again.
	CourierService.register("READ_STONE", function(player, avatar, id, account)
		local at = ExplorationRules.stoneAt(avatar.root.Position)
		if at == nil or at.id ~= id then
			return "WRONG_PLACE"
		elseif avatar.root:GetAttribute("GT_State") ~= "GROUNDED" then
			return "NOT_READY"
		elseif not mayExplore(account) then
			return "NOT_READY"
		end
		CourierService.tell(player, "LOOKED", { id = id })
		found(player, account, id, "STONE")
		return nil
	end)
	-- A page on its stand, in a place of its own.
	CourierService.register("READ_FIND", function(player, avatar, id, account)
		local at = ExplorationRules.findAt(avatar.root.Position)
		if at == nil or at.id ~= id then
			return "WRONG_PLACE"
		elseif avatar.root:GetAttribute("GT_State") ~= "GROUNDED" or not mayExplore(account) then
			return "NOT_READY"
		end
		CourierService.tell(player, "LOOKED", { id = id })
		found(player, account, id, "FIND")
		return nil
	end)
	CourierService.register("ROOF", function(player, _, id)
		local watch = watchOf(player)
		if id == "STOP" and watch.run then
			watch.run = nil
			CourierService.refresh(player)
		end
		return nil
	end)
	CourierService.addState("roof", function(player)
		local watch = watches[player]
		local run = if watch then watch.run else nil
		return if run then { mark = run.mark, till = run.till + workspace:GetServerTimeNow() - time() } else nil
	end)
	Players.PlayerRemoving:Connect(function(player)
		watches[player] = nil
	end)
	local due = 0
	RunService.PostSimulation:Connect(function(deltaTime)
		due -= deltaTime
		local looks, now = due <= 0, time()
		due = if looks then LOOK_SECONDS else due
		for _, player in Players:GetPlayers() do
			runRoofs(player, now)
			if looks then
				look(player)
			end
		end
	end)
end

return Discovery
