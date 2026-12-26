--!strict
-- Dialogue: one short line at a time from somebody of the town, with the name of who speaks. It never stops the player
-- and never covers another message: while a receipt or a board is on the screen, the line waits.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local UiKit = require(script.Parent.UiKit)

type Line = { speaker: string, key: string, args: { [string]: string }?, left: number, started: boolean }

local BASE_SECONDS, SECONDS_PER_LETTER = 1.8, 0.052
local WIDTH = 540
local HURRY_SECONDS = 1.6

local Dialogue = {}

local waiting: { Line } = {}
local heard: { [string]: boolean } = {}
local spokenHandlers: { (speaker: string) -> () } = {}

function Dialogue.seconds(text: string): number
	return BASE_SECONDS + #text * SECONDS_PER_LETTER
end

-- Queues a line. `speaker` is the name of a person of the town (Townsfolk) or "" for the town's own signs.
function Dialogue.say(speaker: string, key: string, args: { [string]: string }?)
	table.insert(waiting, { speaker = speaker, key = key, args = args, left = Dialogue.seconds(UptownStrings.get(key, args)), started = false })
end

-- The same line is said once per session.
function Dialogue.sayOnce(speaker: string, key: string, args: { [string]: string }?)
	if not heard[key] then
		heard[key] = true
		Dialogue.say(speaker, key, args)
	end
end

function Dialogue.clear()
	table.clear(waiting)
end

-- The moment they belong to has passed: lines nobody has heard yet are dropped, and the one on the screen ends soon.
function Dialogue.hurry()
	local now = waiting[1]
	table.clear(waiting)
	if now and now.started then
		now.left = math.min(now.left, HURRY_SECONDS)
		table.insert(waiting, now)
	end
end

function Dialogue.current(): string?
	return if waiting[1] then waiting[1].key else nil
end

-- Called when a line starts, so that the speaker can move.
function Dialogue.onSpoken(handler: (speaker: string) -> ())
	table.insert(spokenHandlers, handler)
end

-- Returns the function that shows the line on every frame.
function Dialogue.create(gui: ScreenGui): (deltaTime: number, fit: ScreenFit.Fit, cardBottom: number, busy: boolean) -> ()
	local plate = UiKit.plate(gui, "Dialogue")
	plate.Visible = false
	plate.AutomaticSize = Enum.AutomaticSize.Y
	UiKit.pad(plate, 14, 8)
	UiKit.stack(plate, 2)
	local name = UiKit.text(plate, "Speaker", 13, true, UiKit.Colors.gold)
	local text = UiKit.text(plate, "Line", 17, false)
	for order, label in { name, text } do
		label.LayoutOrder = order
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
	end
	local shown: Line? = nil

	return function(deltaTime, fit, cardBottom, busy)
		local line = waiting[1]
		plate.Visible = line ~= nil and not busy
		if line == nil or busy then
			return
		end
		if shown ~= line then
			shown = line
			line.started = true
			name.Text = if line.speaker == "" then UptownStrings.get("speaker.TOWN") else UptownStrings.get(`speaker.{line.speaker}`)
			text.Text = UptownStrings.get(line.key, line.args)
			for _, handler in spokenHandlers do
				task.spawn(handler, line.speaker)
			end
		end
		if fit.compact then
			local area = ScreenFit.messageArea(fit, cardBottom)
			plate.AnchorPoint = Vector2.zero
			plate.Position = UDim2.fromOffset(area.Min.X, area.Min.Y)
			plate.Size = UDim2.fromOffset(area.Width, 0)
			name.TextSize, text.TextSize = 11, 13
		else
			plate.AnchorPoint = Vector2.new(0.5, 1)
			plate.Position = UDim2.new(0.5, 0, 1, -172) -- above the anchor button and its message
			plate.Size = UDim2.fromOffset(math.min(WIDTH, fit.size.X - 24), 0)
			name.TextSize, text.TextSize = 13, 17
		end
		line.left -= deltaTime
		if line.left <= 0 then
			table.remove(waiting, 1)
		end
	end
end

return Dialogue
