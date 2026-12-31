--!strict
-- Creatures: the ones that gravity woke, as the server runs them (CreatureRules). Each is one small invisible part with its
-- state in attributes; every client draws and moves it from them (client/Creatures). The server alone decides who is noticed,
-- who is hit and what a strike does; a client only says that it strikes.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local DashRules = require(GravityLab.DashRules)
local GravityConfig = require(GravityLab.GravityConfig)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local CreatureRules = require(GravityTown.CreatureRules)
local CourierService = require(script.Parent.Parent.CourierService)

local FLAT = Vector3.new(1, 0, 1)
local HEIGHT = 9 -- studs above or below a creature at which it still cares for somebody
local FORGIVES = 9 -- seconds in which a creature leaves somebody alone who had enough
local SPARED = 0.7 -- seconds after a hit in which nothing hits the same player again

export type Creature = {
	id: string,
	name: string, -- of its kind
	kind: CreatureRules.Kind,
	part: Part,
	home: Vector3, -- its middle when it rests
	state: CreatureRules.State,
	from: Vector3,
	to: Vector3,
	since: number,
	till: number,
	health: number,
	most: number,
	target: Player?,
	hits: { [Player]: number }, -- damage of everybody who fought it
	struck: { [Player]: boolean }, -- by this leap
	missed: boolean,
	only: { [Player]: boolean }?, -- the ones it fights; nil: whoever comes near
}

local Creatures = {}

local creatures: { Creature } = {}
local fallenHandlers: { (creature: Creature, kind: string, players: { Player }) -> () } = {}
local hitHandlers: { (creature: Creature, player: Player, dodged: boolean) -> () } = {}
local struckAt: { [Player]: number } = {} -- the last strike
local hurtAt: { [Player]: number } = {}
local forgiven: { [Player]: number } = {}
local random = Random.new()
local folder: Folder? = nil

local function home(): Folder
	if folder == nil then
		folder = Instance.new("Folder");
		(folder :: Folder).Name = "Creatures";
		(folder :: Folder).Parent = workspace
	end
	return folder :: Folder
end

local function write(creature: Creature)
	local part = creature.part
	part:SetAttribute("From", creature.from)
	part:SetAttribute("To", creature.to)
	part:SetAttribute("Since", creature.since)
	part:SetAttribute("Till", creature.till)
	part:SetAttribute("Health", creature.health)
	part:SetAttribute("Target", if creature.target then creature.target.UserId else 0) -- the line on the floor follows them
	part:SetAttribute("State", creature.state)
end

function Creatures.placeOf(creature: Creature, now: number): Vector3
	return CreatureRules.place(creature.state, creature.from, creature.to, creature.since, creature.till, now)
end

local function set(creature: Creature, state: CreatureRules.State, now: number, seconds: number, to: Vector3?)
	local here = Creatures.placeOf(creature, now)
	creature.state, creature.from, creature.to, creature.since, creature.till = state, here, to or here, now, now + seconds
	creature.part.CFrame = CFrame.new(here)
	write(creature)
end
Creatures.set = set

function Creatures.new(name: string, floor: Vector3, now: number, health: number?, only: { [Player]: boolean }?): Creature
	local kind = CreatureRules.Kinds[name]
	local at = floor + Vector3.new(0, kind.hover, 0)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Transparency = 1
	part.Size = Vector3.one
	part.CFrame = CFrame.new(at)
	local most = health or kind.health
	part:SetAttribute("Kind", name)
	part:SetAttribute("MaxHealth", most)
	local creature: Creature = {
		id = HttpService:GenerateGUID(false), name = name, kind = kind, part = part, home = at, state = "PATROL", from = at, to = at, since = now, till = now,
		health = most, most = most, target = nil, hits = {}, struck = {}, missed = false, only = only,
	}
	part:SetAttribute("Id", creature.id)
	write(creature)
	CollectionService:AddTag(part, CreatureRules.TAG)
	part.Parent = home()
	table.insert(creatures, creature)
	return creature
end

function Creatures.remove(creature: Creature)
	local index = table.find(creatures, creature)
	if index then
		table.remove(creatures, index)
	end
	creature.part:Destroy()
end

