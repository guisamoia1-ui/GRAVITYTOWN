--!strict
-- SalvageYard: the signposted ground beside the Lift Exchange where a machine takes back what is carried past it, and
-- where the Gravity Operations are held. Everything in here belongs to the yard: crates and pages, the tools on loan, the
-- machine. It never touches a courier, their contract, their money or their gear, and outside of the yard none of it exists.
--
--   crates   three from the racks to the stand in the lobby are one salvage run
--   shield   holds the machine off for a moment (REF-009 B)
--   tether   pulls a loose crate or page here, or stops the machine (REF-009 C)
--
-- What an operation does is in Operation; it asks this module for hands and pages.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityState = require(ReplicatedStorage:WaitForChild("GravityLab").GravityState)
local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local FieldConfig = require(GravityTown.FieldConfig)
local FieldMotion = require(GravityTown.FieldMotion)
local Spots = require(GravityTown.Spots)
local WatchRules = require(GravityTown.WatchRules)
local CourierService = require(script.Parent.Parent.CourierService)
local Props = require(script.Parent.Props)

local YARD, TOOLS = FieldConfig.Yard, FieldConfig.Tools
local REACH = FieldConfig.HAND_STUDS + FieldConfig.SLACK_STUDS
local FEET = Vector3.new(0, 3, 0)
local CHEST = Vector3.new(0, 1, 0)

export type Load = "CRATE" | "PAGE"
type Hand = {
	load: Load?,
	rig: Model?,
	wand: Model?,
	shield: Model?,
	shieldTill: number,
	shieldReadyAt: number,
	tetherReadyAt: number,
	crates: number, -- of the run that is going on
	runId: string,
	runSince: number, -- Unix seconds
	character: Model,
}

local SalvageYard = {}

local hands: { [Player]: Hand } = {}
local racks: { [string]: { prop: Part?, backAt: number } } = {}
local machine: Part
local watch = WatchRules.new()
local corner = 1

-- Set by Operation: loose pages, by their part, and what happens when a hand loses or gets one.
SalvageYard.pages = {} :: { [Part]: boolean }
SalvageYard.onPageTaken = function(_: Player, _: Part): boolean
	return false
end
SalvageYard.onPageLost = function(_: Player, _: Vector3) end
SalvageYard.quiet = function(): boolean -- are the racks closed now?
	return false
end
SalvageYard.works = function(_: Player): boolean -- has this courier their hands on something the machine wants?
	return false
end
SalvageYard.onShaken = function(_: Player) end

local function where(part: BasePart): Vector3
	local now = time()
	return FieldMotion.at(part, now, GravityState.resolve(now)).Position
end

function SalvageYard.holds(position: Vector3): boolean
	return Spots.within(YARD.Floor, position)
end
local function isAround(position: Vector3): boolean
	return Spots.within(YARD.Floor, position) or Spots.within(YARD.Lobby, position)
end

function SalvageYard.loadOf(player: Player): Load?
	return if hands[player] then hands[player].load else nil
end

local function destroy(model: Model?): nil
	if model then
		model:Destroy()
	end
	return nil
end

function SalvageYard.give(player: Player, load: Load?): boolean
	local hand, avatar = hands[player], CourierService.avatarOf(player)
	if hand == nil or avatar == nil then
		return false
	end
	hand.rig = destroy(hand.rig)
	hand.load = load
	if load == "CRATE" then
		hand.rig = Props.carry(avatar.character, "CrateMedium", "cargo.salvage", nil)
	elseif load == "PAGE" then
		hand.rig = Props.hang(avatar.character, "Manifest", "UpperTorso", CFrame.new(0, 0.2, 1.1), 0.8)
	end
	CourierService.refresh(player)
	return true
end

-- Empties a hand; a page falls where its courier is.
local function lose(player: Player, hand: Hand, position: Vector3)
	local load = hand.load
	hand.load = nil
	hand.rig = destroy(hand.rig)
	if load == "PAGE" then
		SalvageYard.onPageLost(player, position)
	end
end

local function enter(player: Player, avatar: CourierService.Avatar)
	local old = hands[player]
	if old and old.character == avatar.character then
		return
	end
	hands[player] = {
		load = nil,
		rig = nil,
		wand = Props.hang(avatar.character, "TetherWand", "RightHand", CFrame.Angles(math.rad(-80), 0, 0) * CFrame.new(0, 0, 0.9), 0.75),
		shield = nil,
		shieldTill = 0,
		shieldReadyAt = 0,
		tetherReadyAt = 0,
		crates = 0,
		runId = "",
		runSince = 0,
		character = avatar.character,
	}
	CourierService.refresh(player)
end

local function leave(player: Player)
	local hand = hands[player]
	if hand == nil then
		return
	end
	lose(player, hand, where(machine))
	destroy(hand.wand)
	destroy(hand.shield)
	hands[player] = nil
	CourierService.refresh(player)
