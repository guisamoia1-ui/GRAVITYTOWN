--!strict
-- Rescue: a cargo that was lost on the way lies where its courier last stood on a floor, for a while. They may fetch it
-- themselves, or ask others for help. A helper who said yes carries it to them, and nothing else: they cannot deliver it,
-- keep it or change how far its owner is. The contract itself was closed when the cargo was lost and never comes back to
-- life; its owner gets a new one for the same work that pays less (CourierService.resume).
--
-- A helper is paid when the owner has delivered: not for saying yes, not for walking, not for throwing it down again.
-- Against couriers who lose cargo on purpose: the owner's share, the helper's cooldown, a limit an hour, and the same two
-- are not paid for it again for a while.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Atlas = require(GravityTown.Atlas)
local CityMap = require(GravityTown.CityMap)
local ContractRules = require(GravityTown.ContractRules)
local DeliveryConfig = require(GravityTown.DeliveryConfig)
local FieldConfig = require(GravityTown.FieldConfig)
local Regions = require(GravityTown.Regions)
local Spots = require(GravityTown.Spots)
local CourierService = require(script.Parent.Parent.CourierService)
local Invites = require(script.Parent.Invites)
local Props = require(script.Parent.Props)

local RESCUE = FieldConfig.Rescue
local REACH = FieldConfig.HAND_STUDS + FieldConfig.SLACK_STUDS
local FEET = Vector3.new(0, 3, 0)

type Lost = {
	id: string,
	owner: Player,
	templateId: string,
	condition: number,
	point: Vector3, -- on the floor
	region: string,
	till: number,
	helper: Player?,
	carried: boolean, -- by the helper
	since: number, -- Unix seconds of the helper's yes
	prop: Part?,
	rig: Model?,
}

local Rescue = {}

local lost: { [Player]: Lost } = {} -- by owner
local floors: { [Player]: Vector3 } = {} -- where a courier with a cargo last stood
local askedAt: { [Player]: number } = {}
local owed: { [string]: { helper: Player, id: string, since: number } } = {} -- the new contract of the owner -> who brought it
local pairsPaid: { [string]: number } = {}
local helps: { [number]: { number } } = {} -- by user id: when they helped

local function helpedBy(player: Player): Lost?
	for _, record in lost do
		if record.helper == player then
			return record
		end
	end
	return nil
end

-- Writes down where the owner is while somebody brings them something: a helper may be too far away to have them here.
local function mark(record: Lost, avatar: CourierService.Avatar?)
	local at = if avatar then avatar.root.Position else nil
	local known = record.owner:GetAttribute("FieldAt")
	if at == nil or typeof(known) ~= "Vector3" or (known - at).Magnitude > 4 then
		record.owner:SetAttribute("FieldAt", at)
	end
end

local function hide(record: Lost)
	if record.prop then
		record.prop:Destroy()
		record.prop = nil
	end
	if record.rig then
		record.rig:Destroy()
		record.rig = nil
	end
end

local function lay(record: Lost)
	hide(record)
	local asset = DeliveryConfig.Templates[record.templateId].cargo.asset
	record.carried = false
	record.prop = Props.new(asset, CFrame.new(record.point + Vector3.new(0, 0.7, 0)), Vector3.new(1.5, 1.25, 1.5), Color3.fromRGB(160, 110, 60), { Beacon = true })
end

local function close(record: Lost, key: string?)
	if lost[record.owner] ~= record then
		return
	end
	lost[record.owner] = nil
	record.owner:SetAttribute("FieldAt", nil)
	hide(record)
	Invites.close(record.id)
	for _, player in { record.owner, record.helper :: any } do
		if key then
			CourierService.tell(player, "FIELD", { key = key })
		end
		CourierService.refresh(player)
	end
	if record.helper then
		CourierService.dress(record.helper)
	end
end

-- The helper is out of it; the cargo lies where it was, and its owner may ask again.
local function letGo(record: Lost, key: string)
	local helper = record.helper
	record.helper = nil
	record.till = math.max(record.till, time() + RESCUE.KeepSeconds / 2)
	lay(record)
	CourierService.tell(record.owner, "FIELD", { key = key })
	CourierService.refresh(record.owner)
	if helper then
		CourierService.refresh(helper)
	end
