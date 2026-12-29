--!strict
-- ProfileStore: opens, saves and closes profiles on a backend, for one server. It knows nothing about players.
--
--   * One server at a time: opening writes a lock into the record in the same atomic request that reads it. A server that
--     no longer holds the lock can never write again, so an old copy cannot overwrite a newer one.
--   * Whole records: every save writes the complete data, never a difference. Repeating one changes nothing.
--   * A failed request may still have been written. Each save carries its own mark, so a retry recognises its own work.
--   * Requests of one key run one after the other, retries included.

local HttpService = game:GetService("HttpService")

local ProfileConfig = require(script.Parent.ProfileConfig)
local ProfileSchema = require(script.Parent.ProfileSchema)

export type Backend = { update: (self: any, key: string, transform: (any) -> any, userIds: { number }?) -> (), durable: boolean, name: string }
export type Handle = { key: string, id: string, userIds: { number }, saves: number, open: boolean, data: any, revision: number }
export type Clock = { now: () -> number, wait: (number) -> (), random: () -> number }
export type Refusal = "LOCKED" | "UNREADABLE" | "NEWER" | "UNAVAILABLE" | "LOST"

local ProfileStore = {}
ProfileStore.__index = ProfileStore

local realClock: Clock = {
	now = os.time,
	wait = function(seconds)
		task.wait(seconds)
	end,
	random = math.random,
}

function ProfileStore.new(backend: Backend, serverId: string, clock: Clock?)
	return setmetatable({
		backend = backend,
		serverId = serverId,
		clock = clock or realClock,
		busy = {} :: { [string]: { thread } }, -- keys with a request running, and who waits for them in order
		held = {} :: { [string]: Handle }, -- profiles this server has open
		lastError = "",
	}, ProfileStore)
end

local function inTurn(self: any, key: string, work: () -> ...any): ...any
	local line = self.busy[key]
	if line then
		table.insert(line, coroutine.running())
		coroutine.yield()
	else
		self.busy[key] = {}
	end
	local results = table.pack(pcall(work))
	local following = table.remove(self.busy[key], 1)
	if following then
		task.spawn(following)
	else
		self.busy[key] = nil
	end
	if not results[1] then
		error(results[2], 0)
	end
	return table.unpack(results, 2, results.n)
end

-- Seconds before attempt number `attempt` + 1.
function ProfileStore.backoff(attempt: number, random: number): number
	local delay = math.min(ProfileConfig.RetryCapSeconds, ProfileConfig.RetryBaseSeconds * 2 ^ (attempt - 1))
	return math.min(ProfileConfig.RetryCapSeconds, delay * (1 + random * 0.5))
end

-- Seconds to leave the store alone after `failures` saves in a row that failed with all their retries. During an outage
-- a full server would otherwise ask more often than the limit of Roblox's data stores and make the outage worse.
function ProfileStore.rest(failures: number): number
	return math.min(ProfileConfig.RestCapSeconds, ProfileConfig.MinSaveGapSeconds * 2 ^ failures)
end

-- True once a request got through. `isWanted` ends the retries early.
local function request(self: any, key: string, transform: (any) -> any, userIds: { number }, isWanted: (() -> boolean)?): boolean
	for attempt = 1, ProfileConfig.Attempts do
		local ok, message = pcall(function()
			self.backend:update(key, transform, userIds)
		end)
		if ok then
			return true
		end
		self.lastError = tostring(message)
		if attempt == ProfileConfig.Attempts or (isWanted and not isWanted()) then
			return false
		end
		self.clock.wait(ProfileStore.backoff(attempt, self.clock.random()))
	end
	return false
end

-- Opens the profile of `key` for this server. Yields. LOCKED means that another server still has it; the side of the city
-- that it belongs to is told even then, because it never changes.
function ProfileStore.acquire(self: any, key: string, userIds: { number }, isWanted: (() -> boolean)?): (Handle?, Refusal?, string?)
	return inTurn(self, key, function(): (Handle?, Refusal?, string?)
		if self.held[key] then
			return nil, "LOCKED", self.held[key].data.factionId
		end
		local handle: Handle = { key = key, id = HttpService:GenerateGUID(false), userIds = userIds, saves = 0, open = false, data = nil, revision = 0 }
		local refusal: Refusal? = nil
		local side: string? = nil
		local got = request(self, key, function(raw)
			refusal = nil
			local record, problem = ProfileSchema.read(raw)
			if record == nil then
				refusal = problem
				return nil
			end
			local now = self.clock.now()
			local lock = record.session
			-- A lock of this same server is a leftover: this server knows that it has the profile closed.
			if lock and lock.server ~= self.serverId and now - lock.at < ProfileConfig.LockSeconds then
				refusal, side = "LOCKED", record.data.factionId
				return nil
			end
			record.session = { id = handle.id, server = self.serverId, at = now }
			record.revision += 1
			handle.data, handle.revision = record.data, record.revision
			return record
		end, userIds, isWanted)
		if not got then
			return nil, "UNAVAILABLE"
		elseif refusal then
			return nil, refusal, side
		end
		handle.open = true
		self.held[key] = handle
		return handle, nil
	end)
end

-- Stops holding a profile without a word to the store: its lock runs out by itself.
function ProfileStore.forget(self: any, handle: Handle)
	handle.open = false
	if self.held[handle.key] == handle then
		self.held[handle.key] = nil
	end
end

-- Saves the complete data and renews the lock, or gives it up when `closing`. Yields. nil when it is certainly stored.
-- After UNAVAILABLE the profile is still held: save it again, or `forget` it.
function ProfileStore.save(self: any, handle: Handle, data: any, closing: boolean?): Refusal?
	return inTurn(self, handle.key, function(): Refusal?
		if not handle.open then
			return "LOST"
		end
		handle.saves += 1
		local mark = `{handle.id}:{handle.saves}`
		local refusal: Refusal? = nil
		local got = request(self, handle.key, function(raw)
			refusal = nil
			if type(raw) == "table" and raw.write == mark then
				return nil -- an earlier attempt was written after all
			end
			local record = if raw == nil then nil else (ProfileSchema.read(raw))
			if record == nil or record.session == nil or record.session.id ~= handle.id then
				refusal = "LOST"
				return nil
			end
			local now = self.clock.now()
			record.data, record.savedAt, record.write = data, now, mark
			record.revision += 1
			record.session = if closing then nil else { id = handle.id, server = self.serverId, at = now }
			handle.revision = record.revision
			return record
		end, handle.userIds)
		if (closing and got) or refusal == "LOST" then
			self:forget(handle)
		end
		return if not got then "UNAVAILABLE" else refusal
	end)
end

return ProfileStore