function Creatures.onFallen(handler: (creature: Creature, kind: string, players: { Player }) -> ())
	table.insert(fallenHandlers, handler)
end

-- Somebody was hit by a leap, or was in its way and dashed through it.
function Creatures.onLeap(handler: (creature: Creature, player: Player, dodged: boolean) -> ())
	table.insert(hitHandlers, handler)
end

local function rootOf(player: Player): BasePart?
	local avatar = CourierService.avatarOf(player)
	return if avatar and avatar.root:GetAttribute("GT_State") ~= "RECOVERING" then avatar.root else nil
end

local function minds(creature: Creature, player: Player, now: number): BasePart?
	if creature.only and not creature.only[player] then
		return nil
	end
	local root = rootOf(player)
	if root == nil or (forgiven[player] or 0) > now then
		return nil
	end
	local offset = root.Position - creature.home
	return if math.abs(offset.Y) < HEIGHT + creature.kind.hover and (offset * FLAT).Magnitude < creature.kind.leash then root else nil
end

local function nearest(creature: Creature, here: Vector3, now: number): (Player?, BasePart?)
	local best, found, far = nil :: Player?, nil :: BasePart?, creature.kind.notice
	for _, player in Players:GetPlayers() do
		local root = minds(creature, player, now)
		local distance = if root then (root.Position - here).Magnitude else math.huge
		if distance < far then
			best, found, far = player, root, distance
		end
	end
	return best, found
end

local function wander(creature: Creature, now: number, here: Vector3)
	local angle, away = random:NextNumber(0, 2 * math.pi), creature.kind.patrol * math.sqrt(random:NextNumber())
	local to = creature.home + Vector3.new(math.cos(angle) * away, 0, math.sin(angle) * away)
	set(creature, "PATROL", now, math.max((to - here).Magnitude / creature.kind.pace, 0.8) + random:NextNumber(0.3, 1.2), to)
end

-- Is this avatar in the middle of a dash? It counts for the server's own simulation of the avatar.
local function evades(root: BasePart, now: number): boolean
	local config, untilWhen = GravityConfig.dash(), root:GetAttribute("GT_DashUntil")
	return config ~= nil and type(untilWhen) == "number" and DashRules.evades(now, untilWhen, config)
end

-- What the preparation of a player does to the strength of a strike and to what a hit takes (Preparation).
Creatures.forceOf = function(_: Player): number
	return 1
end
Creatures.guardOf = function(_: Player): number
	return 1
end

