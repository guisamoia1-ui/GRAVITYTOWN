--!strict
-- Carry: bringing somebody home on the back (RescueRules). The server knows who carries whom; the person is a picture
-- without weight on the avatar, and what they weigh is said to the movement like a heavy cargo. Whoever falls keeps them,
-- whoever dies finds them where both last stood on firm ground, and whoever leaves gives them back to the ruin.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local WorldRegistry = require(ReplicatedStorage:WaitForChild("GravityLab").WorldRegistry)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local RescueRules = require(GravityTown.RescueRules)
local CourierService = require(script.Parent.Parent.CourierService)
local Props = require(script.Parent.Parent.Field.Props)

local BACK = CFrame.new(2.15, 0.95, 0.75) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(0, math.rad(90), 0) -- across both shoulders: feet of the person, seen from the chest
local SAFE_EVERY = 0.5
local PLAIN = Color3.fromRGB(150, 120, 90)

type Someone = {
	place: RescueRules.Place,
	at: Vector3, -- where they wait
	prop: Part?,
	bearer: Player?,
	rig: Model?,
	character: Model?,
	safe: Vector3, -- the last firm ground both were on
	safeAt: number,
	mine: Player?, -- waits for this one first
	till: number, -- 0: at home; otherwise something happens then
}

local Carry = {}

local people: { [string]: Someone } = {}
local saved: { [Player]: number } = {} -- count of this visit
local savedHandlers: { (player: Player) -> () } = {}

function Carry.onSaved(handler: (player: Player) -> ())
	table.insert(savedHandlers, handler)
end

local function carriedBy(player: Player): Someone?
	for _, one in people do
		if one.bearer == player then
			return one
		end
	end
	return nil
end

function Carry.isCarrying(player: Player): boolean
	return carriedBy(player) ~= nil
end

local function lay(one: Someone, at: Vector3)
	one.at = at
	if one.prop then
		one.prop:Destroy()
	end
	one.prop = Props.new(one.place.person, CFrame.new(at) * CFrame.Angles(0, math.rad(one.place.turn), 0), Vector3.new(2, 5, 1.4), PLAIN, { Beacon = true, Rescue = one.place.id })
end

local function letGo(one: Someone)
	if one.rig then
		one.rig:Destroy()
	end
	local bearer = one.bearer
	one.bearer, one.rig, one.character = nil, nil, nil
	if bearer and bearer.Parent == Players then
		CourierService.dress(bearer)
	end
end

local function sendHome(one: Someone, now: number, wait: number)
	letGo(one)
	if one.prop then
		one.prop:Destroy()
		one.prop = nil
	end
	one.mine, one.till = nil, now + wait
	one.at = one.place.at
end

local function take(player: Player, one: Someone, character: Model, now: number)
	if one.prop then
		one.prop:Destroy()
		one.prop = nil
	end
	one.bearer, one.character, one.mine, one.till = player, character, player, 0
	one.safe, one.safeAt = one.at, now
	one.rig = Props.hang(character, one.place.person, "UpperTorso", BACK, 0.84)
	CourierService.dress(player)
end

local function step(one: Someone, now: number)
	local bearer = one.bearer
	if bearer then
		local avatar = CourierService.avatarOf(bearer)
		if avatar == nil or avatar.character ~= one.character then
			local at = one.safe
			letGo(one)
			lay(one, at) -- they wait where both last stood
			one.till = now + RescueRules.WAITS_SECONDS
			CourierService.tell(bearer, "RESCUE", { event = "LOST" })
			CourierService.refresh(bearer)
			return
		end
		local position = avatar.root.Position
		if avatar.root:GetAttribute("GT_State") == "GROUNDED" then
			if now - one.safeAt > SAFE_EVERY and not WorldRegistry.isOutside(position) then
				one.safe, one.safeAt = position - Vector3.new(0, 3, 0), now
			end
			if RescueRules.isAt(position, RescueRules.Shelter, RescueRules.SHELTER_STUDS) then
				local startedAt = os.time()
				sendHome(one, now, RescueRules.BACK_SECONDS)
				saved[bearer] = (saved[bearer] or 0) + 1
				local account = CourierService.accountOf(bearer)
				if account then
					account.flags["asc.saved"] = math.min((account.flags["asc.saved"] or 0) + 1, 9999)
				end
				CourierService.award(bearer, "RESCUE", `{one.place.id}/{startedAt}`, startedAt)
				CourierService.tell(bearer, "RESCUE", { event = "SAVED" })
				for _, tell in savedHandlers do
					tell(bearer)
				end
				CourierService.refresh(bearer)
			end
		end
	elseif one.till > 0 and now >= one.till then
		local waited = one.mine ~= nil
		one.mine, one.till = nil, 0
		if waited or one.prop == nil then
			lay(one, one.place.at)
		end
	end
end

function Carry.start()
	local begun = time()
	for _, place in RescueRules.Places do
		local one: Someone = { place = place, at = place.at, prop = nil, bearer = nil, rig = nil, character = nil, safe = place.at, safeAt = begun, mine = nil, till = 0 }
		people[place.id] = one
		lay(one, place.at)
	end
	CourierService.register("CARRY", function(player, avatar, id)
		local one = people[id]
		if one == nil then
			return "UNKNOWN"
		elseif not CourierService.isFree(player) then
			return "BUSY"
		elseif one.prop == nil or one.bearer then
			return "NOT_READY"
		elseif not RescueRules.isAt(avatar.root.Position, one.at, RescueRules.HAND_STUDS) then
			return "WRONG_PLACE"
		end
		take(player, one, avatar.character, time())
		CourierService.tell(player, "RESCUE", { event = "TAKEN" })
		return nil
	end)
	CourierService.register("CARRY_LEAVE", function(player)
		local one = carriedBy(player)
		if one == nil then
			return "NOT_READY"
		end
		local at = one.safe
		letGo(one)
		lay(one, at)
		one.till = time() + RescueRules.WAITS_SECONDS
		return nil
	end)
	CourierService.hook("busy", function(player: Player): string?
		return if carriedBy(player) then "CARRYING" else nil
	end)
	CourierService.hook("motion", function(player: Player): string?
		return if carriedBy(player) then "HEAVY" else nil
	end)
	CourierService.addState("rescue", function(player)
		local one = carriedBy(player)
		if one then
			return { carrying = one.place.id }
		end
		for _, other in people do
			if other.mine == player and other.prop then
				return { waiting = other.place.id, at = other.at }
			end
		end
		return nil
	end)
	CourierService.hook("left", function(player: Player)
		local one = carriedBy(player)
		if one then
			sendHome(one, time(), 2)
		end
		saved[player] = nil
	end)
	RunService.PostSimulation:Connect(function()
		local now = time()
		for _, one in people do
			step(one, now)
		end
	end)
end

return Carry