end

local function pairOf(a: Player, b: Player): string
	return `{math.min(a.UserId, b.UserId)}/{math.max(a.UserId, b.UserId)}`
end

-- Would this helper be paid for this owner now?
local function mayHelp(helper: Player, owner: Player, now: number): boolean
	local recent = {}
	for _, at in helps[helper.UserId] or {} do
		if now - at < 3600 then
			table.insert(recent, at)
		end
	end
	helps[helper.UserId] = recent
	local paid = pairsPaid[pairOf(helper, owner)]
	return #recent < RESCUE.HelpsPerHour and (paid == nil or now - paid >= RESCUE.PairSeconds) and CourierService.mayEarn(helper, "CARGO_RESCUE")
end

local function onEnded(player: Player, contract: ContractRules.Contract, status: string, reason: string)
	owed[contract.id] = nil
	local point = floors[player]
	floors[player] = nil
	-- A cargo that was thrown away is not lost, and one that was found once is not looked for again.
	if status ~= "FAILED" or contract.locksAt == 0 or contract.share < 1 or point == nil then
		return
	end
	local ward = Atlas.wardAt(point + FEET)
	if ward == nil then
		return
	end
	if lost[player] then
		close(lost[player])
	end
	local hurt = if contract.template.kind == "FRAGILE" then RESCUE.Hurt else 0
	local record: Lost = {
		id = HttpService:GenerateGUID(false),
		owner = player,
		templateId = contract.template.id,
		condition = math.max(0, contract.condition - hurt),
		point = point,
		region = CityMap.regionOf(ward) :: string,
		till = time() + RESCUE.KeepSeconds,
		helper = nil,
		carried = false,
		since = 0,
		prop = nil,
		rig = nil,
	}
	lost[player] = record
	lay(record)
end

local function onDelivered(player: Player, contract: ContractRules.Contract)
	local debt = owed[contract.id]
	owed[contract.id] = nil
	if debt == nil or debt.helper.Parent == nil or not mayHelp(debt.helper, player, os.time()) then
		return
	end
	if CourierService.award(debt.helper, "CARGO_RESCUE", debt.id, debt.since) then
		local now = os.time()
		pairsPaid[pairOf(debt.helper, player)] = now
		table.insert(helps[debt.helper.UserId], now)
		CourierService.tell(player, "FIELD", { key = "rescue.thanks", name = debt.helper.DisplayName })
	end
end

-- Gives the cargo back into the owner's hands. nil when it worked.
local function giveBack(record: Lost): string?
	local owner, helper = record.owner, record.helper
	lost[owner] = nil -- first: only then is the owner free for a contract
	local id = CourierService.resume(owner, record.templateId, record.condition, RESCUE.Share)
	if id == nil then
		lost[owner] = record
		return "NOT_READY"
	end
	if helper then
		owed[id] = { helper = helper, id = record.id, since = record.since }
	end
	lost[owner] = record
	record.helper = nil
	close(record)
	if helper then
		CourierService.tell(helper, "FIELD", { key = "rescue.returned", name = owner.DisplayName })
		CourierService.refresh(helper)
	end
	return nil
end

-- Runs a few times a second.
function Rescue.step(now: number)
	for player, record in table.clone(lost) do
		local helper = record.helper
		if now >= record.till then
			close(record, "rescue.gone")
		elseif helper then
			local avatar = CourierService.avatarOf(helper)
			if avatar == nil or avatar.root:GetAttribute("GT_State") == "RECOVERING" then
				letGo(record, "rescue.dropped")
			else
				mark(record, CourierService.avatarOf(player))
			end
		end
		if player.Parent == nil then
			close(record)
		end
	end
end

-- Runs every step: the floor under every courier who carries a cargo.
function Rescue.watch()
	for _, player in game:GetService("Players"):GetPlayers() do
		local avatar = CourierService.avatarOf(player)
		if avatar and avatar.root:GetAttribute("GT_State") == "GROUNDED" and CourierService.carries(player) then
			floors[player] = avatar.root.Position - FEET
		end
	end
end

