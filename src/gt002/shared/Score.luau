--!strict
-- Score: the music of the town as notes. Written for GRAVITYTOWN, note by note, nothing in it is taken from anywhere: Music
-- on each client plays it on the bell that every Roblox client carries, with a hall around it and long tones of filtered air
-- under it. It stands in for the recorded pieces M01 and M02 until those exist (assets/audio/MANIFEST.json).
--
-- A piece is bars of beats. `lead` holds {beat, key} for each bar, `chord` its harmony as keys (60 is the middle C), from
-- which the broken figure of the left hand is made; `air` are the long tones. Pure data and two pure functions.

export type Bar = { chord: { number }, lead: { { number } }, air: { number } }
export type Piece = { id: string, beatsPerMinute: number, beats: number, figure: { number }, rest: number, tick: boolean, bars: { Bar } }
export type Note = { beat: number, key: number, voice: "LEAD" | "FIGURE" | "TICK", loud: number }

local Score = {}

-- Chords in D, spread the way two hands lie. Five keys each: 1 the root below, then upwards.
local D9 = { 50, 57, 62, 64, 66 }
local A_C = { 49, 57, 61, 64, 69 }
local BM7 = { 47, 54, 62, 66, 69 }
local GM7 = { 43, 55, 59, 62, 66 }
local D_F = { 54, 57, 62, 66, 69 }
local EM7 = { 52, 55, 59, 62, 67 }
local ASUS = { 45, 57, 62, 64, 69 }
local A = { 45, 57, 61, 64, 69 }
local FM7 = { 54, 61, 64, 69, 73 }
local G9 = { 43, 55, 59, 62, 69 }

local function bar(chord: { number }, lead: { { number } }, ...: number): Bar
	return { chord = chord, lead = lead, air = { ... } }
end

local OPENING = { bar(D9, {}, 50, 57), bar(GM7, {}, 43, 59), bar(D9, { { 2, 78 } }, 50, 57), bar(ASUS, { { 0, 76 } }, 45, 64) }
local FIRST = {
	bar(D9, { { 0, 78 }, { 1.5, 76 }, { 2, 74 } }, 50, 66),
	bar(A_C, { { 0, 76 }, { 2, 69 } }, 49, 64),
	bar(BM7, { { 0, 71 }, { 1, 74 }, { 2, 78 } }, 47, 62),
	bar(GM7, { { 0, 79 }, { 1.5, 78 }, { 2, 74 } }, 43, 62),
	bar(D_F, { { 0, 81 }, { 2, 78 } }, 54, 62),
	bar(EM7, { { 0, 79 }, { 1, 76 }, { 2, 71 } }, 52, 59),
	bar(GM7, { { 0, 74 }, { 1.5, 76 }, { 2, 78 } }, 43, 59),
	bar(A, { { 0, 76 } }, 45, 61),
}
local SECOND = {
	bar(BM7, { { 0, 74 }, { 1, 73 }, { 2, 71 } }, 47, 66),
	bar(FM7, { { 0, 73 }, { 1.5, 69 } }, 54, 64),
	bar(G9, { { 0, 71 }, { 1, 74 }, { 2, 79 } }, 43, 62),
	bar(D_F, { { 0, 78 }, { 2, 81 } }, 54, 62),
	bar(EM7, { { 0, 83 }, { 1.5, 81 }, { 2, 79 } }, 52, 67),
	bar(BM7, { { 0, 78 }, { 1, 74 } }, 47, 66),
	bar(GM7, { { 0, 79 }, { 1, 78 }, { 2, 76 } }, 43, 62),
	bar(ASUS, { { 0, 76 }, { 1.5, 74 }, { 2, 73 } }, 45, 64),
}
-- The same thought again, an octave above here and there, and home at its end.
local AGAIN = {
	bar(D9, { { 0, 78 }, { 1, 81 }, { 1.5, 76 }, { 2, 74 } }, 50, 66),
	bar(A_C, { { 0, 76 }, { 1.5, 81 }, { 2, 85 } }, 49, 64),
	bar(BM7, { { 0, 86 }, { 1.5, 83 }, { 2, 78 } }, 47, 62),
	bar(GM7, { { 0, 79 }, { 1.5, 78 }, { 2, 74 } }, 43, 62),
	bar(D_F, { { 0, 81 }, { 2, 86 } }, 54, 62),
	bar(EM7, { { 0, 83 }, { 1, 79 }, { 2, 76 } }, 52, 59),
	bar(ASUS, { { 0, 74 }, { 1.5, 76 } }, 45, 62),
	bar(D9, { { 0, 74 } }, 50, 57),
}
local BREATH = {
	bar(GM7, { { 1, 83 } }, 43, 62), bar(A, { { 1, 81 } }, 45, 61), bar(FM7, { { 0, 78 }, { 2, 76 } }, 54, 57), bar(BM7, { { 1, 74 } }, 47, 62),
	bar(G9, { { 1, 71 }, { 2, 74 } }, 43, 59), bar(EM7, { { 1, 79 } }, 52, 59), bar(ASUS, { { 0, 76 }, { 2, 81 } }, 45, 62), bar(A, { { 0, 80 - 4 } }, 45, 61),
}
local ENDING = { bar(GM7, { { 0, 78 }, { 2, 74 } }, 43, 59), bar(EM7, { { 0, 71 } }, 52, 59), bar(ASUS, { { 1, 69 } }, 45, 62), bar(D9, { { 0, 74 }, { 1.5, 78 } }, 50, 57) }

