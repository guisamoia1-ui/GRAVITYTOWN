--!strict
-- HookWorld: asks the world what HookRules cannot know: is the way to an edge free, is there a floor behind it and room to
-- stand, and may this player be there. The reticle, the prediction and the server call the same function, so a mark on the
-- screen is a hook that the server grants.
--
-- The aim is the camera of the player as the input stream carries it (Player:GetCameraState): the server reads the look of
-- the same step in which it reads the key. A client can lie about its camera, but the place it gets to is still one that
-- its avatar can reach: range, way, floor and side are measured from the avatar.

local Players = game:GetService("Players")

local GravityConfig = require(script.Parent.Parent.GravityConfig)
local HookRules = require(script.Parent.Parent.HookRules)
local SkyLine = require(script.Parent.Parent.SkyLine)
local WorldRegistry = require(script.Parent.Parent.WorldRegistry)

type Config = GravityConfig.HookConfig

local TRIES = 4 -- edges that are measured before the hook gives up
local BODY = Vector3.new(1.5, 2.6, 1.5) -- what must fit along the way
local FEET = 3 -- studs from the middle of a standing avatar's root to its soles
local WIDE = 1.4 -- of the strip behind the edge in which a rail is looked for
local PLATE = 0.2
local HEAD = 2.2 -- studs above the middle of an avatar that must be free: a sweep does not see what it begins in
local LEVEL = 0.9 -- least Normal.Y of a floor
local RING_FIRST = 3 -- degrees: a ring in the line of sight is meant rather than the roof behind it

local HookWorld = {}

HookWorld.FEET = FEET

function HookWorld.withoutAvatars(): RaycastParams
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = characters
	params.RespectCanCollide = true
	return params
end

local function free(from: Vector3, to: Vector3, params: RaycastParams): boolean
	return workspace:Blockcast(CFrame.new(from), BODY, to - from, params) == nil
end

-- The whole way of one grip, or nil when it is not free.
local function measure(grip: HookRules.Grip, position: Vector3, side: string?, params: RaycastParams, config: Config): HookRules.Target?
	local inwards = -grip.out
	local top = grip.beam.top
	-- The highest thing on the strip between the edge and the landing: a rail is climbed, a wall is not.
	local deep = config.Inset - 0.9
	local above = grip.edge + inwards * (deep / 2 + 0.05) + Vector3.new(0, config.MaxRail + 1, 0)
	local strip = CFrame.lookAlong(above, inwards)
	local rail = workspace:Blockcast(strip, Vector3.new(WIDE, PLATE, deep), Vector3.new(0, -config.MaxRail - 1.5, 0), params)
	local height = if rail then math.max(rail.Position.Y, top) else top
	if height > top + config.MaxRail then
		return nil
	end
	local lip = Vector3.new(grip.lip.X, height + FEET + config.Lift, grip.lip.Z)
	if (lip - position).Magnitude > config.Range + config.MaxRail then
		return nil
	end
	-- The floor behind it, and room to stand there.
	local over = Vector3.new(grip.edge.X, lip.Y, grip.edge.Z) + inwards * config.Inset
	local floor = workspace:Raycast(over, Vector3.new(0, top - lip.Y - 1.5, 0), params)
	if floor == nil or floor.Normal.Y < LEVEL or math.abs(floor.Position.Y - top) > 1.2 then
		return nil
	end
	local landing = Vector3.new(over.X, floor.Position.Y + FEET + 0.1, over.Z)
	if WorldRegistry.isOutside(landing, side) or WorldRegistry.isOutside(lip, side) then
		return nil
	end
	if not free(position + Vector3.new(0, 0.3, 0), lip, params) or not free(lip, over, params) then
		return nil
	end
	if (over - landing).Magnitude > 0.05 and not free(over, landing + Vector3.new(0, 0.2, 0), params) then
		return nil
	end
	return { edge = Vector3.new(grip.edge.X, height, grip.edge.Z), out = grip.out, lip = lip, landing = landing }
end

-- The ring of a SkyLine that a look means, and how well: as the edges of HookRules.candidates. `way` is where it will go.
local function ringFor(rings: { SkyLine.Ring }, position: Vector3, eye: Vector3, aim: Vector3, side: string?, config: Config): (HookRules.Target?, number)
	local best: HookRules.Target?, least = nil, math.huge
	for _, ring in rings do
		local distance, sight = (ring.hold - position).Magnitude, ring.eye - eye
		if distance > config.Range or distance < config.MinDistance or sight.Magnitude < 0.1 or WorldRegistry.isLineClosed(ring.line.id) then
			continue
		end
		local angle = math.deg(math.acos(math.clamp(sight.Unit:Dot(aim), -1, 1)))
		local score = angle + distance * config.DistanceDegrees - RING_FIRST
		if angle <= config.AssistDegrees and score < least and not WorldRegistry.isOutside(ring.hold, side) then
			local _, way = SkyLine.sample(ring.line, ring.s)
			local flat = Vector3.new(way.X, 0, way.Z).Unit * (if way:Dot(aim) < 0 then -1 else 1)
			best, least = { edge = ring.eye, out = -flat, lip = ring.hold, landing = ring.hold, line = ring.line.id }, score
		end
	end
	return best, least
end

-- Where a hook fired now would take this avatar, or why nowhere.
function HookWorld.find(position: Vector3, camera: any, pulledUp: boolean, side: string?, config: Config): (HookRules.Target?, HookRules.Refusal?)
	local beams = WorldRegistry.getHooksNear(position)
	local rings = if GravityConfig.line() then WorldRegistry.getRingsNear(position) else {}
	if #beams == 0 and #rings == 0 then
		return nil, "HOOK_AREA"
	end
	local eye, aim = HookRules.aim(camera)
	if eye == nil or aim == nil then
		return nil, "HOOK_NONE"
	end
	local grips, far = HookRules.candidates(beams, position, FEET, eye, aim, pulledUp, config)
	local ring, score = ringFor(rings, position, eye, aim, side, config)
	local params = HookWorld.withoutAvatars()
	if ring and (#grips == 0 or score <= grips[1].score) and free(position + Vector3.new(0, 0.3, 0), ring.lip, params) then
		return ring, nil
	end
	if #grips == 0 then
		return nil, if ring then "HOOK_WALL" elseif far then "HOOK_FAR" else "HOOK_NONE"
	end
	if workspace:Blockcast(CFrame.new(position), Vector3.new(BODY.X, 0.5, BODY.Z), Vector3.new(0, HEAD, 0), params) then
		return nil, "HOOK_WALL"
	end
	for index = 1, math.min(TRIES, #grips) do
		local target = measure(grips[index], position, side, params, config)
		if target then
			return target, nil
		end
	end
	return nil, "HOOK_WALL"
end

-- Where to stand behind the edge under this lip. Asked again on arrival: the world may have changed while the cable pulled.
function HookWorld.landing(lip: Vector3, inwards: Vector3, config: Config): Vector3?
	local over = lip + inwards * (config.Out + config.Inset)
	local floor = workspace:Raycast(over, Vector3.new(0, -FEET - config.Lift - config.MaxRail - 1.5, 0), HookWorld.withoutAvatars())
	return if floor and floor.Normal.Y >= LEVEL then Vector3.new(over.X, floor.Position.Y + FEET + 0.1, over.Z) else nil
end

return HookWorld
