--!strict
-- Audio: one mixer for everything that is heard. Seven groups with a slider each, a common one, a limiter behind them, and
-- a pool of voices that play the cues of SoundBook flat or at a place in the town. Only this client hears it; nothing in the
-- game waits for a sound, and whatever a sound says is also seen.
--
--   voice:  player > echo (rings) > filter > level > group                       for the player's own hands
--                                           > emitter ~ listener of the group    for what stands somewhere
--
-- With the attribute Sounds = false on ReplicatedStorage.GravityTown, or where audio objects cannot be made, every call is
-- still counted (Audio.log) and stays silent: that is how the tests listen.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SoundBook = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("SoundBook"))

type Voice = {
	player: any, echo: any, filter: any, level: any, emitter: any, flat: any, part: BasePart,
	busyUntil: number, wires: { Instance }, group: string,
}

local LOG = 60 -- the last cues, for the tests and the notes of a build
local WORLD = { MUSIC = true, AMBIENCE = true, NPC_VOICE = true } -- what bends when gravity turns; hands and warnings never do
local WARP_SECONDS = 1.3
local LIFT = 2.5 -- the files are quiet, and a group at its usual place takes some more away
local RAMP = TweenInfo.new(0.12)

local Audio = {}

Audio.log = {} :: { { name: string, at: number, place: Vector3?, self: boolean } }

local town = ReplicatedStorage:WaitForChild("GravityTown")
local rack: Folder? = nil
local faders: { [string]: any } = {}
local ducks: { [string]: { level: number, untilTime: number } } = {}
local volumes: { [string]: number } = table.clone(SoundBook.Defaults)
local muted = false
local master: any, limiter: any, meter: any = nil, nil, nil
local warper: { shifter: any, sweep: any, whirl: any }? = nil
local warps = 0
local voices: { [string]: { Voice } } = {}
local lastAt: { [string]: number } = {}
local lastTake: { [string]: number } = {}
local dice = Random.new()
local handlers: { () -> () } = {}

local function make(className: string, name: string, parent: Instance): any
	local item = Instance.new(className :: any) :: any
	item.Name = name
	item.Parent = parent
	return item
end

function Audio.wire(from: Instance, to: Instance): Wire
	local wire = Instance.new("Wire")
	wire.SourceInstance, wire.TargetInstance = from, to
	wire.Parent = to
	return wire
end

local function hears(): boolean
	return rack ~= nil and town:GetAttribute("Sounds") ~= false
end

local function refresh(quickly: boolean?)
	if rack == nil then
		return
	end
	master.Volume = if muted or not hears() then 0 else volumes.MASTER
	for group, fader in faders do
		local duck = ducks[group]
		local wanted = volumes[group] * (if duck and os.clock() < duck.untilTime then duck.level else 1)
		if quickly then
			fader.Volume = wanted
		else
			TweenService:Create(fader, RAMP, { Volume = wanted }):Play()
		end
	end
end

-- The sliders ------------------------------------------------------------------------------------------------------------

function Audio.getVolume(name: string): number
	return volumes[name] or 0
end

function Audio.setVolume(name: string, value: number)
	if volumes[name] == nil then
		return
	end
	volumes[name] = math.clamp(value, 0, 1)
	refresh(true)
	for _, handler in handlers do
		handler()
	end
end

function Audio.isMuted(): boolean
	return muted
end

-- The town as it is when nothing turns, at once.
local function straighten()
	warps += 1
	if warper then
		local shifter, sweep, whirl = warper.shifter, warper.sweep, warper.whirl
		shifter.Bypass, sweep.Bypass, whirl.Bypass = true, true, true
		shifter.Pitch, sweep.Frequency, whirl.Mix = 1, 16000, 0
	end
end

function Audio.setMuted(value: boolean)
	if value and not muted then
		straighten() -- whoever turns the sound on again in the middle of a turn hears the town as it is
	end
	muted = value
	refresh(true)
	for _, handler in handlers do
		handler()
	end
end

