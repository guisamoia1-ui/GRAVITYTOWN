--!strict
-- ForkSign: what a rider of a SkyLine is asked. On the platform of a dock it says where the line goes; on the way to a fork it
-- shows the ways that are open, from left to right as they lie ahead, and marks the one that is set. It asks the same
-- functions as the simulation (SkyLine.fork), so it never promises a way that will not be taken. There is nothing to press
-- on it: the stick or the keys of a run to one side set the fork.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab:WaitForChild("GravityConfig"))
local PlayerTraversal = require(GravityLab:WaitForChild("Simulation"):WaitForChild("PlayerTraversal"))
local SkyLine = require(GravityLab:WaitForChild("SkyLine"))
local WorldRegistry = require(GravityLab:WaitForChild("WorldRegistry"))
local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))
local LabClient = script.Parent.Parent:WaitForChild("GravityLabClient")
local BrassKit = require(LabClient:WaitForChild("BrassKit"))
local LocalAvatar = require(LabClient:WaitForChild("LocalAvatar"))
local ScreenFit = require(LabClient:WaitForChild("ScreenFit"))

local MOST = 3 -- ways at one fork
local PLATE = Vector2.new(168, 50)
local SMALL = Vector2.new(128, 42)
local GAP = 8
local BUTTONS = 308 -- what the touch buttons take of the right side of a phone that lies
local LOW = 10
local STRAIGHT = math.rad(25)

type Card = { frame: Frame, name: TextLabel, way: string, chosen: boolean, again: () -> () }

local ForkSign = {}

-- The end of a way: the dock behind it, or the next fork.
function ForkSign.nameOf(node: SkyLine.Node): string
	return UptownStrings.get(`sky.{node.id}`)
end

-- Which arrow a way gets.
function ForkSign.arrowOf(angle: number): string
	return if angle < -STRAIGHT then "LEFT" elseif angle > STRAIGHT then "RIGHT" else "UP"
end

function ForkSign.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "ForkSign"
	gui.ResetOnSpawn = false
	gui.Enabled = false
	local row = Instance.new("Frame")
	row.Name = "Ways"
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.BackgroundTransparency = 1
	row.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, GAP)
	list.Parent = row
	local cards: { Card } = {}
	for index = 1, MOST do
		local frame = Instance.new("Frame")
		frame.Name = `Way{index}`
		frame.LayoutOrder = index
		frame.BackgroundTransparency = 1
		frame.Visible = false
		frame.Parent = row
		local name = BrassKit.text(frame, "Name", 15, Color3.new(1, 1, 1))
		name.Position, name.Size = UDim2.new(0, 38, 0, 0), UDim2.new(1, -46, 1, 0)
		name.TextXAlignment, name.TextWrapped, name.ZIndex = Enum.TextXAlignment.Left, true, 6
		local card = { frame = frame, name = name, way = "UP", chosen = false } :: any
		card.again = BrassKit.skin(frame, function(layer, size, theme)
			BrassKit.plate(layer, 2, 2, size.X - 4, size.Y - 4, if card.chosen then theme.wine else theme.line, theme, { plain = not card.chosen })
			BrassKit.triangle(layer, 22, size.Y / 2, 16, card.way, if card.chosen then theme.gold else theme.metal, 4)
			name.TextColor3 = if card.chosen then theme.gold else theme.cream
		end)
		cards[index] = card
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local function fit()
		local compact = ScreenFit.isCompact(gui.AbsoluteSize)
		local size = if compact then SMALL else PLATE
		for _, card in cards do
			card.frame.Size = UDim2.fromOffset(size.X, size.Y)
			card.name.TextSize = if compact then 12 else 15
		end
		-- On a phone the mission, the clock and the map fill the top. One that lies shows the ways low, between the thumbs; one
		-- that stands shows them over the middle.
		local lies = compact and gui.AbsoluteSize.X > gui.AbsoluteSize.Y
		row.AnchorPoint = if lies then Vector2.new(1, 1) else Vector2.new(0.5, 0)
		row.Position = if lies then UDim2.new(1, -BUTTONS, 1, -LOW) else UDim2.fromScale(0.5, if compact then 0.33 else 0.24)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	local function tell(index: number, text: string, way: string, chosen: boolean)
		local card = cards[index]
		if card.way ~= way or card.chosen ~= chosen then
			card.way, card.chosen = way, chosen
			card.again()
		end
		card.name.Text = text
		card.frame.Visible = true
	end
	RunService.PreRender:Connect(function()
		local config, net = GravityConfig.line(), WorldRegistry.getLines()
		local root, state = LocalAvatar.getRoot(), LocalAvatar.getState()
		local count = 0
		if config and net and root and state then
			if state.State == "GLIDING" then
				local ride = PlayerTraversal.rideOf(state)
				local exits, set = nil :: { SkyLine.Exit }?, nil :: SkyLine.Exit?
				if ride then
					exits, set = SkyLine.fork(ride, WorldRegistry.isLineClosed, config)
				end
				if exits and #exits > 1 then
					for index, exit in exits do
						if index <= MOST then
							tell(index, ForkSign.nameOf(exit.node), ForkSign.arrowOf(exit.angle), exit == set)
							count = index
						end
					end
				end
			elseif state.State == "GROUNDED" then
				local look = PlayerTraversal.sight(Players.LocalPlayer, root)
				local dock = PlayerTraversal.findDock(root.Position, look)
				if dock then
					local taken, ways = SkyLine.lineOf(dock, look), {}
					local flat = (look * Vector3.new(1, 0, 1)).Unit
					for _, line in dock.lines do
						local angle = SkyLine.turn(flat, SkyLine.outwards(line, dock))
						for _, other in SkyLine.reaches(line, dock) do
							table.insert(ways, { to = other, angle = angle, taken = line == taken and #dock.lines > 1 })
						end
					end
					if #dock.lines > 1 then -- from the left hand to the right, as they hang there
						table.sort(ways, function(a, b)
							return a.angle < b.angle
						end)
					end
					for _, way in ways do
						if count < MOST then
							count += 1
							tell(count, ForkSign.nameOf(way.to), if #dock.lines > 1 then ForkSign.arrowOf(way.angle) else "RIGHT", way.taken)
						end
					end
				end
			end
		end
		for index = count + 1, MOST do
			cards[index].frame.Visible = false
		end
		gui.Enabled = count > 0
	end)
end

return ForkSign
