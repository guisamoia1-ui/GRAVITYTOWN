--!strict
-- SessionModules: the rings, arrows and plates that stand in the chamber of the Institute while this player trains there
-- (SessionPlan). The chamber itself never changes: the pieces of a session rise out of the void one after the other and sink
-- away again, for this player alone. They are pictures without shadow, never solid, and kept for the next time as long as
-- one is near; whoever is far away keeps none.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityTown = ReplicatedStorage:WaitForChild("GravityTown")
local SessionPlan = require(GravityTown:WaitForChild("SessionPlan"))
local TrainingRules = require(GravityTown:WaitForChild("TrainingRules"))
local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))
local ArtRig = require(script.Parent.ArtRig)
local Courier = require(script.Parent.Courier)

local TEAL = Color3.fromRGB(95, 230, 212)
local FORGET_STUDS = 420 -- from the chamber: nothing is kept
local SINK_SECONDS = 0.4
local FAINT = 0.35 -- how much one looks through the pieces that are not next while a run goes
local LAMPS = 2 -- lights at once, without shadow
local NEAR, CLEAR = 6, 11 -- studs from the camera: an arrow is not drawn, and is drawn whole. On a ceiling the camera hangs among them

type Piece = { module: SessionPlan.Module, rig: ArtRig.Rig, bornAt: number, goneAt: number?, see: number }

local SessionModules = {}

local shelf: Folder
local pieces: { Piece } = {}
local spare: { [string]: { ArtRig.Rig } } = {}
local lamps: { PointLight } = {}
local mode: string? = nil
local AWAY = CFrame.new(0, -4000, 0)

local function take(asset: string): ArtRig.Rig
	local list = spare[asset]
	local rig = if list then table.remove(list) else nil
	return rig or ArtRig.new(asset, shelf)
end

local function keep(asset: string, rig: ArtRig.Rig)
	ArtRig.place(rig, AWAY)
	ArtRig.fade(rig, 1)
	spare[asset] = spare[asset] or {}
	table.insert(spare[asset], rig)
end

local function forget()
	for _, list in spare do
		for _, rig in list do
			ArtRig.drop(rig)
		end
	end
	table.clear(spare)
end

-- What stands there now, for the tests: how many pieces of which session, and how many are kept.
function SessionModules.census(): (string?, number, number)
	local kept = 0
	for _, list in spare do
		kept += #list
	end
	return mode, #pieces, kept
end

local function change(wanted: string?, now: number)
	for _, piece in pieces do
		piece.goneAt = piece.goneAt or now
	end
	mode = wanted
	for _, module in SessionPlan.modules(wanted) do
		table.insert(pieces, { module = module, rig = take(module.asset), bornAt = now + (module.order - 1) * SessionPlan.STAGGER, goneAt = nil, see = 1 })
	end
end

-- Is this the piece somebody flies to now? Without a run everything is shown alike.
local function isNext(module: SessionPlan.Module, run: any): boolean
	if run == nil then
		return true
	elseif run.trial == "VECTORS" then
		return module.order == run.mark or module.order == run.mark + 1
	end
	return module.order >= run.mark
end

local function draw(now: number, run: any)
	local still = GuiService.ReducedMotionEnabled
	local eye = workspace.CurrentCamera.CFrame.Position
	local lit = 0
	for index = #pieces, 1, -1 do
		local piece = pieces[index]
		local module = piece.module
		local age = math.clamp((now - piece.bornAt) / SessionPlan.RISE, 0, 1)
		local gone = if piece.goneAt then math.clamp((now - piece.goneAt) / SINK_SECONDS, 0, 1) else 0
		if gone >= 1 then
			table.remove(pieces, index)
			keep(module.asset, piece.rig)
			continue
		end
		local ease = 1 - (1 - age) ^ 3
		local wanted = if isNext(module, run) then 0 else FAINT
		local see = math.max(1 - ease * (1 - wanted), gone)
		if module.asset == "SessionArrow" then
			see = math.max(see, math.clamp((CLEAR - (module.at.Position - eye).Magnitude) / (CLEAR - NEAR), 0, 1))
		end
		piece.see = see
		local lower = if still then 0 else (1 - ease) * SessionPlan.DEPTH + gone * 4
		local flat = module.asset ~= "InstituteRing"
		local beat = if still or not flat or run then 1 else 1 + 0.05 * math.sin(now * 3.4 - module.order * 0.9)
		ArtRig.glow(piece.rig, TEAL)
		ArtRig.fade(piece.rig, see)
		ArtRig.place(piece.rig, module.at - Vector3.new(0, lower, 0), module.scale * beat * (if still then 1 else 0.7 + 0.3 * ease))
		if piece.goneAt == nil and lit < LAMPS and module.asset ~= "SessionArrow" and (run == nil or module.order == run.mark) then
			lit += 1
			local holder = lamps[lit].Parent :: BasePart
			holder.Position = module.at.Position
			lamps[lit].Brightness = 1.4 * (1 - see)
			lamps[lit].Enabled = true
		end
	end
	for index = lit + 1, #lamps do
		lamps[index].Enabled = false
	end
end

function SessionModules.start()
	shelf = Instance.new("Folder")
	shelf.Name = "SessionModules"
	shelf.Parent = workspace
	for index = 1, LAMPS do
		local holder = Instance.new("Part")
		holder.Name = `Lamp{index}`
		holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow = true, false, false, false, false
		holder.Transparency, holder.Size = 1, Vector3.one
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Shadows, lamp.Enabled = TEAL, 26, false, false
		lamp.Parent = holder
		holder.Parent = shelf
		lamps[index] = lamp
	end
	RunService.PreRender:Connect(function()
		local snapshot, root = Courier.getSnapshot() :: any, LocalAvatar.getRoot()
		local far = if root then (root.Position - TrainingRules.Chamber.centre).Magnitude else math.huge
		local field = if snapshot then snapshot.field else nil
		local wanted = if field and field.session and far < FORGET_STUDS then field.session.mode else nil
		local now = os.clock()
		if wanted ~= mode then
			change(wanted, now)
		end
		if #pieces > 0 then
			draw(now, if field then field.training else nil)
		elseif far > FORGET_STUDS and next(spare) ~= nil then
			forget()
		end
	end)
end

return SessionModules
