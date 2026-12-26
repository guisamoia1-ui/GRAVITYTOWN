--!strict
-- Vista: a short look at something with the camera, for this player only. Nothing else stops: the avatar, the clock and
-- the others go on, and the first step, jump or press gives the camera back at once. With reduced motion every shot is
-- a still picture.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalAvatar = require(script.Parent.Parent:WaitForChild("GravityLabClient"):WaitForChild("LocalAvatar"))

export type Shot = {
	from: CFrame,
	to: CFrame, -- equal to `from` for a still
	seconds: number,
	field: number?, -- field of view
}

local STEP_NAME = "UptownVista"
local GRACE_SECONDS = 0.25 -- the press that starts a look must not also end it
local RETURN_SECONDS = 0.45
local MOVED_STUDS = 3 -- the avatar was carried away: gravity, a recovery, another player

local Vista = {}

local stop: ((boolean) -> ())? = nil

local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end

function Vista.isPlaying(): boolean
	return stop ~= nil
end

function Vista.cancel()
	if stop then
		stop(false)
	end
end

-- Shows the shots one after another, then calls `done(whole)`: whole is false when the player ended it early.
function Vista.play(shots: { Shot }, done: ((boolean) -> ())?)
	Vista.cancel()
	local camera = workspace.CurrentCamera
	local root = LocalAvatar.getRoot()
	if camera == nil or root == nil or camera.CameraType ~= Enum.CameraType.Custom then
		if done then
			done(false)
		end
		return
	end
	local home, homeField, stood = camera.CFrame, camera.FieldOfView, root.Position
	local state = root:GetAttribute("GT_State")
	local startedAt = os.clock()
	local still = GuiService.ReducedMotionEnabled
	camera.CameraType = Enum.CameraType.Scriptable

	local function finish(whole: boolean)
		if stop == nil then
			return
		end
		stop = nil
		RunService:UnbindFromRenderStep(STEP_NAME)
		camera.FieldOfView = homeField
		camera.CameraType = Enum.CameraType.Custom
		if done then
			task.spawn(done, whole)
		end
	end
	stop = finish

	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 2, function()
		local now = os.clock() - startedAt
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local here = LocalAvatar.getRoot()
		if
			here == nil
			or humanoid == nil
			or (here.Position - stood).Magnitude > MOVED_STUDS
			or here:GetAttribute("GT_State") ~= state
			or (now > GRACE_SECONDS and (humanoid.MoveDirection.Magnitude > 0.1 or humanoid.Jump))
		then
			finish(false)
			return
		end
		for _, shot in shots do
			if now < shot.seconds then
				local share = if still then 0.5 else smooth(now / shot.seconds)
				camera.CFrame = shot.from:Lerp(shot.to, share)
				camera.FieldOfView = shot.field or homeField
				return
			end
			now -= shot.seconds
		end
		local last = shots[#shots]
		if still or now >= RETURN_SECONDS then
			finish(true)
			return
		end
		local share = smooth(now / RETURN_SECONDS)
		camera.CFrame = last.to:Lerp(home, share)
		local field = last.field or homeField
		camera.FieldOfView = field + (homeField - field) * share
	end)
end

return Vista
