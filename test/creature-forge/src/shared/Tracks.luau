--!strict
--!native
--!optimize 2
-- Tracks: the skeleton and the baked clips of a creature. Used by the client to draw and by the server to place the
-- proxies, from the same numbers and the same clock, so that both agree without sending poses.

local Tracks = {}

export type Clip = {
	seconds: number, frames: number, loop: boolean, turn: { number }, shift: { number }, still: { [string]: { number } },
	at: number, marks: { any }, glow: { [string]: { any } }, hide: { [string]: { any } }?, alias: string?,
}
export type Pose = { q: { number }, p: { number } }
export type Skeleton = { count: number, parent: { number }, pivot: { Vector3 }, offset: { Vector3 }, index: { [string]: number } }

function Tracks.skeleton(info: any): Skeleton
	local count = #info.joints
	local parent, pivot, offset, index = table.create(count), table.create(count), table.create(count), {}
	for i, joint in info.joints do
		parent[i] = joint.p + 1
		pivot[i] = Vector3.new(joint.x[1], joint.x[2], joint.x[3])
		offset[i] = if joint.p < 0 then pivot[i] else pivot[i] - pivot[joint.p + 1]
		index[joint.n] = i
	end
	return { count = count, parent = parent, pivot = pivot, offset = offset, index = index }
end

function Tracks.pose(skeleton: Skeleton): Pose
	local q, p = table.create(skeleton.count * 4, 0), table.create(skeleton.count * 3, 0)
	for i = 1, skeleton.count do
		q[i * 4] = 1
	end
	return { q = q, p = p }
end

-- The place in the clip at a time since its start.
function Tracks.phase(clip: Clip, t: number): number
	return if clip.loop then math.max(0, t) % clip.seconds else math.clamp(t, 0, clip.seconds)
end

function Tracks.sample(skeleton: Skeleton, clip: Clip, blob: buffer, t: number, out: Pose)
	local q, p = out.q, out.p
	table.clear(q)
	table.clear(p)
	for i = 1, skeleton.count do
		q[i * 4 - 3], q[i * 4 - 2], q[i * 4 - 1], q[i * 4] = 0, 0, 0, 1
		p[i * 3 - 2], p[i * 3 - 1], p[i * 3] = 0, 0, 0
	end
	for key, v in clip.still do
		local i = tonumber(key) :: number + 1
		q[i * 4 - 3], q[i * 4 - 2], q[i * 4 - 1], q[i * 4] = v[1], v[2], v[3], v[4]
		p[i * 3 - 2], p[i * 3 - 1], p[i * 3] = v[5], v[6], v[7]
	end
	local f = Tracks.phase(clip, t) / clip.seconds * (clip.frames - 1)
	local a = math.min(math.floor(f), clip.frames - 2)
	local k = f - a
	local turns, shifts = #clip.turn, #clip.shift
	local o0 = clip.at + a * turns * 8
	local o1 = o0 + turns * 8
	for n, joint in clip.turn do
		local i, b0, b1 = joint + 1, o0 + (n - 1) * 8, o1 + (n - 1) * 8
		for c = 0, 3 do
			local u = buffer.readi16(blob, b0 + c * 2)
			q[i * 4 - 3 + c] = (u + (buffer.readi16(blob, b1 + c * 2) - u) * k) / 32767
		end
	end
	local bytes = clip.frames * turns * 8
	o0 = clip.at + bytes + (-bytes) % 4 + a * shifts * 12
	o1 = o0 + shifts * 12
	for n, joint in clip.shift do
		local i, b0, b1 = joint + 1, o0 + (n - 1) * 12, o1 + (n - 1) * 12
		for c = 0, 2 do
			local u = buffer.readf32(blob, b0 + c * 4)
			p[i * 3 - 2 + c] = u + (buffer.readf32(blob, b1 + c * 4) - u) * k
		end
	end
end

-- Mixes `b` into `a`.
function Tracks.blend(a: Pose, b: Pose, k: number)
	local q, p, r, s = a.q, a.p, b.q, b.p
	for i = 1, #q, 4 do
		local sign = if q[i] * r[i] + q[i + 1] * r[i + 1] + q[i + 2] * r[i + 2] + q[i + 3] * r[i + 3] < 0 then -1 else 1
		for c = 0, 3 do
			q[i + c] += (r[i + c] * sign - q[i + c]) * k
		end
	end
	for i = 1, #p do
		p[i] += (s[i] - p[i]) * k
	end
end

-- World places of the joints. `extra`: turns on top of the clip (the head that follows somebody).
function Tracks.solve(skeleton: Skeleton, pose: Pose, root: CFrame, extra: { [number]: CFrame }?, out: { CFrame })
	local q, p = pose.q, pose.p
	for i = 1, skeleton.count do
		local o = skeleton.offset[i]
		local a, b = i * 4, i * 3
		local here = CFrame.new(o.X + p[b - 2], o.Y + p[b - 1], o.Z + p[b], q[a - 3], q[a - 2], q[a - 1], q[a])
		if extra and extra[i] then
			here = CFrame.new(here.Position) * extra[i] * here.Rotation
		end
		local parent = skeleton.parent[i]
		out[i] = (if parent > 0 then out[parent] else root) * here
	end
end

-- The brightness of a channel: straight lines between keys.
function Tracks.glow(clip: Clip, channel: string, t: number): number?
	local keys = clip.glow[channel]
	if not keys then
		return nil
	end
	t = Tracks.phase(clip, t)
	for i = 2, #keys do
		if t < keys[i][1] then
			local a, b = keys[i - 1], keys[i]
			return a[2] + (b[2] - a[2]) * (t - a[1]) / math.max(1e-6, b[1] - a[1])
		end
	end
	return keys[#keys][2]
end

function Tracks.visible(clip: Clip, part: string, t: number): boolean?
	local keys = clip.hide and clip.hide[part]
	if not keys then
		return nil
	end
	t = Tracks.phase(clip, t)
	local on = keys[1][2] == 1
	for _, key in keys do
		if t >= key[1] then
			on = key[2] == 1
		end
	end
	return on
end

function Tracks.mark(clip: Clip, name: string): number?
	for _, mark in clip.marks do
		if mark[2] == name then
			return mark[1]
		end
	end
	return nil
end

-- A walk for show: once around a circle that starts and ends at home, with a whole number of cycles and a soft start
-- and end. Returns where the creature stands relative to home and the time in the Locomotion clip.
export type Walk = { radius: number, length: number, seconds: number, stride: number, cycle: number, ramp: number, speed: number }

function Tracks.walk(step: { stride: number, seconds: number }, radius: number): Walk
	local cycles = math.max(3, math.round(2 * math.pi * radius / step.stride))
	local length = cycles * step.stride
	local speed = step.stride / step.seconds
	local ramp = step.seconds
	return { radius = length / (2 * math.pi), length = length, seconds = length / speed + ramp, stride = step.stride, cycle = step.seconds, ramp = ramp, speed = speed }
end

function Tracks.stroll(walk: Walk, t: number): (CFrame, number)
	t = math.clamp(t, 0, walk.seconds)
	local r, v = walk.ramp, walk.speed
	local s
	if t < r then
		s = v * t * t / (2 * r)
	elseif t > walk.seconds - r then
		local u = walk.seconds - t
		s = walk.length - v * u * u / (2 * r)
	else
		s = v * (t - r / 2)
	end
	local a = s / walk.radius
	return CFrame.new(walk.radius, 0, 0) * CFrame.Angles(0, a, 0) * CFrame.new(-walk.radius, 0, 0), s / walk.stride * walk.cycle
end

return Tracks
