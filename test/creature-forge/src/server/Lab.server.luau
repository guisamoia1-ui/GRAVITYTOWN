--!strict
-- Lab, server: one Encounter for each creature in the place. It owns the state; clients only learn the clip, when it
-- started on the server clock, and how fast it runs. Works in this isolated place only: no combat, no damage, no data.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StudioTestService = game:GetService("StudioTestService")

local Shared = ReplicatedStorage:WaitForChild("CreatureForge")
local Data = ReplicatedStorage:WaitForChild("CreatureForgeData")
local Codec = require(Shared.Codec)
local Encounter = require(Shared.Encounter)
local Sites = require(Shared.Sites)
local Tracks = require(Shared.Tracks)

local STEP = 0.1
local PROXY_STEP = 1 / 15
local INDEX = { "PREPARED", "NOT_YET", "UNKNOWN" }
local ATTACK_REACH = 140 -- studs; a voluntary attack aims at a proxy and starts within reach

local remote = Instance.new("RemoteEvent")
remote.Name = "CreatureForgeLabRequest"
remote.Parent = ReplicatedStorage

local folder = Instance.new("Folder")
folder.Name = "CF_Sites"
folder.Parent = workspace

type Live = {
	site: Sites.Site, state: Encounter.State, spec: Encounter.Spec, board: Folder, info: any, skeleton: Tracks.Skeleton, blob: buffer,
	proxies: { { part: Part, joint: number, offset: CFrame, solid: boolean } }, pose: Tracks.Pose, joints: { CFrame }, walk: Tracks.Walk?, size: number, field: string, eye: Vector3, pulsed: number,
}
local live: { Live } = {}

local function publish(one: Live)
	local s, b = one.state, one.board
	b:SetAttribute("Clip", s.clip)
	b:SetAttribute("Epoch", s.epoch)
	b:SetAttribute("Rate", s.rate)
	b:SetAttribute("Walk", s.walk)
	b:SetAttribute("Cycle", s.cycle)
	b:SetAttribute("Fast", s.fast)
	b:SetAttribute("Field", one.field)
	b:SetAttribute("State", s.name) -- last: what the title card waits for
end

local function start(site: Sites.Site, data: Instance)
	local info = Codec.json(data, "info")
	local clips = info.clips
	local reveal = clips.Reveal :: Tracks.Clip
	local spec: Encounter.Spec = {
		range = site.range, debounce = 0.35, release = 1.6, idle = 25, hold = Tracks.mark(reveal, "HOLD"),
		reveal = reveal.seconds, part = Tracks.mark(reveal, "PART_RELEASE") or 1, reset = clips.Reset.seconds, active = 6, fast = 1.6,
	}
	local board = Instance.new("Folder")
	board.Name = site.id
	board:SetAttribute("Creature", site.creature)
	local skeleton = Tracks.skeleton(info)
	local size = info.size.studs[1]
	local one: Live = {
		site = site, state = Encounter.new(workspace:GetServerTimeNow()), spec = spec, board = board, info = info, skeleton = skeleton,
		blob = Codec.open(data, "anim"), proxies = {}, pose = Tracks.pose(skeleton), joints = {}, walk = nil, size = math.max(size, info.size.studs[3]), field = site.field, eye = Vector3.new(0, size * 0.6, 0), pulsed = 0,
	}
	if info.step and clips.Locomotion then
		one.walk = Tracks.walk(info.step, site.walk)
	end
	for _, p in info.proxies do
		local part = Instance.new("Part")
		part.Name = "Proxy_" .. p.n
		part.Size = Vector3.new(p.s[1], p.s[2], p.s[3])
		part.Transparency = 1
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = true
		part.CastShadow = false
		part.Color = Color3.fromRGB(255, 120, 60)
		part.Parent = board
		local m, pivot = p.m, skeleton.pivot[p.j + 1]
		local offset = CFrame.new(p.c[1] - pivot.X, p.c[2] - pivot.Y, p.c[3] - pivot.Z, m[1], m[2], m[3], m[4], m[5], m[6], m[7], m[8], m[9])
		table.insert(one.proxies, { part = part, joint = p.j + 1, offset = offset, solid = string.find(p.n, "Foot") ~= nil })
	end
	publish(one)
	board.Parent = folder
	table.insert(live, one)
end

for _, site in Sites.list do
	local data = Data:FindFirstChild(site.creature)
	if data then
		start(site, data)
	end
end

