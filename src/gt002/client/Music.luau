--!strict
-- Music: plays the pieces of Score, one mood at a time, and passes from one to the other softly. The town below has its own
-- piece and the roofs have theirs; a scene that tells something, and the race, have silence. A piece that is left keeps its
-- place and goes on there when its mood comes back, so nobody hears the same opening all evening.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local Town = ReplicatedStorage:WaitForChild("GravityTown")
local Score = require(Town:WaitForChild("Score"))
local SoundBook = require(Town:WaitForChild("SoundBook"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))
local Audio = require(script.Parent.Audio)
local Quality = require(script.Parent.Quality)
local Vista = require(script.Parent.Vista)

type Deck = { piece: Score.Piece, bar: number, beat: number, notes: { Score.Note }, next: number, rest: number, gain: number }
type Bell = { player: any, filter: any, level: any, freeAt: number }
type Air = { echo: any, level: any, wanted: number, now: number }

local BELLS, BELLS_LOW = 16, 9
local AIRS = 2
local CROSSFADE = 3.2 -- seconds
local PATIENCE = 4 -- seconds a mood has to last before the music follows
local BEGIN_AFTER = 2
local LOUD = { LEAD = 0.8, FIGURE = 0.36, TICK = 0.1 }
local AIR_LOUD = 0.42
local BELL_FILE, AIR_FILE = "rbxasset://sounds/" .. SoundBook.BELL, "rbxasset://sounds/" .. SoundBook.WIND

local Music = {}

local bells: { Bell } = {}
local airs: { Air } = {}
local ticks: { any } = {}
local decks: { [string]: Deck } = {}
local mood: SoundBook.Mood = { now = "SILENCE", wish = "SILENCE", since = 0 }
local dice = Random.new()

local function make(className: string, name: string, parent: Instance): any
	local item = Instance.new(className :: any) :: any
	item.Name = name
	item.Parent = parent
	return item
end

local function build(output: Instance): boolean
	local folder = Instance.new("Folder")
	folder.Name = "TownMusic"
	folder.Parent = output.Parent
	local hall = make("AudioReverb", "Hall", folder)
	hall.DecayTime, hall.WetLevel, hall.DryLevel, hall.Diffusion = 3.4, -9, 0, 0.9
	hall.HighCutFrequency = 5200
	Audio.wire(hall, output)
	for _ = 1, BELLS do
		local part = Instance.new("Folder")
		part.Name = "Bell"
		part.Parent = folder
		local player = make("AudioPlayer", "Player", part)
		player.Asset = BELL_FILE
		local filter = make("AudioFilter", "Tone", part)
		filter.FilterType = Enum.AudioFilterType.Lowpass12dB
		local level = make("AudioFader", "Level", part)
		Audio.wire(player, filter)
		Audio.wire(filter, level)
		Audio.wire(level, hall)
		table.insert(bells, { player = player, filter = filter, level = level, freeAt = 0 })
	end
	for _ = 1, AIRS do
		local part = Instance.new("Folder")
		part.Name = "Air"
		part.Parent = folder
		local player = make("AudioPlayer", "Player", part)
		player.Asset, player.Looping, player.Volume = AIR_FILE, true, 3
		local echo = make("AudioEcho", "Pitch", part)
		echo.DryLevel, echo.WetLevel, echo.Feedback = -80, 0, 0.985
		local filter = make("AudioFilter", "Tone", part)
		filter.FilterType, filter.Frequency = Enum.AudioFilterType.Lowpass12dB, 640
		local level = make("AudioFader", "Level", part)
		level.Volume = 0
		Audio.wire(player, echo)
		Audio.wire(echo, filter)
		Audio.wire(filter, level)
		Audio.wire(level, hall)
		player:Play()
		table.insert(airs, { echo = echo, level = level, wanted = 0, now = 0 })
	end
	for _ = 1, 3 do
		local player = make("AudioPlayer", "Tick", folder)
		player.Asset = "rbxasset://sounds/action_footsteps_plastic.mp3"
		player.PlaybackRegion, player.PlaybackSpeed = NumberRange.new(1.236, 1.33), 1.7
		Audio.wire(player, hall)
		table.insert(ticks, player)
	end
	return true
end

