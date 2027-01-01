--!strict
-- FightView: during the fight with a guardian the camera stands a little to the right of the avatar and above its shoulder
-- (board GT-P03-BOSS-01, panel 04), so that the own body does not hide what one has to read. It only stands somewhere else:
-- the direction the player chose, and with it the way they walk, never changes.

local GuiService = game:GetService("GuiService")

local SHOULDER = Vector2.new(3.6, 0.9) -- studs to the right of the avatar, and up
local FULL, NONE = 9, 3 -- studs between the lens and the head: all of it from here on, and none that near
local SPEED, CALM_SPEED = 2.2, 0.9 -- a part of it per second; less for whoever wants little motion

local FightView = {}

local isFight = false
local amount = 0

-- Whether this player fights now: said once a frame by the display that reads the state of the server (AdventureHud).
function FightView.set(isOn: boolean)
	isFight = isOn
end

-- How much of the step aside is right for a lens this far from the head.
function FightView.share(distance: number): number
	return math.clamp((distance - NONE) / (FULL - NONE), 0, 1)
end

-- Where the camera stands aside to, one frame later. `seat`: the camera as the engine placed it; `distance`: to the head.
function FightView.step(seat: CFrame, distance: number, deltaTime: number): Vector3
	local wish = if isFight then 1 else 0
	local pace = (if GuiService.ReducedMotionEnabled then CALM_SPEED else SPEED) * deltaTime
	amount += math.clamp(wish - amount, -pace, pace)
	if amount <= 0 then
		return Vector3.zero
	end
	local eased = amount * amount * (3 - 2 * amount) * FightView.share(distance)
	return seat.RightVector * SHOULDER.X * eased + seat.UpVector * SHOULDER.Y * eased
end

return FightView
