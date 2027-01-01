--!strict
-- RayRules: the Orbital Ray (GT-M03-S06.1, board GT-S061-V07). While the town pulls DOWN it circles high over the refuge of the
-- north, out of everybody's reach; when it pulls UP it dives under the round ceiling there, which is a floor then, and can be met
-- by whoever rose to it. Before the next turn it climbs away again and keeps its wounds. It fights by the grammar of the other
-- creatures (CreatureRules); what is here is when it comes and goes, how much there is of it, and who took part.
--
-- Pure. The times are those of the town's clock: nothing here turns gravity or moves the clock.

local RayRules = {}

RayRules.VERSION = "RY-1"
RayRules.FLAG = "ev1.ray" -- how often somebody helped to calm it
RayRules.CEILING = Vector3.new(36, 372, -823) -- the middle of the floor above, at its underside
RayRules.RADIUS = 24.6
RayRules.REFUGE = Vector3.new(36, 326, -823) -- where the cables land, below it
RayRules.Sky = { at = Vector3.new(36, 392, -823), radius = 60, pace = 0.23 } -- its circle: studs, radians a second
RayRules.COMES = 2 -- seconds after the turn UP
RayRules.LEAVES = 6.5 -- seconds before the turn DOWN
RayRules.WORTH = 15 -- with less than this to fight in it stays away
RayRules.DIVE = 2.4 -- seconds down or up
RayRules.CALM = 240 -- seconds that it circles in peace once it was calmed
RayRules.MOST = 4
RayRules.SHARE = 28 -- damage that counts as having taken part: two strikes, or one while it hangs open
RayRules.NEAR = 78 -- studs around the refuge in which one is told about it

local FIRST, MORE = 420, 200
local QUARTER = math.pi / 2

-- How much there is of it for so many at once.
function RayRules.health(count: number): number
	return FIRST + MORE * (math.clamp(count, 1, RayRules.MOST) - 1)
end

function RayRules.comes(isUp: boolean, elapsed: number, remaining: number): boolean
	return isUp and elapsed >= RayRules.COMES and remaining >= RayRules.LEAVES + RayRules.WORTH
end

function RayRules.leaves(isUp: boolean, remaining: number): boolean
	return not isUp or remaining <= RayRules.LEAVES
end

-- Seconds until it can come down the next time.
function RayRules.waits(isUp: boolean, elapsed: number, remaining: number, downSeconds: number): number
	if not isUp then
		return remaining + RayRules.COMES
	elseif elapsed < RayRules.COMES then
		return RayRules.COMES - elapsed
	end
	return remaining + downSeconds + RayRules.COMES
end

-- It dives between the ribs that carry the ceiling, which stand on the diagonals: its circle is timed so that it stands over one
-- of the four open sides when it is time. Radians a second.
function RayRules.pace(seconds: number): number
	if seconds < 3 then
		return RayRules.Sky.pace
	end
	return math.max(1, math.round(RayRules.Sky.pace * seconds / QUARTER)) * QUARTER / seconds
end

-- The open side nearest to this point, as an angle.
function RayRules.side(from: Vector3): number
	local offset = from - RayRules.Sky.at
	return math.round(math.atan2(offset.Z, offset.X) / QUARTER) * QUARTER
end

function RayRules.onCircle(angle: number): Vector3
	return RayRules.Sky.at + Vector3.new(math.cos(angle) * RayRules.Sky.radius, 0, math.sin(angle) * RayRules.Sky.radius)
end

-- Is somebody up there with it?
function RayRules.isInside(position: Vector3): boolean
	local offset = position - RayRules.CEILING
	return offset.Y < 1 and offset.Y > -14 and Vector3.new(offset.X, 0, offset.Z).Magnitude <= RayRules.RADIUS
end

function RayRules.tookPart(damage: number?): boolean
	return (damage or 0) >= RayRules.SHARE
end

return RayRules