local function strike(note: Score.Note, gain: number)
	if note.voice == "TICK" then
		local player = table.remove(ticks, 1)
		table.insert(ticks, player)
		player.Volume = LOUD.TICK * note.loud * gain * 2
		player:Play()
		return
	end
	local now = os.clock()
	local count = if Quality.getLevel() == "LOW" then BELLS_LOW else BELLS
	local bell: Bell? = nil
	for index = 1, count do
		if bells[index].freeAt <= now and (bell == nil or bells[index].freeAt < bell.freeAt) then
			bell = bells[index]
		end
	end
	if bell == nil then
		return
	end
	local hertz = Score.hertz(note.key)
	local speed = hertz / SoundBook.BELL_HZ
	bell.freeAt = now + math.min(0.8 / speed, 2)
	bell.player.PlaybackSpeed = speed
	bell.filter.Frequency = if note.voice == "LEAD" then math.clamp(hertz * 4.5, 900, 5200) else math.clamp(hertz * 3, 500, 2200)
	-- low bells are felt less than high ones, so they get a little more
	bell.level.Volume = LOUD[note.voice] * note.loud * gain * dice:NextNumber(0.88, 1.06) * math.clamp((330 / hertz) ^ 0.25, 0.8, 1.3)
	bell.player:Play()
end

local function deckOf(name: string): Deck
	local deck = decks[name]
	if deck == nil then
		local piece = Score.Pieces[name]
		deck = { piece = piece, bar = 1, beat = 0, notes = Score.notes(piece, 1), next = 1, rest = 0, gain = 0 }
		decks[name] = deck
	end
	return deck
end

local function advance(deck: Deck, deltaTime: number)
	if deck.rest > 0 then
		deck.rest -= deltaTime
		return
	end
	deck.beat += deltaTime * deck.piece.beatsPerMinute / 60
	while deck.next <= #deck.notes and deck.notes[deck.next].beat <= deck.beat do
		strike(deck.notes[deck.next], deck.gain)
		deck.next += 1
	end
	if deck.beat >= deck.piece.beats then
		deck.beat -= deck.piece.beats
		deck.bar += 1
		if deck.bar > #deck.piece.bars then
			deck.bar, deck.beat, deck.rest = 1, 0, deck.piece.rest
		end
		deck.notes, deck.next = Score.notes(deck.piece, deck.bar), 1
	end
end

-- What the moment asks for: a piece of Score, or SILENCE.
function Music.wishFor(scene: boolean, state: string?, isUp: boolean, sheltered: boolean): string
	if scene then
		return "SILENCE"
	elseif state == "HOOKED" or state == "LEDGE" or (isUp and not sheltered) then
		return "BEYOND_THE_RAIL"
	end
	return "HARBOR_OF_LIGHT"
end

local function wish(): string
	local player = Players.LocalPlayer
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	-- The first look at the town is where its music begins; the other scenes speak for themselves.
	local telling = player:GetAttribute("MusicOff") == true or (camera ~= nil and camera.CameraType == Enum.CameraType.Scriptable and not Vista.isPlaying())
	local clock = GravityState.resolve(DisplayClock.now())
	local isUp = clock ~= nil and clock.phase == "UP"
	if not (root and root:IsA("BasePart")) then
		return "SILENCE"
	end
	return Music.wishFor(telling, tostring(root:GetAttribute("GT_State")), isUp, WorldRegistry.isStable(root.Position))
end

function Music.now(): (string, number, number)
	local deck = decks[mood.now]
	return mood.now, if deck then deck.bar else 0, if deck then deck.gain else 0
end

function Music.start()
	local output = Audio.input("MUSIC")
	if output == nil or not pcall(build, output) then
		return
	end
	local began = os.clock()
	RunService.Heartbeat:Connect(function(deltaTime)
		if os.clock() - began < BEGIN_AFTER then
			return
		end
		mood = SoundBook.mood(mood, wish(), deltaTime, if mood.now == "SILENCE" or mood.wish == "SILENCE" then 1 else PATIENCE)
		if mood.now ~= "SILENCE" then
			deckOf(mood.now)
		end
		local air: { number } = {}
		local loudest = 0
		for name, deck in decks do
			local wanted = if name == mood.now then 1 else 0
			local step = deltaTime / CROSSFADE
			deck.gain = if deck.gain < wanted then math.min(wanted, deck.gain + step) else math.max(wanted, deck.gain - step)
			if deck.gain > 0 then
				advance(deck, math.min(deltaTime, 0.25))
				if deck.gain > loudest and deck.rest <= 0 then
					loudest = deck.gain
					air = deck.piece.bars[deck.bar].air
				end
			end
		end
		local wide = Quality.getLevel() ~= "LOW"
		for index, tone in airs do
			local key = air[index]
			-- a tone has to be nearly gone before its pitch may change
			if key and tone.wanted ~= key and tone.now < 0.04 then
				tone.wanted = key
				tone.echo.DelayTime = 1 / Score.hertz(key)
			end
			local aim = if key and tone.wanted == key and wide then loudest else 0
			tone.now += (aim - tone.now) * (1 - math.exp(-deltaTime * (if aim > tone.now then 1.6 else 7)))
			tone.level.Volume = tone.now * AIR_LOUD
		end
	end)
end

return Music
