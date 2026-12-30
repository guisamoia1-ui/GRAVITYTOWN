--!strict
-- Nudge: a very small dip of the camera after something heavy. Hundredths of a stud, up and down only, so a view never
-- turns; off with reduced motion or by the player's own switch. The camera keeps deciding where it looks.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local MOST = 0.16 -- studs
local STIFF, DAMP = 420, 30 -- a spring that is home after about a quarter of a second

local Nudge = {}

local enabled = true
local offset, speed = 0, 0

function Nudge.setEnabled(value: boolean)
	enabled = value
end

function Nudge.isEnabled(): boolean
	return enabled
end

-- `strength` from 0 to 1.
function Nudge.dip(strength: number)
	if enabled and not GuiService.ReducedMotionEnabled then
		speed -= 5.5 * math.clamp(strength, 0, 1)
	end
end

function Nudge.advance(value: number, rate: number, deltaTime: number): (number, number)
	local left = math.min(deltaTime, 0.1)
	while left > 0 do
		local step = math.min(left, 1 / 120)
		rate += (-STIFF * value - DAMP * rate) * step
		value = math.clamp(value + rate * step, -MOST, MOST)
		left -= step
	end
	if math.abs(value) < 1e-4 and math.abs(rate) < 1e-3 then
		return 0, 0
	end
	return value, rate
end

function Nudge.start()
	RunService:BindToRenderStep("Nudge", Enum.RenderPriority.Camera.Value + 2, function(deltaTime)
		if offset == 0 and speed == 0 then
			return
		end
		offset, speed = Nudge.advance(offset, speed, deltaTime)
		local camera = workspace.CurrentCamera
		if camera and camera.CameraType == Enum.CameraType.Custom then
			camera.CFrame += Vector3.new(0, offset, 0) -- worked out anew from its subject in the next frame
		end
	end)
end

return Nudge