local function join(...: { Bar }): { Bar }
	local all = {}
	for _, part in { ... } do
		for _, one in part do
			table.insert(all, one)
		end
	end
	return all
end

-- Over the roofs: the same town seen from above, B minor and wide, quicker under the hand.
local B5, G6, D6, A6, E7, F7 = { 47, 54, 59, 66, 71 }, { 43, 50, 59, 62, 69 }, { 50, 57, 62, 69, 74 }, { 45, 52, 61, 64, 71 }, { 40, 52, 59, 62, 66 }, { 42, 54, 61, 64, 69 }
local ABOVE = {
	bar(B5, { { 0, 78 }, { 3, 76 } }, 47, 66), bar(G6, { { 1, 74 } }, 43, 62), bar(D6, { { 0, 81 }, { 2.5, 78 } }, 50, 69), bar(A6, { { 0, 76 } }, 45, 64),
	bar(B5, { { 0, 78 }, { 1.5, 81 }, { 3, 83 } }, 47, 66), bar(G6, { { 1, 86 }, { 3, 83 } }, 43, 62), bar(E7, { { 0, 79 } }, 52, 59), bar(F7, { { 0, 76 }, { 2, 73 } }, 54, 61),
	bar(G6, { { 0, 74 }, { 2, 78 } }, 43, 62), bar(A6, { { 0, 76 }, { 2, 81 } }, 45, 64), bar(B5, { { 0, 83 } }, 47, 66), bar(D6, { { 1, 81 }, { 2.5, 78 } }, 50, 69),
	bar(G6, { { 0, 79 }, { 1.5, 78 }, { 3, 74 } }, 43, 59), bar(E7, { { 0, 76 } }, 52, 59), bar(A6, { { 0, 73 }, { 2, 76 } }, 45, 61), bar(B5, { { 0, 71 } }, 47, 66),
}

Score.Pieces = {
	HARBOR_OF_LIGHT = {
		id = "M01", beatsPerMinute = 84, beats = 3, figure = { 1, 3, 4, 5, 4, 3 }, rest = 11, tick = true,
		bars = join(OPENING, FIRST, SECOND, AGAIN, BREATH, ENDING),
	},
	BEYOND_THE_RAIL = {
		id = "M02", beatsPerMinute = 104, beats = 4, figure = { 1, 3, 5, 4, 3, 5, 4, 2 }, rest = 6, tick = false,
		bars = join(ABOVE, ABOVE),
	},
} :: { [string]: Piece }

-- The notes of one bar, in the order they sound.
function Score.notes(piece: Piece, index: number): { Note }
	local one = piece.bars[index]
	local notes: { Note } = {}
	local every = piece.beats / #piece.figure
	for step, place in piece.figure do
		table.insert(notes, { beat = (step - 1) * every, key = one.chord[place], voice = "FIGURE", loud = if step == 1 then 1 elseif step % 2 == 0 then 0.62 else 0.76 })
	end
	for _, note in one.lead do
		table.insert(notes, { beat = note[1], key = note[2], voice = "LEAD", loud = if note[1] == 0 then 1 else 0.84 })
	end
	if piece.tick and index > 4 and index <= #piece.bars - 4 then
		for beat = 1, piece.beats - 1 do
			table.insert(notes, { beat = beat, key = 60, voice = "TICK", loud = if beat == 1 then 1 else 0.6 })
		end
	end
	table.sort(notes, function(a, b)
		return a.beat < b.beat
	end)
	return notes
end

-- Hz of a key, equal temperament, the A above the middle C at 440.
function Score.hertz(key: number): number
	return 440 * 2 ^ ((key - 69) / 12)
end

function Score.seconds(piece: Piece): number
	return #piece.bars * piece.beats * 60 / piece.beatsPerMinute
end

return Score
