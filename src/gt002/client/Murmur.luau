--!strict
-- Murmur: people who stand together say something to each other when somebody comes near. Two lines, then the pair is quiet
-- for a while, and the next pair says something else. The words stand over their heads too, so nobody needs to hear them.
--
-- The voices are the ones that Roblox itself speaks with (AudioTextToSpeech), one request for each line and visit; they
-- stand in for recorded actors (assets/audio/MANIFEST.json). Without them the words alone are shown.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Language = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Language"))
local Town = ReplicatedStorage:WaitForChild("GravityTown")
local SoundBook = require(Town:WaitForChild("SoundBook"))
local MurmurRules = require(Town:WaitForChild("MurmurRules"))
local UptownStrings = require(Town:WaitForChild("UptownStrings"))
local Audio = require(script.Parent.Audio)
local Citizens = require(script.Parent.Citizens)
local Quality = require(script.Parent.Quality)

type Mouth = { part: BasePart, emitter: any, label: TextLabel, board: BillboardGui }
type Talk = { key: string, pair: number, turn: number, untilTime: number, places: { Vector3 }, mouth: Mouth }

local NEAR, FAR = 5, 28 -- studs; ordinary talk
local HEAD = Vector3.new(0, 3.3, 0)
local LOOK_EVERY = 0.7
local LOAD_AFTER, LOAD_EVERY = 14, 11 -- seconds; the service allows a handful of requests a minute
local SPEAKERS = { { voice = "1", pitch = -1, speed = 0.96 }, { voice = "2", pitch = 0.5, speed = 0.98 } }

local Murmur = {}

local mouths: { Mouth } = {}
local talks: { Talk } = {}
local memory = MurmurRules.new()
local lines: { [string]: any } = {}
local captions = true
local dice = Random.new()

function Murmur.setCaptions(value: boolean)
	captions = value
end
function Murmur.hasCaptions(): boolean
	return captions
end

local function newMouth(parent: Instance): Mouth
	local part = Instance.new("Part")
	part.Name = "Mouth"
	part.Anchored, part.Transparency, part.Size = true, 1, Vector3.one * 0.2
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Parent = parent
	local emitter: any = nil
	if Audio.input("NPC_VOICE") then
		pcall(function()
			emitter = Instance.new("AudioEmitter" :: any)
			emitter.AudioInteractionGroup = "TownNPC_VOICE"
			emitter.AcousticSimulationEnabled = false
			emitter:SetDistanceAttenuation(SoundBook.curve(NEAR, FAR))
			emitter.Parent = part
		end)
	end
	local board = Instance.new("BillboardGui")
	board.Name = "Words"
	board.Size = UDim2.fromOffset(230, 44)
	board.StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0)
	board.MaxDistance = 34
	board.LightInfluence = 0
	board.Enabled = false
	board.Parent = part
	local label = Instance.new("TextLabel")
	label.AnchorPoint, label.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 1)
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.BackgroundColor3, label.BackgroundTransparency = Color3.fromRGB(26, 46, 46), 0.22
	label.TextColor3 = Color3.fromRGB(244, 234, 210)
	label.FontFace = Font.fromEnum(Enum.Font.GothamMedium)
	label.TextSize = 13
	label.TextWrapped = true
	label.Parent = board
	local width = Instance.new("UISizeConstraint")
	width.MaxSize = Vector2.new(224, 60)
	width.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 4), UDim.new(0, 4)
	pad.Parent = label
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 8)
	round.Parent = label
	return { part = part, emitter = emitter, label = label, board = board }
end

-- One line after the other, slowly, and only while somebody can hear.
local function fetch(parent: Instance)
	task.wait(LOAD_AFTER)
	for pair = 1, MurmurRules.PAIRS do
		for turn, speaker in SPEAKERS do
			-- These voices speak English: in Portuguese the words over the heads are all there is.
			while Town:GetAttribute("Sounds") == false or Audio.isMuted() or Audio.getVolume("NPC_VOICE") == 0 or Language.isPortuguese() do
				task.wait(2)
			end
			local key = MurmurRules.key(pair, turn)
			local fine, voice = pcall(function()
				local item: any = Instance.new("AudioTextToSpeech" :: any)
				item.Name = key
				item.Text, item.VoiceId, item.Pitch, item.Speed = UptownStrings.get(key), speaker.voice, speaker.pitch, speaker.speed
				item.Parent = parent
				local status = item:LoadAsync()
				assert(item.IsLoaded or status == Enum.AssetFetchStatus.Success, "not loaded")
				return item
			end)
			if fine then
				lines[key] = voice
			end
			task.wait(LOAD_EVERY)
		end
	end
end

local function say(talk: Talk)
	local key = MurmurRules.key(talk.pair, talk.turn)
	local mouth, text = talk.mouth, UptownStrings.get(key)
	local place = talk.places[talk.turn] or talk.places[1]
	mouth.part.Position = place + HEAD
	mouth.label.Text = text
	mouth.board.Enabled = captions
	local length = MurmurRules.reading(text)
	local voice = if Language.isPortuguese() then nil else lines[key]
	if voice and mouth.emitter then
		for _, wire in voice:GetChildren() do
			if wire:IsA("Wire") then
				wire:Destroy()
			end
		end
		local wire = Instance.new("Wire")
		wire.SourceInstance, wire.TargetInstance = voice, mouth.emitter
		wire.Parent = voice
		voice.TimePosition = 0
		voice:Play()
		length = math.max(voice.TimeLength + 0.3, 1.6)
		Audio.duck("MUSIC", 0.6, length)
	end
	Audio.note(key, place, false)
	talk.untilTime = os.clock() + length
end

function Murmur.count(): (number, number)
	local loaded = 0
	for _ in lines do
		loaded += 1
	end
	return #talks, loaded
end

function Murmur.start()
	local folder = Instance.new("Folder")
	folder.Name = "Murmur"
	folder.Parent = workspace
	for _ = 1, 2 do
		table.insert(mouths, newMouth(folder))
	end
	if Audio.input("NPC_VOICE") then
		task.spawn(fetch, folder)
	end
	local lookedAt = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		for index = #talks, 1, -1 do
			local talk = talks[index]
			if now >= talk.untilTime then
				if talk.turn == 1 then
					talk.turn = 2
					say(talk)
				else
					talk.mouth.board.Enabled = false
					table.remove(talks, index)
					table.insert(mouths, talk.mouth)
				end
			end
		end
		if now - lookedAt < LOOK_EVERY then
			return
		end
		lookedAt = now
		local camera, low = workspace.CurrentCamera, Quality.getLevel() == "LOW"
		if camera == nil or #mouths == 0 or (low and #talks > 0) then
			return
		end
		local eye = camera.CFrame.Position
		local pair = MurmurRules.choose(memory, MurmurRules.pairsOf(Citizens.talkers(eye, if low then 18 else FAR)), eye, now, dice:NextNumber())
		if pair then
			local mouth = table.remove(mouths) :: Mouth
			local talk = { key = pair.key, pair = pair.line, turn = 1, untilTime = 0, places = pair.places, mouth = mouth }
			table.insert(talks, talk)
			say(talk)
		end
	end)
end

return Murmur
