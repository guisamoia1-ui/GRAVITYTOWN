--!strict
-- Phase 4 suite, client half. Waits for the folder that only the server half creates. Both clients play every scene
-- together: ABOVE is a new courier of Uptown, BELOW one of Downtown, LATE joins when a scene calls them.
--   DIVIDE   the neutral ground: who may go where, what is worked and paid there, borders, coming back, somebody new

local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local folder = ReplicatedStorage:WaitForChild("WorldTest", 5)
if folder == nil then
	return
end

local T = require(script.Parent:WaitForChild("WorldTestKit")) :: any
local scenes = script.Parent:WaitForChild("WorldTestScenes")

local role = T.role
T.arrive()
for _, name in string.split(folder:GetAttribute("Scenes") :: string, ",") do
	local scene = require(scenes:WaitForChild(name) :: ModuleScript) :: any
	if role ~= "LATE" or scene.LATE then
		T.scene = name
		T.say(`scene {name}`)
		local from = os.clock()
		local ok, message = xpcall(scene[role], debug.traceback, T)
		if not ok then
			T.check("SETUP", `scene {name} ran to its end`, false, message)
		end
		T.say(string.format("scene %s over after %.0f s", name, os.clock() - from))
		if role ~= "LATE" then
			T.meet("over", 60)
		end
	end
end
T.scene = ""
T.mark("end")
