--!strict
-- FirstLook: whoever enters the town sees it before anything else. The usual camera starts by looking down at the avatar, and the
-- clock of gravity then covers the Orbital Heart; once, on arriving, it starts level instead (board GT-02, ARRIVAL). It never
-- touches the camera of a player who has moved it or walked already.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))

local PATIENCE_SECONDS = 20
local RISE = 0.06 -- how much it looks up: a little over three degrees
local STUDS = 12.5 -- as far behind as the usual camera
local EYES = 1.5
local STILL = 0.999 -- the camera turned less than this (cosine) since it settled: nobody has looked around yet

local FirstLook = {}

-- The camera behind an avatar that stands there and looks that way.
function FirstLook.from(position: Vector3, facing: Vector3): CFrame
	local flat = Vector3.new(facing.X, 0, facing.Z)
	flat = if flat.Magnitude < 0.05 then Vector3.new(0, 0, -1) else flat.Unit
	local look = (flat + Vector3.new(0, RISE, 0)).Unit
	local eyes = position + Vector3.new(0, EYES, 0)
	return CFrame.lookAt(eyes - look * STUDS, eyes)
end

function FirstLook.start()
	task.spawn(function()
		local player, startedAt = Players.LocalPlayer, os.clock()
		local root = LocalAvatar.getRoot()
		while root == nil and os.clock() - startedAt < PATIENCE_SECONDS do
			task.wait()
			root = LocalAvatar.getRoot()
		end
		task.wait(0.2) -- until the usual camera stands behind the avatar
		local camera, humanoid = Workspace.CurrentCamera, player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if root == nil or camera == nil or humanoid == nil or camera.CameraType ~= Enum.CameraType.Custom then
			return
		end
		local settled = camera.CFrame.LookVector
		task.wait()
		if humanoid.MoveDirection.Magnitude < 0.1 and camera.CFrame.LookVector:Dot(settled) > STILL and (camera.CFrame.Position - camera.Focus.Position).Magnitude > 2 then
			camera.CFrame = FirstLook.from(root.Position, root.CFrame.LookVector) -- the usual camera goes on from here
		end
	end)
end

return FirstLook
