--!strict
-- QaLabels: the instruction boards of GT-001 (LAUNCH, CRATES, BLOCKED ...) are test equipment. Players see the enamel
-- signs of the street instead. For a test session, set the attribute GT_QaLabels to true on Workspace: they come back.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityConfig = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("GravityConfig"))

local QA_TAG = "LabLabelQa"
local ATTRIBUTE = "GT_QaLabels"

local QaLabels = {}

local function show(label: Instance)
	if label:IsA("BasePart") and workspace:GetAttribute(ATTRIBUTE) == true then
		label.Transparency = 0
		label:AddTag(GravityConfig.Tags.Label)
	end
end

function QaLabels.start()
	local function showAll()
		for _, label in CollectionService:GetTagged(QA_TAG) do
			show(label)
		end
	end
	workspace:GetAttributeChangedSignal(ATTRIBUTE):Connect(showAll)
	CollectionService:GetInstanceAddedSignal(QA_TAG):Connect(show)
	showAll()
end

return QaLabels