end

local function lineIsFree(from: Vector3, to: Vector3): boolean
	local characters: { Instance } = { Props.home() }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = characters
	local hit = workspace:Raycast(from, to - from, params)
	return hit == nil or (hit.Position - to).Magnitude < 2.5
end

-- The machine ------------------------------------------------------------------------------------------------

local function stop(mode: string, towards: Vector3?)
	local at = where(machine)
	machine:SetAttribute("From", at)
	machine:SetAttribute("To", at)
	machine:SetAttribute("Duration", 0)
	if towards then
		local way = towards - at
		machine:SetAttribute("Yaw", math.atan2(way.X, way.Z))
	end
	machine:SetAttribute("Mode", mode)
end

local function walkOn(now: number)
	local at = where(machine)
	local target = Spots.get(YARD.Watch[corner])
	if target == nil then
		return
	end
	if (target - at).Magnitude < 0.5 then
		corner = corner % #YARD.Watch + 1
		target = Spots.get(YARD.Watch[corner]) :: Vector3
	end
	local way = target - at
	machine:SetAttribute("From", at)
	machine:SetAttribute("To", target)
	machine:SetAttribute("StartAt", now)
	machine:SetAttribute("Duration", way.Magnitude / YARD.Speed)
	machine:SetAttribute("Yaw", math.atan2(way.X, way.Z))
	machine:SetAttribute("Mode", "PATROL")
end

local function runMachine(now: number)
	local foot = where(machine)
	local seen: { WatchRules.Seen } = {}
	for player, hand in hands do
		local avatar = CourierService.avatarOf(player)
		if avatar and SalvageYard.holds(avatar.root.Position) then
			table.insert(seen, { key = tostring(player.UserId), offset = avatar.root.Position - FEET - foot, carries = hand.load ~= nil or SalvageYard.works(player), shielded = now < hand.shieldTill })
		end
	end
	local event, key = WatchRules.step(watch, now, seen)
	local target = if key then Players:GetPlayerByUserId(tonumber(key) :: number) else nil
	local avatar = if target then CourierService.avatarOf(target) else nil
	if event == "ALERT" then
		stop("ALERT", if avatar then avatar.root.Position else nil)
		if target then
			CourierService.tell(target, "FIELD", { key = "yard.seen" })
		end
	elseif event == "TOOK" and target and hands[target] then
		stop("REST", nil)
		CourierService.tell(target, "FIELD", { key = if hands[target].load then "yard.took" else "yard.shaken" })
		lose(target, hands[target], foot)
		SalvageYard.onShaken(target)
		CourierService.refresh(target)
	elseif event == "BLOCKED" and target then
		stop("STUNNED", nil)
		CourierService.tell(target, "FIELD", { key = "yard.blocked" })
	elseif event == "MISSED" or event == "TOOK" then
		stop("REST", nil)
	elseif event == "WALK" or (watch.mode == "PATROL" and now >= (machine:GetAttribute("StartAt") :: number) + (machine:GetAttribute("Duration") :: number)) then
		walkOn(now)
	end
end

-- Runs a few times a second.
function SalvageYard.step(now: number)
	for _, player in Players:GetPlayers() do
		local avatar = CourierService.avatarOf(player)
		local state = if avatar then avatar.root:GetAttribute("GT_State") else nil
		if avatar and state ~= "RECOVERING" and isAround(avatar.root.Position) and CourierService.accountOf(player) then
			if hands[player] and hands[player].character ~= avatar.character then
				leave(player)
			end
			enter(player, avatar)
		elseif hands[player] then
			leave(player)
		end
	end
	for _, hand in hands do
		if hand.shield and now >= hand.shieldTill then
			hand.shield = destroy(hand.shield)
		end
	end
	local closed = SalvageYard.quiet()
	for id, rack in racks do
		local point = Spots.get(id)
		if closed and rack.prop then
			rack.prop:Destroy()
			rack.prop, rack.backAt = nil, now
		elseif not closed and rack.prop == nil and now >= rack.backAt and point then
			rack.prop = Props.new("CrateMedium", CFrame.new(point + Vector3.new(0, 0.65, 0)), Vector3.new(1.5, 1.25, 1.5), Color3.fromRGB(160, 110, 60), { Beacon = true })
		end
	end
	runMachine(now)
end

local function takeCrate(player: Player, hand: Hand, id: string, now: number)
	local rack = racks[id];
	(rack.prop :: Part):Destroy()
	rack.prop, rack.backAt = nil, now + YARD.RackSeconds
	if hand.crates == 0 then
		hand.runId, hand.runSince = HttpService:GenerateGUID(false), os.time()
	end
	SalvageYard.give(player, "CRATE")
end

