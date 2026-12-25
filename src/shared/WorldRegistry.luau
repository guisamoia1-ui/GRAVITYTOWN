--!strict
-- WorldRegistry: the tagged, fixed parts of the lab (anchors, stable zones, checkpoints) and loose bodies.
-- Gameplay finds them by tag and by the "Id" attribute, never by the name of a decorative object.

local CollectionService = game:GetService("CollectionService")

local AnchorRules = require(script.Parent.AnchorRules)
local GravityConfig = require(script.Parent.GravityConfig)
local ZoneRules = require(script.Parent.ZoneRules)

export type Checkpoint = {
	id: string,
	part: BasePart,
	zone: ZoneRules.Zone,
	isDefault: boolean,
}

local WorldRegistry = {}

local anchors: { AnchorRules.Candidate } = {}
local anchorsById: { [string]: AnchorRules.Candidate } = {}
local zones: { ZoneRules.Zone } = {}
local checkpoints: { Checkpoint } = {}
local bodies: { BasePart } = {}
local started = false

local function idOf(part: Instance): string
	local id = part:GetAttribute("Id")
	return if type(id) == "string" and id ~= "" then id else part.Name
end

local function rebuildAnchors()
	table.clear(anchors)
	table.clear(anchorsById)
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.Anchor) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			local candidate = { id = idOf(part), position = part.Position, part = part }
			if anchorsById[candidate.id] then
				warn(`[GravityLab] duplicate anchor id "{candidate.id}" ignored`)
				continue
			end
			table.insert(anchors, candidate)
			anchorsById[candidate.id] = candidate
		end
	end
	-- Replication order differs between machines. Sorting makes ties resolve the same way everywhere.
	table.sort(anchors, function(a, b)
		return a.id < b.id
	end)
end

local function rebuildZones()
	table.clear(zones)
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.StableZone) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(zones, { cframe = part.CFrame, size = part.Size })
		end
	end
end

local function rebuildCheckpoints()
	table.clear(checkpoints)
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.Checkpoint) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(checkpoints, {
				id = idOf(part),
				part = part,
				-- Standing anywhere over the pad, up to 10 studs above it, activates the checkpoint.
				zone = {
					cframe = part.CFrame * CFrame.new(0, 5, 0),
					size = Vector3.new(part.Size.X, part.Size.Y + 10, part.Size.Z),
				},
				isDefault = part:GetAttribute("Default") == true,
			})
		end
	end
	table.sort(checkpoints, function(a, b)
		return a.id < b.id
	end)
end

local function rebuildBodies()
	table.clear(bodies)
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.Body) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(bodies, part)
		end
	end
end

local function track(tag: string, rebuild: () -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(rebuild)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(rebuild)
	rebuild()
end

function WorldRegistry.start()
	if started then
		return
	end
	started = true
	track(GravityConfig.Tags.Anchor, rebuildAnchors)
	track(GravityConfig.Tags.StableZone, rebuildZones)
	track(GravityConfig.Tags.Checkpoint, rebuildCheckpoints)
	track(GravityConfig.Tags.Body, rebuildBodies)
end

function WorldRegistry.getAnchors(): { AnchorRules.Candidate }
	return anchors
end

function WorldRegistry.getAnchor(id: string): AnchorRules.Candidate?
	return anchorsById[id]
end

function WorldRegistry.getStableZones(): { ZoneRules.Zone }
	return zones
end

function WorldRegistry.getCheckpoints(): { Checkpoint }
	return checkpoints
end

function WorldRegistry.getBodies(): { BasePart }
	return bodies
end

-- The checkpoint with this id, else the default one, else any.
function WorldRegistry.resolveCheckpoint(id: string): Checkpoint?
	local fallback: Checkpoint? = checkpoints[1]
	for _, checkpoint in checkpoints do
		if checkpoint.id == id then
			return checkpoint
		elseif checkpoint.isDefault then
			fallback = checkpoint
		end
	end
	return fallback
end

return WorldRegistry
