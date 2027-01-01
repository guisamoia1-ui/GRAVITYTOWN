--!strict
-- Contract of what is heard (GT-B02 / T2.A-X.1, C): the cues are complete and invent no recordings, the clock speaks once
-- for each turn, steps follow the floor, talk stays rare, and the music is in time and in tune.

return function(t: any)
	local Town = game.ReplicatedStorage.GravityTown
	local MurmurRules = require(Town.MurmurRules)
	local Score = require(Town.Score)
	local SoundBook = require(Town.SoundBook)
	local UptownStrings = require(Town.UptownStrings)
	local test, expect = t.test, t.expect

	test("every cue has a group, takes that can be played, and no recording that does not exist", function()
		local files = {}
		for _, file in SoundBook.Files do
			files[file] = true
		end
		for name, cue in SoundBook.Cues :: any do
			expect.truthy(table.find(SoundBook.Groups, cue.group), name)
			expect.equal(cue.asset, nil, name) -- a real one needs a licence and an upload that somebody has allowed
			expect.truthy(#cue.takes > 0, name)
			for _, take in cue.takes do
				expect.truthy(#take > 0 and #take <= 6, name)
				for _, layer in take do
					expect.truthy(files[layer.file], name)
					expect.truthy(layer.volume > 0 and layer.volume <= 1, name)
					expect.truthy(layer.speed >= 0.4 and layer.speed <= 4.2, name)
					expect.truthy(layer.ring == nil or layer.ring[1] <= 1000 and layer.ring[2] < 0.98, name) -- an echo of one millisecond is the shortest there is
				end
			end
		end
		for _, group in SoundBook.Groups do
			expect.truthy(SoundBook.Defaults[group] <= 0.8 and SoundBook.Caps[group] ~= nil, group)
		end
	end)

	test("the hands and feet of the list are all there, steps in several takes", function()
		for _, name in { "GLH_LOCK", "GLH_RELEASE", "GLH_TENSION", "HOOK_CAST", "HOOK_ATTACH", "LAND_SOFT", "LAND_HARD", "CARGO_TAKE", "CARGO_DROP", "STAMP", "CLOCK_WARN", "FLIP_UP", "FLIP_DOWN" } do
			expect.truthy(SoundBook.Cues[name], name)
		end
		for _, name in { "FOOT_STONE", "FOOT_WOOD", "FOOT_METAL", "FOOT_GRASS" } do
			expect.truthy(#SoundBook.Cues[name].takes >= 3, name)
		end
	end)

	test("a step sounds like its floor", function()
		expect.equal(SoundBook.footOn("WOOD", nil), "FOOT_WOOD")
		expect.equal(SoundBook.footOn("METAL", nil), "FOOT_METAL")
		expect.equal(SoundBook.footOn("GRASS", nil), "FOOT_GRASS")
		expect.equal(SoundBook.footOn(nil, Enum.Material.LeafyGrass), "FOOT_GRASS")
		expect.equal(SoundBook.footOn(nil, Enum.Material.Rock), "FOOT_STONE")
		expect.equal(SoundBook.footOn("NONSENSE", nil), "FOOT_STONE")
	end)

	test("no take comes twice in a row", function()
		for count = 2, 5 do
			for last = 1, count do
				for step = 0, 20 do
					local take = SoundBook.nextTake(count, last, step / 20)
					expect.truthy(take >= 1 and take <= count and take ~= last)
				end
			end
		end
		expect.equal(SoundBook.nextTake(1, 1, 0.7), 1)
	end)

	-- What is heard from `from` seconds into a phase of 60 seconds on, for `seconds`, at 30 frames a second.
	local function listen(from: number, seconds: number, beats: boolean?): ({ [string]: number }, { [string]: number })
		local said: any = { phaseId = -1, warned = false, beat = 6 }
		local heard: { [string]: number }, left: { [string]: number } = {}, {}
		for frame = 0, seconds * 30 do
			local now = from + frame / 30
			local phaseId = 7 + now // 60
			local cue
			said, cue = SoundBook.clockSays(said, phaseId, 60 - now % 60, phaseId % 2 == 0, beats)
			if cue then
				heard[cue], left[cue] = (heard[cue] or 0) + 1, 60 - now % 60
			end
		end
		return heard, left
	end

	test("the bell tolls at ten, strikes again at three, and every turn is told once, for ten phases on end", function()
		local heard, left = listen(0, 599)
		expect.equal(heard.CLOCK_WARN, 10)
		expect.equal(heard.CLOCK_THREE, 10)
		expect.equal(heard.CLOCK_BEAT, nil)
		expect.near(left.CLOCK_WARN, 10, 0.05)
		expect.near(left.CLOCK_THREE, 3, 0.05)
		expect.equal((heard.FLIP_UP or 0) + (heard.FLIP_DOWN or 0), 9) -- the first phase was already running when this player came
		expect.equal(listen(0, 599, true).CLOCK_BEAT, 40) -- as it was: four more between the bells
	end)

	test("a player who comes in late or loses some seconds hears no bell and no turn that is over", function()
		expect.equal(next((listen(53, 3.5))), nil) -- six seconds before the turn until three and a half
		expect.equal(listen(58, 1).CLOCK_THREE, nil)
		expect.equal(listen(45, 14).CLOCK_WARN, 1)
		local _, jump = SoundBook.clockSays({ phaseId = 12, warned = true, beat = 3 }, 15, 40, false)
		expect.equal(jump, nil)
		local said, late = SoundBook.clockSays({ phaseId = 12, warned = false, beat = 6 }, 12, 6.5, true) -- from another window
		expect.equal(late, nil)
		expect.truthy(said.warned)
	end)

	test("the bell reaches everybody, the sweep only whom it turns", function()
		for _, who in { "OPEN", "STILL", "FIELD" } :: { any } do
			for _, cue in { "CLOCK_WARN", "CLOCK_THREE", "CLOCK_BEAT", "FLIP_UP", "FLIP_DOWN" } do
				local word = SoundBook.clockPlays(cue, who)
				expect.truthy(SoundBook.Cues[word.ear], word.ear)
				expect.truthy(word.tower == nil or SoundBook.Cues[word.tower], cue)
				expect.truthy(word.loud > 0 and word.loud <= 1, cue)
			end
			expect.equal(SoundBook.clockPlays("CLOCK_WARN", who).tower, "BELL_TOLL")
			for _, cue in { "CLOCK_WARN", "CLOCK_THREE" } do -- tower and ear together leave voices free for a refusal or a prize
				local word = SoundBook.clockPlays(cue, who)
				expect.truthy(#SoundBook.Cues[word.ear].takes[1] + #SoundBook.Cues[word.tower :: string].takes[1] <= SoundBook.Caps.UI_ALERT - 4, cue)
			end
			expect.equal(SoundBook.clockPlays("FLIP_UP", who).ear, if who == "OPEN" then "FLIP_UP" else "TURN_AFAR")
		end
		expect.truthy(SoundBook.clockPlays("FLIP_UP", "OPEN").yields and not SoundBook.clockPlays("FLIP_UP", "STILL").yields)
		for _, name in { "BELL_TOLL", "BELL_CONFIRM", "TURN_AFAR", "ASCEND", "TUMBLE", "STABILIZER_ON", "STABILIZER_OFF", "FIELD_UP", "FIELD_DOWN" } do
			expect.truthy(SoundBook.Cues[name], name)
		end
	end)

	test("the music follows a mood only when it lasts", function()
		local mood: any = { now = "A", wish = "A", since = 0 }
		for _ = 1, 30 do
			mood = SoundBook.mood(mood, "B", 0.1, 4)
		end
		expect.equal(mood.now, "A")
		mood = SoundBook.mood(mood, "A", 0.1, 4)
		for _ = 1, 30 do
			mood = SoundBook.mood(mood, "B", 0.1, 4)
		end
		expect.equal(mood.now, "A") -- the first three seconds no longer count
		for _ = 1, 15 do
			mood = SoundBook.mood(mood, "B", 0.1, 4)
		end
		expect.equal(mood.now, "B")
	end)

	test("a sound is full near its place and gone at its end", function()
		local curve = SoundBook.curve(5, 28)
		expect.equal(curve[5], 1)
		expect.equal(curve[28], 0)
	end)

	test("the pieces are whole bars in one key, and long enough not to be noticed", function()
		local inD = { [0] = false, [1] = true, [2] = true, [4] = true, [6] = true, [7] = true, [9] = true, [11] = true }
		for name, piece in Score.Pieces :: any do
			expect.truthy(Score.seconds(piece) >= 60 and Score.seconds(piece) <= 130, name)
			for index, bar in piece.bars do
				expect.equal(#bar.air, 2, name)
				for _, key in bar.chord do
					expect.truthy(inD[key % 12], `{name} bar {index} chord {key}`)
				end
				local last = -1
				for _, note in Score.notes(piece, index) do
					expect.truthy(note.beat >= last and note.beat < piece.beats, `{name} bar {index}`)
					expect.truthy(note.voice == "TICK" or inD[note.key % 12], `{name} bar {index} key {note.key}`)
					last = note.beat
				end
			end
		end
		expect.equal(Score.hertz(69), 440)
	end)

	test("two who stand together talk, then they rest, and the lines go round", function()
		local memory = MurmurRules.new()
		local function talker(id: string, x: number): any
			return { id = id, place = Vector3.new(x, 0, 0), trade = 1 }
		end
		local found = MurmurRules.pairsOf({ talker("a1", 0), talker("a2", 3), talker("b1", 40), talker("b2", 43), talker("alone", 90) })
		expect.equal(#found, 2)
		local first = MurmurRules.choose(memory, found, Vector3.zero, 0, 0)
		expect.equal(first.key, "a1+a2")
		expect.equal(MurmurRules.choose(memory, found, Vector3.zero, 5, 0), nil)
		local second = MurmurRules.choose(memory, found, Vector3.zero, 11, 0)
		expect.equal(second.key, "b1+b2") -- the near pair still rests
		expect.truthy(second.line ~= first.line)
		expect.equal(MurmurRules.choose(memory, found, Vector3.zero, 30, 0), nil)
		expect.equal(MurmurRules.choose(memory, found, Vector3.zero, 45, 0).key, "a1+a2")
		for pair = 1, MurmurRules.PAIRS do
			for turn = 1, 2 do
				local key = MurmurRules.key(pair, turn)
				local text = UptownStrings.get(key)
				expect.truthy(text ~= key and #text > 5 and #text < 80, key)
				expect.truthy(MurmurRules.reading(text) >= 2, key)
			end
		end
	end)
end
