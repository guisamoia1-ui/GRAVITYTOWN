--!strict
-- QuestMarks: a small gold mark over whoever has an errand to give, and over whoever the errand in hand is waiting for.
-- Decoration of the state the server sent; it is only drawn close by and never through a wall.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Quests = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Quests"))
local Courier = require(script.Parent.Courier)
local UiKit = require(script.Parent.UiKit)

local ABOVE = Vector3.new(0, 7.2, 0) -- over the person's head
local REACH = 90
local REFRESH_SECONDS = 0.5

local QuestMarks = {}

-- Everybody who can ever have a part in a quest.
local people: { string } = {}
do
	local seen: { [string]: boolean } = {}
	local function note(person: string?)
		if person and not seen[person] then
			seen[person] = true
			table.insert(people, person)
		end
	end
	for _, id in Quests.Order do
		note(Quests.List[id].giver)
		for _, step in Quests.List[id].steps do
			note(step.talk)
		end
	end
end

local marks: { [string]: BillboardGui } = {}

local function newMark(): BillboardGui
	local mark = Instance.new("BillboardGui")
	mark.Name = "QuestMark"
	mark.Size = UDim2.fromOffset(30, 30)
	mark.MaxDistance = REACH
	mark.LightInfluence = 0
	local text = UiKit.text(mark, "Mark", 28, true, UiKit.Colors.gold)
	text.Size = UDim2.fromScale(1, 1)
	text.TextXAlignment = Enum.TextXAlignment.Center
	local edge = Instance.new("UIStroke")
	edge.Thickness = 2
	edge.Parent = text
	return mark
end

local function refresh()
	local snapshot = Courier.getSnapshot()
	for _, person in people do
		local questId = if snapshot then Quests.matterOf(snapshot, person) else nil
		local place = if questId then Quests.whereIs(person) else nil
		local mark = marks[person]
		if questId and place and snapshot then
			if mark == nil then
				local holder = Instance.new("Attachment")
				holder.Name = `QuestMark{person}`
				holder.Parent = workspace.Terrain
				mark = newMark()
				mark.Adornee = holder
				mark.Parent = holder
				marks[person] = mark
			end
			(mark.Adornee :: Attachment).WorldPosition = place + ABOVE;
			(mark:FindFirstChild("Mark") :: TextLabel).Text = if Quests.step(snapshot, questId) then "?" else "!"
			mark.Enabled = true
		elseif mark then
			mark.Enabled = false
		end
	end
end

function QuestMarks.start()
	task.spawn(function()
		while true do
			refresh()
			task.wait(REFRESH_SECONDS)
		end
	end)
end

return QuestMarks
