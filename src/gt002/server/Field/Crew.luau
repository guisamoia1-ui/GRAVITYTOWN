--!strict
-- Crew: the great cargo of The Divide, for two couriers of any side, or for one with more time. CrewRules says what may
-- happen; this module says what the server saw, shows it and pays. A crew ends with its last member and leaves nothing
-- behind: no cargo on a back, no weight, no invitation, no closed counter.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown.Atlas)
local CityMap = require(GravityTown.CityMap)
local CrewRules = require(GravityTown.CrewRules)
local FieldConfig = require(GravityTown.FieldConfig)
local Regions = require(GravityTown.Regions)
local Spots = require(GravityTown.Spots)
local Terminals = require(GravityTown.Terminals)
local CourierService = require(script.Parent.Parent.CourierService)
local Invites = require(script.Parent.Invites)
local Props = require(script.Parent.Props)

local CREW = FieldConfig.Crew
local REACH = FieldConfig.HAND_STUDS + FieldConfig.SLACK_STUDS
local LIFTED = Vector3.new(0, 1.3, 0)

type Work = { crew: CrewRules.Crew, prop: Part?, rig: Model? }

local Crew = {}

local works: { [string]: Work } = {}
local workOf: { [Player]: Work } = {}
local players: { [string]: Player } = {} -- by member key

local function keyOf(player: Player): string
	return tostring(player.UserId)
end

local function membersOf(work: Work): { Player }
	local list = {}
	for _, key in { work.crew.carrier, work.crew.helper :: any } do
		if key and players[key] then
			table.insert(list, players[key])
		end
	end
	return list
end

local function tellAll(work: Work, key: string)
	for _, player in membersOf(work) do
		CourierService.tell(player, "FIELD", { key = key })
	end
end

