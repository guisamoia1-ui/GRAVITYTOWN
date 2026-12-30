--!strict
-- SoundPanel: how loud each part of the town is, and what else a player may want calmer. Six rows with a smaller and a
-- louder button, so that a thumb, a key and a stick can all use them; the bar between them can be touched too. A choice of
-- this device for this visit: it is not part of the saved record.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local SoundBook = require(GravityTown:WaitForChild("SoundBook"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Audio = require(script.Parent.Audio)
local Murmur = require(script.Parent.Murmur)
local Nudge = require(script.Parent.Nudge)
local ScreenFit = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("ScreenFit"))
local UiKit = require(script.Parent.UiKit)

local C = UiKit.Colors
local WIDTH, ROW, GAP, TOP = 380, 44, 6, 48
local TRY = { MASTER = "STAMP", EFFECTS = "GLH_LOCK", UI_ALERT = "CLOCK_WARN" } :: { [string]: string } -- what is heard when it is moved

local SoundPanel = {}

local panel: Frame
local bars: { [string]: { fill: Frame, number: TextLabel } } = {}

function SoundPanel.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

function SoundPanel.close()
	panel.Visible = false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
		GuiService.SelectedObject = nil
	end
end

function SoundPanel.toggle()
	if panel == nil then
		return
	elseif SoundPanel.isOpen() then
		SoundPanel.close()
		return
	end
	panel.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = panel:FindFirstChild("Close") :: GuiObject?
	end
end

function SoundPanel.set(id: string, tenths: number)
	for _, slider in SoundBook.Sliders do
		if slider.id == id then
			for _, name in slider.groups do
				Audio.setVolume(name, math.clamp(math.floor(tenths + 0.5), 0, 10) / 10)
			end
		end
	end
	if TRY[id] then
		Audio.play(TRY[id])
	end
end

local function tenthsOf(slider: { id: string, groups: { string } }): number
	return math.floor(Audio.getVolume(slider.groups[1]) * 10 + 0.5)
end

-- Returns the function that keeps it on the screen and up to date.
function SoundPanel.create(gui: ScreenGui): (fit: ScreenFit.Fit, view: any) -> ()
	local rowsEnd = TOP + #SoundBook.Sliders * (ROW + GAP)
	local height = rowsEnd + 3 * (ROW + GAP) + 28 + 20
	panel = UiKit.plate(gui, "SoundPanel")
	panel.BackgroundTransparency = 0.04
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(WIDTH, height)
	panel.Active = true
	panel.Visible = false
	panel.ZIndex = 6
	UiKit.pad(panel, 14, 10)
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local title = UiKit.text(panel, "Title", 16, true, C.gold)
	title.Text = UptownStrings.get("sound.title")
	title.Size = UDim2.new(1, -110, 0, 38)
	title.TextYAlignment = Enum.TextYAlignment.Center
	local close = UiKit.button(panel, "Close", 13)
	close.AnchorPoint, close.Position, close.Size = Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromOffset(100, 38)
	close.Text = UptownStrings.get("menu.close")
	close.Activated:Connect(SoundPanel.close)

	for index, slider in SoundBook.Sliders do
		local y = TOP + (index - 1) * (ROW + GAP)
		local label = UiKit.text(panel, slider.id .. "Label", 13, false)
		label.Text = UptownStrings.get(`sound.{slider.id}`)
		label.Position, label.Size = UDim2.fromOffset(0, y), UDim2.fromOffset(112, ROW)
		label.TextYAlignment = Enum.TextYAlignment.Center
		for side, sign in { [-1] = "-", [1] = "+" } do
			local button = UiKit.button(panel, slider.id .. (if side < 0 then "Less" else "More"), 20)
			button.Text = sign
			button.Position = UDim2.fromOffset(if side < 0 then 116 else WIDTH - 28 - ROW, y)
			button.Size = UDim2.fromOffset(ROW, ROW)
			button.Activated:Connect(function()
				SoundPanel.set(slider.id, tenthsOf(slider) + side)
			end)
		end
		local track = UiKit.button(panel, slider.id .. "Bar", 12)
		track.AutoButtonColor, track.Selectable = false, false
		track.Position = UDim2.fromOffset(116 + ROW + 6, y + 8)
		track.Size = UDim2.fromOffset(WIDTH - 28 - 2 * ROW - 116 - 12, ROW - 16)
		track.BackgroundColor3 = C.disabled
		track.Activated:Connect(function(input)
			local share = (input.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
			SoundPanel.set(slider.id, share * 10)
		end)
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BackgroundColor3 = C.copper
		fill.BorderSizePixel = 0
		fill.Parent = track
		UiKit.round(fill, 4)
		local number = UiKit.text(track, "Number", 13, true)
		number.Size = UDim2.fromScale(1, 1)
		number.TextXAlignment, number.TextYAlignment = Enum.TextXAlignment.Center, Enum.TextYAlignment.Center
		number.ZIndex = 2
		bars[slider.id] = { fill = fill, number = number }
	end

	local mute = UiKit.button(panel, "Mute", 13)
	mute.Activated:Connect(function()
		Audio.setMuted(not Audio.isMuted())
	end)
	local words = UiKit.button(panel, "Words", 13)
	words.Activated:Connect(function()
		Murmur.setCaptions(not Murmur.hasCaptions())
	end)
	local camera = UiKit.button(panel, "Camera", 13)
	camera.Activated:Connect(function()
		Nudge.setEnabled(not Nudge.isEnabled())
	end)
	for index, button in { mute, words, camera } do
		button.Position = UDim2.fromOffset(0, rowsEnd + (index - 1) * (ROW + GAP))
		button.Size = UDim2.new(1, 0, 0, ROW)
	end
	local note = UiKit.text(panel, "Note", 12, false, C.muted)
	note.Text = UptownStrings.get("sound.note")
	note.Position = UDim2.fromOffset(0, rowsEnd + 3 * (ROW + GAP))

	return function(fit)
		if not panel.Visible then
			return
		end
		scale.Scale = math.min(1, (fit.size.X - 16) / WIDTH, (fit.size.Y - 16) / height)
		for _, slider in SoundBook.Sliders do
			local tenths = tenthsOf(slider)
			bars[slider.id].fill.Size = UDim2.fromScale(tenths / 10, 1)
			bars[slider.id].number.Text = `{tenths * 10}%`
		end
		mute.Text = UptownStrings.get(if Audio.isMuted() then "sound.mute.on" else "sound.mute.off")
		mute.BackgroundColor3 = if Audio.isMuted() then C.red else C.green
		words.Text = UptownStrings.get(if Murmur.hasCaptions() then "sound.words.on" else "sound.words.off")
		camera.Text = UptownStrings.get(if Nudge.isEnabled() then "sound.camera.on" else "sound.camera.off")
	end
end

return SoundPanel
