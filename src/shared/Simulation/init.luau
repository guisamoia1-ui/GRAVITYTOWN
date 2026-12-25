--!strict
-- Simulation: the ONE entry point for predicted gameplay (Server Authority). Server and client both call
-- start(). The server's result is final; the client predicts, and the engine rolls it back when it differs.
--
-- Rules for everything reachable from step(): state lives in attributes on predicted parts, time comes from
-- time(), input comes from InputActions under the Player, and nothing yields, destroys or fires remotes.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GravityState = require(script.Parent.GravityState)
local WorldRegistry = require(script.Parent.WorldRegistry)
local GravityBodies = require(script.GravityBodies)
local PlayerInput = require(script.PlayerInput)
local PlayerTraversal = require(script.PlayerTraversal)

local Simulation = {}

local started = false

local function step(deltaTime: number)
	local now = time()
	local clock = GravityState.resolve(now)
	if clock == nil then
		return -- the server has not published the clock yet
	end

	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not (root and root:IsA("BasePart") and humanoid) then
			continue
		end
		if RunService:GetPredictionStatus(root) == Enum.PredictionStatus.None then
			continue -- on a client, other players are shown from the server's state
		end
		PlayerTraversal.step(player, humanoid, root, clock, now, deltaTime)
	end

	GravityBodies.step(clock, deltaTime)
end

function Simulation.start()
	if started then
		return
	end
	started = true
	WorldRegistry.start()
	if RunService:IsServer() then
		PlayerInput.startServer()
	end
	RunService:BindToSimulation(step, Enum.StepFrequency.Hz60)
end

return Simulation
