--!strict
-- FactionTransfer: a PROTOTYPE of how a courier could change sides one day. Nothing in the game calls it, it is switched off,
-- and it has no price, no product and no shop: what such a change would cost, or whether it will ever exist, is not decided.
-- It is here so that the rules of a safe change can be tested before anybody promises one.
--
-- What must hold: only somebody who has nothing going on, at a safe place, once in a while, after reading what it means. The
-- whole change is one write of the profile, or none. Asked again with the same request it changes nothing more. Credits,
-- everything owned, licences, errands and the reputation with both sides stay; equipment of the other workshop is only taken
-- off, and is on again after a change back.

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local GravityTown = game:GetService("ReplicatedStorage"):WaitForChild("GravityTown")
local Gear = require(GravityTown:WaitForChild("Gear"))
local Regions = require(GravityTown:WaitForChild("Regions"))
local ProfileSchema = require(script.Parent.ProfileSchema)

-- What the server sees of the courier at this moment.
export type Situation = { atHub: boolean, contract: boolean, cargo: boolean, round: boolean, crew: boolean, trial: boolean }
export type Request = { id: string, to: string, confirmed: boolean }
export type Refusal =
	"OFF" | "BAD_REQUEST" | "NO_SIDE" | "SAME_SIDE" | "NOT_AT_HUB" | "BUSY" | "NOT_CONFIRMED" | "TOO_SOON" | "IN_USE" | "UNREADABLE" | "UNAVAILABLE"

local FactionTransfer = {}

FactionTransfer.ENABLED = false
FactionTransfer.COOLDOWN_SECONDS = 30 * 24 * 3600 -- a hypothesis
FactionTransfer.JOURNAL = 10 -- changes that are remembered

-- Only a test may switch it on, and only in Studio.
function FactionTransfer.isOn(): boolean
	local dev = if RunService:IsStudio() then ServerStorage:FindFirstChild("GravityLabDev") else nil
	return FactionTransfer.ENABLED or (dev ~= nil and dev:GetAttribute("FactionTransfer") == true)
end

local function journalOf(data: any): { any }
	return if type(data.transfers) == "table" then data.transfers else {}
end

local function find(data: any, id: string): any?
	for _, entry in journalOf(data) do
		if type(entry) == "table" and entry.id == id then
			return entry
		end
	end
	return nil
end

-- Why this change may not happen now, or nil. Pure.
function FactionTransfer.check(data: any, request: Request, situation: Situation, now: number): Refusal?
	if type(request) ~= "table" or type(request.id) ~= "string" or #request.id == 0 or #request.id > 64 or not Regions.isFaction(request.to) then
		return "BAD_REQUEST"
	elseif data.factionId == nil then
		return "NO_SIDE" -- the first choice is free and belongs to the prologue
	elseif data.factionId == request.to then
		return "SAME_SIDE"
	elseif situation.contract or situation.cargo or situation.round or situation.crew or situation.trial then
		return "BUSY"
	elseif not situation.atHub then
		return "NOT_AT_HUB"
	elseif not request.confirmed then
		return "NOT_CONFIRMED"
	end
	local journal = journalOf(data)
	local last = journal[#journal]
	if last and type(last.at) == "number" and now - last.at < FactionTransfer.COOLDOWN_SECONDS then
		return "TOO_SOON"
	end
	return nil
end

-- What somebody reads before they say yes: what comes off, what comes back, and with what name they arrive. Pure.
function FactionTransfer.preview(data: any, to: string): { off: { string }, on: { string }, reputation: number, credits: number }
	local off, on = {}, {}
	local worn = Gear.sanitize(data.loadout, data.upgrades)
	local before = Gear.sanitize(if type(data.wornBy) == "table" then data.wornBy[to] else nil, data.upgrades)
	for _, slot in Gear.Slots do
		local item, old = Gear.List[worn[slot] or ""], Gear.List[before[slot] or ""]
		if item and not Gear.isOf(item, to) then
			table.insert(off, item.id)
		end
		if old and Gear.isOf(old, to) then
			table.insert(on, old.id)
		end
	end
	return { off = off, on = on, reputation = data.reputation[to] or 0, credits = data.credits }
end

-- The profile after the change. `data` itself is left as it is. Pure.
function FactionTransfer.apply(data: any, request: Request, now: number): any
	local from, new = data.factionId, table.clone(data)
	local worn = Gear.sanitize(data.loadout, data.upgrades)
	new.factionId = request.to
	new.wornBy = if type(data.wornBy) == "table" then table.clone(data.wornBy) else {}
	new.wornBy[from] = worn
	new.loadout = {}
	for _, slot in Gear.Slots do
		local item = Gear.List[worn[slot] or ""]
		if item and Gear.isOf(item, request.to) then
			new.loadout[slot] = item.id
		end
	end
	for _, id in FactionTransfer.preview(data, request.to).on do
		new.loadout[Gear.List[id].slot] = id
	end
	new.transfers = table.clone(journalOf(data))
	table.insert(new.transfers, { id = request.id, from = from, to = request.to, at = now })
	while #new.transfers > FactionTransfer.JOURNAL do
		table.remove(new.transfers, 1)
	end
	return new
end

-- One change against a store, as one write. `sessionId` is the lock of whoever has the profile open, nil for nobody. A failure
-- says UNAVAILABLE: the same request may then be sent again, whether the first one was written or not.
function FactionTransfer.run(backend: any, key: string, sessionId: string?, request: Request, situation: Situation, now: number): Refusal?
	if not FactionTransfer.isOn() then
		return "OFF"
	end
	local refusal: Refusal? = nil
	local ok = pcall(function()
		backend:update(key, function(raw)
			refusal = nil
			local record = if raw == nil then nil else (ProfileSchema.read(raw))
			if record == nil then
				refusal = "UNREADABLE"
				return nil
			elseif record.session and record.session.id ~= sessionId then
				refusal = "IN_USE"
				return nil
			elseif type(request) == "table" and type(request.id) == "string" and find(record.data, request.id) then
				return nil -- done before: a second answer to the same question
			end
			refusal = FactionTransfer.check(record.data, request, situation, now)
			if refusal then
				return nil
			end
			record.data = FactionTransfer.apply(record.data, request, now)
			record.revision += 1
			record.savedAt = now
			return record
		end)
	end)
	return if ok then refusal else "UNAVAILABLE"
end

return FactionTransfer
