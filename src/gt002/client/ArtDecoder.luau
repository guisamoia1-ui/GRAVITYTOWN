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
local VERTEX_BYTES = 16
local AT_ONCE = 512 -- vertices or triangles between two calls of `breathe`

local ArtDecoder = {}

local function checkTag(data: buffer, tag: string)
	assert(buffer.readstring(data, 0, 4) == tag, `not a {tag} blob`)
end

-- Positions come out centred on the mesh's own box, which is where a MeshPart keeps its centre. `breathe` is called every few
-- hundred vertices and may yield.
function ArtDecoder.mesh(data: buffer, breathe: (() -> ())?): Mesh
	checkTag(data, "GTM1")
	local vertexCount = buffer.readu16(data, 4)
	local triangleCount = buffer.readu16(data, 6)
	local sizeX, sizeY, sizeZ = buffer.readf32(data, 20), buffer.readf32(data, 24), buffer.readf32(data, 28)
	local uvX, uvY = buffer.readf32(data, 32), buffer.readf32(data, 36)
	local uvWidth, uvHeight = buffer.readf32(data, 40), buffer.readf32(data, 44)
	local hasColor = buffer.readu8(data, 48) == 1

	local positions, normals, uvs = table.create(vertexCount), table.create(vertexCount), table.create(vertexCount)
	local at = MESH_HEADER_BYTES
	for i = 1, vertexCount do
		positions[i] = Vector3.new(
			(buffer.readu16(data, at) / 65535 - 0.5) * sizeX,
			(buffer.readu16(data, at + 2) / 65535 - 0.5) * sizeY,
			(buffer.readu16(data, at + 4) / 65535 - 0.5) * sizeZ
		)
		normals[i] = Vector3.new(
			buffer.readi16(data, at + 6),
			buffer.readi16(data, at + 8),
			buffer.readi16(data, at + 10)
		).Unit
		uvs[i] = Vector2.new(
			uvX + buffer.readu16(data, at + 12) / 65535 * uvWidth,
			uvY + buffer.readu16(data, at + 14) / 65535 * uvHeight
		)
		at += VERTEX_BYTES
		if breathe and i % AT_ONCE == 0 then
			breathe()
		end
	end

	local colors: { Color3 }?, alphas: { number }? = nil, nil
	if hasColor then
		local list = table.create(vertexCount)
		for i = 1, vertexCount do
			list[i] = Color3.fromRGB(buffer.readu8(data, at), buffer.readu8(data, at + 1), buffer.readu8(data, at + 2))
			at += 4
		end
		colors, alphas = list, table.create(vertexCount, 1)
	end

	local triangles = table.create(triangleCount)
	for i = 1, triangleCount do
		triangles[i] = {
			buffer.readu16(data, at) + 1,
			buffer.readu16(data, at + 2) + 1,
			buffer.readu16(data, at + 4) + 1,
		}
		at += 6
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
