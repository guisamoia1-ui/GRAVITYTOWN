--!strict
-- OrbitalRay: lets the Orbital Ray come and go (RayRules). It is one of the creatures (Creatures) and fights like them while it
-- is under the round ceiling of the northern refuge; this module only brings it there when the town pulls UP, takes it away
-- before the next turn, lets it grow with the number of those who rose to it, and writes down who took part once it is calm.
-- Coming late, leaving, falling and giving up cost nothing. It pays no credits.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab").GravityState)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local ExplorationRules = require(GravityTown.ExplorationRules)
local RayRules = require(GravityTown.RayRules)
local CourierService = require(script.Parent.Parent.CourierService)
local ProfileService = require(script.Parent.Parent.Profile.ProfileService)
local Creatures = require(script.Parent.Creatures)

local OrbitalRay = {}

local ray: Creatures.Creature
local calmTill = 0 -- it circles in peace until then
local goesOut = false -- this dive leads up, to its circle
local crowd = 1 -- so many at once it was made for
local wasHit = false -- while it was down this time

local function tell(player: Player, event: string, more: { [string]: any }?)
	local data: { [string]: any } = { event = event }
	for name, value in more or {} do
		data[name] = value
	end
	CourierService.tell(player, "RAY", data)
end

local function inside(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		local avatar = CourierService.avatarOf(player)
		if avatar and RayRules.isInside(avatar.root.Position) then
			table.insert(list, player)
		end
	end
	return list
end

-- Onto its circle, at this angle, and so fast that it stands over an open side when it is time to come down.
local function cruise(now: number, angle: number)
	local clock, snapshot = GravityState.resolve(now), GravityState.read()
	local waits = if clock and snapshot then RayRules.waits(clock.phase == "UP", clock.elapsed, clock.remaining, snapshot.downSeconds) else 0
	Creatures.fly(ray, "CRUISE", now, math.max(waits, 1), RayRules.Sky.at, Vector3.new(RayRules.Sky.radius, RayRules.pace(waits), angle))
	ray.part:SetAttribute("Calm", now < calmTill)
end

local function whole()
	crowd, wasHit = 1, false
	Creatures.grow(ray, RayRules.health(1))
	ray.health, ray.hits = ray.most, {}
	ray.part:SetAttribute("Health", ray.health)
end

local function out(now: number)
	local here = Creatures.placeOf(ray, now)
	goesOut = true
	Creatures.fly(ray, "DIVE", now, RayRules.DIVE, here, RayRules.onCircle(RayRules.side(here)))
end

-- True: it has been seen to, and does nothing by itself now.
local function drive(now: number): boolean
	local clock = GravityState.resolve(now)
	local state = ray.state
	if clock == nil then
		return true
	end
	local isUp = clock.phase == "UP"
	if state == "FALLEN" then
		if now >= ray.till then
			calmTill = now + RayRules.CALM
			ray.part:SetAttribute("Calm", true)
			out(now)
		end
		return true
	elseif state == "DIVE" then
		if now >= ray.till and goesOut then
			cruise(now, RayRules.side(ray.to))
		elseif now >= ray.till then
			Creatures.set(ray, "PATROL", now, 0.5, ray.home)
		end
		return true
	elseif state == "CRUISE" then
		if now < calmTill then
			return true
		elseif ray.part:GetAttribute("Calm") then -- restless again, as if nothing had been
			whole()
			ray.part:SetAttribute("Calm", false)
		end
		if RayRules.comes(isUp, clock.elapsed, clock.remaining) then
			goesOut, wasHit = false, false
			Creatures.fly(ray, "DIVE", now, RayRules.DIVE, Creatures.placeOf(ray, now), ray.home)
		end
		return true
	elseif RayRules.leaves(isUp, clock.remaining) and state ~= "LEAP" then -- it never breaks off a leap in the air
		for player in ray.hits do
			if player.Parent == Players then
				tell(player, "LEFT")
			end
		end
		if not wasHit then
			whole()
		end
		out(now)
		return true
	end
	local count = math.min(#inside(), RayRules.MOST)
	if count > crowd then
		crowd = count
		Creatures.grow(ray, RayRules.health(count))
	end
	return false
end

-- It is calm: whoever had a part in it has it in their account before anybody hears of it.
local function calmed(players: { Player })
	local took = {}
	for _, player in players do
		if RayRules.tookPart(ray.hits[player]) then
			table.insert(took, player)
		end
	end
	for _, player in players do
		local account = CourierService.accountOf(player)
		if account and table.find(took, player) then
			local times = math.min((account.flags[RayRules.FLAG] or 0) + 1, 9999)
			account.flags[RayRules.FLAG] = times
			ProfileService.changed(player, true)
			local count, all = ExplorationRules.count(account.flags, "MEETING")
			tell(player, "WON", { times = times, first = times == 1, count = count, all = all, together = #took })
		else
			tell(player, "WATCHED")
		end
		CourierService.refresh(player)
	end
	for _, player in inside() do
		if not table.find(players, player) then
			tell(player, "WATCHED")
		end
	end
end

function OrbitalRay.start()
	local now = time()
	ray = Creatures.new("RAY", RayRules.CEILING, now, RayRules.health(1))
	ray.drive = drive
	cruise(now, 0)
	Creatures.onHit(function(creature)
		if creature == ray then
			wasHit = true
		end
	end)
	Creatures.onFallen(function(creature, _, players: { Player })
		if creature == ray then
			calmed(players)
		end
	end)
end

return OrbitalRay
