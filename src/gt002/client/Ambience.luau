--!strict
-- Ambience: what is heard of the town while nobody does anything. One bed of wind that grows with the height and with the
-- pull of the sky, two waters that move to the nearest fountains, the creak of the nearest mill, the hammer of whoever works,
-- and the clock of the town, which warns, beats and turns once for every phase.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local LocalField = require(GravityLab:WaitForChild("LocalField"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local SoundBook = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("SoundBook"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local DisplayClock = require(lab:WaitForChild("DisplayClock"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local Audio = require(script.Parent.Audio)
local Citizens = require(script.Parent.Citizens)
local Quality = require(script.Parent.Quality)

type Spring = { part: BasePart, level: any, place: Vector3?, gain: number }

local TAG = "SoundSpot" -- parts of the wards: Kind is WATER or MILL
local BELFRY = Vector3.new(-282, 253, -250) -- until its model is here
local LOOK_EVERY = 0.5
local WATER_NEAR, WATER_FAR, MILL_FAR, HAMMER_FAR = 9, 52, 70, 44
local MILL_EVERY = 1.9 -- seconds, one arm after the other
local BEATS = { 0.42, 0.42, 0.42, 1.7 } -- three strokes and a look at the piece

local Ambience = {}

local springs: { Spring } = {}
local bed: { player: any, filter: any, level: any }? = nil
local said: SoundBook.Said = { phaseId = -1, warned = false, beat = 6 }
local mill: Vector3? = nil

local function make(className: string, name: string, parent: Instance): any
	local item = Instance.new(className :: any) :: any
	item.Name = name
	item.Parent = parent
	return item
end

local function build(output: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "TownBeds"
	folder.Parent = output.Parent
	local player = make("AudioPlayer", "Wind", folder)
	player.Asset, player.Looping, player.Volume, player.PlaybackSpeed = "rbxasset://sounds/" .. SoundBook.WIND, true, 3, 0.6
	local filter = make("AudioFilter", "Tone", folder)
	filter.FilterType, filter.Frequency = Enum.AudioFilterType.Lowpass12dB, 700
	local level = make("AudioFader", "Level", folder)
	level.Volume = 0
	Audio.wire(player, filter)
	Audio.wire(filter, level)
	Audio.wire(level, output)
	player:Play()
	bed = { player = player, filter = filter, level = level }
	for index = 1, 2 do
		local part = Instance.new("Part")
		part.Name = "Water"
		part.Anchored, part.Transparency, part.Size = true, 1, Vector3.one * 0.2
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Parent = folder
		local flow = make("AudioPlayer", "Flow", part)
		flow.Asset, flow.Looping, flow.Volume, flow.PlaybackSpeed = "rbxasset://sounds/" .. SoundBook.WATER, true, 3, 1.25 + 0.18 * index
		local bright = make("AudioFilter", "Tone", part)
		bright.FilterType, bright.Frequency = Enum.AudioFilterType.Highpass12dB, 750
		local loud = make("AudioFader", "Level", part)
		loud.Volume = 0
		local emitter = make("AudioEmitter", "Emitter", part)
		emitter.AudioInteractionGroup = "TownAMBIENCE"
		pcall(function()
			emitter.AcousticSimulationEnabled = false
		end)
		emitter:SetDistanceAttenuation(SoundBook.curve(WATER_NEAR, WATER_FAR))
		Audio.wire(flow, bright)
		Audio.wire(bright, loud)
		Audio.wire(loud, emitter)
		flow:Play()
		table.insert(springs, { part = part, level = loud, place = nil, gain = 0 })
	end
end

local function nearest(from: Vector3): ({ Vector3 }, Vector3?)
	local waters: { { place: Vector3, away: number } } = {}
	local mills, millAway: number = nil :: Vector3?, MILL_FAR
	for _, spot in CollectionService:GetTagged(TAG) do
		if spot:IsA("BasePart") then
			local away = (spot.Position - from).Magnitude
			if spot:GetAttribute("Kind") == "WATER" then
				if away < WATER_FAR * 1.2 then
					table.insert(waters, { place = spot.Position, away = away })
				end
			elseif away < millAway then
				mills, millAway = spot.Position, away
			end
		end
	end
	table.sort(waters, function(a, b)
		return a.away < b.away
	end)
	local places = {}
	for index = 1, math.min(#springs, #waters) do
		table.insert(places, waters[index].place)
	end
	return places, mills
end

local function follow(places: { Vector3 })
	local left = table.clone(places)
	for _, spring in springs do
		local index = if spring.place then table.find(left, spring.place) else nil
		if index then
			table.remove(left, index)
		elseif spring.gain < 0.02 then
			spring.place = table.remove(left, 1)
			if spring.place then
				spring.part.Position = spring.place
			end
		end
	end
	for _, spring in springs do -- one that has lost its fountain fades before it goes to another
		if spring.place and not table.find(places, spring.place) then
			spring.place = nil
		end
	end
end

function Ambience.sayClock(phaseId: number, remaining: number, isUp: boolean): string?
	local cue
	said, cue = SoundBook.clockSays(said, phaseId, remaining, isUp, SoundBook.BEATS)
	return cue
end

-- Where the great bell hangs: the live prop that swings (LiveProps).
local function belfry(): Vector3
	for _, origin in CollectionService:GetTagged("LiveProp") do
		if origin:IsA("BasePart") and origin:GetAttribute("Model") == "TownBell" then
			return origin.Position
		end
	end
	return BELFRY
end

-- Whether the turn of the city carries this player, for what they hear of it.
function Ambience.ear(time: number): SoundBook.Ear
	local player = Players.LocalPlayer
	if LocalField.of(player, time) then
		return "FIELD"
	end
	local root = LocalAvatar.getRoot()
	return if root and WorldRegistry.isStable(root.Position) then "STILL" else "OPEN"
end

function Ambience.start()
	local output = Audio.input("AMBIENCE")
	if output then
		pcall(build, output)
	end
	local lookedAt, turnedAt, struckAt, stroke, gust = 0, 0, 0, 1, 0
	RunService.Heartbeat:Connect(function(deltaTime)
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		local now, eye = os.clock(), camera.CFrame.Position
		local clock = GravityState.resolve(DisplayClock.now())
		local isUp = clock ~= nil and clock.phase == "UP"
		if clock then
			local cue = Ambience.sayClock(clock.phaseId, clock.remaining, isUp)
			if cue then
				local word = SoundBook.clockPlays(cue, Ambience.ear(DisplayClock.now()))
				Audio.play(word.ear, word.loud)
				if word.tower then
					Audio.at(word.tower, belfry(), false)
				end
				if word.yields then
					Audio.duck("MUSIC", 0.45, 2.4)
					Audio.duck("AMBIENCE", 0.7, 1.6)
				end
			end
		end
		if now - lookedAt > LOOK_EVERY then
			lookedAt = now
			local places
			places, mill = nearest(eye)
			follow(places)
		end
		for _, spring in springs do
			local wanted = if spring.place then 1 else 0
			spring.gain += (wanted - spring.gain) * (1 - math.exp(-deltaTime * 2.5))
			spring.level.Volume = spring.gain * 1.5
		end
		if bed then
			gust += deltaTime
			local breath = 0.5 + 0.5 * math.noise(gust * 0.11, 3.7) + 0.35 * math.noise(gust * 0.43, 9.1)
			local height = math.clamp((eye.Y - 20) / 300, 0, 1)
			local sheltered = WorldRegistry.isStable(eye)
			local wanted = (0.35 + 0.9 * height + (if isUp then 0.7 else 0)) * (0.55 + 0.75 * math.clamp(breath, 0, 1)) * (if sheltered then 0.5 else 1)
			bed.level.Volume += (wanted - bed.level.Volume) * (1 - math.exp(-deltaTime * 1.4))
			bed.filter.Frequency = 420 + 520 * math.clamp(breath, 0, 1) + (if isUp then 260 else 0)
		end
		if mill and now - turnedAt > MILL_EVERY then
			turnedAt = now
			Audio.at("MILL_TURN", mill, false, 0.8)
		end
		if now - struckAt > BEATS[stroke] and Quality.getLevel() ~= "LOW" then
			struckAt, stroke = now, stroke % #BEATS + 1
			local smith = Citizens.workers(eye, HAMMER_FAR, "HAMMER")[1]
			if smith and stroke ~= 1 then
				Audio.at("HAMMER", smith.place + Vector3.new(0, 3, 0), false, 0.7)
			end
		end
	end)
end

return Ambience