local function bite(creature: Creature, player: Player, root: BasePart, now: number)
	creature.struck[player] = true
	if evades(root, now) then
		for _, tell in hitHandlers do
			tell(creature, player, true)
		end
		CourierService.tell(player, "FIGHT", { event = "DODGED" })
		return
	elseif now - (hurtAt[player] or -math.huge) < SPARED then
		return
	end
	hurtAt[player] = now
	creature.missed = false
	local humanoid = (root.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	local damage = math.floor(creature.kind.damage * Creatures.guardOf(player) + 0.5)
	if humanoid then
		humanoid.Health = math.max(CreatureRules.LEAST, humanoid.Health - damage)
		if humanoid.Health <= CreatureRules.LEAST and creature.only == nil then
			forgiven[player] = now + FORGIVES -- it has won; it does not kill
		end
	end
	for _, tell in hitHandlers do
		tell(creature, player, false)
	end
	CourierService.tell(player, "FIGHT", { event = "HURT", damage = damage })
end

local function step(creature: Creature, now: number)
	local kind, here = creature.kind, Creatures.placeOf(creature, now)
	local state = creature.state
	if state == "LEAP" then
		for _, player in Players:GetPlayers() do
			local root = if creature.struck[player] then nil else rootOf(player)
			if root and (creature.only == nil or creature.only[player]) and (root.Position - here).Magnitude <= kind.reach then
				bite(creature, player, root, now)
			end
		end
	end
	if state == "PATROL" and creature.health > 0 then
		local player, root = nearest(creature, here, now)
		if player and root then
			creature.target = player
			set(creature, "NOTICE", now, kind.alert, root.Position)
			-- it stays where it is and turns to them
			return
		end
	end
	if now < creature.till then
		return
	end
	if state == "FALLEN" then
		if kind.respawn > 0 then
			creature.health, creature.hits, creature.target = creature.most, {}, nil
			creature.from, creature.to = creature.home, creature.home
			creature.state = "PATROL"
			wander(creature, now, creature.home)
		end
		return
	elseif state == "PATROL" then
		wander(creature, now, here)
		return
	elseif state == "GATHER" then
		creature.struck, creature.missed = {}, true
		local target = if creature.target then minds(creature, creature.target, now) else nil
		set(creature, "LEAP", now, kind.leap, CreatureRules.aim(kind, creature.from, if target then target.Position else creature.to))
		return
	elseif state == "LEAP" then
		set(creature, if creature.missed then "OPEN" else "REST", now, if creature.missed then kind.open else kind.rest)
		return
	end
	-- NOTICE, CHASE, REST, OPEN: what now?
	local target = if creature.target then minds(creature, creature.target, now) else nil
	if target == nil then
		local player, root = nearest(creature, here, now)
		creature.target, target = player, root
	end
	if target == nil then
		creature.health = math.min(creature.most, creature.health + creature.most * 0.34) -- left alone it mends
		wander(creature, now, here)
		return
	end
	local way = (target.Position - here) * FLAT
	if way.Magnitude <= kind.near then
		set(creature, "GATHER", now, kind.gather, Vector3.new(target.Position.X, creature.home.Y, target.Position.Z))
	else
		local length = math.min(way.Magnitude - kind.near * 0.7, kind.chase * 0.45)
		set(creature, "CHASE", now, length / kind.chase, Vector3.new(here.X, creature.home.Y, here.Z) + way.Unit * length)
	end
end

local function fall(creature: Creature, now: number)
	local players = {}
	for player in creature.hits do
		if player.Parent == Players then
			table.insert(players, player)
		end
	end
	set(creature, "FALLEN", now, math.max(creature.kind.respawn, 2.5))
	for _, tell in fallenHandlers do
		tell(creature, creature.name, players)
	end
end

-- One strike of one player: everything it reaches.

local function strike(player: Player, root: BasePart, now: number)
	local airborne = root:GetAttribute("GT_State") ~= "GROUNDED"
	for _, creature in creatures do
		if creature.state == "FALLEN" or (creature.only and not creature.only[player]) then
			continue
		end
		local here = Creatures.placeOf(creature, now)
		if not CreatureRules.hits(root.Position, root.CFrame.LookVector, here, creature.kind.body) then
			continue
		end
		local damage = CreatureRules.damage(creature.state, airborne, Creatures.forceOf(player))
		creature.hits[player] = (creature.hits[player] or 0) + math.min(damage, creature.health)
		creature.health = math.max(0, creature.health - damage)
		creature.part:SetAttribute("Health", creature.health)
		creature.part:SetAttribute("HurtAt", now)
		if creature.target == nil or creature.state == "PATROL" then
			creature.target = player
		end
		CourierService.tell(player, "FIGHT", { event = "HIT", damage = damage, open = creature.state == "OPEN", health = creature.health, most = creature.most })
		if creature.health <= 0 then
			fall(creature, now)
		end
	end
end

function Creatures.start()
	local begun = time()
	for _, place in CreatureRules.Homes do
		Creatures.new(place.kind, place.at, begun)
	end
	CourierService.register("STRIKE", function(player, avatar)
		local now = time()
		if now - (struckAt[player] or -math.huge) < CreatureRules.Strike.Cooldown * 0.9 or avatar.root:GetAttribute("GT_State") == "RECOVERING" then
			return nil -- too early is no mistake worth a word
		end
		struckAt[player] = now
		player:SetAttribute("StrikeAt", now) -- for everybody who sees it
		strike(player, avatar.root, now)
		return nil
	end, true)
	Players.PlayerRemoving:Connect(function(player)
		struckAt[player], hurtAt[player], forgiven[player] = nil, nil, nil
		for _, creature in creatures do
			creature.hits[player], creature.struck[player] = nil, nil
			if creature.target == player then
				creature.target = nil
			end
		end
	end)
	RunService.PostSimulation:Connect(function()
		local now = time()
		for _, creature in table.clone(creatures) do
			step(creature, now)
		end
	end)
end

return Creatures
