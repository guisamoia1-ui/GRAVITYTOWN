--!strict
-- Trial: the server's side of the Courier's Trial (TrialRules). It keeps where a new courier is in the three jobs, checks every
-- step against the avatar the server itself sees, and hangs what is carried on it. It gives nothing: no credits, no reputation
-- and no licence, because there is no side yet that they would belong to.
--
-- Whoever falls, recovers or gets a new avatar goes on from the same beat with the same load: there is nothing to lose here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local TrialRules = require(GravityTown.TrialRules)
local UptownStrings = require(GravityTown.UptownStrings)
local CargoArt = require(script.Parent.CargoArt)

type Avatar = { character: Model, root: BasePart, humanoid: Humanoid }
type Run = { flags: TrialRules.Flags, rig: Model?, character: Model?, falls: number? }

local Trial = {}

local runs: { [Player]: Run } = {}

-- Does this account still have to play it? The suites written before it switch it off (GravityLabDev, Trial = false).
function Trial.isNeeded(flags: TrialRules.Flags): boolean
	local dev = if RunService:IsStudio() then ServerStorage:FindFirstChild("GravityLabDev") else nil
	return TrialRules.ENABLED and not (dev and dev:GetAttribute("Trial") == false) and not TrialRules.isOver(flags)
end

function Trial.open(player: Player, flags: TrialRules.Flags)
	runs[player] = { flags = flags, rig = nil, character = nil, falls = nil }
end

function Trial.isOn(player: Player): boolean
	return runs[player] ~= nil
end

local function undress(run: Run)
	if run.rig then
		run.rig:Destroy()
		run.rig = nil
	end
end

function Trial.close(player: Player)
	local run = runs[player]
	if run then
		runs[player] = nil
		undress(run)
	end
end

-- Hangs on this avatar what its courier carries now.
function Trial.dress(player: Player, avatar: Avatar)
	local run = runs[player]
	if run == nil then
		return
	end
	undress(run)
	local cargo = TrialRules.Cargo[TrialRules.cargoOf(run.flags) or ""]
	local torso = avatar.character:FindFirstChild("UpperTorso") or avatar.character:FindFirstChild("Torso")
	if cargo and torso and torso:IsA("BasePart") then
		local rig = CargoArt.newCarry(cargo.asset, torso.Size, UptownStrings.get(cargo.labelKey), cargo.kind, nil)
		CargoArt.attach(torso, rig)
		CargoArt.setLockState(rig, "LOCKED")
		run.rig = rig
	end
end

-- What the owner is told: how many beats are behind them, and their answers.
function Trial.stateOf(player: Player): { beat: number, picks: { string } }?
	local run = runs[player]
	return if run then { beat = TrialRules.count(run.flags), picks = TrialRules.picks(run.flags) } else nil
end

-- One step, as asked by the client. Returns why not, or nil.
function Trial.step(player: Player, avatar: Avatar?, step: string): string?
	local run = runs[player]
	if run == nil or step == "GRIP" then
		return "UNKNOWN" -- a grip is seen, not told
	elseif step == "SKIP" then
		TrialRules.skip(run.flags)
		return nil
	elseif avatar == nil or avatar.root:GetAttribute("GT_State") == "RECOVERING" then
		return "NOT_READY"
	end
	local reason = TrialRules.advance(run.flags, step, avatar.root.Position, true)
	if reason == nil then
		Trial.dress(player, avatar)
	end
	return reason
end

-- Runs every step. Returns "GRIP" when the ring was held, "FELL" after a recovery, or nil.
function Trial.watch(player: Player, avatar: Avatar?): string?
	local run = runs[player]
	if run == nil or avatar == nil then
		return nil
	end
	local falls = avatar.root:GetAttribute("GT_RecoverCount")
	falls = if type(falls) == "number" then falls else 0
	if run.character ~= avatar.character then
		run.character, run.falls = avatar.character, falls
	elseif falls ~= run.falls then
		run.falls = falls
		return "FELL"
	end
	local beat = TrialRules.current(run.flags)
	if beat and beat.kind == "GRIP" and avatar.root:GetAttribute("GT_State") == "ANCHORED" then
		return if TrialRules.advance(run.flags, "GRIP", avatar.root.Position, true) == nil then "GRIP" else nil
	end
	return nil
end

return Trial
