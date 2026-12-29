--!strict
-- DecisionPanel: a question of somebody of the town that has more than one answer (a quest step with `decide`). It only
-- asks: the server takes one of the answers, once, and only from a courier who stands there. No answer pays more or closes
-- anything; it changes what people say.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local Quests = require(GravityTown:WaitForChild("Quests"))
local UptownStrings = require(GravityTown:WaitForChild("UptownStrings"))
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local LEAVE_STUDS = 12 -- whoever walks away has not decided
local SIZE = Vector2.new(430, 232)
local ANSWER_HEIGHT = 40
local KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3 }

local DecisionPanel = {}

local gui: ScreenGui? = nil
local openQuest: string? = nil

function DecisionPanel.isOpen(): boolean
	return gui ~= nil
end

function DecisionPanel.close()
	if gui then
		gui:Destroy()
		gui, openQuest = nil, nil
	end
end

function DecisionPanel.answer(index: number)
	local snapshot = Courier.getSnapshot()
	local step = if snapshot and openQuest then Quests.step(snapshot, openQuest) else nil
	local answer = if step and step.decide then step.decide[index] else nil
	if answer then
		Courier.request("DECIDE", answer)
		DecisionPanel.close()
	end
end

function DecisionPanel.open(questId: string, person: string, answers: { string })
	if gui then
		return
	end
	local new = Instance.new("ScreenGui")
	new.Name = "DecisionPanel"
	new.ResetOnSpawn = true
	new.DisplayOrder = 8
	new.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local sheet = UiKit.plate(new, "Sheet")
	sheet.BackgroundTransparency = 0
	sheet.AnchorPoint, sheet.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.55)
	sheet.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	UiKit.pad(sheet, 16, 12)
	local scale = Instance.new("UIScale")
	scale.Parent = sheet
	local name = UiKit.text(sheet, "Speaker", 13, true, UiKit.Colors.gold)
	name.Text = UptownStrings.get(`speaker.{person}`)
	local question = UiKit.text(sheet, "Question", 16, false)
	question.Position, question.Size, question.TextYAlignment = UDim2.fromOffset(0, 20), UDim2.new(1, 0, 0, 44), Enum.TextYAlignment.Top
	question.Text = UptownStrings.get(`quest.{questId}.ask`)
	local buttons = {}
	for index, answer in answers do
		local button = UiKit.button(sheet, answer, 16)
		button.Position, button.Size = UDim2.fromOffset(0, 70 + (index - 1) * (ANSWER_HEIGHT + 6)), UDim2.new(1, 0, 0, ANSWER_HEIGHT)
		button.Text = UptownStrings.get(`quest.{questId}.ask.{answer}`)
		button.Activated:Connect(function()
			DecisionPanel.answer(index)
		end)
		table.insert(buttons, button)
	end
	new.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui, openQuest = new, questId
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = buttons[1]
	end

	local keys = UserInputService.InputBegan:Connect(function(input, taken)
		if not taken and KEYS[input.KeyCode] then
			DecisionPanel.answer(KEYS[input.KeyCode])
		end
	end)
	local watch: RBXScriptConnection
	watch = RunService.PreRender:Connect(function()
		if gui ~= new or new.Parent == nil then
			watch:Disconnect()
			keys:Disconnect()
			if gui == new then
				gui, openQuest = nil, nil
			end
			return
		end
		local size = new.AbsoluteSize
		scale.Scale = math.clamp(math.min((size.X - 24) / SIZE.X, (size.Y - 40) / SIZE.Y), 0.6, 1.25)
		local view, place = Courier.view(), Quests.whereIs(person)
		local step = if view then Quests.step(view.snapshot, questId) else nil
		if view == nil or place == nil or step == nil or step.decide == nil or (view.position - place).Magnitude > LEAVE_STUDS then
			DecisionPanel.close()
		end
	end)
end

return DecisionPanel
