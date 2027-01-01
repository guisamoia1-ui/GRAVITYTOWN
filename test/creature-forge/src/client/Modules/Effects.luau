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
	spark = { texture = SPARK, size = { 0.13, 0.02 }, life = { 0.7, 1.6 }, speed = { 0.4, 1.3 }, spread = 180, rate = 34, pull = Vector3.new(0, 0.25, 0), clear = { 0, 0.6 }, light = 1, color = Color3.fromRGB(140, 240, 236), spin = 90, drag = 1 },
	drop = { texture = SPARK, size = { 0.16, 0.10 }, life = { 1.4, 2.6 }, speed = { 0.2, 0.9 }, spread = 60, rate = 46, pull = Vector3.new(0, 0.55, 0), clear = { 0.15, 0.7 }, light = 0.35, color = Color3.fromRGB(150, 224, 236), spin = 0, drag = 0.6 },
	sand = { texture = SMOKE, size = { 0.22, 0.55 }, life = { 1.2, 2.0 }, speed = { 0.1, 0.5 }, spread = 22, rate = 46, pull = Vector3.new(0, -1.3, 0), clear = { 0.25, 1 }, light = 0, color = Color3.fromRGB(226, 190, 132), spin = 20, drag = 0.2 },
	fall = { texture = SPARK, size = { 0.10, 0.16 }, life = { 1.6, 2.3 }, speed = { 0.6, 1.4 }, spread = 5, rate = 60, pull = Vector3.new(0, -4.4, 0), clear = { 0.25, 0.7 }, light = 0.3, color = Color3.fromRGB(206, 240, 246), spin = 0, drag = 0, down = true },
	snow = { texture = SPARK, size = { 0.14, 0.10 }, life = { 1.6, 3.0 }, speed = { 0.4, 1.5 }, spread = 120, rate = 50, pull = Vector3.new(0, -0.5, 0), clear = { 0, 0.5 }, light = 0.25, color = Color3.fromRGB(242, 250, 255), spin = 40, drag = 1.2 },
	leaf = { texture = SPARK, size = { 0.16, 0.14 }, life = { 2.2, 3.8 }, speed = { 0.3, 1.0 }, spread = 140, rate = 20, pull = Vector3.new(0, -0.3, 0), clear = { 0, 0.4 }, light = 0, color = Color3.fromRGB(132, 176, 92), spin = 160, drag = 1.4 },
}

type Source = { clip: string, from: number, to: number, socket: string, part: Part, emitter: ParticleEmitter, rate: number }
export type Effects = typeof(setmetatable({} :: { puppet: any, folder: Folder, sources: { Source }, lamps: { { light: PointLight, part: Part, socket: string, channel: string, power: number } }, last: number, clip: string, shakes: { { at: number, power: number } } }, Effects))

local function anchor(folder: Instance, name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one * 0.1
	part.Transparency = 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Parent = folder
	return part
end

function Effects.new(puppet: any): Effects
	local folder = Instance.new("Folder")
	folder.Name = "Effects"
	folder.Parent = puppet.board
	local self = setmetatable({ puppet = puppet, folder = folder, sources = {}, lamps = {}, last = 0, clip = "", shakes = {} }, Effects) :: any
	for clip, list in puppet.info.fx or {} do
		for _, f in list do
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
