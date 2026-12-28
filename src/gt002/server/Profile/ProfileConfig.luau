--!strict
-- ProfileConfig: where and how often progress is saved.

local ProfileConfig = {}

-- A test namespace. Real players start in another one, decided by the creators; nothing is ever moved automatically.
ProfileConfig.StoreName = "CourierProfiles_Test1"
ProfileConfig.KeyPrefix = "User_" -- with the numeric id: the pattern Roblox's automated erasure requests look for

ProfileConfig.AutosaveSeconds = 60 -- also renews the lock
ProfileConfig.LockSeconds = 180 -- a server that stopped renewing is gone: another one may take the profile
ProfileConfig.MinSaveGapSeconds = 6 -- between two saves of one player; the first change after a pause is saved at once
-- What was earned, bought or granted does not wait that long: a server that dies takes along whatever was not saved yet. The
-- platform no longer asks for six seconds between two writes of a key (documentation of 18/12/2026), but it does count all
-- requests of an experience, so only a few in a row are quick.
ProfileConfig.QuickGapSeconds = 1
ProfileConfig.QuickSaves = 5 -- one comes back every MinSaveGapSeconds
ProfileConfig.CloseSeconds = 25 -- of the 30 the engine gives a server that shuts down

ProfileConfig.Attempts = 5
ProfileConfig.RetryBaseSeconds = 0.8
ProfileConfig.RetryCapSeconds = 16
ProfileConfig.LockedRetrySeconds = 5
ProfileConfig.RestCapSeconds = 60 -- longest pause between two rounds of retries; shorter than the lock lasts

return ProfileConfig