function SalvageYard.start()
	for _, id in YARD.Racks do
		racks[id] = { prop = nil, backAt = 0 }
	end
	local first = Spots.get(YARD.Watch[1]) or Vector3.zero
	machine = Props.new("Reclaimer", CFrame.new(first), Vector3.new(4, 9, 4), Color3.fromRGB(181, 103, 58), { Motion = "WALK", From = first, To = first, StartAt = 0, Duration = 0, Yaw = 0, Mode = "PATROL", Rule = "WATCH" })
	CourierService.hook("left", function(player: Player)
		leave(player)
	end)
	CourierService.addState("yard", function(player)
		local hand = hands[player]
		if hand == nil then
			return nil
		end
		local shift = workspace:GetServerTimeNow() - time()
		return {
			load = hand.load,
			crates = hand.crates,
			shieldTill = hand.shieldTill + shift,
			shieldReadyAt = hand.shieldReadyAt + shift,
			tetherReadyAt = hand.tetherReadyAt + shift,
			closed = SalvageYard.quiet(),
			pays = CourierService.mayEarn(player, "SALVAGE_RUN"),
		}
	end)

	CourierService.register("YARD_TAKE", function(player, avatar, id)
		local hand, rack = hands[player], racks[id]
		if hand == nil or rack == nil or rack.prop == nil then
			return "GONE"
		elseif hand.load then
			return "FULL"
		elseif not Spots.isAt(avatar.root.Position, Spots.get(id), REACH) then
			return "WRONG_PLACE"
		end
		takeCrate(player, hand, id, time())
		return nil
	end)
	CourierService.register("YARD_DROP", function(player, avatar)
		local hand = hands[player]
		if hand == nil or hand.load ~= "CRATE" then
			return "GONE"
		elseif not Spots.isAt(avatar.root.Position, Spots.get("STAND_NEUTRAL"), REACH) then
			return "WRONG_PLACE"
		end
		hand.crates += 1
		SalvageYard.give(player, nil)
		if hand.crates >= YARD.Crates then
			hand.crates = 0
			if not CourierService.award(player, "SALVAGE_RUN", hand.runId, hand.runSince) then
				CourierService.tell(player, "FIELD", { key = "yard.unpaid" })
			end
		end
		return nil
	end)
	CourierService.register("SHIELD", function(player, avatar)
		local hand, now = hands[player], time()
		if hand == nil or not SalvageYard.holds(avatar.root.Position) then
			return "TOOL_PLACE"
		elseif now < hand.shieldReadyAt then
			return "TOOL_WAIT"
		end
		hand.shieldTill, hand.shieldReadyAt = now + TOOLS.ShieldSeconds, now + TOOLS.ShieldCooldown
		destroy(hand.shield)
		hand.shield = Props.hang(avatar.character, "ShieldDisc", "HumanoidRootPart", CFrame.new(0, 0.3, -1.9) * CFrame.Angles(0, math.pi, 0), 0.9)
		return nil
	end)
	CourierService.register("TETHER", function(player, avatar)
		local hand, now = hands[player], time()
		if hand == nil or not SalvageYard.holds(avatar.root.Position) then
			return "TOOL_PLACE"
		elseif now < hand.tetherReadyAt then
			return "TOOL_WAIT"
		end
		-- The nearest thing it can hold: something loose for an empty hand, or the machine.
		local from = avatar.root.Position + CHEST
		local best: { point: Vector3, act: () -> () }?, far = nil, TOOLS.TetherStuds + FieldConfig.SLACK_STUDS
		local function offer(point: Vector3, act: () -> ())
			local distance = (point - from).Magnitude
			if distance < far and lineIsFree(from, point) then
				best, far = { point = point, act = act }, distance
			end
		end
		if hand.load == nil then
			for id, rack in racks do
				if rack.prop then
					offer(rack.prop.Position, function()
						takeCrate(player, hand, id, now)
					end)
				end
			end
			for page in SalvageYard.pages do
				offer(where(page), function()
					SalvageYard.onPageTaken(player, page)
				end)
			end
		end
		if best == nil and watch.mode ~= "STUNNED" then
			offer(where(machine) + Vector3.new(0, 4.5, 0), function()
				WatchRules.stun(watch, now)
				stop("STUNNED", nil)
				CourierService.tell(player, "FIELD", { key = "yard.stopped" })
			end)
		end
		if best == nil then
			return "NO_TARGET"
		end
		hand.tetherReadyAt = now + TOOLS.TetherCooldown
		avatar.character:SetAttribute("FieldTether", best.point) -- where its line is drawn to
		avatar.character:SetAttribute("FieldTetherAt", now)
		best.act()
		return nil
	end)
end

-- For the suites.
function SalvageYard.machineAt(): (Vector3, string)
	return where(machine), watch.mode
end

return SalvageYard
