--!strict
--!native
--!optimize 2
-- Puppet: one creature on one client. Reads the board of its site (clip, epoch, rate) and poses itself from the server
-- clock, so whoever joins late sees the same moment. Builds the level of detail it needs, shows exactly one.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("CreatureForge")
local Data = ReplicatedStorage:WaitForChild("CreatureForgeData")
local Codec = require(Shared:WaitForChild("Codec"))
local Sites = require(Shared:WaitForChild("Sites"))
local Tracks = require(Shared:WaitForChild("Tracks"))
local Builder = require(script.Parent:WaitForChild("Builder"))

local Puppet = {}
Puppet.__index = Puppet

local FADE = 0.45
local DARK = Color3.fromRGB(16, 26, 34)
Puppet.force = -1 -- a level of detail to show for an inspection, or -1

export type Puppet = typeof(setmetatable({} :: {
	site: Sites.Site, board: Instance, info: any, skeleton: Tracks.Skeleton, blob: buffer, levels: { [number]: Builder.Level }, building: boolean, shown: number,
	pose: Tracks.Pose, from: Tracks.Pose, joints: { CFrame }, key: string, fadeAt: number, clip: string, time: number, root: CFrame, home: CFrame, carried: { [number]: boolean }, size: number, height: number,
	yaw: number, pitch: number, walk: Tracks.Walk?, lights: { PointLight }, parts: { BasePart }, places: { CFrame }, seen: { [string]: Color3 }, dead: boolean, distance: number,
}, Puppet))

function Puppet.new(site: Sites.Site, board: Instance): Puppet
	local data = Data:WaitForChild(site.creature)
	local info = Codec.json(data, "info")
	local skeleton = Tracks.skeleton(info)
	local self = setmetatable({
		site = site, board = board, info = info, skeleton = skeleton, blob = Codec.open(data, "anim"), levels = {}, building = false, shown = -1,
		pose = Tracks.pose(skeleton), from = Tracks.pose(skeleton), joints = {}, key = "", fadeAt = -math.huge, clip = "", time = 0, root = CFrame.identity, home = CFrame.identity, carried = {},
		size = math.max(info.size.studs[1], info.size.studs[3]), height = info.size.studs[1], yaw = 0, pitch = 0, walk = nil, lights = {}, parts = {}, places = {}, seen = {}, dead = false, distance = math.huge,
	}, Puppet)
	-- joints that carry living parts, and everything they hang on, without the root
	local parents = {}
	for i, joint in info.joints do
		parents[i] = joint.p + 1
	end
	for _, row in info.lods[1].rows do
		local j = row.j + 1
		while row.d ~= 1 and j > 1 do
			self.carried[j] = true
			j = parents[j]
		end
	end
	if info.step then
		self.walk = Tracks.walk(info.step, site.walk)
	end
	return self :: any
end

local function wanted(self: Puppet, distance: number): number
	if Puppet.force >= 0 then
		return Puppet.force
	end
	local near, middle = if self.site.boss then 230 else 60, if self.site.boss then 430 else 130
	-- hysteresis of a tenth, so that nobody at the border sees it change back and forth
	if self.shown == 0 then
		near *= 1.1
	elseif self.shown == 1 then
		near, middle = near * 0.95, middle * 1.1
	elseif self.shown == 2 then
		middle *= 0.95
	end
	return if distance < near then 0 elseif distance < middle then 1 else 2
end

local function show(self: Puppet, lod: number)
	for index, level in self.levels do
		if index ~= lod then
			level.folder.Parent = nil
		end
	end
	local level = self.levels[lod]
	self.shown = lod
	table.clear(self.parts)
	for i, piece in level.pieces do
		self.parts[i] = piece.part
	end
	table.clear(self.places)
	table.clear(self.seen)
	self:draw()
	level.folder.Parent = self.board
end

-- Which level the distance asks for. The far one is built first, so that there is never nothing to see.
function Puppet.detail(self: Puppet, distance: number)
	self.distance = distance
	local want = wanted(self, distance)
	if self.levels[want] then
		if self.shown ~= want then
			show(self, want)
		end
		return
	end
	if self.building then
		return
	end
	local build = if self.shown == -1 and want == 0 and self.info.lods[3].tris > 0 then 2 else want
	if self.levels[build] then
		build = want
	end
	self.building = true
	task.spawn(function()
		local started = os.clock()
		local ok, level = pcall(Builder.level, self.info, build, self.skeleton.pivot)
		self.building = false
		if not ok then
			warn(`[CreatureForge] {self.site.creature} LOD{build}: {level}`)
			task.wait(3)
			return
		end
		if self.dead then
			level.folder:Destroy()
			return
		end
		self.levels[build] = level
		self.board:SetAttribute(`BuiltLOD{build}`, os.clock() - started)
		if self.shown == -1 or build == wanted(self, self.distance) then
			show(self, build)
		end
	end)
end

-- Whom it looks at: the nearest player, the same for everybody.
local function target(self: Puppet): Vector3?
	local best, place = self.site.range * 1.5, nil
	for _, player in Players:GetPlayers() do
		local head = player.Character and player.Character:FindFirstChild("Head") :: BasePart?
		if head then
			local d = (head.Position - self.root.Position).Magnitude
			if d < best then
				best, place = d, head.Position
			end
		end
	end
	return place
end

