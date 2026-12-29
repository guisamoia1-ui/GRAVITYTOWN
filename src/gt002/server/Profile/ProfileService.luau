--!strict
-- ProfileService: keeps the account of every player who is here and saves it. It decides when; ProfileStore decides how.
--
-- The rule for everything shown to a player: "saved" means that the data store confirmed it, never that it was asked.
--
--   LOADING   the profile is on its way; nothing can be earned or spent yet
--   WAITING   another server is still closing this profile
--   READY     loaded; what was earned or bought is saved within about a second, the rest within a few
--   RETRYING  loaded, but the last save failed; it is tried again, and nothing in the account is lost meanwhile
--   GUEST     it could not be read: the player works from zero with an account that is never written anywhere
--   LOST      another server took the profile over: this one stops earning and never writes again

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Regions = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Regions"))
local Ledger = require(script.Parent.Parent.Ledger)
local DataStoreBackend = require(script.Parent.DataStoreBackend)
local MemoryBackend = require(script.Parent.MemoryBackend)
local ProfileConfig = require(script.Parent.ProfileConfig)
local ProfileSchema = require(script.Parent.ProfileSchema)
local ProfileStore = require(script.Parent.ProfileStore)

export type Status = "LOADING" | "WAITING" | "READY" | "RETRYING" | "GUEST" | "LOST"
type Session = {
	key: string,
	userIds: { number },
	status: Status,
	account: Ledger.Account?,
	side: string?, -- of a profile that is still held by another server
	handle: ProfileStore.Handle?,
	version: number, -- of the account, counted by `changed`
	savedVersion: number, -- the last one the store confirmed
	savedAt: number, -- os.clock() of the last attempt
	urgent: boolean, -- since that attempt something was earned, bought or granted
	quick: number, -- saves that may follow each other quickly
	failures: number, -- saves in a row that failed with all their retries
	restUntil: number, -- after such a save the store is left alone for a while
	autosaveAt: number,
	closing: boolean,
	choosing: boolean, -- a side of the city is being stored: nothing else is written until that is certain
	onChange: () -> (),
}

local POLL_SECONDS = 0.1
local CLOSE_ROUNDS = 6 -- of ProfileConfig.Attempts requests each

local ProfileService = {}

local store: any = nil
local sessions: { [Player]: Session } = {}
local closing = 0 -- profiles being saved for the last time

local function defaultKey(player: Player): string
	return ProfileConfig.KeyPrefix .. tostring(player.UserId)
end
local keyOf = defaultKey

-- Studio only: which profile a test client gets, so that one that comes back can be the same courier.
function ProfileService.setKeyOf(resolver: ((Player) -> string)?)
	if RunService:IsStudio() then
		keyOf = resolver or defaultKey
	end
end

function ProfileService.getStore(): any
	return store
end

function ProfileService.getAccount(player: Player): Ledger.Account?
	local session = sessions[player]
	return if session then session.account else nil
end

-- The side of the city this courier belongs to, as soon as it is known; nil for one who has not chosen yet.
function ProfileService.getSide(player: Player): string?
	local session = sessions[player]
	if session == nil then
		return nil
	end
	return if session.account then session.account.faction else session.side
end

function ProfileService.getState(player: Player): { status: Status, saved: boolean, durable: boolean }
	local session = sessions[player]
	return {
		status = if session then session.status else "LOADING",
		saved = session ~= nil and session.handle ~= nil and session.savedVersion == session.version,
		durable = store ~= nil and store.backend.durable,
	}
end

-- Call it after every change of an account. `urgent`: something was earned, bought or granted.
function ProfileService.changed(player: Player, urgent: boolean?)
	local session = sessions[player]
	if session then
		session.version += 1
		session.urgent = session.urgent or urgent == true
	end
end

-- Whether a changed account is saved now, so many seconds after the last attempt. Pure.
function ProfileService.isDue(seconds: number, urgent: boolean, quick: number): boolean
	return seconds >= ProfileConfig.MinSaveGapSeconds or (urgent and quick >= 1 and seconds >= ProfileConfig.QuickGapSeconds)
end

-- How many quick saves are left after a save, so many seconds after the one before. Pure.
function ProfileService.quickAfter(quick: number, seconds: number): number
	return math.max(0, math.min(ProfileConfig.QuickSaves, quick + seconds / ProfileConfig.MinSaveGapSeconds) - 1)
end

local function setStatus(session: Session, status: Status)
	session.status = status
	session.onChange()
end

-- `choice` is a side of the city that becomes this courier's once the store has it.
local function save(session: Session, last: boolean, choice: string?): ProfileStore.Refusal?
	local handle, account = session.handle, session.account
	if handle == nil or account == nil then
		return "LOST"
	end
	local version = session.version
	session.quick = ProfileService.quickAfter(session.quick, os.clock() - session.savedAt)
	session.savedAt, session.urgent = os.clock(), false
	session.autosaveAt = os.clock() + ProfileConfig.AutosaveSeconds
	local data = ProfileSchema.encode(account, handle.data)
	if choice then
		data.factionId = choice
	end
	local refusal = store:save(handle, data, last)
	if refusal == nil then
		account.faction = choice or account.faction
		session.savedVersion, session.failures = version, 0
		setStatus(session, "READY")
	elseif refusal == "UNAVAILABLE" then
		warn(`[Profile] a save failed and will be tried again: {store.lastError}`)
		session.failures += 1
		session.restUntil = os.clock() + ProfileStore.rest(session.failures)
		setStatus(session, "RETRYING")
	else
		warn("[Profile] a profile was taken over by another server; this one stops writing it")
		session.handle = nil
		setStatus(session, "LOST")
	end
	return refusal
