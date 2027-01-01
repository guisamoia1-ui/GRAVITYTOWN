--!strict
-- Effects: dust, sparks, water, sand, snow and light around a creature, from the `fx` and `lamps` of its package. Only
-- pictures that ship with the engine. In FAST or reduced mode there are far fewer particles and never any shake.

local Players = game:GetService("Players")

local Effects = {}
Effects.__index = Effects

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local LAMP = 0.09 -- a lamp inside a creature tints, it must not paint the stone

type Kind = { texture: string, size: { number }, life: { number }, speed: { number }, spread: number, rate: number, pull: Vector3, clear: { number }, light: number, color: Color3, spin: number, drag: number, down: boolean? }
local KINDS: { [string]: Kind } = {
	dust = { texture = SMOKE, size = { 0.5, 1.6 }, life = { 1.1, 2.2 }, speed = { 0.5, 1.4 }, spread = 75, rate = 26, pull = Vector3.new(0, -0.15, 0), clear = { 0.35, 1 }, light = 0, color = Color3.fromRGB(214, 200, 176), spin = 30, drag = 1.6 },
	mist = { texture = SMOKE, size = { 0.9, 2.2 }, life = { 2.4, 4.2 }, speed = { 0.1, 0.35 }, spread = 60, rate = 8, pull = Vector3.new(0, 0.06, 0), clear = { 0.72, 1 }, light = 0.15, color = Color3.fromRGB(214, 232, 240), spin = 14, drag = 0.4 },
	steam = { texture = SMOKE, size = { 0.4, 1.5 }, life = { 0.9, 1.7 }, speed = { 1.8, 2.9 }, spread = 9, rate = 18, pull = Vector3.new(1.1, 0.5, 0), clear = { 0.5, 1 }, light = 0.3, color = Color3.fromRGB(150, 236, 236), spin = 40, drag = 0.6 },
	spark = { texture = SPARK, size = { 0.13, 0.02 }, life = { 0.7, 1.6 }, speed = { 0.4, 1.3 }, spread = 180, rate = 34, pull = Vector3.new(0, 0.25, 0), clear = { 0, 0.6 }, light = 1, color = Color3.fromRGB(140, 240, 236), spin = 90, drag = 1 },
	drop = { texture = SPARK, size = { 0.16, 0.10 }, life = { 1.4, 2.6 }, speed = { 0.2, 0.9 }, spread = 60, rate = 46, pull = Vector3.new(0, 0.55, 0), clear = { 0.15, 0.7 }, light = 0.35, color = Color3.fromRGB(150, 224, 236), spin = 0, drag = 0.6 },
	sand = { texture = SMOKE, size = { 0.22, 0.55 }, life = { 1.2, 2.0 }, speed = { 0.1, 0.5 }, spread = 22, rate = 46, pull = Vector3.new(0, -1.3, 0), clear = { 0.25, 1 }, light = 0, color = Color3.fromRGB(226, 190, 132), spin = 20, drag = 0.2 },
	fall = { texture = SPARK, size = { 0.10, 0.16 }, life = { 1.6, 2.3 }, speed = { 0.6, 1.4 }, spread = 5, rate = 60, pull = Vector3.new(0, -4.4, 0), clear = { 0.25, 0.7 }, light = 0.3, color = Color3.fromRGB(206, 240, 246), spin = 0, drag = 0, down = true },
	snow = { texture = SPARK, size = { 0.14, 0.10 }, life = { 1.6, 3.0 }, speed = { 0.4, 1.5 }, spread = 120, rate = 50, pull = Vector3.new(0, -0.5, 0), clear = { 0, 0.5 }, light = 0.25, color = Color3.fromRGB(242, 250, 255), spin = 40, drag = 1.2 },
	leaf = { texture = SPARK, size = { 0.16, 0.14 }, life = { 2.2, 3.8 }, speed = { 0.3, 1.0 }, spread = 140, rate = 20, pull = Vector3.new(0, -0.3, 0), clear = { 0, 0.4 }, light = 0, color = Color3.fromRGB(132, 176, 92), spin = 160, drag = 1.4 },
}

-- One distant stroke of lightning: a broken line of light and a glow behind it. Never twice in a row, never in reduced mode.
type Bolt = { clip: string, from: number, to: number, socket: string, size: number, parts: { Part }, shape: { CFrame }, glow: ParticleEmitter, lit: boolean }
-- A gravity pulse: rings of light that run out over the ground and rise, each made of four curved beams.
type Pulse = { clip: string, from: number, to: number, socket: string, size: number, part: Part, rings: { { points: { Attachment }, beams: { Beam } } }, lit: boolean }
type Source = { clip: string, from: number, to: number, socket: string, part: Part, emitter: ParticleEmitter, rate: number }
export type Effects = typeof(setmetatable({} :: { puppet: any, folder: Folder, sources: { Source }, bolts: { Bolt }, pulses: { Pulse }, lamps: { { light: PointLight, part: Part, socket: string, channel: string, power: number } }, last: number, clip: string, shakes: { { at: number, power: number } } }, Effects))

