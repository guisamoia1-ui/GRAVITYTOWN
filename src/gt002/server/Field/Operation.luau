--!strict
-- Operation: the Gravity Operations, a voluntary round in the salvage yard. Whoever wants to take part says so at the desk
-- in the lobby; everybody else is not in it, whatever happens. Two sides look for the pages of the same old manifest and
-- bring them to their own stand; the machine takes from both. OperationRules counts, this module shows and pays.
--
-- What a round never does: move a courier, hold one, hurt one, take anything that is theirs, or count anyone's equipment.
-- One can walk out or press LEAVE at any second. Couriers interfere with each other by being faster at a loose page.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab").GravityState)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local FieldConfig = require(GravityTown.FieldConfig)
local FieldMotion = require(GravityTown.FieldMotion)
local OperationRules = require(GravityTown.OperationRules)
local Spots = require(GravityTown.Spots)
local CourierService = require(script.Parent.Parent.CourierService)
local Props = require(script.Parent.Props)
local SalvageYard = require(script.Parent.SalvageYard)

local OP, YARD = FieldConfig.Operation, FieldConfig.Yard
local REACH = FieldConfig.HAND_STUDS + FieldConfig.SLACK_STUDS
local LYING = Vector3.new(0, 1.1, 0)

local Operation = {}

local round = OperationRules.idle()
local places: { [string]: { prop: Part?, backAt: number } } = {} -- the pages that lie where the plan says
local loose: { [Part]: number } = {} -- pages somebody lost, and until when they lie there
local holds: { [Player]: { till: number } } = {} -- at a stand
local awayAt: { [Player]: number } = {} -- since when a member is out of the yard
local AWAY_SECONDS = 12

local function keyOf(player: Player): string
	return tostring(player.UserId)
end

local function members(): { Player }
	local list = {}
	for key in round.members do
		local player = Players:GetPlayerByUserId(tonumber(key) :: number)
		if player then
			table.insert(list, player)
		end
	end
	return list
end

local function inRound(player: Player): boolean
	return round.members[keyOf(player)] ~= nil
end

local function tellAll(key: string)
	for _, player in members() do
		CourierService.tell(player, "FIELD", { key = key })
	end
end

local function refreshAll()
	for _, player in Players:GetPlayers() do
		CourierService.refresh(player)
	end
end

local function newPage(at: Vector3): Part
	local page = Props.new("Manifest", CFrame.new(at + LYING), Vector3.new(3, 1.2, 1.2), Color3.fromRGB(200, 160, 80), { Motion = "PAGE", Rise = OP.Rise, Beacon = true })
	SalvageYard.pages[page] = true
	return page
end

local function dropPage(page: Part)
	SalvageYard.pages[page] = nil
	loose[page] = nil
	page:Destroy()
end

local function clearPages()
	for page in table.clone(SalvageYard.pages) do
		dropPage(page)
	end
	for _, place in places do
		place.prop, place.backAt = nil, 0
	end
	table.clear(holds)
end

-- Ends a member's part: at once, and with nothing in their hands that belongs to the round.
local function release(player: Player)
	holds[player], awayAt[player] = nil, nil
	if SalvageYard.loadOf(player) == "PAGE" then
		SalvageYard.give(player, nil)
	end
	CourierService.dress(player)
	CourierService.refresh(player)
end

local function leave(player: Player)
	if OperationRules.leave(round, keyOf(player)) then
		release(player)
		refreshAll()
	end
end

local function onPhase(phase: OperationRules.Phase, going: { Player })
	if phase == "ACTIVE" then
		tellAll(if round.mode == "CONTEST" then "op.go" else "op.go.together")
		for _, player in members() do
			SalvageYard.give(player, nil) -- a crate of the yard is not part of it
			CourierService.dress(player) -- equal equipment
		end
	elseif phase == "RESULT" then
		clearPages()
		for _, player in members() do
			local kind = OperationRules.earned(round, keyOf(player))
			local side = round.members[keyOf(player)]
			CourierService.tell(player, "FIELD", { key = if round.winner == "BOTH" then "op.both" elseif round.winner == "NOBODY" then "op.nobody" elseif round.winner == side then "op.won" else "op.lost" })
			-- The round is the occurrence, and it is paid here and nowhere else.
			if kind and not CourierService.award(player, kind, round.id, round.startedAt) then
				CourierService.tell(player, "FIELD", { key = "op.unpaid" })
			end
		end
		for _, player in members() do
			release(player)
		end
	elseif phase == "RESET" or phase == "IDLE" then
		clearPages()
		for _, player in going do
			release(player)
		end
	end
	refreshAll()
end

-- What stands around: pages come back where they were found, and what was lost lies there for a while.
local function keepPages(now: number)
	for id, place in places do
		local point = Spots.get(id)
		if place.prop and not SalvageYard.pages[place.prop] then
			place.prop, place.backAt = nil, now + OP.PageSeconds
		elseif place.prop == nil and now >= place.backAt and point then
			place.prop = newPage(point)
		end
	end
	for page, till in table.clone(loose) do
		if now >= till then
			dropPage(page)
		end
	end
end

