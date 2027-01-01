--!strict
-- Lab, client: keeps the creatures of the nearest region, draws them from the server clock, runs effects and the panel.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("CreatureForge")
local Sites = require(Shared:WaitForChild("Sites"))
local Modules = script.Parent:WaitForChild("Modules")
local Director = require(Modules:WaitForChild("Director"))
local Effects = require(Modules:WaitForChild("Effects"))
local Lift = require(Modules:WaitForChild("Lift"))
local Mood = require(Modules:WaitForChild("Mood"))
local Panel = require(Modules:WaitForChild("Panel"))
local Puppet = require(Modules:WaitForChild("Puppet"))

local remote = ReplicatedStorage:WaitForChild("CreatureForgeLabRequest") :: RemoteEvent
local boards = workspace:WaitForChild("CF_Sites")

type One = { site: Sites.Site, board: Instance, puppet: any, effects: any, lift: any, distance: number }
local all: { One } = {}
for _, site in Sites.list do
	local board = boards:FindFirstChild(site.id) or (ReplicatedStorage.CreatureForgeData:FindFirstChild(site.creature) and boards:WaitForChild(site.id, 20))
	if board then
		table.insert(all, { site = site, board = board, puppet = nil, effects = nil, lift = nil, distance = math.huge })
	end
end

local nearest: One? = nil
local function aim()
	if nearest then
		remote:FireServer("Attack", nearest.site.id, workspace.CurrentCamera.CFrame.LookVector)
	end
end
local panel
panel = Panel.new(function(action: string, id: any?, extra: any?)
	if action == "Next" then
		local at = 0
		for i, one in all do
			if one == nearest then
				at = i
			end
		end
		remote:FireServer("Visit", all[at % #all + 1].site.id, "Far")
	elseif action == "Aim" then
		-- the button aims at the middle of the creature; the key F aims where the camera looks
		local character = Players.LocalPlayer.Character
		local head = character and character:FindFirstChild("Head") :: BasePart?
		if nearest and head then
			local middle = nearest.puppet and nearest.puppet:socket("CoreExpose") or CFrame.new(nearest.site.at)
			remote:FireServer("Attack", nearest.site.id, (middle.Position - head.Position).Unit)
		end
	else
		remote:FireServer(action, id, extra)
	end
end)
remote.OnClientEvent:Connect(function(what: string, id: string, ok: boolean, why: any, slot: number?)
	if what == "Attack" then
		panel.answer(ok, why)
	elseif what == "Lift" then
		for _, one in all do
			if one.site.id == id then
				Lift.carry(one.site, why, slot or 0)
			end
		end
	end
end)
UserInputService.InputBegan:Connect(function(input, handled)
	if handled then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		aim()
	elseif input.KeyCode == Enum.KeyCode.H then
		panel.gui.Enabled = not panel.gui.Enabled
	end
end)

Director.watch(all, remote, panel.gui)

local calmChoice = false -- reduced effects, a choice of this player; FAST brings it for everybody
local function eye(): Vector3
	return workspace.CurrentCamera.CFrame.Position
end

RunService.PreRender:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	local here = if root then root.Position else eye()
	local watch = eye()
	local best, shake = math.huge, 0
	nearest = nil
	for _, one in all do
		local d = ((here - one.site.at) * Vector3.new(1, 0, 1)).Magnitude
		one.distance = d
		local near = d / (if one.site.boss then 1 else 0.55)
		if near < best then
			best, nearest = near, one
		end
		local load = if one.site.boss then 620 else 230
		if d < load and not one.puppet then
			one.puppet = Puppet.new(one.site, one.board)
			one.effects = Effects.new(one.puppet)
			one.lift = Lift.new(one.site, one.puppet)
		elseif d > load * 1.25 and one.puppet then
			one.effects:destroy()
			if one.lift then
				one.lift:destroy()
				one.lift = nil
			end
			one.puppet:destroy()
			one.puppet, one.effects = nil, nil
		end
	end
	for _, one in all do
		local puppet = one.puppet
		if puppet then
			puppet:update(now, dt)
			if one.lift then
				one.lift:update()
			end
			puppet:detail((watch - puppet.root.Position).Magnitude)
			local calm = calmChoice or one.board:GetAttribute("Fast") == true
			shake = math.max(shake, one.effects:update(calm, one.distance))
		end
	end
	Effects.shiver(shake)
	local one = nearest
	if one then
		Mood.set(one.site.mood)
		panel.update(one.site, one.board, one.puppet, one.distance)
	end
end)
Players.LocalPlayer:GetAttributeChangedSignal("CF_Reduced"):Connect(function()
	calmChoice = Players.LocalPlayer:GetAttribute("CF_Reduced") == true
end)