local function anchor(folder: Instance, name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one * 0.1
	part.Transparency = 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Parent = folder
	return part
end

local function stroke(folder: Instance, clip: string, f: any): Bolt
	local parts, shape = {}, {}
	local random = Random.new(7)
	local size, color = f.size, Color3.fromHex(f.color or "#CFC6FF")
	local function line(from: Vector3, goal: Vector3, count: number, wide: number)
		local a = from
		for i = 1, count do
			local b = from:Lerp(goal, i / count) + Vector3.new(random:NextNumber(-0.07, 0.07), random:NextNumber(-0.03, 0.03), 0) * size * (if i == count then 0 else 1)
			local part = anchor(folder, `{clip}_bolt`)
			part.Material, part.Color = Enum.Material.Neon, color
			part.Size = Vector3.new(wide, wide, (b - a).Magnitude * 1.04)
			table.insert(parts, part)
			table.insert(shape, CFrame.lookAt((a + b) / 2, b))
			a = b
			if i == 3 and count > 5 then
				line(b, b + Vector3.new(0.24, -0.34, 0) * size, 3, wide * 0.5)
			end
		end
	end
	line(Vector3.new(-0.10, 1, 0) * size, Vector3.new(0.06, -0.35, 0) * size, 8, size * 0.014)
	local base = anchor(folder, `{clip}_bolt_glow`)
	local glow = Instance.new("ParticleEmitter")
	glow.Texture, glow.Color = SMOKE, ColorSequence.new(color)
	glow.Size, glow.Lifetime = NumberSequence.new(math.min(size, 90)), NumberRange.new(0.55)
	glow.Speed, glow.Rate, glow.Enabled = NumberRange.new(0), 0, false
	glow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.55), NumberSequenceKeypoint.new(1, 1) })
	glow.LightEmission, glow.LightInfluence = 1, 0
	glow.Parent = base
	table.insert(parts, base)
	table.insert(shape, CFrame.new())
	return { clip = clip, from = f.t, to = f.t + f.seconds, socket = f.socket, size = size, parts = parts, shape = shape, glow = glow, lit = false }
end

local CIRCLE = 0.5523 -- of the radius: the handles with which four curves make a circle

local function pulse(folder: Instance, clip: string, f: any): Pulse
	local part = anchor(folder, `{clip}_pulse`)
	local rings = {}
	for i = 1, 4 do
		local points, beams = {}, {}
		for q = 0, 3 do
			local point = Instance.new("Attachment")
			point.CFrame = CFrame.Angles(0, -math.pi / 2 * q, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			point.Parent = part
			table.insert(points, point)
		end
		for q = 1, 4 do
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = points[q], points[q % 4 + 1]
			beam.Color = ColorSequence.new(Color3.fromHex(f.color or "#7ADBE9"))
			beam.LightEmission, beam.LightInfluence, beam.Brightness = 0.6, 0, 1.2
			beam.FaceCamera, beam.Segments, beam.Enabled = true, 14, false
			beam.Parent = part
			table.insert(beams, beam)
		end
		rings[i] = { points = points, beams = beams }
	end
	return { clip = clip, from = f.t, to = f.t + f.seconds, socket = f.socket, size = f.size, part = part, rings = rings, lit = false }
end

local function spread(p: Pulse, t: number, calm: boolean)
	local whole = math.clamp((t - p.from) / (p.to - p.from), 0, 1)
	for i, ring in p.rings do
		local k = math.clamp(whole * 1.6 - (i - 1) * 0.2, 0, 1)
		local on = k > 0 and k < 1 and (i == 1 or not calm)
		local r = p.size * (1 - (1 - k) ^ 2)
		local high = p.size * 0.03 * k * k * i
		for q, point in ring.points do
			local a = -math.pi / 2 * (q - 1)
			point.Position = Vector3.new(math.cos(a) * r, high, math.sin(a) * r)
		end
		local clear = NumberSequence.new(1 - (if calm then 0.3 else 0.6) * math.sin(math.pi * math.sqrt(k)))
		for _, beam in ring.beams do
			beam.Enabled = on
			beam.CurveSize0, beam.CurveSize1 = r * CIRCLE, r * CIRCLE
			beam.Width0, beam.Width1 = p.size * 0.007, p.size * 0.007
			beam.Transparency = clear
		end
	end
end

function Effects.new(puppet: any): Effects
	local folder = Instance.new("Folder")
	folder.Name = "Effects"
	folder.Parent = puppet.board
	local self = setmetatable({ puppet = puppet, folder = folder, sources = {}, bolts = {}, pulses = {}, lamps = {}, last = 0, clip = "", shakes = {} }, Effects) :: any
	for clip, list in puppet.info.fx or {} do
		for _, f in list do
			if f.kind == "bolt" then
				table.insert(self.bolts, stroke(folder, clip, f))
				continue
			elseif f.kind == "pulse" then
				table.insert(self.pulses, pulse(folder, clip, f))
				continue
			end
			local kind = KINDS[f.kind]
			local size = f.size
			local part = anchor(folder, `{clip}_{f.kind}_{f.socket}`)
			part.Size = Vector3.new(f.wide or 0.1, 0.1, f.deep or f.wide or 0.1)
			local e = Instance.new("ParticleEmitter")
			e.Texture = kind.texture
			e.Size = NumberSequence.new(kind.size[1] * size, kind.size[2] * size)
			e.Lifetime = NumberRange.new(kind.life[1], kind.life[2])
			e.Speed = NumberRange.new(kind.speed[1] * size, kind.speed[2] * size)
			e.SpreadAngle = Vector2.new(kind.spread, kind.spread)
			e.Acceleration = kind.pull * size * (f.pull or 1)
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, kind.clear[1]), NumberSequenceKeypoint.new(1, kind.clear[2]) })
			e.LightEmission = kind.light
			e.LightInfluence = if kind.light > 0.5 then 0 else 1
			e.Color = ColorSequence.new(if f.color then Color3.fromHex(f.color) else kind.color)
			e.RotSpeed = NumberRange.new(-kind.spin, kind.spin)
			e.Rotation = NumberRange.new(0, 360)
			e.Drag = kind.drag
			e.EmissionDirection = if kind.down then Enum.NormalId.Bottom else Enum.NormalId.Top
			e.Rate = kind.rate * (f.rate or 1)
			e.Enabled = false
			e.Parent = part
			table.insert(self.sources, { clip = clip, from = f.t, to = f.t + f.seconds, socket = f.socket, part = part, emitter = e, rate = e.Rate })
		end
	end
	for _, l in puppet.info.lamps or {} do
		local part = anchor(folder, "Lamp_" .. l.socket)
		local light = Instance.new("PointLight")
		light.Range = math.min(60, l.range)
		light.Color = Color3.fromHex(l.color)
		light.Brightness = 0
		light.Shadows = false
		light.Parent = part
		table.insert(self.lamps, { light = light, part = part, socket = l.socket, channel = l.channel, power = l.power or 2 })
	end
	return self
