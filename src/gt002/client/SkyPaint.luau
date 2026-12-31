--!strict
-- SkyPaint: the sky of Gravity Town (D-RESET-01, boards 01 MASTER and 02 VIEWS): deep blue, great sunlit cumulus around the horizon,
-- a sea of cloud far under the islands, ice high above. It was painted once by tools/blender/sky.py, travels inside the place
-- without any uploaded picture, and SkyCodec unpacks it here. It also decides the colour of every reflection and of every shadow,
-- because the engine lights the town with it.
-- First the whole sky small, within a few frames, so that nobody meets the engine's grey; then the large faces, a little in every
-- frame: the four sides together, as soon as they are ready, and what lies under and over the courier after them.
-- Downtown keeps the engine's own dusk: the painted sky goes when its light takes over (LookControl).

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local LookControl = require(script.Parent.LookControl)
local SkyCodec = require(script.Parent.SkyCodec)
local UptownArt = require(script.Parent.UptownArt)

local AWAY_DUSK = 0.45 -- how much of Downtown's light sends the painted sky away
local CHECK_SECONDS = 0.5
local UPLOADS_AT_ONCE = 2

-- In the order in which they lie in the small picture, one under the other (FACES in sky.py). Which way each one looks was measured
-- in Studio 0.751: front north (-z), left east (+x), back south, right west; the right edge of up and down is north.
local FACES = { "Front", "Left", "Back", "Right", "Up", "Down" }
local STAGES = { { "Front", "Left", "Right", "Back" }, { "Down", "Up" } } -- couriers arrive looking north

local SkyPaint = {}

local shown: Sky? = nil
local done = false

local function refresh()
	if shown then
		local parent = if (LookControl.dusk() or 0) > AWAY_DUSK then nil else Lighting
		if shown.Parent ~= parent then
			shown.Parent = parent
		end
	end
end

local function count(contents: { [string]: Content }): number
	local n = 0
	for _ in contents do
		n += 1
	end
	return n
end

local function show(contents: { [string]: Content })
	local sky = Instance.new("Sky")
	sky.Name = "UptownSky"
	sky.SunAngularSize = 14
	sky.StarCount = 0
	for face, content in contents do
		(sky :: any)[`Skybox{face}Content`] = content
	end
	local before = shown
	shown = sky
	refresh()
	if before then
		before:Destroy()
	end
end

local function read(name: string): SkyCodec.Picture
	local data = assert(UptownArt.sky(name, SkyCodec.breathe), `this build has no sky "{name}"`)
	return SkyCodec.decode(SkyCodec.unpack(data), SkyCodec.breathe)
end

-- Runs a callback for each name, a few at a time, and waits for all. Returns the first failure.
local function each(names: { string }, atOnce: number, callback: (string) -> ()): string?
	local waiting, failure = 0, nil :: string?
	for _, name in names do
		while waiting >= atOnce do
			task.wait()
		end
		waiting += 1
		task.spawn(function()
			local ok, message = pcall(callback, name)
			if not ok then
				failure = failure or `{name}: {message}`
			end
			waiting -= 1
		end)
	end
	while waiting > 0 do
		task.wait()
	end
	return failure
end

-- The six faces of the small picture.
local function paintSmall(): { [string]: Content }
	local whole = read("first")
	local side = whole.width
	local bytes = side * side * 4
	local contents: { [string]: Content } = {}
	local failure = each(FACES, #FACES, function(face)
		local pixels = buffer.create(bytes)
		buffer.copy(pixels, 0, whole.pixels, ((table.find(FACES, face) :: number) - 1) * bytes, bytes)
		contents[face] = SkyCodec.picture(pixels, side, side)
	end)
	assert(failure == nil, failure)
	return contents
end

-- True once nothing more of the sky is going to be painted: CloudSea waits for it with its own pictures.
function SkyPaint.isDone(): boolean
	return done
end

function SkyPaint.start()
	task.spawn(function()
		local startedAt = os.clock()
		local function report(what: string)
			if RunService:IsStudio() then
				print(string.format("[SkyPaint] %s after %.2f s (%.2f s of work)", what, os.clock() - startedAt, SkyCodec.worked()))
			end
		end
		local ok, small = pcall(paintSmall)
		if ok then
			show(small)
			report("small sky")
		else
			warn(`[SkyPaint] no small sky: {small}`)
		end
		local contents: { [string]: Content } = if ok then small else {}
		local whole = ok
		for stage, faces in STAGES do
			local failure = each(faces, UPLOADS_AT_ONCE, function(face)
				local picture = read(string.lower(face))
				contents[face] = SkyCodec.picture(picture.pixels, picture.width, picture.height)
			end)
			if failure then
				warn(`[SkyPaint] {if ok then "a part of the sky stays small" else "the engine's own sky stays"}: {failure}`)
			end
			whole = whole or count(contents) == #FACES
			if whole then -- never a sky with a face missing
				show(contents)
				report(if stage == #STAGES then "whole sky" else "the four sides")
			end
		end
		done = true
	end)
	task.spawn(function()
		while true do
			refresh()
			task.wait(CHECK_SECONDS)
		end
	end)
end

return SkyPaint
