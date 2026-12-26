--!strict
-- MemoryBackend: a data store that lives in this server's memory, for Studio and tests. It behaves like the real one
-- where it matters: values pass through JSON, a request takes time, a transform may run twice, and a request may fail
-- before or after it was written. Everything in it is gone when the server closes: it is NOT saving.

local HttpService = game:GetService("HttpService")

export type Fault = "BEFORE" | "AFTER" | "TWICE" -- failed unwritten; written but reported as failed; transform run twice

local MemoryBackend = {}
MemoryBackend.__index = MemoryBackend

function MemoryBackend.new(latency: number?)
	return setmetatable({
		name = "MEMORY",
		durable = false,
		latency = latency or 0,
		values = {} :: { [string]: string }, -- JSON by key
		faults = {} :: { Fault }, -- for the next requests, in order
		requests = 0,
		writes = 0,
	}, MemoryBackend)
end

function MemoryBackend.read(self: any, key: string): any
	local text = self.values[key]
	return if text then HttpService:JSONDecode(text) else nil
end

function MemoryBackend.write(self: any, key: string, value: any)
	self.values[key] = HttpService:JSONEncode(value)
end

function MemoryBackend.update(self: any, key: string, transform: (any) -> any, _userIds: { number }?)
	self.requests += 1
	local fault = table.remove(self.faults, 1)
	if self.latency > 0 then
		task.wait(self.latency)
	end
	if fault == "BEFORE" then
		error("502: simulated failure", 0)
	elseif fault == "TWICE" then
		transform(self:read(key))
	end
	local value = transform(self:read(key))
	if value ~= nil then
		self:write(key, value)
		self.writes += 1
	end
	if fault == "AFTER" then
		error("504: simulated failure after the write", 0)
	end
end

return MemoryBackend
