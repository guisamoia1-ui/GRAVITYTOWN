--!strict
-- PlayerInput: the InputContext each player owns. The engine sends only these button states to the server,
-- so a client has no way to name an anchor, a position or a phase.

local Players = game:GetService("Players")

local PlayerInput = {}

PlayerInput.CONTEXT_NAME = "GravityLabContext"
PlayerInput.ANCHOR_ACTION = "AnchorAction"
PlayerInput.RECOVER_ACTION = "RecoverAction"

local ACTIONS = {
	{ name = PlayerInput.ANCHOR_ACTION, keys = { Enum.KeyCode.E, Enum.KeyCode.ButtonX } },
	{ name = PlayerInput.RECOVER_ACTION, keys = { Enum.KeyCode.R, Enum.KeyCode.DPadDown } },
}

local function ensureContext(player: Player)
	if player:FindFirstChild(PlayerInput.CONTEXT_NAME) then
		return
	end
	local context = Instance.new("InputContext")
	context.Name = PlayerInput.CONTEXT_NAME
	for _, spec in ACTIONS do
		local action = Instance.new("InputAction")
		action.Name = spec.name
		action.Type = Enum.InputActionType.Bool
		for _, key in spec.keys do
			local binding = Instance.new("InputBinding")
			binding.Name = key.Name
			binding.KeyCode = key
			binding.Parent = action
		end
		action.Parent = context
	end
	context.Parent = player -- destroyed together with the player
end

function PlayerInput.startServer()
	Players.PlayerAdded:Connect(ensureContext)
	for _, player in Players:GetPlayers() do
		ensureContext(player)
	end
end

function PlayerInput.getAction(player: Player, name: string): InputAction?
	local context = player:FindFirstChild(PlayerInput.CONTEXT_NAME)
	local action = context and context:FindFirstChild(name)
	return if action and action:IsA("InputAction") then action else nil
end

function PlayerInput.isHeld(player: Player, name: string): boolean
	local action = PlayerInput.getAction(player, name)
	return action ~= nil and action:GetState() == true
end

return PlayerInput
