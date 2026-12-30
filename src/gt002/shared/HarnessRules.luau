--!strict
-- HarnessRules: the Gravity Lock Harness as a sequence of moments. Pure: from what the avatar asks for and what the server
-- has confirmed to where the clip is and which moments happen now. HarnessLook draws it, and nothing here holds anybody.
--
--   reach   the hand has the clip          as soon as the avatar asks (its own client guesses that)
--   throw   the clip is on its way         only once the server says it hangs
--   lock    the clip is on the ring        once, one sound
--   free    it lets go again               once, one sound, and only after a lock
--
-- A guess that the server takes back puts the clip on the belt again without a word.

export type Harness = { reach: number, throw: number, locked: boolean, ring: string, held: number, strain: number, creakAt: number }
export type Moment = "LOCK" | "RELEASE" | "CREAK"

local HarnessRules = {}

HarnessRules.REACH_SECONDS = 0.08
HarnessRules.THROW_SECONDS = 0.12
HarnessRules.REEL_SECONDS = 0.24
HarnessRules.STOW_SECONDS = 0.14
HarnessRules.CREAK_AFTER, HarnessRules.CREAK_EVERY = 1.4, 6.5 -- seconds; the pull has to last before the strap speaks

function HarnessRules.new(): Harness
	return { reach = 0, throw = 0, locked = false, ring = "", held = 0, strain = 0, creakAt = HarnessRules.CREAK_AFTER }
end

-- `asked` is the ring the avatar believes to hang on, `confirmed` the one the server says; `pulled` while gravity is UP.
-- `spread` is any number from 0 to 1 and keeps two harnesses from creaking together.
function HarnessRules.step(harness: Harness, asked: string?, confirmed: string?, pulled: boolean, spread: number, deltaTime: number): { Moment }
	local moments: { Moment } = {}
	local ring = if asked ~= nil and asked == confirmed then asked else nil
	if harness.locked and harness.ring ~= ring then -- also from one ring straight to another
		harness.locked = false
		table.insert(moments, "RELEASE")
	end
	if asked then
		harness.reach = math.min(1, harness.reach + deltaTime / HarnessRules.REACH_SECONDS)
	elseif harness.throw == 0 then
		harness.reach = math.max(0, harness.reach - deltaTime / HarnessRules.STOW_SECONDS)
	end
	if ring and (harness.ring == ring or harness.throw == 0) then
		harness.ring = ring
		harness.throw = math.min(1, harness.throw + deltaTime / HarnessRules.THROW_SECONDS)
		if harness.throw == 1 and not harness.locked then
			harness.locked, harness.held, harness.strain, harness.creakAt = true, 0, 0, HarnessRules.CREAK_AFTER
			table.insert(moments, "LOCK")
		end
	else
		harness.throw = math.max(0, harness.throw - deltaTime / HarnessRules.REEL_SECONDS)
	end
	if not harness.locked then
		harness.held = 0
		return moments
	end
	harness.held += deltaTime
	if pulled then
		harness.strain += deltaTime
		if harness.strain >= harness.creakAt then
			harness.creakAt = harness.strain + HarnessRules.CREAK_EVERY * (0.8 + 0.6 * math.clamp(spread, 0, 1))
			table.insert(moments, "CREAK")
		end
	end
	return moments
end

-- Where on the belt the cable leaves: the point of its oval that looks at the ring, so it never runs through the body.
function HarnessRules.leaves(way: Vector3, half: Vector2): Vector3
	local flat = Vector2.new(way.X, way.Z)
	if flat.Magnitude < 1e-3 then
		return Vector3.new(0, 0, -half.Y)
	end
	local unit = flat.Unit
	local r = 1 / math.sqrt((unit.X / half.X) ^ 2 + (unit.Y / half.Y) ^ 2)
	return Vector3.new(unit.X * r, 0, unit.Y * r)
end

-- How far the cable hangs through, in studs: straight under a pull, a shallow bow while its courier stands.
function HarnessRules.slack(length: number, throw: number, pulled: boolean): number
	local loose = if pulled and throw == 1 then 0 else 0.16
	return math.min(length * loose + (1 - throw) * length * 0.12, 1.1)
end

return HarnessRules