-- Runs a few times a second.
function Operation.step(now: number)
	local going = members()
	local phase = OperationRules.step(round, now)
	if phase then
		onPhase(phase, going)
	end
	for _, player in members() do
		local avatar = CourierService.avatarOf(player)
		local state = if avatar then avatar.root:GetAttribute("GT_State") else nil
		local here = avatar ~= nil and state ~= "RECOVERING" and (Spots.within(YARD.Floor, avatar.root.Position) or Spots.within(YARD.Lobby, avatar.root.Position))
		if here then
			awayAt[player] = nil
		elseif awayAt[player] == nil then
			awayAt[player] = now
		elseif now - awayAt[player] > AWAY_SECONDS and round.phase == "ACTIVE" then
			CourierService.tell(player, "FIELD", { key = "op.away" })
			leave(player)
		end
	end
	if round.phase ~= "ACTIVE" then
		return
	end
	keepPages(now)
	for player, hold in table.clone(holds) do
		local avatar = CourierService.avatarOf(player)
		local side = round.members[keyOf(player)]
		if avatar == nil or side == nil or SalvageYard.loadOf(player) ~= "PAGE" or not Spots.isAt(avatar.root.Position, Spots.get(OP.Stands[side]), REACH) then
			holds[player] = nil
			CourierService.refresh(player)
		elseif now >= hold.till then
			holds[player] = nil
			SalvageYard.give(player, nil)
			if OperationRules.bring(round, keyOf(player), now) then
				if round.phase == "RESULT" then
					onPhase("RESULT", members())
				else
					refreshAll()
				end
			end
		end
	end
end

function Operation.start()
	for _, id in OP.Pages do
		places[id] = { prop = nil, backAt = 0 }
	end
	SalvageYard.quiet = function()
		return round.phase == "ACTIVE" or round.phase == "RESULT"
	end
	-- A page belongs to whoever is in the round. Exactly one gets it: it is gone from the yard before anybody holds it.
	SalvageYard.onPageTaken = function(player: Player, page: Part): boolean
		if round.phase ~= "ACTIVE" or not inRound(player) or not SalvageYard.pages[page] or SalvageYard.loadOf(player) then
			return false
		end
		dropPage(page)
		return SalvageYard.give(player, "PAGE")
	end
	SalvageYard.onPageLost = function(_: Player, at: Vector3)
		if round.phase == "ACTIVE" then
			local home = Spots.get("PAGE_1") or at
			loose[newPage(Vector3.new(at.X, home.Y, at.Z))] = time() + 25
		end
	end
	CourierService.hook("left", leave)
	CourierService.hook("busy", function(player: Player): string?
		return if inRound(player) and round.phase ~= "RESULT" then "IN_OPERATION" else nil
	end)
	CourierService.hook("motion", function(player: Player)
		return if inRound(player) and round.phase == "ACTIVE" then "PLAIN" else nil
	end)
	CourierService.addState("operation", function(player)
		local avatar = CourierService.avatarOf(player)
		local around = avatar ~= nil and (Spots.within(YARD.Floor, avatar.root.Position) or Spots.within(YARD.Lobby, avatar.root.Position))
		if not inRound(player) and not (around and round.phase ~= "IDLE") then
			return nil
		end
		local side, hold = round.members[keyOf(player)], holds[player]
		local shift = workspace:GetServerTimeNow() - time()
		return {
			id = round.id,
			phase = round.phase,
			till = round.till + shift,
			side = side, -- nil for whoever only watches
			mode = round.mode,
			target = round.target,
			up = round.score.UPTOWN or 0,
			down = round.score.DOWNTOWN or 0,
			mine = round.pages[keyOf(player)] or 0,
			count = OperationRules.count(round),
			winner = round.winner,
			pays = CourierService.mayEarn(player, "OPERATION"),
			heldTill = if hold then hold.till + shift else nil,
		}
	end)

	-- At the desk: opens a round, or joins the one that gathers.
	CourierService.register("OP_JOIN", function(player, avatar)
		local account = CourierService.accountOf(player)
		if not CourierService.isFree(player) or account == nil then
			return "BUSY"
		elseif not Spots.isAt(avatar.root.Position, Spots.get("YARD_DESK"), REACH) then
			return "WRONG_PLACE"
		elseif round.phase ~= "IDLE" and round.phase ~= "SIGNUP" then
			return "OP_RUNNING"
		end
		if round.phase == "IDLE" then
			round = OperationRules.open(HttpService:GenerateGUID(false), time(), os.time())
		end
		if not OperationRules.join(round, keyOf(player), account.faction) then
			return "GONE"
		end
		refreshAll()
		return nil
	end)
	CourierService.register("OP_LEAVE", function(player)
		leave(player)
		return nil
	end)
	CourierService.register("OP_TAKE", function(player, avatar)
		local now = time()
		local clock = GravityState.resolve(now)
		local best: Part?, far = nil, REACH
		for page in SalvageYard.pages do
			local distance = (FieldMotion.at(page, now, clock).Position - avatar.root.Position).Magnitude
			if distance <= far then
				best, far = page, distance
			end
		end
		if best == nil then
			return "GONE"
		elseif SalvageYard.loadOf(player) then
			return "FULL"
		end
		return if SalvageYard.onPageTaken(player, best) then nil else "NOT_READY"
	end)
	CourierService.register("OP_BRING", function(player, avatar)
		local side = round.members[keyOf(player)]
		if round.phase ~= "ACTIVE" or side == nil or SalvageYard.loadOf(player) ~= "PAGE" then
			return "GONE"
		elseif not Spots.isAt(avatar.root.Position, Spots.get(OP.Stands[side]), REACH) then
			return "WRONG_PLACE"
		elseif holds[player] == nil then
			holds[player] = { till = time() + OP.HoldSeconds }
			CourierService.refresh(player)
		end
		return nil
	end)
end

-- For the suites.
function Operation.round(): OperationRules.Round
	return round
end

return Operation