end

local function keepSaved(session: Session)
	while session.handle and not session.closing do
		local now = os.clock()
		local dirty = session.version ~= session.savedVersion
		local due = (dirty and ProfileService.isDue(now - session.savedAt, session.urgent, session.quick)) or now >= session.autosaveAt
		if due and now >= session.restUntil and not session.choosing then
			save(session, false)
		end
		task.wait(POLL_SECONDS)
	end
end

local function load(session: Session)
	local tries = 0
	while not session.closing do
		local handle, refusal, side = store:acquire(session.key, session.userIds, function()
			return not session.closing
		end)
		if handle then
			session.handle = handle
			session.account = ProfileSchema.decode(handle.data)
			if session.closing then
				return -- `close` is waiting for it
			end
			session.autosaveAt = os.clock() + ProfileConfig.AutosaveSeconds * (0.5 + 0.5 * math.random()) -- not all at once
			setStatus(session, "READY")
			task.spawn(keepSaved, session)
			return
		elseif refusal == "LOCKED" then
			tries += 1
			session.side = side
			setStatus(session, "WAITING")
			store.clock.wait(math.min(tries, ProfileConfig.LockedRetrySeconds))
		else
			-- Broken, from a newer version, or out of reach. Whatever is stored stays exactly as it is.
			warn(`[Profile] playing without saved progress ({refusal}): {store.lastError}`)
			session.account = Ledger.new()
			setStatus(session, "GUEST")
			return
		end
	end
end

-- Loads in the background. `onChange` runs whenever the state of the profile changed.
function ProfileService.open(player: Player, onChange: () -> ())
	local session: Session = {
		key = keyOf(player),
		userIds = if player.UserId > 0 then { player.UserId } else {},
		status = "LOADING",
		account = nil,
		side = nil,
		handle = nil,
		version = 0,
		savedVersion = 0,
		savedAt = -math.huge,
		urgent = false,
		quick = ProfileConfig.QuickSaves,
		failures = 0,
		restUntil = -math.huge,
		autosaveAt = math.huge,
		closing = false,
		choosing = false,
		onChange = onChange,
	}
	sessions[player] = session
	task.spawn(load, session)
end

-- The one choice of a new courier. Yields until the store has confirmed it; until then the account belongs to nobody and
-- earns nothing. Returns whether it counts now. A choice that was made is never asked for or changed again.
function ProfileService.choose(player: Player, faction: string): boolean
	local session = sessions[player]
	local account = if session then session.account else nil
	if session == nil or account == nil or account.faction ~= nil or session.choosing or not Regions.isFaction(faction) then
		return false
	elseif session.handle == nil then
		if session.status ~= "GUEST" then
			return false
		end
		account.faction = faction -- nothing of a guest is written anywhere
		return true
	end
	session.choosing = true
	session.version += 1
	local refusal = save(session, false, faction)
	session.choosing = false
	return refusal == nil
end

-- Saves for the last time and gives the profile free. Yields until that is certain or hopeless.
function ProfileService.close(player: Player)
	local session = sessions[player]
	if session == nil then
		return
	end
	sessions[player] = nil
	session.closing = true
	session.onChange = function() end
	closing += 1
	while session.handle == nil and session.account == nil and store.busy[session.key] do
		task.wait(POLL_SECONDS) -- a load is still running: what it opened must be closed
	end
	while session.choosing do
		task.wait(POLL_SECONDS)
	end
	for _ = 1, CLOSE_ROUNDS do
		if session.handle == nil or save(session, true) ~= "UNAVAILABLE" then
			break
		end
	end
	if session.handle then
		store:forget(session.handle)
	end
	closing -= 1
end

-- `backend` is for tests. Studio never touches a data store unless ServerStorage.GravityLabDev.SaveBackend says so.
function ProfileService.start(backend: ProfileStore.Backend?, clock: ProfileStore.Clock?)
	if store then
		return
	end
	local dev = ServerStorage:FindFirstChild("GravityLabDev")
	local inStudio = RunService:IsStudio() and not (dev and dev:GetAttribute("SaveBackend") == "DATASTORE")
	local chosen: any = backend or (if inStudio then MemoryBackend.new() else DataStoreBackend.new(ProfileConfig.StoreName))
	local serverId = if game.JobId ~= "" then game.JobId else "studio"
	store = ProfileStore.new(chosen, serverId, clock)
	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			task.spawn(ProfileService.close, player)
		end
		local deadline = os.clock() + ProfileConfig.CloseSeconds
		while closing > 0 and os.clock() < deadline do
			task.wait()
		end
	end)
end

return ProfileService
