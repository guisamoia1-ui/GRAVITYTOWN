--!strict
-- PlayerInput: the InputContext each player owns. The engine sends only these button states to the server,
-- so a client has no way to name an anchor, a position or a phase.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PlayerInput = {}

PlayerInput.CONTEXT_NAME = "GravityLabContext"
PlayerInput.ANCHOR_ACTION = "AnchorAction"
PlayerInput.RECOVER_ACTION = "RecoverAction"
PlayerInput.HOOK_ACTION = "HookAction"
PlayerInput.DASH_ACTION = "DashAction"
-- What a traveller has not earned yet: the server writes false on the Player (Ascension). Missing means allowed.
PlayerInput.LOCKS = { [PlayerInput.HOOK_ACTION] = "CanHook", [PlayerInput.DASH_ACTION] = "CanDash" }
-- One bit for each action, so that one number remembers what was down on the previous step.
PlayerInput.BITS = { [PlayerInput.ANCHOR_ACTION] = 1, [PlayerInput.RECOVER_ACTION] = 2, [PlayerInput.HOOK_ACTION] = 4, [PlayerInput.DASH_ACTION] = 8 }

-- The jump of the engine's own controls (Space, button A, the button on a phone): on a line it lets go. Only read here.
PlayerInput.JUMP_ACTION = "JumpAction"
PlayerInput.JUMP_BIT = 16

local ACTIONS = {
	{ name = PlayerInput.ANCHOR_ACTION, keys = { Enum.KeyCode.E, Enum.KeyCode.ButtonX } },
	{ name = PlayerInput.RECOVER_ACTION, keys = { Enum.KeyCode.R, Enum.KeyCode.DPadDown } },
	{ name = PlayerInput.HOOK_ACTION, keys = { Enum.KeyCode.G, Enum.KeyCode.ButtonR2 } },
	{ name = PlayerInput.DASH_ACTION, keys = { Enum.KeyCode.Q, Enum.KeyCode.ButtonB } },
}

-- Whether this player has earned an action.
function PlayerInput.isAllowed(player: Instance, name: string): boolean
	local lock = PlayerInput.LOCKS[name]
	return lock == nil or player:GetAttribute(lock) ~= false
end

function PlayerInput.latchName(name: string): string
	return name .. "Latch"
end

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
		local latch = Instance.new("InputAction") -- raised by the client's PressLatch; it has no key of its own
		latch.Name = PlayerInput.latchName(spec.name)
		latch.Type = Enum.InputActionType.Bool
		latch.Parent = context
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

local function isDown(player: Player, name: string): boolean
	local action = PlayerInput.getAction(player, name)
	return action ~= nil and action:GetState() == true
end

-- Down, or tapped a moment ago: a short tap stays readable long enough for the server to see it.
function PlayerInput.isHeld(player: Player, name: string): boolean
	return isDown(player, name) or isDown(player, PlayerInput.latchName(name))
end

local function jumps(player: Player): boolean
	local contexts = player:FindFirstChild("InputContexts")
	local context = contexts and contexts:FindFirstChild("CharacterContext")
	local action = context and context:FindFirstChild(PlayerInput.JUMP_ACTION)
	return action ~= nil and action:IsA("InputAction") and action:GetState() == true
end

-- Every action that is held now, as BITS.
function PlayerInput.heldBits(player: Player): number
	local held = if jumps(player) then PlayerInput.JUMP_BIT else 0
	for name, bit in PlayerInput.BITS do
		if PlayerInput.isHeld(player, name) then
			held += bit
		end
	end
	return held
end

-- How many presses the server has acted on. Only the server counts, and the Player is not predicted, so on a client a
-- change here means the press really arrived.
function PlayerInput.getSeen(player: Player, name: string): number
	local seen = player:GetAttribute(`GT_{name}Seen`)
	return if type(seen) == "number" then seen else 0
end

function PlayerInput.confirm(player: Player, name: string)
	if RunService:IsServer() then
		player:SetAttribute(`GT_{name}Seen`, PlayerInput.getSeen(player, name) + 1)
	end
end

return PlayerInput
