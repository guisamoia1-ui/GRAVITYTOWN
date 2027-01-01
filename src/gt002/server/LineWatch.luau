--!strict
-- LineWatch: closes a SkyLine while something stands in its way. The server sends a body's box along every line once in a
-- round; if the same line is blocked twice running it writes the line's name on GravityLab (ClosedLines), which the
-- simulation, the prediction and the signs read (WorldRegistry.isLineClosed), and takes it off again when the way is free.
-- Avatars do not count: they pass through one another, and nobody can close a line by standing in it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GravityLab = ReplicatedStorage:WaitForChild("GravityLab")
local GravityConfig = require(GravityLab.GravityConfig)
local HookWorld = require(GravityLab.Simulation.HookWorld)
local SkyLine = require(GravityLab.SkyLine)
local WorldRegistry = require(GravityLab.WorldRegistry)

local ROUND_SECONDS = 6 -- all the lines once, one at a time: more lines must not make a blocked one wait longer
local STRIDE = 12 -- studs of a line in one cast
local BODY = Vector3.new(2, 4.6, 2)
local ENDS = 4 -- studs at a dock that are not asked for: its tower stands there

local LineWatch = {}

-- The first thing that is in the way of a body on this line, or nil.
function LineWatch.look(line: SkyLine.Line): Instance?
	local config = GravityConfig.Line
	local params = HookWorld.withoutAvatars()
	local hang = Vector3.new(0, config.Hang, 0)
	local s = ENDS
	while s < line.length - ENDS do
		local to = math.min(s + STRIDE, line.length - ENDS)
		local a, b = SkyLine.sample(line, s) - hang, SkyLine.sample(line, to) - hang
		local hit = workspace:Blockcast(CFrame.lookAt(a, a + (b - a) * Vector3.new(1, 0, 1)), BODY, b - a, params)
		if hit then
			return hit.Instance
		end
		s = to
	end
	return nil
end

function LineWatch.start()
	local net = WorldRegistry.getLines()
	if net == nil or #net.lines == 0 then
		return
	end
	local blocked: { [string]: number } = {}
	task.spawn(function()
		while true do
			for _, line in net.lines do
				task.wait(ROUND_SECONDS / #net.lines)
				blocked[line.id] = if LineWatch.look(line) then (blocked[line.id] or 0) + 1 else 0
				local closed = {}
				for _, each in net.lines do
					if (blocked[each.id] or 0) >= 2 then
						table.insert(closed, each.id)
					end
				end
				local text = table.concat(closed, ",")
				if (GravityLab:GetAttribute("ClosedLines") or "") ~= text then
					GravityLab:SetAttribute("ClosedLines", text)
				end
			end
		end
	end)
end

return LineWatch
