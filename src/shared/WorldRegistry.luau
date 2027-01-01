--!strict
-- WorldRegistry: the tagged, fixed parts of the lab (anchors, stable zones, checkpoints) and loose bodies.
-- Gameplay finds them by tag and by the "Id" attribute, never by the name of a decorative object.
--
-- A whole city has hundreds of them, so the simulation asks for those near a point (SpatialGrid). A list is only marked
-- when the world changes and rebuilt when somebody asks for it: a joining client receives the world piece by piece.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local AnchorRules = require(script.Parent.AnchorRules)
local GearStats = require(script.Parent.GearStats)
local GravityConfig = require(script.Parent.GravityConfig)
local HookRules = require(script.Parent.HookRules)
local SkyLine = require(script.Parent.SkyLine)
local SpatialGrid = require(script.Parent.SpatialGrid)
local VaultRules = require(script.Parent.VaultRules)
local ZoneRules = require(script.Parent.ZoneRules)

export type Checkpoint = {
	id: string,
	part: BasePart,
	zone: ZoneRules.Zone,
	isDefault: boolean,
}

local WorldRegistry = {}

local IS_SERVER = RunService:IsServer()
local anchors: { AnchorRules.Candidate } = {}
local anchorsById: { [string]: AnchorRules.Candidate } = {}
local zones: { ZoneRules.Zone } = {}
local checkpoints: { Checkpoint } = {}
local bodies: { BasePart } = {}
local started = false
local dirty: { [string]: () -> () } = {} -- lists to rebuild before the next question, by tag

local anchorGrid: SpatialGrid.Grid<AnchorRules.Candidate> = {}
local zoneGrid: SpatialGrid.Grid<ZoneRules.Zone> = {}
local checkpointGrid: SpatialGrid.Grid<Checkpoint> = {}
local vaultGrid: SpatialGrid.Grid<VaultRules.Rail> = {}
local hookGrid: SpatialGrid.Grid<HookRules.Beam> = {}
-- `side`: only players of this side may be in it (their attribute Side); nil is everybody.
export type Limit = { cframe: CFrame, size: Vector3, side: string? }
local limits: { Limit }? = nil
local limitGrid: SpatialGrid.Grid<Limit> = {}
local homes: { [string]: string } = {} -- side -> the checkpoint where it starts
local net: SkyLine.Net? = nil -- the cables between the terraces
local ringGrid: SpatialGrid.Grid<SkyLine.Ring> = {}

local ANCHOR_REACH = Vector3.one * GearStats.Limits.AnchorRange.max -- the longest line there is; each avatar has its own range
local VAULT_REACH = Vector3.one * 6 -- studs around a rail in which a run may already begin to go over it
local HOOK_REACH = Vector3.one * (GravityConfig.Hook.Range + 2)
local HOOK_PAUSE = 0.25 -- seconds between two new lists of edges on a client while a street arrives (streaming)

local function extentOf(zone: any): (Vector3, Vector3)
	return zone.cframe.Position, SpatialGrid.halfOf(zone.cframe, zone.size)
end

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
	anchorGrid = SpatialGrid.build(anchors, function(anchor)
		return anchor.position, ANCHOR_REACH
	end)
end

local function rebuildZones()
	table.clear(zones)
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.StableZone) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			table.insert(zones, { cframe = part.CFrame, size = part.Size })
		end
	end
	zoneGrid = SpatialGrid.build(zones, extentOf)
end

