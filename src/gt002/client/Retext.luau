--!strict
-- Retext: when the language is changed in the menu, the words that were written only once are written again: on the displays
-- and on the signs over people and things. What is written again all the time (the clock, the card of the objective, a list
-- with numbers in it) needs no help, and the enamel signs paint themselves (UptownSigns).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Language = require(ReplicatedStorage:WaitForChild("GravityLab"):WaitForChild("Language"))
local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))

local Retext = {}

local function rewrite(root: Instance, map: { [string]: string })
	for _, item in root:GetDescendants() do
		if item:IsA("TextLabel") or item:IsA("TextButton") then
			local key, words = string.match(item.Text, "^(%[.-%]%s+)(.+)$") -- "[R]  Safe place": the key stays
			local new = map[words or item.Text] or map[item.Text]
			if new then
				item.Text = if words and map[words] then key .. new else new
			end
		end
	end
end

function Retext.start()
	Language.onChanged(function(now, before)
		local map = UptownStrings.swap(before, now)
		rewrite(Players.LocalPlayer:WaitForChild("PlayerGui"), map)
		for _, item in workspace:GetDescendants() do
			if item:IsA("SurfaceGui") or item:IsA("BillboardGui") then
				rewrite(item, map)
			end
		end
	end)
end

return Retext
