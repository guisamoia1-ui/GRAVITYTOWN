--!strict
-- HookSight: the small brass mark on the edge that a press of the hook would take. It asks the same function as the server
-- (HookWorld.find), so the mark never promises an edge that would be refused; where there is none, nothing is shown.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab.GravityConfig)
local GravityState = require(GravityLab.GravityState)
local HookRules = require(GravityLab.HookRules)
local HookWorld = require(GravityLab.Simulation.HookWorld)
local LocalField = require(GravityLab.LocalField)
local PlayerInput = require(GravityLab.Simulation.PlayerInput)
local WorldRegistry = require(GravityLab.WorldRegistry)
local BrassKit = require(script.Parent.BrassKit)
local DisplayClock = require(script.Parent.DisplayClock)
local LocalAvatar = require(script.Parent.LocalAvatar)

local INTERVAL = 0.05
local SIDE = 30 -- pixels
local FOLLOW = 22 -- how quickly the mark slides along an edge
-- An edge is often above the picture when one stands under it: the mark then waits at the rim, clear of the HUD.
local RIM, TOP, BOTTOM = 26, 0.31, 0.2

local HookSight = {}

local target: HookRules.Target? = nil
local near = false

-- The edge a press would take now, or nil.
function HookSight.getTarget(): HookRules.Target?
	return target
end

-- Whether the hook is in use where the avatar is.
function HookSight.isNear(): boolean
	return near
end

local function look()
	local config = GravityConfig.hook()
	local root, state = LocalAvatar.getRoot(), LocalAvatar.getState()
	local clock = GravityState.resolve(DisplayClock.now())
	near, target = false, nil
	local player = Players.LocalPlayer
	if config == nil or root == nil or state == nil or clock == nil or not PlayerInput.isAllowed(player, PlayerInput.HOOK_ACTION) then
		return
	end
	local field = LocalField.of(player, DisplayClock.now())
	if field and field.kind == "VECTOR" then
		return -- a chamber of many pulls is flown, not climbed
	end
	near = #WorldRegistry.getHooksNear(root.Position) > 0 or #WorldRegistry.getRingsNear(root.Position) > 0
	if not near or state.State == "RIDING" or state.State == "RECOVERING" or state.State == "HOOKED" or state.State == "ANCHORED" then
		return
	end
	local pulledUp = if field then field.pull.Y > 0 else clock.phase == "UP" and not WorldRegistry.isStable(root.Position)
	if state.State == "LEDGE" and not pulledUp then
		return
	end
	local side = player:GetAttribute("Side")
	target = HookWorld.find(root.Position, player:GetCameraState().CFrame, pulledUp, if type(side) == "string" then side else nil, config)
end

function HookSight.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "HookSight"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = -1 -- under the HUD
	gui.ResetOnSpawn = false
	gui.Enabled = false
	local face = Instance.new("Frame")
	face.Name = "Mark"
	face.Size = UDim2.fromOffset(SIDE, SIDE)
	face.AnchorPoint = Vector2.new(0.5, 0.5)
	face.BackgroundTransparency = 1
	face.Parent = gui
	BrassKit.skin(face, function(layer, size, theme)
		-- Two brackets around a point, open at the sides: light enough to see the wall through it.
		local middle = size.X / 2
		for _, from in { -62, 118 } do
			BrassKit.line(layer, BrassKit.arcPoints(middle, middle, middle - 3, from, from + 124), 5, theme.line)
			BrassKit.line(layer, BrassKit.arcPoints(middle, middle, middle - 3, from + 2, from + 122), 2.6, theme.gold, 2)
		end
		BrassKit.disc(layer, middle, middle, 4.5, theme.line, 2)
		BrassKit.disc(layer, middle, middle, 2.8, theme.cream, 3)
	end)
	-- The edge itself is higher than the picture shows.
	local higher = Instance.new("Frame")
	higher.Name = "Higher"
	higher.Size = UDim2.fromOffset(20, 11)
	higher.AnchorPoint = Vector2.new(0.5, 1)
	higher.Position = UDim2.new(0.5, 0, 0, -4)
	higher.BackgroundTransparency = 1
	higher.Visible = false
	higher.Parent = face
	BrassKit.skin(higher, function(layer, size, theme)
		local points = { Vector2.new(3, size.Y - 3), Vector2.new(size.X / 2, 3), Vector2.new(size.X - 3, size.Y - 3) }
		BrassKit.line(layer, points, 5, theme.line)
		BrassKit.line(layer, points, 2.6, theme.gold, 2)
	end)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local elapsed, shown, spot = 0, false, Vector3.zero
	RunService.PreRender:Connect(function(deltaTime)
		elapsed += deltaTime
		if elapsed >= INTERVAL then
			elapsed = 0
			look()
		end
		local now, camera = target, workspace.CurrentCamera
		gui.Enabled = now ~= nil and camera ~= nil
		if now and camera then
			local offset = now.edge - spot
			local share = if shown and offset.Magnitude < 14 then 1 - math.exp(-FOLLOW * deltaTime) else 1
			spot += offset * share
			local at, size = camera:WorldToViewportPoint(spot), camera.ViewportSize
			local inside = Vector2.new(math.clamp(at.X, RIM, size.X - RIM), math.clamp(at.Y, size.Y * TOP, size.Y * (1 - BOTTOM)))
			face.Position = UDim2.fromOffset(inside.X, inside.Y)
			face.Visible = at.Z > 0
			higher.Visible = at.Y < inside.Y
		end
		shown = now ~= nil
	end)
end

return HookSight