local function rebuildCheckpoints()
	table.clear(checkpoints)
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.Checkpoint) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			-- `Reach`: studs around the pad that count as well; whoever passes through a place has been there.
			local wide = part:GetAttribute("Reach")
			local reach = if type(wide) == "number" then math.clamp(wide, 0, 60) else 0
			table.insert(checkpoints, {
				id = idOf(part),
				part = part,
				-- Standing anywhere over the pad, up to 10 studs above it, activates the checkpoint.
				zone = {
					cframe = part.CFrame * CFrame.new(0, 5 + reach / 5, 0),
					size = Vector3.new(part.Size.X + reach * 2, part.Size.Y + 10 + reach / 2.5, part.Size.Z + reach * 2),
				},
				isDefault = part:GetAttribute("Default") == true,
			})
		end
	end
	table.sort(checkpoints, function(a, b)
		return a.id < b.id
	end)
	checkpointGrid = SpatialGrid.build(checkpoints, function(checkpoint)
		return extentOf(checkpoint.zone)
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

local function rebuildVaults()
	local rails: { VaultRules.Rail } = {}
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.Vault) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			local rail = VaultRules.read(part.CFrame, part.Size, part, GravityConfig.Vault)
			if rail then
				table.insert(rails, rail)
			else
				warn(`[GravityLab] {part:GetFullName()} is no rail to vault: too thick, too short or tilted`)
			end
		end
	end
	table.sort(rails, function(a, b) -- the same order on every machine
		return if a.centre.X == b.centre.X then a.centre.Z < b.centre.Z else a.centre.X < b.centre.X
	end)
	vaultGrid = SpatialGrid.build(rails, function(rail)
		local half = (rail.along * rail.long + rail.across * rail.thick) / 2
		return rail.centre, half:Abs() + VAULT_REACH
	end)
end

-- Every ward has them: some two thousand. What has been read once is kept, for they never move.
local readBeams: { [BasePart]: { cframe: CFrame, size: Vector3, beam: HookRules.Beam? } } = setmetatable({}, { __mode = "k" }) :: any
local hooksAt = -math.huge
local function rebuildHooks()
	local beams: { HookRules.Beam } = {}
	for _, part in CollectionService:GetTagged(GravityConfig.Tags.Hook) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			local known = readBeams[part]
			if known == nil or known.cframe ~= part.CFrame or known.size ~= part.Size then
				known = { cframe = part.CFrame, size = part.Size, beam = HookRules.read(part.CFrame, part.Size, part) }
				readBeams[part] = known
				if known.beam == nil then
					warn(`[GravityLab] {part:GetFullName()} is nothing to hook: tilted, or too narrow to stand on`)
				end
			end
			if known.beam then
				table.insert(beams, known.beam)
			end
		end
	end
	hooksAt = os.clock()
	hookGrid = SpatialGrid.build(beams, function(beam)
		return beam.centre, beam.half + HOOK_REACH
	end)
end

local function track(tag: string, rebuild: () -> ())
	local function mark()
		dirty[tag] = rebuild
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(mark)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(mark)
	rebuild()
end

local function refresh(tag: string)
	local rebuild = dirty[tag]
	if rebuild then
		dirty[tag] = nil
		rebuild()
	end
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
	track(GravityConfig.Tags.Vault, rebuildVaults)
	track(GravityConfig.Tags.Hook, rebuildHooks)
end

function WorldRegistry.getAnchors(): { AnchorRules.Candidate }
	refresh(GravityConfig.Tags.Anchor)
	return anchors
end

-- Those that may be in reach from `point`.
function WorldRegistry.getAnchorsNear(point: Vector3): { AnchorRules.Candidate }
	refresh(GravityConfig.Tags.Anchor)
	return SpatialGrid.at(anchorGrid, point)
end

function WorldRegistry.getAnchor(id: string): AnchorRules.Candidate?
	refresh(GravityConfig.Tags.Anchor)
	return anchorsById[id]
end

function WorldRegistry.getStableZones(): { ZoneRules.Zone }
	refresh(GravityConfig.Tags.StableZone)
	return zones
end

-- Is gravity always DOWN here?
function WorldRegistry.isStable(point: Vector3): boolean
	refresh(GravityConfig.Tags.StableZone)
	return ZoneRules.containsAny(SpatialGrid.at(zoneGrid, point), point)