local function rootOf(one: Live, now: number): (CFrame, number)
	local s = one.state
	local root = Sites.root(one.site, one.field, one.size)
	local t = (now - s.epoch) * s.rate
	if s.walk and one.walk then
		local move, clipTime = Tracks.stroll(one.walk, t)
		return root * move, clipTime
	end
	return root, t
end

local function head(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return (character:FindFirstChild("Head") or character.PrimaryPart) :: BasePart?
end

local function sightParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local out: { Instance } = { folder }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(out, player.Character)
		end
	end
	params.FilterDescendantsInstances = out
	return params
end

-- Range, line of sight to the middle of the creature, and the second threshold, for every player.
local function observers(one: Live, params: RaycastParams): { Encounter.Observer }
	local result = {}
	local root = Sites.root(one.site, one.field, one.size)
	local target = root * one.eye
	local middle = Sites.root(one.site, "UP", one.size):PointToObjectSpace(one.site.at) -- the range is drawn around the site, and the creature may stand beside it
	for _, player in Players:GetPlayers() do
		local part = head(player)
		if part then
			local flat = (root:PointToObjectSpace(part.Position) - middle) * Vector3.new(1, 0, 1)
			local distance = flat.Magnitude
			local sight = false
			if distance <= one.spec.range * 1.1 then
				sight = workspace:Raycast(part.Position, target - part.Position, params) == nil
			end
			local commit = false
			local volume = one.site.commit
			if volume then
				local inside = CFrame.new(one.site.at + volume.at):PointToObjectSpace(part.Position)
				commit = math.abs(inside.X) <= volume.size.X / 2 and math.abs(inside.Y) <= volume.size.Y / 2 and math.abs(inside.Z) <= volume.size.Z / 2
			end
			table.insert(result, { key = player, distance = distance, sight = sight, commit = commit })
		end
	end
	return result
end

local function demoOf(one: Live, name: string): ({ any }?, boolean)
	local clips = one.info.clips
	local function item(clip: string, seconds: number?)
		return { clip = clip, seconds = seconds or clips[clip].seconds, loop = clips[clip].loop }
	end
	if name == "Action" then
		return { item("TelegraphPreview"), item("ActionPreview"), item("Recovery") }, false
	elseif name == "Core" and clips.CoreOpen then
		return { item("CoreOpen"), item("CoreClose") }, false
	elseif name == "Walk" and one.walk then
		return { item("Locomotion", (one.walk :: Tracks.Walk).seconds) }, true
	elseif name == "LookAt" or name == "Stagger" then
		return if clips[name] then { item(name) } else nil, false
	end
	return nil, false
end

-- The mock of a voluntary attack: the server looks for a proxy where the player aims, and reads the index.
local function attack(player: Player, one: Live, aim: any)
	local part = head(player)
	local valid = false
	if part and typeof(aim) == "Vector3" and aim.Magnitude > 0.5 and aim.Magnitude < 2 then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { one.board }
		valid = workspace:Raycast(part.Position, aim.Unit * ATTACK_REACH, params) ~= nil
	end
	local index = player:GetAttribute("CF_Index") or "UNKNOWN"
	local now = workspace:GetServerTimeNow()
	local ok, why = Encounter.attack(one.state, one.spec, now, valid, index)
	if ok then
		local queue = demoOf(one, "Action")
		if queue then
			Encounter.demo(one.state, now, queue)
		end
		publish(one)
	end
	remote:FireClient(player, "Attack", one.site.id, ok, why)
end

local function teleport(player: Player, place: Vector3, look: Vector3)
	local character = player.Character
	if character then
		character:PivotTo(CFrame.lookAt(place, Vector3.new(look.X, place.Y, look.Z)))
	end
end

-- The gravity pulse: once in each discovery it lifts the players who asked for it and stand inside it. Nobody else.
local function lift(one: Live, now: number)
	local plan, s = one.site.lift, one.state
	if not plan or s.clip ~= "Reveal" or one.pulsed == s.cycle then
		return
	end
	local start = Tracks.mark(one.info.clips.Reveal, "PULSE_START")
	local t = (now - s.epoch) * s.rate
	if not start or t < start then
		return
	end
	one.pulsed = s.cycle
	if t > start + 1 then
		return
	end
	local slot = 0
	for _, player in Players:GetPlayers() do
		local part = player:GetAttribute("CF_Pulse") == true and head(player)
		if part and ((part.Position - one.site.at) * Vector3.new(1, 0, 1)).Magnitude <= plan.radius then
			remote:FireClient(player, "Lift", one.site.id, true, s.rate, slot % 3 - 1)
			slot += 1
		end
	end
end

local last: { [Player]: number } = {}
remote.OnServerEvent:Connect(function(player: Player, action: any, id: any, extra: any)
	local clock = os.clock()
	if clock - (last[player] or 0) < 0.1 or type(action) ~= "string" then
		return
	end
	last[player] = clock
	if action == "Index" then
		if table.find(INDEX, id) then
			player:SetAttribute("CF_Index", id)
		end
		return
	elseif action == "Pulse" then
		player:SetAttribute("CF_Pulse", player:GetAttribute("CF_Pulse") ~= true)
		return
	end
	local one: Live? = nil
	for _, candidate in live do
		if candidate.site.id == id then
			one = candidate
		end
	end
	if not one then
		return
	end
	local now = workspace:GetServerTimeNow()
	if action == "Visit" then
		local z = one.site.at.Z + (if extra == "Near" then one.site.range * 0.72 else one.site.start)
		teleport(player, Vector3.new(one.site.at.X + (if one.site.commit then 0 else one.site.range * 0.1), 4, z), one.site.at)
	elseif action == "Play" then
		Encounter.discover(one.state, one.spec, now, player)
		publish(one)
	elseif action == "Commit" and one.state.name == "WATCHING" then
		Encounter.step(one.state, one.spec, now, { { key = player, distance = 0, sight = true, commit = true } })
		publish(one)
	elseif action == "Reset" then
		Encounter.reset(one.state, one.spec, now)
		publish(one)
	elseif action == "Fast" then
		one.state.fast = not one.state.fast
		publish(one)
	elseif action == "Field" then
		one.field = Sites.FIELDS[(table.find(Sites.FIELDS, one.field) or 1) % #Sites.FIELDS + 1]
		publish(one)
	elseif action == "Demo" and type(extra) == "string" then
		local queue, walk = demoOf(one, extra)
		if queue then
			Encounter.demo(one.state, now, queue, walk)
			publish(one)
		end
	elseif action == "Attack" then
		attack(player, one, extra)
	elseif action == "Proxies" then
		for _, p in one.proxies do
			p.part.Transparency = if p.part.Transparency == 1 then 0.6 else 1
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	player:SetAttribute("CF_Index", "UNKNOWN")
end)
for _, player in Players:GetPlayers() do
	player:SetAttribute("CF_Index", "UNKNOWN")
end
Players.PlayerRemoving:Connect(function(player)
	last[player] = nil
end)

-- Nobody can walk into a proxy that appears: the feet become solid only when they stand still and nobody is inside.
local function solidity(one: Live, still: boolean)
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = { folder }
	for _, p in one.proxies do
		if p.solid and p.part.CanCollide ~= still then
			if not still then
				p.part.CanCollide = false
			else
				local free = true
				for _, other in workspace:GetPartsInPart(p.part, overlap) do
					free = free and other:FindFirstAncestorOfClass("Model") == nil
				end
				p.part.CanCollide = free
			end
		end
	end
end

local sinceStep, sinceProxy = 0, 0
local placed: { [Live]: string } = {}
RunService.Heartbeat:Connect(function(dt)
	sinceStep += dt
	sinceProxy += dt
	local now = workspace:GetServerTimeNow()
	if sinceStep >= STEP then
		sinceStep = 0
		local params = sightParams()
		for _, one in live do
			if Encounter.step(one.state, one.spec, now, observers(one, params)) then
				publish(one)
			end
			lift(one, now)
		end
	end
	if sinceProxy >= PROXY_STEP then
		sinceProxy = 0
		for _, one in live do
			-- a sleeping or idle creature barely moves: its proxies are placed once
			local calm = one.state.clip == "Dormant" or one.state.clip == "ReadyIdle"
			local mark = `{one.state.clip}{one.state.epoch}{one.field}`
			local due = not calm or placed[one] ~= mark
			if due then
				local root, t = rootOf(one, now)
				Tracks.sample(one.skeleton, one.info.clips[one.state.clip], one.blob, t, one.pose)
				Tracks.solve(one.skeleton, one.pose, root, nil, one.joints)
				for _, p in one.proxies do
					p.part.CFrame = one.joints[p.joint] * p.offset
				end
				placed[one] = mark
			end
			solidity(one, calm)
		end
	end
end)

-- A test started with StudioTestService says what it wants in its arguments.
pcall(function()
	workspace:SetAttribute("CF_TestArgs", tostring(StudioTestService:GetTestArgs() or ""))
end)
print(`[CreatureForgeLab] {#live} creatures on {#Sites.list} sites`)
