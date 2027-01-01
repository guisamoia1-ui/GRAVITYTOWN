--!strict
--!native
--!optimize 2
-- Codec: opens what tools/blender/creature_forge/pack.py wrote. Pieces of Base64 in StringValues -> zstd -> meshes,
-- clips and texture planes. Axes and units are already those of the game.

local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")

local Codec = {}

export type Row = {
	j: number, l: string, p: string?, d: number?, c: { number }, h: { number }, uv: { number },
	nv: number, nt: number, at: number, b: { number }?,
}
export type Mesh = {
	positions: { Vector3 }, normals: { Vector3 }, uvs: { Vector2 }, colors: { Color3 }, alphas: { number },
	triangles: { { number } }, bones: { { number } }?, weights: { { number } }?,
}

local function text(folder: Instance, name: string): string
	local parts = {}
	while true do
		local piece = folder:FindFirstChild(`{name}.{#parts + 1}`)
		if not piece then
			break
		end
		table.insert(parts, (piece :: StringValue).Value)
	end
	assert(#parts > 0, `{folder:GetFullName()} has no {name}`)
	return table.concat(parts)
end

function Codec.has(folder: Instance, name: string): boolean
	return folder:FindFirstChild(name .. ".1") ~= nil
end

function Codec.json(folder: Instance, name: string): any
	return HttpService:JSONDecode(text(folder, name))
end

function Codec.open(folder: Instance, name: string): buffer
	local packed = EncodingService:Base64Decode(buffer.fromstring(text(folder, name)))
	return EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
end

local function breatheNever() end

function Codec.mesh(blob: buffer, row: Row, breathe: (() -> ())?): Mesh
	local rest = breathe or breatheNever
	local nv, nt, at = row.nv, row.nt, row.at
	local hx, hy, hz = row.h[1] / 32767, row.h[2] / 32767, row.h[3] / 32767
	local positions, normals, uvs = table.create(nv), table.create(nv), table.create(nv)
	local colors, alphas = table.create(nv), table.create(nv, 1)
	local x, y, z = at, at + nv * 2, at + nv * 4
	for i = 0, nv - 1 do
		positions[i + 1] = Vector3.new(
			(buffer.readu16(blob, x + i * 2) - 32767) * hx,
			(buffer.readu16(blob, y + i * 2) - 32767) * hy,
			(buffer.readu16(blob, z + i * 2) - 32767) * hz
		)
	end
	rest()
	at += nv * 6
	for i = 0, nv - 1 do
		local a, b = buffer.readi8(blob, at + i) / 127, buffer.readi8(blob, at + nv + i) / 127
		local c = 1 - math.abs(a) - math.abs(b)
		if c < 0 then
			a, b = (1 - math.abs(b)) * (if a >= 0 then 1 else -1), (1 - math.abs(a)) * (if b >= 0 then 1 else -1)
		end
		normals[i + 1] = Vector3.new(a, b, c).Unit
	end
	rest()
	at += nv * 2
	local u0, v0, us, vs = row.uv[1], row.uv[2], row.uv[3] / 65535, row.uv[4] / 65535
	for i = 0, nv - 1 do
		uvs[i + 1] = Vector2.new(u0 + buffer.readu16(blob, at + i * 2) * us, v0 + buffer.readu16(blob, at + nv * 2 + i * 2) * vs)
	end
	rest()
	at += nv * 4
	for i = 0, nv - 1 do
		colors[i + 1] = Color3.fromRGB(buffer.readu8(blob, at + i), buffer.readu8(blob, at + nv + i), buffer.readu8(blob, at + nv * 2 + i))
	end
	rest()
	at += nv * 3
	local bones, weights
	if row.b then
		local b, w = table.create(nv), table.create(nv)
		for i = 0, nv - 1 do
			local bi, wi = {}, {}
			for k = 0, 3 do
				local weight = buffer.readu8(blob, at + nv * (4 + k) + i)
				if weight > 0 then
					table.insert(bi, buffer.readu8(blob, at + nv * k + i) + 1)
					table.insert(wi, weight / 255)
				end
			end
			b[i + 1], w[i + 1] = bi, wi
		end
		bones, weights = b, w
		at += nv * 8
		rest()
	end
	local triangles = table.create(nt)
	for i = 0, nt - 1 do
		local o = at + i * 6
		triangles[i + 1] = { buffer.readu16(blob, o) + 1, buffer.readu16(blob, o + 2) + 1, buffer.readu16(blob, o + 4) + 1 }
	end
	rest()
	return { positions = positions, normals = normals, uvs = uvs, colors = colors, alphas = alphas, triangles = triangles, bones = bones, weights = weights }
end

-- The four maps of one material, RGBA8: colour (an overlay: its alpha is how much it hides the painted vertices),
-- normal, roughness, metalness. `info`: dark and light colour of the tone, metalness, and how much of it the dark loses.
function Codec.texture(blob: buffer, size: number, info: any, breathe: (() -> ())?): { buffer }
	local rest = breathe or breatheNever
	local count = size * size
	local color, normal, rough, metal = buffer.create(count * 4), buffer.create(count * 4), buffer.create(count * 4), buffer.create(count * 4)
	local function hex(t: string): number
		local c = Color3.fromHex(t)
		return math.round(c.R * 255) + math.round(c.G * 255) * 256 + math.round(c.B * 255) * 65536
	end
	local dark, light = hex(info.dark), hex(info.light)
	local opaque = 255 * 16777216
	for row = 0, size - 1 do
		local a, b, c, d = 0, 0, 0, 0
		for col = 0, size - 1 do
			local i = row * size + col
			a = (a + buffer.readu8(blob, i)) % 256
			b = (b + buffer.readu8(blob, count + i)) % 256
			c = (c + buffer.readu8(blob, count * 2 + i)) % 256
			d = (d + buffer.readu8(blob, count * 3 + i)) % 256
			local nx, ny = (a - 127) / 127, (b - 127) / 127
			local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
			local tone = (d - 128) / 127
			local cover = math.min(255, math.floor(math.abs(tone) * 255 + 0.5))
			buffer.writeu32(color, i * 4, (if tone < 0 then dark else light) + cover * 16777216)
			buffer.writeu32(normal, i * 4, a + b * 256 + math.floor(127 + nz * 127 + 0.5) * 65536 + opaque)
			buffer.writeu32(rough, i * 4, c * 65793 + opaque)
			local m = math.floor(255 * info.metal * math.clamp(1 + math.min(tone, 0) * info.loss, 0, 1) + 0.5)
			buffer.writeu32(metal, i * 4, m * 65793 + opaque)
		end
		if row % 16 == 15 then
			rest()
		end
	end
	return { color, normal, rough, metal }
end

return Codec
