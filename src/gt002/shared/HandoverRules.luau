--!strict
-- HandoverRules: the short picture of a parcel that changes hands, after the server has said that it did. Pure.
--
-- A delivery is over before any of this begins: the picture never waits for anything, holds nobody and decides nothing.

export type Frame = { parcel: number, slip: number, stamp: number, fade: number }
export type Way = { from: Vector3, to: Vector3, rise: number }

local HandoverRules = {}

HandoverRules.FLY_SECONDS = 0.42 -- from the courier to whoever receives it
HandoverRules.STAMP_AT = 0.5
HandoverRules.STAMP_SECONDS = 0.12
HandoverRules.LEAVES_AT = 1.5
HandoverRules.SECONDS = 1.85
HandoverRules.REACH = 15 -- studs to the person who takes it; nobody that near: it goes onto the floor ahead

-- Where in the picture it is, `elapsed` seconds after the receipt. `parcel` 0 with the courier, 1 with the other one.
function HandoverRules.frame(elapsed: number): Frame
	local fly = math.clamp(elapsed / HandoverRules.FLY_SECONDS, 0, 1)
	local stamp = math.clamp((elapsed - HandoverRules.STAMP_AT) / HandoverRules.STAMP_SECONDS, 0, 1)
	return {
		parcel = fly * fly * (3 - 2 * fly),
		slip = math.clamp((elapsed - HandoverRules.FLY_SECONDS * 0.7) / 0.12, 0, 1),
		stamp = stamp,
		fade = math.clamp((elapsed - HandoverRules.LEAVES_AT) / (HandoverRules.SECONDS - HandoverRules.LEAVES_AT), 0, 1),
	}
end

function HandoverRules.point(way: Way, share: number): Vector3
	return way.from:Lerp(way.to, share) + Vector3.new(0, 4 * way.rise * share * (1 - share), 0)
end

-- A receipt is shown once, whatever comes twice.
function HandoverRules.newMemory(): { [string]: boolean }
	return {}
end
function HandoverRules.isNew(memory: { [string]: boolean }, receipt: any): boolean
	local id = if type(receipt) == "table" then receipt.contractId else nil
	if type(id) ~= "string" or memory[id] then
		return false
	end
	memory[id] = true
	return true
end

-- The names of what an avatar carries that is a parcel; the lock, the hook and the gear are not.
local PARCELS = { CargoBoxRoof7 = true, CrateMedium = true, CrateFragile = true, CrateGlass = true, CrateHeavy = true, ParcelFragile = true, ParcelGlass = true, GreatCargo = true, Manifest = true }
function HandoverRules.isParcel(asset: any): boolean
	return type(asset) == "string" and PARCELS[asset] == true
end

return HandoverRules
