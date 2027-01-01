--!strict
-- Quality: how much decoration this device draws. Local to each player and only about looks: colliders, rings, signs,
-- nets, checkpoints and deliveries are the same at every level.
--
-- The level never follows the kind of input: a touch screen is not a weak device. AUTO starts in the middle and moves
-- by the frame times it measures; the player can also choose a level, for a cooler phone or a longer battery.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

export type Level = "LOW" | "BALANCED" | "HIGH"
export type Choice = "AUTO" | Level
export type Look = {
	detail: number, -- goods on shelves, stalls and carts are drawn up to this many studs
	shadows: boolean, -- buildings cast shadows
	lights: number, -- lamps that light their surroundings, the nearest first
	extras: boolean, -- steam
	relief: boolean, -- joints, grain and gloss of the surfaces (Relief)
}
export type AutoState = {
	level: Level,
	slow: number, -- windows in a row that were too slow
	fast: number, -- windows in a row with nothing to complain about
	ceiling: Level, -- a level that proved too heavy is not tried again in this session
}

local Quality = {}

Quality.Looks = {
	LOW = { detail = 38, shadows = false, lights = 8, extras = false, relief = false },
	BALANCED = { detail = 72, shadows = true, lights = 20, extras = true, relief = true },
	HIGH = { detail = 130, shadows = true, lights = 43, extras = true, relief = true },
} :: { [string]: Look }

local ORDER: { Level } = { "LOW", "BALANCED", "HIGH" }
local CHOICES: { Choice } = { "AUTO", "LOW", "BALANCED", "HIGH" }
local WINDOW_SECONDS = 4
local SLOW_P95, SLOW_MEAN = 0.036, 0.0255 -- seconds: under about 40 frames a second, or with frequent drops below 28
local FAST_P95 = 0.021
local SLOW_WINDOWS, FAST_WINDOWS = 2, 4

local choice: Choice = "AUTO"
local slower: Choice = "AUTO" -- what Fast Mode goes back to
local auto: AutoState = { level = "BALANCED", slow = 0, fast = 0, ceiling = "HIGH" }
local handlers: { (Level) -> () } = {}
local paused = true

local function rank(level: Level): number
	return table.find(ORDER, level) :: number
end

-- One step of AUTO: from the frame times of a window to the next state. Pure.
function Quality.adapt(state: AutoState, mean: number, p95: number): AutoState
	local next: AutoState = table.clone(state)
	if mean > SLOW_MEAN or p95 > SLOW_P95 then
		next.slow, next.fast = state.slow + 1, 0
		if next.slow >= SLOW_WINDOWS and rank(state.level) > 1 then
			next.level = ORDER[rank(state.level) - 1]
			next.ceiling = next.level
			next.slow = 0
		end
	elseif p95 < FAST_P95 then
		next.slow, next.fast = 0, state.fast + 1
		if next.fast >= FAST_WINDOWS and rank(state.level) < rank(state.ceiling) then
			next.level = ORDER[rank(state.level) + 1]
			next.fast = 0
		end
	else
		next.slow, next.fast = 0, 0
	end
	return next
end

function Quality.getLevel(): Level
	return if choice == "AUTO" then auto.level else choice :: Level
end

function Quality.getLook(): Look
	return Quality.Looks[Quality.getLevel()]
end

function Quality.getChoice(): Choice
	return choice
end

local function announce(before: Level)
	local level = Quality.getLevel()
	if level ~= before then
		for _, handler in handlers do
			task.spawn(handler, level)
		end
	end
end

function Quality.choose(value: Choice)
	local before = Quality.getLevel()
	choice = value
	announce(before)
end

function Quality.nextChoice()
	Quality.choose(CHOICES[(table.find(CHOICES, choice) :: number) % #CHOICES + 1])
end

-- Fast Mode is the level LOW with a button of its own: one touch there, one touch back to what was chosen before.
function Quality.isFast(): boolean
	return choice == "LOW"
end

function Quality.toggleFast()
	if Quality.isFast() then
		Quality.choose(slower)
	else
		slower = choice
		Quality.choose("LOW")
	end
end

function Quality.onChanged(handler: (Level) -> ())
	table.insert(handlers, handler)
end

-- Building the town takes frame time that says nothing about drawing it: AUTO measures only after this.
function Quality.measure()
	paused = false
end

-- In Studio the attribute Quality of ReplicatedStorage.GravityTown fixes a level, to compare them from the same camera.
local function followStudio()
	local town = ReplicatedStorage:WaitForChild("GravityTown")
	local function read()
		local wanted = town:GetAttribute("Quality")
		if table.find(CHOICES, wanted) then
			Quality.choose(wanted)
		end
	end
	town:GetAttributeChangedSignal("Quality"):Connect(read)
	read()
end

function Quality.start()
	if RunService:IsStudio() then
		followStudio()
	end
	local times: { number } = {}
	local total = 0
	RunService.PreRender:Connect(function(deltaTime)
		if paused or choice ~= "AUTO" then
			return
		end
		table.insert(times, deltaTime)
		total += deltaTime
		if total < WINDOW_SECONDS then
			return
		end
		table.sort(times)
		local mean, p95 = total / #times, times[math.max(1, math.ceil(#times * 0.95))]
		table.clear(times)
		total = 0
		local before = Quality.getLevel()
		auto = Quality.adapt(auto, mean, p95)
		announce(before)
	end)
end

return Quality
