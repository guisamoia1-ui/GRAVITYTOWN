--!strict
-- Chimes: the few sounds of the hands and the lock by their old short names. What they are is in SoundBook, how they are
-- played in Audio. Quiet, only for this player, and never needed: whatever they say is also seen.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Audio = require(script.Parent.Audio)

export type Name = "LOCK" | "PASS" | "TAKE" | "DROP" | "STAMP" | "PAID" | "REFUSED" | "VAULT" | "HOOK" | "BITE" | "OVER" | "THUD" | "PAGE"

local CUES: { [string]: string } = {
	LOCK = "DIAL_LOCK", PASS = "PASS", TAKE = "CARGO_TAKE", DROP = "CARGO_DROP", STAMP = "STAMP", PAID = "PAID", REFUSED = "REFUSED",
	VAULT = "VAULT", HOOK = "HOOK_CAST", BITE = "HOOK_ATTACH", OVER = "HOOK_OVER", THUD = "THUD", PAGE = "PAGE",
}

local Chimes = {}

function Chimes.setEnabled(value: boolean)
	Audio.setMuted(not value)
end

function Chimes.isEnabled(): boolean
	return not Audio.isMuted() and ReplicatedStorage:WaitForChild("GravityTown"):GetAttribute("Sounds") ~= false
end

function Chimes.play(name: Name)
	Audio.play(CUES[name])
end

return Chimes
