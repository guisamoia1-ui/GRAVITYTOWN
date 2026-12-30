--!strict
-- Dialogue: one short line at a time from somebody of the town, with the name of who speaks. It never stops the player
-- and never covers another message: while a receipt or a board is on the screen, the line waits.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local UiKit = require(script.Parent.UiKit)

type Line = { speaker: string, key: string, args: { [string]: string }?, left: number, started: boolean, ofStage: boolean, born: number }

local BASE_SECONDS, SECONDS_PER_LETTER = 1.8, 0.052
local WIDTH = 540
local HURRY_SECONDS = 1.6
local STALE_SECONDS = 14 -- a line that could not be shown by then has nothing to do with the moment any more

local Dialogue = {}

local waiting: { Line } = {}
local heard: { [string]: boolean } = {}
local spokenHandlers: { (speaker: string) -> () } = {}
local covered = false -- a board or a receipt has the screen

function Dialogue.seconds(text: string): number
	return BASE_SECONDS + #text * SECONDS_PER_LETTER
end

-- Queues a line. `speaker` is the name of a person of the town (Townsfolk) or "" for the town's own signs. A line that
-- belongs to a stage of the shift ends with it.
function Dialogue.say(speaker: string, key: string, args: { [string]: string }?, ofStage: boolean?)
	table.insert(waiting, {
		speaker = speaker,
		key = key,
		args = args,
		left = Dialogue.seconds(UptownStrings.get(key, args)),
		started = false,
		ofStage = ofStage == true,
		born = os.clock(),
	})
end

-- The same line is said once per session.
function Dialogue.sayOnce(speaker: string, key: string, args: { [string]: string }?, ofStage: boolean?)
	if not heard[key] then
		heard[key] = true
		Dialogue.say(speaker, key, args, ofStage)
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

-- A stage of the shift has passed. Its lines go with it, but whoever has just received a box still says thank you.
function Dialogue.endStage()
	for i = #waiting, 1, -1 do
		local line = waiting[i]
		if line.ofStage and line.started and not covered then
			line.left = math.min(line.left, HURRY_SECONDS)
		elseif line.ofStage then
			table.remove(waiting, i)
		end
	end
end

function Dialogue.current(): string?
	return if waiting[1] then waiting[1].key else nil
end

-- Where the line stands on the screen now, or nil: the marker of the next place keeps clear of it.
function Dialogue.area(gui: ScreenGui): Rect?
	local plate = gui:FindFirstChild("Dialogue") :: Frame?
	if plate == nil or not plate.Visible then
		return nil
	end
	local at = plate.AbsolutePosition - gui.AbsolutePosition
	return Rect.new(at, at + plate.AbsoluteSize)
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
		while waiting[1] and not waiting[1].started and os.clock() - waiting[1].born > STALE_SECONDS do
			table.remove(waiting, 1)
		end
		local line = waiting[1]
		covered = busy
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
			-- Above the anchor button and its message, and on a tablet above the jump button too.
			plate.Position = UDim2.new(0.5, 0, 1, if UserInputService.PreferredInput == Enum.PreferredInput.Touch then -222 else -172)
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
