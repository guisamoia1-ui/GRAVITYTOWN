--!strict
-- Discoveries: what a courier finds without being sent there (GT-B01 / T1.5). A place says its name on the first visit; the
-- lookout shows, once and only to whoever stands still, where the next districts lie; and the hook explains itself the
-- first time it could be used. Nothing here gives anything: no reward, no progress, no request to the server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UptownStrings = require(ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("UptownStrings"))
local lab = script.Parent.Parent:WaitForChild("GravityLabClient")
local HookSight = require(lab:WaitForChild("HookSight"))
local LocalAvatar = require(lab:WaitForChild("LocalAvatar"))
local SyncGate = require(lab:WaitForChild("SyncGate"))
local ContractBoard = require(script.Parent.ContractBoard)
local Courier = require(script.Parent.Courier)
local Dialogue = require(script.Parent.Dialogue)
local ShiftGuide = require(script.Parent.ShiftGuide)
local Vista = require(script.Parent.Vista)

type Say = (heading: string, text: string, good: boolean, seconds: number?) -> ()
type Place = {
	key: string, -- of its name and what is said there
	middle: Vector3,
	half: Vector3,
	still: number, -- seconds to stand there first; 0 for a place that one runs through
	shots: { Vista.Shot }?,
}

local INTERVAL = 0.1
local STILL_SPEED = 1.5
local TOAST_SECONDS = 2.6
local SPARE_SECONDS = 2 -- between the end of a look and the turn of gravity
local HOOK_SECONDS = 1 -- an edge must be in sight this long before anybody talks about it
local STAIR_FOOT, STAIR_STUDS = Vector3.new(-54, 3, -5), 16

local function shot(from: Vector3, look: Vector3, toFrom: Vector3, toLook: Vector3, seconds: number, field: number): Vista.Shot
	return { from = CFrame.lookAt(from, look), to = CFrame.lookAt(toFrom, toLook), seconds = seconds, field = field }
end

local PLACES: { Place } = {
	{ key = "walk", middle = Vector3.new(-40, 37, -18.5), half = Vector3.new(14, 4, 7), still = 0 },
	{
		key = "dial",
		middle = Vector3.new(-73.5, 33.5, -25.5),
		half = Vector3.new(8, 4, 3.5),
		still = 0.7,
		-- One turn of the head: Tanner's Steps over the roofs, then down the street to the terminal.
		shots = {
			shot(Vector3.new(-71.4, 36.8, -27.6), Vector3.new(-6, 27, -130), Vector3.new(-69.6, 36.6, -27.8), Vector3.new(70, 25, -78), 5.4, 62),
		},
	},
}

local Discoveries = {}

local found: { [string]: boolean } = {}
local hookTold = false

function Discoveries.isFound(key: string): boolean
	return found[key] == true
end

local function lasts(shots: { Vista.Shot }?): number
	local seconds = SPARE_SECONDS
	for _, one in shots or {} do
		seconds += one.seconds
	end
	return seconds
end

-- `say` shows a toast; `controls` names the controls as this player sees them.
function Discoveries.start(say: Say, controls: () -> { [string]: string })
	local elapsed, stillFor, seenFor = 0, 0, 0
	RunService.Heartbeat:Connect(function(deltaTime)
		elapsed += deltaTime
		if elapsed < INTERVAL then
			return
		end
		local step = elapsed
		elapsed = 0
		local view, root = Courier.view(), LocalAvatar.getRoot()
		local free = view ~= nil
			and root ~= nil
			and SyncGate.isOpen()
			and root:GetAttribute("GT_State") == "GROUNDED"
			and view.situation.phase == "DOWN"
			and not Vista.isPlaying()
			and not ContractBoard.isOpen()
		if not free or view == nil or root == nil then
			stillFor, seenFor = 0, 0
			return
		end
		local position = root.Position
		stillFor = if root.AssemblyLinearVelocity.Magnitude < STILL_SPEED then stillFor + step else 0
		for _, place in PLACES do
			local offset = (position - place.middle):Abs()
			local inside = offset.X <= place.half.X and offset.Y <= place.half.Y and offset.Z <= place.half.Z
			if inside and not found[place.key] and stillFor >= place.still and view.remaining > lasts(place.shots) then
				found[place.key] = true
				say(UptownStrings.get(`found.{place.key}`), UptownStrings.get(`found.{place.key}.about`), true, TOAST_SECONDS)
				if place.shots then
					Dialogue.hurry()
					Dialogue.sayOnce("", `say.sign.{place.key}`)
					Vista.play(place.shots)
				end
				return
			end
		end
		-- Not during the first steps of the first shift: that one has a single thing to explain at a time.
		if not hookTold then
			local atStair = (position - STAIR_FOOT).Magnitude < STAIR_STUDS
			local ready = view.snapshot.deliveries > 0 or atStair or ShiftGuide.status() ~= "ACTIVE"
			seenFor = if ready and HookSight.getTarget() ~= nil then seenFor + step else 0
			if seenFor >= HOOK_SECONDS then
				hookTold = true
				Dialogue.sayOnce("", "say.sign.hook", { hook = controls().hook })
			end
		end
	end)
end

return Discoveries
