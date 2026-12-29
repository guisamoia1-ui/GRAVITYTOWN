--!strict
--!native
--!optimize 2
-- ArtDecoder: reads the mesh and texture blobs written by tools/art/GltfArt.cs (the formats are described there).

export type Mesh = {
	positions: { Vector3 },
	normals: { Vector3 },
	uvs: { Vector2 },
	colors: { Color3 }?,
	alphas: { number }?,
	triangles: { { number } }, -- 1-based vertex indices
}

local MESH_HEADER_BYTES = 52
local VERTEX_BYTES = 12
local AT_ONCE = 512 -- vertices or triangles between two calls of `breathe`

local ArtDecoder = {}

local function checkTag(data: buffer, tag: string)
	assert(buffer.readstring(data, 0, 4) == tag, `not a {tag} blob`)
end

-- Positions come out centred on the mesh's own box, which is where a MeshPart keeps its centre. `breathe` is called every few
-- hundred vertices and may yield.
function ArtDecoder.mesh(data: buffer, breathe: (() -> ())?): Mesh
	checkTag(data, "GTM2")
	local vertexCount = buffer.readu16(data, 4)
	local triangleCount = buffer.readu16(data, 6)
	local sizeX, sizeY, sizeZ = buffer.readf32(data, 20), buffer.readf32(data, 24), buffer.readf32(data, 28)
	local uvX, uvY = buffer.readf32(data, 32), buffer.readf32(data, 36)
	local uvWidth, uvHeight = buffer.readf32(data, 40), buffer.readf32(data, 44)
	local colouring, paletteCount = buffer.readu8(data, 48), buffer.readu16(data, 50)

	local positions, normals, uvs = table.create(vertexCount), table.create(vertexCount), table.create(vertexCount)
	local at = MESH_HEADER_BYTES
	for i = 1, vertexCount do
		positions[i] = Vector3.new(
			(buffer.readu16(data, at) / 65535 - 0.5) * sizeX,
			(buffer.readu16(data, at + 2) / 65535 - 0.5) * sizeY,
			(buffer.readu16(data, at + 4) / 65535 - 0.5) * sizeZ
		)
		local x, y = (buffer.readu8(data, at + 6) - 127) / 127, (buffer.readu8(data, at + 7) - 127) / 127 -- on the octahedron
		local z = 1 - math.abs(x) - math.abs(y)
		if z < 0 then
			x, y = (1 - math.abs(y)) * (if x < 0 then -1 else 1), (1 - math.abs(x)) * (if y < 0 then -1 else 1)
		end
		normals[i] = Vector3.new(x, y, z).Unit
		uvs[i] = Vector2.new(
			uvX + buffer.readu16(data, at + 8) / 65535 * uvWidth,
			uvY + buffer.readu16(data, at + 10) / 65535 * uvHeight
		)
		at += VERTEX_BYTES
		if breathe and i % AT_ONCE == 0 then
			breathe()
		end
	end

	local colors: { Color3 }?, alphas: { number }? = nil, nil
	if colouring > 0 then
		local list = table.create(vertexCount)
		local function read(): Color3
			at += 3
			return Color3.fromRGB(buffer.readu8(data, at - 3), buffer.readu8(data, at - 2), buffer.readu8(data, at - 1))
		end
		if colouring == 1 then
			local palette = table.create(paletteCount)
			for i = 1, paletteCount do
				palette[i] = read()
			end
			for i = 1, vertexCount do
				list[i] = palette[buffer.readu8(data, at) + 1]
				at += 1
			end
		else
			for i = 1, vertexCount do
				list[i] = read()
			end
		end
		colors, alphas = list, table.create(vertexCount, 1)
	end

	local next = 1
	local function corner(): number
		local back = buffer.readu8(data, at)
		at += 1
		if back == 0 then
			next += 1
			return next - 1
		elseif back == 255 then
			back = buffer.readu16(data, at)
			at += 2
		end
		return next - back
	end
	local triangles = table.create(triangleCount)
	for i = 1, triangleCount do
		triangles[i] = { corner(), corner(), corner() }
		if breathe and i % AT_ONCE == 0 then
			breathe()
		end
	end
	return { positions = positions, normals = normals, uvs = uvs, colors = colors, alphas = alphas, triangles = triangles }
end

local function unpack565(value: number): (number, number, number)
	return bit32.rshift(value, 11) * 255 / 31, bit32.band(bit32.rshift(value, 5), 63) * 255 / 63, bit32.band(value, 31) * 255 / 31
end

local function pack(r: number, g: number, b: number): number
	return bit32.bor(math.round(r), bit32.lshift(math.round(g), 8), bit32.lshift(math.round(b), 16), 0xFF000000)
end

-- RGBA8 pixels, ready for EditableImage:WritePixelsBuffer. `breathe` is called between rows and may yield.
function ArtDecoder.texture(data: buffer, breathe: (() -> ())?): (buffer, Vector2)
	checkTag(data, "GTT1")
	local width, height = buffer.readu16(data, 4), buffer.readu16(data, 6)
	local pixels = buffer.create(width * height * 4)
	local at = 8
	for blockY = 0, height - 4, 4 do
		if breathe then
			breathe()
		end
		for blockX = 0, width - 4, 4 do
			local c0, c1 = buffer.readu16(data, at), buffer.readu16(data, at + 2)
			local bits = buffer.readu32(data, at + 4)
			at += 8
			local r0, g0, b0 = unpack565(c0)
			local r1, g1, b1 = unpack565(c1)
			local p0, p1 = pack(r0, g0, b0), pack(r1, g1, b1)
			local p2 = pack((2 * r0 + r1) / 3, (2 * g0 + g1) / 3, (2 * b0 + b1) / 3)
			local p3 = pack((r0 + 2 * r1) / 3, (g0 + 2 * g1) / 3, (b0 + 2 * b1) / 3)
			for y = 0, 3 do
				local row = ((blockY + y) * width + blockX) * 4
				for x = 0, 3 do
					local pick = bit32.band(bits, 3)
					bits = bit32.rshift(bits, 2)
					buffer.writeu32(pixels, row + x * 4, if pick == 0 then p0 elseif pick == 1 then p1 elseif pick == 2 then p2 else p3)
				end
			end
		end
	end
	return pixels, Vector2.new(width, height)
end

return ArtDecoder
