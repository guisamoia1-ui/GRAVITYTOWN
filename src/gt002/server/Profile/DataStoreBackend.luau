--!strict
-- DataStoreBackend: Roblox data stores behind the same interface as MemoryBackend. UpdateAsync reads and writes one key
-- atomically and runs the transform again when another server wrote in between; a transform that returns nil changes
-- nothing. The user ids go with every write, or the engine would clear them.

local DataStoreService = game:GetService("DataStoreService")

local DataStoreBackend = {}
DataStoreBackend.__index = DataStoreBackend

function DataStoreBackend.new(storeName: string)
	return setmetatable({ name = "DATASTORE", durable = true, storeName = storeName, store = nil :: DataStore? }, DataStoreBackend)
end

-- Yields. Errors when the request failed; then the write may or may not have happened.
function DataStoreBackend.update(self: any, key: string, transform: (any) -> any, userIds: { number }?)
	self.store = self.store or DataStoreService:GetDataStore(self.storeName) -- errors in an unpublished place
	self.store:UpdateAsync(key, function(raw: any, info: DataStoreKeyInfo?)
		local value = transform(raw)
		if value == nil then
			return nil
		end
		return value, userIds, if info then info:GetMetadata() else nil
	end)
end

return DataStoreBackend
