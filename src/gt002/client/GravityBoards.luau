--!strict
-- GravityBoards: the live text of the split-flap boards (VHS-03A, VHS-04B). Same snapshot, same clock and same
-- rounding as the HUD, so a board can never disagree with it. The boards only read; they have no timer of their own.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityClock = require(GravityLab:WaitForChild("GravityClock"))
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local GravityState = require(GravityLab:WaitForChild("GravityState"))
local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))
local DisplayClock = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("DisplayClock"))

local TAG = "GravityBoard"
local PIXELS_PER_STUD = 60
local COLUMNS = 12 -- flaps per row, as in the original model
local FLAP_COLOR = Color3.fromRGB(38, 41, 47)
local TEXT_COLOR = Color3.fromRGB(255, 233, 184)
local WARNING_COLOR = Color3.fromRGB(255, 177, 74)
local FONT = Font.fromEnum(Enum.Font.GothamBlack)

type Board = { top: TextLabel, bottom: TextLabel }

local GravityBoards = {}

local boards: { [Instance]: Board } = {}

-- The flaps have square corners on purpose: plain frames are drawn together, but every rounded one costs a draw call.
local function addRow(gui: SurfaceGui, name: string, y: number): TextLabel
	local row = Instance.new("Frame")
	row.Name = name
	row.Size = UDim2.fromScale(1, 0.5)
	row.Position = UDim2.fromScale(0, y)
	row.BackgroundTransparency = 1
	for column = 0, COLUMNS - 1 do
		for half = 0, 1 do
			local flap = Instance.new("Frame")
			flap.Size = UDim2.new(1 / COLUMNS, -4, 0.5, -4)
			flap.Position = UDim2.new(column / COLUMNS, 2, half / 2, 2)
			flap.BackgroundColor3 = FLAP_COLOR
			flap.BorderSizePixel = 0
			flap.Parent = row
		end
	end
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.Size = UDim2.fromScale(0.96, 0.86)
	text.Position = UDim2.fromScale(0.02, 0.07)
	text.BackgroundTransparency = 1
	text.FontFace = FONT
	text.TextColor3 = TEXT_COLOR
	text.TextScaled = true
	text.ZIndex = 2
	text.Parent = row
	row.Parent = gui
	return text
end

local function addBoard(part: Instance)
	if not part:IsA("BasePart") or boards[part] then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "BoardGui"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.MaxDistance = 220
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.LightInfluence = 0
	boards[part] = { top = addRow(gui, "Top", 0), bottom = addRow(gui, "Bottom", 0.5) }
	gui.Parent = part
end

local shownTop, shownBottom, shownColor = "", "", TEXT_COLOR

local function show(top: string, bottom: string, color: Color3)
	shownTop, shownBottom, shownColor = top, bottom, color
	for _, board in boards do
		board.top.Text = top
		board.bottom.Text = bottom
		board.bottom.TextColor3 = color
	end
end

-- "08", or "120". Rounds up like the HUD's countdown.
function GravityBoards.formatSeconds(remaining: number): string
	return string.format("%02d", math.max(0, math.ceil(remaining)))
end

local function update()
	local clock = GravityState.resolve(DisplayClock.now())
	local top, bottom, color = UptownStrings.get("board.syncing"), "", TEXT_COLOR
	if clock then
		top = UptownStrings.get(if clock.phase == "DOWN" then "board.next.up" else "board.next.down")
		bottom = UptownStrings.get("board.seconds", { seconds = GravityBoards.formatSeconds(clock.remaining) })
		local cycle = GravityConfig.Cycle
		if GravityClock.warningFor(clock.remaining, cycle.WarningSeconds, cycle.UrgentSeconds) ~= "NONE" then
			color = WARNING_COLOR
		end
	end
	if top ~= shownTop or bottom ~= shownBottom or color ~= shownColor then
		show(top, bottom, color)
	end
end

function GravityBoards.start()
	local function add(part: Instance)
		addBoard(part)
		show(shownTop, shownBottom, shownColor)
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(part)
		boards[part] = nil
	end)
	for _, part in CollectionService:GetTagged(TAG) do
		add(part)
	end
	RunService.RenderStepped:Connect(update)
end

return GravityBoards