function Audio.onChanged(handler: () -> ())
	table.insert(handlers, handler)
end

-- Makes room: a group is quieter for a moment, and comes back by itself.
function Audio.duck(group: string, level: number, seconds: number)
	local now = os.clock()
	local before = ducks[group]
	ducks[group] = { level = if before and now < before.untilTime then math.min(level, before.level) else level, untilTime = math.max(now + seconds, if before then before.untilTime else 0) }
	refresh()
	task.delay(seconds + 0.05, refresh)
end

-- A turn of gravity bends the town for a breath: its music, its air and its voices slide away and come back, while the
-- hands of the player and every warning stay as they are. `strength` from 0 to 1.
function Audio.warp(isUp: boolean, strength: number)
	Audio.note("WARP", nil, true)
	if not hears() or muted or warper == nil then
		return
	end
	local shifter, sweep, whirl = warper.shifter, warper.sweep, warper.whirl
	warps += 1
	local mine = warps
	shifter.Bypass, sweep.Bypass, whirl.Bypass = false, false, false
	shifter.Pitch, sweep.Frequency, whirl.Mix = 1, 16000, 0
	local away = TweenInfo.new(WARP_SECONDS * 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local home = TweenInfo.new(WARP_SECONDS * 0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(shifter, away, { Pitch = if isUp then 1 + 0.42 * strength else 1 - 0.36 * strength }):Play()
	TweenService:Create(sweep, away, { Frequency = 16000 - (16000 - (if isUp then 1500 else 620)) * strength }):Play()
	TweenService:Create(whirl, away, { Mix = 0.7 * strength }):Play()
	task.delay(WARP_SECONDS * 0.36, function()
		if mine == warps then
			TweenService:Create(shifter, home, { Pitch = 1 }):Play()
			TweenService:Create(sweep, home, { Frequency = 16000 }):Play()
			TweenService:Create(whirl, home, { Mix = 0 }):Play()
		end
	end)
	task.delay(WARP_SECONDS, function()
		if mine == warps then -- out of the way again: a shifter that does nothing still costs a little time
			straighten()
		end
	end)
end

-- What a longer sound plugs into: the fader of its group, or nil where nothing is heard.
function Audio.input(group: string): Instance?
	return faders[group]
end

-- Is the town bent at this moment? For the tests.
function Audio.isBent(): boolean
	return warper ~= nil and not (warper.shifter.Bypass and warper.sweep.Bypass and warper.whirl.Bypass)
end

-- How loud everything together is right now, 0 to 1 (root mean square), for the tests.
function Audio.loudness(): number
	return if meter then meter.RmsLevel else 0
end
function Audio.peak(): number
	return if meter then meter.PeakLevel else 0
end

-- Voices -----------------------------------------------------------------------------------------------------------------

local function newVoice(group: string): Voice
	local folder = rack :: Folder
	local part = Instance.new("Part")
	part.Name = "Voice"
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Transparency, part.Size = 1, Vector3.one * 0.2
	part.Parent = folder
	local player = make("AudioPlayer", "Player", part)
	local echo = make("AudioEcho", "Ring", part)
	echo.Bypass = true
	local filter = make("AudioFilter", "Filter", part)
	filter.Bypass = true
	local level = make("AudioFader", "Level", part)
	local flat = make("AudioFader", "Flat", part)
	local emitter = make("AudioEmitter", "Emitter", part)
	emitter.AudioInteractionGroup = "Town" .. group
	pcall(function()
		emitter.AcousticSimulationEnabled = false
	end)
	local wires = {
		Audio.wire(player, echo), Audio.wire(echo, filter), Audio.wire(filter, level), Audio.wire(level, flat), Audio.wire(flat, faders[group]),
		Audio.wire(level, emitter),
	}
	return { player = player, echo = echo, filter = filter, level = level, emitter = emitter, flat = flat, part = part, busyUntil = 0, wires = wires, group = group }
end

local function freeVoice(group: string): Voice?
	local list = voices[group]
	if list == nil then
		list = {}
		voices[group] = list
	end
	local now = os.clock()
	for _, voice in list do
		if now >= voice.busyUntil then
			return voice
		end
	end
	if #list < SoundBook.Caps[group] then
		local voice = newVoice(group)
		table.insert(list, voice)
		return voice
	end
	return nil -- too much at once: the newest is the one nobody will miss
end

local function start(layer: SoundBook.Layer, group: string, place: Vector3?, curve: { [number]: number }?, wander: number, loud: number)
	local voice = freeVoice(group)
	if voice == nil then
		return
	end
	local speed = layer.speed * wander
	local player, echo, filter, level = voice.player, voice.echo, voice.filter, voice.level
	player:Stop()
	local file = "rbxasset://sounds/" .. layer.file
	if player.Asset ~= file then
		player.Asset = file
	end
	local cut = layer.cut
	player.PlaybackRegion = if cut then NumberRange.new(cut[1], cut[2]) else NumberRange.new(0, 60000)
	player.PlaybackSpeed = speed
	player.Volume = SoundBook.Gain[layer.file] or 1
	local ring = layer.ring
	echo.Bypass = ring == nil
	if ring then
		echo.DelayTime, echo.Feedback = 1 / ring[1], ring[2]
		echo.DryLevel, echo.WetLevel = -4, -3
	end
	filter.Bypass = layer.low == nil and layer.high == nil
	if layer.low then
		filter.FilterType, filter.Frequency = Enum.AudioFilterType.Lowpass24dB, layer.low
	elseif layer.high then
		filter.FilterType, filter.Frequency = Enum.AudioFilterType.Highpass24dB, layer.high
	end
	level.Volume = layer.volume * loud * LIFT
	voice.flat.Volume = if place then 0 else 1
	voice.emitter.AudioInteractionGroup = if place then "Town" .. group else "TownNobody"
	if place then
		voice.part.Position = place
		voice.emitter:SetDistanceAttenuation(curve or {})
	end
	local length = if cut then (cut[2] - cut[1]) / speed else 1.1 / speed
	if layer.fade then
		local rest = TweenInfo.new(layer.fade, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(level, rest, { Volume = 0 }):Play()
		length = layer.fade
		if layer.glide then
			TweenService:Create(player, rest, { PlaybackSpeed = layer.glide }):Play()
		end
	elseif ring then
		length += 0.12
	end
	voice.busyUntil = os.clock() + length
	player:Play()
end

-- Everything that is asked for is counted, also when nothing can be heard: here, and as attributes for whoever looks from outside.
function Audio.note(name: string, place: Vector3?, isSelf: boolean)
	table.insert(Audio.log, { name = name, at = os.clock(), place = place, self = isSelf })
	if rack then
		local key = string.gsub(name, "%W", "_")
		rack:SetAttribute(key, ((rack:GetAttribute(key) or 0) :: number) + 1)
	end
	if #Audio.log > LOG then
		table.remove(Audio.log, 1)
	end
end

local function sound(name: string, place: Vector3?, isSelf: boolean, loud: number)
	local cue = SoundBook.Cues[name]
	if cue == nil then
		warn(`Audio: no cue {name}`)
		return
	end
	local now = os.clock()
	local key = if isSelf or place == nil then name else `{name}@{math.floor(place.X / 8)},{math.floor(place.Z / 8)}`
	if cue.pause and lastAt[key] and now - lastAt[key] < cue.pause then
		return
	end
	lastAt[key] = now
	Audio.note(name, place, isSelf)
	if not hears() or muted then
		return
	end
	local take = SoundBook.nextTake(#cue.takes, lastTake[name] or 1, dice:NextNumber())
	lastTake[name] = take
	local loose = cue.loose or 0
	local wander = 1 + dice:NextNumber(-loose, loose)
	local curve = if place then SoundBook.curve(cue.near or 6, cue.far or 40) else nil
	for _, layer in cue.takes[take] do
		if layer.after and layer.after > 0 then
			task.delay(layer.after, start, layer, cue.group, place, curve, wander, loud)
		else
			start(layer, cue.group, place, curve, wander, loud)
		end
	end
end

-- Flat, for the hands of this player and for the screen.
function Audio.play(name: string, loud: number?)
	sound(name, nil, true, loud or 1)
end

-- At a place. What this player does is played flat, so it never wanders from ear to ear; the others are heard from where
-- they are, and not at all where they are out of earshot.
function Audio.at(name: string, place: Vector3, isSelf: boolean, loud: number?)
	if isSelf then
		sound(name, nil, true, loud or 1)
		return
	end
	local camera, cue = workspace.CurrentCamera, SoundBook.Cues[name]
	if camera and cue and (camera.CFrame.Position - place).Magnitude <= (cue.far or 40) then
		sound(name, place, false, loud or 1)
	end
end

-- An ear for each group: emitters are only heard by the listener of their own group, so the sliders stay apart.
local function newEars()
	local ears: { any } = {}
	for _, group in SoundBook.Groups do
		local ear = Instance.new("AudioListener" :: any) :: any
		ear.Name = "Ear" .. group
		ear.AudioInteractionGroup = "Town" .. group
		pcall(function()
			ear.AcousticSimulationEnabled = false
		end)
		Audio.wire(ear, faders[group])
		table.insert(ears, ear)
	end
	local function sit()
		for _, ear in ears do
			ear.Parent = workspace.CurrentCamera
		end
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(sit)
	sit()
end

function Audio.start()
	if rack then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "TownAudio"
	local fine, trouble = pcall(function()
		folder.Parent = workspace -- the voices sit in it, and emitters are heard from parts of the world only
		master = make("AudioFader", "Master", folder)
		limiter = make("AudioLimiter", "Limiter", folder)
		limiter.MaxLevel = -1.5
		meter = make("AudioAnalyzer", "Meter", folder)
		pcall(function()
			meter.SpectrumEnabled = false
		end)
		local output = make("AudioDeviceOutput", "Output", folder)
		output.Player = Players.LocalPlayer
		Audio.wire(master, limiter)
		Audio.wire(limiter, output)
		Audio.wire(limiter, meter)
		local world = master
		pcall(function() -- without it the town simply does not bend
			local shifter, sweep, whirl = make("AudioPitchShifter", "WarpPitch", folder), make("AudioFilter", "WarpSweep", folder), make("AudioFlanger", "WarpWhirl", folder)
			shifter.Bypass, sweep.Bypass, whirl.Bypass = true, true, true
			sweep.FilterType = Enum.AudioFilterType.Lowpass12dB
			whirl.Depth, whirl.Rate = 0.6, 0.9
			Audio.wire(shifter, sweep)
			Audio.wire(sweep, whirl)
			Audio.wire(whirl, master)
			warper = { shifter = shifter, sweep = sweep, whirl = whirl }
			world = shifter
		end)
		for _, group in SoundBook.Groups do
			faders[group] = make("AudioFader", group, folder)
			Audio.wire(faders[group], if WORLD[group] then world else master)
		end
	end)
	if not fine then
		warn("Audio: silent, " .. tostring(trouble))
		folder:Destroy()
		table.clear(faders)
		return
	end
	rack = folder
	newEars()
	if RunService:IsStudio() then -- for the notes of a build: setting Try to the name of a cue plays it
		folder:GetAttributeChangedSignal("Try"):Connect(function()
			local name = folder:GetAttribute("Try")
			if type(name) == "string" and SoundBook.Cues[name] then
				Audio.play(name)
			end
		end)
	end
	refresh(true)
	town:GetAttributeChangedSignal("Sounds"):Connect(function()
		refresh(true)
	end)
	-- The files are asked for before the first of them is needed.
	task.spawn(function()
		for _, file in SoundBook.Files do
			local early = make("AudioPlayer", "Early", folder)
			early.Asset = "rbxasset://sounds/" .. file
		end
	end)
end

return Audio
