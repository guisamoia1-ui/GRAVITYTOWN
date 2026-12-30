--!strict
-- MurmurRules: who says what in the squares, and when not. Pure. Two people who stand together are a pair; after a pair has
-- spoken it is quiet for a while, the whole square waits a moment too, and no line comes back before the others were said.

export type Talker = { place: Vector3, id: string, trade: number }
export type Pair = { key: string, places: { Vector3 } }
export type Chosen = { key: string, places: { Vector3 }, line: number }
export type Memory = { spokeAt: { [string]: number }, next: number, freeAt: number }

local MurmurRules = {}

MurmurRules.PAIRS = 6
MurmurRules.TOGETHER = 7 -- studs
MurmurRules.PAIR_REST = 40 -- seconds before the same two speak again
MurmurRules.REST, MurmurRules.REST_MORE = 10, 15 -- between two talks anywhere: 10 to 25 seconds

function MurmurRules.new(): Memory
	return { spokeAt = {}, next = 1, freeAt = 0 }
end

function MurmurRules.key(pair: number, turn: number): string
	return `murmur.{pair}.{if turn == 1 then "a" else "b"}`
end

function MurmurRules.pairsOf(talkers: { Talker }): { Pair }
	local found: { Pair } = {}
	local taken: { [number]: boolean } = {}
	for index, one in talkers do
		local best, away: number = nil :: number?, MurmurRules.TOGETHER
		for other = index + 1, #talkers do
			local distance = (talkers[other].place - one.place).Magnitude
			if not taken[index] and not taken[other] and distance < away then
				best, away = other, distance
			end
		end
		if best then
			taken[index], taken[best] = true, true
			local a, b = one.id, talkers[best].id
			table.insert(found, { key = if a < b then a .. "+" .. b else b .. "+" .. a, places = { one.place, talkers[best].place } })
		end
	end
	return found
end

-- The pair that speaks now, or nil. Remembers it.
function MurmurRules.choose(memory: Memory, found: { Pair }, ear: Vector3, now: number, dice: number): Chosen?
	if now < memory.freeAt then
		return nil
	end
	local best, away: number = nil :: Pair?, math.huge
	for _, pair in found do
		local last = memory.spokeAt[pair.key]
		local distance = (pair.places[1] - ear).Magnitude
		if (last == nil or now - last > MurmurRules.PAIR_REST) and distance < away then
			best, away = pair, distance
		end
	end
	if best == nil then
		return nil
	end
	local line = memory.next
	memory.next = line % MurmurRules.PAIRS + 1
	memory.spokeAt[best.key] = now
	memory.freeAt = now + MurmurRules.REST + MurmurRules.REST_MORE * math.clamp(dice, 0, 1)
	return { key = best.key, places = best.places, line = line }
end

-- Seconds that a line stays, for somebody who reads it.
function MurmurRules.reading(text: string): number
	return math.clamp(1.1 + #text * 0.055, 2, 5)
end

return MurmurRules