end

-- Where a player may be: any of these volumes. nil is the single box of GravityConfig. A city gives one or more per ward
-- and per crossing, so leaving one ward for the next is not leaving the world, and falling beside a bridge is.
-- Server and client must be given the same volumes before anybody plays.
function WorldRegistry.setLimits(volumes: { Limit }?, homeOfSide: { [string]: string }?)
	limits = volumes
	homes = homeOfSide or {}
	limitGrid = SpatialGrid.build(volumes or {}, extentOf)
end

-- For a player of this side, or without one: somebody who has none yet may be anywhere.
function WorldRegistry.isOutside(point: Vector3, side: string?): boolean
	if limits == nil then
		return ZoneRules.outOfBounds(point, GravityConfig.Bounds) ~= nil
	end
	if point ~= point then
		return true
	end
	for _, limit in SpatialGrid.at(limitGrid, point) do
		if (limit.side == nil or side == nil or limit.side == side) and ZoneRules.contains(limit :: any, point) then
			return false
		end
	end
	return true
end

function WorldRegistry.getCheckpoints(): { Checkpoint }
	refresh(GravityConfig.Tags.Checkpoint)
	return checkpoints
end

function WorldRegistry.getCheckpointsNear(point: Vector3): { Checkpoint }
	refresh(GravityConfig.Tags.Checkpoint)
	return SpatialGrid.at(checkpointGrid, point)
end

function WorldRegistry.getVaultsNear(point: Vector3): { VaultRules.Rail }
	refresh(GravityConfig.Tags.Vault)
	return SpatialGrid.at(vaultGrid, point)
end

-- What a hook might reach from here; none at all is a place where it is not in use yet.
function WorldRegistry.getHooksNear(point: Vector3): { HookRules.Beam }
	if IS_SERVER or os.clock() - hooksAt > HOOK_PAUSE then
		refresh(GravityConfig.Tags.Hook)
	end
	return SpatialGrid.at(hookGrid, point)
end

-- The SkyLines of this city (SkyLines.luau of the build). Both sides must be given the same ones before anybody plays.
function WorldRegistry.setLines(data: any)
	net = if data then SkyLine.new(data, GravityConfig.Line) else nil
	ringGrid = SpatialGrid.build(if net then net.rings else {}, function(ring)
		return ring.hold, HOOK_REACH
	end)
end

function WorldRegistry.getLines(): SkyLine.Net?
	return net
end

-- The marked rings that a hook might reach from here.
function WorldRegistry.getRingsNear(point: Vector3): { SkyLine.Ring }
	return SpatialGrid.at(ringGrid, point)
end

-- Only the server writes what is closed (LineWatch): ids between commas on ReplicatedStorage.GravityLab.
function WorldRegistry.isLineClosed(id: string): boolean
	local closed = script.Parent:GetAttribute("ClosedLines")
	return type(closed) == "string" and closed ~= "" and string.find(`,{closed},`, `,{id},`, 1, true) ~= nil
end

function WorldRegistry.getBodies(): { BasePart }
	refresh(GravityConfig.Tags.Body)
	return bodies
end

-- The checkpoint with this id, unless it lies where this side may not be; else where the side starts, else the default one,
-- else any.
function WorldRegistry.resolveCheckpoint(id: string, side: string?): Checkpoint?
	refresh(GravityConfig.Tags.Checkpoint)
	local home = if side then homes[side] else nil
	local fallback: Checkpoint?, own: Checkpoint? = checkpoints[1], nil
	for _, checkpoint in checkpoints do
		if checkpoint.id == id and (side == nil or id == home or not WorldRegistry.isOutside(checkpoint.zone.cframe.Position, side)) then
			return checkpoint
		elseif checkpoint.id == home then
			own = checkpoint
		elseif checkpoint.isDefault then
			fallback = checkpoint
		end
	end
	return own or fallback
end

return WorldRegistry
