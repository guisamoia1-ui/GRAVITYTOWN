--!strict
-- CargoRules: what the kinds of cargo ask of a courier and what a delivery pays in the end. Pure.
--
--   NORMAL    as it always was
--   FRAGILE   leaves with a condition of 100. A hard landing, seen by the server, takes some of it; at least 70% of the
--             Credits are always paid, and Reputation never changes
--   HEAVY     steers worse in the air until it is delivered or gone. It weighs nothing more, and the streets are the same
--   express   any contract may add one: a bonus for being there in time, counted from the pickup. Late pays as usual
--
-- A contract is priced once, by the server, from the template and from what the server itself saw (Ledger.pay).

local CargoRules = {}

export type Kind = "NORMAL" | "FRAGILE" | "HEAVY"

CargoRules.FULL = 100 -- condition at the pickup
CargoRules.IMPACT_SPEED = 28 -- studs/s, against the floor; walking off a kerb stays below it, a jump or a fall does not
CargoRules.IMPACT_LOSS = 15
CargoRules.IMPACT_PAUSE_SECONDS = 0.8 -- one landing counts once
CargoRules.FRAGILE_SHARE = 0.3 -- of the Credits, that depends on the condition
CargoRules.HEAVY_CONTROL = 0.75
CargoRules.EXPRESS_BONUS = 0.2

-- What one hard landing takes, whole points; halves are rounded up. `factor` is what the equipment lets through.
function CargoRules.loss(factor: number): number
	return math.floor(CargoRules.IMPACT_LOSS * math.clamp(factor, 0, 1) + 0.5)
end

function CargoRules.isHard(speed: number): boolean
	return speed == speed and speed >= CargoRules.IMPACT_SPEED
end

-- The Credits of a delivery and how much of them is the express bonus.
function CargoRules.payout(credits: number, kind: Kind?, condition: number, inTime: boolean): (number, number)
	local base = credits
	if kind == "FRAGILE" then
		local kept = math.clamp(condition, 0, CargoRules.FULL) / CargoRules.FULL
		base = math.floor(credits * (1 - CargoRules.FRAGILE_SHARE + CargoRules.FRAGILE_SHARE * kept) + 1e-6)
	end
	local bonus = if inTime then math.floor(credits * CargoRules.EXPRESS_BONUS + 1e-6) else 0
	return base + bonus, bonus
end

return CargoRules