end

-- `calm`: reduced effects. Returns how far the camera may shiver right now, in studs.
function Effects.update(self: Effects, calm: boolean, distance: number): number
	local puppet = self.puppet
	local clip, t = puppet.clip, puppet.time
	for _, s in self.sources do
		local on = s.clip == clip and t >= s.from and t <= s.to and puppet.shown >= 0
		if on then
			local place = puppet:socket(s.socket)
			if place then
				s.part.CFrame = CFrame.new(place.Position) * puppet.root.Rotation
			end
			s.emitter.Rate = s.rate * (if calm then 0.3 else 1)
		end
		if s.emitter.Enabled ~= on then
			s.emitter.Enabled = on
		end
	end
	for _, b in self.bolts do
		local on = not calm and b.clip == clip and t >= b.from and t <= b.to
		if on and not b.lit then
			local place = puppet:socket(b.socket)
			for i, part in b.parts do
				part.CFrame = CFrame.new(if place then place.Position else Vector3.zero) * puppet.root.Rotation * b.shape[i]
			end
			b.glow:Emit(4)
		end
		if on or b.lit then
			local k = if on then (t - b.from) / (b.to - b.from) else 1
			for i = 1, #b.parts - 1 do
				b.parts[i].Transparency = if on then k * k else 1
			end
		end
		b.lit = on
	end
	for _, p in self.pulses do
		local on = p.clip == clip and t >= p.from and t <= p.to
		if on and not p.lit then
			local place = puppet:socket(p.socket)
			p.part.CFrame = CFrame.new(if place then place.Position else Vector3.zero) * puppet.root.Rotation
		end
		if on or p.lit then
			spread(p, if on then t else p.to, calm)
		end
		p.lit = on
	end
	for _, l in self.lamps do
		local place = puppet:socket(l.socket)
		if place then
			l.part.CFrame = place
			l.light.Brightness = puppet:glow(l.channel) * l.power * LAMP
		end
	end
	local now = os.clock()
	local info = puppet.info.clips[clip]
	if info and not calm and puppet.site.boss and distance < 260 then
		for _, mark in info.marks do
			local fresh = if clip == self.clip and t >= self.last then mark[1] > self.last and mark[1] <= t else false
			if fresh and (string.sub(mark[2], 1, 4) == "FOOT" or mark[2] == "ASSEMBLED" or mark[2] == "IMPACT") then
				table.insert(self.shakes, { at = now, power = 0.16 * math.clamp(1.3 - distance / 260, 0.15, 1) })
			end
		end
	end
	self.clip, self.last = clip, t
	local shake = 0
	for i = #self.shakes, 1, -1 do
		local age = now - self.shakes[i].at
		if age > 0.5 then
			table.remove(self.shakes, i)
		else
			shake = math.max(shake, self.shakes[i].power * (1 - age / 0.5) ^ 2)
		end
	end
	return if calm then 0 else shake
end

function Effects.destroy(self: Effects)
	self.folder:Destroy()
end

function Effects.shiver(amount: number)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local t = os.clock()
		humanoid.CameraOffset = if amount > 0 then Vector3.new(math.noise(t * 17, 1), math.noise(t * 19, 2), 0) * amount * 2 else Vector3.zero
	end
end

return Effects
