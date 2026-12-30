--!strict
-- Chimes: the few small sounds of the hands and the lock. They are made of the sounds that every Roblox client already has
-- (rbxasset://sounds), played quicker or slower, so nothing is uploaded and nothing belongs to anybody else. Quiet, only for
-- this player, and never needed: whatever they say is also seen.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

export type Name = "LOCK" | "PASS" | "STAMP" | "PAID" | "REFUSED" | "VAULT" | "HOOK" | "BITE" | "OVER" | "THUD"
type Note = { file: string, speed: number, volume: number, after: number }

local SCORE: { [string]: { Note } } = {
	LOCK = { -- a bolt that goes home
		{ file = "action_jump_land.mp3", speed = 1.9, volume = 0.3, after = 0 },
		{ file = "action_jump_land.mp3", speed = 1.35, volume = 0.38, after = 0.07 },
		{ file = "volume_slider.ogg", speed = 1.9, volume = 0.12, after = 0.09 },
	},
	PASS = { { file = "action_get_up.mp3", speed = 1.5, volume = 0.14, after = 0 } },
	STAMP = { { file = "action_jump_land.mp3", speed = 0.72, volume = 0.5, after = 0 } },
	PAID = {
		{ file = "volume_slider.ogg", speed = 1, volume = 0.22, after = 0.06 },
		{ file = "volume_slider.ogg", speed = 1.26, volume = 0.22, after = 0.15 },
		{ file = "volume_slider.ogg", speed = 1.5, volume = 0.24, after = 0.24 },
	},
	REFUSED = {
		{ file = "volume_slider.ogg", speed = 0.62, volume = 0.24, after = 0 },
		{ file = "volume_slider.ogg", speed = 0.52, volume = 0.24, after = 0.13 },
	},
	VAULT = { { file = "action_jump.mp3", speed = 1.25, volume = 0.16, after = 0 } },
	HOOK = { -- the spring, and the drum that runs off
		{ file = "action_jump.mp3", speed = 1.9, volume = 0.24, after = 0 },
		{ file = "volume_slider.ogg", speed = 2.1, volume = 0.1, after = 0.03 },
		{ file = "volume_slider.ogg", speed = 2.4, volume = 0.1, after = 0.07 },
	},
	BITE = { -- iron on a ledge, then the drum pulls
		{ file = "action_jump_land.mp3", speed = 2.3, volume = 0.34, after = 0 },
		{ file = "volume_slider.ogg", speed = 0.8, volume = 0.16, after = 0.01 },
		{ file = "action_falling.ogg", speed = 1.7, volume = 0.1, after = 0.05 },
	},
	OVER = { { file = "action_jump_land.mp3", speed = 1.15, volume = 0.26, after = 0.05 } },
	THUD = { -- something in the box has moved
		{ file = "action_jump_land.mp3", speed = 0.6, volume = 0.42, after = 0 },
		{ file = "action_jump_land.mp3", speed = 2.6, volume = 0.18, after = 0.06 },
		{ file = "action_jump_land.mp3", speed = 3, volume = 0.12, after = 0.13 },
	},
}
local VOICES = 2 -- of one note at the same time

local Chimes = {}

local enabled = true
local voices: { [Note]: { Sound } } = {}
local turn: { [Note]: number } = {}

local function voiceOf(note: Note): Sound
	local list = voices[note]
	if list == nil then
		list = {}
		for _ = 1, VOICES do
			local sound = Instance.new("Sound")
			sound.Name = "Chime"
			sound.SoundId = `rbxasset://sounds/{note.file}`
			sound.PlaybackSpeed = note.speed
			sound.Volume = note.volume
			sound.Parent = SoundService
			table.insert(list, sound)
		end
		voices[note], turn[note] = list, 0
	end
	turn[note] = turn[note] % VOICES + 1
	return list[turn[note]]
end

-- A choice of the player; also off while the attribute Sounds of GravityTown is false.
function Chimes.setEnabled(value: boolean)
	enabled = value
end
function Chimes.isEnabled(): boolean
	return enabled and ReplicatedStorage:WaitForChild("GravityTown"):GetAttribute("Sounds") ~= false
end

function Chimes.play(name: Name)
	if not Chimes.isEnabled() then
		return
	end
	for _, note in SCORE[name] do
		task.delay(note.after, function()
			voiceOf(note):Play()
		end)
	end
end

return Chimes