local function restPoint(crew: CrewRules.Crew): Vector3
	return Spots.get(crew.posts[#crew.posts] or CREW.Start) or Vector3.zero
end

-- Puts the cargo where the state says it is: on the carrier's back, or at the last post.
local function show(work: Work)
	local crew = work.crew
	if work.rig then
		work.rig:Destroy()
		work.rig = nil
	end
	if work.prop then
		work.prop:Destroy()
		work.prop = nil
	end
	local carrier = players[crew.carrier]
	local avatar = if carrier then CourierService.avatarOf(carrier) else nil
	if crew.state == "CARRIED" and avatar then
		work.rig = Props.great(avatar.character)
	elseif crew.state == "LOOSE" or crew.state == "INVITED" then
		work.prop = Props.new("GreatCargo", CFrame.new(restPoint(crew) + LIFTED), Vector3.new(3, 2.4, 2.4), Color3.fromRGB(124, 52, 48), { Scale = 0.55, Beacon = true })
	end
	for _, player in membersOf(work) do
		CourierService.dress(player)
		CourierService.refresh(player)
	end
end

local function forget(work: Work)
	works[work.crew.id] = nil
	Invites.close(work.crew.id)
	local members = membersOf(work)
	for _, player in members do
		workOf[player] = nil
	end
	show(work) -- of a crew that is over there is nothing to show
	for _, player in members do
		CourierService.dress(player)
		CourierService.refresh(player)
	end
end

local function fail(work: Work)
	tellAll(work, `crew.{work.crew.reason}`)
	forget(work)
end

local function leave(player: Player)
	local work = workOf[player]
	if work == nil then
		return
	end
	workOf[player] = nil
	CrewRules.leave(work.crew, keyOf(player))
	if CrewRules.isOpen(work.crew) then
		tellAll(work, "crew.alone")
		show(work)
	else
		forget(work)
	end
	CourierService.dress(player)
	CourierService.refresh(player)
end

local function isNear(member: string, post: string): boolean
	local player = players[member]
	local avatar = if player then CourierService.avatarOf(player) else nil
	return avatar ~= nil and Spots.isAt(avatar.root.Position, Spots.get(post), CREW.Together)
end

function Crew.step(now: number)
	for _, work in table.clone(works) do
		local crew = work.crew
		if crew.state == "CARRIED" then
			local carrier = players[crew.carrier]
			local avatar = if carrier then CourierService.avatarOf(carrier) else nil
			-- The rig goes with its avatar: whoever died, was replaced or went back to safety carries nothing any more.
			if avatar == nil or avatar.root:GetAttribute("GT_State") == "RECOVERING" or work.rig == nil or not work.rig:IsDescendantOf(avatar.character) then
				CrewRules.drop(crew)
				if CrewRules.isOpen(crew) then
					tellAll(work, "crew.dropped")
					show(work)
				else
					fail(work)
					continue
				end
			end
		end
		local event = CrewRules.step(crew, now, isNear)
		if event == "FAILED" then
			fail(work)
		elseif event then
			tellAll(work, if event == "HELD" then "crew.held" else "crew.let_go")
			for _, player in membersOf(work) do
				CourierService.refresh(player)
			end
		end
	end
end

local function begin(player: Player, alone: boolean): Work
	local crew = CrewRules.new(HttpService:GenerateGUID(false), keyOf(player), alone, time(), os.time())
	local work: Work = { crew = crew, prop = nil, rig = nil }
	works[crew.id], workOf[player], players[crew.carrier] = work, work, player
	show(work)
	return work
end

function Crew.start()
	CourierService.hook("left", function(player: Player)
		leave(player)
		players[keyOf(player)] = nil
	end)
	CourierService.hook("busy", function(player: Player): string?
		return if workOf[player] then "IN_CREW" else nil
	end)
	CourierService.hook("motion", function(player: Player)
		local work = workOf[player]
		return if work and work.crew.state == "CARRIED" and work.crew.carrier == keyOf(player) then "HEAVY" else nil
	end)
	CourierService.addState("crew", function(player)
		local work = workOf[player]
		if work == nil then
			return nil
		end
		local crew, shift = work.crew, workspace:GetServerTimeNow() - time()
		local other = if crew.helper then players[if crew.carrier == keyOf(player) then crew.helper else crew.carrier] else nil
		return {
			id = crew.id,
			state = crew.state,
			role = if crew.helper == nil then "ALONE" elseif crew.carrier == keyOf(player) then "CARRIER" else "STEADY",
			partner = if other then other.DisplayName else nil,
			partnerId = if other then other.UserId else nil,
			post = #crew.posts,
			posts = CrewRules.nextPosts(crew),
			rest = restPoint(crew),
			till = crew.deadline + shift,
			heldTill = if crew.held then crew.held.till + shift else nil,
			drops = CREW.MaxDrops - crew.drops,
		}
	end)

	CourierService.register("CREW_START", function(player, avatar, how)
		if how ~= "TOGETHER" and how ~= "ALONE" then
			return "UNKNOWN"
		elseif not CourierService.isFree(player) then
			return "BUSY"
		elseif not Spots.isAt(avatar.root.Position, Spots.get(CREW.Start), REACH) then
			return "WRONG_PLACE"
		elseif not CourierService.mayEarn(player, "GREAT_CARGO") then
			return "RESTING"
		elseif how == "ALONE" then
			begin(player, true)
			return nil
		end
		local helpers = Invites.candidates(player, function(other, position)
			local ward = Atlas.wardAt(position)
			return ward ~= nil and CityMap.regionOf(ward) == Regions.NEUTRAL and CourierService.mayEarn(other, "GREAT_CARGO")
		end)
		if helpers[1] == nil then
			return "NOBODY"
		end
		local work = begin(player, false)
		Invites.send(work.crew.id, "GREAT_CARGO", player, helpers, FieldConfig.INVITE_SECONDS, {}, function(helper)
			if not CourierService.mayEarn(helper, "GREAT_CARGO") then
				return "RESTING"
			elseif not CrewRules.join(work.crew, keyOf(helper), time()) then
				return "GONE"
			end
			workOf[helper], players[keyOf(helper)] = work, helper
			tellAll(work, "crew.together")
			show(work)
			return nil
		end)
		return nil
	end)
	-- Nobody has come yet and the first one does not want to wait.
	CourierService.register("CREW_ALONE", function(player)
		local work = workOf[player]
		if work == nil or not CrewRules.alone(work.crew, keyOf(player), time()) then
			return "GONE"
		end
		Invites.close(work.crew.id)
		show(work)
		return nil
	end)
	CourierService.register("CREW_TAKE", function(player, avatar)
		local work = workOf[player]
		if work == nil then
			return "GONE"
		elseif not Spots.isAt(avatar.root.Position, restPoint(work.crew), REACH) then
			return "WRONG_PLACE"
		elseif not CrewRules.take(work.crew, keyOf(player)) then
			return "NOT_READY"
		end
		show(work)
		return nil
	end)
	CourierService.register("CREW_HOLD", function(player, avatar, post)
		local work = workOf[player]
		if work == nil then
			return "GONE"
		elseif not Spots.isAt(avatar.root.Position, Spots.get(post), REACH) or not isNear(work.crew.carrier, post) then
			return "WRONG_PLACE"
		elseif not CrewRules.hold(work.crew, keyOf(player), post, time()) then
			return "NOT_READY"
		end
		for _, member in membersOf(work) do
			CourierService.refresh(member)
		end
		return nil
	end)
	CourierService.register("CREW_DELIVER", function(player, avatar)
		local work = workOf[player]
		if work == nil then
			return "GONE"
		elseif Terminals.at(avatar.root.Position, true) ~= CREW.End then
			return "WRONG_PLACE"
		elseif not CrewRules.deliver(work.crew, keyOf(player)) then
			return "NOT_READY"
		end
		local crew = work.crew
		local members = membersOf(work)
		forget(work)
		-- Each member is paid by themselves, in their own profile: one that is not there any more takes nothing from the other.
		for _, member in members do
			local kind = CrewRules.earned(crew, keyOf(member))
			if kind then
				CourierService.award(member, kind, crew.id, crew.startedAt)
			elseif member.Parent == Players then
				CourierService.tell(member, "FIELD", { key = "crew.unpaid" })
			end
		end
		return nil
	end)
	CourierService.register("CREW_LEAVE", function(player)
		leave(player)
		return nil
	end)
end

return Crew