local function follow(self: Puppet, dt: number): { [number]: CFrame }?
	local yaw, pitch = 0, 0
	if self.clip == "ReadyIdle" or self.clip == "Watching" then
		local place = target(self)
		local head = self.joints[self.skeleton.index[self.info.look and next(self.info.look) and "Head" or "Root"] or 1]
		if place and head then
			local d = self.root:VectorToObjectSpace(place - head.Position)
			yaw = math.atan2(d.X, d.Z)
			pitch = math.atan2(-d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
			if math.abs(yaw) > math.rad(125) then
				yaw, pitch = 0, 0 -- behind its back: it does not know
			end
		end
	end
	local k = 1 - math.exp(-dt * (if self.site.boss then 1.3 else 3.5))
	self.yaw += (yaw - self.yaw) * k
	self.pitch += (pitch - self.pitch) * k
	if math.abs(self.yaw) + math.abs(self.pitch) < 0.002 then
		return nil
	end
	local extra = {}
	local yawLeft, pitchLeft = self.yaw, self.pitch
	for _, name in { "Pelvis", "Torso", "Chest", "Neck", "Neck2", "Head" } do
		local share = self.info.look[name]
		local joint = self.skeleton.index[name]
		if share and joint then
			local y = math.clamp(yawLeft * share[1], -math.rad(share[2]), math.rad(share[2]))
			local p = math.clamp(pitchLeft * share[1], -math.rad(share[3]), math.rad(share[3]))
			yawLeft -= y
			pitchLeft -= p
			extra[joint] = CFrame.fromEulerAnglesYXZ(p, y, 0)
		end
	end
	return extra
end

function Puppet.update(self: Puppet, now: number, dt: number)
	local board = self.board
	local clipName = board:GetAttribute("Clip") or "Dormant"
	local epoch, rate = board:GetAttribute("Epoch") or now, board:GetAttribute("Rate") or 1
	local clip = self.info.clips[clipName] or self.info.clips.Dormant
	local t = (now - epoch) * rate
	self.root = Sites.root(self.site, board:GetAttribute("Field") or "UP", self.size)
	self.home = self.root
	if board:GetAttribute("Walk") and self.walk then
		local move, clipTime = Tracks.stroll(self.walk, t)
		self.root *= move
		t = clipTime
	end
	local key = `{clipName}{epoch}`
	if key ~= self.key then
		if self.key ~= "" and t < 2 then -- somebody who was here sees the poses melt; who comes late sees only the clip
			table.move(self.pose.q, 1, #self.pose.q, 1, self.from.q)
			table.move(self.pose.p, 1, #self.pose.p, 1, self.from.p)
			self.fadeAt = os.clock()
		end
		self.key = key
	end
	self.clip, self.time = clipName, Tracks.phase(clip, t)
	Tracks.sample(self.skeleton, clip, self.blob, t, self.pose)
	local k = (os.clock() - self.fadeAt) / FADE
	if k < 1 then
		Tracks.blend(self.pose, self.from, 1 - k * k * (3 - 2 * k))
	end
	Tracks.solve(self.skeleton, self.pose, self.root, follow(self, dt), self.joints)
	self:draw()
end

function Puppet.glow(self: Puppet, channel: string): number
	local clip = self.info.clips[self.clip] or self.info.clips.Dormant
	return Tracks.glow(clip, channel, self.time) or 1
end

function Puppet.draw(self: Puppet)
	local level = self.levels[self.shown]
	if not level or #self.joints == 0 then
		return
	end
	-- what the creature left behind (a plinth, rubble, a shell) stays at the site when it walks
	local away = if self.board:GetAttribute("Walk") then self.home * self.root:Inverse() else nil
	local clip = self.info.clips[self.clip] or self.info.clips.Dormant
	local places = self.places
	local shades: { [string]: number } = {}
	for i, piece in level.pieces do
		local place = self.joints[piece.joint] * piece.offset
		if away and piece.dormant and not self.carried[piece.joint] then
			place = away * place
		end
		places[i] = place
		if piece.bones then
			local inverse = place:Inverse()
			for _, b in piece.bones do
				b.bone.Transform = (b.rest:Inverse() * inverse) * self.joints[b.joint]
			end
		end
		local channel = piece.channel
		if channel then
			if piece.glow > 0 then
				local v = shades[channel]
				if not v then
					v = Tracks.glow(clip, channel, self.time) or 1
					shades[channel] = v
				end
				local color = if v <= 1 then DARK:Lerp(piece.base, math.max(0, v)) else piece.base:Lerp(Color3.new(1, 1, 1), math.min(0.7, (v - 1) * 0.7))
				if piece.part.Color ~= color then
					piece.part.Color = color
				end
			end
			local on = Tracks.visible(clip, channel, self.time)
			if on ~= nil then
				local value = if on then 0 else 1
				if (piece.part :: any).LocalTransparencyModifier ~= value then
					(piece.part :: any).LocalTransparencyModifier = value
				end
			end
		end
	end
	workspace:BulkMoveTo(self.parts, places, Enum.BulkMoveMode.FireCFrameChanged)
end

function Puppet.socket(self: Puppet, name: string): CFrame?
	local s = self.info.sockets[name]
	if not s or #self.joints == 0 then
		return nil
	end
	local joint = s.j + 1
	local p = Vector3.new(s.x[1], s.x[2], s.x[3]) - self.skeleton.pivot[joint]
	local f = Vector3.new(s.f[1], s.f[2], s.f[3])
	local up = if math.abs(f.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
	return self.joints[joint] * CFrame.lookAt(p, p + f, up)
end

function Puppet.destroy(self: Puppet)
	self.dead = true
	for _, level in self.levels do
		level.folder:Destroy()
	end
	table.clear(self.levels)
	self.shown = -1
end

return Puppet