function Rescue.start()
	CourierService.hook("ended", onEnded)
	CourierService.hook("delivered", onDelivered)
	CourierService.hook("left", function(player: Player)
		floors[player], askedAt[player] = nil, nil
		if lost[player] then
			close(lost[player], "rescue.left")
		end
		local helping = helpedBy(player)
		if helping then
			letGo(helping, "rescue.dropped")
		end
	end)
	CourierService.hook("busy", function(player: Player): string?
		if helpedBy(player) then
			return "HELPING"
		end
		local record = lost[player]
		return if record and record.helper then "HELP_COMING" else nil
	end)
	CourierService.addState("lost", function(player)
		local record = lost[player]
		return if record
			then { id = record.id, templateId = record.templateId, point = record.point, till = record.till - time() + workspace:GetServerTimeNow(), helper = if record.helper then record.helper.DisplayName else nil, carried = record.carried }
			else nil
	end)
	CourierService.addState("helping", function(player)
		local record = helpedBy(player)
		return if record
			then { id = record.id, templateId = record.templateId, point = record.point, till = record.till - time() + workspace:GetServerTimeNow(), owner = record.owner.DisplayName, ownerId = record.owner.UserId, carried = record.carried }
			else nil
	end)

	CourierService.register("RESCUE_ASK", function(player, _, id)
		local record, now = lost[player], time()
		if record == nil or record.id ~= id then
			return "GONE"
		elseif record.helper then
			return "HELP_COMING"
		elseif askedAt[player] and now - askedAt[player] < RESCUE.AskCooldown then
			return "ASKED"
		end
		local helpers = Invites.candidates(player, function(other: Player)
			local account = CourierService.accountOf(other)
			return account ~= nil and Regions.mayVisit(account.faction, record.region)
		end)
		if helpers[1] == nil then
			return "NOBODY"
		end
		askedAt[player] = now
		record.till = math.max(record.till, now + FieldConfig.INVITE_SECONDS + 5)
		Invites.send(record.id, "RESCUE", player, helpers, FieldConfig.INVITE_SECONDS, { ward = Atlas.wardAt(record.point + FEET) or "" }, function(helper)
			if lost[player] ~= record or record.helper then
				return "GONE"
			end
			record.helper, record.since = helper, os.time()
			record.till = time() + RESCUE.WorkSeconds
			CourierService.tell(player, "FIELD", { key = "rescue.coming", name = helper.DisplayName })
			CourierService.refresh(player)
			return nil
		end)
		CourierService.tell(player, "FIELD", { key = "rescue.asked" })
		return nil
	end)
	-- Its owner takes it up again, alone.
	CourierService.register("RESCUE_FETCH", function(player, avatar, id)
		local record = lost[player]
		if record == nil or record.id ~= id or record.helper then
			return "GONE"
		elseif not Spots.isAt(avatar.root.Position, record.point, REACH) then
			return "WRONG_PLACE"
		end
		return giveBack(record)
	end)
	CourierService.register("RESCUE_TAKE", function(player, avatar, id)
		local record = helpedBy(player)
		if record == nil or record.id ~= id or record.carried then
			return "GONE"
		elseif not Spots.isAt(avatar.root.Position, record.point, REACH) then
			return "WRONG_PLACE"
		end
		hide(record)
		record.carried = true
		local template = DeliveryConfig.Templates[record.templateId]
		record.rig = Props.carry(avatar.character, template.cargo.asset, template.cargo.labelKey, template.kind)
		CourierService.refresh(record.owner)
		return nil
	end)
	CourierService.register("RESCUE_HAND", function(player, avatar, id)
		local record = helpedBy(player)
		if record == nil or record.id ~= id or not record.carried then
			return "GONE"
		end
		local owner = CourierService.avatarOf(record.owner)
		if owner == nil or (owner.root.Position - avatar.root.Position).Magnitude > REACH then
			return "WRONG_PLACE"
		end
		return giveBack(record)
	end)
	-- Whoever does not want it any more, the owner or the helper.
	CourierService.register("RESCUE_LEAVE", function(player, _, id)
		local helping, own = helpedBy(player), lost[player]
		if helping and helping.id == id then
			letGo(helping, "rescue.dropped")
		elseif own and own.id == id then
			close(own, "rescue.given_up")
		end
		return nil
	end)
end

return Rescue
