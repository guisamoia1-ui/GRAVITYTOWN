--!strict
-- KeyTap: hears every press of an InputAction, also the ones the engine lets fall. An action looks at its keys and buttons
-- once per frame, so a tap that begins and ends within one long frame never becomes a press (GT-U07-E2: three of three such
-- taps, while the town was being drawn). The key itself is reported even then, so whoever listens here gets that tap a
-- moment later instead of never.
--
-- It only listens. Nothing is pressed that the player did not press, and a press is never handed on twice.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local KeyTap = {}

local FRAMES_BEFORE = 1 -- the action may hear of a press a frame before or after the key is reported
local FRAMES_AFTER = 2

-- Whether a tap that began in frame `began` was let fall, if the action last spoke in frame `spoke`. Pure.
function KeyTap.wasMissed(began: number, spoke: number): boolean
	return spoke < began - FRAMES_BEFORE
end

local frame = 0
RunService.PreRender:Connect(function()
	frame += 1
end)

local function isListening(action: InputAction): boolean
	local context = action.Parent
	return action.Enabled and context ~= nil and context:IsA("InputContext") and context.Enabled
end

function KeyTap.onPressed(action: InputAction, handler: () -> ())
	local spoke = -math.huge
	action.Pressed:Connect(function()
		spoke = frame
		handler()
	end)

	local began: { [any]: number } = {} -- by key or button
	local function begin(key: any)
		if isListening(action) and UserInputService:GetFocusedTextBox() == nil then
			began[key] = frame
		end
	end
	local function finish(key: any)
		local from = began[key]
		began[key] = nil
		if from == nil or not KeyTap.wasMissed(from, spoke) then
			return
		end
		for _ = 1, FRAMES_AFTER do
			RunService.PreRender:Wait()
		end
		if KeyTap.wasMissed(from, spoke) and isListening(action) then
			spoke = frame
			handler()
		end
	end

	local function isOurs(key: Enum.KeyCode): boolean
		for _, binding in if key == Enum.KeyCode.Unknown then {} else action:GetChildren() do
			if binding:IsA("InputBinding") and binding.KeyCode == key then
				return true
			end
		end
		return false
	end
	UserInputService.InputBegan:Connect(function(input)
		if isOurs(input.KeyCode) then
			begin(input.KeyCode)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if began[input.KeyCode] then
			finish(input.KeyCode)
		end
	end)

	local function watchButton(binding: Instance)
		local button = if binding:IsA("InputBinding") then binding.UIButton else nil
		if button == nil then
			return
		end
		local function isPress(input: InputObject): boolean
			return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
		end
		button.InputBegan:Connect(function(input)
			if isPress(input) then
				begin(button)
			end
		end)
		button.InputEnded:Connect(function(input)
			if isPress(input) and began[button] then
				finish(button)
			end
		end)
	end
	action.ChildAdded:Connect(watchButton)
	for _, binding in action:GetChildren() do
		watchButton(binding)
	end
end

return KeyTap
